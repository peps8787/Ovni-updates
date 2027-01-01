"""Rejeu hors ligne des textes du Playground. Enveloppes HTTP synthétiques."""
import json
import os
from pathlib import Path
import sys
import tempfile
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tests/140b"))
import relais as banc

ORDRE = ("brasD", "genouG", "coudeD", "orientation", "hautG", "pas", "brasG",
         "hautD", "tete", "lameG", "buste", "genouD", "coudeG", "lameD")
ESSAI_1 = """AA S S W W I I R R L L
BB 22
CC 33 44 55 66
DD 44556677
EE 88776655
FF 44332211
GG 11223344
HH 55667788
II 44332211
JJ 88776655
KK 11223344
LL 55667788
MM 44332211
NN 88776655
OO 11223344
PP 55667788
QQ 44332211"""
ESSAI_2 = """AA Z Z Y Y P P X X
BB 22
CC 3355774422
DD 5544772233
EE 2288554466
FF 7733662211
GG 4466883355
HH 1155886633
II 8822336644
JJ 3344775522
KK 6622448811
LL 4477115533
MM 5533886622
NN 2266334477
OO 8855223366
PP 3377442255
QQ 6644881133"""
ATTENDU = dict(idee="ZYPX", saut=2, rythme="35742", brasD="54723", genouG="28546",
               coudeD="73621", orientation="46835", hautG="15863", pas="82364",
               brasG="34752", hautD="62481", tete="47153", lameG="53862",
               buste="26347", genouD="85236", coudeG="37425", lameD="64813")


def charger(version="140c"):
    with patch.object(banc, "SCRIPT", ROOT / f"docs/alina{version}.sh"):
        return banc.charger()


def chat(texte, fin="stop", **options):
    message = dict(role="assistant", content=texte, **options)
    return dict(success=True, result=dict(choices=[dict(message=message, finish_reason=fin)]))


def refuser(e, rep):
    try:
        e["lire140"](rep)
    except e["Refus140"] as refus:
        return refus.args[0]
    raise AssertionError("réponse indue")


def lecture(e):
    ancien = charger("140b")
    for brut in [ESSAI_1, ESSAI_2]:
        assert refuser(ancien, chat(brut)) == "enveloppe"
        assert ancien["forme140"](chat(brut)) == "chat"
    lire = e["lire140"]
    v = json.loads(lire(chat(ESSAI_1)))
    assert (v["idee"], v["saut"], v["rythme"], v["orientation"]) == ("SWIRL", 2, "3456", "4567")
    texte = json.dumps(ATTENDU)
    blocs = [dict(type="text", text=ESSAI_2[:32]), dict(type="output_text", text=ESSAI_2[32:])]
    for rep in [chat(ESSAI_2), chat(blocs), chat("~~~text\n"+ESSAI_2+"\n~~~"), chat(None, parsed=ATTENDU),
                chat(ESSAI_2.replace("\n","\r\n\r\n")), chat(json.dumps(texte)),
                {"result":{"response":texte}}, {"result":{"response":ATTENDU}},
                {"result":{"choices":[{"text":ESSAI_2}]}},
                {"result":{"choices":[{"delta":{"content":ESSAI_2},"finish_reason":"stop"}]}},
                {"result":{"response":dict(ATTENDU,saut="2",orientation=[4,6,8,3,5],rythme=35742)}}]:
        assert json.loads(lire(rep, ORDRE)) == ATTENDU
    simple = "A M O O N\nB 0\nC 1122\n" + "\n".join(f"{k} 00442" for k in e["LETTRES"][3:])
    v = json.loads(lire(chat(simple)))
    assert (v["idee"],v["rythme"],v["orientation"]) == ("MOON","1122","00442")
    for brut in [ESSAI_2[:-1], ESSAI_2.replace("3355","3155"), ESSAI_2.replace("GG ","G "),
                 ESSAI_2.replace("QQ ","PP "), ESSAI_2.replace("BB 22","BB 55"), ESSAI_2+"\n"+ESSAI_2,
                 ESSAI_2.replace("3355","0055"), ESSAI_2.replace("5544","9944"), simple.replace("A M","AA M"),
                 texte[:-1], texte+texte, '{"saut":2,'+texte[1:], [ATTENDU], dict(ATTENDU,saut=True),
                 dict(ATTENDU,brasG=[1,10]), dict(ATTENDU,rythme="10"), dict(ATTENDU,extra=2), "",
                 [{"type":"refusal","text":texte}], "SENTINELLE"]:
        refuser(e,chat(brut))
    for rep in [chat(texte,"length"), chat(texte,"content_filter"), chat(texte,refusal="stop"),
                chat(texte,tool_calls=[{}]), chat(texte,parsed=ATTENDU), dict(chat(texte),success=False),
                {"result":{"response":texte, "choices":[]}}, {"result":{"choices":[{"text":texte}]*2}},
                {"result":{"choices":[{"delta":{"content":texte}}]}}]:
        refuser(e,rep)
    print("LECTURE_OK • 2 refus chat en 140b, 2 décodages en 140c, répétitions simples préservées")


