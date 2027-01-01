extends RefCounted

static func tourner(m,indices,centre,rot):
	var t=Transform3D(rot,centre-rot*centre)
	for i in indices:m.segments[i].transform=t*m.segments[i].transform

static func os(m,id,rot):
	var base=(m.racine*m.sk.get_bone_global_pose(id)).basis.orthonormalized()
	var delta=(base.inverse()*rot*base).get_rotation_quaternion()
	m.sk.set_bone_pose_rotation(id,(m.sk.get_bone_pose_rotation(id)*delta).normalized())

# Le moteur 117 a déjà remis le squelette en pose neutre à cette image.
static func duo(m,p):
	if not p:return
	var w=p[0]
	var pli=p[1]*w*.83
	var buste=Basis.from_euler(Vector3((p[2]*.28+p[1]*.43)*w,p[3]*.50*w,-p[2]*.11*w))
	var tete=Basis.from_euler(Vector3(-.25*pli,p[4]*w*.77,0.))
	var bas=.9*(1.-cos(pli))
	if m.soldat:
		for i in 2:
			var j=4 if i==0 else 2
			var hanche=m.pivot(6+i).origin
			var genou=m.segments[j].transform*(m.PIVOTS[6+i]+Vector3(0,-.45,0))
			tourner(m,[j+1],genou,Basis(Vector3.RIGHT,2.*pli))
			tourner(m,[j,j+1],hanche,Basis(Vector3.RIGHT,-pli))
		tourner(m,[1],m.pivot(0).origin,tete)
		tourner(m,m.GROUPES[1],m.pivot(1).origin,buste)
		for j in 14:
			if j not in [10,11]:m.segments[j].position.y-=bas
	else:
		var pied=m.sk.find_bone("CC_Base_L_Foot_06")
		var autre=m.sk.find_bone("CC_Base_R_Foot_022")
		if pied<0 or autre<0 or m.sk.find_bone("CC_Base_L_Calf_05")<0 or m.sk.find_bone("CC_Base_R_Calf_020")<0:return
		for i in 2:
			var tibia=m.sk.find_bone("CC_Base_L_Calf_05" if i==0 else "CC_Base_R_Calf_020")
			os(m,m.articulations[6+i],Basis(Vector3.RIGHT,-pli))
			os(m,tibia,Basis(Vector3.RIGHT,2.*pli))
			os(m,pied if i==0 else autre,Basis(Vector3.RIGHT,-pli))
		var a=(m.racine*m.sk.get_bone_global_pose(pied)).origin
		var b=(m.racine*m.sk.get_bone_global_pose(autre)).origin
		m.position.y=clampf(.085-minf(a.y,b.y),-.45,.05)
		os(m,m.articulations[1],buste)
		os(m,m.articulations[0],tete)
	for i in 2:
		var k=1. if i==0 else -1.
		var j=5+4*i
		var epaule=Basis.from_euler(Vector3(-p[j]*1.12,p[j+1]*k*.55,p[j+1]*k*.48)*w)
		var coude=Basis.from_euler(Vector3(-p[j+2]*.74,p[j+3]*.42*k,0.)*w)
		if m.soldat:
			var main=[9] if i==0 else [7,13]
			tourner(m,main,m.pivot(4+i).origin,coude)
			tourner(m,[8,9] if i==0 else [6,7,13],m.pivot(2+i).origin,epaule)
		else:
			os(m,m.articulations[2+i],epaule)
			os(m,m.articulations[4+i],coude)
	for k in m.modules:m.modules[k][0].transform=m.pivot(k)*m.modules[k][1]
