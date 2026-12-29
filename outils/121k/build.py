"""Assembler la 121k sur les fichiers publics 121j et 121e vérifiés."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121j-b2-cb1553dbf08d"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
PILOTE = "ovni/Pilotage121.gd"
PRESSION = "ovni/Pression121k.gd"
SCRIPTS = ["AtelierSecours109k", "RechercheSecours109g", "Secours109"]


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new, n=1):
    if text.count(old) != n:
        raise ValueError(f"Ancre inattendue {old!r}")
    return text.replace(old, new)


def sources():
    base = {}
    for version, sha, paths in [
        ("121e", "c510748a99d415c4d932441893e8ba9739c0bab386999bda611cb9614dd56f6c", [PILOTE]),
        ("121j", "010a0ed5600e7c096f8166f7c24478abec03386cc65289c52cb0e919492c0ddc",
         [LAB, DIAG] + ["ovni/" + s + ".gd" for s in SCRIPTS])
    ]:
        path = PACKS / (version + "-Alina.zip")
        if digest(path.read_bytes()) != sha:
            raise ValueError(version)
        with ZipFile(path) as z:
            for name in paths:
                base[name] = z.read("payloads/" + name + ".bin")
    return base


def ancrages():
    entries = []
    def patch(path, before, after):
        entries.append(dict(path=prefix+path, op="anchor", anchor=before, replacement=after))

    op, actions, bataille = "play/Operation.gd", "powers/Actions.gd", "ztt/Battle53.gd"
    for prefix in ("", "origine119/"):
        entree = "func mission_step(dt):\n" + ("" if prefix else "\tif finished or choix22:return\n")
        patch(op, entree, (HERE/"Hangar.gdpart").read_text() + "\n" + entree +
              ("\tif finished:return\n" if prefix else "") + "\tif mission121k():return\n")
        patch(op, "func save_progress():\n\tif dev or battle: return",
              "func save_progress():\n\tif dev:return\n\tif won and finished and temple121k():\n\t\tenregistrer121k()\n\t\treturn\n\tif battle:return")
        if prefix:
            patch(op, "func end(success:bool):", """func end(success:bool):
	if finished:return
	if success and temple121k():
		if not securise121k():return
		for u in game.guards+units:
			if not is_instance_valid(u) or u.health<=0. or u.escaped:continue
			if "walking" in u:u.walking=false
			if "running" in u:u.running=false
		say("Hangar sécurisé • cessez le feu")""")
            film = "if success and temple_v9 and not finished: escape93()"
            goal = "func command_goal(u,p:Vector3,automatic:Vector3)->Vector3:"
            patch(op, goal, """func poste_alina121(u)->Vector3:
	var chef=game.get_node_or_null("CorpsChronos70")
	if is_instance_valid(chef) and chef.has_method("objectif108"):return chef.objectif108(u)
	return Vector3.INF

