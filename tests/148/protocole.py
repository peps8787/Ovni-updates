"""Contrôles sans compte réel, sans requête réseau ni code du joueur."""
from pathlib import Path
import json
import os
import runpy
import sys
import tempfile
from unittest.mock import patch

ici=Path(__file__).resolve().parent
sys.path.insert(0,str(ici.parent/"143"))
from cartes import charger, miroir

# Garder les assertions de la 143 sur les autres tâches du même relais.
import cartes
with patch.object(cartes,"charger",lambda _:charger("148")):
    for nom in ("cascade.py","duree.py"):
        runpy.run_path(str(ici.parent/"143"/nom),run_name="__main__")

with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("148")
    entrees=[]
    def serveur(job,payload):
        entrees.append(job)
        return 429,dict(errors=[dict(code=3036)])
    e["envoyer140"]=serveur
    def lancer(n):
        job=f"{n:032x}"
        p=e["drafts"]/(job+".json")
        e["strategie147"](job,p,{"id":job},[],[])
        return json.loads(p.read_bytes())
    for invalide in [["code"],[1]*7,[True]*6,[-1]*6]:
        try:
            e["dispatch"](dict(action="iska147",id="a"*32,nonce="b"*32,bilan=invalide))
        except ValueError:pass
        else:raise AssertionError()
    e["chaud"]=lambda:True
    assert lancer(1)["etat"]=="chaleur" and not entrees
    e["chaud"]=lambda:False
    assert lancer(2)["etat"]=="quota"
    assert lancer(3)["etat"]=="quota" and len(entrees)==1
    assert e["tenter142"]("d"*32,True)[1]=="quota" and len(entrees)==1
    e["jour"]=lambda:101
    assert lancer(4)["etat"]=="pause" and len(entrees)==1
    e["save"](e["root"]/"iska147.json",[100,6,0])
    reponse=dict(nom="Nacré",renfort=18,vagues=[[[5,65,4,8,2,3],[-5,85,2,7,3,4]]]*3)
    def sortie(plan):
        return {"success":True,"result":{"status":"completed","output":[
                {"type":"reasoning"},{"type":"message","role":"assistant","content":[
                {"type":"output_text","text":json.dumps(plan)}]}]}}
    e["envoyer140"]=lambda j,p:(200,sortie(reponse))
    assert lancer(5)["plan"]==reponse
    assert e["dispatch"](dict(action="iska147",id=f"{5:032x}",nonce="b"*32,bilan=[]))["plan"]==reponse
    for i,plan in enumerate([{**reponse,"script":"test"},{**reponse,"vagues":[]},
                            {**reponse,"nom":"<abc>"},{**reponse,"renfort":20.1},
                            {**reponse,"vagues":[[[5,65,4,8,2,3],[-5,85,2,20,3,4]]]*3}]):
        e["envoyer140"]=lambda j,p:(200,sortie(plan))
        e["save"](e["root"]/"iska147.json",[101,0,0])
        assert lancer(6+i)["etat"]=="invalide"
    assert e["model"] is None
    print("PROTOCOLE_OK • bilan numérique, température, quota partagé, UTC, doublon de ticket, validation et refus")

# Annulation d'une création en vol et conservation du plafond après redémarrage.
import threading
with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("148")
    debut=threading.Event()
    fin=threading.Event()
    appels=[]
    def attendre(job,payload):
        appels.append(job)
        debut.set()
        fin.wait(3)
        return 200,miroir(json.dumps(reponse))
    e["envoyer140"]=attendre
    job="a"*32
    demande=dict(action="iska147",id=job,nonce="b"*32,bilan=[])
    assert e["dispatch"](demande)["etat"]=="analyse" and debut.wait(2)
    assert e["dispatch"](demande)["etat"]=="analyse"
    assert e["dispatch"](dict(demande,id="e"*32))["etat"]=="occupe"
    assert e["dispatch"](dict(action="annuler",id=job))["etat"]=="annule"
    fin.set()
    for _ in range(100):
        if not e["running"]:break
        threading.Event().wait(.01)
    assert not e["running"] and e["dispatch"](demande)["etat"]=="annule"
    nouveau=charger("148")
    nouveau["envoyer140"]=attendre
    job="c"*32
    path=nouveau["drafts"]/(job+".json")
    nouveau["strategie147"](job,path,{"id":job},[],[])
    assert json.loads(path.read_bytes())["etat"]=="pause" and len(appels)==1
    print("ARRET_OK • STOP pendant la création, réponse tardive ignorée, budget persistant")
