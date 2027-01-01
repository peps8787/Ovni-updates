"""Llama-server sur 127.0.0.1:18770, Qwen2.5 3B. Quota distant simulé."""
from pathlib import Path
import json
import os
import secrets
import sys
import tempfile
import time
from unittest.mock import patch
from cartes import charger

with tempfile.TemporaryDirectory() as h, patch.dict(os.environ, HOME=h, ALINA_LOCAL_140=""):
    e=charger("141")
    e.update(envoyer140=lambda job,payload:(429,dict(errors=[dict(code=3036)])))
    def appel(action):
        v=dict(id=job,nonce=secrets.token_hex(16),action=action)
        if action=="carte141":
            v["local"]=False
        return e["dispatch"](v)
    job=secrets.token_hex(16)
    assert appel("carte141")["etat"]=="analyse"
    limite=time.monotonic()+2500
    while True:
        rep=appel("lire")
        if rep["etat"]!="analyse":
            break
        assert time.monotonic()<limite
        time.sleep(1)
    assert rep["etat"]=="termine" and rep["motif"]=="quota" and rep["origine"]=="Qwen 3B"
    plan=rep["plan"]
    assert e["verifier141"](plan)==plan
    print("SECOURS_REEL_OK",plan["nom"],plan["taille"],len(plan["volumes"]),"volumes")
    if len(sys.argv)>1:
        with Path(sys.argv[1]).open("x") as f:
            print(json.dumps(plan,ensure_ascii=False),file=f)
