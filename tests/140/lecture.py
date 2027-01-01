"""Tester le vrai relais 140a sans connexion, clé ni profil de joueur."""
import json
import os
from pathlib import Path
import tempfile
import relais

relais.SCRIPT = relais.SCRIPT.with_name("alina140a.sh")
with tempfile.TemporaryDirectory() as home:
    os.environ["HOME"] = home
    src = relais.SCRIPT.read_text().split("exec python3 -u - <<'PY'\n")[1]
    env = {}
    exec(src.split("\ntry:\n    server = Serveur")[0], env)
    lire = env["lire140"]
    v = dict.fromkeys(env["PISTES"], "048")
    v.update(idee="Vent libre", saut=1, rythme="123")
    texte = json.dumps(v)
    for rep in [texte, v, {"response": v}, {"response": "Voici le geste\n"+texte},
                {"response": "```JSON\n"+texte+"\n```"},
                {"choices":[{"message":{"content":texte}}]},
                {"response":dict(v, saut="1", brasG=[0,4,8], rythme=123)}]:
        assert json.loads(lire({"result":rep})) == v
    for mauvais in [texte[:-1], texte+texte, '{"saut":2,'+texte[1:], dict(v,saut=True),
                    dict(v,brasG=[1,10]), dict(v,rythme="10"), dict(v,extra=2), {}]:
        try:
            lire({"result":{"response":mauvais}})
        except (ValueError,TypeError,KeyError):
            continue
        raise AssertionError("Une réponse invalide a été admise")
    print("LECTURE_OK • 7 formats, 8 refus")
relais.exercice()