""" + goal + """
	if temple_v9 and not visite92 and not finished and order<2 and u.allied and not called(u):
		var poste121k:=poste_alina121(u)
		if poste121k.is_finite():return poste121k""")
            spawn = 'u.set_meta("temple_exit",true)'
            patch(bataille, spawn, spawn+'\n\t\t\tu.set_meta("vague121k",1+floori(charge/10.))')
            flank = "g.actions.command_ai.register_flank(u,Vector3(side*10,-10.8,87.+k%5*4.))"
            patch(bataille, flank, flank+'\n\t\tu.set_meta("vague121k",5+floori(flank/13.))')
            patch(bataille, "dropship.bonus=true", 'dropship.bonus=true\n\t\tdropship.set_meta("vague121k",7+floori(cargo/12.))')
        else:
            patch(op, """if temple_v9 and not visite92 and success:
		if finished or stages.is_empty() or stage!=stages.size():return
		if not ovni_positions.is_empty() or not hostiles39().is_empty():return
		fin21()""", """if success and temple121k():
		if not securise121k():return
		for ami121k in units+game.guards:
			if is_instance_valid(ami121k) and ami121k.get_meta("sort22",false) and ami121k.health<=0.:bilan30="G2 est tombé à vos côtés"
		objective="Hangar sécurisé • "+bilan30
		fin21()""")
            film = "if success and temple_v9 and siege93 and (siege93.fled or (is_instance_valid(siege93.strat) and siege93.strat.health>0. and not siege93.strat.allied)):escape93()"
            spawn = 'garde.set_meta("couloir37",(sortis116b+i)%EFFECTIF_CONTRE_ATTAQUE)'
            patch(bataille, spawn, spawn+'\n\t\tgarde.set_meta("vague121k",vague116b+1)')
            sommet = 'renfort.set_meta("sommet37",n)'
            patch(bataille, sommet, sommet+'\n\t\trenfort.set_meta("vague121k",vague116b)')
            patch(bataille, "lancement116b(true)", 'lancement116b(true)\n\tvol31.set_meta("vague121k",vague116b)')
        patch(op, film, "# 121k • Aucun film ne conditionne la fin du Temple.")
        impact = "func bullet(actor,origin:Vector3,amount:float,source:int,cause:String):"
        patch(op, impact, impact + """
	if source==-107 and game.actions.pression121k:game.actions.pression121k.riposte(null,actor)""")
        motion = "var v:Vector3=destination-g.position"
        patch(actions, motion, "if pression121k and g in pression121k.groupe:destination=pression121k.approche(g,destination)\n\t\t\t"+motion)
        fire = "var target=command_ai.target_cache.get(g.index)"
        patch(actions, fire, """if pression121k and g in pression121k.groupe and pression121k.tirer(g):continue
			""" + fire + ("""
			if g.allied and g!=controlled and pression121k:target=pression121k.couvrir(g,target)""" if prefix else ""))
        patch(actions, "func update_shots(dt:float) -> void:", "var pression121k\n\nfunc update_shots(dt:float) -> void:")
        launch = "shot_stats[band].tirs+=1\n\tshots.append("
        patch(actions, launch, "shot_stats[band].tirs+=1\n\t\tif pression121k and is_instance_valid(victim):pression121k.salve(g,victim)\n\tshots.append(")
        branch = 'if shot.get("io_target",false):' if prefix else "if alina107 and not shot.returned"
        patch(actions, "var victim=shot.victim\n\t\t"+branch,
              """var victim=shot.victim
		if shot.has("pression121k"):
			if pression121k and pression121k.intercepter(shot,a,b):
				shot_stats[shot.band].impacts+=1
			elif shot.left>0. and pression121k and shot.pression121k==pression121k.numero:
				shot.node.global_position=b
				continue
		el""" + branch)
    return entries


def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121k.dat", DIAG: "Secours109-D121k.dat",
              PRESSION: "Secours109-V121k.dat", PILOTE: "Secours109-P121k.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121k", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (7, 25, 31):
                s = swap(s, f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s = swap(s, '"121i","121j"]', '"121i","121j","121k"]')
        else:
            modele = s[s.index("func droide121j("):]
            s = swap(s, '"121i","121j"]', '"121i","121j","121k"]', 3)
            for key in ("source", "B2_121J"):
                s = swap(s, f"preuve121g(v.id,{key},B2_SHA121J)", f'preuve121g("{BASE}",{key},B2_SHA121J)')
            s = swap(s, 'if v.version=="121j" and v.diag==disque', 'if v.version in ["121j","121k"] and v.diag==disque')
            s = swap(s, "const SOURCES := {", 'const SOURCES := {\n  "' + digest(out[DIAG]) + '": "' + copies[DIAG] + '",')
            for k, nom in ((PRESSION,"Pression"),(PILOTE,"Pilotage")):
                cle = nom.upper()+"121K"
                f = nom.lower()+"121k"
                ref = 'if v.version in ["121j","121k"] and v.diag==disque'
                s = swap(s, ref, f'if v.version=="121k" and v.diag==disque and empreinte(RACINE+{cle})!={cle}_SHA:\n\t\t\t\treturn {f}(v)\n\t\t\t'+ref)
                s = swap(s, "const SOURCES := {", f'const {cle}:="{Path(k).name}"\nconst {cle}_SHA:="{digest(out[k])}"\nconst SOURCES := {{\n  {cle}_SHA: "{copies[k]}",')
                s = swap(s, "[AUTO,DIAG,", "[AUTO,DIAG,"+cle+",")
                s += "\n"+modele.replace("droide121j",f).replace("B2_121J",cle).replace("B2_SHA121J",cle+"_SHA").replace("B2 121j",nom+" 121k").replace("B2 •",nom+" •")
        out[path] = (s[:start] + "\n  " + json.dumps(entry) + "," + s[start:]).encode()


def build(dest):
    if PACKS.resolve() in dest.resolve().parents:
        raise ValueError("Construire le candidat hors du répertoire de diffusion.")
    base = sources()
    out = {PRESSION: (HERE/"Pression121k.gd").read_bytes()}
    s = swap(base[PILOTE].decode(), "var risques:Dictionary", "var risques:Dictionary\nvar prudence121k:=0.")
    s = swap(s, "var z:=float(options[k])", 'var z:=float(options[k])\n\t\tif domaine=="Action" and k=="repli":z+=prudence121k')
    out[PILOTE] = s.encode()
    s = swap(base[LAB].decode(), "121j", "121k", 2)
    s = swap(s, "var observation121i\n", """var observation121i
