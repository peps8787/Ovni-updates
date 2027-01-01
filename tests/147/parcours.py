"""Reprendre le banc de pilotage 146 sur un plan de test, sans service distant."""
from pathlib import Path
import tempfile
import subprocess
import os
import sys
ici=Path(__file__).resolve().parent
pilote=(ici.parent/"146/Mission.gd").read_text()
assert pilote.count("p.jouer.pressed.emit()")==1
pilote=pilote.replace("p.jouer.pressed.emit()",'''p.plan147={"nom":"Ecume","renfort":18,"vagues":[[[5,65,4,8,2,3],[-5,85,2,7,3,4]],[[0,90,3,9,3,2],[2,75,1,6,1,0]],[[-4,70,2,10,3,3],[6,80,2,9,0,2]]]}
	p.essai.disabled=false
	p.essai.pressed.emit()
	assert(p.bataille.front.plan==p.plan147)''')
pilote=pilote.replace('assert(m.issue=="Victoire")','''assert(m.issue=="Victoire")
	assert(p.carnet.get_value("iska","bilan")[5]==1)
	assert(p.carnet.get_value("iska","meilleur").nom=="Ecume")''')
with tempfile.TemporaryDirectory() as h:
    script=Path(h)/"Pilotage.gd"
    script.write_text(pilote)
    env=dict(os.environ,TEST_DUO="1",HOME=h,XDG_DATA_HOME=h+"/data",XDG_CONFIG_HOME=h+"/conf",XDG_CACHE_HOME=h+"/cache")
    r=subprocess.run(["godot","--headless","--fixed-fps","60","--quit-after","600","--resolution","1440x810","-s",str(script),"--","Vol"],cwd=sys.argv[1],env=env,timeout=100,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    print(r.stdout.decode())
    assert not r.returncode and b"MISSION_OK Vol" in r.stdout and b"ERROR:" not in r.stdout
