"""Refus, quota partagé, température et reprises. Profil jetable sans réseau."""
from pathlib import Path
import json
import os
import secrets
import tempfile
from unittest.mock import patch
from cartes import charger, ici, miroir, texte

brut=(ici/"astre-brut.json").read_text()
attendu=json.loads((ici/"rejeu3b.json").read_text())


def tester(e):
    def creer(local=False):
        identifiant=secrets.token_hex(16)
        chemin=e["drafts"]/(identifiant+".json")
        e["running"][identifiant]=None
        e["carte141"](chemin,dict(id=identifiant,etat="analyse",carte141=True,suivi140b=True),local)
        assert not e["running"] and not e["activite"]
        return json.loads(chemin.read_text())

    appels=[]
    def distant(job,payload):
        appels.append("32")
        return 200,miroir(texte)
    def secours(prompt,targets,job):
        appels.append("3")
        return {"brut":brut}
    e.update(envoyer140=distant,infer=secours)
    assert creer()["origine"]=="Qwen 32B" and appels==["32"]
    with patch.dict(e,chaud=lambda:True):
        assert creer()["etat"]=="chaleur" and appels==["32"]
    with patch.dict(e,cloud=None):
        assert creer()["motif"]=="local" and appels==["32","3"]
    with patch.dict(e,envoyer140=lambda *a:(200,miroir(texte,fin="length"))):
        rep=creer()
        assert rep["motif"]=="tronquee" and rep["plan"]==attendu
    with patch.dict(e,envoyer140=lambda *a:(0,{})):
        assert creer()["motif"]=="reseau"
    with patch.dict(e,envoyer140=lambda *a:(200,miroir('{"volumes":[]}'))):
        assert creer()["motif"]=="invalide"
    print("RELAIS_OK • 32B seul si accepté, température, mode local, réseau, réponse tronquée et géométrie refusée")

    def incomplet(prompt,targets,job):
        return {"brut":brut if "grammar" in prompt else "{"}
    with patch.dict(e,infer=incomplet):
        assert creer(True)["plan"]==attendu
    with patch.dict(e,infer=lambda *a:{"brut":"{}"}):
        rep=creer(True)
        assert rep["etat"]=="invalide" and "plan" not in rep and "origine" not in rep
    with patch.dict(e,envoyer140=lambda *a:(429,{"errors":[{"code":3036}]})):
        assert creer()["motif"]=="quota"
    # Configuration et quota relus après une nouvelle initialisation du relais.
    neuf=charger("141")
    neuf["envoyer140"]=lambda *a:(_ for _ in ()).throw(AssertionError("appel distant pendant le quota"))
    assert neuf["tenter140"]("0"*32,True)==(None,"quota")
    assert neuf["tenter140"]("1"*32)==(None,"quota")
    print("REPRISE_OK • deuxième format local, échec sans enregistrement, quota persistant pour les deux activités")


if __name__=="__main__":
    with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
        tester(charger("141"))
