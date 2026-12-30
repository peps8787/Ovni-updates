extends SceneTree
# Exécuter uniquement sur un profil d'essai vide.
const P=preload("res://ovni/Pilotage121.gd")
class R:
	const ACTIONS=["garde","assaut"]
	func risque(_s,_a):return .5
func _initialize():
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=24000
	wav.data=FileAccess.get_file_as_bytes("res://play/Echo121L.dat")
	assert(is_equal_approx(wav.get_length(),5.))
	var p=P.new()
	assert(not FileAccess.file_exists(p.MEMOIRE_AUDIO121L))
	p.entendre121l(wav)
	assert(p.signal121l==0.)
	p.associer121l(0.,0,0,4.)
	assert(p.sons121l.is_empty())
	p.entendre121l(wav)
	p.associer121l(0.,0,0,20.)
	p.entendre121l(wav)
	assert(p.signal121l==0.)
	p.associer121l(.8,2,1,20.)
	p=P.new()
	p.entendre121l(wav)
	assert(p.signal121l>.2)
	var debut:float=p.signal121l
	var s:={"pv":75.,"energie":60.,"groupe":1,"ennemis":2,"amis":2}
	p.percevoir(R.new(),s,3.,false,0.)
	assert(s.son121L==debut and p.delta121l>0.)
	p.choisir("Action",{"assaut":.1,"garde":.2})
	assert(p.mesures121l==1)
	p.associer121l(0.,0,0,20.)
	p.entendre121l(wav)
	assert(p.signal121l<debut)
	wav.data=PackedByteArray([0,5,0,1])
	p.entendre121l(wav)
	assert(p.signal121l==0.)
	print("ECOUTE_OK ",p.exporter121l())
	quit()
