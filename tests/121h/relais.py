"""Tester avec un projet jetable 121h déjà importé et les deux ports libres."""
import json, os, secrets, shutil, signal, subprocess, sys, tempfile, threading, time
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

here = Path(__file__).resolve().parent
docs = here.parents[1] / "docs"
game = Path(sys.argv[1]).resolve()
shutil.copy(here / "Reconnexion.gd",game)
version = os.environ.get("GODOT","godot")
key = str(100000000000+secrets.randbelow(900000000000))
calls=[]

class Local(BaseHTTPRequestHandler):
    def log_message(self,*a):pass
    def reply(self,r,status=200):
        stream = isinstance(r,bytes)
        body = r if stream else json.dumps(r).encode()
        self.send_response(status)
        self.send_header("Content-Type","text/event-stream" if stream else "application/json")
        self.send_header("Content-Length",str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def do_GET(self):
        if self.path=="/health":
            self.reply({"status":"ok"},self.server.health)
        else:
            self.reply({"default_generation_settings":{"n_ctx":8192}})
    def do_POST(self):
        q=json.loads(self.rfile.read(int(self.headers['content-length'])))
        if self.path=='/alina109i':
            self.reply({'etat':'pret','duo':117})
            return
        assert self.path=="/v1/chat/completions" and q["model"]=="local"
        if q["stream"]:
            code=q["max_tokens"]>500
            calls.append("code" if code else "dialogue")
            text="func triple(n: int) -> int:\n\treturn n * 3" if code else "La gravité de test est faible."
            event=json.dumps({"choices":[{"delta":{"content":text},"finish_reason":"stop"}]})
            return self.reply(("data: "+event+"\n\ndata: [DONE]\n\n").encode())
        schema=q.get("response_format",{}).get("schema",{})
        obj={k:(p['enum'][0] if 'enum' in p else p.get('minimum','Essai du modèle')) for k,p in schema.get("properties",{}).items()}
        if 'pour' in obj:
            calls.append("compagnons")
            obj.update(a=0,b=20,c=10,d=0,duree=3,nom="Essai "+str(len(calls)))
        elif "variation_pct" in obj:
            calls.append("analyse")
            time.sleep(1.3)
        elif q["max_tokens"]==86:
            calls.append("studio")
            obj={"color":"bleu","count":4,"size":12}
        elif obj:calls.append("b2")
        self.reply({'choices':[{'finish_reason':'stop','message':{'content':json.dumps(obj)}}]})

@contextmanager
def http(port,health=200):
    with ThreadingHTTPServer(('127.0.0.1',port),Local) as srv:
        srv.health=health
        threading.Thread(target=srv.serve_forever,daemon=True).start()
        try:yield
        finally:srv.shutdown()

def environnement(home):
    return {**os.environ,'HOME':str(home),'XDG_DATA_HOME':str(home/'data'),'ALINA_TEST':key}

def essai(mode,home):
    p=subprocess.Popen([version,'--headless','-s','Reconnexion.gd','--',mode],cwd=game,env=environnement(home),
        stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    timer=threading.Timer(60,p.terminate)
    timer.start()
    try:
        log=[]
        for line in p.stdout:
            log.append(line)
            print(line.rstrip(),flush=True)
            if 'SCRIPT ERROR' in line:
                print(p.stdout.readline(),flush=True)
                p.terminate()
                break
        assert not p.wait(timeout=6) and 'TEST_OK '+mode in ''.join(log) and 'ERROR:' not in ''.join(log)
    finally:
        timer.cancel()
        if p.poll() is None:p.terminate()
        p.wait(timeout=6)

@contextmanager
def relais(nom,home):
    path=home/'.local/share/alina109i'
    path.mkdir(parents=True,exist_ok=True)
    (path/'code').write_text(key)
    p=subprocess.Popen(['bash',docs/nom],env=environnement(home),stdout=subprocess.DEVNULL)
    try:
        time.sleep(.5)
        assert p.poll() is None
        yield
    finally:
        p.send_signal(signal.SIGINT)
        p.wait(timeout=8)

with tempfile.TemporaryDirectory() as dossier:
    tmp=Path(dossier)
    for mode,script in [('ancien','alina109q.sh'),('complet','alina121h.sh')]:
        calls.clear()
        home=tmp/mode
        with http(18770), relais(script,home):
            p=subprocess.run(['bash',docs/'alina121h.sh'],env=environnement(home),text=True,capture_output=True,timeout=8)
            assert not p.returncode and 'Réactiver tout' in p.stdout and key not in p.stdout
            essai(mode,home)
            print("REQUÊTES",calls,flush=True)
            assert calls[:3]==["analyse","b2","b2"] and calls.count("analyse")==1 and calls.count("compagnons")==3
            assert {"dialogue","code","studio"}.issubset(calls)
            essai("reprise",home)
            essai("desactive",home)
        if "court" in sys.argv:break
    else:
        with http(18770),relais('alina121h.sh',tmp/'securite'):
            for mode in ('chaud','sans','stop'):essai(mode,tmp/mode)
        with http(18771):essai("faux",tmp/"faux")
        essai("eteint",tmp/"eteint")
        with http(18770,503),relais('alina121h.sh',tmp/'chargement'):essai("charge",tmp/"charge")
        with http(18770,500):
            with relais('alina121h.sh',tmp/'modele'):essai("modele",tmp/"modele")
