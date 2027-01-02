"""Reprendre le banc de pilotage 146 sur un plan de test, sans service distant."""
from pathlib import Path
import tempfile
import subprocess
import os
import sys
ici=Path(__file__).resolve().parent
pilote=(ici.parent/"146/Mission.gd").read_text()
assert pilote.count("p.jouer.pressed.emit()")==1
import json
from exemple import projet
pilote=pilote.replace("p.jouer.pressed.emit()","p.plan147="+json.dumps(projet(),ensure_ascii=False)+'''
	p.essai.disabled=false
	p.essai.pressed.emit()
	assert(p.bataille.front.plan==p.plan147)''')
pilote=pilote.replace('assert(m.issue=="Victoire")','''assert(m.issue=="Victoire")
	assert(p.carnet.get_value("iska","bilan")[5]==1)
	assert(p.carnet.get_value("iska","meilleur").nom=="Écume")''')
pilote=pilote.replace('f.reserve.size()==230 and f.rouges.size()==120','f.reserve.size()==260 and f.rouges.size()==90').replace('f.compte==[120,115,115]','f.compte==[90,140,120]')
with tempfile.TemporaryDirectory() as h:
    script=Path(h)/"Pilotage.gd"
    script.write_text(pilote)
    env=dict(os.environ,TEST_DUO="1",HOME=h,XDG_DATA_HOME=h+"/data",XDG_CONFIG_HOME=h+"/conf",XDG_CACHE_HOME=h+"/cache")
    r=subprocess.run(["godot","--headless","--fixed-fps","60","--quit-after","600","--resolution","1440x810","-s",str(script),"--","Vol"],cwd=sys.argv[1],env=env,timeout=100,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    print(r.stdout.decode())
    assert not r.returncode and b"MISSION_OK Vol" in r.stdout and b"ERROR:" not in r.stdout
