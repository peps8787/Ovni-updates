#!/usr/bin/env bash
set -eu
umask 077
cd "$HOME"
if ! command -v llama-server >/dev/null || ! command -v python3 >/dev/null || ! command -v curl >/dev/null; then
    pkg install -y python llama-cpp curl coreutils
fi
echo "Alina 155 • Cloudflare puis Groq puis 3B local. Utilise les forfaits gratuits sans facturation."
case "$*" in
    --code|--nouveau-code)
        python3 - "$1" <<'CODE140'
from pathlib import Path
import os, re, secrets, socket, sys, tempfile
code = Path.home() / ".local/share/alina109i/code"
if not sys.stdout.isatty() or not code.is_file():
    sys.exit("Utilise cette option dans Termux après la première installation.")
if sys.argv[1] == "--nouveau-code":
    with socket.socket() as controle:
        controle.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        try:
            controle.bind(("127.0.0.1", 18771))
        except OSError:
            sys.exit("Arrête le relais avant de changer le code.")
        with tempfile.NamedTemporaryFile("w", dir=code.parent, delete=False) as f:
            f.write(f"{secrets.randbelow(10**12):012d}")
        os.replace(f.name, code)
    print("Relance le relais puis associe le jeu avec le nouveau code.")
valeur = code.read_bytes()
if not re.fullmatch(rb"[0-9]{12}", valeur):
    sys.exit("Code illisible.")
print("Code privé à saisir dans le jeu uniquement", valeur.decode())
CODE140
        exit 0 ;;
    --cloudflare|--oublier)
        python3 - "$1" <<'CONFIG140'
import getpass, json, os, re, sys, tempfile, warnings
from pathlib import Path
root = Path.home() / ".local/share/alina109i"
root.mkdir(mode=0o700, parents=True, exist_ok=True)
root.chmod(0o700)
config = root / "workers140.json"
if sys.argv[1] == "--oublier":
    config.unlink(missing_ok=True)
    print("Accès local effacé. Pour révoquer le jeton, ouvre Cloudflare.")
    sys.exit()
warnings.simplefilter("error", getpass.GetPassWarning)
with open("/dev/tty", "w") as tty, open("/dev/tty", "r") as entree:
    def demander(message):
        tty.write(message)
        tty.flush()
        return entree.readline().strip()
    print("Workers Free uniquement. Workers Paid peut facturer les dépassements.")
    print("Les consignes de création sont transmises à Workers AI. Entrée vide pour annuler.")
    valeur = demander("Adresse du tableau de bord Cloudflare ou identifiant du compte : ")
    compte = re.fullmatch(r"(?:https://dash\.cloudflare\.com/)?([a-fA-F0-9]{32})(?:/.*)?", valeur)
    if not compte:
        sys.exit("Compte non reconnu. Configuration inchangée.")
    jeton = getpass.getpass("Jeton Workers AI limité à ce compte (saisie masquée) : ", stream=tty).strip()
    if jeton.lower() == compte[1].lower() or not re.fullmatch(r"[a-zA-Z0-9_.-]{20,512}", jeton):
        sys.exit("Format de jeton inattendu. Configuration inchangée.")
    with tempfile.NamedTemporaryFile("w", dir=root, delete=False) as f:
        json.dump({"compte":compte[1].lower(),"jeton":jeton}, f)
        f.flush()
        os.fsync(f.fileno())
    os.replace(f.name, config)
    print("Configuration enregistrée. L’accès sera vérifié à la première création.")
CONFIG140
        if [ "$1" = "--oublier" ]; then exit 0; fi ;;
    --local) export ALINA_LOCAL_140=1 ;;
    --groq|"")
        if [ "${1:-}" = --groq ] || [ ! -s "$HOME/.local/share/alina109i/groq154" ] && [ -z "${GROQ_API_KEY:-}" ]; then
            python3 - <<'GROQ155'
import getpass, os, re, tempfile, warnings
from pathlib import Path
warnings.simplefilter("error", getpass.GetPassWarning)
root=Path.home()/".local/share/alina109i"
root.mkdir(mode=0o700,parents=True,exist_ok=True)
token=getpass.getpass("Clé Groq masquée (Entrée pour ignorer) : ").strip()
if token:
    if not re.fullmatch(r"[a-zA-Z0-9_.-]{20,512}",token):raise SystemExit("Format invalide")
    with tempfile.NamedTemporaryFile("w",dir=root,delete=False) as f:f.write(token)
    os.replace(f.name,root/"groq154")
GROQ155
        fi ;;
    --oublier-groq) python3 -c 'from pathlib import Path; (Path.home()/".local/share/alina109i/groq154").unlink(missing_ok=True)'; exit ;;
    *) echo 'Options : --groq, --oublier-groq, --cloudflare, --local, --oublier, --code, --nouveau-code' >&2; exit 2 ;;
esac
cat > chronos155.sh.part <<'MODELE140'
#!/usr/bin/env bash
# Chronos 70 pour Termux. Le modèle reste dans le dossier privé de Termux.
set -eu
umask 077
if ! command -v llama-server >/dev/null || ! command -v curl >/dev/null || ! command -v sha256sum >/dev/null; then
    if ! command -v pkg >/dev/null; then
        echo 'Installe llama-server, curl et sha256sum, puis relance ce fichier.' >&2
        exit 1
    fi
    pkg install -y llama-cpp curl coreutils
fi
rep="$HOME/.local/share/chronos70"
mkdir -p "$rep"
cd "$rep"
fichier=qwen2.5-3b-instruct-q4_k_m.gguf
source="https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/7dabda4d13d513e3e842b20f0d435c732f172cbe/$fichier"
somme=626b4a6678b86442240e33df819e00132d3ba7dddfe1cdc4fbb18e0a9615c62d
verifier() {
    printf '%s  %s\n' "$somme" "$1" | sha256sum -c -
}
if [ ! -e "$fichier" ]; then
    libre=$(df -Pk . | awk 'END {print $4}')
    recu=0
    if [ -f "$fichier.part" ]; then recu=$(wc -c < "$fichier.part"); fi
    if [[ "$libre" =~ ^[0-9]+$ ]] && (( libre*1024+recu < 2104932768 )); then
        echo "Stockage insuffisant pour Qwen 3B (2,10 Go). Le téléchargement partiel est conservé." >&2
        exit 1
    fi
    printf '%s\n' "Téléchargement de Qwen2.5 3B (2,10 Go). En cas de coupure, relance ce script."
    if [ ! -f "$fichier.part" ] || [ "$(wc -c < "$fichier.part")" -lt 2104932768 ]; then
        curl --fail --location --proto '=https' --proto-redir '=https' --retry 3 --continue-at - --output "$fichier.part" "$source"
    fi
    if ! verifier "$fichier.part"; then
        mv -n "$fichier.part" "$fichier.invalide-$(date +%s)"
        echo 'Téléchargement invalide, fichier isolé. Relance le script.' >&2
        exit 1
    fi
    mv -n "$fichier.part" "$fichier"
else
    verifier "$fichier" || { echo "Modèle invalide. Conserve-le sous un autre nom et relance le script." >&2; exit 1; }
fi
# Limite prudente avant allocation, si Android expose MemAvailable.
dispo=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo 2>/dev/null || true)
if [[ "$dispo" =~ ^[0-9]+$ ]] && (( dispo < 2621440 )); then
    echo "Moins de 2,5 Gio de mémoire disponibles. Ferme les applications inutilisées ou relance bash ~/alina130i.sh pour le 1,5B." >&2
    exit 1
fi
printf '%s\n' "Chargement de Qwen 2.5 3B Instruct (127.0.0.1:18772)." "Garde Termux ouvert. Ctrl+C pour arrêter le modèle."
options=()
aide="$(llama-server --help 2>&1)"
if [[ "$aide" == *"--cors-origins"* ]]; then options+=(--cors-origins localhost); fi
if [[ "$aide" == *"--cache-ram"* ]]; then options+=(--cache-ram 0); fi
if [[ "$aide" == *"--no-webui"* ]]; then options+=(--no-webui); fi
if [[ "$aide" == *"--log-verbosity"* ]]; then options+=(--log-verbosity 2); fi
exec llama-server -m "$rep/$fichier" --host 127.0.0.1 --port 18772 -c 2048 -b 64 -ub 32 -ngl 0 -t 2 -np 1 "${options[@]}"
MODELE140
mv chronos155.sh.part chronos155.sh
#!/usr/bin/env bash
# Alina 121h — relais local pour Termux et le modèle de Chronos 70
set -eu
umask 077
if ! command -v python3 >/dev/null || ! command -v curl >/dev/null; then
    pkg install -y python curl
fi
exec python3 -u - <<'PY'
import hmac
import sys
from http.client import HTTPConnection, HTTPException
import json
import os
from pathlib import Path
import re
import secrets
import socket
import subprocess
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

root = Path.home() / ".local/share/alina109i"
drafts = root / "brouillons"
drafts.mkdir(mode=0o700, parents=True, exist_ok=True)
key_path = root / "code"
url = "http://127.0.0.1:18772/v1/chat/completions"
lock = threading.Lock()
running = {}
cancelled = set()
activite = {}


def trace(*parts):
    # Aucun en-tête, code, identifiant, texte du modèle ou corps HTTP dans les traces.
    print(" ".join([time.strftime("%H:%M:%S"), "Alina •", *map(str, parts)]), flush=True)


def encoded(data):
    return json.dumps(data, ensure_ascii=False, allow_nan=False).encode()


def save(path, data):
    tmp = path.with_suffix(".tmp")
    with tmp.open("wb") as f:
        f.write(encoded(data))
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)


