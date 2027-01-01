"""Rejeu local des deux moteurs distants. Aucun compte réel."""
import json, os, tempfile
from unittest.mock import patch
from cartes import charger, miroir
from diagnostic import TEXTE
with tempfile.TemporaryDirectory() as h, patch.dict(os.environ, HOME=h, ALINA_LOCAL_140=""):
    e=charger("143")
    def lire(s):
        return json.loads(e["lire140"](miroir(s)))
    ancien=lire(TEXTE)
    assert "duree" not in ancien
    for t in (0.25, 4, 9.99, 123, 1234567.89):
        brut=TEXTE.rstrip()+"\nR "+str(t)
        assert lire(brut)==dict(ancien,duree=t)
        assert lire("".join(c*2 if c!="\n" else c for c in brut))==dict(ancien,duree=t)
    for t in ("0","-3","NaN","Inf","x","1e9999","2\nR 5"):
        try: lire(TEXTE.rstrip()+"\nR "+t)
        except e["Refus140"]:pass
        else: raise AssertionError(t)
    for t in (True, None, {}, 10**400, float("inf"), -2):
        try:e["valider140"](json.dumps(dict(ancien,duree=t)))
        except ValueError:pass
        else:raise AssertionError(t)
    prompt=dict(messages=[dict(role="user",content="test")],response_format=dict(schema=e["schema140"]()))
    for flag in (True,False):
        msg=e["pistes_vierges"](prompt,flag)
        assert ("duree" in msg["response_format"]["schema"]["required"])==flag
        assert ("duree" in msg["messages"][0]["content"])==flag
        assert "duree" not in prompt["response_format"]["schema"]["required"]
    for engine in ("GPT-OSS 120B","Qwen 32B"):
        def servir(job,msg):
            assert "R: Choose" in msg["messages"][0]["content"]
            if engine=="Qwen 32B" and msg.get("_120"):return 503,{}
            return 200,miroir(TEXTE.rstrip()+"\nR 29.5")
        with patch.dict(e,envoyer140=servir):
            s,r,o=e["tenter142"]("a"*32,duree=True)
            assert not r and o==engine and json.loads(s)["duree"]==29.5
    print("DUREE_OK • 17 et 18 champs, décimales, 1234567.89 s, copie doublée, refus invalides, 120B et 32B simulés, schéma 3B")
