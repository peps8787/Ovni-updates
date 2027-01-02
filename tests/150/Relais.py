import sys,pathlib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/"148"))
import os,json,tempfile,time,threading
from unittest.mock import patch
from exemple import charger,miroir,projet

with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("150")
    appels=[]
    def distant(job,p):
        assert p["_120"] and p["max_tokens"]==2048 and e["key"].decode() not in str(p)
        appels.append(p)
        if len(appels)==2:
            return 200,{"success":True,"result":{"status":"completed","output":[
                {"type":"reasoning"},{"type":"message","role":"assistant","content":[
                {"type":"output_text","text":json.dumps(plan)}]}]}}
        return 200,miroir(json.dumps(plan))
    e.update(envoyer140=distant)
    demande=dict(action="atelier148",nonce="b"*32,terrain=[[-18,-24,4,4]],bilan=[],teste=[],edition=[],mesures=[])
    def creer(n,**kw):
        job=f"{n:032x}"
        r=e["dispatch"](dict(demande,id=job,**kw))
        for _ in range(150):
            if r["etat"]!="analyse":return r
            time.sleep(.02)
            r=e["dispatch"](dict(action="lire",id=job))
        raise AssertionError()
    plan=projet()
    assert creer(1)["plan"]==plan
    assert creer(1)["plan"]==plan and len(appels)==1
    assert creer(2,mesures=[0,125,27,318,229,2,0])["plan"]==plan and "125,27" in str(appels[-1])
    for faux in [["sortie"],[True],[103000],[0,5,4,3,2,1,-1]]:
        try:creer(3,mesures=faux)
        except ValueError:pass
        else:raise AssertionError()
    assert len(appels)==2
    for i,mod in enumerate([dict(script="test"),dict(abris=[]),dict(renfort=18.1),dict(groupes=[50,150]),
                            dict(regles=[[0,1,1,20,7,4]]),dict(abris=[[6,7,8,1,2,0]]*3)]):
        plan=dict(projet(),**mod)
        assert creer(4+i)["etat"]=="invalide"
    for k,v in (("edition",["texte"]),("terrain",[[2,1,1,"code"]]),("bilan",[-1]*6),("script",True)):
        try:creer(15,**{k:v})
        except ValueError:pass
        else:raise AssertionError()
    e["envoyer140"]=lambda j,p:(503,{})
    assert creer(16)["etat"]=="reseau"
    e["chaud"]=lambda:True
    assert creer(20)["etat"]=="chaleur"
    e["chaud"]=lambda:False
    debut=threading.Event()
    fin=threading.Event()
    def lent(job,p):
        debut.set()
        fin.wait(3)
        return 200,miroir(json.dumps(projet()))
    e["envoyer140"]=lent
    job="c"*32
    assert e["dispatch"](dict(demande,id=job))["etat"]=="analyse" and debut.wait(2)
    assert e["dispatch"](dict(action="annuler",id=job))["etat"]=="annule"
    fin.set()
    for _ in range(100):
        if not e["running"]:break
        time.sleep(.01)
    assert e["dispatch"](dict(action="lire",id=job))["etat"]=="annule"
    e["envoyer140"]=lambda j,p:(429,dict(errors=[dict(code=3036)]))
    assert creer(21)["etat"]=="quota"
    e["envoyer140"]=distant
    assert creer(22)["etat"]=="quota" and e["tenter142"]("d"*32,True)[1]=="quota"
    assert e["model"] is None
    print("RELAIS_OK • itérations sans pause, doublons, limites, STOP, chaleur et quota commun")
    p=projet()
    p.update(nom="L’écume-du sud 2",groupes=[90,140,120],vagues=[dict(bleu=b,rouge=r) for b,r in p["vagues"]])
    assert not e["adapter150"](p) and p==dict(projet(),nom="L écume du sud")
    for mod,code in [(dict(script="x"),"champs"),(dict(groupes=[120,120,120]),"groupes"),(dict(vagues=[]),"vagues"),(dict(regles=[[0,0,0,41,0,1]]),"regles")]:
        assert e["adapter150"](dict(projet(),**mod))==code
    t=json.dumps(p)
    for rep in [{"output_text":t},{"output":[{"type":"message","content":[{"type":"output_text","text":part} for part in (t[:15],t[15:])]}]}]:
        e["envoyer140"]=lambda j,p:(200,dict(success=True,result=rep))
        assert e["transmettre142"]("x",False,iska="essai")[2]==p
    print("FORMATS_OK")
