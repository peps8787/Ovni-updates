from pathlib import Path
import tempfile, os, json, sys
from unittest.mock import patch
root=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(root/"tests/152"))
from exemple152 import projet
code=(root/"docs/alina152g.sh").read_text().split("exec python3 -u - <<'PY'\n")[1].rsplit("\nPY",1)[0]
compile(code,"relais","exec")
with tempfile.TemporaryDirectory() as h, patch.dict(os.environ, HOME=h,GEMINI_API_KEY="x"*40):
    e={}
    exec(code.split('\nif chaud():\n    raise SystemExit')[0],e)
    e["chaud"]=lambda:False
    dest=Path(h)/"test.json"
    ctx=dict(terrain=[],edition=[],mesures=[],bilan=[])
    with patch("subprocess.Popen") as popen:
        p=popen.return_value
        p.returncode=0
        for http in (403,200):
            obj={"candidates":[{"finishReason":"STOP","content":{"parts":[{"text":json.dumps(projet())}]}}]} if http==200 else {}
            p.communicate.return_value=((json.dumps(obj)+"\n"+str(http)).encode(),None)
            e["atelier148"]("job",dest,{},ctx)
            result=json.loads(dest.read_bytes())
            assert "x"*40 not in str(popen.call_args)
            assert "generativelanguage.googleapis.com" in p.communicate.call_args.args[0].decode()
            assert not e["config"].exists()
            if http==403: assert result["motif"]=="acces"
            else: assert result["etat"]=="termine" and result["origine"]=="Gemini"
