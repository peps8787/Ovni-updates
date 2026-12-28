#!/usr/bin/env bash
# Alina 109q — relais local pour Termux et le modèle de Chronos 70
set -eu
umask 077
if ! command -v python3 >/dev/null || ! command -v curl >/dev/null; then
    pkg install -y python curl
fi
exec python3 -u - <<'PY'
import hmac
import json
import os
from pathlib import Path
import re
import secrets
import socket
import subprocess
import threading
import time
from http.server import BaseHTTPRequestHandler, HTTPServer

root = Path.home() / ".local/share/alina109i"
drafts = root / "brouillons"
drafts.mkdir(mode=0o700, parents=True, exist_ok=True)
key_path = root / "code"
if not key_path.exists():
    with key_path.open("x") as f:
        f.write(f"{secrets.randbelow(10**12):012d}")
key = key_path.read_bytes()
if not re.fullmatch(rb"[0-9]{12}", key):
    raise SystemExit("Code local illisible. Vérifie ~/.local/share/alina109i/code.")
url = "http://127.0.0.1:18770/v1/chat/completions"
lock = threading.Lock()
running = {}
cancelled = set()


def trace(*parts):
    # Aucun en-tête, code, identifiant, texte du modèle ou corps HTTP dans les traces.
    print(time.strftime("%H:%M:%S"), "Alina •", *parts)


def encoded(data):
    return json.dumps(data, ensure_ascii=False, allow_nan=False).encode()


def save(path, data):
    tmp = path.with_suffix(".tmp")
    with tmp.open("wb") as f:
        f.write(encoded(data))
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)


def infer(prompt, targets, job):
    # Aucun argument de commande ni chemin ne vient de la réponse du modèle.
    args = ["curl", "-q", "--noproxy", "*", "--silent", "--fail",
            "--connect-timeout", "4", "--max-time", "300", "--max-filesize", "32768",
            "-H", "Content-Type: application/json", "--data-binary", "@-", url]
    with lock:
        if job in cancelled:
            return {}
        process = subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        running[job] = process
    body, _ = process.communicate(encoded(prompt))
    if process.returncode:
        return {"etat": "delai" if process.returncode == 28 else "modele"}
    if len(body) > 32768:
        raise ValueError()
    choice = json.loads(body)["choices"][0]
    message = choice["message"]
    if message.get("refusal") or choice.get("finish_reason") in ("length", "content_filter"):
        raise ValueError()
    proposal = json.loads(message["content"])
    if set(proposal) != {"cible", "variation_pct", "raison", "risque"}:
        raise ValueError()
    pct = proposal["variation_pct"]
    if type(pct) is not int or abs(pct) > 30 or proposal["cible"] not in targets:
        raise ValueError()
    for name in ("raison", "risque"):
        value = proposal[name]
        if not isinstance(value, str) or not 1 <= len(value.strip()) <= 480 or len(value) > 480:
            raise ValueError()
    encoded(proposal)
    if not pct:
        return {"etat": "inchange"}
    return {"etat": "brouillon", "proposition": proposal}


def worker(path, ticket, prompt, targets):
    start = time.monotonic()
    job = ticket["id"]
    try:
        result = infer(prompt, targets, job)
    except (ValueError, KeyError, TypeError, IndexError, OSError, RecursionError):
        result = {"etat": "invalide"}
    with lock:
        try:
            if job not in cancelled:
                save(path, {**ticket, **result, "calcul_ms": round(1000 * (time.monotonic()-start))})
                state = result["etat"]
                trace("combat", ticket["combat"], "•", "brouillon enregistré" if state == "brouillon" else state)
        except OSError:
            trace("écriture impossible, vérifie le stockage Termux.")
        finally:
            running.pop(job, None)


