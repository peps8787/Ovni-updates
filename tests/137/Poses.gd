extends SceneTree
# Sans scène ni profil du joueur. Les pistes doivent fonctionner à partir de {}.
const Libre=preload("res://ahsoka135/Mouvement.gd")

func _initialize():
	# Tracé compact tel que le modèle le renvoie, dans sa propre échelle.
	var dessin={"avant":[[10,0,-20,40],[15,0,-30,50]],"apres":[[14,0,-30,50],[15,0,-30,50]],"duree":50,"impact":45}
	var trace=Libre.compiler(JSON.parse_string(JSON.stringify(dessin)))
	assert(trace.poses.size()==5 and trace.poses[2][0]==45 and trace.duree==50)
	dessin.avant[1]=[0,0,0,61]
	assert(not Libre.compiler(dessin))
	dessin.avant=[[0,0,0,0],[0,0,0,0]]
	dessin.apres=dessin.avant
	assert(not Libre.compiler(dessin))
	var rng=RandomNumberGenerator.new()
	rng.seed=177
	var dates={}
	var durees={}
	for i in 1000:
		var creation=Libre.new().inventer(rng)
		for nom in Libre.PISTES:
			var p=creation.pistes[nom]
			if not Libre.valide(p,nom):
				printerr("INVALIDE ",i," ",nom," ",p)
				quit(1)
				return
			for t in [0.,.09,.55,.72,1.]:
				var pose=creation.echantillon(nom,t)
				for k in range(1,pose.size()):
					assert(is_finite(pose[k]) and pose[k]>=Libre.MINIMUM[k] and pose[k]<=Libre.MAXIMUM[k])
			if nom!="frappe":assert(creation.echantillon(nom,0.)==creation.echantillon(nom,1.))
		var frappe=creation.pistes.frappe
		dates[str(frappe.poses.map(func(l):return l[0]))]=true
		durees[frappe.duree]=true
		var v={}
		creation.jouer(v,0.,0.,0.,1.,.51,0,0.)
		var miroir={}
		creation.jouer(miroir,0.,0.,0.,1.,.51,1,0.)
		for cle in ["haut","avant","lame"]:
			var axe=v[cle+".L"]
			assert(axe.is_normalized() and miroir[cle+".R"].is_equal_approx(Vector3(-axe.x,axe.y,axe.z)))
		var copie=Libre.new()
		assert(copie.lire(JSON.parse_string(JSON.stringify(creation.donnees()))))
		assert(copie.source()==creation.source())
	assert(dates.size()>100 and durees.size()>10)
	print("POSES_OK • 1 000 créations • ",dates.size()," chronologies • ",durees.size()," durées de frappe")
	quit()