def flux_local(body):
    # llama-server diffuse les fragments SSE. N'accepter qu'une génération
    # achevée, jamais un préfixe, même s'il ressemble déjà à un objet JSON.
    texte = []
    fini = False
    for ligne in body.splitlines():
        if not ligne.strip() or ligne.startswith(b":"):
            continue
        if not ligne.startswith(b"data:"):
            raise ValueError()
        data = ligne[5:].strip()
        if data == b"[DONE]":
            if not fini:
                raise ValueError()
            return "".join(texte)
        rep = json.loads(data)
        if not isinstance(rep, dict) or rep.get("error"):
            raise ValueError()
        if rep.get("choices") == [] and "usage" in rep:
            continue
        choix, = rep["choices"]
        if not isinstance(choix, dict) or fini or choix.get("index", 0) != 0:
            raise ValueError()
        delta = choix.get("delta", {})
        if not isinstance(delta, dict) or delta.get("refusal") or choix.get("finish_reason") not in (None, "stop"):
            raise ValueError()
        texte.append(delta.get("content") or "")
        fini = choix.get("finish_reason") == "stop"
    raise ValueError()


def calcul(prompt, targets, job):
    # Aucun argument de commande ni chemin ne vient de la réponse du modèle.
    libre = not targets and prompt["max_tokens"] in (320, 800)
    # Une génération lente peut dépasser cinq minutes. Borner séparément
    # l'absence de débit et le calcul total. Les autres ateliers gardent 300 s.
    limite = 524288 if libre else 32768
    options = ["--no-buffer", "--speed-limit", "1", "--speed-time", "420"] if libre else []
    args = ["curl", "-q", "--noproxy", "*", "--silent", "--fail", *options,
            "--connect-timeout", "4", "--max-time", "1200" if libre else "300", "--max-filesize", str(limite),
            "-H", "Content-Type: application/json", "--data-binary", "@-", url]
    with lock:
        if job in cancelled:
            return {}
        process = subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        running[job] = process
    body, _ = process.communicate(encoded({**prompt, "stream": True} if libre else prompt))
    if process.returncode:
        return {"etat": "delai" if process.returncode == 28 else "modele"}
    if len(body) > limite:
        raise ValueError()
    if libre and body.lstrip().startswith((b"data:", b":")):
        texte = flux_local(body)
        if len(texte) > 2500:
            raise ValueError()
        return {"brut": texte}
    choice = json.loads(body)["choices"][0]
    message = choice["message"]
    if message.get("refusal") or choice.get("finish_reason") in ("length", "content_filter"):
        raise ValueError()
    if not targets:
        text = message["content"]
        if not isinstance(text, str) or len(text)>2500:
            raise ValueError()
        return {"brut":text}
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


# Inclus par build.py dans le relais local 109q. Un seul calcul à la fois.
def chaud():
    for nom in ("battery", "bms"):
        try:
            t = int(Path("/sys/class/power_supply", nom, "temp").read_text())
            if 425 <= t <= 900:
                return True
        except (OSError, ValueError):
            continue
    return False


# Configuration propre à ce téléphone. Le jeu ne choisit ni l'URL, ni le texte distant.
config = root / "workers140.json"
PISTES = ("orientation", "buste", "tete", "genouG", "genouD", "pas",
          "brasG", "hautG", "coudeG", "lameG", "brasD", "hautD", "coudeD", "lameD")
pause_cf = (0, "")


def configuration():
    if os.environ.get("ALINA_LOCAL_140") == "1":
        return None
    try:
        if config.is_symlink() or config.stat().st_mode & 0o077 or config.stat().st_size>2048:
            return None
        c = json.loads(config.read_bytes())
        if re.fullmatch("[0-9a-f]{32}", c["compte"]) and re.fullmatch(r"[a-zA-Z0-9_.-]{20,512}", c["jeton"]):
            return c
    except (OSError, ValueError, TypeError, KeyError, RecursionError):
        pass
    return None


cloud = configuration()



def acces_groq():
    token=os.environ.pop("GROQ_API_KEY","")
    if os.environ.get("ALINA_LOCAL_140")=="1":return None
    path=root/"groq154"
    if not token:
        try:
            if path.is_symlink() or path.stat().st_mode & 0o077 or path.stat().st_size>512:return None
            token=path.read_text().strip()
        except (OSError,ValueError):return None
    if re.fullmatch(r"[a-zA-Z0-9_.-]{20,512}",token):return token

groq=acces_groq()
source155=threading.local()
pauses155={}

def schema140():
    props = {"idee":{"type":"string","pattern":"^[a-zA-Z ]{3,20}$"},
             "saut":{"enum":[0,1,2,3,4]}, "rythme":{"type":"string","pattern":"^[1-8]{2,6}$"}}
    props.update({k:{"type":"string","pattern":"^[0-8]{2,6}$"} for k in PISTES})
    return {"type":"object","properties":props,"required":list(props),"additionalProperties":False}


def autorise140(schema):
    cible = schema140()
    requis = schema.get("required")
    return (isinstance(requis,list) and all(isinstance(s,str) for s in requis)
            and sorted(requis)==sorted(cible["required"]) and {**schema,"required":cible["required"]}==cible)


def valider140(texte):
    if not isinstance(texte,str) or len(texte)>2500:
        raise ValueError()
    v = json.loads(texte.strip().removeprefix("\x60\x60\x60json").removesuffix("\x60\x60\x60").strip())
    if not isinstance(v,dict) or set(v)-{"duree"}!=set(schema140()["required"]):
        raise ValueError()
    if "duree" in v:
        t = v["duree"]
        if isinstance(t, str) and re.fullmatch(r"[0-9]+(?:[.][0-9]+)?", t):
            t = float(t)
        if type(t) not in (int,float) or not 0 < t <= sys.float_info.max:
            raise ValueError()
        v["duree"] = float(t)
    if type(v["saut"]) is not int or v["saut"] not in range(5) or len(v["idee"].strip())<3:
        raise ValueError()
    for k,p in schema140()["properties"].items():
        if k!="saut" and not re.fullmatch(p["pattern"],v[k]):
            raise ValueError()
    return json.dumps(v,separators=(",",":"))


class Refus140(ValueError):
    """Motifs fermés, sans recopier la sortie du service ni ses en-têtes."""
    def __init__(self, motif, detail="format inconnu", compatible=False):
        super().__init__(motif)
        self.detail = detail
        self.compatible = compatible


def uniques(paires):
    obj = dict(paires)
    if len(obj) != len(paires):
        raise Refus140("enveloppe", "clé répétée")
    return obj


def complet(obj):
    fin = obj.get("finish_reason")
    if fin in ("length", "max_tokens"):
        raise Refus140("tronquee", "limite atteinte")
    if (fin not in (None, "stop", "eos", "end_turn") or obj.get("refusal")
            or obj.get("role") not in (None, "assistant")
            or obj.get("tool_calls") or obj.get("function_call") or obj.get("error")
            or obj.get("errors") or obj.get("success", True) is not True):
        raise Refus140("enveloppe", "réponse refusée")


LETTRES = "ABCDEFGHIJKLMNOPQ"


def demande140(pistes, simple=False, duree=False):
    # La permutation est propre à cet essai. Aucun exemple, nom propre,
    # historique ni champ fourni par le jeu ne part chez le fournisseur.
    correspondance = ", ".join(f"{lettre} {k}" for lettre, k in zip(LETTRES[3:], pistes))
    consigne = (
        "Design a unique, dynamic dual blade movement on a blank timeline. Reply with exactly 17 plain text lines, "
        "in order A through Q. Begin each line with its uppercase letter followed by one space and the value. "
        "No punctuation, no comments, no code block.\n"
        "A: Invent an English move name (3 to 16 letters). Spell the name one uppercase letter at a time separated by spaces.\n"
        "B: One digit from 0 to 4 for jump timing (0 grounded).\n"
        "C: Four digits from 1 to 8 without spaces for beat lengths.\n"
        "D through Q: Invent 14 different curves, one per line. Write five digits from 0 to 9 without spaces. "
        "Only for these curves, 8 and 9 both mean maximum. 4 is neutral. "
        "Avoid counting up or down. Give each curve a different shape. Make irregular "
        "changes, reversals and holds. Vary the timing between arms and footwork. Do not copy curves. "
        "G is left and D is right.\n" + correspondance + ".\nStart with A and stop after Q.")
    if duree:
        consigne = (consigne.replace("17 plain", "18 plain").replace("A through Q", "A through R")
                    .replace("No punctuation,", "No punctuation except the decimal point in R,")
                    .replace("Start with A and stop after Q.",
                             "R: Choose the total duration in seconds freely to suit the motion. "
                             "Use one positive number, no units. A longer movement can take as long as needed. "
                             "Start with A and stop after R."))
    entree = {"prompt":consigne} if simple else {"messages":[{"role":"user","content":consigne}]}
    return {**entree, "stream":False, "temperature":.72, "max_tokens":480}


def lignes140(texte, pistes):
    # Le Playground Qwen a parfois livré chaque fragment deux fois.
    # Le mode est déterminé par les 17 repères, jamais par les chiffres.
    lignes = [s.strip() for s in texte.splitlines() if s.strip()]
    # Les anciens gestes de A à Q conservent leur rythme d’origine.
    lettres = LETTRES + ("R" if len(lignes)==18 else "")
    if len(lignes) != len(lettres):
        raise Refus140("enveloppe", "nombre de lignes", True)
    double = lignes[0].startswith("AA")
    valeurs = {}
    for ligne, lettre, cle in zip(lignes, lettres, ("idee", "saut", "rythme", *pistes, "duree")):
        marque = lettre*2 if double else lettre
        m = re.fullmatch(r"([A-R]{1,2})(?:[ \t]*[:=]{1,2}[ \t]*|[ \t]+)(.+)", ligne)
        if not m or m[1] != marque:
            raise Refus140("enveloppe", "repères incohérents", True)
        valeur = re.sub(r"[ \t]", "", m[2])
        if double:
            if valeur[::2] != valeur[1::2]:
                raise Refus140("enveloppe", "paire incohérente", True)
            valeur = valeur[::2]
        # Après contrôle des paires brutes, uniquement sur les courbes D à Q.
        # Garder les zéros en tête, les répétitions et le nombre de clés.
        valeurs[cle] = valeur.replace("9", "8") if lettre in LETTRES[3:] else valeur
    return valeurs


