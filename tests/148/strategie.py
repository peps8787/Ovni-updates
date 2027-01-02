import os,sys,json,time,tempfile,threading,subprocess
from pathlib import Path
from unittest.mock import patch
ici=Path(__file__).resolve().parent
from exemple import charger,miroir,projet
with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("148")
    appels=[]
    def distant(job,p):
        assert p["_120"] and p["max_tokens"]==2048 and e["key"].decode() not in str(p)
        texte=p["messages"][0]["content"]
        assert "Écume" not in texte and "Marée" not in texte and "Ouvrir" not in texte
        appels.append(texte)
        if len(appels)==2:
            assert "Current draft [18,[[[5,65,4" in texte and "last simulation [status" in texte and "repositioned] [0," in texte
        if len(appels)==3:
            assert "Player trial [" in texte and "Current draft [" in texte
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
        r=subprocess.run(["godot","--headless","--max-fps","60","--quit-after","2300","-s",str(ici/"Iska.gd")],cwd=sys.argv[1],env=env,timeout=145,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        assert e["key"] not in r.stdout
        print(r.stdout.decode(),len(appels),"requêtes")
        assert not r.returncode and b"ISKA148_OK" in r.stdout and b"ERROR:" not in r.stdout and b"instances leaked" not in r.stdout and len(appels)==4 and b"REJEU_OK" in r.stdout and e["model"] is None
