"""Reconstruire la 140 sur la 139 publiée, sans données de compte."""
import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
PARENT = "139-invention-681e94117e59"
LANCEUR = "bd8ced6dd5ca59521fd0bf4491d7c02a423964c1"
NOM = "140-Cloudflare-32B.zip"

def digest(data):
    return hashlib.sha256(data).hexdigest()


def sources():
    base = {}
    with ZipFile(PACKS / "139-Inventions-3B.zip") as archive:
        m = json.loads(archive.read("manifest.json"))
        assert m["id"] == PARENT
        for e in m["entries"]:
            k = e["path"]
            data = archive.read("payloads/" + k + ".bin")
            assert digest(data) == e.get("new",e.get("sha256"))
            base[k] = data.decode()
    src = base.copy()

    def patch(path, before, after, count=1):
        assert src[path].count(before) == count, (path, before)
        src[path] = src[path].replace(before,after)

    E, L = "auto134/Ecole.gd", "auto134/Labo.gd"
    M, T = "auto134/Modeles.gd", "auto134/ProgrammeTermux.gd"
    patch("atelier128/Extension.gd", "CHRONOS   /   139", "CHRONOS   /   140", 2)
    checksum = digest((ROOT/"docs/alina140.sh").read_bytes())
    assert checksum == "aade114fde4f07de98f163e24c1bd8b7f06b1828c7ed19238808f608ff29b787"
    base_cmd = base[M].splitlines()[1].split('=',1)[1]
    cmd = (base_cmd.replace("c7504b0e5f37071479aeba15c7cdbe6f54a1285e", LANCEUR)
           .replace("842ffd399de46be30ca4f6701727382bb2a21945ad72906ede3efab1b5a4c9d9", checksum)
           .replace("alina139.sh","alina140.sh"))
    patch(M,base_cmd,cmd[:-1]+' --local"\nconst COMMANDE_32B='+cmd[:-1]+' --cloudflare"')
    patch(M,'Le relais 139 réutilise', 'Le relais 140 reste en local et réutilise')
    patch(M,'# Le choix copié', '''const AIDE_32B="Dans Termux, Ctrl+C puis colle la commande. Fournis le lien du compte Workers Free et le jeton Workers AI en saisie masquée. Relance ensuite avec bash ~/alina140.sh. Le 3B reste prêt en local."
const MOTIFS={"quota":"quota atteint • reprise à 00 h 00 UTC","charge":"Cloudflare occupé","acces":"accès Cloudflare refusé","reseau":"Cloudflare indisponible","invalide":"réponse distante illisible","stockage":"quota non vérifiable","local":"mode local"}
static func valider140(rep,libre,n):
	if not rep.has("origines") and not rep.has("motifs"):return true
	if not libre or not rep.get("origines") is Array or not rep.get("motifs") is Array:return false
	if rep.origines.size()!=n or rep.motifs.size()!=n:return false
	for i in n:
		if not rep.origines[i] is String or not rep.motifs[i] is String:return false
		if rep.origines[i]=="Qwen 32B":
			if rep.motifs[i]!="" or not rep.essais[i] is String or rep.essais[i]=="":return false
		elif rep.origines[i]!="Qwen 3B" or not MOTIFS.has(rep.motifs[i]):return false
	return true

static func detail140(rep,i):
	var origine=rep.origines[i]
	var motif=rep.motifs[i]
	return origine+(" • "+MOTIFS[motif] if motif else "")

# Le choix copié''')
    patch(T,'var ancien_relais_3b=false','''var ancien_relais_3b=false
const Sources140=preload("res://auto134/Modeles.gd")
var detail140=""''')
    patch(T,'\tancien_relais_3b=false\n\tconfirme=false','\tancien_relais_3b=false\n\tdetail140=""\n\tconfirme=false',2)
    patch(T,'\t\te.priorite_geste=false','''		if modele=="Qwen 3B":question.cloudflare140=true
		e.priorite_geste=false''')
    patch(T,'\tvar avant=recus','''	if not Sources140.valider140(rep,libre and vierge,essais.size()):
		finir(s,e,"origines de la série incohérentes")
		return
	if libre and not essais.is_empty():
		e.bilan140=[]
		if rep.has("origines"):
			for j in essais.size():e.bilan140.append(Sources140.detail140(rep,j))
			detail140=e.bilan140.back()
	var avant=recus''')
    patch(T,'\t\trecus+=1','''		var origine140=modele
		if rep.has("origines"):
			origine140=rep.origines[i]
			e.noter("Essai %d/3 • "%(i+1)+Sources140.detail140(rep,i))
		recus+=1''')
    patch(T,'e.proposition(nom,essais[i],mouvement,modele,true)','e.proposition(nom,essais[i],mouvement,origine140,true)')
    patch(T,'\t\tif vierge:etat+=','\t\tif detail140:etat+=" • "+detail140\n\t\tif vierge:etat+=')
    patch(T,'var bilan=modele+','var bilan=(detail140 if detail140 else modele)+')
    patch(E,'var retour=""','var retour=""\nvar bilan140=[]')
    patch(E,'	archives_libres=lues','''	archives_libres=lues
	bilan140=[]
	var resume=x.get("bilan140",[])
	if resume is Array and resume.size()<=3:
		for ligne in resume:
			if not ligne is String or ligne.length()>96:
				bilan140=[]
				break
			bilan140.append(ligne)''')
    patch(E,'"archives_libres":archives_libres,','"archives_libres":archives_libres,"bilan140":bilan140,')
    patch(L,'	if Time.get_ticks_msec()<copie_jusque:','''	if ecole.bilan140:
		texte.text+="\\n\\nDernière série du relais 140"
		for i in ecole.bilan140.size():texte.text+="\\n%d/3 • "%(i+1)+ecole.bilan140[i]
	if Time.get_ticks_msec()<copie_jusque:''')
    patch(E,'if g.get("modele")!="Qwen 3B"', 'if g.get("modele") not in ["Qwen 3B","Qwen 32B"]')
    patch(E,'if origine not in ["Qwen","Qwen 1,5B","Qwen 3B"]:return false','''if origine not in ["Qwen","Qwen 1,5B","Qwen 3B","Qwen 32B"]:return false
		if origine=="Qwen 32B" and (not poses.has("rythme") or not g.has("idee")):return false''')
    patch(E,'\tvar brut=texte.strip_edges()', '''	if modele=="Qwen 32B" and (not mouvement or nom!="Ahsoka"):return false
	var brut=texte.strip_edges()''')
    patch(E,'var libre=modele=="Qwen 3B"', 'var libre=modele in ["Qwen 3B","Qwen 32B"]')
    patch(E,'\t\tvar poses=Libre.lire(candidat)', '''		if modele=="Qwen 32B" and idee=="":candidat=null
		var poses=Libre.lire(candidat)''')
    patch(E,'return s.serie.nom+" • "+s.serie.modele+" • "+','return s.serie.nom+" • "+("relais 3B" if s.serie.modele=="Qwen 3B" else s.serie.modele)+" • "+')
    patch(L,'func copier_3b():','''var aide140=false

func copier_32b():
	if not ecole.s.autorise() or not ecole.s.diag.verifier68():return
	DisplayServer.clipboard_set(Profils.COMMANDE_32B)
	aide140=true
	copie_jusque=Time.get_ticks_msec()+30000
	texte_gestes()

func copier_3b():
	aide140=false''')
    patch(L,'texte.text=Profils.AIDE+', 'texte.text=(Profils.AIDE_32B if aide140 else Profils.AIDE)+')
    patch(L,'Qwen 3B invente de zéro. Avec le relais 139 chaque essai part de pistes vierges.',
          'Copier 32B active la configuration Cloudflare dans Termux. Le relais 140 peut revenir au 3B à chaque essai.')
    patch(L,'Le 3B choisit aussi', 'Le 32B de Cloudflare ou le 3B local choisit aussi')
    patch(L,'a.bouton(outils_gestes,"Copier 3B",copier_3b,"26516a")','''a.bouton(outils_gestes,"Copier 3B",copier_3b,"26516a")
	a.bouton(outils_gestes,"Copier 32B",copier_32b,"09685e")''')
    duo = Path(__file__).resolve().parent / "duo140"
    for fichier in sorted(duo.glob("*.gd")):
        src["duo140/"+fichier.name] = fichier.read_text()
    patch(E,'var tour=0','''var tour=0
var inventions=preload("res://duo140/Inventions.gd").new()
var scene140=preload("res://duo140/Terrain.gd").new()''')
    patch(E,'	corps.charger()', '	corps.charger()\n	inventions.charger()')
    patch(E,'func sauver():', 'func sauver():\n	inventions.sauver()')
    patch(E,'func _exit_tree():', '''func _exit_tree():
	scene140.vider()
	inventions.sauver()''')
    patch(E,'	if quoi==NOTIFICATION_APPLICATION_PAUSED:', '''	if quoi==NOTIFICATION_APPLICATION_PAUSED:
		inventions.sauver()''')
    patch(E,'	if maintenant>=prochain:', '''	if inventions.sale:inventions.sauver()
	if maintenant>=prochain:''')
    patch(E,'		prochain=maintenant+(10. if programmes.size()==3 else 2.)','''		prochain=maintenant+(10. if programmes.size()==3 else 2.)
	if programmes.size()==3 and maintenant>=inventions.prochain and not inventions.verrou and not get_tree().paused and s.diag.verifier68():
		inventions.avancer(self)''')
    patch(E,'	if not en_combat():return','''	if not en_combat():
		scene140.vider()
		return''')
    patch(E,'		suivi[id]=mem','''		suivi[id]=mem
		scene140.animer(self,c,n,nom)''')
    patch(E,'		if action=="soigner":','''		if scene140.proteger(self,c,n,duo.acteurs[1-i],mem,nom,action):
			mem.avance=false
			get_parent().get_child(1).ordonner134(n,"attendre",programme,false)
			continue
		if action=="soigner":''')
    patch(L,'var theme_cours="Sourire"', 'var theme_cours="Sourire"\n'+(duo/'Apercu.gdpart').read_text())
    patch(L,'	droite.add_child(cours)','''	droite.add_child(cours)
	navigation140=HFlowContainer.new()
	droite.add_child(navigation140)
	a.bouton(navigation140,"‹ Précédent",lire140.bind(-1))
	a.bouton(navigation140,"Suivant ›",lire140.bind(1))
	a.bouton(navigation140,"Dernier",inventions140)''')
    patch(L,'	bouton_gestes.visible=nom=="Ahsoka"','''	bouton_gestes.text="Gestes" if nom=="Ahsoka" else "Inventions"
	lecture140={}''')
    patch(L,'func ouvrir_gestes():','''func ouvrir_gestes():
	if selection!="Ahsoka":
		inventions140()
		return''')
    patch(L,'func journal(on):','''func journal(on):
	navigation140.hide()
	if selection!="Ahsoka" and is_instance_valid(modele):modele.position.y=0.''')
    patch(L,'	if not is_instance_valid(modele) or not source or not ecole.actif or not ecole.autorise() or a.duo117.chaud:return','''	if not is_instance_valid(modele) or not source or not ecole.actif or not ecole.autorise() or a.duo117.chaud:return
	if page=="Inventions":
		jouer140(dt)
		return''')
    patch(L,'	if n!="Code" and (selection!="Ahsoka" or not is_instance_valid(modele)):return','''	if n not in ["Code","Inventions"] and (selection!="Ahsoka" or not is_instance_valid(modele)):return
	navigation140.visible=n=="Inventions"
	if selection!="Ahsoka" and is_instance_valid(modele):modele.position.y=0.
	arc.hide()
	temps=0.''')
    patch(L,'func texte_etude():','''func texte_etude():
	if page=="Inventions":
		fiche140()
		return''')
    return base, {k:v for k,v in src.items() if v!=base.get(k)}

def construire():
    base, src = sources()
    entries = []
    dest = PACKS / NOM
    with ZipFile(dest, "w") as archive:
        def write(path, data):
            archive.writestr(ZipInfo(path), data, compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data = texte.encode()
            if k in base:
                old = digest(base[k].encode())
                entry = dict(path=k, op="legacy", old=old, normalized=old, new=digest(data))
            else:
                entry = dict(path=k, op="write", sha256=digest(data))
            entries.append(entry)
            write("payloads/" + k + ".bin", data)
        uid = "140-cloudflare-" + digest(json.dumps(entries).encode())[:12]
        manifest = dict(id=uid, requires=[PARENT], entries=entries,
                        title="140 • Gestes • Qwen 32B et secours local",
                        summary="Rouvre Godot. Ahsoka • Auto → Gestes → Copier 32B. Compte Workers Free et jeton privé dans Termux. Sans configuration, le 3B reste local.")
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