def blocs140(blocs):
    # Un seul message peut être découpé en plusieurs fragments de texte.
    if not blocs or len(blocs) > 256:
        raise Refus140("enveloppe", "blocs absents ou trop nombreux")
    morceaux = []
    for bloc in blocs:
        if not isinstance(bloc, dict):
            raise Refus140("enveloppe", "bloc inconnu")
        complet(bloc)
        if (bloc.get("type") not in ("text", "output_text") or not isinstance(bloc.get("text"), str)
                or set(bloc) - {"type","text","index","annotations"}):
            raise Refus140("enveloppe", "bloc non textuel")
        morceaux.append(bloc["text"])
    return "".join(morceaux)


CHAMPS_TEXTE = ("response", "choices", "message", "content", "text", "parsed", "delta")


def contenu140(rep, pistes):
    complet(rep)
    if "result" in rep and any(rep.get(k) is not None for k in CHAMPS_TEXTE):
        raise Refus140("enveloppe", "plusieurs résultats")
    result = rep.get("result", rep)
    for _ in range(8):
        if isinstance(result, str):
            if len(result) > 4096:
                raise Refus140("enveloppe", "texte trop long")
            texte = result.strip().removeprefix("\ufeff").strip()
            if texte.startswith(("```", "~~~")):
                delim = texte[:3]
                if not texte.endswith(delim) or len(texte)<6:
                    raise Refus140("tronquee", "bloc incomplet")
                texte = re.sub(r"^(?:json|text|plaintext|txt)\s*", "", texte[3:-3].strip(), flags=re.I)
            if texte.startswith("["):
                raise Refus140("enveloppe", "liste de réponses")
            if pistes is None and not texte.startswith(('"', '{')):
                raise Refus140("enveloppe", "objet attendu")
            if not texte.startswith('"') and "{" not in texte:
                return lignes140(texte, pistes)
            if texte.count("{") > texte.count("}"):
                raise Refus140("tronquee", "objet incomplet")
            if pistes is not None and not texte.startswith('"') and texte.count("{") == texte.count("}") == 1:
                texte = texte[texte.index("{"):texte.rindex("}")+1]
            try:
                result = json.loads(texte, object_pairs_hook=uniques)
            except Refus140:
                raise
            except (ValueError, RecursionError):
                raise Refus140("enveloppe", "texte non décodable", True) from None
            continue
        if not isinstance(result, dict):
            raise Refus140("enveloppe", "contenu absent", True)
        complet(result)
        if pistes is None and ("volumes" in result or "vagues" in result):
            return result
        if any(k in result for k in (*PISTES, "saut", "rythme")):
            return dict(result)
        champs = [k for k in CHAMPS_TEXTE if result.get(k) is not None and result[k] != ""]
        # Groq peut exposer le même message à deux endroits. Comparer
        # avant strip, décodage ou conversion, puis suivre le parcours chat
        # normal pour contrôler le choix et le message avec complet().
        if "response" in result and "choices" in result:
            choix = result["choices"]
            if (champs != ["response", "choices"] or not isinstance(choix, list)
                    or len(choix) != 1 or not isinstance(choix[0], dict)
                    or not isinstance(choix[0].get("message"), dict)
                    or not isinstance(result["response"], str)
                    or choix[0]["message"].get("content") != result["response"]):
                raise Refus140("enveloppe", "plusieurs contenus")
            champs = ["choices"]
        if len(champs) > 1:
            raise Refus140("enveloppe", "plusieurs contenus")
        if not champs:
            raise Refus140("enveloppe", "contenu vide", True)
        if champs[0] == "choices":
            choix = result["choices"]
            if choix == []:
                raise Refus140("enveloppe", "aucun choix", True)
            if not isinstance(choix, list) or len(choix) != 1 or not isinstance(choix[0], dict):
                raise Refus140("enveloppe", "choix non unique")
            result = choix[0]
        else:
            if champs[0] == "delta" and result.get("finish_reason") != "stop":
                raise Refus140("tronquee", "fragment isolé")
            result = result[champs[0]]
            if isinstance(result, list):
                result = blocs140(result)
    raise Refus140("enveloppe", "trop de niveaux")


def lire140(rep, pistes=PISTES):
    v = contenu140(rep, pistes)
    if isinstance(v.get("saut"), str) and re.fullmatch("[0-4]", v["saut"]):
        v["saut"] = int(v["saut"])
    for k in (*PISTES, "rythme"):
        x = v.get(k)
        if isinstance(x, list) and all(type(i) is int and 0 <= i <= 8 for i in x):
            v[k] = "".join(map(str, x))
        elif type(x) is int:
            v[k] = str(x)
    try:
        return valider140(json.dumps(v))
    except (ValueError, TypeError, AttributeError, RecursionError):
        raise Refus140("piste", "valeur ou champ invalide") from None


def erreur140(rep, code):
    erreurs = rep.get("errors")
    return isinstance(erreurs, list) and any(
        isinstance(e, dict) and str(e.get("code")) == str(code) for e in erreurs)


def forme140(rep):
    # Liste fermée, même pour les réponses inconnues. Ne jamais montrer
    # les clés reçues, le texte du modèle ou les paramètres du compte.
    r = rep.get("result", rep)
    if isinstance(r, dict):
        if "choices" in r:
            return "chat"
        r = r.get("response", r)
    if isinstance(r, str):
        if not r.strip():
            return "vide"
        if r.count("{") > 1:
            return "plusieurs accolades"
        return "texte JSON" if "{" in r else "texte libre"
    if isinstance(r, list):
        return "liste"
    return "objet" if isinstance(r, dict) else "absent"


def succes140(rep):
    # /ai/run peut envelopper le résultat ou renvoyer directement le chat.
    if rep.get("error") or rep.get("errors"):
        return False
    if "success" in rep:
        return rep["success"] is True
    return rep.get("object") == "chat.completion" and isinstance(rep.get("choices"), list)


mode_simple = False
reprise_utilisee = False


def transmettre(job, pistes, duree=False):
    # Une seule tentative de compatibilité par session, même pour « chat ».
    # Garder le même ordre de pistes, sans renvoyer le contenu refusé.
    global mode_simple, reprise_utilisee
    simple = mode_simple
    while True:
        statut, rep = envoyer140(job, demande140(pistes, simple, duree))
        if erreur140(rep, 3036) or erreur140(rep, 3040):
            return statut, rep, None
        repli = statut in (400, 422) and not rep.get("refusal")
        if statut == 200 and succes140(rep):
            try:
                texte = lire140(rep, pistes)
            except Refus140 as refus:
                repli = refus.compatible
                if not repli or reprise_utilisee:
                    trace("Groq • geste refusé •", refus.args[0], "•", forme140(rep), "•", refus.detail)
                    raise
            else:
                if simple:
                    mode_simple = True
                return statut, rep, texte
        if not repli or reprise_utilisee or chaud():
            return statut, rep, None
        with lock:
            if job in cancelled or reprise_utilisee:
                return statut, rep, None
            reprise_utilisee = True
            # Un serveur qui exige « prompt » le demandera aussi après
            # une panne ou un quota au deuxième appel.
            if statut in (400, 422):
                mode_simple = True
        trace("Groq • format incompatible •", forme140(rep), "• nouvel essai Groq")
        simple = True


def reprise152a(valeur):
    from email.utils import parsedate_to_datetime
    import math
    try:
        if re.fullmatch(rb"[0-9]{1,10}",valeur):
            return max(1,int(valeur))
        return max(1,math.ceil(parsedate_to_datetime(valeur.decode("ascii")).timestamp()-time.time()))
    except (ValueError,TypeError,OverflowError,OSError):
        return 0


def transport155(job,payload,nom):
    grand=payload.pop("_120",False)
    atelier=grand and "response_format" in payload
    limit=payload.get("max_tokens",2048)
    if nom=="Cloudflare":
        endpoint=("https://api.cloudflare.com/client/v4/accounts/"+cloud["compte"]+
                  "/ai/run/@cf/"+("openai/gpt-oss-120b" if grand else "qwen/qwen2.5-coder-32b-instruct"))
        token=cloud["jeton"]
        if atelier:
            payload.pop("model",None)
            payload.pop("reasoning_effort",None)
            payload["options"]={"rejectIfBusy":False}
    else:
        token=groq
        prompt = payload.get("prompt") or payload["messages"][-1]["content"]
        limit = payload.get("max_tokens",2048)
        payload = {"model":"openai/gpt-oss-120b","messages":[{"role":"user","content":prompt}],
                   "max_completion_tokens":max(1024,limit),"reasoning_effort":"low","temperature":0.55}
        if atelier:
            payload["response_format"]={"type":"json_object"}
        endpoint = "https://api.groq.com/openai/v1/chat/completions"
    cfg = 'url = "' + endpoint + '"\nheader = "Authorization: Bearer ' + token + '"\n'
    cmd = ["curl","-q","--config","-","--proto","=https","--noproxy","*","--silent",
           "--connect-timeout","5","--max-time","100" if grand else "80" if limit==1500 else "35","--max-filesize","131072" if atelier else "32768","--write-out",("\n%{http_code}:%header{retry-after}"),
           "-H","Content-Type: application/json","--data-binary",json.dumps(payload)]
    with lock:
        if job in cancelled:
            return 0, {}
        activite[job] = (nom if atelier else ("120B" if grand or nom=="Groq" else "32B"), "", time.monotonic())
        trace(nom+" • demande envoyée")
        process = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        running[job] = process
    body,_ = process.communicate(cfg.encode("ascii"))
    if process.returncode or len(body)>(131256 if atelier else 32952):
        if atelier:
            trace(nom,"• curl",process.returncode)
            return 0,{"transport":process.returncode}
        return 0, {}
    rep,_,code = body.rpartition(b"\n")
    try:
        objet = json.loads(rep, object_pairs_hook=uniques)
    except (ValueError,RecursionError):
        objet = {}
    code,_,attente=code.partition(b":")
    if not isinstance(objet,dict):objet={}
    objet.pop("_attente",None)
    if code==b"429":
        objet["_attente"]=reprise152a(attente.strip())
    if code == b"200" and nom=="Groq":
        try:
            candidate = objet["choices"][0]
            if candidate["finish_reason"] != "stop":
                return 502, {}
            texte = candidate["message"]["content"]
            if not texte.strip():
                return 502, {}
            return 200, {"success":True,"result":{"response":texte}}
        except (KeyError,IndexError,TypeError,AttributeError):
            return 502, {}
    return int(code),objet


