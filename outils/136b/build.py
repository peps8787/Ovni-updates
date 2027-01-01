"""Reconstituer les scripts publiés, puis produire un ZIP pour Mise facile."""
import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / 'correctifs'
ECOLE = 'auto134/Ecole.gd'
LABO = 'auto134/Labo.gd'
COMBAT = 'auto134/EssaisCombat.gd'
ALLIEE = 'ahsoka133/Service.gd'
EXAMEN = 'examen127/Examen.gd'
VUE = 'examen127/Vue.gd'
EXT = 'atelier128/Extension.gd'


def base_136a():
    sources = {}
    for path in sorted(PACKS.glob('1*.zip')):
        if not '127-' <= path.name <= '136a-Essais-Combat.zip':
            continue
        with ZipFile(path) as archive:
            manifest = json.loads(archive.read('manifest.json'))
            for entry in manifest['entries']:
                p = entry['path']
                if p not in (ECOLE, LABO, COMBAT, ALLIEE, EXAMEN, VUE, EXT):
                    continue
                if entry['op'] == 'anchor':
                    old = entry['anchor']
                    assert sources[p].count(old) == 1, (path, p, old)
                    sources[p] = sources[p].replace(old, entry['replacement'])
                else:
                    sources[p] = archive.read('payloads/' + p + '.bin').decode()
    assert manifest['id'].startswith('136a-combat-')
    return sources, manifest['id']


