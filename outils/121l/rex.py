"""Adapter l'armure Sketchfab aux 13 transformations du Pantin V188."""
import numpy as np
from scipy.spatial.transform import Rotation

def align(a,b):
    return Rotation.align_vectors([np.array(b)/np.linalg.norm(b)],[np.array(a)/np.linalg.norm(a)])[0].as_matrix()

def ajuster(j,access,i,pos,norm):
    p=pos[:,[0,2,1]]*[1,-1,1]*.00028
    n=norm[:,[0,2,1]]*[1,-1,1]
    a=j['meshes'][i]['primitives'][0]['attributes']
    num=access(a['JOINTS_0'])
    noms=[j['nodes'][k]['name'].lower() for k in j['skins'][0]['joints']]
    w=access(a['WEIGHTS_0']).astype(float)
    xyz=np.zeros_like(p)
    normal=np.zeros_like(p)
    ids=np.zeros_like(num)
    for k in np.unique(num):
        name=noms[k]
        m,l=np.where(num==k)
        x=p[m].copy()
        r=np.eye(3)
        sign=1 if '_l_' in name or name.startswith('left') else -1
        off=int(sign>0)*2
        if i in (4,5,6) or 'head' in name:g=1
        elif i==8 or any(key in name for key in ('forearm','ulna','hand','finger','wrist','elbow')):
            g=7+off
            r=align([.18*sign,-.16,.31],[0,-.37,.024])
            x=(x-[.4*sign,1.41,.006])@r.T+[.279*sign,1.208,.025]
        elif 'bicep' in name or 'deltoid' in name or 'armpit' in name or 'upperarm' in name or 'arm_phys' in name or 'armroll' in name:
            g=6+off
            r=align([.143*sign,-.28,.006],[.027*sign,-.331,.025])
            x=(x-[.4*sign,1.41,.006])@r.T+[.279*sign,1.208,.025]
        elif i in (1,2) or 'pelvis' in name:g=12
        elif 'foot' in name or 'toe' in name or 'ankle' in name:g=10+off//2
        elif 'calf' in name or 'knee' in name:g=3+off
        elif 'thigh' in name or 'leg' in name or 'hips' in name:g=2+off
        else:g=0
        if i==1:
            x[:,0]*=.83
        if g not in (6,7,8,9):
            x[:,1]=(x[:,1]-.006)*.985
            if g in (2,3,4,5,10,11):
                x[:,0]-=np.clip(1.-x[:,1],0.,1.)*.071*sign
                x[:,2]+=np.clip(.6-x[:,1],0.,.6)*.085
        weight=w[m,l,None]
        # Les emplacements JOINTS de poids nul peuvent dupliquer le premier.
        np.add.at(xyz,m,x*weight)
        np.add.at(normal,m,n[m]@r.T*weight)
        ids[m,l]=1+g
    return xyz,normal/np.maximum(np.linalg.norm(normal,axis=1)[:,None],1e-8),ids,w
