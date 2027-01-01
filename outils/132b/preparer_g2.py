"""Rig du GLB fourni • Python 3, NumPy, SciPy et ImageMagick. Ne modifie pas la source."""
from pathlib import Path
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial.transform import Rotation
import struct, json, subprocess, hashlib, sys

source=Path(sys.argv[1]).read_bytes()
assert hashlib.sha256(source).hexdigest()=="1a4832cf97aeb60aad8a67d0b15104ccd6ded287c06ee9079689c01be5751b3b"
off=20+struct.unpack_from("<I",source,12)[0]
d=json.loads(source[20:off])
buf=source[off+8:]
asset=d["asset"]
asset["generator"]="OVNI 132b • adaptation des articulations et textures pour mobile"
asset["copyright"]="Clone scout trooper by thomas_125 • CC BY 4.0 • adaptation OVNI"
def read(i):
    a=d["accessors"][i]
    v=d["bufferViews"][a["bufferView"]]
    k={"VEC3":3,"VEC4":4,"VEC2":2,"SCALAR":1}[a["type"]]
    return np.frombuffer(buf,np.float32 if a["componentType"]==5126 else np.uint32,
                         count=a["count"]*k,offset=v.get("byteOffset",0)+a.get("byteOffset",0)).reshape(-1,k)

raw=bytearray()
views=[]
accessors=[]
def store(data):
    raw.extend(bytes(-len(raw)%4))
    views.append(dict(buffer=0,byteOffset=len(raw),byteLength=len(data)))
    raw.extend(data)
    return len(views)-1

def accessor(data,kind,ct=5126,bounds=False):
    a=dict(bufferView=store(data.astype({5126:"<f4",5123:"<u2",5121:"u1"}[ct]).tobytes()),
           count=len(data),type=kind,componentType=ct)
    if bounds:
        a.update(min=data.min(0).tolist(),max=data.max(0).tolist())
    accessors.append(a)
    return len(accessors)-1

def ramp(lo,hi,value):
    q=np.clip((value-lo)/(hi-lo),0.,1.)
    return q*q*(3.-2.*q)

def chain(a,b,c,e):
    # Rotation minimale entre le membre dans le GLB et le segment du moteur.
    a,b,c,e=[np.array(x) for x in (a,b,c,e)]
    f,g=b-a,e-c
    f=f/np.linalg.norm(f)
    g=g/np.linalg.norm(g)
    axis=np.cross(f,g)
    R=Rotation.from_rotvec(axis/np.linalg.norm(axis)*np.arccos(np.clip(f@g,-1,1))).as_matrix()
    k=np.linalg.norm(e-c)/np.linalg.norm(b-a)
    return R,k,c-R@a*k