def dispatch(data):
    action = data["action"]
    if action == "test":
        return {"etat": "pret"}
    job = data["id"]
    if not re.fullmatch("[a-f0-9]{32}", job):
        raise ValueError()
    path = drafts / (job + ".json")
    with lock:
        if action not in ("lire", "analyser", "annuler"):
            raise ValueError()
        if action == "annuler":
            # Une annulation reçue avant le POST de départ doit aussi gagner.
            if job not in running and path.exists():
                return {"etat": "termine", "id": job}
            cancelled.add(job)
            process = running.get(job)
            if process is not None and process.poll() is None:
                process.terminate()
            save(path, {"id": job, "etat": "annule"})
            return {"etat": "annule", "id": job}
        if job in cancelled:
            return {"etat": "annule", "id": job}
        if path.exists():
            result = json.loads(path.read_bytes())
            if result["etat"] == "analyse" and job not in running:
                result["etat"] = "interrompu"
            return result
        if action == "lire":
            return {"etat": "absent", "id": job}
        if action != "analyser" or type(data["combat"]) is not int or data["combat"] < 1:
            raise ValueError()
        if running:
            return {"etat": "occupe", "id": job}
        prompt = json.loads(data["requete"])
        if prompt["stream"] is not False or prompt["max_tokens"] != 350 or prompt["model"] != "local":
            raise ValueError()
        fields = prompt["response_format"]["schema"]["properties"]
        targets = fields["cible"]["enum"]
        # La 109i attend 350 à l’entrée. Réduire uniquement le budget rapide
        # transmis au modèle, jamais celui des anciens rapports détaillés.
        if (fields["variation_pct"].get("enum") == [-5, -2, 0, 2, 5]
                and all("enum" in fields[k] for k in ("raison", "risque"))):
            prompt["max_tokens"] = 80
        if not isinstance(targets, list) or not targets or not all(isinstance(t, str) for t in targets):
            raise ValueError()
        ticket = {"id": job, "combat": data["combat"], "etat": "analyse"}
        save(path, ticket)
        running[job] = None
        threading.Thread(target=worker, args=(path, ticket, prompt, targets), daemon=True).start()
        trace("combat", data["combat"], "• pris en charge")
        return ticket


class Relay(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def setup(self):
        super().setup()
        self.connection.settimeout(3)

    def handle(self):
        # Couvre aussi send_error, end_headers, write et le flush final.
        # dispatch a son propre cycle de vie, même si Godot disparaît.
        try:
            super().handle()
        except (ConnectionError, TimeoutError):
            self.close_connection = True
            trace("connexion coupée •", getattr(self, "action_alina", "HTTP"),
                  "• vérifier le ticket dans Mes corrections")

    def do_POST(self):
        try:
            if self.path != "/alina109i" or "Origin" in self.headers or "Transfer-Encoding" in self.headers:
                return self.send_error(403)
            length = int(self.headers["Content-Length"])
            if not 0 < length <= 65536:
                return self.send_error(413)
            data = self.rfile.read(length)
            signature = hmac.digest(key, data, "sha256").hex()
            if not hmac.compare_digest(self.headers.get("X-Alina", ""), signature):
                return self.send_error(403)
            request = json.loads(data)
            if not isinstance(request, dict):
                raise ValueError()
            if request.get("action") in ("test", "analyser", "lire", "annuler"):
                self.action_alina = request["action"]
            reply = encoded(dispatch(request))
        except (ValueError, KeyError, TypeError, IndexError, AttributeError, RecursionError):
            return self.send_error(400)
        except (ConnectionError, TimeoutError):
            raise
        except OSError:
            return self.send_error(507)
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(reply)))
        self.send_header("X-Alina", hmac.digest(key, data + b"\n" + reply, "sha256").hex())
        self.end_headers()
        self.wfile.write(reply)


try:
    server = HTTPServer(("127.0.0.1", 18771), Relay)
except OSError:
    raise SystemExit("Port 18771 occupé. Vérifie si le relais Alina est déjà lancé.")
model = None
try:
    try:
        with socket.create_connection(("127.0.0.1", 18770), timeout=1):
            print("Modèle déjà lancé dans une autre session.")
    except OSError:
        launcher = Path.home() / "chronos70.sh"
        if not launcher.is_file():
            raise SystemExit("Lance d’abord Chronos 70 ou installe ~/chronos70.sh.")
        model = subprocess.Popen(["bash", str(launcher)])
    if model is not None:
        print("En attente du serveur local de Chronos…")
        while model.poll() is None:
            try:
                with socket.create_connection(("127.0.0.1", 18770), timeout=1):
                    break
            except OSError:
                time.sleep(0.5)
        if model.poll() is not None:
            raise SystemExit("Le modèle n’a pas démarré. Vérifie ~/chronos70.sh.")
    print("Alina 109q • code privé à saisir dans Relais Termux :", key.decode())
    print("Garde cette session ouverte. Ctrl+C pour arrêter le relais.")
    server.timeout = 0.5
    while True:
        if model is not None and model.poll() is not None:
            trace("modèle arrêté • relance Chronos 70 pour les nouveaux calculs")
            model = None  # Les brouillons restent consultables.
        server.handle_request()
except KeyboardInterrupt:
    pass
finally:
    server.server_close()
    with lock:
        for process in running.values():
            if process is not None and process.poll() is None:
                process.terminate()
    if model is not None and model.poll() is None:
        model.terminate()
PY