var pression121k

func changer121k():
	if ferme or not visible or not verifier.call() or not pression121k:return
	pression121k.basculer()
	afficher(0)
""")
    s = swap(s, "bilan.merge(parcours.exporter(inclure121i))", "if pression121k:bilan.vagues121k=pression121k.exporter()\n\tbilan.merge(parcours.exporter(inclure121i))")
    s = swap(s, 'texte.text=progression()+"\\n"+resume121i()', '''texte.text=progression()+"\\n"+resume121i()
			if pression121k:
				texte.text=pression121k.resume()+"\\n"+texte.text
				bouton(actions,"Menace V188 • "+("ON" if pression121k.actif else "OFF"),changer121k)''')
    out[LAB] = s.encode()
    s = swap(base[DIAG].decode(), "CHRONOS 121j", "CHRONOS 121k", 3)
    s = swap(s, "CHRONOS   /   121j", "CHRONOS   /   121k")
    for path in (LAB, PILOTE):
        s = swap(s, digest(base[path]), digest(out[path]))
    s = swap(s, "const SCRIPTS70={", 'const SCRIPTS70={"res://'+PRESSION+'":"'+digest(out[PRESSION])+'",')
    s = swap(s, "if not atelier109.observation121i:return", '''if not atelier109.observation121i:return
	atelier109.pression121k=script70("res://ovni/Pression121k.gd")
	if not atelier109.pression121k:return''')
    s = swap(s, "func arreter109(pause_mobile:=false):", """func arreter109(pause_mobile:=false):
	if is_instance_valid(atelier109) and atelier109.pression121k:atelier109.pression121k.detacher()""")
    s = swap(s, "func liberer70():", '''func liberer70():
	if is_instance_valid(atelier109) and atelier109.pression121k:atelier109.pression121k.detacher()''')
    s = swap(s, "\tmesurer121i(_dt)", """	if is_instance_valid(atelier109) and atelier109.pression121k:atelier109.pression121k.suivre(self,_dt)
	mesurer121i(_dt)""")
    out[DIAG] = s.encode()
    uid = "121k-hangar-" + digest(out[DIAG])[:12]
    secours(base, out, uid)
    manifest = dict(id=uid, requires=[BASE], title="121k • Hangar et entraide V188",
                    summary="Rouvre le projet sans enregistrer. Sécurise le hangar pour gagner. Mes progrès compare les vagues de cinq adversaires et permet de couper la menace.",
                    entries=ancrages())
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
