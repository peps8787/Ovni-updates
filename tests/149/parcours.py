"""Reprendre les commandes tactiles du parcours 146 sur la variante 149."""
from pathlib import Path
import subprocess
import sys
import os
ici = Path(__file__).resolve().parent
pilote = (ici.parent/"146/Mission.gd").read_text()
pilote = pilote.replace("p.jouer.pressed.emit()", "p.bouton149.pressed.emit()\n\tp.essai.pressed.emit()")
pilote = pilote.replace('if m.mode==m.Mode.VOL:\n\t\tclic("rappel")', '''if mode=="Survol":
		m.guider()
		m.hud.axe=Vector2.UP
		for i in 80:
			m.avancer(.1)
			if m.distance_poste()<2.:break
		m.hud.axe=Vector2.ZERO
		for i in 120:
			m.avancer(.1)
			if m.fin:break
		print("ALINA ",m.equipe.membres[0].position," pilote ",m.position_pilote," • ",m.issue)
		assert(m.issue=="Victoire" and m.helitreuillage and m.mode==m.Mode.VOL)
		assert(m.equipe.au_poste() and m.equipe.sessions==1 and m.sauve149)
		print("MISSION_OK Survol")
		quit()
		return
	if m.mode==m.Mode.VOL:
		clic("rappel")''')
# La troisième vague peut tomber pendant le départ de la navette.
# Mesurer le départ au bout du trajet prévu de 9 + 6 secondes.
pilote = pilote.replace("assert(not m.armee.air[1].visible", """m.hud.feu=false
	while f.horloge<f.navette+15.2 and not m.fin:m.avancer(.1)
	assert(not m.armee.air[1].visible""")
# Si le dernier tir regardait la mer, le pilote balaie lui-même vers le cercle.
pilote = pilote.replace('m.hud.feu=false\n	if mode=="Survol":', """m.hud.feu=false
	var cap=f.POSTE-m.position_pilote
	m.orienter(Vector2(wrapf(m.lacet-atan2(-cap.x,-cap.z),-PI,PI)/.0042,0))
	if mode=="Survol":""")
assert "MISSION_OK Survol" in pilote
for choix in ["Vol", "Survol"]:
    dossier = Path(os.environ["PROFILS"])
    script = dossier/"Parcours149.gd"
    script.write_text(pilote)
    rep = subprocess.run(["bash", str(ici.parent/"137b/banc/godot-test"), "--quit-after", "600",
                          "--resolution", "1440x810", "-s", str(script), "--", choix],
                         cwd=sys.argv[1], env=dict(os.environ, PROFILE=choix),
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    print(rep.stdout, flush=True)
    assert not rep.returncode and "MISSION_OK "+choix in rep.stdout and "ERROR:" not in rep.stdout
