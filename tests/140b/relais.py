"""Relais réel, profils jetables et sorties synthétiques. Aucun accès Cloudflare."""
from copy import deepcopy
from http.client import HTTPConnection
from pathlib import Path
import hmac
import json
import os
import tempfile
import threading
import time
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[2] / "docs/alina140b.sh"


def charger():
    code = SCRIPT.read_text().split("exec python3 -u - <<'PY'\n")[1]
    e = {}
    exec(code.split("\ntry:\n    server = Serveur")[0], e)
    e["save"](e["config"], {"compte":"b"*32, "jeton":"x"*40})
    e.update(cloud=e["configuration"](), chaud=lambda:False, jour=lambda:100)
    return e


def test(e):
    v = dict.fromkeys(e["PISTES"], "048")
    v.update(idee="Vent libre", saut=1, rythme="123")
    texte = json.dumps(v)
    lire = e["lire140"]
    for r in [v, texte, {"response":v}, {"response": "Voici\n"+texte},
              {"response":'~~~json\n'+texte+'\n~~~'}, {"choices":[{"message":{"content":texte}}]},
              {"response":dict(v, saut="1", brasG=[0,4,8], rythme=123)},
              {"response":json.dumps(texte)}, {"response":{"message":{"content":texte}}},
              {"response": [{"type":"text", "text":texte}]}, {"choices":[{"text":texte}]}]:
        assert json.loads(lire({"result":r})) == v
    for r in [texte[:-1], texte+texte, '{"saut":2,'+texte[1:], dict(v,saut=True),
              dict(v,brasG=[1,10]), dict(v,rythme="10"), dict(v,extra=2), {},
              {"response":texte, "choices":[]}, {"response":v, "finish_reason":"length"},
              {"response":v, "refusal":"stop"}, {"response":[v]}, {"response":"["+texte+"]"},
              {"choices":[{"text":texte},{"text":texte}]}, {"choices":[{"message":{"content":texte,"refusal":"stop"}}]}]:
        try:
            lire({"result":r})
        except e["Refus140"]:
            continue
        raise AssertionError("réponse indue")
    print("LECTURE_OK • 11 formats, 15 refus")
    prompt = e["demande140"]()
    schema = prompt["response_format"]["json_schema"]
    assert prompt["stream"] is False and "messages" not in prompt
    assert len(schema["required"]) == 17 and all(k in prompt["prompt"] for k in schema["required"])
    assert "Vent libre" not in str(prompt) and "CURVE" not in str(prompt)
    q = dict(model="local", stream=False, max_tokens=230, pistes_vierges=True,
             cloudflare140=True, diagnostic140a=True, suivi140b=True,
             messages=[dict(role="user",content="SENTINELLE")],
             response_format=dict(type="json_object", schema=e["schema140"]()))
    bon = 200, dict(success=True, result=dict(response=texte))
    mauvais = 200, dict(success=True, result=dict(response="SENTINELLE"))
    quota = 429, dict(errors=[dict(code=3036)])
    transport = e["envoyer140"]
    for reponses, motif in [([mauvais,bon],""), ([(422,{}),bon],""), ([mauvais,mauvais],"enveloppe"),
                             ([(403,{})],"acces"), ([(429,dict(errors=[dict(code=3040)]))],"charge"),
                             ([(0,{})],"reseau"), ([quota],"quota")]:
        envois = []
        def envoyer(job, demande):
            assert "SENTINELLE" not in str(demande)
            envois.append(deepcopy(demande))
            return reponses[len(envois)-1]
        e.update(envoyer140=envoyer, mode_schema=True, pause_cf=(0,""))
        valeur, cause = e["tenter140"]("test")
        assert cause == motif and (not valeur if motif else json.loads(valeur)==v)
        assert len(envois) == len(reponses)
        if len(envois)==2:
            assert "response_format" in envois[0] and "response_format" not in envois[1]
    assert e["tenter140"]("test")== (None,"quota") and len(envois)==1
    e.update(jour=lambda:101,envoyer140=transport)
    print("DISTANT_OK • repli unique, refus, quota UTC et charge")
    # Vérifier le contrat réel de curl et la réception du flux local lent.
    def flux(fin):
        contenu = [dict(choices=[dict(delta=dict(content=m))]) for m in (texte[:20], texte[20:])]
        contenu.append(dict(choices=[dict(delta={},finish_reason=fin)]))
        return b"".join(b"data: "+json.dumps(x).encode()+b"\n\n" for x in contenu)+b"data: [DONE]\n\n"
    for brut in [flux("length"),flux("stop").split(b"[DONE]")[0],flux("content_filter")]:
        try:
            e["flux_local"](brut)
        except ValueError:
            continue
        raise AssertionError("flux incomplet")
    with patch("subprocess.Popen") as popen:
        p = popen.return_value
        p.returncode=0
        p.communicate.return_value=(json.dumps(bon[1]).encode()+b"\n200",None)
        assert json.loads(e["tenter140"]("test")[0]) == v
        args=popen.call_args.args[0]
        assert "x"*40 not in str(args) and "b"*32 not in str(args)
        assert "Authorization: Bearer " in p.communicate.call_args.args[0].decode()
        p.communicate.return_value=(flux("stop"),None)
        assert e["infer"](e["pistes_vierges"](q),(),"test")==dict(brut=texte)
        assert json.loads(p.communicate.call_args.args[0])["stream"] is True
        args=popen.call_args.args[0]
        assert int(args[args.index("--max-time")+1]) > 300 and "--speed-time" in args
        e["running"].pop("test")
        e["activite"].pop("test")
    print("FLUX_OK • 3B lent, fin obligatoire, clé hors arguments")
    exercice_http(e, q, bon, quota)


