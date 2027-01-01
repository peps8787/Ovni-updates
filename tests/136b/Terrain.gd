extends SceneTree
# Arène plane sans adversaires. L'alliée, son modèle et le banc tactique sont réels.
class Arene extends Node3D:
	var manual=self
	var walker=self
	var pilot=self
	var duo={"actif":false}
	var actions={"moving":true,"shots":[]}
	var temple_v9=true
	var finished=false
	var frozen=false
	var visite92=false
	func ground_at(_jeu,_position,_hauteur):return 0.

class Chef extends Node3D:
	var rendu=false
	var suspendue=false
	var conclu=false
	var pacifique=false
	var vie=100.
	var autonomie="Libre"
	var jeu
	var cap=0.
	var menace
	func permis():return not pacifique
	func autorise(_p):return true
	func hostile(_u):return false
	func plat(v):return Vector3(v.x,0,v.z)

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.rng.seed=177
	for i in 35:await process_frame
	var s=e.s
	var service=e.get_parent().get_child(3)
	var jeu=Arene.new()
	var c=Chef.new()
	root.add_child(jeu)
	jeu.add_child(c)
	c.jeu=jeu
	c.set_physics_process(true)
	d.corps70=c
	s.pause()
	assert(s.g.pause and e.en_combat())
	service._physics_process(.016)
	var alliee=service.alliee
	assert(is_instance_valid(alliee) and alliee.programme==e.code("Ahsoka"))
	var t=e.terrain
	e.maintenant=10.
	t.pas(e,30)
	e.maintenant=14.
	t.pas(e,30)
	assert(t.candidat)
	e.maintenant=14.3
	t.pas(e,30)
	assert(t.tests==1 and "Combat local" in e.faits.back())
	print("COMBAT ",e.faits.back())
	assert("9 FPS" in t.pas(e,9))
	c.autonomie="Défendre"
	assert("Libre ou Menaces" in t.pas(e,30))
	c.autonomie="Menaces"
	jeu.frozen=true
	assert("Opération en pause" in t.pas(e,30))
	jeu.frozen=false
	s.pause()
	s.pause()
	service._physics_process(.016)
	assert(service.alliee==alliee and s.g.pause)
	s.suspendu=true
	service._physics_process(.016)
	assert(not service.alliee and not e.en_combat())
	s.suspendu=false
	d.corps70=null
	jeu.queue_free()
	d.stop()
	print("TERRAIN_OK")
	quit()
