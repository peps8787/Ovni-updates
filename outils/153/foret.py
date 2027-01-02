"""Construit les maillages de l'estran en mètres, par lots de matériau.
Lancer depuis ce dossier. Le fichier produit est lu une fois au chargement."""
from math import *
from random import Random
from pathlib import Path
import numpy as np, struct, zlib
rng=Random(153)
rand=rng.uniform
def V(*p):return np.array(p,float)
Y=V(0,1,0)
def R(a):return V(cos(a),0,sin(a))
def unit(v):return v/max(.00001,np.linalg.norm(v))
lots=[[] for _ in range(7)]
# base : tronc, feuille, construction, sous-bois. Lointain : tronc, feuille. Détails au sol.
def quad(i,a,b,c,d,uv=(0,0,1,1),t=1,norm=None):
    if norm is None:norm=[unit(np.cross(b-a,c-a))]*4
    u,v,U,W=uv
    for p,n,h,j in zip([a,b,c,d],norm,[u,U,U,u],[v,v,W,W]):
        lots[i].append((*p,*n,h,j,t))
def tube(path,rad,nt=8,mat=0,rough=0,tone=.8):
    side=R(0) if abs(unit(path[1]-path[0])[1])>.8 else Y
    v=0
    for i,(p,r) in enumerate(zip(path,rad)):
        axis=unit(path[min(i+1,len(path)-1)]-path[max(0,i-1)])
        ortho=unit(np.cross(axis,side));side=unit(np.cross(ortho,axis))
        ns=[side*cos(j*tau/nt)+ortho*sin(j*tau/nt) for j in range(nt)]
        ring=[p+n*r*(1+rough*(sin(j*tau*5/nt+i*.18)+.6*cos(j*tau*3/nt))) for j,n in enumerate(ns)]
        if i:
            u=max(.16,rad[0]*2)
            v2=v+np.linalg.norm(p-path[i-1])*.34
            for j in range(nt):
                q=(j+1)%nt
                quad(mat,prev[j],prev[q],ring[q],ring[j],(u*j/nt,v,u*(j+1)/nt,v2),tone*(1-.12*(1+cos(j*3.06))),[old[j],old[q],ns[q],ns[j]])
            v=v2
        old=ns;prev=ring
def box(center,sz,a=0,t=.8):
    axes=[R(a)*sz[0]/2,Y*sz[1]/2,R(a+pi/2)*sz[2]/2]
    for i in range(3):
        for k in (-1,1):
            o=center+axes[i]*k
            r=axes[(i+1)%3];s=axes[(i+2)%3]*k
            quad(2,o-r-s,o+r-s,o+r+s,o-r+s,t=t)
