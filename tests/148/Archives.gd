extends SceneTree
# Archiver une partie 147 dans un profil de test. Vérifier l'interruption
# d'un nouveau banc, le mode original et le chargement du plan sans Termux.
func _initialize():run.call_deferred()

func ouvrir():
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 12:await process_frame
	current_scene.find_child("Iska145",true,false).pressed.emit()
	for i in 12:await process_frame
	return current_scene

func run():
	if OS.get_environment("TEST_DUO")!="1" or FileAccess.file_exists("user://iska147.cfg"):
		quit(2)
		return
	var paire=[[5,65,4,8,2,3],[-5,85,2,7,3,4]]
	var plan={"nom":"Archives","renfort":18,"vagues":[paire,paire,paire]}
	var cfg=ConfigFile.new()
	cfg.set_value("iska","plan",plan)
	cfg.set_value("iska","meilleur",plan)
	cfg.set_value("iska","score",3400)
	assert(cfg.save("user://iska147.cfg")==OK)
	var empreinte=FileAccess.get_sha256("user://iska147.cfg")
	var p=await ouvrir()
	assert(p.plan147==plan and not p.essai.disabled and not p.relief148)
	var base=preload("res://iska/Front146.gd").new()
	base.reunir(p.armee)
	p.fixes148=base.obstacles.duplicate()
	var nouveau=plan.duplicate(true)
	nouveau.merge({"intention":"Couvrir le centre","abris":[[0,2,2,1,1,2],[8,2,2,2,2,1]],"groupes":[70,105],"regles":[[0,0,2,80,3,7],[1,1,0,0,2,3]]})
	p.ticket="a".repeat(32)
	p.essayer148(nouveau)
	assert(p.simulation and p.apercu148 and p.deplaces148>0)
	var f=p.simulation
	f.avancer(p.armee)
	assert(f.ordres[0][4]==7 and f.ordres[1][3]==3 and f.declenchees.size()==2)
	assert(f.plan.vagues[0][0][4]==2 and f.plan.vagues[0][1][3]==7)
	p.creation.pressed.emit()
	assert(not p.simulation and not p.ticket and not p.apercu148 and not p.relief148)
	assert(FileAccess.get_sha256("user://iska147.cfg")==empreinte and p.plan147==plan)
	p.essai.pressed.emit()
	assert(p.bataille.front.plan==plan and p.bataille.front.compte[0]==120)
	p=await ouvrir()
	p.plan147=nouveau
	p.afficher148(nouveau)
	assert(p.relief148)
	p.jouer.pressed.emit()
	assert(p.bataille.front.plan.is_empty() and not p.relief148)
	assert(p.bataille.front.obstacles.size()==base.obstacles.size())
	assert(FileAccess.get_sha256("user://iska147.cfg")==empreinte)
	print("ARCHIVES_OK • plan 147, règles des deux camps, STOP au banc, sauvegarde intacte et mission originale sans abris")
	quit()
