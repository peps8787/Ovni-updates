"""Rejeu contre les points d'entrée Termux. Aucune inférence distante ou locale."""
import os,sys,json,threading,subprocess,tempfile
from pathlib import Path
from unittest.mock import patch
ici=Path(__file__).resolve().parent
sys.path.insert(0,str(ici.parent/"148"))
from exemple import charger
import re
g=json.loads(re.search(r'const ATTAQUE=({[^}]*})',(ici.parent/"138/Libre.gd").read_text())[1])
appels=[]
with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("150")
    def interdit(*args,**kwargs):
        appels.append("interdit")
        raise AssertionError
    e.update(envoyer140=interdit)
    class Double(e["Facade"]):
        def do_POST(self):
            assert self.path=="/v1/chat/completions"
            data=json.loads(self.rfile.read(int(self.headers["Content-Length"])))
            if data["max_tokens"]==230:
                appels.append("geste")
                texte=dict(g,idee="Cross Arc")
            elif "axe" in str(data.get("response_format","")):
                appels.append("plage")
                texte=dict(axe=-4,avance=3,ecart=6)
            else:
                appels.append("avis")
                texte=dict(avis="garde",raison="danger")
            self.repondre(json.dumps(dict(choices=[dict(finish_reason="stop",message=dict(content=json.dumps(texte)))])).encode())
    for port,classe in [(18770,Double),(18771,e["Relay"])]:
        server=e["Serveur"](("127.0.0.1",port),classe)
        threading.Thread(target=server.serve_forever,daemon=True).start()
    env=dict(os.environ,TEST_DUO="1",CLE_BANC=str(e["key_path"]),XDG_DATA_HOME=h+"/data",XDG_CONFIG_HOME=h+"/conf",XDG_CACHE_HOME=h+"/cache")
    r=subprocess.run(["godot","--headless","--max-fps","60","--quit-after","2480","-s",str(ici/"Liaison.gd")],cwd=sys.argv[1],env=env,timeout=85,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    assert e["key"] not in r.stdout
    print(r.stdout.decode(),appels)
    assert not r.returncode and b"AVIS_OK" in r.stdout and b"ERROR:" not in r.stdout
    assert "avis" in appels and appels.count("geste")==appels.count("plage")==1 and "interdit" not in appels
