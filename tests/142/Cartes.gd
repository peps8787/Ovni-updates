extends SceneTree
# Un profil temporaire, la vraie galerie, la vraie liaison et le monde physique.
func _initialize():run.call_deferred()

func attendre(s,n):
	var fin=Time.get_ticks_msec()+18000
	s.set_process(true)
	while s.g.cartes.size()<n and Time.get_ticks_msec()<fin:
		await create_timer(.08).timeout
	s.set_process(false)
	assert(s.g.cartes.size()==n,s.etat)
	assert(s.cartes141.ticket=="")
	s.vue.actualiser_etat()
	return s.g.active

func immersion(s,p):
	assert(s.vue.relief and s.vue.version==p and not s.vue.test.disabled)
	assert(p.origine141 in s.vue.alerte.text)
	assert(s.vue.libre130.visible)
	s.vue.libre130.pressed.emit()
	var monde=s.vue.immersion
	assert(monde and not monde.jeu.visite)
	var t=monde.terrain
	for i in 180:
		if t.pret:break
		await physics_frame
	assert(t.pret and not t.anomalies and t.solides.size()==p.volumes141.size()+1)
	for i in p.volumes141.size():
		var a=p.volumes141[i]
		var b=t.solides["v%d"%i][0]
		assert(b is StaticBody3D and b.get_child(0) is CollisionShape3D)
		assert(b.position.is_equal_approx(Vector3(a[0]+a[2]*.5,a[5]+a[4]*.5,a[1]+a[3]*.5)))
	# Le calcul du maillage et sa synchronisation avec le serveur physique
	# sont asynchrones. Attendre la publication effective du chemin.
	var carte=t.region.get_navigation_map()
	var dest=monde.jeu.but()
	var chemin=PackedVector3Array()
	var arrivee=t.point(dest.x,dest.y)
	for i in 180:
		await physics_frame
		if NavigationServer3D.map_get_iteration_id(carte)==0:continue
		chemin=NavigationServer3D.map_get_path(carte,t.point(p.depart[0],p.depart[1]),arrivee,true)
		if chemin.size()>=2 and chemin[-1].distance_to(arrivee)<1.:break
	assert(chemin.size()>=2 and chemin[-1].distance_to(arrivee)<1.,str(chemin))
	print("IMMERSION_OK • ",p.nom," • ",p.origine141," • ",p.volumes141.size()," volumes • ",t.region.navigation_mesh.get_polygon_count()," polygones • arrivée accessible")
	monde.fermer()
	await process_frame

func run():
	if OS.get_environment("TEST_DUO")!="1" or not OS.get_environment("CLE_BANC"):
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	for i in 36:await process_frame
	d.ouvrir109()
	for i in 22:await process_frame
	var s=root.get_node("ExamenLibre127")
	assert(s.g.get("studio131") and s.autorise())
	s.set_process(false)
	var a=s.a
	a.set_process(false)
	a.cle_i=FileAccess.get_file_as_string(OS.get_environment("CLE_BANC"))
	a.termux121h=true
	a.source121i="121h"
	a.auto121i=true
	a.duo117.ancien_relais=false
	var hors_combat=a.hors_combat
	s.repos130h=0
	d.choix71=false
	s.ouvrir()
	assert(s.vue.visible and not s.g.pause and s.g.cartes.is_empty())
	var c=s.cartes141
	s.pause()
	s.cycle()
	assert(not c.ticket and s.g.pause)
	s.pause()
	a.auto121i=false
	s.cycle()
	assert(not c.ticket)
	a.auto121i=true
	a.hors_combat=func():return false
	s.cycle()
	assert(not c.ticket)
	a.hors_combat=hors_combat
	assert(c.attente(s)=="",c.attente(s))
	var p=await attendre(s,1)
	assert(p.origine141=="GPT-OSS 120B" and p.motif141=="" and p.volumes141[4][5]==5)
	s.cycle()
	assert(not c.ticket and "prochaine carte" in s.etat)
	var variante=p.volumes141.duplicate(true)
	variante.reverse()
	for v in variante:
		v[0]+=1
		v[7]=30
	assert(c.meme_plan(s.g,variante))
	var bidon={"nom":"Ile","mode":"atteindre","taille":[42,40],"depart":[1,2],"but":[31,29],"ennemis":[[8,14]],"volumes":variante}
	assert("trop proche" in c.construire(s.g,bidon,"GPT-OSS 120B","").erreur)
	bidon.nom="nom|ici"
	assert(c.construire(s.g,bidon,"GPT-OSS 120B","").has("erreur"))
	bidon.nom="Ilot"
	bidon.volumes[0][4]=-1
	assert(c.construire(s.g,bidon,"GPT-OSS 120B","").has("erreur"))
	await immersion(s,p)
	s.vue.lancer131.pressed.emit()
	var q=await attendre(s,2)
	assert(q.origine141=="Qwen 3B" and q.motif141=="quota")
	await immersion(s,q)
	var copie=preload("res://atelier128/Galerie.gd").new()
	copie.ouvrir()
	assert(not copie.erreur and copie.cartes.size()==2 and copie.active.volumes141==q.volumes141)
	assert(not a.cle_i in JSON.stringify(copie.journal))
	s.vue.lancer131.pressed.emit()
	for i in 120:
		if c.lecture:break
		await process_frame
	assert(c.lecture)
	s.pause()
	assert(not c.ticket and not is_instance_valid(s.req))
	await create_timer(.4).timeout
	assert(s.g.cartes.size()==2 and s.g.pause)
	s.vue.fermer()
	print("CARTES_OK • création autonome, liaison signée, doublon décalé, secours, relecture, pause et déconnexion")
	quit()
