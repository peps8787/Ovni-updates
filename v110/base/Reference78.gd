extends RefCounted

const MAX_FICHIER := 12*1024*1024
const MAX_PIXELS := 16000000

func _u16(b:PackedByteArray, n:int) -> int:
	return b[n]*256+b[n+1]

func dimensions(b:PackedByteArray) -> Vector2i:
	if b.size()<24:return Vector2i.ZERO
	if b.slice(0,8).hex_encode()=="89504e470d0a1a0a" and b.slice(12,16).get_string_from_ascii()=="IHDR":
		if _u16(b,16) or _u16(b,20):return Vector2i.ZERO
		return Vector2i(_u16(b,18),_u16(b,22))
	if _u16(b,0)!=0xffd8:return Vector2i.ZERO
	var i:=2
	while i+9<b.size() and b[i]==255:
		if b[i+1]==255:
			i+=1
			continue
		var taille:=_u16(b,i+2)
		if taille<2 or i+2+taille>b.size():break
		if b[i+1] in [192,193,194] and taille>=8:
			return Vector2i(_u16(b,i+7),_u16(b,i+5))
		if b[i+1] in [217,218]:break
		i+=taille+2
	return Vector2i.ZERO

func lire(chemin:String) -> Image:
	# Seul le sélecteur fournit un chemin. Aucun chargement de ressource Godot.
	if not chemin.is_absolute_path() or chemin.begins_with("res://") or chemin.contains(".."):return null
	if chemin.get_extension().to_lower() not in ["jpg","jpeg","png"]:return null
	var courant:=ProjectSettings.globalize_path(chemin)
	while courant.get_base_dir()!=courant:
		var parent:=courant.get_base_dir()
		var dir:=DirAccess.open(parent)
		if dir and dir.is_link(courant.get_file()):return null
		courant=parent
	var f:=FileAccess.open(chemin,FileAccess.READ)
	if not f or f.get_length()>MAX_FICHIER:return null
	var b:=f.get_buffer(f.get_length())
	f.close()
	var d:=dimensions(b)
	if mini(d.x,d.y)<1 or maxi(d.x,d.y)>8192 or d.x*d.y>MAX_PIXELS:return null
	var im:=Image.new()
	var erreur:=im.load_png_from_buffer(b) if b[0]==137 else im.load_jpg_from_buffer(b)
	if erreur!=OK or im.get_size()!=d:return null
	im.convert(Image.FORMAT_RGBA8)
	var facteur:=minf(1.0,1920.0/maxi(d.x,d.y))
	if facteur<1.0:im.resize(maxi(1,roundi(d.x*facteur)),maxi(1,roundi(d.y*facteur)),Image.INTERPOLATE_BILINEAR)
	return im

func palette(source:Image) -> Color:
	var miniature:=source.duplicate() as Image
	miniature.resize(32,32,Image.INTERPOLATE_BILINEAR)
	var poids:={}
	var tons:={}
	for y in 32:
		for x in 32:
			var c:=miniature.get_pixel(x,y)
			var cle:=int(c.h*16)%16
			var w:=c.a*(0.05+c.s*c.s)*(.15+c.v)
			poids[cle]=poids.get(cle,0.0)+w
			tons[cle]=tons.get(cle,Color(0,0,0,0))+c*w
	var dominant:int=poids.find_key(poids.values().max())
	if poids[dominant]<0.001:return Color("45bed4")
	var choix:Color=tons[dominant]/float(poids[dominant])
	choix.a=1
	return choix
