"""Étendre seulement la plage classique et ses plans locaux après la 155."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ici = Path(__file__).resolve().parent
packs = ici.parents[1] / "correctifs"
archive = packs / "156-Iska-Littoral.zip"
parent = packs / "155-Alina-Relais.zip"
plage154 = packs / "154-Iska-Groq.zip"
equipe149 = packs / "149-Iska-Escouade.zip"
maillage = "iska/nacre153/foret156.dat"
fichiers = {maillage: (ici / "foret156.dat").read_bytes()}
entrees = [dict(path=maillage, op="write", sha256=sha256(fichiers[maillage]).hexdigest())]


def adapter(source, chemin, changements):
    with ZipFile(source) as z:
        avant = z.read("payloads/" + chemin + ".bin")
    texte = avant.decode()
    for ancien, nouveau in changements:
        if ancien not in texte:
            raise ValueError(f"{chemin} : fragment absent {ancien!r}")
        texte = texte.replace(ancien, nouveau)
    fichiers[chemin] = texte.encode()
    h = sha256(avant).hexdigest()
    entrees.append(dict(path=chemin, op="legacy", old=h, normalized=h,
                        new=sha256(fichiers[chemin]).hexdigest()))


adapter(plage154, "iska/Front146.gd", [
    ("var POSTE=Vector3(0,0,-101)", """# Mètres depuis le centre de la plage. Les opérations utilisent leur propre carte.
const CAP=150.
const LISIERE=-39.
const PORTE=-163.
const ALLEE=3.9
var POSTE=Vector3(0,0,PORTE)"""),
    ("-37. if plan.has(\"operation\") else -48.,37. if plan.has(\"operation\") else 48.",
     "-37. if plan.has(\"operation\") else -CAP,37. if plan.has(\"operation\") else CAP"),
    ("else -105.,24.", "else PORTE-4.,24."),
    ("and z < -39.:", "and z < LISIERE:"),
    ("var largeur=3.9+43.1*clampf((z+49.)/10.,0.,1.)",
     "var largeur=ALLEE+8.*clampf((z-LISIERE+7.)/7.,0.,1.)"),
])
adapter(plage154, "iska/Mission146.gd", [
    ("suivant.x=clampf(suivant.x,-34.,34.)",
     """var limite=34. if front.plan.has("operation") else Front.CAP-4.
		suivant.x=clampf(suivant.x,-limite,limite)"""),
    ("else -105.,22.", "else Front.PORTE-4.,22."),
    ("suivant.z>=-39. or absf(suivant.x)<3.9",
     "suivant.z>=Front.LISIERE or absf(suivant.x)<Front.ALLEE"),
])
# Le calcul de chemin reste sur le sable. L'allée droite n'a pas d'obstacles.
adapter(equipe149, "iska/Equipe149.gd", [
    ("grille.region=Rect2i(-36,-37,73,61)", """var bord=36 if m.front.plan.has("operation") else int(m.front.CAP)
	grille.region=Rect2i(-bord,-37,bord*2+1,61)"""),
    ("roundi(p.x),-36,36", "roundi(p.x),grille.region.position.x,grille.region.end.x-1"),
    ("var direction=but-p", """if not m.front.plan.has("operation"):
		var seuil=m.front.LISIERE
		if but.z<seuil:
			but.x=clampf(but.x,-3.3,3.3)
			if p.z>=seuil and absf(p.x)>3.5:but=Vector3(0,0,seuil+2.)
		elif p.z<seuil:
			but=Vector3(0,0,seuil+1.)
	var direction=but-p"""),
])
adapter(plage154, "iska/Direction150.gd", [("Porte de la ville (0, −101)", "Porte de la ville (0, −163)")])
adapter(plage154, "iska/nacre153/Rivage.gdshader", [
    ("42.,55.,abs(q.x)", "149.,162.,abs(q.x)"),
    ("40.,51.,abs(q.x)", "147.,158.,abs(q.x)"),
])
adapter(plage154, "iska/nacre153/Rendu.gd", [
    ("foret154.dat", "foret156.dat"),
    ("sol.mesh = sol.mesh.duplicate()", """sol.mesh = sol.mesh.duplicate()
	# Étendre le plan sous la caméra sans changer l'échelle des textures en mètres.
	sol.mesh.size=Vector2(920,800)"""),
    ("var p=Vector3(rng.randf_range(47.,53.),0,rng.randf_range(-95.,26.))",
     """var cote=1. if i%2 else -1.
			var p=Vector3(cote*rng.randf_range(16.,150.),0,rng.randf_range(-46.,-41.))"""),
    ("if i<18:p=Vector3((1. if i%3 else -1.)*rng.randf_range(7.,32.),0,(-46. if i%2 else -73.)+rng.randf_range(-3.,3.))",
     "if i<30:p=Vector3(cote*rng.randf_range(7.,10.),0,rng.randf_range(-158.,-48.))"),
])
adapter(parent, "iska/Plage.gd", [
    ("centre.x=clampf(centre.x,-51.,51.)", """var nacre=$Littoral.visible
	centre.x=clampf(centre.x,-153. if nacre else -51.,153. if nacre else 51.)"""),
    ("centre.z,-108.,40.", "centre.z,-170. if nacre else -108.,40."),
    ("124. if en_plan else 88.", "(224. if $Littoral.visible else 124.) if en_plan else 88."),
    ("$Littoral.visible=not campagne", """$Littoral.visible=not campagne
	if campagne and not combat:
		if en_plan:distance=minf(distance,124.)
		placer()"""),
    ('"objectif_xz":[0,-29]', '"objectif_xz":[0,-163]'),
    ('"version_jeu":"155"', '"version_jeu":"156"'), ("ATELIER  155", "ATELIER  156"),
])
with ZipFile(parent) as z:
    prerequis = json.loads(z.read("manifest.json"))["id"]
identifiant = "156-iska-" + sha256(b"".join(fichiers.values())).hexdigest()[:12]
manifeste = dict(id=identifiant, requires=[prerequis], entries=entrees,
                 title="156 • Iska • Plage de Nacre",
                 summary="300 m de plage et 124 m de forêt jusqu’à la porte. Fermer puis rouvrir le projet Godot.")
with ZipFile(archive, "w") as z:
    for nom, donnees in fichiers.items():
        z.writestr(ZipInfo("payloads/" + nom + ".bin"), donnees, compress_type=ZIP_DEFLATED)
    z.writestr(ZipInfo("manifest.json"), json.dumps(manifeste, ensure_ascii=False).encode(), compress_type=ZIP_DEFLATED)
print(identifiant, archive.name, archive.stat().st_size)