def transport(e):
    bon = 200, chat(ESSAI_2)
    direct = 200, dict(bon[1]["result"], object="chat.completion")
    mauvais = 200, chat("SENTINELLE")
    quota = 429, dict(errors=[dict(code=3036)])
    vrai = e["envoyer140"]
    def serie(reponses, motif, stop=False, chaud=False):
        appels = []
        def envoyer(job, demande):
            assert "SENTINELLE" not in str(demande) and "response_format" not in demande
            assert not demande["stream"]
            appels.append(demande)
            if stop:
                e["cancelled"].add(job)
            return reponses[len(appels)-1]
        e.update(envoyer140=envoyer, mode_simple=False, reprise_utilisee=False,
                 pause_cf=(0,""), chaud=lambda:chaud)
        e["cancelled"].clear()
        with patch.object(e["secrets"].SystemRandom, "shuffle", lambda _,x:x.__setitem__(slice(None), ORDRE)):
            valeur, cause = e["tenter140"]("test")
        assert cause == motif and (not valeur if motif else json.loads(valeur)==ATTENDU), cause
        assert len(appels) == len(reponses)
        consigne = appels[0]["messages"][0]["content"]
        assert "D brasD, E genouG" in consigne and "Q lameD." in consigne
        if len(appels)==2:
            assert appels[1]["prompt"] == consigne and "messages" not in appels[1]
            assert e["mode_simple"] == (not motif)
        return appels
    for cas in [[bon], [direct], [mauvais,bon], [(422,{}),bon], [(200,chat(None)),bon]]:
        serie(cas,"")
    suite = [mauvais,mauvais]
    appels = serie(suite,"enveloppe")
    suite.append(mauvais)
    e.update(pause_cf=(0,""))
    assert e["tenter140"]("test")== (None,"enveloppe") and len(appels)==3
    for rep,motif in [(chat(ESSAI_2,"length"),"tronquee"),(chat("",refusal="stop"),"enveloppe"),
                      (chat(ESSAI_2,tool_calls=[{}]),"enveloppe"),(dict(chat(ESSAI_2),success=False),"enveloppe")]:
        serie([(200,rep)],motif)
    serie([mauvais],"enveloppe",stop=True)
    serie([mauvais],"enveloppe",chaud=True)
    serie([(403,{})],"acces")
    serie([(0,{})],"reseau")
    serie([(400,dict(errors=[dict(code=3040)]))],"charge")
    appels = serie([quota],"quota")
    assert e["tenter140"]("test")== (None,"quota") and len(appels)==1
    e.update(jour=lambda:101,envoyer140=vrai)
    with patch("subprocess.Popen") as popen:
        p = popen.return_value
        p.returncode=0
        p.communicate.return_value=(json.dumps(bon[1]).encode()+b"\n200",None)
        assert json.loads(e["tenter140"]("test")[0])["idee"] == "ZYPX"
        args = popen.call_args.args[0]
        assert "x"*40 not in str(args) and "b"*32 not in str(args)
        assert b"@cf/qwen/qwen2.5-coder-32b-instruct" in p.communicate.call_args.args[0]
        e["running"].pop("test")
        e["activite"].pop("test")
    print("DISTANT_OK • chat, prompt unique, STOP, chaleur, refus, quota UTC, clé hors arguments")
    q = dict(model="local", stream=False, max_tokens=230, pistes_vierges=True,
             cloudflare140=True, diagnostic140a=True, suivi140b=True,
             messages=[dict(role="user",content="SENTINELLE")],
             response_format=dict(type="json_object",schema=e["schema140"]()))
    serie_distante(e,q)
    banc.exercice_http(e,q,bon,quota)


def serie_distante(e,q):
    # La permutation de chaque consigne doit rester associée à sa réponse.
    # Le premier chat illisible ne doit ni lancer le 3B ni consommer un essai.
    def local(*args):
        raise AssertionError("secours indu")
    envois = []
    def distant(job,payload):
        assert "SENTINELLE" not in str(payload)
        envois.append(payload)
        if len(envois)==1:
            return 200, chat("SENTINELLE")
        return 200, chat(ESSAI_2)
    ticket = dict(id="d"*32, etat="analyse", origines=[], motifs=[], pistes_vierges=True,
                  diagnostic140a=True, suivi140b=True)
    fichier = e["drafts"] / (ticket["id"]+".json")
    with patch.dict(e, envoyer140=distant, infer=local):
        e["experiences"](fichier,ticket,q)
    fin = json.loads(fichier.read_bytes())
    assert fin["etat"]=="termine" and fin["origines"]==["Qwen 32B"]*3 and fin["motifs"]==[""]*3
    assert len(envois)==4 and len(fin["essais"])==3
    assert envois[0]["messages"][0]["content"]==envois[1]["prompt"]
    for demande, brut in zip(envois[1:],fin["essais"]):
        ordre = [p.split()[1] for p in demande["prompt"].splitlines()[-2].rstrip(".").split(", ")]
        assert sorted(ordre)==sorted(ORDRE)
        v = json.loads(brut)
        assert [v[k] for k in ordre]==[ATTENDU[k] for k in ORDRE]
    print("SERIE_DISTANTE_OK • reprise du chat, trois réponses 32B bien attribuées, aucun appel local")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
        e = charger()
        traces = []
        e["trace"] = lambda *args: traces.append(args)
        lecture(e)
        transport(e)
        assert not any(v in str(traces) for v in ("SENTINELLE","ZYPX",e["key"].decode(),"b"*32,"x"*40))
