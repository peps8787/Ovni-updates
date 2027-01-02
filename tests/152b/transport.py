import os,sys,json,tempfile
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"148"))
from exemple import charger
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"152"))
from exemple152 import projet

with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("152b")
    dest=Path(h)/"test.json"
    ctx=dict(terrain=[],edition=[],mesures=[],bilan=[])
    with patch("subprocess.Popen") as popen:
        process=popen.return_value
        for http,rc,reason in [(403,0,"acces"),(429,0,"inconnu"),(0,6,"dns"),(0,28,"delai"),(200,0,None)]:
            obj={"success":True,"result":{"response":json.dumps(projet())}} if http==200 else {}
            process.returncode=rc
            process.communicate.return_value=((json.dumps(obj)+"\n"+str(http)).encode(),None)
            e["atelier148"]("job",dest,{},ctx)
            result=json.loads(dest.read_bytes())
            cmd=popen.call_args.args[0]
            assert "/ai/run/@cf/openai/gpt-oss-120b" in process.communicate.call_args.args[0].decode()
            assert json.loads(cmd[-1])["options"]=={"rejectIfBusy":False}
            assert "x"*40 not in str(cmd)+str(result)
            if reason:assert result==dict(etat="reseau",motif=reason),result
            else:assert result["plan"]==projet() and result["origine"]=="GPT-OSS 120B"
        process.communicate.return_value=(b'{}\n429:12',None)
        e["atelier148"]("job",dest,{},ctx)
        assert json.loads(dest.read_bytes())["attente"]==12
        n=popen.call_count
        e["atelier148"]("job",dest,{},ctx)
        assert popen.call_count==n
        assert e["reprise152a"](b"invalid")==0
        with patch("time.time",return_value=2000000000):
            for err,cause in [({"errors":[{"code":3040}]},"capacite3040"),({"error":{"message":"Capacity temporarily exceeded"}},"capacite"),({"error":{"type":"rate_limit_error"}},"debit"),({"error":{"code":"3036"}},"quota3036")]:
                process.communicate.return_value=(json.dumps(err).encode()+b"\n429:",None)
                e["atelier148"]("job",dest,{},ctx)
                result=json.loads(dest.read_bytes())
                assert result["motif"]==cause,result
                assert (result["etat"]=="quota")==cause.startswith("quota")
            n=popen.call_count
            e["atelier148"]("job",dest,{},ctx)
            assert popen.call_count==n
