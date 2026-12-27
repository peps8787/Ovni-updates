extends RefCounted
# Questions fermées sur les API installées. On cherche la méthode, on ne l’appelle jamais.
const COURS := [
	["GDScript","String","strip_edges","trim","Supprimer les blancs aux extrémités."],
	["Objets","Object","is_class","instanceof","Vérifier le type natif d’une instance."],
	["États","AnimationNodeStateMachinePlayback","travel","switch_state","Rejoindre un état connecté."],
	["Navigation 3D","NavigationAgent3D","get_next_path_position","get_next_location","Suivre le chemin en Godot 4."],
	["Collisions","PhysicsBody3D","test_move","can_move_to","Sonder une course sans déplacer le corps."],
	["Squelette","Skeleton3D","find_bone","get_bone_index","Retrouver un os par son nom."],
	["IA","RayCast3D","is_colliding","has_hit","Contrôler la ligne de vue."],
	["CPU et GPU","Performance","get_monitor","get_gpu_fps","Mesurer le temps de physique ou les appels de rendu."],
	["Mémoire","Node","queue_free","destroy","Libérer le nœud en fin d’image."],
	["Procédural","RandomNumberGenerator","randi_range","randint","Borner un entier issu du générateur local."],
	["Architecture","Object","connect","add_listener","Relier un signal et un récepteur."],
	["Débogage","Script","can_instantiate","can_compile","Vérifier un script de confiance déjà chargé."],
	["Tests","SceneTree","quit","exit","Renvoyer le code de sortie au banc de tests."]
]
const COMPOSANTS := [
	["Déplacement adaptatif","Autonomie107.chemin + anticipation + historique des blocages","Comparer le temps d’accès et les collisions sur trois graines."],
	["Sentinelle","Personnage78.creer + capsule + AnimationPlayer","Vérifier les pistes et la collision dans une scène séparée."],
	["Décor","Decor78.installer + Plan78.preparer","Contrôler les entrées, la visibilité et les chemins."],
	["Cinématique","Camera3D + AnimationPlayer + signaux","Tester STOP et restaurer la caméra après interruption."],
	["Profilage","Performance.get_monitor + mémoire + Optimiser","Comparer des trajets identiques en alternant OFF et ON."]
]

static func disponible(c: Array, nom: String) -> bool:
	if c[1]=="String":
		# String est un type intégré, pas une classe Object.
		return nom=="strip_edges" and "  a ".strip_edges()=="a"
	return ClassDB.class_has_method(c[1],nom)

static func reviser(m) -> String:
	var d: Dictionary = m.d
	var indice := 0
	var priorite := INF
	for i in COURS.size():
		var l: Dictionary = d.lecons.get(COURS[i][0],{})
		var rang := -10000.0 if l.is_empty() else float(l.derniere)+mini(l.suite,3)*5.0
		if rang<priorite:
			indice=i
			priorite=rang
	var c: Array = COURS[indice]
	var stats: Dictionary = d.lecons.get(c[0],{"essais":0,"ok":0,"suite":0,"derniere":0})
	# Comparer les deux hypothèses à l’API effective, sans fabriquer un premier échec.
	var present := disponible(c,c[2])
	var conflit := disponible(c,c[3])
	var ok := present and not conflit
	d.revisions += 1
	stats.essais += 1
	stats.ok += int(ok)
	stats.suite = stats.suite+1 if ok else 0
	stats.derniere = d.revisions
	d.lecons[c[0]] = stats
	m.sauver()
	var s := "%s   /   %s\n%s.%s   •   "%[c[0],c[4],c[1],c[2]]
	if not ok: return s+"paire ambiguë ou obsolète. À réviser."
	return s+"méthode vérifiée.\nÉcarter "+c[3]+".\nContrôles réussis • %d / %d"%[stats.ok,stats.essais]

static func bibliotheque(d: Dictionary) -> Array:
	var liste := []
	for i in d.creations: liste.append(COMPOSANTS[int(i)])
	return liste

static func combiner(m) -> String:
	var i: int = m.d.creations.size()
	if i>=COMPOSANTS.size(): return "Les cinq fiches sont déjà dans la bibliothèque."
	m.d.creations.append(i)
	m.sauver()
	return "Fiche ajoutée • "+"\n".join(COMPOSANTS[i])

static func personnage() -> String:
	# Constructeur livré et vérifié par Guardian. Aucun script généré dans la scène.
	var robot = preload("res://ovni/Personnage78.gd").new().creer(
		{"role":"Sentinelle","cape":true,"baton":true,"epee":false},Color("138e86"))
	var scene := PackedScene.new()
	var ok := scene.pack(robot)==OK
	robot.free()
	if not ok: return "Assemblage impossible."
	for i in range(1,9):
		var chemin := "user://Sentinelle109_%d.tscn"%i
		if FileAccess.file_exists(chemin): continue
		if ResourceSaver.save(scene,chemin)!=OK: return "Écriture impossible."
		return "Prototype 3D de la sentinelle créé hors du jeu • "+chemin
	return "Huit prototypes déjà présents. Aucun fichier remplacé."
