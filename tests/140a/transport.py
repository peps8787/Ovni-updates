"""Double du seul transport de Workers AI. Les appels du 3B restent locaux."""
import json
import os
from pathlib import Path
import sys
import time

if "--config" not in sys.argv:
    assert sys.argv[-1] == "http://127.0.0.1:18770/v1/chat/completions"
    if os.environ.get("ISOLER_32B") == "1":
        demande = json.load(sys.stdin)
        assert len(demande["messages"]) == 1 and demande["max_tokens"] == 320
        print(json.dumps({"choices":[{"finish_reason":"length", "message":{"content":"{"}}]}))
        sys.exit(0)
    os.execv(os.environ["CURL_BANC"], ["curl", *sys.argv[1:]])

home = Path.home()
cfg = sys.stdin.read()
assert "/ai/run/@cf/qwen/qwen2.5-coder-32b-instruct" in cfg
assert "x"*40 in cfg and "b"*32 in cfg
payload = json.loads(sys.argv[sys.argv.index("--data-binary")+1])
assert len(payload["messages"]) == 1 and "blank timeline" in payload["messages"][0]["content"]
assert payload["response_format"]["type"] == "json_schema"
assert len(payload["response_format"]["json_schema"]["required"]) == 17
compteur = home / "appels"
n = int(compteur.read_text()) + 1 if compteur.exists() else 1
compteur.write_text(str(n))
if n == 1:
    time.sleep(2.5)
    print(json.dumps({"success": True, "result": json.loads((home / "premier.json").read_bytes())}))
    print("200", end="")
else:
    assert n == 2
    # Attendre le premier enregistrement par Godot, quelle que soit la
    # vitesse de la machine. Sinon le double peut finir les trois essais
    # entre deux lectures du ticket et empêcher le test de reprise à 1/3.
    if os.environ.get("BALISE_BANC"):
        limite = time.monotonic() + 60
        while not Path(os.environ["BALISE_BANC"]).exists() and time.monotonic() < limite:
            time.sleep(.1)
    time.sleep(1)
    print(json.dumps({"success": False, "errors": [{"code": 3036}]}))
    print("429", end="")