def changements(base):
    entries = []
    sources = base.copy()

    def patch(path, old, new):
        # Depart.gd cherche chaque ancre sur le disque avant de remplacer en mémoire.
        assert base[path].count(old) == sources[path].count(old) == 1, (path, old)
        assert new and new not in sources[path], (path, new)
        sources[path] = sources[path].replace(old, new)
        entries.append(dict(op='anchor', path=path, anchor=old, replacement=new))

    def bloc(path, debut, fin, new):
        source = base[path]
        i = source.index(debut)
        patch(path, source[i:source.index(fin, i)], new.rstrip() + '\n\n')

    # Le service 127 reste propriétaire de l'accès, des requêtes et de STOP.
    bloc(EXAMEN, 'func autorise():', 'func ouvrir():', '''func motif_acces():
	if not is_instance_valid(diag):return "CHRONOS en cours de démarrage"
	if diag.verrou:return "Guardian verrouillé"+(" • "+diag.raison if diag.raison else "")
	if not diag.actif:return "CHRONOS désactivé"
	if not diag.ouvert60():return "Moteur de CHRONOS indisponible"
	if diag.prive79:return "Salon privé ouvert"
	if not is_instance_valid(a):return "Laboratoire d’Alina indisponible"
	if a.ferme:return "Laboratoire d’Alina fermé"
	if a.memoire.bloque:return "Mémoire d’Alina bloquée"+(" • "+a.memoire.alerte if a.memoire.alerte else "")
	return ""

func autorise():
	return motif_acces()==""''')

    # Depuis la 136, cycle() ne lance que des propositions de l'école.
    # Marquer aussi le contrôle du relais et du profil, avant la création du contexte.
    patch(EXAMEN, 'func attente():', '''var requete_ecole=false

func etat_cartes():
	return "Création en pause" if g.pause else etat

func attente(ecole=false):''')
    patch(EXAMEN, 'if g.pause:return "Création en pause"',
          'if g.pause and not ecole:return "Création en pause"')
    patch(EXAMEN, 'if a.cle_i=="" or not a.auto121i:return "Termux déconnecté • Relais Termux → Réactiver tout"',
          '''if ecole and a.cle_i=="":return "Relais Termux non associé"
	if ecole and not a.auto121i:return "Connexion automatique à Termux désactivée"
	if a.cle_i=="" or not a.auto121i:return "Termux déconnecté • Relais Termux → Réactiver tout"''')
    patch(EXAMEN, 'return "Cartes en pause • "+str(a.get("etat_lien121i"))',
          'return ("Relais Termux • " if ecole else "Cartes en pause • ")+str(a.get("etat_lien121i"))')
    patch(EXAMEN, 'var raison=attente()', '''var ecole=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
	var raison=attente(requete_ecole if is_instance_valid(req) else is_instance_valid(ecole))''')
    patch(EXAMEN, '''var ecole136=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
	if not is_instance_valid(ecole136) or not ecole136.pret():''', 'if not is_instance_valid(ecole) or not ecole.pret():')
    patch(EXAMEN, 'commande130k=false # priorité école', 'commande130k=false\n\trequete_ecole=true')
    patch(EXAMEN, 'func annuler():', 'func annuler():\n\trequete_ecole=false')
    patch(EXAMEN, 'a!=diag.atelier109 or attente() or association',
          'a!=diag.atelier109 or attente(requete_ecole) or association')
    patch(EXAMEN, 'association=""\n\tif not d.get("choices")',
          'association=""\n\trequete_ecole=false\n\tif not d.get("choices")')
    patch(EXAMEN, '''		annuler()
		prochain=0
		etat="Création en pause" if g.pause else "Reprise"''', '''		if not requete_ecole:
			annuler()
			etat="Création en pause" if g.pause else "Reprise"''')
    patch(VUE, 'etat.text=service.etat', 'etat.text=service.etat_cartes()')
    patch(EXT, 'g.cartes.size()+s.etat.left(70)', 'g.cartes.size()+s.etat_cartes().left(70)')

    # Une seule décision pour l'interface, le calcul local et les programmes en jeu.
    bloc(ECOLE, 'func autorise():', 'func code(nom):', (HERE / 'Etat.gdpart').read_text())
    patch(ECOLE, '''	if not is_instance_valid(s) or not s.autorise():
		terrain.quitter()
		if pending:sauver()
		return''', '''	if not is_instance_valid(s) or not s.autorise():
		suspendre_essais(blocage())
		return''')
    bloc(ECOLE, '\tif verrou:\n\t\tterrain.quitter()', '\tif not s.a.hors_combat.call():', '''	var raison=blocage()
	if raison:
		suspendre_essais(raison)
		return''')
    patch(ECOLE, 'etat="Pause thermique"', 'etat=motif_thermique()')
    patch(ECOLE, 'if maintenant>=prochain and s.diag.verifier68():', '''if maintenant>=prochain:
		if not s.diag.verifier68():
			raison=blocage()
			suspendre_essais(raison if raison else "Contrôle Guardian refusé")
			return''')
    bloc(ECOLE, '\tif is_instance_valid(s.req) and s.contexte.has("compagnon134"):', 'func noter_pas(', '''	if corps.bloque:
		etat="École d’Ahsoka • "+corps.statut+" • essais tactiques locaux actifs"
	elif programmes.size()<3:
		for nom in P.NOMS:
			if not programmes.has(nom):
				etat="Essais locaux actifs • "+nom+" sans programme validé • nouvel essai automatique"
				break
	elif get_tree().paused:
		etat="Essais locaux actifs • séance de mouvements suspendue par la pause du jeu"
	else:
		etat="Essais locaux actifs • "+etat_qwen()''')
    patch(LABO, 'if v else "En préparation")', 'if v else ("En préparation" if ecole.autorise() else "En attente"))')
    patch(LABO, 'texte.text="Le premier essai démarre automatiquement hors combat quand l’atelier est actif."',
          '''texte.text="Premier programme en attente de validation hors combat." if ecole.autorise() else ecole.blocage()''')
    patch(LABO, 'var duo=ecole.s.g.studio131.mesures132.get("ahsoka",{})',
          '''var studio=ecole.s.g.get("studio131") if is_instance_valid(ecole.s) and ecole.s.g else null
		var duo=studio.mesures132.get("ahsoka",{}) if studio else {}''')

    # Les essais en combat ont besoin de l'alliée même quand les cartes sont en pause.
    patch(ALLIEE, 'or not s.autorise() or s.g.pause:', 'or not s.autorise():')
    bloc(ECOLE, 'func en_combat():', 'func _physics_process(dt):', (HERE / 'Combat.gdpart').read_text())
    patch(COMBAT, '''	if not e.en_combat() or not e.programmes.has(NOM):
		candidat.clear()
		return "Combat • essais en attente"''', '''	var raison=e.motif_combat()
	if raison or not e.programmes.has(NOM):
		candidat.clear()
		return "Combat • "+(raison if raison else "Premier programme d’Ahsoka à préparer hors combat")''')
    patch(COMBAT, 'if fps<SEUIL:ralentir(t)', '''if fps<SEUIL:
		ralentir(t)
		return "Combat • %d FPS • minimum %d FPS"%[fps,SEUIL]''')
    patch(COMBAT, 'return "Combat • pause thermique"', 'return "Combat • "+e.motif_thermique()')
    titre = 'titre.text!="CHRONOS   /   136a":\n\t\t\t\ttitre.text="CHRONOS   /   136a"'
    patch(EXT, titre, titre.replace('136a', '136b'))
    return entries


def construire():
    base, parent = base_136a()
    entries = changements(base)
    key = hashlib.sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
    manifest = dict(id='136b-ecole-'+key, requires=[parent], entries=entries,
                    title='136b • École indépendante de la pause des cartes',
                    summary='Ahsoka continue ses essais quand les cartes sont en pause. Rouvre Godot puis Mes compagnons → Ahsoka • Auto pour voir le motif d’un arrêt.')
    dest = PACKS / '136b-Ecole-Alina.zip'
    with ZipFile(dest, 'w') as archive:
        archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    print(manifest['id'], hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == '__main__':
    construire()
