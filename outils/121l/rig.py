import numpy as np,json,struct
from scipy.spatial.transform import Rotation
def read(f):
 raw=open(f,'rb').read()
 n=int.from_bytes(raw[12:16],'little')
 j=json.loads(raw[20:20+n]);b=raw[n+28:]
 def acc(i):
  a=j['accessors'][i];v=j['bufferViews'][a['bufferView']]; dt={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']]
  return np.ndarray((a['count'],dict(SCALAR=1,VEC2=2,VEC3=3,VEC4=4)[a['type']]),dt,b,v.get('byteOffset',0)+a.get('byteOffset',0),strides=(v['byteStride'],np.dtype(dt).itemsize) if v.get('byteStride') else None)
 def walk(i,M):
  n=j['nodes'][i];m=np.eye(4);m[:3,3]=n.get('translation',[0]*3);m[:3,:3]=Rotation.from_quat(n.get('rotation',[0,0,0,1])).as_matrix()@np.diag(n.get('scale',[1]*3))
  M=M@np.array(n.get('matrix',m.T)).reshape(4,4).T
  if 'mesh' in n:
   for p in j['meshes'][n['mesh']]['primitives']:
    A=p['attributes'];pos=acc(A['POSITION'])@M[:3,:3].T+M[:3,3];norm=acc(A['NORMAL'])@np.linalg.inv(M[:3,:3])
    yield p['material'],pos,norm/np.linalg.norm(norm,axis=1)[:,None],acc(A['TEXCOORD_0']) if 'TEXCOORD_0' in A else np.zeros((len(pos),2)),acc(p['indices'])
  for c in n.get('children',[]):yield from walk(c,M)
 return j,b,acc,[item for i in j['scenes'][0]['nodes'] for item in walk(i,np.eye(4))]
from PIL import Image
import io,sys
# GLB rigide fourni par le joueur → peau pondérée, sabre et joints en mètres.
# Coordonnées de la sculpture, axe vertical +Y, regard +Z.
def metres(p):
 return (np.asarray(p)+[0,.134,0])*.21
bones=[('base',-1,[0,0,0]),('hanches',0,[0,4.2,0]),('torse',1,[0,5.25,0]),('tete',2,[0,7.56,0])]
for s,f in [(-1,'D'),(1,'G')]:
 n=len(bones)
 bones.extend([('bras'+f,2,[.94*s,7.25,0]),('coude'+f,n,[1.88*s,6.1,.36]),('main'+f,n+1,[2.48*s,5.16,1.49]),
              ('cuisse'+f,1,[.49*s,4.2,0]),('genou'+f,n+3,[.73*s,2.25,.25]),('pied'+f,n+4,[.9*s,.49,-.16])])
def skin(i,p):
 x,y,z=p.T
 w=np.zeros((len(p),len(bones)))
 if i>=9:w[:,6]=1
 elif i>=3:w[:,3]=1
 else:
  blend=lambda x:np.clip(x,0.,1.)
  for sign,n in [(-1,4),(1,10)]:
   side=(sign*x>=0) if sign==1 else (x<0)
   arms=blend((abs(x)-.97)/.57)*blend((y-4.45)/.65)
   if i<2:arms=np.ones_like(y)
   if i==2:arms=blend((abs(x)-.89)/.48)*blend((y-4.37)/.24)
   fore=blend((6.41-y+.15*z)/.75)
   hand=blend((z-.83)/.45) if i!=2 else np.zeros_like(y)
   w[:,n]=side*arms*(1-fore)
   w[:,n+1]=side*arms*fore*(1-hand)
   w[:,n+2]=side*arms*fore*hand
   legs=(1.-arms)*blend((4.55-y)/1.13)
   knee=blend((2.72-y)/.86)
   foot=blend((.7-y)/.36)
   w[:,n+3]=side*legs*(1-knee)
   w[:,n+4]=side*legs*knee*(1-foot)
   w[:,n+5]=side*legs*knee*foot
   w[:,2]+=side*(1-arms)*(1-legs)*blend((y-5.0)/.9)
  w[:,1]=np.maximum(0,1-w.sum(axis=1))
 idx=np.argsort(-w,axis=1)[:,:4]
 val=np.take_along_axis(w,idx,axis=1)
 return idx,val/val.sum(axis=1)[:,None]

j,b,access,body=read(sys.argv[1])
rex=sys.argv[2]=='rex'
if rex:
 from rex import ajuster
 bones=[('racine',-1,[0,0,0])]+[('segment'+str(i),0,[0,0,0]) for i in range(13)]
 def metres(p):return np.array(p,dtype=float)
 s,saber={'materials':[]},[]
else:s,_,_,saber=read(sys.argv[2])
buf=bytearray()
views=[];acc=[];nodes=[];prims=[];images=[]
def view(data):
 start=len(buf);buf.extend(data);buf.extend(b'\0'*(-len(buf)%4))
 views.append(dict(buffer=0,byteOffset=start,byteLength=len(data)))
 return len(views)-1
def pack(a,t='f',bounds=False):
 a=np.ascontiguousarray(a,dtype=t)
 item=dict(bufferView=view(a.tobytes()),componentType={'f':5126,'H':5123,'I':5125}[t],count=len(a),type={1:'SCALAR',2:'VEC2',3:'VEC3',4:'VEC4',16:'MAT4'}[a.shape[1]])
 if bounds:item.update(min=a.min(axis=0).tolist(),max=a.max(axis=0).tolist())
 acc.append(item)
 return len(acc)-1
for i,m in enumerate(j['materials']):
 p=m['pbrMetallicRoughness']
 v=j['bufferViews'][j['images'][j['textures'][p['baseColorTexture']['index']]['source']]['bufferView']]
 im=Image.open(io.BytesIO(b[v['byteOffset']:v['byteOffset']+v['byteLength']]))
 res=1024 if i in ((5,7) if rex else (2,7)) else 512
 im.thumbnail((res,res),Image.Resampling.LANCZOS)
 out=io.BytesIO()
 if m.get('alphaMode')=='BLEND':
  m.update(alphaMode='MASK',alphaCutoff=.39,doubleSided=True)
  im.save(out,'PNG');mime='image/png'
 else:im.convert('RGB').save(out,'JPEG',quality=91);mime='image/jpeg'
 images.append(dict(bufferView=view(out.getvalue()),mimeType=mime))
 m.pop('normalTexture',None);m.pop('occlusionTexture',None);p.pop('metallicRoughnessTexture',None)
 p['baseColorTexture']['index']=i
for m in s['materials']:
 m['pbrMetallicRoughness']['metallicFactor']=.58
for i,pos,norm,uv,indices in body+[(i+9,*part) for i,*part in saber]:
 if not rex and i==0:
  # Rabattre les doigts du gant autour de la poignée.
  doigt=np.clip((5.32-pos[:,1])/.44,0,1)
  pos[:,0]+=.29*doigt
  pos[:,2]+=(1.50-pos[:,2])*.63*doigt
 if rex:pos,norm,joints,weights=ajuster(j,access,i,pos,norm)
 else:joints,weights=skin(i,pos)
 if i>=9:
  pos=pos*.0215+metres(bones[6][2])
 else:pos=metres(pos)
 attrs=dict(POSITION=pack(pos,bounds=True),NORMAL=pack(norm),TEXCOORD_0=pack(uv),JOINTS_0=pack(joints,'H'),WEIGHTS_0=pack(weights))
 prims.append(dict(attributes=attrs,indices=pack(indices,'I'),material=i))
ibm=[]
for i,(name,parent,p) in enumerate(bones):
 a=metres(p) if i else np.zeros(3)
 d=a-(metres(bones[parent][2]) if parent>0 else 0)
 mat=np.eye(4);mat[:3,3]=-a;ibm.append(mat.T.flatten())
 nodes.append(dict(name=name,translation=d.tolist()))
 if parent>=0:nodes[parent].setdefault('children',[]).append(i)
nodes.append(dict(name="Rex" if rex else "Anakin",mesh=0,skin=0))
doc=dict(asset=dict(version="2.0",extras=dict(credits=[x['asset']['extras'] for x in ([j] if rex else [j,s])])),scene=0,scenes=[dict(nodes=[0,len(bones)])],nodes=nodes,
 skins=[dict(joints=list(range(len(bones))),inverseBindMatrices=pack(ibm),skeleton=0)],meshes=[dict(primitives=prims)],materials=j['materials']+s['materials'],
 images=images,textures=[dict(source=i) for i in range(len(images))],bufferViews=views,accessors=acc,buffers=[dict(byteLength=len(buf))])
meta=json.dumps(doc,separators=(',',':')).encode()
meta+=b' '*(-len(meta)%4)
open(sys.argv[3],'wb').write(struct.pack('<4s4I',b'glTF',2,len(meta)+len(buf)+28,len(meta),0x4e4f534a)+meta+struct.pack('<II',len(buf),0x004e4942)+buf)
