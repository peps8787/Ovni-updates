"""Construit un candidat de test 121i hors du répertoire de diffusion."""
import json
import sys
import relier
import liaison
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121h-termux-40f4b709659e"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
OBS = "ovni/Observation121i.gd"


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f"Ancre absente ou répétée {old!r}")
    return text.replace(old, new)


def local(path):
    return (HERE / path).read_text(encoding="utf-8")


def sources():
    archive = PACKS / "121h-Alina.zip"
    assert digest(archive.read_bytes()) == "2fb5894422e5e809beda1a699d1d2a2894bd556d3c4e84cc4aab6097bd7418e0"
    result = {}
    with ZipFile(archive) as z:
        manifest = json.loads(z.read("manifest.json"))
        assert manifest["id"] == BASE
        for e in manifest["entries"]:
            path = e["path"]
            data = z.read("payloads/" + path + ".bin")
            assert digest(data) == e.get("new", e.get("sha256"))
            result[path] = data
    return result


def labo(s):
    s = s.replace("Laboratoire 121h", "Laboratoire 121i").replace("Alina 121h •", "Alina 121i •")
    s = swap(s, '"Innovation"]', '"Innovation","Observation physique"]')
    # Les raccourcis historiques changent de place par indice avant l'ajout du nouveau.
    s = swap(s, "for i in MENU.size():", "for i in MENU.size()-1:")
    s = swap(s, "\t\tliste.move_child(duo_b,0)", """\t\tliste.move_child(duo_b,0)
	var vue121i:=bouton(liste,MENU[22],afficher.bind(22))
	liste.move_child(vue121i,4)""")
    s = swap(s, "21: page_innovation121f()", "21: page_innovation121f()\n\t\t22: page121i()")
    s = swap(s, "\t\t\ttexte.text=progression()", """\t\t\ttexte.text=progression()
			bouton(actions,MENU[22],afficher.bind(22))""")
    s = swap(s, "\tobs.journal_s.ouvrir(int(memoire.d.nombre)+1)", """\tobs.journal_s.ouvrir(int(memoire.d.nombre)+1)
	if observation121i:observation121i.commencer(obs.journal_s.session,obs.journal_s.numero)""")
    s = swap(s, "\tif actif:suspendre(\"Fin de combat.\")", """\tif observation121i and journal_s and observation121i.session==journal_s.session:observation121i.finir()
	if actif:suspendre("Fin de combat.")""")
    s = swap(s, "func arreter(pause_mobile:=false) -> void:", """func arreter(pause_mobile:=false) -> void:
	if observation121i:observation121i.finir()""")
    s = swap(s, "var cerveau:Dictionary=neurones120.exporter121c() if neurones120 else {}",
             "var cerveau:Dictionary=bilan121i()")
    s = swap(s, '\tif neurones120:\n\t\tcontenu["cerveau121c"]=neurones120.exporter121c()',
             '\tcontenu["cerveau121c"]=bilan121i()\n\tif neurones120:')
    s = swap(s, "\t\tmessage_secours121c=joindre_secours121c(secours)", """\t\tif observation121i:secours.cerveau121c={"observation121i":observation121i.exporter()}
		message_secours121c=joindre_secours121c(secours)
		if message_secours121c=="" and observation121i and not observation121i.fiches.is_empty():
			message_secours121c="Observations seules • aucune sauvegarde du pilote ou de la mémoire n’a pu être copiée."
			secours.secours.incomplet=true""")
    return s + "\n" + local("labo.gdpart")


