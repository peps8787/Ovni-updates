extends RefCounted

# AVI 1.0, une piste MJPEG, images indépendantes, index idx1.
# Seuls l'index et le JPEG courant restent en mémoire pendant le rendu.
const FPS := 24
const MAX_OCTETS := 64*1024*1024
var flux:FileAccess
var index := PackedInt32Array()
var debut_movi:int
var total:int
var taille:Vector2i

func _tag(nom:String):
	flux.store_buffer(nom.to_ascii_buffer())

func _entiers(champs:Array):
	for valeur in champs:flux.store_32(valeur)

func ouvrir(chemin:String, dimensions:Vector2i, duree:int) -> bool:
	if duree<1 or duree>10 or FileAccess.file_exists(chemin):return false
	taille=dimensions
	total=duree*FPS
	flux=FileAccess.open(chemin,FileAccess.WRITE)
	if not flux:return false
	var tampon := taille.x*taille.y*3
	_tag("RIFF")
	flux.store_32(0)
	_tag("AVI LIST")
	flux.store_32(192)
	_tag("hdrlavih")
	_entiers([56,roundi(1000000.0/FPS),tampon*FPS,0,16,total,0,1,tampon,taille.x,taille.y,0,0,0,0])
	_tag("LIST")
	flux.store_32(116)
	_tag("strlstrh")
	flux.store_32(56)
	_tag("vidsMJPG")
	_entiers([0,0,0,1,FPS,0,total,tampon,0xffffffff,0,0])
	flux.store_16(taille.x)
	flux.store_16(taille.y)
	_tag("strf")
	_entiers([40,40,taille.x,taille.y])
	flux.store_16(1)
	flux.store_16(24)
	_tag("MJPG")
	_entiers([tampon,0,0,0,0])
	_tag("LIST")
	flux.store_32(0)
	debut_movi=flux.get_position()
	_tag("movi")
	return flux.get_error()==OK and debut_movi==220

func ajouter(image:Image) -> bool:
	if not flux or image.get_size()!=taille or index.size()>=2*total:return false
	var jpeg := image.save_jpg_to_buffer(0.90)
	if jpeg.is_empty() or flux.get_position()+jpeg.size()+total*16+32>MAX_OCTETS:return false
	index.append(flux.get_position()-debut_movi)
	index.append(jpeg.size())
	_tag("00dc")
	flux.store_32(jpeg.size())
	flux.store_buffer(jpeg)
	if jpeg.size()%2:flux.store_8(0)
	return flux.get_error()==OK

func terminer() -> bool:
	if not flux or index.size()!=2*total:return false
	var fin := flux.get_position()
	_tag("idx1")
	flux.store_32(total*16)
	for i in total:
		_tag("00dc")
		_entiers([16,index[i*2],index[i*2+1]])
	var longueur := flux.get_position()
	if flux.get_error()!=OK or longueur!=fin+8+total*16:return false
	flux.seek(debut_movi-4)
	flux.store_32(fin-debut_movi)
	flux.seek(4)
	flux.store_32(longueur-8)
	flux.flush()
	var ok := flux.get_error()==OK and flux.get_length()==longueur
	fermer()
	return ok

func fermer():
	if flux:flux.close()
	flux=null
