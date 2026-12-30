extends SceneTree
func _initialize():run.call_deferred()

func run():
	await process_frame
	set_meta("temple_v9",true)
	var max_ecart=0.
	var max_glisse=0.
	var nb=0
	var tirs=0
	for script in [preload("res://characters/Clone.gd"),preload("res://origine119/characters/Clone.gd")]:
		var c=script.new()
		root.add_child(c)
		c.is_rex=true
		c.setup(101)
		c.set_process(false)
		c._process(.1)
		var rex=c.get_node("CapitaineRex")
		assert(rex.os and rex.os.get_bone_count()>=13)
		print("Arme ",c.parts[13].get_aabb()," Joints ",rex.os.get_bone_count())
		for cycle in 5:
			c.walking=cycle in [1,2,4]
			c.running=cycle in [2,4]
			var pire=0.
			for i in 96:
				c.aim_time=.54 if cycle>=3 else 0.
				c.aim_pitch=sin(i*TAU/96.)*.68
				c.recoil=1. if i%20==0 else c.recoil
				if i==46:c.reflexe_rex=.84
				c._process(1./60.)
				if cycle>=3 and i%20==0:
					var but=c.to_global(Vector3(0,1.42+sin(i)*3.,8.))
					var origin=c.paire121r.tirer(but)
					var main_tir=c.paire121r.dernier
					assert(main_tir==tirs%2)
					var pistolet=c.paire121r.armes[main_tir]
					assert(origin.is_equal_approx(pistolet.to_global(c.paire121r.SORTIE)))
					assert(pistolet.global_basis.z.normalized().dot(origin.direction_to(but))>.9999)
					tirs+=1
				rex._process(1./60.)
				var nuque=Vector3(0,1.67,.037)
				assert((rex.os.get_bone_pose(rex.joints.segment1)*nuque).distance_to(c.parts[0].transform*nuque)<.00001)
				c.paire121r._process(1./60.)
				assert(not c.parts[13].visible and c.paire121r.visible and c.paire121r.armes.size()==2)
				for cote in [-1.,1.]:
					var k:=6 if cote<0. else 8
					var haut=rex.os.get_bone_pose(rex.joints["segment"+str(k)])
					var bas=rex.os.get_bone_pose(rex.joints["segment"+str(k+1)])
					var coude=Vector3(.279*cote,1.208,.025)
					var main=Vector3(.279*cote,.849,.049)
					var epaule=Vector3(.252*cote,1.539,0)
					var grip=c.paire121r.armes[0 if cote<0. else 1].position
					assert(haut.is_finite() and bas.is_finite())
					assert(haut.is_equal_approx(c.parts[k].transform) and bas.is_equal_approx(c.parts[k+1].transform))
					max_ecart=maxf(max_ecart,(haut*coude).distance_to(bas*coude))
					max_ecart=maxf(max_ecart,(haut*epaule).distance_to(c.parts[0].transform*epaule))
					pire=maxf(pire,(bas*main).distance_to(grip))
					nb+=1
			print("CYCLE ",cycle," écart max main ",pire)
			max_glisse=maxf(max_glisse,pire)
		c.free()
	print("BRAS ",nb," coudes et épaules ",max_ecart," main ",max_glisse)
	assert(max_ecart<.0001 and max_glisse<.005)
	print("BRAS_OK tirs alternés ",tirs)
	quit()
