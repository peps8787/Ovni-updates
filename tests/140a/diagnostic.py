"""Contrat du 32B, raisons anonymes et compatibilité avec la 140. Aucun accès réseau."""
from copy import deepcopy
import json
import os
from pathlib import Path
import tempfile
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]


def charger():
    code = (ROOT / "docs/alina140a.sh").read_text().split("exec python3 -u - <<'PY'\n")[1]
    env = {}
    exec(code.split("\ntry:\n    server = Serveur")[0], env)
    return env


def verifier():
    e = charger()
    compte = "b" * 32
    e["save"](e["config"], {"compte": compte, "jeton": "x"*40})
    e["cloud"] = e["configuration"]()
    e["chaud"] = lambda: False
    traces = []
    e["trace"] = lambda *args: traces.append(args)
    v = dict.fromkeys(e["PISTES"], "048")
    v.update(idee="Vent libre", saut=1, rythme="123")
    ok = {"success": True, "result": {"response": v}}
    schema = e["schema140"]()
    demande = e["demande140"]()
    distant = demande["response_format"]["json_schema"]
    assert demande["stream"] is False and demande["response_format"]["type"] == "json_schema"
    assert len(distant["required"]) == 17 and set(distant["required"]) == set(schema["required"])
    assert distant["additionalProperties"] is False
    assert len(demande["messages"]) == 1 and demande["messages"][0]["content"].count("CURVE") == 15
    assert "Vent libre" not in str(demande)
    print("DEMANDE_OK • contexte vierge, 17 champs requis")

    # Un service sans prise en charge du schéma passe au JSON libre pour cette session.
    transport = e["envoyer140"]
    envois = []
    def envoyer(job, payload):
        envois.append(deepcopy(payload))
        return (400, {}) if len(envois) == 1 else (200, ok)
    e["envoyer140"] = envoyer
    for _ in range(2):
        assert json.loads(e["tenter140"]("test")[0]) == v
    assert ["response_format" in x for x in envois] == [True, False, False]
    assert envois[0]["messages"] == envois[1]["messages"]
    e.update(envoyer140=transport, mode_schema=True)

    def reponse(body, statut=200):
        e["pause_cf"] = (0, "")
        with patch("subprocess.Popen") as popen:
            process = popen.return_value
            process.returncode = 0
            process.communicate.return_value = (body + b"\n" + str(statut).encode(), None)
            resultat = e["tenter140"]("test")
            assert popen.call_count == 1
            return resultat

    for r, motif in [
        ({"response": "SENTINELLE"}, "enveloppe"),
        ({"response": "[" + json.dumps(v) + "]"}, "enveloppe"),
        ({"response": v, "choices": []}, "enveloppe"),
        ({"choices": [None]}, "enveloppe"),
        ({"response": '{"idee":"SENTINELLE"'}, "tronquee"),
        ({"response": v, "finish_reason": "length"}, "tronquee"),
        ({"choices": [{"message": {"content": v}, "finish_reason": "length"}]}, "tronquee"),
        (dict(v, saut=False), "piste"),
        (dict(v, hautD="0998"), "piste"),
        (dict(v, idee="SENTINELLE", rythme="10"), "piste"),
        ({k: x for k,x in v.items() if k != "genouG"}, "piste"),
    ]:
        body = json.dumps({"success": True, "result": r}).encode()
        assert reponse(body) == (None, motif)
    # Les doublons sont aussi refusés dans le JSON du transport, avant la conversion en dictionnaire.
    assert reponse(json.dumps(ok).replace('"saut":', '"saut":0,"saut":').encode()) == (None,"enveloppe")
    assert all(x not in str(traces) for x in ("SENTINELLE", compte, "x"*40))
    print("REFUS_OK • enveloppe, troncature, piste, doublons, aucun corps journalisé")

    assert reponse(b'{"errors":[{"code":"3036"}]}', 400) == (None, "quota")
    assert e["mode_schema"] and e["tenter140"]("test") == (None, "quota")
    print("COMPAT_OK • schéma refusé, quota sans double appel")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as dossier, patch.dict(os.environ, HOME=dossier, ALINA_LOCAL_140=""):
        verifier()