def card(mat,p,w,h,ang,k,tilt=0,tone=1):
    r=R(ang)*w*.5
    up=(Y*cos(tilt)+R(ang+pi/2)*sin(tilt))*h*.5
    u=.5*(k%2);v=.5*(k//2)
    uv=(u+.009,v+.009,u+.491,v+.491)
    if rng.random()<.5:uv=(uv[2],uv[1],uv[0],uv[3])
    quad(mat,p+up-r,p+up+r,p-up+r,p-up-r,uv,tone,[unit(Y*.82+R(ang+pi/2)*.28)]*4)
def bush(p,s,m=3):
    typ=rng.choice([1,1,3,3,0])
    for j in range(3):
        card(m,p+Y*s*.39,s*rand(1.1,1.56),s,j*pi/3+rand(-.25,.25),typ,rand(-.32,.32),rand(.64,1.11))
def tree(x,z,s,h,far=False):
    p=V(x,0,z);m=4 if far else 0
    r=R(rand(0,tau));lean=r*rand(1,4)
    def c(u):return p+Y*u*h+lean*u*u+r*s*.19*sin(u*6)
    tube([c(v) for v in [-.04,.01,.115,.26,.48,.67,.825,.96,1.]],np.array([1.51,1.32,1,.81,.74,.62,.47,.27,.12])*s,9 if far else 19,m,.17,rand(.65,1.05))
    if not far:
        for i in range(10):
            a=i*tau/10+rand(-.2,.2);b=R(a);f=R(a+pi*.5)*rand(-.7,.7)
            k=s*rand(1.45,2.1)
            tube([c(.23)+b*s*.46,p+b*s*.93+Y*s*1.72,p+b*k*.76+f*.42+Y*s*.6,p+b*k+f-Y*.21,p+b*k*1.33+f*2-Y*.52],[s*.27,s*.29,s*.2,s*.13,s*.035],6,m,.1)
        for i in range(23):
            b=R(rand(0,tau))
            bush(p+b*s*rand(.92,1.35),rand(.64,2.18),3)
    for j in range(7 if far else 11):
        a=j*2.399+z;arm=R(a)
        y=.48+j*(.46/(6 if far else 11))
        w=rand(.14,.28)*h
        q=c(y)+arm*w*.56+Y*w*.46
        tip=c(y)+arm*w+Y*w*rand(.77,1.26)
        tube([c(y),q,tip],[s*.46,s*.25,s*.07],5 if far else 8,m,.1)
        if not far:
            for i in range(2):
                start=q+(tip-q)*rand(.3,.86)
                end=start+R(a+rand(-1.5,1.5))*w*.47+Y*w*.31
                tube([start,end],[.18,.025],4,m)
            for i in range(3):
                start=q+(tip-q)*rand(.03,.94)
                ln=rand(2.,min(13,start[1]-.5))
                card(1,start-Y*ln*.47,rand(.7,3.8),ln,a+rand(-1.6,1.6),2,.05,rand(.55,.95))
                if i==0:
                    tube([start,start-Y*ln*.47+arm*.2,start-Y*ln],[.068,.048,.022],4,m)
        for i in range(8 if far else 13):
            b=i*2.4+j;d=R(b)*rand(.04,.44)*w
            h1=rand(.49,.86)*w
            card(m+1,tip+d+Y*w*rand(-.18,.22),h1*1.35,h1,b+pi*.5,0,rand(-1.,1.),rand(.58,1.11))
    for j in range(17):
        b=j*2.4;d=R(b)*s*rand(.6,1.4)
        l=rand(.07,.77)
        card(m+1,c(l)+d,s*rand(1.5,2.4),s*rand(1.4,3.2),b+pi/2,rng.choice([0,2,2]),rand(-.19,.17),rand(.56,.85))
    for j in range(10):
        card(m+1,c(1.)+R(j*2.4)*h*.09,h*.32,h*.27,j*2.4,0,rand(-.75,.65))
def plateforme(x,z,y,rayon):
    p=V(x,y,z)
    for i in range(20):
        a=i*tau/20;v=R(a)
        q=p+v*rayon
        box(p+v*rayon*.63,(rayon*.82,.28,rayon*.33),a,.67)
        box(q+Y*.45,(.087,1.18,.086),a,.5)
        for d in [.47,.96,-.13]:box(q+Y*d,(.085,.064,rayon*.33),a,.92)
        if i%2==0:tube([p+v*rayon*.21-Y*2.9,q-Y*.16],[.14,.105],5,2)
        if i%3==0:card(1,q-Y*1.45,2.6,3.61,a+pi/2,2,0,.8)
    for i in range(12):
        t=i*tau/12
        box(p+R(t)*rayon*.54+Y*1.32,(.16,2.59,.18),t,.83)
        box(p+R(t)*rayon*.48+Y*2.64,(rayon*.71,.16,rayon*.46),t,.68)
# Les 17 obstacles de Front146, avec les mêmes centres et les mêmes hauteurs utiles.
for x,z,s,h in [(-18,-24,1.36,26),(16,-17,1.49,32)]:
    tree(x,z,s,h)
    plateforme(x,z,8.5,4.12)
for i in [-1,1]:
    for x,z in [(19.1,-26.8),(14.9,-34.5)]:
        tube([V(x*i,-.3,z),V(x*i,6,z),V(x*i,10,z)],[.38,.29,.26],11)
        bush(V(x*i,0,z),1.44)
    x=i*5.7
    box(V(x,3,-34),(2.8,6,3.2),0,.46)
    for h in [.19,1.44,4.8,5.64,6.]:box(V(x,h,-34),(2.94,.17,3.26),0,1.05)
    for k in range(5):box(V(x-1+.5*k,3,-32.37),(.19,3.4,.15),0,.79)
    for k in range(3):card(1,V(x,5.86,-32.17),2.6,rand(1.6,2.8),k*.54,2,.1,.79)
for i in range(4):
    x=19.1 if i%2==0 else 14.9;z=4-i*7.7
    tube([V(x,-.3,z),V(x,5,z),V(x,10,z)],[.36,.32,.256],9)
    bush(V(x,0,z),2.1)
    for j in range(4):card(1,V(x,8.1,z),1.5,5.,j*.94,2,.04,.65)
for x,z in [(8.35,-22),(-8.35,-22),(11.5,-33),(-11.5,-33),(11.5,-11)]:
    p=V(x,.65,z)
    box(p,(4.17,1.47,1.39),0,.55)
    for k in range(5):
        box(p+V(-1.86+k*.93,.04,0),(.103,1.48,1.49),0,.84)
    box(p+Y*.68,(4.18,.095,1.45),0,1.02)
# Couloirs de vol libres. La forêt d'arrière-plan ne crée aucun mur dans la zone de marche.
for i in range(13):
    z=43-i*9+rand(-1.7,1.7)
    x=41.4+rand(.4,4)+sin(z*.15)*1.3
    tree(x,z,rand(1.68,3.25),rand(27,44),True)
    if i in (3,6,9,10):plateforme(x,z,rand(9,14),6)
for i in range(17):tree(rand(-12,65),rand(-79,-45),rand(1.46,3.46),rand(21,43),True)
for i in range(12):tree(rand(9,98),rand(-160,-84),rand(2.5,5.4),rand(22,56),True)
for i in range(12):tree(rand(51,80),rand(-91,50),rand(2,4.3),rand(38,60),True)
for i in range(75):
    x=rand(-15,36);z=rand(-105,-48)
    bush(V(x,-1.,z),rand(3,8.5),5)
for i in range(13):
    tree(rand(-34,-8),rand(-161,-78),rand(2,3.5),rand(24,46),True)
for i in range(160):
    z=rand(-88,55);x=rand(39,51) if i<108 else rand(3,43)
    if i>=108:z=rand(-70,-41)
    bush(V(x,-.55,z),rand(3.,7.8),5)
for i in range(52):
    z=rand(-36,10);x=rand(17.,22.)
    if min((x-16)**2+(z+17)**2,(x-19.1)**2+(z-4)**2,(x-14.9)**2+(z+3.7)**2,(x-19.1)**2+(z+11.4)**2,(x-14.9)**2+(z+19.1)**2)>9:continue
    bush(V(x,-.15,z),rand(.31,.9))
# Sous-étage continu, bordure de la baie et contreforts du pied des arbres.
for i in range(140):
    z=rand(-128,-55)
    x=rand(-33.,-8.)+max(0.,z+86.)*.6
    bush(V(x,-.29,z),rand(1.1,6.6),5)
for i in range(44):
    z=rand(-153,-55)
    x=-34.+rand(-1.,8.)+max(0.,z+85.)*.47
    p=V(x,0,z)
    for j in range(6):
        d=R(j*1.23)*rand(.91,2.4)
        bush(p+d-Y*.24,rand(.96,4.),5)
    if i%2:continue
    for j in range(4):
        nu=rand(4.5,9.)
        card(5,p+Y*(nu*.48+1.),nu*1.39,nu,j*1.48,0,rand(-.4,.4),rand(.52,.98))
for j in range(8):
    tree(-33+rand(-2,4),-115-j*7,rand(.79,2.),rand(11,28),True)
# Petits débris végétaux au contact du sable dans la zone de marche.
for i in range(2200):
    x=rand(-39,22);z=rand(-39,24)
    if abs(x)<9 and rng.random()<.74:continue
    a=rand(0,tau);r=R(a)*rand(.035,.18);k=R(a+pi/2)*rand(.009,.058)
    p=V(x,.018,z)
    quad(6,p-r,p-k+Y*rand(.002,.047),p+r,p+k,t=rand(.28,.92),norm=[Y]*4)
with open('iska/nacre153/foret.dat','wb') as f:
    for lot in lots:
        a=np.array(lot,dtype='<f4')
        b=zlib.compress(a.tobytes(),8)
        f.write(struct.pack('<II',len(a),len(b)));f.write(b)
        print(len(a)//2,'triangles',len(b))
