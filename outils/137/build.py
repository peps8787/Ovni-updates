"""Construit le ZIP 137 par-dessus les archives publiées, sans modifier la 136a."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

here = Path(__file__).resolve().parent
packs = here.parents[1] / "correctifs"
sources = {}
paths = ["ahsoka133/Corps.gd", "ahsoka133/Alliee.gd", "ahsoka135/ProgrammeCorps.gd",
         "ahsoka135/EcoleCorps.gd", "auto134/Ecole.gd", "auto134/Labo.gd",
         "atelier128/Extension.gd", "examen127/Examen.gd", "auto134/Programme.gd"]
for f in sorted(packs.glob("1[23]*.zip")):
    if not "127" <= f.name[:3] <= "136":
        continue
    with ZipFile(f) as z:
        parent = json.loads(z.read("manifest.json"))
        for e in parent["entries"]:
            p = e["path"]
            if p not in paths:
                continue
            if e["op"] == "anchor":
                assert sources[p].count(e["anchor"]) == 1, (f, p)
                sources[p] = sources[p].replace(e["anchor"], e["replacement"])
            else:
                sources[p] = z.read("payloads/" + p + ".bin").decode()
assert parent["id"] == "136a-combat-c6f2a87afe69"
base = sources.copy()


def patch(old, new, count=1):
    assert sources[p].count(old) == count, (p, old)
    sources[p] = sources[p].replace(old, new)


p = "ahsoka135/ProgrammeCorps.gd"
patch("var lignes=[]", '''var libre
var lignes=[]

func adopter(mouvement):
	libre=mouvement
	# Ne garder que le visage, les doigts, la tenue et les cheveux.
	var details=["CTRL","p:","DEF-lip","DEF-f_","DEF-thumb"]
	lignes=lignes.filter(func(l):return details.any(func(prefixe):return l[0].begins_with(prefixe)))

func duree(code):
	return libre.pistes.frappe.duree*.01 if libre else code.get("coupe",46)*.01
''')
patch("func source():", '''func source():
	if libre:return libre.source()+"\\n\\nDéplacement • "+str(trajet)''')

p = "ahsoka133/Corps.gd"
patch('phase=fposmod(phase+dt*code.get("rythme",100)*.01*clampf(vitesse*3.35,5.,15.),TAU)', '''var cadence=code.get("rythme",100)*.01*clampf(vitesse*3.35,5.,15.)
	if moteur.libre:cadence=TAU*100./moteur.libre.pistes.marche.duree*clampf(vitesse/4.,.55,1.3)
	phase=fposmod(phase+dt*cadence,TAU)''')
patch("var v=moteur.calcul(signaux)", '''var v=moteur.calcul(signaux)
	if moteur.libre:moteur.libre.jouer(v,temps,phase,mouvement,garde,f,main,signaux.hauteur)''')
patch('poser(pied,(cuisse*genou).inverse()*Quaternion(Vector3.RIGHT,.32*signaux["flex"+s]*mouvement))', '''var flex=v["DEF-shin"+s].x if moteur.libre else signaux["flex"+s]
		poser(pied,(cuisse*genou).inverse()*Quaternion(Vector3.RIGHT,.32*flex*mouvement))''')
patch("var force=attaque if main==i else 0.", '''if moteur.libre:
			bras(i,bassin*buste,v["haut"+s],v["avant"+s],v["lame"+s])
			continue
		var force=attaque if main==i else 0.''')

p = "ahsoka133/Alliee.gd"
patch("var programme={}", "var programme={}\nvar moteur_initial")
patch("if not aspect.monter():return false", 'if not aspect.monter():return false\n\tmoteur_initial=aspect.moteur')
patch("if ecole and programme:aspect.moteur=ecole.corps.moteur", '''var moteur=ecole.corps.moteur if ecole and programme else moteur_initial
	if aspect.moteur!=moteur:
		geste=-1.
		aspect.moteur=moteur''')
patch('(programme.get("coupe",46)*.01)', 'aspect.moteur.duree(programme)')

p = "ahsoka135/EcoleCorps.gd"
patch("var nombre=0", '''const Libre=preload("res://ahsoka135/Mouvement.gd")
var proposition={}
var forcee=false
var retour={}
var nombre=0''')
patch("carnet=x.carnet.slice(-30)", '''var creation
	if x.has("creation137"):
		creation=Libre.new()
		if not creation.lire(x.creation137):return
	carnet=x.carnet.slice(0,30)''')
patch("moteur=Generateur.new().ecrire(int(x.cle))", '''moteur=Generateur.new().ecrire(int(x.cle))
	if creation:moteur.adopter(creation)''')
patch('func sauver():', 'func sauver():\n\tif bloque:return false')
patch('f.store_string(JSON.stringify({"glb":Corps.SHA,"jour":dernier,"jours":jours,"cle":moteur.cle,"carnet":carnet,"code":moteur.source()}))',
      '''var donnees={"glb":Corps.SHA,"jour":dernier,"jours":jours,"cle":moteur.cle,"carnet":carnet,"code":moteur.source()}
	if moteur.libre:donnees.creation137=moteur.libre.donnees()
	f.store_string(JSON.stringify(donnees))''')
patch("func interrompre():", "func interrompre():\n\tforcee=false")
patch("if bloque or date<=dernier or not e.actif or e.verrou:return", "if bloque or (date<=dernier and not forcee) or not e.actif or e.verrou:return")
patch('var variante=moteur if essais.is_empty() else Generateur.new().ecrire(e.rng.randi_range(2,2000000000))\n\tessais.append(mesurer(variante))',
      '''var variante=moteur
	if not essais.is_empty() or not moteur.libre:
		variante=Generateur.new().ecrire(e.rng.randi_range(2,2000000000))
		var creation=Libre.new().inventer(e.rng,proposition)
		variante.adopter(creation)
	var resultat=mesurer(variante)
	if proposition and variante!=moteur:
		proposition={}
		retour={"touches":resultat.touches,"valide":resultat.ok}
		e.noter("Ahsoka • frappe Qwen essayée • %d/6 • "%resultat.touches+("admissible" if resultat.ok else "refusée"))
	essais.append(resultat)''')
patch("vainqueur.programme.cle!=moteur.cle", "vainqueur.programme!=moteur")
patch('carnet.push_front(compte)', '''if moteur.libre:
		var libre=moteur.libre
		compte+="\\nCréation libre en service • "+libre.origine+" • %d poses de frappe"%libre.pistes.frappe.poses.size()
	carnet.push_front(compte)''')
patch('var erreur=0.', '''var erreur=0.
	var balayage=INF''')
patch('var distance=INF\n\t\t\tfor i in 5:', '''var distance=INF
			var precedent
			var parcours=0.
			for i in 5:''')
patch('var seg=banc.segment(main)', '''var seg=banc.segment(main)
				if i>0:parcours+=precedent.distance_to(seg[1])
				precedent=seg[1]
				if i==4:balayage=minf(balayage,parcours)''')
patch('return {"ok":touches==6', 'return {"ok":balayage>.18 and touches==6')

p = "auto134/Ecole.gd"
patch('etat="Alina programme "+nom+" avec Qwen"', '''if nom=="Ahsoka" and (suivant%6 in [2,5]) and not corps.bloque and not corps.proposition:
		etat="Alina compose une frappe avec Qwen"
		return corps.Libre.demande(stats(nom),corps.retour)
	etat="Alina programme "+nom+" avec Qwen"''')
patch("func reponse(nom,texte):", "func reponse(nom,texte,creation=false):")
patch('evaluer(nom,candidat,"Qwen")', '''if creation:
		var frappe=corps.Libre.compiler(candidat)
		if nom=="Ahsoka" and not corps.bloque and not corps.proposition and frappe:
			corps.proposition=frappe
			noter("Ahsoka • frappe Qwen reçue • en attente du banc 3D")
		else:noter("Ahsoka • frappe Qwen refusée • poses ou dates invalides")
	else:evaluer(nom,candidat,"Qwen")''')
patch('terrain.quitter()\n\t\tif pending:sauver()', 'terrain.quitter()\n\t\tcorps.interrompre()\n\t\tif pending:sauver()', count=2)
patch('terrain.quitter()\n\t\tetat="Auto en pause', 'terrain.quitter()\n\t\tcorps.interrompre()\n\t\tetat="Auto en pause')
patch("if corps.banc:corps.interrompre()", "if corps.banc or corps.forcee:corps.interrompre()")
patch('if s.a.surchauffe():\n\t\tetat="Pause thermique"', 'if s.a.surchauffe():\n\t\tcorps.interrompre()\n\t\tetat="Pause thermique"')

p = "examen127/Examen.gd"
patch("formation.reponse(contexte.compagnon134,brut)", 'formation.reponse(contexte.compagnon134,brut,contexte.get("creation137",false))')

p = "auto134/Programme.gd"
patch("static func source(code,nom):", "static func source(code,nom,moteur=null):")
patch('if nom=="Ahsoka":lignes.append("Pas ', '''if moteur and moteur.libre:lignes.append("Vitesse %d/5 • marche créée par Alina"%code.vitesse)
	elif nom=="Ahsoka":lignes.append("Pas ''')
patch('if nom=="Ahsoka":lignes.append("Sabres ', '''if moteur and moteur.libre:lignes.append("Sabres • %s • %.2f s • reprise %.1f s"%[code.main,moteur.duree(code),code.tempo*.1])
	elif nom=="Ahsoka":lignes.append("Sabres ''')

p = "auto134/Labo.gd"
patch('for n in ["Sourire","Marche","Sabres","Garde"]:a.bouton(cours,n,lecon.bind(n))', '''for n in ["Sourire","Repos","Marche","Sabres","Garde"]:a.bouton(cours,n,lecon.bind(n))
	a.bouton(cours,"Créer de zéro",inventer,"09685e")''')
patch("func lecon(n):", '''func inventer():
	var et=ecole.corps
	if et.bloque or et.banc or et.forcee:return
	if not ecole.actif or not ecole.autorise() or not a.hors_combat.call() or a.surchauffe() or not ecole.s.diag.verifier68():return
	et.forcee=true
	et.statut="Nouvelle création demandée"
	lecon("Sabres")
	actualiser()

func lecon(n):''')
patch('type,P.source(source,selection)', 'type,P.source(source,selection,ecole.corps.moteur if selection=="Ahsoka" else null)')
patch('var coup=t/(source.coupe*.01) if cycle>=2.3', 'var duree=modele.moteur.duree(source) if selection=="Ahsoka" else source.coupe*.01\n\tvar coup=t/duree if cycle>=2.3')
patch('geste=fposmod(temps,source.tempo*.1)/(source.coupe*.01)', 'geste=fposmod(temps,source.tempo*.1)/modele.moteur.duree(source)')
patch('une par minute hors combat au maximum.', 'une séance automatique par minute hors combat au maximum.')
patch('texte.text+="Essais sur le modèle', '''texte.text+="Alina crée les poses du repos, de la garde, de la marche et de la frappe. Créer de zéro lance un nouvel essai. Code montre les poses retenues.\\n\\nEssais sur le modèle''')
patch('texte.text="Alina locale • "+str(et.moteur.lignes.size())+" instructions de mouvement\\n"', '''texte.text="Création libre • "+str(et.moteur.cle)+"\\n" if et.moteur.libre else "Programme initial\\n"''')
patch('P.source(source,"Ahsoka")','P.source(source,"Ahsoka",et.moteur)')
patch('mesure.text=theme_cours+" • programme "+str(modele.moteur.cle)', '''mesure.text=theme_cours+" • "+("création " if modele.moteur.libre else "programme ")+str(modele.moteur.cle)''')

p = "atelier128/Extension.gd"
title = 'titre.text!="CHRONOS   /   136a":\n\t\t\t\ttitre.text="CHRONOS   /   136a"'
patch(title, title.replace("136a", "137"))

# Une ancienne copie modifiée doit provoquer un refus avant toute écriture.
payloads = {"ahsoka135/Mouvement.gd": (here / "Mouvement.gd").read_bytes()}
entries = []
for p in paths:
    assert sources[p] != base[p]
    payloads[p] = sources[p].encode()
for p, data in payloads.items():
    old = sha256(base[p].encode()).hexdigest() if p in base else ""
    entries.append(dict(op="legacy", path=p, old=old, normalized=old, new=sha256(data).hexdigest()))
key = sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
manifest = dict(id="137-gestes-" + key, requires=[parent["id"]], entries=entries,
                title="137 • Alina invente les mouvements d’Ahsoka",
                summary="Rouvre Godot puis Mes compagnons → Ahsoka • Auto → École. Alina crée et teste ses propres poses.")
dest = packs / "137-Gestes-Alina.zip"
with ZipFile(dest, "w") as archive:
    archive.writestr(ZipInfo("manifest.json"), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    for p, data in payloads.items():
        archive.writestr(ZipInfo("payloads/" + p + ".bin"), data, compress_type=ZIP_DEFLATED)
print(manifest["id"], dest.name, dest.stat().st_size, sha256(dest.read_bytes()).hexdigest())

# L’installateur manuel emploie exactement le même paquet et le même journal.
if len(sys.argv) > 1:
    with ZipFile(sys.argv[1], "w") as archive:
        for name in ["Installer.gd", "Installer.tscn", "Lire.txt"]:
            contenu = (here / name).read_bytes().replace(b"__EMPREINTE__", sha256(dest.read_bytes()).hexdigest().encode())
            archive.writestr(ZipInfo("Installer-Gestes-137/" + name), contenu, compress_type=ZIP_DEFLATED)
        archive.writestr(ZipInfo("Installer-Gestes-137/Gestes.pak"), dest.read_bytes())
