"""Lancer sur une copie de test du projet Godot, jamais sur une partie."""
import argparse
import json
import os
from pathlib import Path
import signal
import socket
import subprocess
import sys
import tempfile
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = Path(__file__).resolve().parent


class Modele(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def send_json(self, data, status=200):
        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            if time.monotonic() < self.server.pret:
                return self.send_json({"status":"loading"},503)
            return self.send_json({"status":"ok"})
        if self.path == "/v1/models":
            return self.send_json({"data":[{"id":"qwen2.5-1.5b-instruct"}]})
        self.send_error(404)

    def do_POST(self):
        assert self.path == "/v1/chat/completions"
        demande = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        ctx = json.loads(demande["messages"][1]["content"])
        assert ctx["compagnon134"] == "Ahsoka"
        code = ctx["programme"]
        code["main"] = "gauche" if code["main"] == "droite" else "droite"
        self.send_json({"choices":[{"finish_reason":"stop","message":{"content": json.dumps(code)}}]})


def run(args):
    with tempfile.TemporaryDirectory() as dossier:
        home = Path(dossier)
        env = dict(os.environ, HOME=dossier, XDG_DATA_HOME=dossier+"/local",
                   XDG_CONFIG_HOME=dossier+"/config", XDG_CACHE_HOME=dossier+"/cache",TEST_DUO="1")
        for port in (18770,18771):
            with socket.socket() as sock:
                sock.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
                sock.bind(("127.0.0.1",port))
        script = HERE.parents[1] / "docs/alina130i.sh"
        cle = home/".local/share/alina109i/code"
        env["CLE_BANC"] = str(cle)
        if args.gguf:
            modele = home/".local/share/chronos70/qwen2.5-1.5b-instruct-q4_k_m.gguf"
            modele.parent.mkdir(parents=True)
            modele.symlink_to(args.gguf.resolve(strict=True))
            cmd = ["bash",str(script)]
        else:
            relais = script.read_text().split("exec python3 -u - <<'PY'\n",1)[1].rsplit('\nPY',1)[0]
            (home/"relais.py").write_text(relais)
            (home/"chronos130i.sh").write_text('exec "$PYTHON_BANC" "$BANC" --modele\n')
            env.update(PYTHON_BANC=sys.executable,BANC=str(Path(__file__).resolve()),
                       RETARD=str(args.retard),CHARGE=str(args.charge))
            cmd = [sys.executable,"-u",str(home/"relais.py")]
        process = subprocess.Popen(cmd,env=env,cwd=home,start_new_session=True,
                                   stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        interruptions = []

        def journal():
            for ligne in process.stdout:
                if b"Connexion coup" in ligne or b"Test interrompu" in ligne:
                    interruptions.append("HTTP" if b"Connexion coup" in ligne else "test")
        lecteur = threading.Thread(target=journal,daemon=True)
        lecteur.start()
        try:
            for _ in range(500):
                if cle.exists() and cle.stat().st_size==12:break
                assert process.poll() is None,"Démarrage du relais impossible"
                time.sleep(.02)
            assert cle.exists()
            p=subprocess.run(["godot","--headless","--max-fps","60","-s",str(HERE/"Liaison.gd")],
                             env=env,cwd=args.projet,timeout=125,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            assert cle.read_bytes() not in p.stdout
            print(p.stdout.decode())
            assert not p.returncode and b"LIAISON_OK" in p.stdout and b"ERROR:" not in p.stdout
        finally:
            if process.poll() is None:os.killpg(process.pid,signal.SIGTERM)
            process.wait(timeout=10)
            lecteur.join(timeout=3)
        assert not interruptions, interruptions
        print("Relais 130i • aucune coupure signalée")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("projet",nargs="?",type=Path)
    parser.add_argument("--gguf",type=Path)
    parser.add_argument("--retard",type=float,default=0)
    parser.add_argument("--charge",type=float,default=0)
    parser.add_argument("--modele",action="store_true")
    args=parser.parse_args()
    if args.modele:
        time.sleep(float(os.environ["RETARD"]))
        with ThreadingHTTPServer(("127.0.0.1",18770),Modele) as serveur:
            serveur.pret=time.monotonic()+float(os.environ["CHARGE"])
            serveur.serve_forever()
    else:
        assert args.projet and (args.projet/"project.godot").is_file()
        run(args)
