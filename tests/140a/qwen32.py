"""Essai facultatif sur CPU avec Qwen2.5-Coder-32B-Instruct Q2_K. Aucun accès Cloudflare."""
import argparse
import hashlib
from http.client import HTTPConnection, HTTPException
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time
from unittest.mock import patch

from diagnostic import charger

EMPREINTE = "f52ef0a00588ef72ee23b8a40cb7a77143efad9786ac47a27ee318ded1a58f91"


def local(methode, route, corps=None):
    client = HTTPConnection("127.0.0.1", 18772, timeout=3600 if corps else 2)
    try:
        client.request(methode, route, corps, {"Content-Type": "application/json"})
        rep = client.getresponse()
        return rep.status, json.loads(rep.read(65536))
    finally:
        client.close()


def tester(gguf, sortie):
    with gguf.open("rb") as f:
        assert hashlib.file_digest(f, "sha256").hexdigest() == EMPREINTE
    e = charger()
    requete = e["demande140"]()
    # Même message et mêmes contraintes, en syntaxe llama.cpp.
    schema = requete["response_format"]["json_schema"]
    requete.update(model="local", response_format={"type": "json_object", "schema": schema})
    print("MODELE_OK • Qwen2.5-Coder-32B-Instruct Q2_K vérifié, calcul local", flush=True)
    processus = subprocess.Popen(["llama-server", "--host","127.0.0.1", "--port","18772",
                                 "-m", str(gguf), "-c","2048", "-np","1", "-ngl","0",
                                 "-b","256", "-ub","128", "-t","4", "--no-webui", "--cache-ram","0"])
    try:
        for _ in range(600):
            assert processus.poll() is None
            try:
                if local("GET","/health")[0] == 200:
                    break
            except (OSError, HTTPException):
                pass
            time.sleep(.5)
        else:
            raise TimeoutError("Chargement du 32B")
        debut = time.monotonic()
        statut, rep = local("POST", "/v1/chat/completions", json.dumps(requete).encode())
        assert statut == 200 and processus.poll() is None
        texte = e["lire140"]({"result": rep})
        assert json.loads(texte) == json.loads(rep["choices"][0]["message"]["content"])
        with sortie.open("x") as f:
            f.write(texte)
        print("LECTURE_32B_OK • 14 pistes, titre, saut et rythme sans retouche • %d s" % (time.monotonic() - debut))
    finally:
        processus.terminate()
        processus.wait(timeout=60)


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("gguf",type=Path)
    p.add_argument("sortie",type=Path)
    args = p.parse_args()
    with tempfile.TemporaryDirectory() as dossier, patch.dict(os.environ, HOME=dossier, ALINA_LOCAL_140="1"):
        tester(args.gguf, args.sortie)