def skin(helmet):
    i=0 if helmet else 5
    p=read(i).astype(float)
    normal=read(i+1).astype(float)
    tan=read(i+2).astype(float)
    tri=read(i+4).reshape(-1,3)
    weights=np.zeros((len(p),13))
    xyz=p*1.155
    xyz[:,1]+=.008
    if helmet:
        weights[:,1]=1.
    else:
        # Préserver la rigidité des plaques détachées et faire varier les poids sur le tissu.
        unique,ids=np.unique(p,axis=0,return_inverse=True)
        adj=ids.flatten()[tri]
        n,components=connected_components(coo_matrix((np.ones(adj.size),(adj.ravel(),np.roll(adj,1,1).ravel())),
                                                     shape=(len(unique),)*2),directed=False)
        piece=components[ids.flatten()]
        suit=np.bincount(piece).argmax()
        x,y,z=p.T
        arm=(np.abs(x)>.212+np.clip(1.33-y,0,.24)*.39)&(y>.92)
        for k in range(n):
            if k==suit:continue
            mask=piece==k
            center=p[mask].mean(0)
            arm[mask]=abs(center[0])>.22 and center[1]>.95
        body=~arm
        leg=1.-ramp(.785,.931,y)
        chest=ramp(.97,1.10,y)
        waist=(1.-leg)*(1.-chest)
        weights[:,0]=chest*body
        weights[:,12]=waist*body
        for sign,index in [(-1,0),(1,1)]:
            side=x*sign>=0 if sign==1 else x<0
            m=side&body
            foot=1.-ramp(.091,.171,y)
            hip=ramp(.416,.542,y)
            weights[:,2+2*index]=leg*m*hip
            weights[:,3+2*index]=leg*m*(1.-hip-foot)
            weights[:,10+index]=leg*m*foot
            xyz[m,0]-=sign*np.interp(y[m],[0,.1,.48,.8,.93],[.111,.107,.057,.006,0.])
            xyz[m,2]+=np.interp(y[m],[0,.22,.48,.9],[.017,.041,.002,0.])
            shoulder=[sign*.216,1.393,-.01]
            elbow=[sign*.394,1.19,.041]
            palm=[sign*.505,1.047,.286]
            target=[[sign*.252,1.539,0],[sign*.279,1.208,.025],[sign*.279,.849,.049]]
            a=side&arm
            w=ramp(.315,.439,np.abs(x)+.6*z)
            t=ramp(.133,.251,np.abs(x))
            weights[a,:]=0.
            weights[a,0]=1.-t[a]
            weights[a,6+index*2]=t[a]*(1.-w[a])
            weights[a,7+index*2]=t[a]*w[a]
            xyz[a]*=(1.-t[a,None])
            for j,(b,c) in enumerate([(shoulder,elbow),(elbow,palm)]):
                R,scale,shift=chain(b,c,target[j],target[j+1])
                xyz[a]+=(p[a]@R.T*scale+shift)*weights[a,6+index*2+j,None]
            for arr in [normal,tan[:,:3]]:
                old=arr[a].copy()
                arr[a]*=(1.-t[a,None])
                for j,(b,c) in enumerate([(shoulder,elbow),(elbow,palm)]):
                    R,_,_=chain(b,c,target[j],target[j+1])
                    arr[a]+=(old@R.T)*weights[a,6+index*2+j,None]
                arr[a]/=np.maximum(1e-8,np.linalg.norm(arr[a],axis=1,keepdims=True))
    joints=np.argsort(-weights,axis=1)[:,:4]
    w=np.take_along_axis(weights,joints,axis=1)
    assert np.allclose(w.sum(1),1) and np.all(w>=0)
    return dict(attributes=dict(POSITION=accessor(xyz,'VEC3',bounds=True),NORMAL=accessor(normal,'VEC3'),
                                TANGENT=accessor(tan,'VEC4'),TEXCOORD_0=accessor(read(i+3),'VEC2'),
                                JOINTS_0=accessor(joints,'VEC4',5121),WEIGHTS_0=accessor(w,'VEC4')),
                indices=accessor(tri.ravel(),'SCALAR',5123),material=0 if helmet else 1)

primitives=[skin(True),skin(False)]
for k,im in enumerate(d['images']):
    view=d['bufferViews'][im['bufferView']]
    b=view['byteOffset']
    size=1024 if k==3 else 512 if k in [0,4,5] else 256
    jpeg=subprocess.run(['convert','png:-','-alpha','off','-resize',str(size)+'x'+str(size)+'>','-strip',
                         '-sampling-factor','4:4:4','-quality','90','jpeg:-'],
                        input=buf[b:b+view['byteLength']],check=True,stdout=subprocess.PIPE).stdout
    im.update(bufferView=store(jpeg),mimeType="image/jpeg")
for mat in d["materials"]:
    mat["doubleSided"]=False
joints=list(range(1,14))
bind=accessor(np.tile(np.eye(4),(13,1,1)),'MAT4')
d.update(scenes=[dict(nodes=[0,14])],scene=0,
         nodes=[dict(name='RigG2',children=joints)]+[dict(name='segment'+str(i)) for i in range(13)]
               +[dict(name="ScoutG2",mesh=0,skin=0)],
         skins=[dict(joints=joints,inverseBindMatrices=bind)],
         meshes=[dict(primitives=primitives,name="TenueG2")],
         accessors=accessors,bufferViews=views,buffers=[dict(byteLength=len(raw))])
meta=json.dumps(d,separators=(',',':')).encode()
meta+=b' '*(-len(meta)%4)
raw.extend(bytes(-len(raw)%4))
glb=struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(raw),len(meta),b'JSON')+meta+struct.pack('<I4s',len(raw),b'BIN\0')+raw
Path(sys.argv[2]).write_bytes(glb)
print("G2",len(glb),hashlib.sha256(glb).hexdigest())
