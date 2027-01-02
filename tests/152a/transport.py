import os,sys,json,tempfile
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"148"))
from exemple import charger
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"152"))
from exemple152 import projet

with tempfile.TemporaryDirectory() as h,patch.dict(os.environ,HOME=h,ALINA_LOCAL_140=""):
    e=charger("152a")
    dest=Path(h)/"test.json"
    ctx=dict(terrain=[],edition=[],mesures=[],bilan=[])
    with patch("subprocess.Popen") as popen:
        process=popen.return_value
        for http,rc,reason in [(403,0,"acces"),(429,0,"debit"),(0,6,"dns"),(0,28,"delai"),(200,0,None)]:
            obj=dict(object="chat.completion",choices=[dict(message=dict(role="assistant",content=json.dumps(projet())),finish_reason="stop")])
            process.returncode=rc
            process.communicate.return_value=((json.dumps(obj)+"\n"+str(http)).encode(),None)
            e["atelier148"]("job",dest,{},ctx)
            result=json.loads(dest.read_bytes())
            cmd=popen.call_args.args[0]
            assert "/ai/v1/chat/completions" in process.communicate.call_args.args[0].decode()
            assert json.loads(cmd[-1])["model"]=="@cf/openai/gpt-oss-120b"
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
