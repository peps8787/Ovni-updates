"""Linux, ports 18770 et 18771 libres. Donner le dossier ovni de la 109h ou 109i, ou de la 109j avec --retour109j."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from zipfile import ZipFile

here = Path(__file__).resolve().parent
repo = here.parents[1]
retour = "--retour109j" in sys.argv[2:]
godot = shutil.which(os.environ.get("GODOT", "godot"))


class Model(BaseHTTPRequestHandler):
    def do_POST(self):
        assert self.path == "/v1/chat/completions"
        request = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        assert type(request["max_tokens"]) is int
        targets = request["response_format"]["schema"]["properties"]["cible"]["enum"]
        proposal = dict(cible=targets[0], variation_pct=10,
                        raison="Tester une réserve différente pendant la garde.",
                        risque="Laisser passer un tir pendant un assaut.")
        reply = {"choices": [{"message": {"content": json.dumps(proposal)}}]}
        body = json.dumps(reply).encode()
        time.sleep(1)
        self.send_response(200)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        try:
            self.wfile.write(body)
        except BrokenPipeError:
            pass  # STOP coupe la connexion.


def prepare(folder):
    package = "Retour-109j.zip" if retour else "109i-Alina.zip"
    with ZipFile(repo / "correctifs" / package) as archive:
        assert archive.testzip() is None
        for entry in json.loads(archive.read("manifest.json"))["entries"]:
            name = entry["path"]
            data = archive.read("payloads/" + name + ".bin")
            assert hashlib.sha256(data).hexdigest() == entry.get("new", entry.get("sha256"))
            (folder / name).write_bytes(data)
    diag = (folder / "ovni/Diagnostic47.gd").read_text()
    for name in set(re.findall(r'res://ovni/(\w+\.gd)', diag)):
        target = folder / "ovni" / name
        if not target.exists():
            shutil.copyfile(Path(sys.argv[1]) / name, target)
    shutil.copyfile(here / "integration.gd", folder / "integration.gd")
    (folder / "project.godot").write_text("config_version=5\n")


def relay(home):
    proc = subprocess.Popen(["bash", repo / "docs/alina109i.sh"],
                            env=dict(os.environ, HOME=str(home)), stdout=subprocess.DEVNULL)
    time.sleep(0.5)
    assert proc.poll() is None
    return proc


def game(home, mode, scenario):
    code = (home / ".local/share/alina109i/code").read_text()
    if mode == "wrong":
        code = str((int(code[0]) + 1) % 10) + code[1:]
    env = dict(os.environ, HOME=str(home / scenario), MODE=mode, PAIR=code)
    for k in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"):
        env.pop(k, None)
    return subprocess.Popen([godot, "--headless", "-s", "integration.gd"],
                            cwd=home, env=env, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True)


def check(home):
    proc = relay(home)
    try:
        modes = ["freeze", "restart", "thermal", "stop", "wrong", "direct"]
        if retour:
            modes.insert(0, "selection")
        for mode in modes:
            print(mode, flush=True)
            client = game(home, mode, mode)
            try:
                if mode in ("freeze", "restart"):
                    for line in client.stdout:
                        if line.startswith("ACK Termux analyse"):
                            break
                        assert "ERROR" not in line, line
                    else:
                        raise AssertionError("Accusé de réception absent")
                    client.send_signal(signal.SIGSTOP)
                    time.sleep(1.3)
                    assert "T (stopped)" in Path(f"/proc/{client.pid}/status").read_text()
                    ticket = json.loads(next((home / mode).rglob("alina109i.ticket")).read_text())
                    path = home / ".local/share/alina109i/brouillons" / (ticket["id"] + ".json")
                    assert json.loads(path.read_text())["etat"] == "brouillon"
                    if mode == "restart":
                        client.kill()
                        client.wait()
                        proc.send_signal(signal.SIGINT)
                        proc.wait(timeout=4)
                        proc = relay(home)
                        client = game(home, "recover", mode)
                    else:
                        client.send_signal(signal.SIGCONT)
                output = client.communicate(timeout=12)[0]
                assert "PASS" in output and "ERROR" not in output, output
                if mode == "stop":
                    states = [json.loads(p.read_bytes())["etat"]
                              for p in (home / ".local/share/alina109i/brouillons").glob("*.json")]
                    assert "annule" in states
            finally:
                if client.poll() is None:
                    client.kill()
                    client.wait()
    finally:
        proc.send_signal(signal.SIGINT)
        proc.wait(timeout=4)


with tempfile.TemporaryDirectory() as tmp, HTTPServer(("127.0.0.1", 18770), Model) as model:
    folder = Path(tmp)
    (folder / "ovni").mkdir()
    prepare(folder)
    threading.Thread(target=model.serve_forever, daemon=True).start()
    try:
        check(folder)
        print("PASS retour 109j" if retour else "PASS 109i")
    finally:
        model.shutdown()
