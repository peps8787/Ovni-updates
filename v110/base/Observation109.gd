extends RefCounted
# Capteurs passifs. Les noms et les faits viennent exclusivement du jeu.
signal termine(bilan: Dictionary)
const MAX_FAITS := 48
const INDICES := ["defense", "ordre", "attaque", "blocage", "trajet", "frappe", "pistolet"]
const MOTIFS := {
	"defense": "Le tir a croisé ma lame pendant un assaut. J’avais la réserve et le droit de combattre. La règle exigeait la garde.",
	"ordre": "Un soldat a pris son poste de flanc avant la fin des renforts, avec moins de cinq équipiers. Attendre reste une hypothèse.",
	"attaque": "J’ai subi un impact dans les deux secondes après le début de l’assaut, avant toute touche observée. Départ trop tôt à vérifier.",
	"blocage": "J’ai changé de côté après un blocage ou un détour prolongé.",
	"trajet": "La progression mesurée vers le but précédent ne dépassait pas 15 cm.",
	"frappe": "L’arc du sabre s’est terminé sans touche confirmée.",
	"pistolet": "Le pistolet a manqué sa cible ou les dégâts n’ont pas été confirmés."
}
var faits := []
var compte := {}
var erreurs := {}
var temps := 0.0
var action := ""
var allies := 0
var ennemis := 0
var assaut := -10.0
var ordonne := false
var pertes := 0
var choix := 0
var image := 0
var minimum := 100
var max_phys_us := 0
var pic_mio := 0
var fps := 0
var mesures := 0
var plus_tard := 1.0
var clos := false

func noter(type: String, corps, details := {}) -> void:
	if clos: return
	compte[type] = int(compte.get(type, 0)) + 1
	var fait := {"ms":roundi(temps*1000), "type":type, "zone":corps.savoir.zone,
		"action":corps.action, "pv":roundi(corps.vie), "energie":roundi(corps.energie),
		"amis":allies, "ennemis":ennemis, "groupe":corps.effectif108, "details":details}
	if type in INDICES and not erreurs.has(type):
		erreurs[type] = fait
	if faits.size() == MAX_FAITS: faits.pop_front()
	faits.append(fait)

func decision(corps, nombre: Vector2i) -> void:
	choix += 1
	allies = nombre.x
	ennemis = nombre.y
	if action == corps.action: return
	if corps.action == "assaut": assaut = temps
	else: assaut = -10.0
	action = corps.action
	noter("decision", corps, {"danger":corps.danger})

func avancer(dt: float, corps) -> void:
	temps += dt
	if temps < plus_tard: return
	plus_tard = temps + 1.0
	var frame := Engine.get_process_frames()
	if frame == image: return
	image = frame
	# Un échantillon de la dernière mesure moteur, et non un profil GPU.
	fps += maxi(0, Engine.get_frames_per_second())
	mesures += 1
	pic_mio = maxi(pic_mio, int(OS.get_static_memory_usage()/1048576.0))
	max_phys_us = maxi(max_phys_us, roundi(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1e6))
	if corps.vie < minimum: minimum = roundi(corps.vie)

func tir(corps, avant: float, distance: float) -> void:
	minimum = mini(minimum, roundi(corps.vie))
	var d := {"avant":roundi(avant), "apres":roundi(corps.vie), "lame_mm":roundi(distance*1000)}
	# distance négative si aucune vérification légitime n’était possible.
	if corps.action == "assaut" and distance >= 0.0 and distance < 0.37:
		d["sabre_visible"]=true
		d["combat_permis"]=true
		noter("defense", corps, d)
	noter("impact", corps, d)
	if corps.action == "assaut" and temps-assaut <= 2.0:
		noter("attaque", corps, {"avant":roundi(avant),"depuis_ms":roundi((temps-assaut)*1000)})
		assaut = -10.0

func arme(corps, nom: String, succes: bool) -> void:
	if succes: assaut = -10.0
	noter(nom+"_ok" if succes else nom, corps)

func poste(corps, place: int) -> void:
	if ordonne: return
	ordonne = true
	var a = corps.appui
	var attente := 0
	if a and is_instance_valid(a.navette) and not a.navette.is_queued_for_deletion():
		attente = clampi(6-a.livres, 0, 6)
	var tot: bool = corps.plan108 == "flancs" and attente > 0 and corps.effectif108 < 5
	noter("ordre" if tot else "formation", corps, {"plan":corps.plan108,"poste":place,"attendus":attente})

func perte(corps, place: int, avant: int) -> void:
	pertes += 1
	noter("perte", corps, {"poste":place,"plan":corps.plan108,"effectif_precedent":avant})

func finir(corps, gagne: bool) -> void:
	if clos: return
	clos = true
	termine.emit({"victoire":gagne, "pv":roundi(corps.vie), "minimum":minimum,
		"pertes":pertes, "choix":choix, "ms":roundi(temps*1000), "faits":faits, "compte":compte,
		"erreurs":erreurs, "fps":roundi(float(fps)/mesures) if mesures else -1, "mesures":mesures,
		"phys_us":max_phys_us, "mio":pic_mio, "max_groupe":corps.cahier.pic108})
