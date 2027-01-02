extends SceneTree
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	change_scene_to_file("res://iska/Plage.tscn")
	for i in 12:await process_frame
	var p=current_scene
	if p.ticket:p.stop147("Banc")
	p.plan147=preload("res://iska/Direction150.gd").composer(p,1)
	p.test147=true
	p.variante149=false
	p.demarrer146()
	var m=p.bataille
	var f=m.front
	var flotte=f.flotte151
	var ids=[]
	for i in 570:
		f.avancer(p.armee)
		m.positionner()
		if i%10==0:m.decor.actualiser()
		if i==45:
			assert(flotte.appareils.size()==2 and f.soute[0].descente>0.)
			assert(f.soute[0].depart.distance_to(flotte.appareils[0].position)<2.)
		if i==100:assert(f.poses==30)
		if i==110:f.pertes=24
	assert(f.navette<12. and f.poses==46 and flotte.appareils.size()==4)
	for v in flotte.vols:ids.append(v.id)
	ids.sort()
	assert(ids==[0,1,2,3])
	for a in flotte.appareils:assert(not a.visible and a.get_child_count()==1)
	for u in f.soute+f.renfort:assert(u.vague==0 and f.libre(u.initiale,.4))
	assert(f.tous.size()==553)
	print("FLOTTE_OK ",ids," • ",f.poses," soldats • ",f.navette)
	quit()
