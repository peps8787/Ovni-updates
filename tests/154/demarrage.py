import os, tempfile, subprocess, time, urllib.request, json
from pathlib import Path
script=Path(__file__).resolve().parents[2]/'docs/alina154.sh'
for status in (403,200):
    with tempfile.TemporaryDirectory() as h:
        for name in ['llama-server','curl']:
            path=Path(h)/name
            path.write_text("""#!/bin/sh
cat >/dev/null
echo '{"choices":[{"finish_reason":"stop","message":{"content":"OK"}}]}'
printf '%s' "$STATUS"
""")
            path.chmod(0o700)
        env=dict(os.environ,PATH=h+':'+os.environ['PATH'],HOME=h,STATUS=str(status),GROQ_API_KEY='x'*40)
        p=subprocess.Popen(['bash',script],env=env,stdout=subprocess.PIPE,text=True)
        try:
            for i in range(50):
                time.sleep(.1)
                if p.poll() is not None: raise RuntimeError(p.stdout.read())
                try:
                    with urllib.request.urlopen('http://127.0.0.1:18770/health',timeout=1) as r:
                        assert json.load(r)['status']=='ok'
                    break
                except OSError: pass
            else: raise TimeoutError()
        finally:
            p.terminate()
            log=p.communicate(timeout=5)[0]
        assert ('Mode local' if status==403 else 'Groq • 3B') in log and 'x'*40 not in log
        key=Path(h)/".local/share/alina109i/groq154"
        assert key.exists()==(status==200)
        if key.exists():
            assert key.stat().st_mode & 0o077==0
            subprocess.run(['bash',script,'--oublier'],env=env,check=True)
            assert not key.exists()
        print(status,'OK')
