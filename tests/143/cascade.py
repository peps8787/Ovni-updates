"""Tester les trois branches sans requête réseau ni secret réel."""
from cartes import charger, miroir, plan, texte
import os
import tempfile
from unittest.mock import patch

with tempfile.TemporaryDirectory() as h, patch.dict(os.environ, HOME=h, ALINA_LOCAL_140=""):
    e=charger("143")
    for carte in (False,True):
        valide=miroir(texte) if carte else miroir()
        sortie={"success":True,"result":{"status":"completed","output":[
            {"type":"reasoning"},{"type":"message","role":"assistant","content":[
                {"type":"output_text","text":valide["result"]["response"]}]}]}}
        for premier,second,attendu in [
            ((200,sortie),None,"GPT-OSS 120B"),
            ((503,{}),(200,valide),"Qwen 32B"),
            ((200,miroir("invalide")),(200,valide),"Qwen 32B"),
            ((429,{}),(503,{}),"Qwen 3B")]:
            appels=[]
            def envoyer(job,p):
                grand=p.get("_120",False)
                appels.append(grand)
                return premier if grand else second
            with patch.dict(e,envoyer140=envoyer,pause_cf=(0,"")):
                obj,motif,moteur=e["tenter142"]("a"*32,carte)
                assert moteur==attendu and (obj is None)==(attendu=="Qwen 3B"),(moteur,motif)
                assert appels==([True] if second is None else [True,False])
                assert e["model"] is None
                if carte and obj:assert obj==plan
    print("CASCADE_OK • gestes et cartes, réponse finale seule, 503, illisible, 429, double panne")
    import json
    from unittest.mock import MagicMock
    env=[]
    def curl(args,**kw):
        assert e["cloud"]["jeton"] not in str(args) and "_120" not in args[-1]
        assert json.loads(args[-1])["messages"]
        p=MagicMock(returncode=0)
        def reponse(cfg):
            env.append(cfg.split(b"/ai/run/")[1].split(b'"')[0])
            return (b"{}\n503" if len(env)==1 else json.dumps(miroir(texte)).encode()+b"\n200"),b""
        p.communicate.side_effect=reponse
        return p
    with patch.object(e["subprocess"],"Popen",curl):
        assert e["tenter142"]("b"*32,True)==(plan,"","Qwen 32B")
    assert env==[b"@cf/openai/gpt-oss-120b",b"@cf/qwen/qwen2.5-coder-32b-instruct"]
    print("ENDPOINTS_OK • ordre des URL Workers AI, aucun jeton dans les arguments")
