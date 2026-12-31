extends RefCounted
# Les noms fournis ne servent jamais de noms de fichiers en écriture.
const BASE="user://bibliotheque128/"
const FORMATS=["glb","gltf","bin","obj","mtl","jpg","jpeg","png","webp","fbx","blend","tscn","scn","res","tres"]
const MIO=1048576
const JEU=["play/iska.glb","models/NavetteV188.glb","models/GardeLoin.glb","models/Gant.glb","models/G2VeteranLoin.glb","models/OfficierLoin.glb"]
var sources={}
var saisie=PackedByteArray()
var pack=""
var attente=[]
var ignores=[]
var archive
var taille=0
var erreur=""
var total=0

static func budget():
	# Réserver la majorité de la mémoire au jeu, au pilote et au serveur local.
	var mem=OS.get_memory_info()
	var libre=int(mem.get("available",-1))
	if libre<=0:libre=int(mem.get("free",-1))
	return mini(512*MIO,libre/5) if libre>0 else 96*MIO

static func valide(n):
	if n.is_empty() or n.length()>1024 or n.begins_with("/") or ":" in n or "\\" in n or n.contains(String.chr(0x7f)):return false
	for part in n.split("/"):
		if part in ["",".",".."]:return false
		for i in part.length():
			if part.unicode_at(i)<32:return false
	return true

static func chemin(sha):
	return BASE+sha+".data" if sha.length()==64 and sha.is_valid_hex_number(false) else ""

static func lire(sha):
	var p=chemin(sha)
	if not p or not FileAccess.file_exists(p) or FileAccess.get_size(p)>budget()/2 or FileAccess.get_sha256(p)!=sha:return PackedByteArray()
	return FileAccess.get_file_as_bytes(p)

func ajouter(n,p,t):
	if not valide(n):return "Chemin non autorisé dans le lot."
	if n.begins_with(".") or "/." in n or n.begins_with("__MACOSX/") or t==0:
		ignores.append(n.get_file())
		return ""
	if n.get_extension().to_lower() in ["import","uid","key","pem","pfx","p12","jks","keystore","env"] or n.get_file().to_lower() in ["id_rsa","id_ed25519","credentials","passwd"]:
		ignores.append(n.get_file())
		return ""
	if t<=0 or t>budget()/2:return "Taille incompatible avec la mémoire disponible • "+n.get_file()
	if sources.has(n):return "Nom en double dans le lot • "+n
	taille+=t
	sources[n]=[p,t]
	attente.append(n)
	return ""

func dossier(base):
	var file=[""]
	while file:
		var sous=file.pop_back()
		var ici=base.path_join(sous)
		var d=DirAccess.open(ici)
		if not d:return "Dossier inaccessible. Essaie un ZIP dans Téléchargements."
		for n in d.get_directories():
			var rel=sous.path_join(n)
			if not n.begins_with(".") and not d.is_link(n) and valide(rel):file.append(rel)
		for n in d.get_files():
			if d.is_link(n):continue
			var p=ici.path_join(n)
			var souci=ajouter(sous.path_join(n),p,FileAccess.get_size(p))
			if souci:return souci
	return ""

