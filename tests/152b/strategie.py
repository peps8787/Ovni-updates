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
"""+(ici.parent/"152/bataille.gd").read_text()
pilote=pilote.replace('var projet=p.plan147','assert(p.retenu148==4 and p.rapport148a().banc_3d.essai_retenu==4)\n	print("ESSAI_4_OK")\n	var projet=p.plan147')
pilote=pilote.replace('var s=root.get_node("ExamenLibre127")','var s=root.get_node("ExamenLibre127")\n	root.get_node("BibliothequeAlina128/Ecole134").prochaine_idee=3600.')
sys.path.insert(0,str(ici.parent/"152"))
from exemple152 import projet
strict=True
sans_lecture=True
with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    strict=sans_lecture and "Création 120B" in (Path(sys.argv[1])/"iska/Plage.gd").read_text()
    e=charger("152b" if strict else "150")
    appels=[]
    def distant(job,p):
        assert p["_120"] and p["max_tokens"]==(3072 if strict else 2048) and e["key"].decode() not in str(p)
        texte=p["messages"][0]["content"]
        assert "Écume" not in texte and "Marée" not in texte and "Ouvrir" not in texte
        appels.append(texte)
        if len(appels)==1:
            debut.append(time.monotonic())
            return 429,{"errors":[{"code":3040}],"_attente":2}
        if len(appels)==2:assert time.monotonic()-debut[0]>=2
        if len(appels)<5:return 200,miroir(json.dumps({"vagues":[]}))
        return 200,miroir(json.dumps(projet()))
    debut=[]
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
        assert b"3040" in r.stdout and b"ESSAI_4_OK" in r.stdout and b"OPERATION_OK" in r.stdout and b"ERROR:" not in r.stdout and len(appels)==5
