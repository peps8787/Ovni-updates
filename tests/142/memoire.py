"""Essai Linux isolé. Fournir le GGUF existant, sans données joueur."""
import json
import os
from pathlib import Path
import signal
import socket
import subprocess
import sys
import tempfile
import time
from http.client import HTTPConnection

def actif(port):
    with socket.socket() as s:
        return s.connect_ex(("127.0.0.1",port))==0

def requete(path,p=None):
    c=HTTPConnection("127.0.0.1",18770,timeout=180)
    try:
        c.request("POST" if p else "GET",path,json.dumps(p) if p else None,
                  {"Content-Type":"application/json"})
        r=c.getresponse()
        assert r.status==200
        return json.loads(r.read())
    finally:
        c.close()

def attendre(condition,secondes):
    fin=time.monotonic()+secondes
    while not condition():
        assert time.monotonic()<fin and proc.poll() is None
        time.sleep(.25)

assert not any(map(actif,(18770,18771,18772)))
with tempfile.TemporaryDirectory() as h:
    gguf=Path(h)/".local/share/chronos70/qwen2.5-3b-instruct-q4_k_m.gguf"
    gguf.parent.mkdir(parents=True)
    gguf.symlink_to(Path(sys.argv[1]).resolve(strict=True))
    script=Path(__file__).resolve().parents[2]/"docs/alina142.sh"
    with tempfile.TemporaryFile() as log:
        proc=subprocess.Popen(["bash",script,"--local"],env=dict(os.environ,HOME=h),
                              start_new_session=True,stdout=log,stderr=log)
        try:
            attendre(lambda:actif(18770),10)
            assert requete("/health")["status"]=="ok"
            assert requete("/v1/models")["data"][0]["id"]==gguf.name
            assert not actif(18772)
            print("SONDES_OK • 3B absent au démarrage",flush=True)
            rep=requete("/v1/chat/completions",dict(model="local",stream=False,max_tokens=3,
                           messages=[dict(role="user",content="Bonjour")]))
            assert rep["choices"][0]["message"]["content"] and actif(18772)
            print("LOCAL_OK • vrai 3B chargé à la demande",flush=True)
            debut=time.monotonic()
            attendre(lambda:not actif(18772),75)
            assert time.monotonic()-debut>=59 and requete("/health")["status"]=="ok"
            print("MEMOIRE_OK • arrêt du 3B après 60 secondes, relais accessible")
        finally:
            if proc.poll() is None:
                proc.send_signal(signal.SIGINT)
                try:
                    proc.wait(10)
                except subprocess.TimeoutExpired:
                    os.killpg(proc.pid,signal.SIGKILL)
                    proc.wait()
