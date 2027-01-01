"""Lanceur intact et vrai 3B sur Linux. Seul Workers AI est simulé."""
from contextlib import closing
from http.client import HTTPConnection
from pathlib import Path
import hmac
import json
import os
import secrets
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import time
from unittest.mock import patch

from diagnostic import charger, miroir
from rejeu import attendu

ROOT = Path(__file__).resolve().parents[2]


def verifier(home, modele):
    for port in (18770, 18771):
        with socket.socket() as controle:
            controle.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            controle.bind(("127.0.0.1", port))
    e = charger("140d")
    prive = e["config"].read_bytes()
    cle = e["key"]
    fichier = home / ".local/share/chronos70/qwen2.5-3b-instruct-q4_k_m.gguf"
    fichier.parent.mkdir(parents=True)
    fichier.symlink_to(modele)
    # Contrôler le transport Cloudflare sans contacter le service.
    (home / "reponse").write_text(json.dumps(miroir()))
    double = home / "curl"
    double.write_text("#!" + sys.executable + "\n" + """
import json, os, sys
from pathlib import Path
h = Path.home()
if "--config" not in sys.argv:
    assert sys.argv[-1] == "http://127.0.0.1:18770/v1/chat/completions"
    with (h / "ordre").open("a") as f: f.write("L")
    os.execv(os.environ["CURL_BANC"], ["curl", *sys.argv[1:]])
assert "@cf/qwen/qwen2.5-coder-32b-instruct" in sys.stdin.read()
with (h / "ordre").open("a") as f: f.write("D")
if (h / "ordre").read_text()=="D":
    message = json.loads(sys.argv[-1])["messages"][0]["content"]
    (h / "pistes").write_text(message.splitlines()[-2])
    print((h / "reponse").read_text())
    print("200",end="")
else:
    print(json.dumps(dict(success=False, errors=[dict(code=3036)])))
    print("429",end="")
""")
    double.chmod(0o700)
    env = dict(os.environ, CURL_BANC=shutil.which("curl"), PATH=str(home)+":"+os.environ["PATH"])
    job = secrets.token_hex(16)
    consigne = (ROOT / "outils/139/Demande.gdpart").read_text().split('"""')[1]
    q = dict(model="local", stream=False, max_tokens=230, pistes_vierges=True,
             cloudflare140=True, diagnostic140a=True, suivi140b=True,
             messages=[dict(role="user",content=consigne)],
             response_format=dict(type="json_object",schema=e["schema140"]()))
    def appel(action):
        envoi = dict(action=action, id=job, nonce=secrets.token_hex(16))
        if action=="creer117":
            envoi["requete"]=q
        brut=json.dumps(envoi).encode()
        def signer(b):
            return hmac.digest(cle,b,"sha256").hex()
        with closing(HTTPConnection("127.0.0.1",18771,timeout=10)) as c:
            c.request("POST","/alina109i",brut,{"X-Alina":signer(brut)})
            rep=c.getresponse()
            corps=rep.read()
            assert rep.status==200 and signer(brut+b"\n"+corps)==rep.getheader("X-Alina")
            return json.loads(corps)
    journal=home/"journal"
    with journal.open("wb") as sortie:
        p=subprocess.Popen(["bash",str(ROOT / "docs/alina140d.sh")],cwd=home,env=env,
                           stdout=sortie,stderr=subprocess.STDOUT,start_new_session=True)
    try:
        limite=time.monotonic()+120
        while b"Alina 140d" not in journal.read_bytes():
            assert p.poll() is None and time.monotonic()<limite
            time.sleep(.2)
        assert e["key_path"].read_bytes()==cle and e["config"].read_bytes()==prive
        assert appel("creer117")["etat"]=="analyse"
        print("PRIVE_OK • association et configuration jetables conservées, GGUF validé")
        limite=time.monotonic()+540
        precedent=0
        while True:
            r=appel("lire")
            if len(r["essais"])!=precedent:
                precedent=len(r["essais"])
                print("RÉCEPTION",precedent,"/ 3 •",r["origines"][-1])
            if r["etat"]!="analyse":break
            assert p.poll() is None and time.monotonic()<limite
            time.sleep(.5)
        assert r["etat"]=="termine" and all(r["essais"])
        assert r["origines"]==["Qwen 32B","Qwen 3B","Qwen 3B"] and r["motifs"]==["","quota","quota"]
        assert (home/"ordre").read_text()=="DDLL"
        ordre=[s.split()[1] for s in (home/"pistes").read_text().rstrip(".").split(", ")]
        assert json.loads(r["essais"][0])==attendu(ordre)
        for brut in r["essais"][1:]:
            e["valider140"](brut)
        assert not any(v in journal.read_bytes() for v in (cle,b"b"*32,b"x"*40))
        print("SECOURS_REEL_OK • 1 réponse rejouée, quota 3036 simulé, 2 réponses du vrai 3B local")
    finally:
        if p.poll() is None:os.killpg(p.pid,signal.SIGTERM)
        p.wait(timeout=10)


if __name__=="__main__":
    with tempfile.TemporaryDirectory() as dossier, patch.dict(os.environ, HOME=dossier, ALINA_LOCAL_140=""):
        verifier(Path(dossier),Path(sys.argv[1]).resolve(strict=True))
