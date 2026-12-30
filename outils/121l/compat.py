"""Alternative 121k pour le chemin V188 muni de l’interception 120."""
from pathlib import Path
from zipfile import ZipFile
from hashlib import sha256
import json,sys

path=Path(__file__).resolve().parents[2]/'correctifs/121k-Alina.zip'
assert sha256(path.read_bytes()).hexdigest()=='c70b06eab6ecf94ca40132ea9ea2bacd9abea47d24c15464a90b7e106343ba6c'
with ZipFile(path) as a, ZipFile(sys.argv[1],'w') as z:
    for item in a.infolist():
        data=a.read(item)
        if item.filename=='manifest.json':
            m=json.loads(data)
            e,=[e for e in m['entries'] if e['path']=='origine119/powers/Actions.gd' and 'var victim=shot.victim' in e['anchor']]
            for field in ('anchor','replacement'):
                e[field]=e[field].replace('if shot.get("io_target",false):','if not shot.returned and is_instance_valid(alina120) and')
            # Cette variante apporte déjà le poste de l'escouade et son appel.
            poste,=[a for a in m['entries'] if a['path']=='origine119/play/Operation.gd' and 'func command_goal(' in a['anchor']]
            poste['anchor']='func poste_alina121(u)->Vector3:\n\tif not temple_v9 or not u.allied'
            poste['replacement']=poste['anchor'].replace('not temple_v9','not temple_v9 or visite92 or finished')
            m['title']+=' • compatibilité V188'
            data=json.dumps(m,ensure_ascii=False).encode()
        z.writestr(item,data)
