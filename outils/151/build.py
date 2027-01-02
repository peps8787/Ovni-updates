"""Construire depuis les scripts publiés des versions 149 et 150. Aucun modèle ni profil dans le ZIP."""
import json
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ici = Path(__file__).resolve().parent
packs = ici.parents[1]/"correctifs"
parent = "150a-navette-decc68367cb6"
with ZipFile(packs/"150a-Navette.zip") as z:
    assert json.loads(z.read("manifest.json"))["id"] == parent
modifs = {
    "Front146": [('func debarquer(a):', '''var flotte151=preload("res://iska/Flotte151.gd").new()

func debarquer(a):
	if plan:
		flotte151.avancer(self)
		return''')],
    "Mission146": [('	n.visible=retour<6.', '''	n.visible=retour<6.
	if front.plan:
		a.hide()
		n.hide()
		front.flotte151.dessiner(self,t+accu)'''),
        ('for i in [armee.air[1],armee.air[2]]:', 'for i in (front.flotte151.appareils if front.plan else [armee.air[1],armee.air[2]]):'),
        ('	front.avancer(armee)', '''	var avant151=front.flotte151.vols.size()
	front.avancer(armee)
	if front.flotte151.vols.size()>avant151:
		var flotte=front.flotte151
		annoncer("Alina • %s • %s et %s"%["Débarquement" if avant151==0 else "Renforts",flotte.NOMS[flotte.vols[-2].id],flotte.NOMS[flotte.vols[-1].id]],3.)''')],
    "Scene146": [('for i in 30:', 'for i in (46 if front.plan else 30):'),
        ('for s in front.soute:\n		var c=cordes[s.rang]', '''for s in (front.soute+front.renfort if front.plan else front.soute):
		var c=cordes[s.rang+(30 if s in front.renfort else 0)]''')],
    "Direction150": [('lignes.append("Je déploie 46 renforts à %d s ou dès 24 pertes. Objectif au nord, en (0, −29)."%plan.renfort)',
                      'lignes.append(preload("res://iska/Flotte151.gd").annoncer(plan)+" Objectif au nord, en (0, −29).")')]
}
entries, fichiers = [], {}
for nom in [*modifs, "Flotte151"]:
    k = "iska/"+nom+".gd"
    if nom in modifs:
        archive = "149-Iska-Escouade.zip" if nom in ("Scene146","Front146") else "150-Iska-Navette.zip"
        with ZipFile(packs/archive) as z:
            data = z.read("payloads/"+k+".bin")
        texte = data.decode()
        for original, remplacement in modifs[nom]:
            assert texte.count(original)==1, nom
            texte = texte.replace(original, remplacement)
        old = sha256(data).hexdigest()
        data = texte.encode()
        entries.append(dict(path=k,op="legacy",old=old,normalized=old,new=sha256(data).hexdigest()))
    else:
        data = (ici/"Flotte151.gd").read_bytes()
        entries.append(dict(path=k,op="write",sha256=sha256(data).hexdigest()))
    fichiers["payloads/"+k+".bin"]=data
uid = "151-iska-"+sha256(json.dumps(entries).encode()).hexdigest()[:12]
m=dict(id=uid,requires=[parent],entries=entries,title="151 • Alina pilote la flotte sur Iska",summary="ISKA → Mon atelier → Test 3D")
fichiers["manifest.json"]=json.dumps(m,ensure_ascii=False).encode()
with ZipFile(packs/"151-Flotte-Iska.zip","w") as z:
    for nom,data in fichiers.items():
        z.writestr(ZipInfo(nom),data,compress_type=ZIP_DEFLATED)
