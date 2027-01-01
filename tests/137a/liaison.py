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
            tag = os.environ.get("TAILLE_BANC", "1.5b")
            return self.send_json({"data":[{"id":f"qwen2.5-{tag}-instruct"}]})
        self.send_error(404)

    def do_POST(self):
        assert self.path == "/v1/chat/completions"
        demande = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        if "rythme" in demande["response_format"]["schema"]["properties"]:
            assert demande["max_tokens"] == (320 if os.environ.get("RELAIS_139") else 230) and "blank timeline" in demande["messages"][0]["content"]
            assert os.environ["TAILLE_BANC"] == "3b"
            time.sleep(1.7 if os.environ.get("BALISE_BANC") else .8)
            code = dict(saut=0, rythme="112233", orientation="64", buste="424242",
                        tete="444444", genouG="444488", genouD="444488", pas="444444",
                        brasG="444244", hautG="44", coudeG="44", lameG="44",
                        brasD="442444", hautD="44", coudeD="44", lameD="44")
            if "idee" in demande["response_format"]["schema"]["properties"]:
                if os.environ.get("RELAIS_139") == "1":
                    assert len(demande["messages"]) == 1 and demande["messages"][0]["role"] == "user"
                    self.server.appels = getattr(self.server, "appels", 0) + 1
                    if self.server.appels == 2:
                        return self.send_json({"choices":[{"finish_reason":"length","message":{"content":"{"}}]})
                code["idee"] = "Essai"
            return self.send_json({"choices":[{"finish_reason":"stop","message":{"content": json.dumps(code)}}]})
        if "contact" in demande["response_format"]["schema"]["properties"]:
            assert demande["max_tokens"] == 230 and "Ahsoka" in demande["messages"][0]["content"]
            time.sleep(1.7 if os.environ.get("BALISE_BANC") else .8)
            code = {key:dict(bras_g=x, bras_d=-x, arc_g=1, arc_d=0, pivot=x, genoux=abs(x))
                    for key,x in zip(("elan","contact","retour"),(2,1,-1))}
            return self.send_json({"choices":[{"finish_reason":"stop","message":{"content": json.dumps(code)}}]})
        ctx = json.loads(demande["messages"][1]["content"])
        assert ctx["compagnon134"] == "Ahsoka"
        code = ctx["programme"]
        code["main"] = "gauche" if code["main"] == "droite" else "droite"
        self.send_json({"choices":[{"finish_reason":"stop","message":{"content": json.dumps(code)}}]})


def couper_jeu(cmd, env, projet, home):
    """Interrompre uniquement le Godot du banc, avec le relais toujours actif."""
    balise = home / "partiel"
    with (home / "debut.log").open("wb") as sortie:
        jeu = subprocess.Popen(cmd, cwd=projet, env=dict(env, RELANCE_BANC="couper"),
                               stdout=sortie, stderr=subprocess.STDOUT)
        try:
            fin = time.monotonic() + 220
            while jeu.poll() is None and not balise.exists() and time.monotonic() < fin:
                time.sleep(.05)
            assert balise.exists() and jeu.poll() is None, "Aucun résultat partiel"
        finally:
            if jeu.poll() is None:
                jeu.kill()
            jeu.wait(timeout=10)
    print("Fermeture forcée de Godot après résultat partiel. Relais maintenu.")
    env["RELANCE_BANC"] = "retour"


