"""Depuis la racine du dépôt, python3 outils/137/build.py."""
import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
PROG = "auto134/Programme.gd"
ECOLE = "auto134/Ecole.gd"
LABO = "auto134/Labo.gd"
ALLIEE = "ahsoka133/Alliee.gd"
EXT = "atelier128/Extension.gd"


def base_136c():
    sources = {}
    for path in sorted(PACKS.glob("1*.zip")):
        if not "127-" <= path.name <= "136c-Essais-Alina.zip":
            continue
        with ZipFile(path) as archive:
            manifest = json.loads(archive.read("manifest.json"))
            for entry in manifest["entries"]:
                p = entry["path"]
                if p not in (PROG, ECOLE, LABO, ALLIEE, EXT):
                    continue
                if entry["op"] == "anchor":
                    old = entry["anchor"]
                    assert sources[p].count(old) == 1, (path, p, old)
                    sources[p] = sources[p].replace(old, entry["replacement"])
                else:
                    sources[p] = archive.read("payloads/" + p + ".bin").decode()
    assert manifest["id"].startswith("136c-essais-")
    return sources, manifest["id"]


def changements(base):
    entries = []
    sources = base.copy()

    def patch(path, old, new):
        assert base[path].count(old) == sources[path].count(old) == 1, (path, old)
        assert new and new not in sources[path], (path, new)
        sources[path] = sources[path].replace(old, new)
        entries.append(dict(op="anchor", path=path, anchor=old, replacement=new))

    # Les carnets de la 136c n'ont pas de champ tactiques.
    patch(PROG, 'static func valide(code):\n\tif not code is Dictionary or code.size()!=DOMAINE.size():return false',
          (HERE / 'Tactiques.gdpart').read_text() + '\n' + '''static func valide(code):
	if not code is Dictionary or code.size()!=DOMAINE.size()+int(code.has("tactiques")):return false
	if not tactiques_valides(code.get("tactiques",[])):return false''')
    patch(PROG, 'return "\\n".join(lignes)', 'return instructions(code,nom)+"\\n".join(lignes)')
    patch(PROG, '"approches":impacts,"secours":aide', '"situations":situations(code,nom),"approches":impacts,"secours":aide')
    patch(PROG, 'var schema={"type":"object"', 'props.tactiques=schema_tactiques()\n\tvar schema={"type":"object"')
    patch(PROG, 'Retourne seulement le JSON conforme.',
          'Compose au plus trois tactiques ordonnées, une par condition. Portee = distance maximale de la cible en mètres. '
          'Pour blocage après six pas bloqués et reprise entre deux attaques à deux mètres au plus, choisis inverser (changer de flanc) ou reculer. '
          'Pour renfort (Alina à 65 PV ou moins), utilise secourir. Conserve les situations réussies. Retourne seulement le JSON conforme.')
    patch(PROG, '"max_tokens":250', '"max_tokens":320')

    patch(ECOLE, 'resultats[nom]=b\n\tfor k in x.faits:', '''v.code=P.normaliser(v.code)
		resultats[nom]=b
	for k in x.faits:''')
    patch(ECOLE, 'var b=P.tester(candidat,nom)\n\tvar v=programmes.get(nom,{})',
          'var b=P.tester(candidat,nom)\n\tif b:candidat=P.normaliser(candidat)\n\tvar v=programmes.get(nom,{})')
    # Le score historique reste prioritaire et chaque décision validée est protégée.
    patch(ECOLE, 'var motif=""\n\tif not b:', '''var avant=resultats.get(nom,{}).get("situations",[])
	var motif=""
	if not b:''')
    patch(ECOLE, 'elif v and v.code==candidat:motif="identique"', '''elif v and v.code==candidat:motif="identique"
	elif P.perte(avant,b.situations):motif="régression • "+P.perte(avant,b.situations)''')
    patch(ECOLE, 'elif v and b.points==note and origine!="Qwen":',
          'elif v and b.points==note and b.situations.size()==avant.size() and (origine!="Qwen" or v.code.get("tactiques",[])!=candidat.get("tactiques",[])):')
    patch(ECOLE, 'noter("%s • %s • v%d retenue • 3/3 • %s"%[nom,origine,version,comparaison])', '''comparaison+=" • décisions %d/%d"%[b.situations.size(),P.CAS.size()]
	if v:
		for cas in b.situations:
			if cas not in avant:comparaison+=" • + "+cas
	noter("%s • %s • v%d retenue • 3/3 • %s"%[nom,origine,version,comparaison])''')
    source = base[ECOLE]
    patch(ECOLE, source[source.index('func chercher(nom):'):source.index('func pret():')],
          (HERE / 'Recherche.gdpart').read_text() + '\n')

    # Les acteurs gardent leurs propres contrôles de collision, de tir et de soin.
    patch(ECOLE, 'var action=P.decider(P.regles(programme,nom),c.vie,d,dist,ligne or n.repetitions>3)',
          'var action=P.agir(programme,nom,c.vie,d,dist,ligne or n.repetitions>3,n.repetitions,n.cadence)')
    patch(ECOLE, 'if action=="flanc":\n\t\t\tvar gauche=programme.flanc=="gauche"',
          '''if action in ["flanc","inverser"]:
			var gauche=programme.flanc=="gauche"
			if action=="inverser":gauche=not gauche''')
    patch(ALLIEE, 'consigne=Programme.decider(Programme.regles(programme,"Ahsoka"),c.vie,distance,p.distance_to(u.global_position),repetitions>3)',
          'consigne=Programme.agir(programme,"Ahsoka",c.vie,distance,p.distance_to(u.global_position),repetitions>3,repetitions,cadence,geste>=0.)')
    patch(ALLIEE, 'if consigne=="flanc":but=p+face.rotated(Vector3.UP,cote*tr.detour)*tr.contour',
          '''if consigne=="inverser":cote=-cote
			if consigne in ["flanc","inverser"]:but=p+face.rotated(Vector3.UP,cote*tr.detour)*tr.contour
			elif consigne=="reculer":but=p-face*1.1''')

    # Afficher les programmes de chacun, sans charger l'inspecteur d'os des autres.
    patch(LABO, 'for b in etudes:b.visible=nom=="Ahsoka"', 'for b in etudes:b.visible=nom=="Ahsoka" or b.text=="Code"')
    patch(LABO, 'if selection!="Ahsoka" or not is_instance_valid(modele):return\n\tif origine:basculer_pose()',
          'if n!="Code" and (selection!="Ahsoka" or not is_instance_valid(modele)):return\n\tif origine:basculer_pose()')
    patch(LABO, 'titre.text="Alina   /   Ahsoka    •    "+page', 'titre.text="Alina   /   "+selection+"    •    "+page')
    patch(LABO, 'elif page=="Code":\n\t\ttexte.text="Alina locale • "', '''elif page=="Code":
		if selection!="Ahsoka":
			texte.text=P.source(source,selection) if source else "Programme en attente"
			return
		texte.text="Alina locale • "''')
    patch(LABO, r'%.1f m • rappel et secours validés\n\n%s\n%s"%[bilan.approches,bilan.metres,type,P.source(source,selection)]',
          r'''%.1f m • rappel et secours validés\nDécisions simulées • %d/%d"%[bilan.approches,bilan.metres,bilan.situations.size(),P.CAS.size()]
	texte.text+="\n\n%s\n%s"%[type,P.source(source,selection)]''')
    titre = 'titre.text!="CHRONOS   /   136c":\n\t\t\t\ttitre.text="CHRONOS   /   136c"'
    patch(EXT, titre, titre.replace('136c', '137'))
    return entries


def construire():
    base, parent = base_136c()
    entries = changements(base)
    key = hashlib.sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
    manifest = dict(id='137-tactiques-'+key, requires=[parent], entries=entries,
                    title='137 • Alina invente des tactiques pour ses trois compagnons',
                    summary='Rouvre Godot puis Mes compagnons → Ahsoka • Auto. Choisis Ahsoka, B2 ou 212 pour consulter Code et les six décisions simulées.')
    dest = PACKS / '137-Tactiques-Alina.zip'
    with ZipFile(dest, 'w') as archive:
        archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    print(manifest['id'], hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == '__main__':
    construire()
