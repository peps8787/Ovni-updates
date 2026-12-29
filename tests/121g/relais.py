"""Utiliser uniquement sur machine de test sans session Termux, dans un projet jetable."""
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
import os,json,threading,subprocess,tempfile,sys,time,signal,shutil
from pathlib import Path
from contextlib import contextmanager
here=Path(__file__).resolve().parent
docs=here.parents[1]/'docs'
game=Path(sys.argv[1]).resolve()
shutil.copy(here/'Relais.gd',game)
home=Path(tempfile.mkdtemp())
env={**os.environ,'HOME':str(home)}
path=home/'.local/share/alina109i'
path.mkdir(parents=True)
(path/'code').write_text('123456789012')
class Local(BaseHTTPRequestHandler):
 def log_message(self,*a):pass
 def reply(self,r):
  body=json.dumps(r).encode(); self.send_response(200);self.send_header('Content-Type','application/json');self.send_header('Content-Length',str(len(body)));self.end_headers();self.wfile.write(body)
 def do_GET(self): self.reply({'default_generation_settings':{'n_ctx':8192}})
 def do_POST(self):
  q=json.loads(self.rfile.read(int(self.headers['content-length'])))
  if self.path=='/alina109i':
   self.reply({'etat':'pret','duo':117});return
  obj={k:(p['enum'][0] if 'enum' in p else p.get('minimum','Test du modèle')) for k,p in q['response_format']['schema']['properties'].items()}
  if 'pour' in obj:obj.update(a=0,b=20,c=10,d=0,duree=3,nom="Essai "+str(len(q['messages']))+str(time.time_ns())[-5:])
  self.reply({'choices':[{'finish_reason':'stop','message':{'content':json.dumps(obj)}}]})
@contextmanager
def http(port):
 with ThreadingHTTPServer(('127.0.0.1',port),Local) as srv:
  threading.Thread(target=srv.serve_forever,daemon=True).start()
  try:yield
  finally:srv.shutdown()
def essai(mode):
 p=subprocess.run(['godot','--headless','-s','Relais.gd','--',mode],timeout=42,capture_output=True,env=env,cwd=game,text=True)
 print(p.stdout,p.stderr[:600],flush=True)
 assert not p.returncode and 'RELAIS_OK '+mode in p.stdout and 'SCRIPT ERROR' not in p.stderr
@contextmanager
def relais(nom):
 p=subprocess.Popen(['bash',docs/nom],env=env,stdout=subprocess.DEVNULL)
 time.sleep(.5)
 assert p.poll() is None
 try:yield
 finally:
  p.send_signal(signal.SIGINT);p.wait(timeout=8)
def retenter(msg):
 p=subprocess.run(['bash',docs/'alina121g.sh'],env=env,text=True,capture_output=True,timeout=8)
 assert msg in p.stdout+p.stderr
 print('PORT_OK',msg,flush=True)
with http(18770):
 with relais('alina121g.sh'):
  retenter('déjà actif et vérifié')
  essai('ok')
  essai('reprise')
 with relais('alina109q.sh'):
  retenter('Ancien relais')
  essai('ancien')
 with http(18771):
  retenter('non vérifié')
  essai('invalide')
 essai('eteint')