def diagnostic(s, base, out):
    s = s.replace("CHRONOS 121h", "CHRONOS 121i").replace("CHRONOS   /   121h", "CHRONOS   /   121i")
    s = swap(s,digest(base[relier.NEU]),digest(out[relier.NEU]))
    s = swap(s, digest(base[LAB]), digest(out[LAB]))
    s = swap(s, "const SCRIPTS70={", 'const SCRIPTS70={"res://'+OBS+'":"'+digest(out[OBS])+'",')
    s = swap(s, "\tatelier109.perf116=perf116", """\tatelier109.perf116=perf116
	atelier109.observation121i=script70("res://ovni/Observation121i.gd")
	if not atelier109.observation121i:return""")
    s = swap(s, "func _physics_process(_dt):", local("mesure.gdpart") +
             "\nfunc _physics_process(_dt):\n\tmesurer121i(_dt)")
    s = swap(s, "func liberer70():", """func liberer70():
	if is_instance_valid(atelier109) and atelier109.observation121i:atelier109.observation121i.finir()""")
    return swap(s, "func _notification(what):", """func _notification(what):
	if what in [NOTIFICATION_PAUSED,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_CLOSE_REQUEST] and is_instance_valid(atelier109) and atelier109.observation121i:
		atelier109.observation121i.couper("Pause")
		atelier109.observation121i.sauver()""")


