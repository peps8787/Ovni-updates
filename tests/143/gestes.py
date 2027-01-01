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
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"140d"))
from diagnostic import charger, miroir, TEXTE
from rejeu import attendu

with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
    e = charger("143")
    # Fixer la permutation du banc, inconnue pour le téléphone.
    class OrdreFixe:
        def shuffle(self, valeurs):
            if set(valeurs) == set(e["PISTES"]):
                valeurs[:] = e["PISTES"]
    e["secrets"].SystemRandom = OrdreFixe
    server = e["Serveur"](("127.0.0.1",0), e["Relay"])
    appels = []
    # Garder les deux moteurs observables même sur un hôte lent. Les
    # réponses partent dès que Godot a demandé le statut correspondant.
    vu = {m:threading.Event() for m in ("120B","3B")}
    dispatch = e["dispatch"]
    def observer(data):
        rep = dispatch(data)
        if "en_cours" in rep:
            vu[rep["en_cours"]["moteur"]].set()
        return rep
    e["dispatch"] = observer
    def distant(job, payload):
        assert payload["_120"]
        appels.append("120")
        with e["lock"]:
            e["activite"][job] = ("120B","",time.monotonic())
        if len(appels)==1:
            assert "messages" in payload
            assert vu["120B"].wait(12)
            assert "R: Choose" in payload["messages"][0]["content"]
            return 200, miroir(TEXTE.rstrip()+"\nR 12.75")
        return 429,dict(errors=[dict(code=3036)])
    def local(prompt, targets, job):
        appels.append("3")
        assert "duree" in prompt["response_format"]["schema"]["required"]
        assert vu["3B"].wait(12)
        return dict(etat="delai") if len(appels)==3 else dict(brut=json.dumps(attendu(e["PISTES"])))
    e.update(envoyer140=distant,infer=local)
    threading.Thread(target=server.serve_forever,daemon=True).start()
    try:
        env=dict(os.environ, TEST_DUO="1", CLE_BANC=str(e["key_path"]),
                 URL_BANC=f"http://127.0.0.1:{server.server_port}/alina109i",
                 XDG_CACHE_HOME=home+"/cache", XDG_CONFIG_HOME=home+"/config",
                 XDG_DATA_HOME=home+"/local")
        proc=subprocess.run(["godot","--headless","--max-fps","60","--quit-after","1100","-s",str(Path(__file__).resolve().with_name("Liaison.gd"))],
                            cwd=sys.argv[1],env=env,timeout=55,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        assert e["key"] not in proc.stdout
        print(proc.stdout.decode())
        assert b"CLIENT_OK" in proc.stdout and b"SECOURS_OK" in proc.stdout
        assert not proc.returncode and b"ERROR:" not in proc.stdout and b"ARRET_OK" in proc.stdout
        tickets=[json.loads(p.read_bytes()) for p in e["drafts"].glob("*.json")]
        assert sorted(t["etat"] for t in tickets)==["annule","termine"]
        fin, = [t for t in tickets if t["etat"]=="termine"]
        assert json.loads(fin["essais"][0]) == dict(attendu(e["PISTES"]),duree=12.75)
        assert fin["origines"] == ["GPT-OSS 120B", "Qwen 3B", "Qwen 3B"]
        assert fin["motifs"] == ["", "delai3b", "quota"]
        assert appels==["120","120","3","3"]
    finally:
        server.shutdown()
        server.server_close()
