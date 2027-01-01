"""Construit les ancrages de la 136c à partir de la distribution 136b."""
import hashlib
import json
import runpy
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / 'correctifs'
EXAMEN = 'examen127/Examen.gd'
ECOLE = 'auto134/Ecole.gd'
LABO = 'auto134/Labo.gd'
EXT = 'atelier128/Extension.gd'


def base_136b():
    sources, parent = runpy.run_path(str(HERE.parent / '136b/build.py'))['base_136a']()
    with ZipFile(PACKS / '136b-Ecole-Alina.zip') as archive:
        manifest = json.loads(archive.read('manifest.json'))
    assert manifest['requires'] == [parent]
    for e in manifest['entries']:
        path, old = e['path'], e['anchor']
        assert sources[path].count(old) == 1, (path, old)
        sources[path] = sources[path].replace(old, e['replacement'])
    return sources, manifest['id']


def changements(base):
    entries = []
    sources = base.copy()

    def patch(path, old, new):
        assert base[path].count(old) == sources[path].count(old) == 1, (path, old)
        assert new and new not in sources[path], (path, new)
        sources[path] = sources[path].replace(old, new)
        entries.append(dict(op='anchor', path=path, anchor=old, replacement=new))

    def bloc(path, debut, fin, fichier):
        source = base[path]
        i = source.index(debut)
        patch(path, source[i:source.index(fin, i)], (HERE / fichier).read_text().rstrip() + '\n\n')

    bloc(EXAMEN, 'func occupe():', 'func cycle():', 'Occupation.gdpart')
    bloc(ECOLE, 'func etat_qwen():', 'func code(nom):', 'EtatQwen.gdpart')
    patch(EXAMEN, '''	if occupe():
		etat="Modèle occupé • reprise automatique"''', '''	var occupation=motif_occupation()
	if occupation:
		etat="Qwen • "+occupation+" • reprise automatique"''')
    patch(EXAMEN, '''		if d.get("status")!="ok" or occupe():
			echec("Modèle occupé")''', '''		if d.get("status")!="ok":
			echec("Modèle 18770 • "+("chargement en cours" if d.get("status")=="loading" else "état de santé non confirmé"))
			return
		var occupation=motif_occupation()
		if occupation:
			echec(occupation)''')
    patch(EXAMEN, 'func echec(texte):\n\tannuler()', 'func echec(texte):\n\tcause_reprise=texte\n\tannuler()')
    patch(EXAMEN, 'requete_ecole=true\n\tif a.get("prochaine121i")',
          'requete_ecole=true\n\tcause_reprise=""\n\tif a.get("prochaine121i")')
    patch(EXAMEN, 'if phase==1:etat="Vérification du modèle local"',
          'if phase==1:etat="Vérification du modèle local"\n\tif phase==3:etat="Vérification du profil Qwen"')

    # La sélection reste celle de la 136b. Une version différente peut avoir
    # le même résultat sur les trois approches, y compris après un avis Qwen.
    patch(ECOLE, 'motif="%.1f points contre %.1f"%[b.points,note]',
          'motif="%.2f contre %.2f pts"%[b.points,note]')
    patch(ECOLE, 'motif="score inchangé"',
          'motif="égalité %.2f / %.2f pts • v%d conservée"%[b.points,note,v.version]')
    patch(ECOLE, 'noter("%s • %s • v%d retenue • 3/3 • %.1f points"%[nom,origine,version,b.points])',
          '''var comparaison="%.2f pts • premier programme"%b.points
	if v:
		comparaison="%.2f → %.2f pts"%[note,b.points]
		if b.points==note:comparaison+=" • égalité sur les approches"
	noter("%s • %s • v%d retenue • 3/3 • %s"%[nom,origine,version,comparaison])''')
    patch(LABO, 'titre=a.label(droite,21,"ffcb81")',
          '''titre=a.label(droite,21,"ffcb81")
	titre.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART''')
    # Le plafond est vérifié sur tous les couples vitesse / distance par Scores.gd.
    # Ne pas exécuter des simulations supplémentaires dans la boucle d'affichage.
    patch(LABO, 'func actualiser():', '''const MAX_APPROCHES_AHSOKA=112.62

func actualiser():''')
    patch(LABO, '''	if page!="":
		texte_etude()''', '''	if v and page=="":
		var points=ecole.resultats[selection].points
		titre.text+="   •   %.2f pts"%points
		if selection=="Ahsoka" and is_equal_approx(points,MAX_APPROCHES_AHSOKA):
			titre.text+=" • plafond du test d’approche"
	if page!="":
		texte_etude()''')
    titre = 'titre.text!="CHRONOS   /   136b":\n\t\t\t\ttitre.text="CHRONOS   /   136b"'
    patch(EXT, titre, titre.replace('136b', '136c'))
    return entries


def construire():
    base, parent = base_136b()
    entries = changements(base)
    key = hashlib.sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
    manifest = dict(id='136c-essais-'+key, requires=[parent], entries=entries,
                    title='136c • Attente de Qwen et résultats des essais',
                    summary='Rouvre Godot puis Mes compagnons → Ahsoka • Auto pour voir la cause de l’attente et le résultat des comparaisons.')
    dest = PACKS / '136c-Essais-Alina.zip'
    with ZipFile(dest, 'w') as archive:
        archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    print(manifest['id'], hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == '__main__':
    construire()