def exercice_http(e, q, bon, quota):
    serveur = e["Serveur"](("127.0.0.1",0), e["Relay"])
    threading.Thread(target=serveur.serve_forever,daemon=True).start()
    entree, sortie = threading.Event(), threading.Event()
    appels = []
    def distant(job,payload):
        appels.append("32")
        if len(appels)==2:return quota
        with e["lock"]:
            e["activite"][job] = ("32B","",time.monotonic())
        entree.set()
        assert sortie.wait(5)
        sortie.clear()
        return bon if len(appels)==1 else quota
    def local(prompt,targets,job):
        appels.append("3")
        assert prompt["messages"]==q["messages"]
        if len(appels)==3:
            entree.set()
            assert sortie.wait(5)
            return {"etat":"delai"}
        return {"brut":"local"}
    e.update(envoyer140=distant,infer=local,mode_schema=True,pause_cf=(0,""))
    job = "a"*32
    def requete(action,perdre=False):
        data = {"action":action,"id":job}
        if action=="creer117":
            data["requete"]=q
        brut=json.dumps(data).encode()
        h=lambda b:hmac.digest(e["key"],b,"sha256").hex()
        c=HTTPConnection(*serveur.server_address,timeout=3)
        c.request("POST","/alina109i",brut,{"X-Alina":h(brut)})
        if perdre:
            c.close()
            return
        rep=c.getresponse()
        corps=rep.read()
        assert rep.status==200 and h(brut+b"\n"+corps)==rep.getheader("X-Alina")
        c.close()
        return json.loads(corps)
    def attendre(etat):
        for _ in range(150):
            r=requete("lire")
            if r["etat"]==etat:return r
            time.sleep(.02)
        raise AssertionError(etat)
    try:
        assert requete("creer117")["etat"]=="analyse" and entree.wait(3)
        requete("lire",True)
        assert requete("lire")["en_cours"]["moteur"]=="32B" and appels==["32"]
        assert requete("creer117")["etat"]=="analyse" and appels==["32"]
        entree.clear()
        sortie.set()
        assert entree.wait(3)
        r=requete("lire")
        assert r["en_cours"]["moteur"]=="3B" and r["en_cours"]["motif"]=="quota"
        assert r["origines"]==["Qwen 32B"]
        sortie.set()
        r=attendre("termine")
        assert "en_cours" not in r and r["essais"][1:]==["","local"]
        assert r["motifs"]==["","delai3b","quota"] and appels==["32","32","3","3"]
        print("SERIE_OK • HTTP signé, même ticket, bascule 32B → 3B, délai isolé")
        job="c"*32
        entree.clear()
        sortie.clear()
        e["jour"]=lambda:102
        assert requete("creer117")["etat"]=="analyse" and entree.wait(3)
        requete("annuler",True)
        attendre("annule")
        sortie.set()
        assert requete("annuler")["etat"]=="annule"
        assert requete("lire")["etat"]=="annule"
        assert len(appels)==5
        print("STOP_OK • accusé perdu, ticket annulé, aucun secours lancé")
    finally:
        sortie.set()
        serveur.shutdown()
        serveur.server_close()


if __name__=="__main__":
    with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
        e=charger()
        traces=[]
        e["trace"]=lambda *args: traces.append(args)
        test(e)
        assert not any(v in str(traces) for v in ("SENTINELLE",e["key"].decode(),"b"*32,"x"*40))
