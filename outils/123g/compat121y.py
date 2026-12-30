"""Depuis la racine du dépôt avec l'historique de 121y. Ne livre aucun ancien paquet."""
import hashlib
import io
import json
import subprocess
from zipfile import ZipFile, ZipInfo

from base import d

DUEL = 'play/Duel121L.gd'
ANDROID = 'dfe56cf8c838940ac58644856c39874b83a7153f90e9ad4a60fbf224d099907d'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def historique():
    texte = d[DUEL]
    for nom in ['121t-Riposte', '121u-Pouvoirs', '121v-Rempart', '121x-Combat', '121y-Duel']:
        data = subprocess.check_output(['git', 'show', '47e52bf2:correctifs/' + nom + '.zip'])
        with ZipFile(io.BytesIO(data)) as archive:
            for e in json.loads(archive.read('manifest.json'))['entries']:
                if e['path'] != DUEL:
                    continue
                if e['op'] == 'legacy':
                    assert sha(texte.encode()) == e['old']
                    texte = archive.read('payloads/'+DUEL+'.bin').decode()
                    continue
                if e['replacement'] in texte:continue
                assert e['op'] == 'anchor' and texte.count(e['anchor']) == 1, (nom,e['op'],e['anchor'][:50])
                texte = texte.replace(e['anchor'], e['replacement'])
    assert sha(texte.encode()) == ANDROID
    return texte


def compatibilite():
    texte = historique()
    with ZipFile('correctifs/123f-Tribune.zip') as archive:
        m = json.loads(archive.read('manifest.json'))
        fichiers = {p: archive.read(p) for p in archive.namelist() if p != 'manifest.json'}
    entrees = []
    for e in m['entries']:
        if e['path'] == DUEL:
            a, b = e['anchor'], e['replacement']
            if a == 'var limite:=5':
                a = 'var limite:=liste.size() if pouvoir121s=="360°" else 5'
                b = a.replace('if pouvoir', 'if op.get("tribune123")!=null or pouvoir')
            if a.startswith('if u.health>0.'):
                a = a.replace('if u.health', 'if not tenu and u.health')
                b = b.replace('if u.health', 'if not tenu and u.health')
            assert texte.count(a) == 1
            texte = texte.replace(a, b)
            continue
        if e['op'] == 'write':
            e.update(op='legacy', old='')
        elif e['anchor'].startswith('elif not op.zone121k'):
            e['anchor'] = 'if boss.health>0. and not op.zone121k(jeu.walker.position):'
            e['replacement'] = e['replacement'].replace('elif not op.', 'if boss.health>0. and not op.')
        elif e['anchor'].startswith('func combattre'):
            # L'observation utilise sa propre boucle et doit faire progresser les pouvoirs 121y.
            a = '\ttemps+=dt\n\tliberer121s(false)'
            assert e['replacement'].count(a) == 1
            e['replacement'] = e['replacement'].replace(a, a + '''
	boss.defense121v(dt)
	vol121u(dt)
	lacher121t(dt,false)
	if combo121t>0.:
		combo121t-=dt
		if combo121t<=0.:sabre121t(cibles())''')
        entrees.append(e)
    data = texte.encode()
    fichiers['payloads/' + DUEL + '.bin'] = data
    entrees.insert(0, dict(path=DUEL, op='legacy', old=ANDROID, normalized=ANDROID, new=sha(data)))
    m.update(entries=entrees, title='123f • Compatibilité du duel 121y')
    publier('123f-Compat121y', m, fichiers)

    # La première tentative de 123g précède cette reprise dans l'ordre des Releases.
    # Représenter le même identifiant une fois le prérequis rétabli.
    with ZipFile('correctifs/123g-Parvis.zip') as archive:
        m = json.loads(archive.read('manifest.json'))
        fichiers = {p: archive.read(p) for p in archive.namelist() if p != 'manifest.json'}
    m['title'] = '123g • Reprise après le duel 121y'
    publier('123g-Reprise121y', m, fichiers)


def publier(nom, manifeste, fichiers):
    with ZipFile('correctifs/' + nom + '.zip', 'w') as archive:
        for p, data in fichiers.items():
            archive.writestr(ZipInfo(p), data)
        archive.writestr(ZipInfo('manifest.json'), json.dumps(manifeste, ensure_ascii=False))


if __name__ == '__main__':
    compatibilite()
