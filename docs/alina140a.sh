#!/usr/bin/env bash
set -eu
umask 077
cd "$HOME"
if ! command -v llama-server >/dev/null || ! command -v python3 >/dev/null || ! command -v curl >/dev/null; then
    pkg install -y python llama-cpp curl coreutils
fi
# La clé Workers AI est saisie uniquement sur le terminal, jamais en argument.
case "$*" in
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
    print("Seule une consigne de mouvement est transmise à Workers AI. Entrée vide pour annuler.")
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
    print("Configuration enregistrée. L’accès sera vérifié au premier geste libre.")
CONFIG140
        if [ "$1" = "--oublier" ]; then exit 0; fi ;;
    --local) export ALINA_LOCAL_140=1 ;;
    "") ;;
    *) echo 'Options : --cloudflare, --local, --oublier' >&2; exit 2 ;;
esac
if [ "$#" -eq 0 ] && [ -z "${ALINA_LOCAL_140:-}" ] && [ ! -f "$HOME/.local/share/alina109i/workers140.json" ]; then
    echo "Accès absent. Configuration unique dans Termux."
    exec bash "$HOME/alina140a.sh" --cloudflare
fi
cat > chronos140.sh.part <<'MODELE140'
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
printf '%s\n' "Chargement de Qwen 2.5 3B Instruct (127.0.0.1:18770)." "Garde Termux ouvert. Ctrl+C pour arrêter le modèle."
options=()
aide="$(llama-server --help 2>&1)"
if [[ "$aide" == *"--cors-origins"* ]]; then options+=(--cors-origins localhost); fi
if [[ "$aide" == *"--cache-ram"* ]]; then options+=(--cache-ram 0); fi
if [[ "$aide" == *"--no-webui"* ]]; then options+=(--no-webui); fi
if [[ "$aide" == *"--log-verbosity"* ]]; then options+=(--log-verbosity 2); fi
exec llama-server -m "$rep/$fichier" --host 127.0.0.1 --port 18770 -c 2048 -b 64 -ub 32 -ngl 0 -t 2 -np 1 "${options[@]}"
MODELE140
mv chronos140.sh.part chronos140.sh
#!/usr/bin/env bash
# Alina 121h — relais local pour Termux et le modèle de Chronos 70
set -eu
umask 077
if ! command -v python3 >/dev/null || ! command -v curl >/dev/null; then
    pkg install -y python curl
fi
exec python3 -u - <<'PY'
import hmac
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
    if not isinstance(v,dict) or set(v)!=set(schema140()["required"]):
        raise ValueError()
    if type(v["saut"]) is not int or v["saut"] not in range(5) or len(v["idee"].strip())<3:
        raise ValueError()
    for k,p in schema140()["properties"].items():
        if k!="saut" and not re.fullmatch(p["pattern"],v[k]):
            raise ValueError()
    return json.dumps(v,separators=(",",":"))


class Refus140(ValueError):
    """Code local fermé. Aucune valeur du service dans les traces ou le bilan."""


def uniques(paires):
    obj = dict(paires)
    if len(obj) != len(paires):
        raise Refus140("enveloppe")
    return obj


def complet(obj):
    if obj.get("finish_reason") in ("length", "max_tokens"):
        raise Refus140("tronquee")
    if obj.get("finish_reason") in ("content_filter", "error"):
        raise Refus140("enveloppe")


def lire140(rep):
    # Plusieurs enveloppes REST. Une seule proposition complète est admissible.
    result = rep.get("result")
    if isinstance(result, dict):
        complet(result)
        if "response" in result and "choices" in result:
            raise Refus140("enveloppe")
        if "response" in result:
            result = result["response"]
        elif "choices" in result:
            choix = result["choices"]
            if not isinstance(choix, list) or len(choix) != 1 or not isinstance(choix[0], dict):
                raise Refus140("enveloppe")
            complet(choix[0])
            message = choix[0].get("message")
            if not isinstance(message, dict) or message.get("refusal"):
                raise Refus140("enveloppe")
            result = message.get("content")
    if isinstance(result, str):
        if len(result) > 4096:
            raise Refus140("enveloppe")
        texte = result.strip()
        if texte.startswith("["):
            raise Refus140("enveloppe")
        if texte.count("{") > texte.count("}"):
            raise Refus140("tronquee")
        if texte.count("{") == texte.count("}") == 1:
            texte = texte[texte.index("{"):texte.rindex("}")+1]
        try:
            result = json.loads(texte, object_pairs_hook=uniques)
        except (ValueError, RecursionError):
            raise Refus140("enveloppe") from None
    if not isinstance(result, dict) or not any(k in result for k in (*PISTES, "saut", "rythme")):
        raise Refus140("enveloppe")
    v = dict(result)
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
        raise Refus140("piste") from None