func zip(p):
	# ZIPReader ne donne pas les tailles avant décompression. Examiner le
	# répertoire central, sans accepter ZIP64, volumes, liens ou chiffrement.
	var f=FileAccess.open(p,FileAccess.READ)
	if not f or f.get_length()<22:return "Archive inaccessible."
	var fin=f.get_length()
	f.seek(maxi(0,fin-65557))
	var debut=f.get_position()
	var queue=f.get_buffer(fin-debut)
	var i=queue.size()-22
	while i>=0 and (queue.decode_u32(i)!=0x06054b50 or i+22+queue.decode_u16(i+20)!=queue.size()):i-=1
	if i<0 or queue.decode_u32(i+4)!=0 or queue.decode_u16(i+8)!=queue.decode_u16(i+10):return "ZIP incomplet ou multivolume."
	var nombre=queue.decode_u16(i+10)
	var centre=queue.decode_u32(i+16)
	if nombre==65535 or centre+queue.decode_u32(i+12)!=debut+i or queue.decode_u32(i+12)>budget()/8:return "ZIP64 ou index trop grand."
	f.seek(centre)
	var noms=[]
	var vus={}
	for j in nombre:
		var h=f.get_buffer(46)
		if h.size()!=46 or h.decode_u32(0)!=0x02014b50:return "Index ZIP invalide."
		var taille_nom=h.decode_u16(28)
		var brut=f.get_buffer(taille_nom)
		var n=brut.get_string_from_utf8()
		var longueur=h.decode_u32(24)
		var compression=h.decode_u16(10)
		var offset=h.decode_u32(42)
		var suite=f.get_position()+h.decode_u16(30)+h.decode_u16(32)
		if n.to_utf8_buffer()!=brut or not valide(n.trim_suffix("/")) or vus.has(n) or (h.decode_u32(38)>>28)==10:return "Chemin, lien ou doublon ZIP refusé."
		if h.decode_u16(8)&1 or compression not in [0,8] or offset+30+taille_nom>centre:return "Compression ou chiffrement incompatible."
		f.seek(offset)
		var local=f.get_buffer(30)
		if local.decode_u32(0)!=0x04034b50 or local.decode_u16(8)!=compression or local.decode_u16(26)!=taille_nom or f.get_buffer(taille_nom)!=brut or f.get_position()+local.decode_u16(28)+h.decode_u32(20)>centre:return "Entrée ZIP incohérente."
		vus[n]=true
		noms.append(n)
		if not n.ends_with("/"):
			var souci=ajouter(n,"",longueur)
			if souci:return souci
		f.seek(suite)
	if f.get_position()!=debut+i:return "Fin d’index ZIP incorrecte."
	archive=ZIPReader.new()
	if archive.open(p)!=OK or Array(archive.get_files())!=noms:return "Index ZIP non concordant."
	return ""

func preparer(p,mode,nom="",code=""):
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BASE))
	pack=nom.strip_edges().left(80)
	if not pack:pack=p.trim_suffix("/").get_file().get_basename().left(80)
	if mode=="code":
		saisie=code.to_utf8_buffer()
		erreur=ajouter(p,"",saisie.size())
	elif mode=="jeu":
		pack="OVNI • Ressources du jeu"
		for n in JEU:
			if FileAccess.file_exists("res://"+n):
				erreur=ajouter(n,"res://"+n,FileAccess.get_size("res://"+n))
				if erreur:break
	elif mode=="dossier":erreur=dossier(p)
	elif mode=="zip" or p.get_extension().to_lower()=="zip":erreur=zip(p)
	else:erreur=ajouter(p.get_file(),p,FileAccess.get_size(p))
	total=attente.size()
	var d=DirAccess.open(BASE)
	if not erreur and not total:erreur="Aucune ressource reconnue. Pour un projet lié, choisis le dossier ou le ZIP."
	if not erreur and (not d or (d.get_space_left()>0 and taille+budget()/8>d.get_space_left())):erreur="Espace libre insuffisant pour la copie."
	return erreur

func copier(n):
	var s=sources[n]
	if s[1]>budget()/2:return ""
	if not archive and saisie.is_empty() and FileAccess.get_size(s[0])!=s[1]:return ""
	var data=saisie if not saisie.is_empty() else archive.read_file(n) if archive else FileAccess.get_file_as_bytes(s[0])
	if data.size()!=s[1]:return ""
	var ctx=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(data)
	var sha=ctx.finish().hex_encode()
	var p=chemin(sha)
	if FileAccess.file_exists(p):return sha if FileAccess.get_sha256(p)==sha else ""
	var f=FileAccess.open(p+".part",FileAccess.WRITE)
	if not f:return ""
	var ok=f.store_buffer(data)
	f.close()
	if not ok or FileAccess.get_sha256(p+".part")!=sha or DirAccess.rename_absolute(p+".part",p)!=OK:return ""
	return sha
