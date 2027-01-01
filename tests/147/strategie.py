import os,sys,json,time,tempfile,threading,subprocess
from pathlib import Path
from unittest.mock import patch
ici=Path(__file__).resolve().parent
sys.path.insert(0,str(ici.parent/"140d"))
from diagnostic import charger,miroir
plan=dict(nom="Ecume",renfort=18,vagues=[[[5,65,4,8,2,3],[-5,85,2,7,3,4]],[[0,90,3,9,3,2],[2,75,1,6,1,0]],[[-4,70,2,10,3,3],[6,80,2,9,0,2]]])
with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("147")
    appels=[]
    def distant(job,p):
        assert p["_120"] and p["max_tokens"]==1200 and e["key"].decode() not in str(p)
        if len(appels)==3:
            assert "Last test" in str(p) and "18,[[[5,65,4" in str(p) and "Ecume" not in str(p)
            plan.update(nom="Marée",renfort=21)
        appels.append(p)
        if len(appels)==3:
            e["save"](budget,[e["jour"](),1,int(time.time())-601])
        return 200,miroir(json.dumps(plan))
    e.update(envoyer140=distant)
    def creer(n):
        job=f"{n:032x}"
        e["dispatch"](dict(action="iska147",id=job,nonce=job,bilan=[]))
        for _ in range(100):
            r=e["dispatch"](dict(action="lire",id=job))
            if r["etat"]!="analyse":return r
            time.sleep(.02)
    assert creer(1)["plan"]==plan
    assert creer(2)["etat"]=="pause" and len(appels)==1
    budget=e["root"]/"iska147.json"
    budget.unlink()
    plan["renfort"]=99
    assert creer(3)["etat"]=="invalide"
    plan["renfort"]=18
    e["save"](budget,[e["jour"](),6,0])
    assert creer(4)["etat"]=="pause" and len(appels)==2
    budget.unlink()
    print("BUDGET_OK")
    if len(sys.argv)>1:
        facade=e["ThreadingHTTPServer"](("127.0.0.1",18770),e["Facade"])
        threading.Thread(target=facade.serve_forever,daemon=True).start()
        serveur=e["Serveur"](("127.0.0.1",18771),e["Relay"])
        threading.Thread(target=serveur.serve_forever,daemon=True).start()
        env=dict(os.environ,TEST_DUO="1",CLE_BANC=str(e["key_path"]),XDG_DATA_HOME=h+"/data",XDG_CONFIG_HOME=h+"/conf",XDG_CACHE_HOME=h+"/cache")
        r=subprocess.run(["godot","--headless","--max-fps","60","--quit-after","4500","-s",str(ici/"Iska.gd")],cwd=sys.argv[1],env=env,timeout=145,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        assert e["key"] not in r.stdout
        print(r.stdout.decode())
        assert not r.returncode and b"ISKA147_OK" in r.stdout and b"ERROR:" not in r.stdout and len(appels)==4 and b"REJEU_OK" in r.stdout and e["model"] is None
