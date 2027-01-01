"""Simulations Workers AI et rejeu 3B. Aucun appel au compte du joueur."""
from pathlib import Path
import json
import os
import subprocess
import sys
import tempfile
import threading
from unittest.mock import patch

ici=Path(__file__).resolve().parents[1] / "142"
sys.path.insert(0,str(ici.parent/"140d"))
from diagnostic import charger, miroir
from rejeu import lecture

# Plan de test, jamais envoyé au modèle et jamais distribué dans le jeu.
plan = dict(nom="Faille Azur",taille=[32,27],depart=[1,2],but=[29,24],mode="atteindre",
            ennemis=[[10,13],[25,12]], volumes=[
                [4,5,3,4,5,0,0,188],[12,5,3,4,5,0,0,220],
                [9,16,3,2,7,0,1,25],[20,19,4,4,4,0,2,16],
                [4,5,11,3,1,5,0,199],[22,3,3,5,8,0,0,220],
                [15,14,2,2,3,0,1,50],[2,21,5,2,4,0,0,175]])
texte=json.dumps(plan)


def verifier(e):
    lecture(e)
    assert e["verifier141"](plan)==plan
    assert e["verifier141"](json.loads((ici/"astre-brut.json").read_text()))==json.loads((ici/"rejeu3b.json").read_text())
    for champ,valeur in (("taille",[1,2]),("nom","Carte|ici"),("depart",[0,0,0]),
                         ("but",[1,2]),("mode","code"),("ennemis",[]),("volumes",[]),
                         ("volumes",[[0,0,1,1,True,0,0,13]]*12),("code",1)):
        try:
            e["verifier141"]({**plan,champ:valeur})
        except e["Refus140"]:
            continue
        raise AssertionError(champ)
    conflit=miroir(texte)
    conflit["result"]["response"]=texte+" "
    for rep in [conflit,miroir(texte,"length"),miroir(texte,tool_calls=[{}]),miroir('{"nom":"x",'+texte[1:])]:
        with patch.dict(e,envoyer140=lambda *a:(200,rep),pause_cf=(0,"")):
            assert e["tenter140"]("b"*32,True)[0] is None
    with patch.dict(e,envoyer140=lambda *a:(200,miroir(texte))):
        assert e["tenter140"]("c"*32,True)==(plan,"")
    print("PROTOCOLE_OK • contrôle du JSON, fin, outils, copies, limites, silence des secrets")


def tester(jeu,source="astre-brut.json"):
    with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home,ALINA_LOCAL_140=""):
        e=charger("143")
        verifier(e)
        delai=threading.Event()
        appels=[]
        def distant(job,payload):
            assert e["key"].decode() not in json.dumps(payload)
            assert "poste_" not in str(payload) and "Faille Azur" not in str(payload)
            assert payload["_120"]
            appels.append("120")
            if len(appels)==1:
                return 200,miroir(texte)
            return 429,dict(errors=[dict(code=3036)])
        def local(prompt,targets,job):
            assert prompt["model"]=="local" and ("grammar" in prompt or "response_format" in prompt)
            appels.append("3")
            if len(appels)>3:
                delai.wait(8)
            return {"brut":(ici/source).read_text()}
        e.update(envoyer140=distant,infer=local)
        server=e["Serveur"](("127.0.0.1",18771),e["Relay"])
        threading.Thread(target=server.serve_forever,daemon=True).start()
        try:
            env=dict(os.environ,TEST_DUO="1",CLE_BANC=str(e["key_path"]),
                     XDG_CACHE_HOME=home+"/cache",XDG_CONFIG_HOME=home+"/config",XDG_DATA_HOME=home+"/local")
            p=subprocess.run(["godot","--headless","--max-fps","60","--quit-after","3000","-s",str(ici/"Cartes.gd")],
                     cwd=jeu,env=env,timeout=100,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            assert e["key"] not in p.stdout
            print(p.stdout.decode())
            assert not p.returncode and b"ERROR:" not in p.stdout and b"CARTES_OK" in p.stdout
            assert appels==["120","120","3","3"],appels
            assert sorted(json.loads(f.read_text())["etat"] for f in e["drafts"].glob("*.json"))==["annule","termine","termine"]
            assert e["tenter140"]("e"*32)==(None,"quota")
            e.update(jour=lambda:101,envoyer140=lambda *a:(200,miroir(texte)))
            assert e["tenter140"]("f"*32,True)==(plan,"")
            print("QUOTA_OK • 3036 commun aux gestes et cartes, reprise au jour UTC suivant")
        finally:
            delai.set()
            server.shutdown()
            server.server_close()


if __name__=="__main__":
    tester(*sys.argv[1:])
