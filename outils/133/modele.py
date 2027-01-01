"""Adapter le GLB de l'archive privée Ahsoka+Rig pour le Temple.
python modele.py fichier.glb ahsoka133/Ahsoka.dat
"""
from pathlib import Path
import sys, struct, json, re
from collections import defaultdict
from functools import lru_cache

import numpy as np
from scipy.spatial.transform import Rotation

b = Path(sys.argv[1]).read_bytes()
length = struct.unpack_from('<I', b, 12)[0]
d = json.loads(b[20:20+length])
data = b[length+28:]
def get(i):
    a = d['accessors'][i]
    v = d['bufferViews'][a['bufferView']]
    assert 'byteStride' not in v
    dt = {5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']]
    dim = dict(SCALAR=1,VEC2=2,VEC3=3,VEC4=4,MAT4=16)[a['type']]
    start = v.get('byteOffset',0)+a.get('byteOffset',0)
    return np.frombuffer(data,dtype=dt,offset=start,count=a['count']*dim).reshape(a['count'],dim)

s = d['skins'][0]
names = [d['nodes'][i]['name'] for i in s['joints']]
mats = np.linalg.inv(get(s['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1))
parents = {a:i for i,n in enumerate(d['nodes']) for a in n.get('children',[])}

@lru_cache(None)
def transform(i):
    n = d['nodes'][i]
    t = np.eye(4)
    t[:3,:3] = Rotation.from_quat(n.get('rotation',[0,0,0,1])).as_matrix() @ np.diag(n.get('scale',[1,1,1]))
    t[:3,3] = n.get('translation',[0,0,0])
    return transform(parents[i]) @ t if i in parents else t

scene = dict(asset=dict(version='2.0', generator='Ovni 133', extras={'source':'[XP]Ahsoka_Model.glb'}),
             scene=0,scenes=[dict(nodes=[0])],nodes=[],bufferViews=[],accessors=[],materials=[],textures=[],images=[])
nodes = scene['nodes']
scale = 1.83/12.64
def pivot(n):
    return mats[names.index('DEF-'+n),:3,3].astype(float)

joints,origins = {},[]
def bone(n, base, parent=None):
    idx = len(nodes)
    joints[n] = idx
    origin = pivot(base) if isinstance(base,str) else np.array(base)
    origins.append(origin)
    delta = origin.copy()
    if parent:
        pi = joints[parent]
        nodes[pi].setdefault('children',[]).append(idx)
        delta -= origins[pi]
    nodes.append(dict(name=n,translation=(delta*scale).tolist()))

bone('Bass','spine')
bone('Buste','spine.002','Bass')
bone('Tete','spine.005','Buste')
for side,k in [('L',1),('R',-1)]:
    bone('Cuisse'+side,'thigh.'+side,'Bass')
    bone('Genou'+side,'shin.'+side,'Cuisse'+side)
    bone('Pied'+side,'foot.'+side,'Genou'+side)
    bone('Bras'+side,'upper_arm.'+side,'Buste')
    bone('Coude'+side,'forearm.'+side,'Bras'+side)
    bone('Main'+side,'hand.'+side,'Coude'+side)
    bone('Sabre'+side,[k*2.927,6.795,.080],'Main'+side)
    bone('Pagne'+side,[k*.65,7,0],'Bass')
    bone('Lekku'+side,[k*.615,10.48,.06],'Tete')
bone('Natte',[0,10.6,-1.08],'Tete')

def group(n):
    side = 'L' if '.L' in n else 'R'
    if n.startswith('Arm_Armor.'):return 'Coude'+side
    for pref,label in [('thigh','Cuisse'),('shin','Genou'),('foot','Pied'),('toe','Pied'),
                       ('upper_arm','Bras'),('forearm','Coude'),('hand','Main'),('thumb','Main'),
                       ('palm','Main'),('f_','Main')]:
        if n.startswith('DEF-'+pref):return label+side
    if n.startswith(('DEF-shoulder','DEF-breast','DEF-spine.002','DEF-spine.003','Bone')):return 'Buste'
    if n.startswith(('DEF-pelvis','DEF-spine.001','skirt','Skirt')) or n=='DEF-spine':return 'Bass'
    return 'Tete'

remap = np.array([joints[group(n)] for n in names])
buckets = defaultdict(list)
for i,n in enumerate(d['nodes']):
    if 'mesh' not in n:continue
    for part in d['meshes'][n['mesh']]['primitives']:
        attrs = part['attributes']
        material = part['material']
        if material==1:continue # lames lumineuses générées depuis les poignées
        pos = get(attrs['POSITION']).astype(float)
        norm = get(attrs['NORMAL']).astype(float)
        uv = get(attrs['TEXCOORD_0'])
        weights = np.zeros((len(pos),len(joints)))
        if 'skin' in n:
            indices = get(attrs['JOINTS_0'])
            values = get(attrs['WEIGHTS_0'])
            np.add.at(weights, (np.arange(len(pos))[:,None],remap[indices]),values)
            # Fermer les doigts autour des poignées, avant la simplification.
            for side,sign in [('L',1),('R',-1)]:
                hand = weights[:,joints['Main'+side]]>.45
                m = hand & (pos[:,1]<6.73) & (pos[:,0]*sign>2.91)
                angle = np.clip((6.78-pos[m,1])*2.4,0,1.52)*-sign
                rot = Rotation.from_rotvec(np.column_stack([angle*0,angle*0,angle])).as_matrix() if m.any() else None
                if rot is not None:
                    center = np.array([sign*3.13,6.70,.05])
                    pos[m] = np.einsum('ijk,ik->ij',rot,pos[m]-center)+center
                    norm[m] = np.einsum('ijk,ik->ij',rot,norm[m])
                if i in (1063,1068,1069,1070,1071):
                    amt = np.clip((7.3-pos[:,1])/1.3,0,1)*np.clip(.5+pos[:,0]*sign,0,1)
                    weights[:,joints['Pagne'+side]] += amt
                    weights[:,joints['Bass']] -= amt
                if i==1061:
                    mask = (pos[:,0]*sign>0) & (pos[:,2]>-.36)
                    weights[mask,joints['Lekku'+side]] = np.clip((10.65-pos[mask,1])/1.4,0,1)
            if i==1061:
                mask = pos[:,2]<=-.36
                weights[mask,joints['Natte']] = np.clip((10.65-pos[mask,1])/1.5,0,1)
                weights[:,joints['Tete']] = 1-weights[:,[-1,joints['LekkuL'],joints['LekkuR']]].sum(axis=1)
        elif i in (0,1):
            idx = joints['SabreL' if i==0 else 'SabreR']
            pos = pos - [6.379,1.016,.004] + origins[idx]
            weights[:,idx] = 1
        else:
            t = transform(i)
            pos = pos @ t[:3,:3].T + t[:3,3]
            norm = norm @ np.linalg.inv(t[:3,:3])
            weights[:,joints['Tete']] = 1
        weights = np.maximum(weights,0)
        js = np.argsort(-weights,axis=1)[:,:4]
        ws = np.take_along_axis(weights,js,axis=1)
        assert np.all(ws.sum(axis=1)>.0001)
        ws /= ws.sum(axis=1,keepdims=True)
        norm /= np.maximum(.001,np.linalg.norm(norm,axis=1,keepdims=True))
        buckets[{0:0,2:1,3:2,4:1,5:1,6:1,7:1,8:3}[material]].append(
            (pos*scale,norm,uv,js,ws,get(part['indices']).astype(int)))

raw = bytearray()
def view(block):
    scene['bufferViews'].append(dict(buffer=0,byteOffset=len(raw),byteLength=len(block)))
    raw.extend(block)
    raw.extend(bytes(-len(raw)%4))
    return len(scene['bufferViews'])-1
def accessor(a,code,kind,box=False):
    a = np.asarray(a,dtype={5126:'<f4',5123:'<u2'}[code])
    acc = dict(bufferView=view(a.tobytes()),componentType=code,count=len(a),type=kind)
    if box:acc.update(min=a.min(axis=0).tolist(),max=a.max(axis=0).tolist())
    scene['accessors'].append(acc)
    return len(scene['accessors'])-1
for source in (1,3,6):
    v = d['bufferViews'][d['images'][source]['bufferView']]
    a = v['byteOffset']
    scene['images'].append(dict(bufferView=view(data[a:a+v['byteLength']]),mimeType='image/jpeg'))
    scene['textures'].append(dict(source=len(scene['textures'])))
parts = []
for k,(label,tex,metal) in enumerate([('Poignees',0,.52),('Ahsoka',1,0),('Armure',1,.37),('Lekku',2,0)]):
    scene['materials'].append(dict(name=label,doubleSided=True,pbrMetallicRoughness=dict(
        baseColorTexture=dict(index=tex),metallicFactor=metal,roughnessFactor=.45 if metal else .8)))
    group_parts = buckets[k]
    offset = 0
    for p in group_parts:
        p[5][:] += offset
        offset += len(p[0])
    assert offset<65535
    pos,norm,uv,js,ws,ids = [np.concatenate(t) for t in zip(*group_parts)]
    props = dict(POSITION=accessor(pos,5126,'VEC3',True),NORMAL=accessor(norm,5126,'VEC3'),
                 TEXCOORD_0=accessor(uv,5126,'VEC2'),JOINTS_0=accessor(js,5123,'VEC4'),
                 WEIGHTS_0=accessor(ws,5126,'VEC4'))
    parts.append(dict(attributes=props,indices=accessor(ids,5123,'SCALAR'),material=k))
inv = np.repeat(np.eye(4)[None],len(origins),axis=0)
inv[:,3,:3] = -scale*np.array(origins)
scene.update(meshes=[dict(name='Ahsoka',primitives=parts)], skins=[dict(
    inverseBindMatrices=accessor(inv,5126,'MAT4'),skeleton=0,joints=list(range(len(origins))))])
scene['scenes'][0]['nodes'].append(len(nodes))
nodes.append(dict(name='Ahsoka',mesh=0,skin=0))
scene['buffers']=[dict(byteLength=len(raw))]
meta = json.dumps(scene,separators=(',',':')).encode()
meta += b' '*(-len(meta)%4)
out = struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(raw),len(meta),b'JSON')+meta+struct.pack('<I4s',len(raw),b'BIN\0')+raw
Path(sys.argv[2]).write_bytes(out)
print(len(out),'octets,',len(joints),'articulations')
