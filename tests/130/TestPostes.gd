extends SceneTree
class Unite:
	var global_position=Vector3(0,0,6)
	var health=8
class Terrain:
	func blocked(_a,_b):return false
class Corps:
	var global_position=Vector3.ZERO
	var cibles108=[]
	var obstacles_r=[0,0,0,0,0]
	var sante_r=[8,8,8,8,8]
	var classe_r=[]
	var plan108="protection"
	var interieur108=true
	var jeu={"manual":Terrain.new()}
	func autorise(_v):return true
	func consigne_r(i,_v):classe_r[i].ordres+=1
func _initialize():
	var src=FileAccess.get_file_as_string("res://ovni/Atelier109.gd")
	var sc=GDScript.new()
	sc.source_code="""extends RefCounted
var poste_r=3
var memoire={"d":{"ecole":{}}}
func relever_r():return {}
func profil_r(_fait):return [0,0,0,4,4,4]
"""+src.substr(src.find("const PAS_R"),src.find("var poste_r")-src.find("const PAS_R"))+src.split("const REACTIONS_R")[1].get_slice("\n",0).insert(0,"const REACTIONS_R")+"\n"+src.substr(src.find("func programme_r"),src.find("func relever_r")-src.find("func programme_r"))
	assert(sc.reload()==OK)
	var a=sc.new()
	var p=load("res://atelier128/Postes130j.gd").new()
	var c=Corps.new()
	a.memoire.d.ecole["1"]={"etat":"proposée","profil":[14,32,206,0,1,2],"mode":2,"vitesse":200}
	for i in 5:
		c.cibles108.append(Vector3.ONE)
		c.classe_r.append({"ordres":1})
		p.preparer(a,i)
		p.appliquer(c,i,Unite.new(),Vector3.FORWARD)
		assert(c.cibles108[i]!=Vector3.ONE and c.classe_r[i].ordres==1)
	assert(a.poste_r==3 and p.ordres==[1,1,1,1,1])
	p.programmes.clear()
	a.memoire.d.ecole["1"].etat="retirée"
	p.preparer(a,0)
	assert(p.programmes.is_empty())
	print("POSTES_OK ",c.cibles108)
	p.free()
	quit()
