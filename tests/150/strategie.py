import os,sys,json,time,tempfile,threading,subprocess
from pathlib import Path
from unittest.mock import patch
ici=Path(__file__).resolve().parent
sys.path.insert(0,str(ici.parent/"148"))
from exemple import charger,miroir,projet
# Rejouer le parcours complet 148 et appuyer sur Export JSON aux étapes utiles.
pilote=(ici.parent/"148/Iska.gd").read_text()
pilote=pilote.replace("assert(p.essai.disabled and not p.record.visible)","assert(not p.record.visible)\n\tif p.ticket:p.stop147(\"Banc distant\")")
sans_lecture = len(sys.argv)>1 and "depart151a" in (Path(sys.argv[1])/"iska/Plage.gd").read_text()
if sans_lecture:
    pilote=pilote.replace("p.apercu148 and p.unites148 and not p.armee.visible and not p.fx.visible",
                          "not p.bataille and not p.relief148 and p.essai.disabled and p.jouer.disabled")
    pilote=pilote.replace("and not p.apercu148 and not p.unites148","and not p.bataille")
if sans_lecture and "construire151b" in (Path(sys.argv[1])/"iska/Plage.gd").read_text():
    pilote=pilote.replace("not p.relief148 and", "p.relief148.is_inside_tree() and")
def ajouter(apres,texte):
    global pilote
    assert pilote.count(apres)==1
    pilote=pilote.replace(apres,apres+"\n"+texte)
# Comme dans Liaison.gd, isoler le compteur Iska des requêtes automatiques de l'école.
ajouter('var s=root.get_node("ExamenLibre127")', '\troot.get_node("BibliothequeAlina128/Ecole134").prochaine_idee=3600.')
ajouter("if p.simulation:","\t\t\tassert(p.export_json.disabled and p.rapport148a().is_empty())")
ajouter("var premier_plan=p.plan147.duplicate(true)", """	assert(not p.export_json.disabled)
	var retenu=p.rapport148a().banc_3d
	assert(retenu.essai_retenu==p.retenu148)
	var empreinte_export=FileAccess.get_sha256("user://iska147.cfg")
	p.export_json.pressed.emit()
	assert(FileAccess.get_sha256("user://iska147.cfg")==empreinte_export)""")
ajouter("assert(not p.bataille and not p.essai.disabled and p.plan147==premier_plan)", """	assert(p.rapport148a().banc_3d==retenu)
	p.export_json.pressed.emit()""")
ajouter("assert(p.plan147.renfort==20 and p.record.visible)", """	assert(p.rapport148a().test_3d==null)
	p.export_json.pressed.emit()""")
ajouter("assert(not p.ticket and not s.autorise())", """	assert(p.rapport148a().banc_3d==retenu and p.rapport148a().test_3d!=null)
	p.export_json.pressed.emit()""")

# Comparer la 148a à effectifs identiques. Les quatre compagnons avanceraient la vague 2.
ajouter("print(\"REVISION_OK • \",p.mesures148,\" • retenu \",p.retenu148)", """	p.choix149.pressed.emit()
	p.choix149.pressed.emit()
	assert(p.depart149==2 and not p.variante149)""")
ajouter("var m=p.bataille", """	assert(not m.equipe.active)
	print("PLAN_JOUE ",JSON.stringify(m.front.plan))""")
ajouter("if p.simulation:","\t\t\tassert(p.bouton149.disabled and p.choix149.disabled)")

with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    strict=sans_lecture and "Création 120B" in (Path(sys.argv[1])/"iska/Plage.gd").read_text()
    e=charger("151c" if strict else "150")
    appels=[]
    def distant(job,p):
        assert p["_120"] and p["max_tokens"]==(3072 if strict else 2048) and e["key"].decode() not in str(p)
        texte=p["messages"][0]["content"]
        assert "Écume" not in texte and "Marée" not in texte and "Ouvrir" not in texte
        appels.append(texte)
        if sans_lecture and len(appels) in (1,3,4):
            assert "Current draft [" not in texte
        if len(appels)==2:
            assert "Current draft [18,[[[5,65,4" in texte and "last simulation [status" in texte and "repositioned] [0," in texte
        if len(appels)==3:
            assert "Player trial [" in texte and (sans_lecture or "Current draft [" in texte)
        if len(appels)==4:
            time.sleep(.6)
        return 200,miroir(json.dumps(projet(len(appels)-1)))
    e.update(envoyer140=distant)
    if len(sys.argv)>1:
        facade=e["ThreadingHTTPServer"](("127.0.0.1",18770),e["Facade"])
        threading.Thread(target=facade.serve_forever,daemon=True).start()
        serveur=e["Serveur"](("127.0.0.1",18771),e["Relay"])
        threading.Thread(target=serveur.serve_forever,daemon=True).start()
        env=dict(os.environ,TEST_DUO="1",CLE_BANC=str(e["key_path"]),XDG_DATA_HOME=h+"/data",XDG_CONFIG_HOME=h+"/conf",XDG_CACHE_HOME=h+"/cache")
        sortie=Path(h)/"Downloads"
        sortie.mkdir()
        script=Path(h)/"Banc.gd"
        script.write_text(pilote)
        r=subprocess.run(["godot","--headless","--max-fps","60","--quit-after","2300","-s",str(script)],cwd=sys.argv[1],env=env,timeout=145,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        assert e["key"] not in r.stdout
        print(r.stdout.decode(),len(appels),"requêtes")
        assert not r.returncode and b"ISKA148_OK" in r.stdout and b"ERROR:" not in r.stdout and b"instances leaked" not in r.stdout and len(appels)==4 and b"REJEU_OK" in r.stdout and e["model"] is None
        fichiers=list(sortie.glob("Iska_Alina_*.json"))
        assert len(fichiers)==4
        joue,=[json.loads(ligne[len("PLAN_JOUE "):]) for ligne in r.stdout.decode().splitlines() if ligne.startswith("PLAN_JOUE ")]
        docs=[]
        for f in fichiers:
            assert e["key"] not in f.read_bytes()
            doc=json.loads(f.read_text())
            assert doc["format"]=="OVNI-Iska-1" and doc["moteur"]=="GPT-OSS 120B"
            revision=doc["plan"]["renfort"]-18
            assert revision in (0,1,2)
            attendu=projet(revision)
            # En version 0 du jeu de données, l'abri (9,7) touche le décor.
            if revision==0:attendu["abris"][1][1]=8
            assert doc["banc_3d"]["abris_deplaces"]==int(revision==0)
            assert doc["plan"]==attendu
            assert sum(doc["effectifs_adverses"])==350 and doc["banc_3d"]["duree_s"]==90
            docs.append(doc)
        premiers=[d for d in docs if d["plan"]["renfort"]!=20]
        assert len(premiers)==3 and all(d["plan"]==joue for d in premiers)
        assert all(d["banc_3d"]==premiers[0]["banc_3d"] for d in premiers)
        parties=[d["test_3d"] for d in docs if d["test_3d"]]
        assert len(parties)==2 and parties[0]==parties[1] and not parties[0]["victoire"]
        print("JSON_OK • 4 fichiers relus, projet exact, banc retenu, défaite, meilleur plan et export après STOP sans appel supplémentaire")
