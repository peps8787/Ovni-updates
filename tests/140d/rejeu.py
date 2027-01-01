"""Lecture du texte Android intact et simulation du transport, sans compte."""
import json
import os
import tempfile
from unittest.mock import patch

from diagnostic import TEXTE, charger, miroir
from chat import chat, refuser, transport, ESSAI_2, ORDRE, ATTENDU

# Attendu écrit indépendamment du lecteur, dans l'ordre des lettres D à Q.
COURBES = ("24684", "75312", "18642", "58371", "84268", "31758", "62486",
           "87531", "48264", "13578", "68426", "37158", "86428", "51738")


def attendu(ordre):
    return dict(zip(ordre, COURBES), idee="DUALSPINBLADETWIST", saut=2, rythme="35746")


def lecture(e):
    lire = e["lire140"]
    seul = {"result": {"response": TEXTE}}
    temoin = TEXTE.replace("9", "8")
    for ordre in (e["PISTES"], ORDRE, e["PISTES"][::-1]):
        for rep in [miroir(), seul, chat(TEXTE), miroir(temoin), chat(temoin)]:
            assert json.loads(lire(rep, ordre)) == attendu(ordre)
    assert json.loads(lire(miroir(ESSAI_2), ORDRE)) == ATTENDU
    double = "\n".join("".join(c*2 for c in ligne) for ligne in TEXTE.splitlines())
    assert json.loads(lire(miroir(double))) == attendu(e["PISTES"])
    for brut in [TEXTE, double]:
        x = brut.replace("24684", "00999").replace("2244668844", "0000999999")
        assert json.loads(lire(miroir(x)))["orientation"] == "00888"
    assert "8 and 9" in e["demande140"](ORDRE)["messages"][0]["content"]
    print("ANDROID_OK • 17 lignes intactes, un objet, 6 courbes converties, 8 intactes, saut 2, rythme 35746")
    print("ORDRE_OK • trois permutations, repères simples et doublés, zéros et répétitions conservés")

    for autre in [TEXTE.replace("59371", "58371"), TEXTE+" ", "", None, 1, [TEXTE]]:
        rep = miroir()
        rep["result"]["response"] = autre
        assert refuser(e, rep) == "enveloppe"
    for position in range(4):
        for faute in [dict(refusal="non"), dict(tool_calls=[{}]), dict(function_call={"name":"x"}),
                      dict(role="user"), dict(finish_reason="length"), dict(finish_reason="content_filter"),
                      dict(text=TEXTE), dict(errors=[{}])]:
            rep = miroir()
            r = rep["result"]
            choix = r["choices"][0]
            (rep, r, choix, choix["message"])[position].update(faute)
            refuser(e, rep)
    for choix in ([], [{}], [dict(text=TEXTE)], [dict(message=dict(content=[TEXTE]))],
                  miroir()["result"]["choices"] * 2):
        rep = miroir()
        rep["result"]["choices"] = choix
        refuser(e, rep)
    for brut in [TEXTE.replace("DUAL", "DU9L"), TEXTE.replace("B 2", "B 9"),
                 TEXTE.replace("35746", "35946"), TEXTE.replace("G ", "I "),
                 TEXTE.replace("24684", "0000099"), double.replace("559933", "558933"),
                 TEXTE.split("\nQ")[0], TEXTE+"\nQ 51739"]:
        refuser(e, miroir(brut))
    for invalide in ["049", [0, 4, 9], 149]:
        natif = dict(attendu(ORDRE), orientation=invalide)
        refuser(e, {"result": {"response": natif}})
        refuser(e, miroir(json.dumps(natif)))
    natif = json.dumps(attendu(ORDRE))
    refuser(e, miroir('{"saut":2,'+natif[1:]))
    print("REFUS_OK • conflit brut 8/9, choix multiples, contenu supplémentaire, fin, rôle, refus, outil, paire et JSON invalides")


