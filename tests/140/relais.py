"""Tester les trois emplacements sur le vrai code du relais. Aucune clé réelle."""
from pathlib import Path
import tempfile, json, os, threading
from unittest.mock import patch
SCRIPT=Path(__file__).resolve().parents[2]/"docs/alina140.sh"
def exercice():
    with tempfile.TemporaryDirectory() as dossier:
        os.environ['HOME']=dossier
        source=SCRIPT.read_text().split("exec python3 -u - <<'PY'\n")[1].rsplit("\nPY",1)[0]
        env={}
        exec(source.split("\ntry:\n    server = Serveur")[0],env)
        etats=[]
        compte='b'*32
        secret='x'*40
        env["save"](env["config"],dict(compte=compte,jeton=secret))
        env["cloud"]=env["configuration"]()
        env["chaud"]=lambda:False
        env["jour"]=lambda:100
        env["trace"]=lambda *args:None
        schema=env['schema140']()
        q=dict(model="local",stream=False,max_tokens=230,pistes_vierges=True,cloudflare140=True,
               messages=[dict(role="user",content="INTERDIT")],response_format=dict(type="json_object",schema=schema))
        g={k:"310" for k in env["PISTES"]}
        g.update(idee="Eclair",saut=1,rythme="128")
        bonne=(200,dict(success=True, result=dict(response=json.dumps(g))))
        quota=(429,dict(success=False,errors=[dict(code=3036)]))
        # Intercepter curl avant toute connexion et vérifier le périmètre des données.
        with patch("subprocess.Popen") as popen:
            process=popen.return_value
            process.returncode=0
            process.communicate.return_value=(json.dumps(bonne[1]).encode()+b"\n200",None)
            assert env["transmettre"]("test")==bonne
            argv=popen.call_args.args[0]
            assert argv[:4]==["curl","-q","--config","-"] and "--location" not in argv
            assert not any(secret in a or compte in a for a in argv)
            cfg=process.communicate.call_args.args[0].decode()
            assert cfg.splitlines()==[
                f'url = "https://api.cloudflare.com/client/v4/accounts/{compte}/ai/run/@cf/qwen/qwen2.5-coder-32b-instruct"',
                f'header = "Authorization: Bearer {secret}"']
            body=json.loads(argv[argv.index("--data-binary")+1])
            assert len(body["messages"])==1 and "INTERDIT" not in str(body)
            assert all(piste in body["messages"][0]["content"] for piste in env["PISTES"])
            assert env["valider140"](bonne[1]["result"]["response"])
            env["running"].pop("test")
            env["cancelled"].add("test")
            assert env["transmettre"]("test")== (0,{}) and popen.call_count==1
        print("TRANSPORT_OK • hôte, données bornées, clé hors arguments, annulation")
        appels=[]
        def local(*args):
            appels.append("3")
            return dict(brut="local")
        def distant(job):
            appels.append("32")
            return bonne if len(appels)==1 else quota
        env.update(infer=local,transmettre=distant)
        def lancer(question=q):
            path=Path(dossier)/"ticket.json"
            job='f'*32
            fini=threading.Event()
            calcul=env['experiences']
            def suivi(*args):
                try:calcul(*args)
                finally:fini.set()
            env["experiences"]=suivi
            with env['lock']:env["commencer"](path,job,dict(requete=question))
            assert fini.wait(3)
            env["experiences"]=calcul
            contenu=path.read_text()
            assert secret not in contenu and compte not in contenu and "INTERDIT" not in contenu
            return json.loads(contenu)
        r=lancer()
        assert appels==["32","32","3","3"] and r["etat"]=="termine"
        assert r['origines']==["Qwen 32B","Qwen 3B","Qwen 3B"] and r["motifs"]==["","quota","quota"]
        assert r['essais'][1:]==["local","local"]
        print("MIXTE_OK",r['origines'],r["motifs"])
        env["cloud"]=env["configuration"]()
        env["pause_cf"]=(0,"")
        assert lancer()["motifs"]==["quota"]*3 and appels.count("32")==2
        env.update(jour=lambda:101,transmettre=lambda j:bonne)
        assert lancer()["origines"]==["Qwen 32B"]*3
        print("MINUIT_OK • quota durable par compte, puis trois réponses distantes")
        for reponse,motif in [((429,{"errors":[{"code":3040}]}),"charge"),((429,{}),"charge"),
                        ((401,{}),"acces"),((0,{}),"reseau"),((200,dict(success=True,result={"response":"{"})),"invalide"),
                        ((200,dict(success=True,result={"response":json.dumps(dict(g,saut=7))})),"invalide")]:
            env.update(transmettre=lambda j:reponse,pause_cf=(0,""))
            assert lancer()["motifs"]==[motif]*3
        for valeur in (dict(cloudflare140=False),dict(pistes_vierges=False),dict(response_format=dict(type="json_object",schema=dict(properties={})))):
            assert "origines" not in lancer(dict(q,**valeur))
        env["cloud"]=None
        assert lancer()["motifs"]==["local"]*3
        print("SECOURS_OK • 3040, 429, accès, réseau, JSON, schéma, sans jeton, anciens clients")
        env.update(cloud=env["configuration"](),pause_cf=(0,""))
        def chauffe(job):
            env["chaud"]=lambda:True
            return 500,{}
        env.update(transmettre=chauffe)
        appels.clear()
        assert lancer()["etat"]=="chaleur" and not appels
        print("CHALEUR_OK • aucun appel local")
if __name__=="__main__":exercice()
