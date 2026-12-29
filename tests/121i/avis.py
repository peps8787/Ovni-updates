"""Sur copie importée avec ports libres. Relais de production, réponses du modèle synthétiques."""
import json, os, secrets, shutil, signal, subprocess, sys, tempfile, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

here = Path(__file__).resolve().parent
game = Path(sys.argv[1]).resolve()
shutil.copy(here / "Avis.gd",game)
calls=[]

class Local(BaseHTTPRequestHandler):
    def log_message(self,*a):pass

    def reply(self,r,status=200):
        body = json.dumps(r).encode()
        try:
            self.send_response(status)
            self.send_header("Content-Type","application/json")
            self.send_header("Content-Length",str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        except (BrokenPipeError,ConnectionResetError):
            pass

    def do_GET(self):
        assert self.path=="/health"
        self.reply({"status":"ok"},503 if len(calls)>=3 else 200)

    def do_POST(self):
        q=json.loads(self.rfile.read(int(self.headers['content-length'])))
        assert self.path=="/v1/chat/completions" and q["model"]=="local"
        assert not q["stream"] and q["max_tokens"]<=40
        donnees=json.loads(q["messages"][1]["content"])
        assert set(donnees)=={"action","zone","objectif","risques","pv","danger","pertes","dernier_resultat"}
        calls.append(donnees["action"])
        n=len(calls)
        if n==2:time.sleep(2)
        r={"avis":"garde" if n==1 else ("assaut" if n==2 else "inconnu"),"raison":"danger"}
        self.reply({"choices":[{"message":{"content":json.dumps(r)}}]})

with tempfile.TemporaryDirectory() as dossier, ThreadingHTTPServer(('127.0.0.1',18770),Local) as srv:
    threading.Thread(target=srv.serve_forever,daemon=True).start()
    path=Path(dossier)/'.local/share/alina109i'
    path.mkdir(parents=True)
    key=str(100000000000+secrets.randbelow(900000000000))
    (path/'code').write_text(key)
    env={**os.environ,"ALINA_TEST":key,"HOME":dossier,"XDG_DATA_HOME":dossier+"/data"}
    p=subprocess.Popen(["bash",here.parents[1]/"docs/alina121h.sh"],env=env,stdout=subprocess.DEVNULL)
    try:
        time.sleep(.5)
        assert p.poll() is None
        r=subprocess.run([os.environ.get("GODOT","godot"),"--headless","--fixed-fps","60","--quit-after","300","-s","Avis.gd"],
                         cwd=game,env=env,timeout=140,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        print(r.stdout,"REQUÊTES",calls,flush=True)
        assert not r.returncode and "AVIS_OK" in r.stdout and "ERROR:" not in r.stdout and len(calls)==3
    finally:
        p.send_signal(signal.SIGINT)
        p.wait(timeout=10)
        srv.shutdown()
