"""Contrôler ce que reçoit le modèle, sans utiliser de clé ni de port réseau."""
import copy
from pathlib import Path
import tempfile
import threading
import secrets

script = Path(__file__).resolve().parents[2] / "docs/alina139.sh"
source = script.read_text().split("exec python3 -u - <<'PY'\n", 1)[1].rsplit("\nPY",1)[0]
compile(source, script.name, "exec")


def serie(libre, coupe=False):
    appels = []
    etats = []
    def simuler(question, _, identifiant):
        appels.append(copy.deepcopy(question))
        if coupe and len(appels) == 2:
            raise ValueError("réponse tronquée")
        return {"brut":"SECRET-ESSAI-" + str(len(appels))}
    with tempfile.TemporaryDirectory() as dossier:
        params = dict(infer=simuler, save=lambda p, v: etats.append(copy.deepcopy(v)),
                      lock=threading.Lock(), running={}, cancelled=set(), trace=lambda *a: None,
                      chaud=lambda:False, secrets=secrets, threading=threading,
                      encoded=lambda x:str(x).encode())
        exec(source[source.index("def pistes_vierges"):source.index("def dispatch")], params)
        props = {k:{"type":"string"} for k in ("idee","saut","rythme","brasG","brasD","genouG","genouD")}
        schema = dict(properties=props,required=list(props))
        demande = dict(pistes_vierges=libre, model="local", stream=False, max_tokens=230,
                       messages=[{"role":"user","content":"vierge"}],
                       response_format=dict(type="json_object",schema=schema))
        fin = threading.Event()
        calcul = params["experiences"]
        def suivre(*args):
            try:
                calcul(*args)
            finally:
                fin.set()
        params["experiences"] = suivre
        ticket = params["commencer"](Path(dossier)/"test", "test", {"requete":demande})
        assert fin.wait(3)
    assert etats[-1]["etat"] == "termine" and len(appels) == 3
    assert len(etats[-1]["essais"]) == 3 and not params["running"]
    if coupe:
        assert etats[-1]["essais"] == ["SECRET-ESSAI-1", "", "SECRET-ESSAI-3"]
    assert bool(ticket.get("pistes_vierges")) == libre
    for i, appel in enumerate(appels):
        assert appel["max_tokens"] == (320 if libre else 230)
        contenu = appel["messages"]
        if libre or not i:
            assert contenu == [{"role":"user","content":"vierge"}]
            assert "SECRET-ESSAI" not in str(appel)
        else:
            assert contenu[1] == {"role":"assistant","content":f"SECRET-ESSAI-{i}"}
        valeur = appel["response_format"]["schema"]
        assert valeur["properties"] == props and set(valeur["required"]) == set(props)
    print("RELAIS_OK", "3 contextes vierges" if libre else "autres ateliers inchangés")


if __name__ == "__main__":
    serie(True)
    serie(False)
    serie(True, coupe=True)
    print("TRONCATURE_OK • troisième essai traité après une réponse tronquée")
