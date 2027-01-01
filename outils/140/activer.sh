#!/usr/bin/env bash
# Installation facultative pour Termux. Le jeton ne passe jamais par le shell.
set -eu
umask 077
cd "$HOME"
if [ "$#" -ne 0 ]; then
    echo "Lance ce fichier sans argument. Saisis le jeton à l'invite masquée." >&2
    exit 2
fi
if ! command -v python3 >/dev/null || ! command -v curl >/dev/null ||
   ! command -v llama-server >/dev/null || ! command -v sha256sum >/dev/null; then
    pkg install -y python curl llama-cpp coreutils
fi
python3 -I - <<'ACTIVER'
import getpass
import hashlib
import json
import os
from pathlib import Path
import re
import socket
import subprocess
import sys
import tempfile
import warnings

COMPTE = ""
URL = "https://raw.githubusercontent.com/peps8787/Ovni-updates/bd8ced6dd5ca59521fd0bf4491d7c02a423964c1/docs/alina140.sh"
SHA = "aade114fde4f07de98f163e24c1bd8b7f06b1828c7ed19238808f608ff29b787"
RELAIS = Path.home() / "alina140.sh"
DOSSIER = Path.home() / ".local/share/alina109i"
CONFIG = DOSSIER / "workers140.json"


def installer(chemin, contenu):
    sortie = tempfile.NamedTemporaryFile(dir=chemin.parent, delete=False)
    try:
        with sortie:
            sortie.write(contenu)
            sortie.flush()
            os.fsync(sortie.fileno())
        os.replace(sortie.name, chemin)
    finally:
        Path(sortie.name).unlink(missing_ok=True)


def obtenir_relais():
    if RELAIS.is_symlink() or DOSSIER.is_symlink() or CONFIG.is_symlink():
        sys.exit("Lien symbolique inattendu. Vérifie les fichiers privés de Termux.")
    if RELAIS.exists():
        source = RELAIS.read_bytes()
    else:
        print("Téléchargement du relais officiel Alina 140…", flush=True)
        source = subprocess.check_output([
            "curl", "-q", "-fsS", "--proto", "=https", "--max-time", "40",
            "--max-filesize", "65536", URL])
    if hashlib.sha256(source).hexdigest() != SHA:
        sys.exit("Empreinte du relais incorrecte. Garde une copie de ton fichier et utilise Copier 32B dans le jeu.")
    return source


def sonde(source):
    # Réutiliser la consigne, le transport HTTPS et le contrôle des 14 pistes
    # du relais épinglé, sans initialiser le code d'association ni ses serveurs.
    code = source.decode().split("exec python3 -u - <<'PY'\n", 1)[1]
    imports = code[:code.index("root = Path.home()")]
    fonctions = code[code.index("def chaud():"):code.index("def pistes_vierges(")]
    env = {"root": DOSSIER, "cancelled": set(), "running": {}}
    exec(imports + "lock = threading.Lock()\n" + fonctions, env)
    return env


def activer():
    for port in (18770, 18771):
        with socket.socket() as s:
            s.settimeout(1)
            if s.connect_ex(("127.0.0.1", port)) == 0:
                sys.exit("Relais déjà lancé. Attends la fin du calcul, fais Ctrl+C dans sa session et réessaie.")
    source = obtenir_relais()
    env = sonde(source)
    if env["chaud"]():
        sys.exit("Téléphone trop chaud. Laisse-le refroidir avant de réessayer.")
    warnings.simplefilter("error", getpass.GetPassWarning)
    with open("/dev/tty", "w") as tty, open("/dev/tty") as entree:
        def demander(texte):
            tty.write(texte)
            tty.flush()
            return entree.readline().strip()

        compte = COMPTE or demander("Identifiant du compte Cloudflare (32 caractères) > ").lower()
        if not re.fullmatch("[a-f0-9]{32}", compte):
            sys.exit("Identifiant de compte non reconnu. Configuration inchangée.")
        quota = DOSSIER / ("quota140-" + compte + ".json")
        if quota.exists() and json.loads(quota.read_bytes()) == env["jour"]():
            sys.exit("Quota déjà atteint. Relance le test après minuit UTC. Le 3B reste disponible.")
        print("Le test envoie une demande de geste à Workers AI. Le forfait Paid peut entraîner des frais.", flush=True)
        if demander("As-tu vérifié que ce compte est sur Workers Free ? [o/N] ").lower() not in ("oui", "o"):
            sys.exit("Annulé. Aucun appel à Workers AI.")
        jeton = getpass.getpass("Jeton Workers AI (saisie masquée) > ", stream=tty).strip()
    if not re.fullmatch("[a-zA-Z0-9_.-]{20,512}", jeton) or jeton.lower() == compte:
        sys.exit("Jeton absent ou format incorrect. Configuration inchangée.")
    acces = {"compte": compte, "jeton": jeton}
    env["cloud"] = acces
    print("Vérification de Qwen 32B sur pistes vierges…", flush=True)
    jour = env["jour"]()
    statut, rep = env["transmettre"]("activation")
    if statut in (401, 403):
        sys.exit("Accès refusé. Vérifie le compte et les droits Workers AI Read et Edit. Jeton non enregistré.")
    if statut == 429:
        if any(isinstance(e, dict) and str(e.get("code")) == "3036" for e in rep.get("errors", []) or []):
            DOSSIER.mkdir(mode=0o700, parents=True, exist_ok=True)
            installer(quota, str(jour).encode())
            sys.exit("Quota atteint. Réessaie après minuit UTC. Jeton non enregistré.")
        sys.exit("Workers AI est occupé. Réessaie plus tard. Jeton non enregistré.")
    if statut != 200 or rep.get("success") is not True or rep.get("errors"):
        sys.exit("Échec du test Workers AI (HTTP %d). Vérifie le réseau et le compte. Jeton non enregistré." % statut)
    try:
        env["valider140"](rep["result"]["response"])
    except (ValueError, KeyError, TypeError, AttributeError, RecursionError):
        sys.exit("Workers AI a répondu, mais le geste est illisible. Relance le test. Jeton non enregistré.")
    DOSSIER.mkdir(mode=0o700, parents=True, exist_ok=True)
    DOSSIER.chmod(0o700)
    if not RELAIS.exists():
        installer(RELAIS, source)
    installer(CONFIG, json.dumps(acces).encode())
    print("Qwen 32B vérifié • 14 pistes reçues. Accès enregistré dans Termux.")
    print("Le test reste hors du carnet. Dans Gestes, touche Créer avec Qwen pour lancer une série.")
    print("Prochains démarrages avec bash ~/alina140.sh")


try:
    activer()
except (KeyboardInterrupt, EOFError, getpass.GetPassWarning):
    sys.exit("Saisie interrompue. Relance depuis Termux.")
except (OSError, ValueError, subprocess.SubprocessError, RecursionError, TypeError):
    sys.exit("Activation interrompue. Vérifie le réseau et les fichiers privés de Termux.")
ACTIVER
unset ALINA_LOCAL_140
exec bash "$HOME/alina140.sh"
