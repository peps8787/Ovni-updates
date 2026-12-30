"""Veille locale Termux. Ne reçoit aucune commande système."""
import hmac, os, re, socket, subprocess, time
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

home = Path.home()
jobs = {}
seen = {}

def online(port):
    try:
        with socket.create_connection(('127.0.0.1', port), timeout=.4):
            return True
    except ConnectionRefusedError:
        return False

def wake():
    relay = online(18771)
    if relay and online(18770):
        return
    script = 'chronos70.sh' if relay else 'alina121h.sh'
    if script in jobs and jobs[script].poll() is None:
        return
    if not relay and 'chronos70.sh' in jobs and jobs['chronos70.sh'].poll() is None and not online(18770):
        return
    if not (home / script).is_file():
        raise FileNotFoundError(script)
    print('Alina • lancement', script, flush=True)
    jobs[script] = subprocess.Popen(['bash', str(home / script)], stdin=subprocess.DEVNULL)

class Wake(BaseHTTPRequestHandler):
    def setup(self):
        super().setup()
        self.connection.settimeout(2)

    def log_message(self, *_):
        pass

    def do_POST(self):
        status = 403
        try:
            token = self.headers.get('X-Alina','')
            key = (home / '.local/share/alina109i/code').read_bytes()
            now = time.time()
            for k in list(seen):
                if seen[k] < now:
                    del seen[k]
            if (self.path == '/wake' and re.fullmatch(rb'[0-9]{12}',key)
                and re.fullmatch(r'[0-9]{10}-[0-9a-f]{32}',token)
                and abs(now-int(token[:10])) <= 20 and token not in seen
                and hmac.compare_digest(self.headers.get('X-Sign',''),hmac.digest(key,('wake121x/'+token).encode(),'sha256').hex())):
                seen[token] = now + 42
                wake()
                status = 204
        except (OSError,ValueError,TypeError) as exc:
            print('Vérifier le relais',type(exc).__name__,flush=True)
            status = 503
        self.send_response(status)
        self.end_headers()

if __name__ == '__main__':
    os.umask(0o077)
    with HTTPServer(('127.0.0.1',18772), Wake) as server:
        print('Veille Alina active • laisse cette session ouverte. Ctrl+C pour arrêter.',flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