def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121i.dat", DIAG: "Secours109-D121i.dat", OBS: "Secours109-O121i.dat"}
    for path, name in copies.items():
        out["ovni/" + name] = out[path]
    for script in ("AtelierSecours109k", "RechercheSecours109g", "Secours109"):
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121i", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (5, 23, 29):
                s = swap(s, f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s = swap(s, '"121f","121g","121h"]', '"121f","121g","121h","121i"]')
        else:
            s = swap(s, '"121f","121g","121h"]', '"121f","121g","121h","121i"]')
            s = swap(s, 'if v.version in ["121g","121h"] and v.diag==disque', '''if v.version=="121i" and v.diag==disque and empreinte(RACINE+OBS121I)!=OBS_SHA121I:
				return observation121i(v)
			if v.version in ["121g","121h","121i"] and v.diag==disque''')
            s = swap(s, "const SOURCES := {", 'const OBS121I:="Observation121i.gd"\nconst OBS_SHA121I:="'
                     + digest(out[OBS]) + '"\nconst SOURCES := {\n  "' + digest(out[DIAG]) + '": "'
                     + copies[DIAG] + '",\n  OBS_SHA121I: "' + copies[OBS] + '",')
            s = swap(s, "[AUTO,DIAG,EXP121G]", "[AUTO,DIAG,EXP121G,OBS121I]")
            s += "\n" + local("secours.gdpart")
        out[path] = (s[:start] + "\n  " + json.dumps(entry) + "," + s[start:]).encode()


def signaux():
    # Deux sorties sans déplacement, une fois toutes les directions essayées.
    # Les ancres ne remplacent ni un ordre, ni un mouvement, ni un test de collision.
    def ancre(path, old, new):
        return dict(path=path, op="anchor", anchor=old, replacement=new)
    action = "powers/Actions.gd"
    signature = "func pas116(g,direction:Vector3,dt:float)->void:"
    fin = "\t\tg.position=next\n\t\tg.walking=true\n\t\treturn\n"
    salle = "\t\t\t\tposition=arrivee31\n\t\t\t\twalking=true\n\t\t\t\tbreak\n"
    # Le détour local change toutes les 0,85 s sans annuler l'ordre de marche.
    # Mémoriser l'objectif juste avant cette rotation, sans le réaffecter au garde.
    limite = "\tif op.temple_v9 and not op.visite92 and not op.beach:\n\t\tif not allied and get_meta(\"poste20\",100)<6"
    detour = "\t\tif op.elapsed<detour41:\n\t\t\tgoal=position+"
    refs = [
        ancre("play/HallGuard.gd", limite, "\tvar objectif121i:=goal\n" + limite),
        ancre("play/HallGuard.gd", detour, "\t\tobjectif121i=goal\n" + detour),
    ]
    for prefixe in ("", "origine119/"):
        debut = "func move_guard(g, direction: Vector3, dt:float) -> void:" if prefixe else signature
        stop = salle.replace("position=arrivee31", "position=op.limit_room(next,position)") if prefixe else salle
        objectif = "goal" if prefixe else "objectif121i"
        tour = "\t\tfor angle in " + ("[0.,.65,-.65,1.3,-1.3]:" if prefixe else
            "[0.,.65*sens31,-.65*sens31,1.3*sens31,-1.3*sens31,1.75*sens31,-1.75*sens31,2.4*sens31,-2.4*sens31,PI]:")
        mur = "\t\t\tif not op.blocked(centre(),centre()+dir*.72):\n"
        proche = "\tvar near_wall:=local_walls.has(key)\n"
        voisin = "\t\tif not clear: continue\n"
        rayons = ("\t\t\tif projection.blocked(g.centre(),next+Vector3.UP+v*.45): continue\n"
                  "\t\t\tif projection.blocked(g.position+Vector3.UP*.45,next+Vector3.UP*.45): continue\n")
        # Lire les résultats des mêmes requêtes sans augmenter le nombre de rayons.
        refs.extend([
            ancre(prefixe + action, proche, proche + "\tvar freins121i:=0\n"),
            ancre(prefixe + action, voisin, "\t\tif not clear:\n\t\t\tfreins121i|=2\n\t\t\tcontinue\n"),
            ancre(prefixe + action, rayons, rayons.replace(": continue\n", ":\n\t\t\t\tfreins121i|=1\n\t\t\t\tcontinue\n")),
            ancre(prefixe + "play/HallGuard.gd", tour, "\t\tvar freins121i:=0\n" + tour),
            ancre(prefixe + "play/HallGuard.gd", mur,
                  "\t\t\tif op.blocked(centre(),centre()+dir*.72):freins121i|=1\n\t\t\telse:\n"),
            ancre(prefixe + action, debut, "signal pas_refuse121i(unite,objectif:Vector3,freins:int)\n\n" + debut),
            ancre(prefixe + action, fin, fin +
                  "\tif not clearing and dt>0.:pas_refuse121i.emit(g,g.position+direction,freins121i)\n"),
            ancre(prefixe + "play/HallGuard.gd", stop, stop +
                  '\t\tif not walking and dt>0. and op.game.actions.has_signal("pas_refuse121i"):\n'
                  f'\t\t\top.game.actions.emit_signal("pas_refuse121i",self,{objectif},freins121i)\n'),
        ])
    return refs


def build(dest):
    if PACKS.resolve() in dest.resolve().parents:
        raise ValueError("Construire le candidat de test hors du répertoire de diffusion.")
    base = sources()
    out = {relier.NEU:relier.neurones(base,PACKS,swap), LAB: relier.labo(liaison.labo(labo(base[LAB].decode()),swap,local),swap,local), OBS: local("Observation121i.gd").encode()}
    out[DIAG] = relier.menu(liaison.diagnostic(diagnostic(base[DIAG].decode(), base, out),swap),swap,local).encode()
    uid = "121i-observation-" + digest(out[DIAG])[:12]
    secours(base, out, uid)
    manifest = dict(id=uid, requires=[BASE], title="121i • Alina et Termux • Connexion automatique",
                    summary="Rouvre le projet sans enregistrer. CHRONOS ON vérifie le relais déjà associé. Observations, leçons et avis en bataille facultatifs.",
                    entries=signaux())
    dest.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(dest, "w") as z:
        def write(name, data):
            z.writestr(ZipInfo(name, (2026, 1, 1, 0, 0, 0)), data, compress_type=ZIP_DEFLATED)
        for k, data in sorted(out.items()):
            entry = dict(path=k, op="write", sha256=digest(data))
            if k in base:
                old = digest(base[k])
                entry = dict(path=k, op="legacy", old=old, normalized=old, new=digest(data))
            manifest["entries"].append(entry)
            write("payloads/" + k + ".bin", data)
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()))


if __name__ == "__main__":
    build(Path(sys.argv[1]))
