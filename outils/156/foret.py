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
def tree(x,z,s,h,far=False,fond=False):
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
        for i in range(4 if fond else 8 if far else 13):
            b=i*2.4+j;d=R(b)*rand(.04,.44)*w
            h1=rand(.49,.86)*w
            card(m+1,tip+d+Y*w*rand(-.18,.22),h1*1.35,h1,b+pi*.5,0,rand(-1.,1.),rand(.58,1.11))
    for j in range(7 if fond else 17):
        b=j*2.4;d=R(b)*s*rand(.6,1.4)
        l=rand(.07,.77)
        card(m+1,c(l)+d,s*rand(1.5,2.4),s*rand(1.4,3.2),b+pi/2,rng.choice([0,2,2]),rand(-.19,.17),rand(.56,.85))
    for j in range(6 if fond else 10):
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
# Le front de la 154 se prolonge sur les deux ailes. La ligne des troncs
# et les racines restent en retrait du rectangle de marche et de l'allée.
recul=62
for side in [-1,1]:
    # Retour des deux caps après la limite de marche à 150 m.
    for j in range(10):
        z=22-j*10+rand(-2,2)
        x=side*rand(158,167)
        tree(x,z,rand(1.7,3.2),rand(22,42),True)
        for k in range(8):
            bush(V(side*rand(155,164),-.23,z+rand(-5,5)),rand(1.,5.),5)
    # Trois plans de végétation le long du sable. Les plateformes de la
    # 153 restent à l'extérieur des couloirs de vol de la 154.
    for j in range(15):
        x=side*(21+j*9.5+rand(-2,2))
        z=-48+2.7*sin(x*.103)+rand(-1.,1.)
        tree(x,z,rand(1.7,2.7),rand(23,39),True)
        if j in (3,10):plateforme(x,z,rand(9,14),6)
        for k in range(11):
            bush(V(x+rand(-5,5),-.21,z+rand(-2,1.3)),rand(1.4,5.4),5)
        for k in range(2):
            h=rand(26,52)
            tree(x+rand(-7,7),-62-k*22+rand(-5,5),rand(1.9,3.6),h,True,True)
    # Le sentier conserve sa largeur. Les étages se succèdent jusqu'à la porte.
    for j in range(19):
        z=-49-j*6
        x=side*(11+2*sin(.19*z)+rand(0,3))
        tree(x,z,rand(.68,1.3),rand(15.,26.),True)
        if j>=6:
            tree(side*rand(22,44),z+rand(-3,3),rand(1.3,2.8),rand(25,46),True,True)
        for k in range(15):
            bush(V(side*rand(8,27),-.21,z+rand(-3,3)),rand(1.2,4.7),5)
        for k in range(7):
            a=rand(0,tau)
            tube([V(x,2,z),V(x,.64,z)+R(a)*1.32,V(x,-.1,z)+R(a)*2.8],[.56,.37,.09],5,4,.09)
        for k in range(4):
            card(5,V(x+rand(-3,3),8,z),1.6,rand(6,14),rand(0,tau),2,.05,.79)
    for j in range(11):
        tree(side*rand(29,78),rand(-155,-95)-recul,rand(1.,2.),rand(21,46),True,True)
    debut_ville=len(lots[2])
    # Porte à voussoirs et tours à gradins, puis silhouette urbaine.
    box(V(side*32,5,-104),(48,10,3),0,1.12)
    for x,z,h,r in [(8,-104,17,3.8),(24,-106,13,3.),(15,-124,23,5.),(36,-137,28,5.)]:
        p=V(side*x,0,z)
        tube([p+Y*i for i in [0,h*.66,h*.72,h,h+.5,h+1,h+1.6,h+3,h+4,h+5]],
             [r,r,r*.79,r*.79,r*.96,r*.98,r*.93,r*.78,r*.48,.04],20,2,0,1.19)
        for y in [1.,h*.65,h-1.6,h]:
            tube([p+Y*y,p+Y*(y+.45)],[r*1.04,r*1.05],20,2,0,.62)
        for k in range(14):
            box(p+R(k*tau/14)*r+Y*6,(.43,3,.94),k*tau/14,.22)
    for j in range(11):
        x=side*rand(5,48)
        h=rand(7,22)
        box(V(x,h*.5,-136+rand(-6,6)),(rand(5,9),h,9),0,rand(.7,1.3))
    for i in range(debut_ville,len(lots[2])):
        x,y,z,*reste=lots[2][i]
        lots[2][i]=(x,y,z-recul,*reste)
for j in range(24):
    a=j*pi/24;b=(j+.98)*pi/24
    def arc(t,r,z):return V(r*cos(t),6+r*sin(t),z-recul)
    for z in [-105,-102]:
        quad(2,arc(a,4.6,z),arc(b,4.6,z),arc(b,6,z),arc(a,6,z),t=1.18)
    for r in [4.6,6]:
        quad(2,arc(a,r,-105),arc(b,r,-105),arc(b,r,-102),arc(a,r,-102),t=.88)
# Petits galets allongés le long de la laisse de mer.
for j in range(1050):
    x=rand(-155,155)
    p=V(x,.011,25.8+1.3*sin(x*.13)+rand(-2,1.1))
    w=rand(.018,.12)
    tube([p-Y*.02,p+Y*w*.27,p+Y*w*.43],[w,w*.79,.01],5,6,0,rand(.49,1.))
# Petits débris végétaux au contact du sable dans la zone de marche.
for i in range(4900):
    x=rand(-152,152);z=rand(-39,24)
    if abs(x)<9 and rng.random()<.74:continue
    a=rand(0,tau);r=R(a)*rand(.035,.18);k=R(a+pi/2)*rand(.009,.058)
    p=V(x,.018,z)
    quad(6,p-r,p-k+Y*rand(.002,.047),p+r,p+k,t=rand(.28,.92),norm=[Y]*4)
# La vue Plan embrasse maintenant les deux flancs derrière l'allée.
# Continuer la canopée du fond avec des houppiers simplifiés dans les lots 4 et 5.
for side in [-1,1]:
    for j in range(15):
        for k in range(9):
            x=side*(40+j*14+rand(-5,5))
            z=-98-14*k+rand(-5,5)
            if j<2 and z< -155:continue
            base=V(x,-.3,z)
            h=rand(19,34)+4*sin(.055*x+.08*z)
            tube([base,base+Y*h],[1.9,.68],5,4,.09,.75)
            for n in range(6):
                a=2.4*n+k
                p=base+Y*(h+rand(-4,4))+R(a)*rand(1,7)
                card(5,p,rand(18,27),rand(16,23),a,0,rand(.6,1.48),rand(.58,.93))
            bush(base,rand(7,13),5)
    for j in range(10):
        for k in range(3):
            p=V(side*(177+14*k+rand(-4,4)),0,15-j*12+rand(-4,4))
            h=rand(18,36)
            tube([p-Y,p+Y*h],[2.1,1.],5,4,.11,.73)
            for n in range(9):
                a=2.4*n+j
                card(5,p+Y*(h+rand(-5,5))+R(a)*rand(1,9),19,17,a,0,rand(-1.5,1.5),rand(.58,.93))
            bush(p,rand(5,11),5)
with open(Path(__file__).with_name("foret156.dat"),'wb') as f:
    for lot in lots:
        a=np.array(lot,dtype='<f4')
        b=zlib.compress(a.tobytes(),8)
        f.write(struct.pack('<II',len(a),len(b)));f.write(b)
        print(len(a)//2,'triangles',len(b))