def demande140():
    # Chaque requête repart sans pose, sans exemple et sans réponse antérieure.
    pistes = list(PISTES)
    secrets.SystemRandom().shuffle(pistes)
    schema = schema140()
    schema["required"] = ["idee", "saut", "rythme", *pistes]
    schema["properties"] = {k:schema["properties"][k] for k in schema["required"]}
    schema["properties"]["saut"]["type"] = "integer"
    champs = ",".join('"'+k+'":"CURVE"' for k in pistes)
    consigne = (
        "Invent an original motion on a blank timeline for a dual blade fighter. "
        "Return only a single JSON object. Replace every placeholder in this template. "
        'Start with { and end with }. No comments or markdown.\n'
        '{"idee":"TITLE","saut":JUMP,"rythme":"BEATS",' + champs + '}\n'
        "TITLE: invent a unique English name of 3-20 ASCII letters and spaces. "
        "JUMP: one integer from 0 to 4, 0 grounded. BEATS: choose 2 to 6 digits from 1 to 8 for interval lengths. "
        "Each CURVE: invent a different string of 2 to 6 digits from 0 to 8. No separators. Neutral is 4. "
        "Each track spans the whole motion. G left, D right. orientation faces the target at 4, "
        "buste twists, tete turns, genou bends, pas steps, bras sweeps, haut raises, coude bends, lame tilts. "
        "Vary curves, holds and reversals. Do not repeat or mirror curves. Stagger the arms and coordinate footwork. "
        "Use exactly 17 top-level keys, no nesting. Quote all values except saut. Keep leading zeros.")
    return {"messages":[{"role":"user","content":consigne}],"stream":False,"temperature":.88,"max_tokens":640,
            "response_format":{"type":"json_schema","json_schema":schema}}


def quota140(rep):
    erreurs = rep.get("errors")
    return isinstance(erreurs, list) and any(
        isinstance(e, dict) and str(e.get("code")) == "3036" for e in erreurs)


def transmettre(job):
    # Pas de redirection, certificat vérifié. Le jeton passe seulement sur stdin.
    global mode_schema
    payload = demande140()
    if not mode_schema:
        payload.pop("response_format")
    statut, rep = envoyer140(job, payload)
    # Certains déploiements ne proposent pas le mode JSON. Uniquement sur
    # refus de requête, sans doubler une génération, un quota ou un délai.
    if mode_schema and statut in (400, 422) and not quota140(rep):
        mode_schema = False
        payload.pop("response_format")
        return envoyer140(job, payload)
    return statut, rep


mode_schema = True


def envoyer140(job, payload):
    endpoint = ("https://api.cloudflare.com/client/v4/accounts/"+cloud["compte"]+
                "/ai/run/@cf/qwen/qwen2.5-coder-32b-instruct")
    cfg = 'url = "' + endpoint + '"\nheader = "Authorization: Bearer ' + cloud["jeton"] + '"\n'
    cmd = ["curl","-q","--config","-","--proto","=https","--noproxy","*","--silent",
           "--connect-timeout","5","--max-time","35","--max-filesize","32768","--write-out","\n%{http_code}",
           "-H","Content-Type: application/json","--data-binary",json.dumps(payload)]
    with lock:
        if job in cancelled:
            return 0, {}
        process = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        running[job] = process
    body,_ = process.communicate(cfg.encode("ascii"))
    if process.returncode or len(body)>32772:
        return 0, {}
    rep,_,code = body.rpartition(b"\n")
    try:
        objet = json.loads(rep, object_pairs_hook=uniques)
    except (ValueError,RecursionError):
        objet = {}
    return int(code), objet if isinstance(objet,dict) else {}