def envoyer140(job,payload):
    # Un seul ticket, une tentative par fournisseur en cas de quota.
    for nom,identifiant in (("Cloudflare",cloud and cloud["compte"]),("Groq","groq" if groq else None)):
        if not identifiant:continue
        if job in cancelled or chaud():return 0,{}
        maintenant=time.time()
        quota=root/("quota140-"+identifiant+".json")
        pause=root/("reprise152a-"+identifiant+".json")
        try:
            if quota.exists() and json.loads(quota.read_bytes())==jour():continue
            if pauses155.get(nom,0)>maintenant:continue
            if pause.exists() and float(json.loads(pause.read_bytes()))>maintenant:continue
        except (ValueError,OSError,TypeError,OverflowError,RecursionError):
            trace(nom,"• quota illisible, fournisseur ignoré")
            continue
        source155.nom=nom
        statut,objet=transport155(job,dict(payload),nom)
        if job in cancelled:return 0,{}
        motif,_=diagnostic152b(objet)
        if motif=="quota":
            pauses155[nom]=(jour()+1)*86400
            try:save(quota,jour())
            except OSError:pass
            trace(nom,"• quota journalier atteint")
        elif statut==429 or motif in ("capacite","debit") or statut in (0,401,403,408,500,502,503,504):
            delai=objet.get("_attente",0)
            if type(delai) is not int or delai<1:delai=900 if statut in (401,403) else 60
            pauses155[nom]=time.time()+delai
            if statut==429:
                try:save(pause,pauses155[nom])
                except OSError:pass
            trace(nom,"• HTTP",statut,"• pause",delai,"s")
        else:
            return statut,objet
    source155.nom="Qwen 3B"
    return 204,{}


