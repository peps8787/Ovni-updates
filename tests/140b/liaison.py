"""Tester le client Godot et le relais réel, moteurs simulés sur boucle locale."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import time
from unittest.mock import patch
from relais import charger

with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
    e = charger()
    server = e["Serveur"](("127.0.0.1",0), e["Relay"])
    appels = []
    def distant(job, payload):
        appels.append("32")
        with e["lock"]:
            e["activite"][job] = ("32B","",time.monotonic())
        time.sleep(.65)
        if len(appels)==1:
            v=dict.fromkeys(e["PISTES"],"048")
            v.update(idee="Vent libre", saut=1, rythme="123")
            return 200, dict(success=True,result=dict(response=v))
        return 429,dict(errors=[dict(code=3036)])
    def local(prompt, targets, job):
        appels.append("3")
        time.sleep(.5)
        return dict(etat="delai") if len(appels)==3 else dict(brut="local")
    e.update(envoyer140=distant,infer=local)
    threading.Thread(target=server.serve_forever,daemon=True).start()
    try:
        env=dict(os.environ, TEST_DUO="1", CLE_BANC=str(e["key_path"]),
                 URL_BANC=f"http://127.0.0.1:{server.server_port}/alina109i",
                 XDG_CACHE_HOME=home+"/cache", XDG_CONFIG_HOME=home+"/config",
                 XDG_DATA_HOME=home+"/local")
        proc=subprocess.run(["godot","--headless","--max-fps","60","-s",str(Path(__file__).with_name("Liaison.gd").resolve())],
                            cwd=sys.argv[1],env=env,timeout=22,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        assert e["key"] not in proc.stdout
        print(proc.stdout.decode())
        assert not proc.returncode and b"ERROR:" not in proc.stdout and b"ARRET_OK" in proc.stdout
        tickets=[json.loads(p.read_bytes()) for p in e["drafts"].glob("*.json")]
        assert sorted(t["etat"] for t in tickets)==["annule","termine"]
        assert appels==["32","32","3","3"]
    finally:
        server.shutdown()
        server.server_close()
