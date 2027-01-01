"""Double du seul transport de Workers AI. Les appels du 3B restent locaux."""
import json
import os
from pathlib import Path
import sys
import time

if "--config" not in sys.argv:
    assert sys.argv[-1] == "http://127.0.0.1:18770/v1/chat/completions"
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
    time.sleep(4)
    print(json.dumps({"success": False, "errors": [{"code": 3036}]}))
    print("429", end="")