def plan_local155(job,contexte):
    # Le petit modèle choisit la tactique. Le relais construit les tableaux du jeu.
    if job in cancelled or chaud():raise OSError()
    with lock:
        if job in cancelled:raise OSError()
        activite[job]=("Qwen 3B","local",time.monotonic())
    limites={"axe":(-8,8),"renfort":(12,45),"largeur":(60,105),"formation":(0,2),
             "biome":(0,3),"pression":(1,5),"premiere":(95,135),"seconde":(95,135)}
    schema={"type":"object","additionalProperties":False,"required":list(limites),
            "properties":{k:{"type":"integer","minimum":a,"maximum":b} for k,(a,b) in limites.items()}}
    texte=("Plan a balanced 3-wave beach game. Choose flank axe (-8 left to 8 right), renfort delay, "
           "largeur percent, formation (0 line 1 staggered 2 wedge), biome, pression, premiere and seconde "
           "enemy wave sizes. Return only JSON. Previous simulation [status,red losses,blue losses,red shots,"
           "blue shots,rules,moved] "+json.dumps(contexte["mesures"])+" seed "+secrets.token_hex(3))
    req={"model":"local","messages":[{"role":"user","content":texte}],"max_tokens":192,"temperature":.72,
         "response_format":{"type":"json_object","schema":schema}}
    trace("Iska • stratégie locale Qwen 3B")
    v=json.loads(infer(req,(),job)["brut"],object_pairs_hook=uniques)
    if not isinstance(v,dict) or set(v)!=set(limites) or any(
        type(v[k]) is not int or not a<=v[k]<=b for k,(a,b) in limites.items()):raise ValueError()
    x,w,f,b,h=(v[k] for k in ("axe","largeur","formation","biome","pression"))
    vagues=[[[a,w,h,9,3,2],[-a,110-w//3,5-h,7,2,2]] for a in (x,-x,0)]
    op=[[x,-30,90,6,240,1,b],[0,14,22,f],[4,-9,24,1],[-5,-21,18,2],[0,-30,25,0],
        [h*3,21,24,18,26,32,9]]
    for i in range(8):
        ligne=[0,0,0,1,1,1,0,0,0]
        if i in (0,2,4,7):ligne[0],ligne[8]=3+(i+b)%3,3+(i+f)%3
        op.append(ligne)
    return dict(nom=["Dunes","Givre","Basalte","Acier"][b]+[" en ligne"," en relais"," en pointe"][f],
                intention="Approche par "+("la gauche" if x<0 else "la droite" if x else "le centre"),
                renfort=v["renfort"],groupes=[v["premiere"],v["seconde"]],vagues=vagues,
                abris=[[-8,2,3,2,2,1],[9,7,3,3,3,2],[22,-8,4,1,2,0]],
                regles=[[0,1,0,1,0,x],[0,2,0,0,1,h],[1,0,1,2,2,6]],operation=op)


def jour():
    return int(time.time()//86400)


def transmettre142(job,carte,duree=False,iska=None,limite_jeu=1200,atelier=False):
    pistes = list(PISTES)
    secrets.SystemRandom().shuffle(pistes)
    p = demande141() if carte else demande140(pistes,duree=duree)
    p.update(_120=True,max_tokens=4096 if carte else 2048)
    if iska:
        p=dict(_120=True,messages=[dict(role="user",content=iska)],stream=False,max_tokens=limite_jeu)
        if atelier:
            p.update(model="@cf/openai/gpt-oss-120b",response_format={"type":"json_object"},reasoning_effort="low")
    statut,r = envoyer140(job,p)
    if statut != 200 or not succes140(r):
        return statut,r,None
    obj = r.get("result",r)
    if isinstance(obj,dict):
        complet(obj)
        if iska and obj.get("status")=="incomplete":
            raise Refus140("tronquee")
        if obj.get("status","completed") != "completed":
            raise ValueError()
        if iska and obj.get("output_text") and "output" not in obj:
            if any(obj.get(k) for k in CHAMPS_TEXTE):raise ValueError()
            r={"success":True,"result":{"response":obj["output_text"]}}
        if isinstance(obj.get("output"),list):
            messages = [m for m in obj["output"] if m["type"]!="reasoning"]
            m, = messages
            complet(m)
            if m["type"]!="message" or m.get("status","completed")!="completed":
                raise ValueError()
            if iska and m["content"] and all(b["type"]=="output_text" for b in m["content"]):
                bloc={"type":"output_text","text":"".join(b["text"] for b in m["content"])}
                if obj.get("output_text",bloc["text"])!=bloc["text"]:raise ValueError()
            else:
                bloc, = m["content"]
            if bloc["type"]!="output_text" or any(obj.get(k) for k in ("response","choices","text","content")):
                raise ValueError()
            r = {"success":True,"result":{"response":bloc["text"]}}
    if iska:return statut,r,contenu140(r,None)
    return statut,r,verifier141(contenu140(r,None)) if carte else lire140(r,pistes)

def tenter142(job,carte=False,qwen=False,duree=False):
    if not qwen:
        texte,raison = tenter140(job,carte,True,duree)
        if texte is not None:
            return texte,"","GPT-OSS 120B"
        if raison in ("local","quota","stockage") or job in cancelled or chaud():
            return None,raison,"Qwen 3B"
        return None,raison,"Qwen 3B"
    texte,raison = tenter140(job,carte,duree=duree)
    return texte,raison,"GPT-OSS 120B" if texte is not None else "Qwen 3B"


def tenter140(job, carte=False, grand=False, duree=False):
    global pause_cf
    raison = "enveloppe"
    try:
        if grand:
            statut,r,texte = transmettre142(job,carte,duree)
        elif carte:
            statut,r,texte = transmettre141(job)
        else:
            pistes = list(PISTES)
            secrets.SystemRandom().shuffle(pistes)
            statut,r,texte = transmettre(job, pistes, duree)
        if statut==204:return None,"local"
        if statut==429 or erreur140(r, 3040):
            raison = "charge"
        elif statut in (401,403):
            raison = "acces"
        elif texte is not None:
            trace(source155.nom,"• géométrie 3D vérifiée" if carte else "• proposition lisible • pistes vérifiées")
            return texte, ""
        elif statut!=200:
            raison = "reseau"
    except Refus140 as refus:
        raison = refus.args[0]
    except OSError:
        raison = "reseau"
    except (ValueError,KeyError,AttributeError,TypeError,RecursionError):
        pass
    if grand or carte and raison in ("invalide","enveloppe","tronquee"):
        return None,raison
    pause_cf = (time.monotonic()+{"charge":60,"acces":900,"reseau":90}.get(raison,30),raison)
    return None,raison


# Aucun plan, titre, historique, secret ou texte du jeu dans la requête.
def demande141(local=False, simple=False, reprise=False):
    cible = "9 to 13" if local else "15 to 25"
    consigne = (
        "Invent an original playable three-dimensional sci-fi level from scratch. "
        "Improvise a distinct world, asymmetrical architecture, landmarks, winding paths, "
        "contrasting heights and a coherent colour palette. Design open ground routes around solids. "
        "Creative seed " + secrets.token_hex(4) + ". Return one JSON object only. "
        "Use these exact keys and integer arrays. nom: a short original French place name, letters and spaces only. "
        "taille: [width,depth] in metres, each 20 to 42. depart: [x,z] player start. "
        "but: [x,z] distant destination. mode: one of atteindre, tenir, eliminer. "
        "ennemis: one to four distinct [x,z] guard positions away from the player. "
        "volumes: " + cible + " different solid arrays of exactly eight integers each "
        "[x,z,width,depth,height,base,shape,hue]. x,z are the minimum corner on the map, starting at zero. "
        "Width and depth 1 to 8, height 1 to 12. Base altitude 0 for ground structures, "
        "3 to 10 for overhead spans. Most bases must be 0. Shape 0 box, 1 cylinder, 2 ellipsoid. "
        "Hue 0 to 359 degrees. Avoid overlaps, stay inside the map. No other fields.")
    msg = {"messages":[{"role":"user","content":consigne}]}
    if simple and not local:
        msg = {"prompt":consigne}
    if local and not reprise:
        def liste(item, mini, maxi):
            return {"type":"array","items":item,"minItems":mini,"maxItems":maxi}
        entier = {"type":"integer","minimum":0,"maximum":359}
        paire = liste(entier,2,2)
        props = {"nom":{"type":"string","pattern":"^[a-zA-Z ]{3,32}$"},
                 "taille":paire,"depart":paire,"but":paire,
                 "mode":{"enum":["atteindre","tenir","eliminer"]},
                 "ennemis":liste(paire,1,4),"volumes":liste(liste(entier,8,8),8,14)}
        schema = {"type":"object","properties":props,"required":list(props),"additionalProperties":False}
        msg.update(model="local",response_format={"type":"json_object","schema":schema})
    elif local:
        # Le petit modèle confondait les colonnes d'altitude et de hauteur.
        # Contraindre les types et les domaines uniquement, jamais les positions.
        grammaire = r'''
root ::= "{\"nom\":\"" [A-Za-z] [a-zA-Z ]{2,26} "\",\"taille\":[" dimension "," dimension "],\"depart\":" point ",\"but\":" point ",\"mode\":\"" mode "\",\"ennemis\":[" point ("," point){0,3} "],\"volumes\":[" volume ("," volume){7,13} "]}"
dimension ::= [23] [0-9] | "4" [0-2]
coord ::= [0-9] | [1-3] [0-9]
point ::= "[" coord "," coord "]"
mode ::= "atteindre" | "tenir" | "eliminer"
volume ::= "[" coord "," coord "," [1-8] "," [1-8] "," hauteur ",0," [0-2] "," couleur "]"
hauteur ::= [1-9] | "1" [0-2]
couleur ::= [0-9] | [1-9] [0-9] | [12] [0-9] [0-9] | "3" [0-5] [0-9]
'''
        msg["messages"][0]["content"] += " For this local format set every base to 0. Spread structures across the full width and depth."
        msg.update(model="local",grammar=grammaire.strip())
    return {**msg,"stream":False,"temperature":.88,"max_tokens":800 if local else 1500}


def verifier141(obj):
    def exiger(ok):
        if not ok:
            raise Refus140("invalide", "plan 3D invalide")
    def ligne(v, n):
        exiger(isinstance(v,list) and len(v)==n and all(type(i) is int for i in v))
        return v
    exiger(isinstance(obj,dict) and set(obj)=={"nom","taille","depart","but","mode","ennemis","volumes"})
    nom = obj["nom"]
    exiger(isinstance(nom,str) and re.fullmatch(r"[A-Za-zÀ-ÖØ-öø-ÿ0-9 '’\-]{3,48}",nom)
           and len(nom.strip())>=3 and any(c.isalpha() for c in nom))
    exiger(obj["mode"] in ("atteindre","tenir","eliminer"))
    w,d = ligne(obj["taille"],2)
    exiger(16<=w<=48 and 16<=d<=48)
    exiger(isinstance(obj["volumes"],list) and 6<=len(obj["volumes"])<=32)
    exiger(isinstance(obj["ennemis"],list) and 1<=len(obj["ennemis"])<=5)
    occupe, volumes = set(), []
    # Ajustements limités aux collisions. Ne pas compléter un plan pauvre.
    def proches(x,z,rayon):
        for r in range(rayon+1):
            for i in range(-r,r+1):
                for j in range(-r,r+1):
                    if abs(i)+abs(j)==r and 0<=x+i<w and 0<=z+j<d:
                        yield x+i,z+j
    for v in obj["volumes"]:
        x,z,l,p,h,y,f,c = ligne(v,8)
        exiger(0<=x<w and 0<=z<d and 1<=l<=12 and 1<=p<=12 and 1<=h<=16
               and (y==0 or 3<=y<=12) and 0<=f<=2 and 0<=c<=360)
        for a,b in proches(x,z,3):
            if a+l>w or b+p>d:
                continue
            if any(a<i+u and i<a+l and b<j+t and j<b+p and y<k+m and k<y+h
                   for i,j,u,t,m,k,*_ in volumes):
                continue
            volumes.append([a,b,l,p,h,y,f,c])
            if not y:
                occupe.update((i,j) for i in range(a,a+l) for j in range(b,b+p))
            break
    exiger(len(volumes)>=6 and sum(v[5]==0 for v in volumes)>=4
           and len({v[4]+v[5] for v in volumes})>=2 and max(v[4] for v in volumes)>=3)
    exiger(obj["depart"]!=obj["but"])
    # La case libre la plus proche peut être une alvéole fermée.
    reste = {(i,j) for i in range(w) for j in range(d)} - occupe
    accessible = set()
    while reste:
        file = [min(reste)]
        reste.remove(file[0])
        for i,j in file:
            for pt in proches(i,j,1):
                if pt in reste:
                    file.append(pt)
                    reste.remove(pt)
        if len(file)>len(accessible):
            accessible = set(file)
    exiger(len(accessible)*3>=w*d)
    places = []
    for pos in [obj["depart"],obj["but"],*obj["ennemis"]]:
        x,z = ligne(pos,2)
        exiger(0<=x<w and 0<=z<d)
        # Un modèle place parfois le joueur dans un bâtiment. Conserver la
        # destination et les gardes près du point demandé, hors de la capsule.
        ecart = 6 if len(places)==1 else 3
        case = next(((a,b) for a,b in proches(x,z,min(8,min(w,d)//4))
                     if (a,b) in accessible and (a,b) not in places
                     and (not places or abs(a-places[0][0])+abs(b-places[0][1])>=ecart)),None)
        exiger(case is not None)
        places.append(case)
    resultat = dict(obj,nom=nom.strip(),volumes=volumes,depart=list(places[0]),but=list(places[1]),
                    ennemis=[list(p) for p in places[2:]])
    return resultat


def transmettre141(job):
    payload = demande141(simple=mode_simple)
    statut,rep = envoyer140(job,payload)
    if (statut in (400,422) and "messages" in payload and not rep.get("refusal")
            and not erreur140(rep,3036) and not erreur140(rep,3040) and not chaud()):
        statut,rep = envoyer140(job,demande141(simple=True))
    plan = None
    if statut==200 and succes140(rep) and not erreur140(rep,3036) and not erreur140(rep,3040):
        plan = verifier141(contenu140(rep,None))
    return statut,rep,plan


def carte141(path,ticket,local,qwen=False):
    job = ticket["id"]
    result = dict(ticket,etat="invalide")
    try:
        if chaud():
            result["etat"]="chaleur"
            return
        trace("Carte 3D • création indépendante")
        plan,raison,moteur = (None,"local","Qwen 3B") if local else tenter142(job,True,qwen)
        if plan is None:
            moteur = "Qwen 3B"
            # Un second essai vierge si le 3B produit une géométrie impossible.
            for essai in range(2):
                if chaud():
                    result["etat"]="chaleur"
                    return
                with lock:
                    if job in cancelled:
                        return
                    activite[job] = ("3B",raison,time.monotonic())
                trace("Carte 3D • calcul local 3B •",raison)
                try:
                    rep = infer(demande141(local=True,reprise=bool(essai)),(),job)
                    if "brut" not in rep:
                        result["etat"] = rep.get("etat","invalide")
                        return
                    plan = verifier141(json.loads(rep["brut"],object_pairs_hook=uniques))
                    break
                except (ValueError,TypeError,KeyError,IndexError,RecursionError):
                    continue
        if plan is not None:
            result.update(etat="termine",origine=moteur,motif=raison,plan=plan)
    except (ValueError,TypeError,KeyError,IndexError,OSError,RecursionError):
        pass
    finally:
        with lock:
            try:
                if job not in cancelled:
                    save(path,result)
                    trace("Carte 3D •",result["etat"],result.get("origine",""),"•",len(result.get("plan",{}).get("volumes",[])),"volumes")
            finally:
                activite.pop(job,None)
                running.pop(job,None)


def pistes_vierges(prompt, duree=False):
    # L'ordre de rédaction change. Qwen choisit toutes les valeurs et la durée.
    # Aucune réponse antérieure n'entre dans ce contexte.
    schema = prompt["response_format"]["schema"]
    props = schema["properties"]
    debut = ["idee", "saut", "rythme"]
    if duree:
        props = {**props, "duree":{"type":"number"}}
        debut.append("duree")
        message = prompt["messages"][0]
        instruction = " Choose duree freely as a positive number of seconds for the entire movement, including long moves."
        prompt = {**prompt,"messages":[{**message, "content":message["content"]+instruction}]}
    pistes = [k for k in props if k not in debut]
    secrets.SystemRandom().shuffle(pistes)
    ordre = debut + pistes
    nouveau = {**schema, "properties": {k:props[k] for k in ordre}, "required":ordre}
    # La limite d'entrée de 230 reste compatible avec le protocole 117.
    # Le titre et les pistes longues peuvent dépasser ce seuil en sortie.
    return {**prompt, "max_tokens":320,
            "response_format": {**prompt["response_format"], "schema":nouveau}}


def experiences(path, ticket, prompt):
    job = ticket["id"]
    result = {**ticket, "essais":[]}
    distant = "origines" in ticket
    duree = ticket.get("duree143") is True
    if distant:
        result.update(origines=[], motifs=[])
    try:
        for i in range(3):
            with lock:
                if job in cancelled:
                    return
            if chaud():
                result["etat"] = "chaleur"
                break
            demande = prompt
            if ticket.get("pistes_vierges"):
                demande = pistes_vierges(prompt, duree)
            elif i:
                prompt["messages"] = prompt["messages"][:1] + [
                    {"role":"assistant", "content":result["essais"][-1]},
                    {"role":"user", "content":"Autre invention libre, différente. Pense aussi au second compagnon."}]
            texte, raison, origine = tenter142(job,duree=duree) if distant else (None, "", "Qwen 3B")
            with lock:
                if job in cancelled:
                    return
            if chaud():
                result["etat"] = "chaleur"
                break
            if distant and texte is None:
                with lock:
                    activite[job] = ("3B", raison, time.monotonic())
                trace("3B • calcul local", i+1, "/ 3 •", raison)
            try:
                proposal = {"brut":texte} if texte is not None else infer(demande, (), job)
            except (ValueError, KeyError, TypeError, IndexError, RecursionError):
                if not ticket.get("pistes_vierges"):
                    raise
                # Une case vide signale un refus. Ne jamais transmettre un
                # extrait tronqué, ni priver les essais suivants de leur tour.
                proposal = {"brut":""}
                trace("Ahsoka • réponse", i+1, "illisible ou tronquée")

            if ticket.get("suivi140b") and proposal.get("etat") == "delai":
                # Un échec du modèle local ne condamne plus les autres essais.
                trace("3B • délai dépassé pour l’essai", i+1, "/ 3")
                proposal = {"brut":""}
                raison = "delai3b"
            if "brut" not in proposal:
                result["etat"] = proposal.get("etat", "annule")
                break
            if distant:
                result["origines"].append(origine)
                # La 140 ne connaît que le motif générique « invalide ».
                if raison in ("enveloppe", "tronquee", "piste") and not ticket.get("diagnostic140a"):
                    raison = "invalide"
                result["motifs"].append(raison)
                trace("essai",i+1,origine,raison)
            result["essais"].append(proposal["brut"])
            with lock:
                if job in cancelled:
                    return
                activite.pop(job, None)
                save(path, result)
                trace("atelier • réponse", i+1, "/ 3 enregistrée")
        else:
            result["etat"] = "termine"
    except (ValueError, KeyError, TypeError, IndexError, OSError, RecursionError):
        result["etat"] = "invalide"
    finally:
        with lock:
            try:
                if job not in cancelled:
                    save(path, result)
                    trace("atelier •", result["etat"])
            finally:
                activite.pop(job, None)
                running.pop(job, None)


def commencer(path, job, data):
    if running:
        return {"etat":"occupe", "id":job}
    p = data["requete"]
    if (p["model"] != "local" or p["stream"] is not False or p["max_tokens"] != 230
            or len(p["messages"]) != 1 or len(encoded(p)) > 8192
            or p["response_format"]["type"] != "json_object"):
        raise ValueError()
    # Le modèle local ne reçoit ni signature, ni chemin, ni fonction externe.
    prompt = {k:p[k] for k in ("model","stream","max_tokens","messages","response_format")}
    prompt["temperature"] = 0.92
    ticket = {"id":job, "etat":"analyse", "essais":[]}
    schema = prompt["response_format"].get("schema", {})
    champs = schema.get("properties", {}) if isinstance(schema, dict) else {}
    if (p.get("pistes_vierges") is True and isinstance(champs, dict)
            and all(k in champs for k in ("idee", "saut", "rythme", "brasG", "brasD"))
            and prompt["messages"][0]["role"] == "user"):
        ticket["pistes_vierges"] = True
        if p.get("cloudflare140") is True and autorise140(schema):
            if p.get("duree143") is True:
                ticket["duree143"] = True
            ticket.update(origines=[], motifs=[])
            if p.get("diagnostic140a") is True:
                ticket["diagnostic140a"] = True
                if p.get("suivi140b") is True:
                    ticket["suivi140b"] = True
    save(path,ticket)
    running[job] = None
    threading.Thread(target=experiences,args=(path,ticket,prompt),daemon=True).start()
    trace("Ahsoka • trois créations indépendantes" if ticket.get("pistes_vierges")
          else "atelier • série confiée à Termux")
    return ticket


def ordres147(renfort, vagues):
    # Le retour d'expérience peut contenir uniquement les paramètres numériques du plan testé.
    if type(renfort) is not int or not 12 <= renfort <= 45:
        return False
    def tableau(v,n):
        return isinstance(v,list) and len(v)==n
    limites=((-9,9),(35,110),(-6,9),(6,10),(0,7),(0,6))
    if not tableau(vagues,3):
        return False
    for vague in vagues:
        if not tableau(vague,2):
            return False
        for equipe in vague:
            if not tableau(equipe,6) or any(type(x) is not int or not a<=x<=b for x,(a,b) in zip(equipe,limites)):
                return False
    return True


def strategie147(job,path,ticket,bilan,precedent):
    result = dict(ticket,etat="invalide")
    try:
        if chaud():
            result["etat"]="chaleur"
            return
        date=jour()
        budget=root/"iska147.json"
        suivi=json.loads(budget.read_bytes()) if budget.exists() else [date,0,0]
        maintenant=int(time.time())
        if suivi[0]!=date:
            suivi=[date,0,suivi[2]]
        if suivi[1]>=6 or maintenant<suivi[2]+600:
            result.update(etat="pause",secondes=max(1,(date+1)*86400-maintenant if suivi[1]>=6 else suivi[2]+600-maintenant))
            return
        # Une seule génération pour les six ordres, sans réessai payant.
        consigne=("Invent a fresh balanced strategy for both teams in a 300s beach video game. "
            "157 blue plus 46 reinforcements push north against 350 red in 3 waves. Centre lane open, obstacles on sides. "
            "Vary movement, aim and fire across waves. Return ONLY one compact JSON object with exactly three keys. "
            "nom: French name 3 to 28 ASCII letters or spaces. renfort: integer 12 to 45 seconds for final blue support. "
            "vagues: 3 arrays, each containing two arrays (blue first, red second). Each team array has exactly six integers: "
            "lane for movement and target priority -9 to 9, width percent 35 to 110, forward shift -6 to 9, "
            "fire opportunities per ten ticks 6 to 10, flank separation 0 to 7, retreat when depleted 0 to 6. "
            "Use whole numbers, no labels in arrays. Make capture possible but challenging. Seed "+secrets.token_hex(3))
        if bilan:
            consigne+=" Last test [red lost,blue lost,seconds,player shots,hits,won]: "+json.dumps(bilan)
            if precedent:
                consigne+=". Its [renfort,vagues]: "+json.dumps(precedent,separators=(",",":"))+". Improve it."
        if job in cancelled:
            return
        save(budget,[date,suivi[1]+1,maintenant])
        statut,r,plan=transmettre142(job,False,iska=consigne)
        if statut==204:
            result["etat"]="local"
        elif statut!=200:
            result["etat"]="reseau"
        elif isinstance(plan,dict) and set(plan)=={"nom","renfort","vagues"}:
            if not isinstance(plan["nom"],str) or not re.fullmatch("[a-zA-ZÀ-ÖØ-öø-ÿ ]{3,28}",plan["nom"]):
                return
            plan["nom"]=" ".join(plan["nom"].split())
            if len(plan["nom"])<3 or not ordres147(plan["renfort"],plan["vagues"]):
                return
            result.update(etat="termine",origine="GPT-OSS 120B",plan=plan)
    except (ValueError,TypeError,KeyError,IndexError,AttributeError,OSError,RecursionError):
        pass
    finally:
        with lock:
            try:
                if job not in cancelled:
                    save(path,result)
                    trace("Iska •",result["etat"])
            finally:
                activite.pop(job,None)
                running.pop(job,None)


def ligne148(ligne, bornes):
    return (isinstance(ligne,list) and len(ligne)==len(bornes)
            and all(type(n) is int and a<=n<=b for n,(a,b) in zip(ligne,bornes)))


def operation152(o):
    return (isinstance(o,list) and len(o)==14
        and ligne148(o[0],[(-18,18),(-33,-27),(40,300),(2,12),(120,300),(0,2),(0,3)])
        and all(ligne148(v,[(-12,12),z,(12,32),(0,2)]) for v,z in zip(o[1:5],[(6,18),(-18,-6),(-26,-13),(-33,-18)]))
        and ligne148(o[5],[(0,23)]+[(15,29)]*4+[(8,70),(6,12)])
        and all(ligne148(v,[(0,5)]*9) for v in o[6:])
        and 4<=sum(x>=3 for v in o[6:] for x in v)<=28)


def edition148(projet):
    if isinstance(projet,list) and len(projet)==6:
        return operation152(projet[-1]) and edition148(projet[:5])
    if not isinstance(projet,list) or len(projet) not in (2,5) or not ordres147(*projet[:2]):
        return False
    if len(projet)==2:
        return True  # archives 147
    abris,groupes,regles=projet[2:]
    if not ligne148(groupes,[(60,170)]*2) or not 60<=350-sum(groupes)<=190:
        return False
    if not isinstance(abris,list) or not 2<=len(abris)<=12:
        return False
    for objet in abris:
        if not ligne148(objet,[(-28,28),(-25,12),(1,6),(1,4),(1,4),(0,2)]):
            return False
    if not isinstance(regles,list) or not 1<=len(regles)<=10:
        return False
    for r in regles:
        if not ligne148(r,[(0,1),(0,3),(0,2),(0,350),(0,3),(-9,10)]):
            return False
        if r[3]>(40,350,350)[r[2]]:
            return False
        a,b=((-9,9),(-6,9),(2,10),(0,7))[r[4]]
        if not a<=r[5]<=b:
            return False
    return True


def contexte148(data):
    if set(data)!={"action","id","nonce","terrain","bilan","teste","edition","mesures"}:
        raise ValueError()
    if not re.fullmatch("[a-f0-9]{32}",data["nonce"]):
        raise ValueError()
    terrain=data["terrain"]
    if not isinstance(terrain,list) or not 1<=len(terrain)<=48:
        raise ValueError()
    if any(not ligne148(t,[(-80,80),(-80,80),(1,32),(1,32)]) for t in terrain):
        raise ValueError()
    for cle in ("teste","edition"):
        if data[cle]!=[] and not edition148(data[cle]):
            raise ValueError()
    if data["bilan"]!=[] and not ligne148(data["bilan"],[(0,350),(0,203),(0,301),(0,100000),(0,100000),(0,1)]):
        raise ValueError()
    if data["mesures"]!=[] and not ligne148(data["mesures"],[(0,4),(0,350),(0,203),(0,5000),(0,5000),(0,10),(0,12)]):
        raise ValueError()
    return {k:data[k] for k in ("terrain","bilan","teste","edition","mesures")}


def consigne148(c):
    # Aucun nom, chemin, texte utilisateur, code ou secret ne quitte Termux.
    compact=lambda x:json.dumps(x,separators=(",",":"))
    texte=("You are Alina, level designer and gameplay programmer for a new 3D battlefield. Invent terrain, mission, deployment and fleet together. "
        "Edit the geometry AND write reactive orders for both NPC teams. 157 blue and 46 reinforcements "
        "push north (decreasing z) to capture your chosen objective against 350 red in 3 waves. Create a distinct, "
        "challenging, winnable layout. Keep the centre path clear. Avoid existing obstacles [x,z,width,depth] in metres: "
        +compact(c["terrain"])+". Output one compact JSON object only. Exact keys, all numbers integers. "
        "nom: French title 3-28 letters or spaces. intention: one short French sentence explaining your edit (max 95 characters). "
        "renfort: last blue transport time 12..45. vagues: three pairs of arrays (blue then red), each team array has "
        "six values [lane -9..9,width percent 35..110,advance -6..9,fire per ten ticks 6..10,wings 0..7,retreat 0..6]. "
        "abris: 3 to 8 new solid objects as [centre x,centre z,width,depth,height,colour index], x from -28 to -5 or 5 to 28, "
        "z -25..12, width 1..6, depth 1..4, height 1..4, colour 0..2. Space them apart. Height 1 builds cargo crates, taller with width up to 3 builds decorative generators, taller and wider builds barricades. Choose a varied mix. "
        "groupes: exactly TWO integers [first,second] e.g. [115,120]. Choose each between 95 and 135. Never include third count. "
        "regles: 2-6 rules as [team 0 blue or 1 red,wave 0 all or 1..3,condition,threshold,action,value]. "
        "Conditions 0 seconds in wave >= threshold (0..40), 1 team losses >= threshold, 2 enemies left <= threshold. "
        "Actions 0 set lane -9..9, 1 advance -6..9, 2 fire 2..10, 3 wings 0..7. Later matches override earlier ones. "
        "operation: exactly 14 arrays. First [objective X -18..18, objective Z -33..-27, required red losses 40..300, hold seconds 2..12, time limit 120..300, tanks to destroy 0..2, biome 0 desert 1 ice 2 volcanic 3 industrial]. "
        "Next FOUR formations [center X -12..12, center Z, columns 12..32, shape 0 ranks 1 staggered 2 wedge] for 157 blue Z 6..18 then red waves Z -18..-6, -26..-13, -33..-18 respectively. "
        "Sixth [aircraft permutation index 0..23, four absolute X distances 15..29 for initial left/right and reinforcement left/right, blue loss trigger 8..70, flight height 6..12]. "
        "Finally EIGHT rows of NINE digits each as integer arrays for your map north to south, cell centers x=-32..32 step 8, z=-35..21 step 8. 0 ground 1 road 2 plaza 3 tower 4 ridge 5 depot. Place 4 to 28 buildings total, avoid center column and landing areas. "
        "Past numeric projects are [renfort,vagues,abris,groupes,regles,operation] or just the first two.")
    if c["bilan"]:
        texte+=" Player trial "+compact(c["teste"])+" [red lost,blue lost,seconds,player shots,hits,won] "+compact(c["bilan"])+"."
    if c["edition"]:
        texte+=" Current draft "+compact(c["edition"])+"."
    if c["mesures"]:
        texte+=(" Review the last simulation [status,red lost,blue lost,blue shots,red shots,rules used,objects repositioned] "
            +compact(c["mesures"])+". Status 0 valid, 1 blocked layout, 2 unplayable, 3 invalid format, 4 duplicate. "
            "Fix weak points using this evidence. Change geometry and orders, keep what worked. Return the entire revised project.")
    texte+=" Use exactly these keys: nom,intention,renfort,vagues,abris,groupes,regles,operation. Keep reasoning short. Use arrays, no labels in arrays. Shape of vagues: [[[lane,width,advance,fire,wings,retreat],[lane,width,advance,fire,wings,retreat]], ...] with exactly three pairs. No script, no extra fields."
    texte+=' Example of valid structure only, invent your own values: {"nom":"\\u00c9cume","intention":"Ouvrir deux passages entre les abris.","renfort":18,"groupes":[90,140],"vagues":[[[5,65,4,8,2,3],[-5,85,2,7,3,4]],[[0,90,3,9,3,2],[2,75,1,6,1,0]],[[-4,70,2,10,3,3],[6,80,2,9,0,2]]],"abris":[[-8,2,3,2,2,1],[9,7,3,3,3,2],[22,-8,4,1,2,0]],"regles":[[0,1,0,1,0,-6],[0,2,0,0,1,3],[1,0,1,2,2,4]],"operation":[[11,-30,90,6,240,1,0],[0,14,22,2],[4,-9,24,1],[-5,-21,18,2],[0,-30,25,0],[12,21,24,18,26,32,9],[3,1,0,0,1,0,0,1,5],[0,0,1,2,1,2,1,0,0],[4,0,0,1,1,1,0,0,4],[0,3,0,0,1,0,0,5,0],[0,0,2,1,1,1,2,0,0],[0,1,0,0,1,0,0,1,0],[0,1,0,0,2,0,0,1,0],[5,1,0,1,1,1,0,1,3]]}'
    return texte+" Seed "+secrets.token_hex(3)


def adapter150(p):
    # Normaliser uniquement les variantes sans ambiguïté. Les bornes du
    # protocole 148 et le banc du jeu restent obligatoires.
    if not isinstance(p,dict) or set(p)-{"intention","operation"}!={"nom","renfort","vagues","abris","groupes","regles"}:
        return "champs"
    if not isinstance(p["nom"],str) or not re.fullmatch(r"[a-zA-ZÀ-ÖØ-öø-ÿ ’'0-9–-]{3,64}",p["nom"]):
        return "titre"
    p["nom"]=" ".join(re.findall("[a-zA-ZÀ-ÖØ-öø-ÿ]+",p["nom"]))[:28].strip()
    if len(p["nom"])<3:return "titre"
    if not operation152(p.get("operation")):return "operation"
    g=p["groupes"]
    if ligne148(g,[(60,170),(60,170),(60,190)]) and sum(g)==350:p["groupes"]=g[:2]
    v=p["vagues"]
    if isinstance(v,list):
        if len(v)==6:v=[v[i:i+2] for i in range(0,6,2)]
        for i,pair in enumerate(v):
            if isinstance(pair,dict):
                for a,b in (("bleu","rouge"),("blue","red"),("bleus","rouges")):
                    if set(pair)=={a,b}:v[i]=[pair[a],pair[b]]
        p["vagues"]=v
    if not ordres147(p["renfort"],v):return "vagues"
    if not ligne148(p["groupes"],[(60,170)]*2) or not 60<=350-sum(p["groupes"])<=190:return "groupes"
    if not isinstance(p["abris"],list) or not 2<=len(p["abris"])<=12 or any(
        not ligne148(b,[(-28,28),(-25,12),(1,6),(1,4),(1,4),(0,2)]) for b in p["abris"]):return "abris"
    if not edition148([p[k] for k in ("renfort","vagues","abris","groupes","regles")]):return "regles"
    return ""


def diagnostic152b(rep):
    # Ne jamais journaliser le corps, un message du fournisseur ou un identifiant.
    erreurs=rep.get("errors",[])
    elements=[rep,rep.get("error")]+(erreurs if isinstance(erreurs,list) else [erreurs])
    codes=set()
    messages=[]
    for e in elements:
        if isinstance(e,dict):
            codes.add(str(e.get("code","")))
            messages.extend(str(e.get(k,""))[:512].lower() for k in ("message","type"))
        elif isinstance(e,str):
            messages.append(e[:512].lower())
    texte=" ".join(messages)
    if "3036" in codes:return "quota","3036"
    if "3040" in codes:return "capacite","3040"
    if "daily free allocation" in texte or "daily neuron" in texte:return "quota",""
    if "capacity temporarily exceeded" in texte or "out of capacity" in texte:return "capacite",""
    if "rate limit" in texte or "rate_limit" in texte:return "debit",""
    return "inconnu",""


def atelier148(job,path,ticket,contexte):
    result=dict(ticket,etat="invalide")
    try:
        if job in cancelled:return
        if chaud():
            result["etat"]="chaleur"
            return
        statut,r,p=transmettre142(job,False,iska=consigne148(contexte),limite_jeu=3072,atelier=True)
        if job in cancelled:return
        if chaud():
            result["etat"]="chaleur"
            return
        if statut==204:
            try:
                p=plan_local155(job,contexte)
            except (ValueError,TypeError,KeyError,IndexError,OSError,AttributeError,RecursionError):
                result["etat"]="chaleur" if chaud() else "local"
                return
            if chaud():
                result["etat"]="chaleur"
                return
        elif statut!=200 or not succes140(r):
            result.update(etat="reseau",motif="service")
            return
        motif=adapter150(p)
        if motif:
            result["motif"]=motif
            return
        # Cette légende est du texte d'affichage, jamais une commande.
        description=p.get("intention","")
        p["intention"]=(" ".join(description.split())[:95] if isinstance(description,str) else "")
        result.update(etat="termine",origine="Qwen 3B" if statut==204 else "GPT-OSS 120B",fournisseur=source155.nom,plan=p)
    except Refus140 as erreur:
        result["motif"]="tronquee" if str(erreur)=="tronquee" else "enveloppe"
    except (ValueError,TypeError,KeyError,IndexError,AttributeError,OSError,RecursionError):
        result["motif"]="enveloppe"
    finally:
        with lock:
            try:
                if job not in cancelled:
                    save(path,result)
                    trace("Iska • atelier 155 •",result["etat"],result.get("motif",""))
            finally:
                activite.pop(job,None)
                running.pop(job,None)


def dispatch(data):
    action = data["action"]
    if action == "test":
        return {"etat": "pret", "duo": 117, "version": "121h", "modele": modele_present()}
    job = data["id"]
    if not re.fullmatch("[a-f0-9]{32}", job):
        raise ValueError()
    path = drafts / (job + ".json")
    with lock:
        if action not in ("lire", "analyser", "annuler", "creer117", "carte141","iska147","atelier148"):
            raise ValueError()
        if action == "annuler":
            # Une annulation reçue avant le POST de départ doit aussi gagner.
            if job in cancelled:
                return {"etat": "annule", "id": job}
            if job not in running and path.exists():
                etat = json.loads(path.read_bytes()).get("etat")
                return {"etat": "annule" if etat == "annule" else "termine", "id": job}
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
            elif result.get("atelier148") and job in activite:
                result["fournisseur"]=activite[job][0]
            elif result.get("suivi140b") and job in activite:
                moteur, motif, debut = activite[job]
                result["en_cours"] = {"moteur": moteur, "motif": motif, "relais": "150",
                                      "secondes": int(time.monotonic() - debut)}
            return result
        if action == "lire":
            return {"etat": "absent", "id": job}
        if action=="atelier148":
            if running:return {"etat":"occupe","id":job}
            contexte=contexte148(data)
            ticket={"id":job,"etat":"analyse","atelier148":True}
            save(path,ticket)
            running[job]=None
            threading.Thread(target=atelier148,args=(job,path,ticket,contexte),daemon=True).start()
            return ticket
        if action=="iska147":
            if running:return {"etat":"occupe","id":job}
            bilan=data["bilan"]
            precedent=data.get("precedent",[])
            if (set(data)-{"precedent"}!={"action","id","nonce","bilan"} or not re.fullmatch("[a-f0-9]{32}",data["nonce"])
                    or not isinstance(precedent,list)
                    or precedent and (len(precedent)!=2 or not ordres147(*precedent))
                    or not isinstance(bilan,list) or len(bilan) not in (0,6)
                    or any(type(x)!=int or not 0<=x<=100000 for x in bilan)):raise ValueError()
            ticket={"id":job,"etat":"analyse","iska147":True}
            save(path,ticket)
            running[job]=None
            threading.Thread(target=strategie147,args=(job,path,ticket,bilan,precedent),daemon=True).start()
            return ticket
        if action == "carte141":
            if running:
                return {"etat":"occupe", "id":job}
            if (type(data.get("local")) is not bool or type(data.get("qwen",False)) is not bool or set(data)-{"qwen"} != {"action","id","local","nonce"}
                    or not re.fullmatch("[a-f0-9]{32}",data["nonce"])):
                raise ValueError()
            ticket = {"id":job, "etat":"analyse", "carte141":True, "suivi140b":True}
            save(path, ticket)
            running[job] = None
            threading.Thread(target=carte141, args=(path,ticket,data["local"],data.get("qwen",False)), daemon=True).start()
            return ticket
        if action == "creer117":
            return commencer(path,job,data)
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


class Serveur(ThreadingHTTPServer):
    # Une lecture lente ne bloque plus les autres vérifications locales.
    daemon_threads = False
    places = threading.BoundedSemaphore(8)

    def process_request(self, request, address):
        if not self.places.acquire(blocking=False):
            self.shutdown_request(request)
            return
        try:
            super().process_request(request, address)
        except BaseException:
            self.places.release()
            raise

    def process_request_thread(self, request, address):
        try:
            super().process_request_thread(request, address)
        finally:
            self.places.release()


class Relay(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def setup(self):
        super().setup()
        self.connection.settimeout(10)

    def handle(self):
        # Couvre aussi send_error, end_headers, write et le flush final.
        # dispatch a son propre cycle de vie, même si Godot disparaît.
        try:
            super().handle()
        except (ConnectionError, TimeoutError):
            self.close_connection = True
            action = getattr(self, "action_alina", "HTTP")
            if action == "test":
                trace("Test interrompu avant remise de la réponse • aucun ticket créé")
            elif action == "lire":
                trace("Lecture interrompue • ticket conservé pour la reprise")
            else:
                trace("Connexion coupée •", action)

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
            if request.get("action") in ("test", "analyser", "lire", "annuler", "creer117", "carte141","iska147","atelier148"):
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


from contextlib import contextmanager

model = None
garde = threading.Lock()
usagers = 0
dernier = 0
ferme = False

def arreter():
    global model
    if model and model.poll() is None:
        model.terminate()
        try:
            model.wait(5)
        except subprocess.TimeoutExpired:
            model.kill()
            model.wait()
        trace("3B déchargé")
    model = None

@contextmanager
def local142(job=None):
    global model, usagers, dernier
    with garde:
        if ferme or job in cancelled or chaud():
            raise OSError()
        if not model or model.poll() is not None:
            with socket.socket() as test:
                test.bind(("127.0.0.1",18772))
            trace("chargement du 3B à la demande")
            model = subprocess.Popen(["bash",str(Path.home()/"chronos155.sh")])
        usagers += 1
        serveur = model
    try:
        debut = time.monotonic()
        while serveur.poll() is None and not ferme and job not in cancelled:
            c = HTTPConnection("127.0.0.1",18772,timeout=2)
            try:
                c.request("GET","/health")
                r = c.getresponse()
                if r.status == 200 and json.loads(r.read(8192)).get("status") == "ok":
                    break
            except (OSError,HTTPException,ValueError,AttributeError):
                pass
            finally:
                c.close()
            if time.monotonic()-debut > 600:
                raise OSError()
            time.sleep(.4)
        else:
            raise OSError()
        yield
    finally:
        with garde:
            usagers -= 1
            dernier = time.monotonic()

def infer(prompt,targets,job):
    with local142(job):
        if chaud() or job in cancelled:raise OSError()
        return calcul(prompt,targets,job)

class Facade(BaseHTTPRequestHandler):
    def log_message(self,*args):
        pass

    def repondre(self,body,code=200):
        self.send_response(code)
        self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            self.repondre(encoded({"status":"ok"}))
        elif self.path == "/v1/models":
            self.repondre(encoded({"object":"list","data":[{"id":"qwen2.5-3b-instruct-q4_k_m.gguf","object":"model"}]}))
        else:
            self.send_error(404)

    def do_POST(self):
        if (self.path != "/v1/chat/completions" or "Origin" in self.headers
                or self.headers.get_content_type() != "application/json"):
            return self.send_error(403)
        self.connection.settimeout(10)
        try:
            n = int(self.headers.get("Content-Length","0"))
            if not 0 < n <= 131072:
                return self.send_error(413)
            data = self.rfile.read(n)
            if not isinstance(json.loads(data).get("messages"),list):
                return self.send_error(400)
            with local142():
                c = HTTPConnection("127.0.0.1",18772,timeout=300)
                try:
                    c.request("POST",self.path,data,{"Content-Type":"application/json"})
                    r = c.getresponse()
                    self.repondre(r.read(),r.status)
                finally:
                    c.close()
        except (OSError,ValueError,HTTPException,AttributeError,RecursionError):
            self.send_error(503)


def modele_present():
    try:
        with socket.create_connection(("127.0.0.1", 18770), timeout=0.6):
            return True
    except OSError:
        return False


if chaud():
    raise SystemExit("Téléphone trop chaud. Réessaie après refroidissement.")
premiere_association = not key_path.exists()
if premiere_association:
    with key_path.open("x") as f:
        f.write(f"{secrets.randbelow(10**12):012d}")
key = key_path.read_bytes()
if not re.fullmatch(rb"[0-9]{12}", key):
    raise SystemExit("Code local illisible. Vérifie ~/.local/share/alina109i/code.")
try:
    server = Serveur(("127.0.0.1", 18771), Relay)
except OSError as err:
    import errno
    if err.errno != errno.EADDRINUSE:
        raise SystemExit("Écoute locale impossible sur 18771. Vérifie les droits de Termux.")
    raise SystemExit("Relais déjà actif. Arrête l’ancien relais avec Ctrl+C puis relance bash ~/alina155.sh.")
try:
    facade = ThreadingHTTPServer(("127.0.0.1",18770),Facade)
    threading.Thread(target=facade.serve_forever,daemon=True).start()
    moteurs=" → ".join((["Cloudflare"] if cloud else [])+(["Groq"] if groq else [])+["3B local"])
    print("Alina 155 • "+moteurs+" • Garde ton association Termux existante.")
    if not cloud:print("Cloudflare absent • configuration avec bash ~/alina155.sh --cloudflare")
    if not groq:print("Groq absent • configuration avec bash ~/alina155.sh --groq")
    if premiere_association and os.isatty(1):
        print("Code privé uniquement pour une nouvelle association :", key.decode())
    print("Garde cette session ouverte. Ctrl+C pour arrêter le relais.")
    server.timeout = 0.5
    while True:
        with garde:
            if model and not usagers and time.monotonic()-dernier >= 60:
                arreter()
        server.handle_request()
except KeyboardInterrupt:
    pass
finally:
    server.server_close()
    with lock:
        for process in running.values():
            if process is not None and process.poll() is None:
                process.terminate()
    with garde:
        ferme = True
        arreter()
PY
