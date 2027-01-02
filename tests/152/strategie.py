import os,sys,json,time,tempfile,threading,subprocess
from pathlib import Path
from unittest.mock import patch
ici=Path(__file__).resolve().parent
sys.path.insert(0,str(ici.parent/"148"))
from exemple import charger,miroir,projet
# Rejouer le parcours complet 148 et appuyer sur Export JSON aux étapes utiles.
pilote=(ici.parent/"148/Iska.gd").read_text()
pilote=pilote.split("	await attendre(p)")[0]+"""	for i in 1800:
		await process_frame
		if not p.ticket:break
"""+(ici/"bataille.gd").read_text()
pilote=pilote.replace('var s=root.get_node("ExamenLibre127")','var s=root.get_node("ExamenLibre127")\n	root.get_node("BibliothequeAlina128/Ecole134").prochaine_idee=3600.')
from exemple152 import projet
strict=True
sans_lecture=True
with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    strict=sans_lecture and "Création 120B" in (Path(sys.argv[1])/"iska/Plage.gd").read_text()
    e=charger("152" if strict else "150")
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
        r=subprocess.run(["godot","--headless","--max-fps","60","--quit-after","2000","-s",str(script)],cwd=sys.argv[1],env=env,timeout=145,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        assert e["key"] not in r.stdout
        print(r.stdout.decode(),len(appels),"requêtes")
        assert b"OPERATION_OK" in r.stdout and b"ERROR:" not in r.stdout and len(appels)==2
