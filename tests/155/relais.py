from pathlib import Path
import tempfile,json,os
from unittest.mock import patch
src=(Path(__file__).resolve().parents[2]/"docs/alina155.sh").read_text().split("exec python3 -u - <<'PY'\n")[1].rsplit("\nPY",1)[0]
compile(src,"relais","exec")
def charger():
    e={}
    exec(src.split('\nif chaud():\n    raise SystemExit')[0],e)
    e["chaud"]=lambda:False
    return e
with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,GROQ_API_KEY="",ALINA_LOCAL_140=""):
    e=charger()
    root=e["root"]
    cf="c"*40
    groq="g"*40
    for fichier,val in [("workers140.json",json.dumps(dict(compte="a"*32,jeton=cf))),("groq154",groq)]:
        path=root/fichier
        path.write_text(val)
        path.chmod(0o600)
    e=charger()
    ctx=dict(terrain=[],edition=[],mesures=[],bilan=[])
    dest=root/"result"
    job="1"*32
    def lancer():
        e["atelier148"](job,dest,{"id":job,"atelier148":True},ctx)
        return json.loads(dest.read_bytes())
    choix=dict(axe=3,renfort=18,largeur=80,formation=1,biome=2,pression=3,premiere=105,seconde=130)
    with patch.dict(e,infer=lambda *args:{"brut":json.dumps(choix)}):
        plan=e["plan_local155"](job,ctx)
        assert not e["adapter150"](plan)
    def reponse(provider,status):
        if status==200:
            if provider=="cf":data={"success":True,"result":{"response":json.dumps(plan)}}
            else:data={"choices":[{"finish_reason":"stop","message":{"content":json.dumps(plan)}}]}
        elif status==3036:
            data={"errors":[{"code":3036}]}
            status=429
        else:data={"error":{"code":"rate_limit_exceeded"}}
        return (json.dumps(data)+"\n"+str(status)+":120").encode(),None
    with patch("subprocess.Popen") as popen:
        p=popen.return_value
        p.returncode=0
        p.communicate.return_value=reponse("cf",200)
        assert lancer()["fournisseur"]=="Cloudflare" and popen.call_count==1
        p.communicate.side_effect=[reponse("cf",3036),reponse("groq",200)]
        assert lancer()["fournisseur"]=="Groq"
        a,b=[c.args[0].decode() for c in p.communicate.call_args_list[-2:]]
        assert cf in a and "api.cloudflare.com" in a and groq not in a
        assert groq in b and "api.groq.com" in b and cf not in b
        assert all(cf not in str(c) and groq not in str(c) for c in popen.call_args_list)
        e=charger()
        p.communicate.side_effect=[reponse("groq",429)]
        with patch.dict(e,infer=lambda *args:{"brut":json.dumps(choix)}):
            assert lancer()["fournisseur"]=="Qwen 3B" and popen.call_count==4
        e=charger()
        with patch.dict(e,infer=lambda *args:{"brut":"{}"}):
            assert lancer()["etat"]=="local" and popen.call_count==4
        with patch("time.time",return_value=(e["jour"]()+2)*86400):
            p.communicate.side_effect=[reponse("cf",200)]
            assert lancer()["fournisseur"]=="Cloudflare"
            def stop(*args):
                e["cancelled"].add(job)
                return reponse("cf",429)
            p.communicate.side_effect=stop
            dest.unlink()
            e["atelier148"](job,dest,{},ctx)
            assert not dest.exists() and popen.call_count==6
            e["cancelled"].clear()
            e["chaud"]=lambda:True
            assert lancer()["etat"]=="chaleur" and popen.call_count==6
    with patch.dict(os.environ,ALINA_LOCAL_140="1"):
        e=charger()
        assert not e['cloud'] and not e['groq']
        with patch.dict(e,infer=lambda *args:{"brut":json.dumps(choix)}):
            assert lancer()["plan"]==plan
print("RELAIS_155_OK")