def serie(e):
    # Simuler seulement la sortie du processus curl, y compris le statut HTTP.
    q = dict(model="local", stream=False, max_tokens=230, pistes_vierges=True,
             messages=[dict(role="user",content="SENTINELLE")],
             response_format=dict(type="json_object",schema=e["schema140"]()))
    ticket = dict(id="e"*32, etat="analyse", origines=[], motifs=[], pistes_vierges=True,
                  diagnostic140a=True, suivi140b=True)
    fichier = e["drafts"] / (ticket["id"]+".json")
    def local(*args):
        raise AssertionError("secours indu")
    with patch("subprocess.Popen") as popen, patch.dict(e, infer=local):
        p = popen.return_value
        p.returncode = 0
        p.communicate.return_value = (json.dumps(miroir()).encode()+b"\n200", None)
        e["experiences"](fichier, ticket, q)
        fin = json.loads(fichier.read_bytes())
        assert fin["etat"] == "termine" and fin["origines"] == ["Qwen 32B"]*3
        assert fin["motifs"] == [""]*3 and len(fin["essais"]) == popen.call_count == 3
        for appel, texte in zip(popen.call_args_list, fin["essais"]):
            consigne = json.loads(appel.args[0][-1])["messages"][0]["content"]
            assert "SENTINELLE" not in consigne and "DUAL" not in consigne
            ordre = [s.split()[1] for s in consigne.splitlines()[-2].rstrip(".").split(", ")]
            assert sorted(ordre) == sorted(ORDRE)
            assert json.loads(texte) == attendu(ordre)
        p.communicate.return_value = (b'{"success":true,"success":true,"result":'+
                                      json.dumps(miroir()["result"]).encode()+b'}\n200', None)
        assert e["tenter140"]("doublon") == (None,"enveloppe")
        e["running"].pop("doublon")
        e["activite"].pop("doublon")
    print("TRANSPORT_OK • trois HTTP 200 simulés, trois essais 32B, aucun calcul local, clé répétée rejetée")

    conflit = miroir()
    conflit["result"]["response"] = TEXTE.replace("59371", "58371")
    for statut, rep, motif in [(200, conflit, "enveloppe"), (403, {}, "acces"),
                              (200, miroir(fin="length"), "tronquee"),
                              (200, miroir(TEXTE.replace("B 2", "B 9")), "piste"),
                              (429, {"errors": [{"code": 3040}]}, "charge")]:
        appels = []
        def distant(job, payload):
            appels.append("32B")
            return statut, rep
        def secours(prompt, targets, job):
            assert prompt["messages"] == q["messages"] and prompt["max_tokens"] == 320
            appels.append("3B")
            return {"brut":"local"}
        with patch.dict(e, envoyer140=distant, infer=secours, pause_cf=(0,"")):
            e["experiences"](fichier, ticket, q)
        fin = json.loads(fichier.read_bytes())
        assert fin["etat"] == "termine" and fin["origines"] == ["Qwen 3B"]*3
        assert fin["motifs"] == [motif]*3 and appels == ["32B","3B","3B","3B"]
        # La chaleur apparaît pendant le premier appel. Aucun modèle ne doit reprendre.
        appels.clear()
        with patch.dict(e, envoyer140=distant, infer=secours, pause_cf=(0,""), chaud=lambda:bool(appels)):
            e["experiences"](fichier, ticket, q)
        fin = json.loads(fichier.read_bytes())
        assert fin["etat"] == "chaleur" and not fin["essais"] and appels == ["32B"]
    print("REPLI_OK • conflit, accès, troncature, saut, surcharge, pause thermique avant le secours")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
        e = charger("140d")
        traces = []
        e["trace"] = lambda *args: traces.append(args)
        lecture(e)
        serie(e)
        transport(e)
        assert not any(v in str(traces) for v in ("SENTINELLE", "DUAL", e["key"].decode(), "b"*32, "x"*40))