def jour():
    return int(time.time()//86400)


def tenter140(job):
    global pause_cf
    if not cloud or not config.is_file():
        return None,"local"
    blocage = root / ("quota140-"+cloud["compte"]+".json")
    date = jour()
    try:
        if blocage.exists() and json.loads(blocage.read_bytes())==date:
            return None,"quota"
    except (OSError,ValueError,RecursionError):
        return None,"stockage"
    if time.monotonic()<pause_cf[0]:
        return None,pause_cf[1]
    raison = "enveloppe"
    try:
        statut,r = transmettre(job)
        if quota140(r):
            try:
                save(blocage,date)
            except OSError:
                pause_cf=(time.monotonic()+max(1,(date+1)*86400-time.time()),"stockage")
            return None,"quota"
        if statut==429:
            raison = "charge"
        elif statut in (401,403):
            raison = "acces"
        elif statut==200 and r.get("success") is True and not r.get("errors"):
            try:
                return lire140(r), ""
            except Refus140 as refus:
                raison = refus.args[0]
                trace("32B • geste refusé •", raison, "• secours 3B")
        elif statut!=200:
            raison = "reseau"
    except OSError:
        raison = "reseau"
    except (ValueError,KeyError,AttributeError,TypeError,RecursionError):
        pass
    pause_cf = (time.monotonic()+{"charge":60,"acces":900,"reseau":90}.get(raison,30),raison)
    return None,raison


def pistes_vierges(prompt):
    # L'ordre de rédaction change. Qwen choisit toutes les valeurs et la durée.
    # Aucune réponse antérieure n'entre dans ce contexte.
    schema = prompt["response_format"]["schema"]
    props = schema["properties"]
    debut = ["idee", "saut", "rythme"]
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
                demande = pistes_vierges(prompt)
            elif i:
                prompt["messages"] = prompt["messages"][:1] + [
                    {"role":"assistant", "content":result["essais"][-1]},
                    {"role":"user", "content":"Autre invention libre, différente. Pense aussi au second compagnon."}]
            texte, raison = tenter140(job) if distant else (None, "")
            with lock:
                if job in cancelled:
                    return
            if chaud():
                result["etat"] = "chaleur"
                break
            try:
                proposal = {"brut":texte} if texte is not None else infer(demande, (), job)
            except (ValueError, KeyError, TypeError, IndexError, RecursionError):
                if not ticket.get("pistes_vierges"):
                    raise
                # Une case vide signale un refus. Ne jamais transmettre un
                # extrait tronqué, ni priver les essais suivants de leur tour.
                proposal = {"brut":""}
                trace("Ahsoka • réponse", i+1, "illisible ou tronquée")

            if "brut" not in proposal:
                result["etat"] = proposal.get("etat", "annule")
                break
            if distant:
                origine = "Qwen 32B" if texte is not None else "Qwen 3B"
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
            ticket.update(origines=[], motifs=[])
            if p.get("diagnostic140a") is True:
                ticket["diagnostic140a"] = True
    save(path,ticket)
    running[job] = None
    threading.Thread(target=experiences,args=(path,ticket,prompt),daemon=True).start()
    trace("Ahsoka • trois créations indépendantes" if ticket.get("pistes_vierges")
          else "atelier • série confiée à Termux")
    return ticket


def dispatch(data):
    action = data["action"]
    if action == "test":
        return {"etat": "pret", "duo": 117, "version": "121h", "modele": modele_present()}
    job = data["id"]
    if not re.fullmatch("[a-f0-9]{32}", job):
        raise ValueError()
    path = drafts / (job + ".json")
    with lock:
        if action not in ("lire", "analyser", "annuler", "creer117"):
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
            if request.get("action") in ("test", "analyser", "lire", "annuler", "creer117"):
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


def modele_present():
    try:
        with socket.create_connection(("127.0.0.1", 18770), timeout=0.6):
            return True
    except OSError:
        return False


try:
    server = Serveur(("127.0.0.1", 18771), Relay)
except OSError as err:
    import errno
    if err.errno != errno.EADDRINUSE:
        raise SystemExit("Écoute locale impossible sur 18771. Vérifie les droits de Termux.")
    raise SystemExit("Relais déjà actif. Arrête l’ancien relais avec Ctrl+C puis relance bash ~/alina140a.sh.")
model = None
try:
    try:
        with socket.create_connection(("127.0.0.1", 18770), timeout=1):
            raise SystemExit("Port 18770 déjà utilisé. Arrête l’ancien modèle avec Ctrl+C avant de relancer bash ~/alina140a.sh.")
    except OSError:
        launcher = Path.home() / "chronos140.sh"
        if not launcher.is_file():
            raise SystemExit("Lance d’abord Chronos 70 ou installe ~/chronos140.sh.")
        model = subprocess.Popen(["bash", str(launcher)])
    if model is not None:
        print("Préparation du serveur local. Attends que Qwen 3B soit prêt avant de revenir au jeu.")
        while model.poll() is None:
            session = HTTPConnection("127.0.0.1", 18770, timeout=3)
            try:
                session.request("GET", "/health")
                rep = session.getresponse()
                if rep.status == 200 and json.loads(rep.read(8192)).get("status") == "ok":
                    break
            except (OSError, HTTPException, ValueError, AttributeError):
                pass
            finally:
                session.close()
            time.sleep(0.5)
        if model.poll() is not None:
            raise SystemExit("Arrêt du lancement 3B. Consulte le message précédent.")
    print("32B activé pour les gestes libres, en attente du premier résultat." if cloud else "Mode local 3B.")
    print("Alina 140a • Qwen 2.5 3B • Garde ton association Termux existante.")
    if os.isatty(1):
        print("Code privé uniquement pour une nouvelle association :", key.decode())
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