def run(args):
    with tempfile.TemporaryDirectory() as dossier:
        home = Path(dossier)
        env = dict(os.environ, HOME=dossier, XDG_DATA_HOME=dossier+"/local",
                   XDG_CONFIG_HOME=dossier+"/config", XDG_CACHE_HOME=dossier+"/cache",TEST_DUO="1")
        for port in (18770,18771):
            with socket.socket() as sock:
                sock.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
                sock.bind(("127.0.0.1",port))
        taille = "3b" if args.trois else "1.5b"
        lanceur = "139" if args.relais139 else ("137b" if args.trois else "130i")
        if args.relais139:
            env["RELAIS_139"] = "1"
        env.update(TAILLE_BANC=taille, STOP_BANC="1" if args.stop else "0")
        if args.suspendre:
            env["SUSPENDRE_BANC"] = "1"
        if args.relance:
            env["BALISE_BANC"] = str(home / "partiel")
        script = HERE.parents[1] / f"docs/alina{lanceur}.sh"
        cle = home/".local/share/alina109i/code"
        env["CLE_BANC"] = str(cle)
        if args.gguf:
            modele = home/f".local/share/chronos70/qwen2.5-{taille}-instruct-q4_k_m.gguf"
            modele.parent.mkdir(parents=True)
            modele.symlink_to(args.gguf.resolve(strict=True))
            cmd = ["bash",str(script)]
        else:
            relais = script.read_text().split("exec python3 -u - <<'PY'\n",1)[1].rsplit('\nPY',1)[0]
            (home/"relais.py").write_text(relais)
            (home/f"chronos{lanceur}.sh").write_text('exec "$PYTHON_BANC" "$BANC" --modele\n')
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
            test = HERE.parent/"137b/Liaison.gd" if args.ecole else HERE/"Liaison.gd"
            jeu = ["godot","--headless","--max-fps","60","-s",str(test)]
            if args.relance:
                couper_jeu(jeu,env,args.projet,home)
            p=subprocess.run(jeu,
                             env=env,cwd=args.projet,timeout=240 if args.ecole else 125,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            assert cle.read_bytes() not in p.stdout
            print(p.stdout.decode())
            assert not p.returncode and b"LIAISON_OK" in p.stdout and b"ERROR:" not in p.stdout
            if args.temple:
                for mode in ("Test188", "Test188Bis"):
                    combat = subprocess.run(["godot","--headless","--fixed-fps","60","--quit-after","350",
                                        "-s",str(HERE.parent/"137b/Temple.gd"),"--",mode],
                                       env=env,cwd=args.projet,timeout=100,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
                    assert cle.read_bytes() not in combat.stdout
                    print(combat.stdout.decode())
                    assert not combat.returncode and b"TEMPLE_OK" in combat.stdout and b"ERROR:" not in combat.stdout
            if args.ecole:
                tickets = list((cle.parent/"brouillons").glob("*.json"))
                assert len(tickets)==1
                attendu = "annule" if args.stop or args.suspendre else "termine"
                ticket = json.loads(tickets[0].read_bytes())
                assert ticket["etat"]==attendu
                if attendu == "termine" and args.relais139:
                    assert ticket.get("pistes_vierges") is True
                    assert "ancien relais" not in p.stdout.decode()
                    if not args.gguf:
                        assert ticket["essais"][1] == "" and ticket["essais"][2]
                        assert "réponse vide, illisible ou tronquée" in p.stdout.decode()
                        assert "variante du geste 1" in p.stdout.decode()
                        print("TRONCATURE_OK • troisième essai évalué et reconnu comme variante")
                    print("PISTES_VIERGES_OK • trois calculs indépendants")
                elif attendu == "termine" and args.trois and (args.projet/"auto134/Invention.gd").exists():
                    assert p.stdout.decode().count("refusé • ancien relais") == 2
                    assert not ticket.get("pistes_vierges")
                    print("ANCIEN_RELAIS_OK • deux réponses avec historique écartées")
                if args.relance:
                    assert b"REPRISE_OK" in p.stdout
                    print("Une seule série sur le relais après la relance.")
        finally:
            if process.poll() is None:os.killpg(process.pid,signal.SIGTERM)
            process.wait(timeout=10)
            lecteur.join(timeout=3)
        assert not interruptions, interruptions
        print(f"Relais {lanceur} • aucune coupure signalée")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("projet",nargs="?",type=Path)
    parser.add_argument("--ecole",action="store_true")
    parser.add_argument("--trois",action="store_true")
    parser.add_argument("--relais139",action="store_true")
    parser.add_argument("--temple",action="store_true")
    interruption = parser.add_mutually_exclusive_group()
    interruption.add_argument("--stop",action="store_true")
    interruption.add_argument("--suspendre",action="store_true")
    interruption.add_argument("--relance",action="store_true")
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
        if (args.relance or args.stop or args.suspendre or args.temple) and not args.ecole:
            parser.error("Le scénario nécessite --ecole")
        if args.relais139 and not (args.ecole and args.trois):
            parser.error("--relais139 nécessite --ecole --trois")
        if args.temple and (args.stop or args.suspendre):
            parser.error("--temple nécessite une série terminée")
        assert args.projet and (args.projet/"project.godot").is_file()
        run(args)
