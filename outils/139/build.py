"""Construire exclusivement à partir des deux ZIP diffusés. Ne contient aucune pose."""
import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PACKS = ROOT / "correctifs"
PARENT = "138-libre-e5cd12a84075"
LANCEUR = "c7504b0e5f37071479aeba15c7cdbe6f54a1285e"
NOM = "139-Inventions-3B.zip"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def sources():
    base = {}
    for nom, uid in [("137b-Programme-Termux.zip", "137b-programme-eea6fe19f1b9"),
                     ("138-Mouvements-Libres.zip", PARENT)]:
        with ZipFile(PACKS / nom) as archive:
            m = json.loads(archive.read("manifest.json"))
            assert m["id"] == uid
            for entry in m["entries"]:
                k = entry["path"]
                data = archive.read("payloads/" + k + ".bin")
                assert digest(data) == entry.get("new", entry.get("sha256"))
                base[k] = data.decode()
    src = base.copy()

    def patch(path, before, after, count=1):
        assert src[path].count(before) == count, (path, before)
        src[path] = src[path].replace(before, after)

    E, L = "auto134/Ecole.gd", "auto134/Labo.gd"
    P, T = "auto134/PartitionLibre.gd", "auto134/ProgrammeTermux.gd"
    B, M = "auto134/BancLibre.gd", "auto134/Modeles.gd"
    patch("atelier128/Extension.gd", "CHRONOS   /   138", "CHRONOS   /   139", 2)
    src["auto134/Invention.gd"] = (HERE / "Invention.gd").read_text()
    patch(P, base[P][base[P].index("static func demande"):base[P].index("static func lire")],
          (HERE / "Demande.gdpart").read_text() + "\n")
    patch(P, '	return texte', '''	if g.has("idee"):texte="De zéro • "+g.idee+"\\n"+texte
	return texte''')
    patch(B, '	var forme=trace(p)', '''	var motif=e.Invention.verifier(e,p)
	if motif:return {"motif":motif}
	var forme=trace(p)''')
    patch(E, 'var gestes=[]', '''const Invention=preload("res://auto134/Invention.gd")
var archives_libres=[]
var gestes=[]''')
    patch(E, '		if poses.has("rythme"):lus.back().contact=g.contact', '''		if poses.has("rythme"):
			lus.back().contact=g.contact
			if g.has("idee"):
				if not Libre.titre_valide(g.idee):return false
				lus.back().idee=g.idee''')
    patch(E, '		var poses=Libre.lire(candidat)', '''		var idee=""
		if libre and candidat is Dictionary and candidat.has("idee"):
			if Libre.titre_valide(candidat.idee):
				idee=candidat.idee.strip_edges()
				candidat.erase("idee")
		var poses=Libre.lire(candidat)''')
    patch(E, '			if gestes.size()>Geste.MAX_GESTES:gestes.pop_front()', '''			if gestes.size()>Geste.MAX_GESTES:
				var ancien=gestes.pop_front()
				if ancien.poses.has("rythme"):
					archives_libres.append(ancien.poses)
					if archives_libres.size()>Invention.MAX_ARCHIVES:archives_libres.pop_front()
			if idee:gestes.back().idee=idee''')
    patch(E, '			ok=true', '''			if idee:retour+=" • de zéro • "+idee
			ok=true''')
    patch(E, '	if not charger_gestes(x.get("gestes",[])):return', '''	var archives=x.get("archives_libres",[])
	if not archives is Array or archives.size()>Invention.MAX_ARCHIVES:return
	var lues=[]
	for ancien in archives:
		var pistes=Libre.lire(ancien)
		if not pistes:return
		lues.append(pistes)
	if not charger_gestes(x.get("gestes",[])):return
	archives_libres=lues''')
    patch(E, '"gestes":gestes,"serie"', '"gestes":gestes,"archives_libres":archives_libres,"serie"')
    # Les anciens relais réinjectent la réponse n-1 dès le deuxième calcul.
    # Leur premier résultat reste utilisable, même après redémarrage du jeu.
    patch(T, 'var mouvement=false', 'var mouvement=false\nvar ancien_relais_3b=false')
    patch(T, '	confirme=false', '	ancien_relais_3b=false\n	confirme=false', 2)
    patch(T, '	var avant=recus', '''	var libre=mouvement and modele=="Qwen 3B"
	var vierge=rep.get("pistes_vierges") is bool and rep.pistes_vierges
	ancien_relais_3b=libre and not vierge
	var avant=recus''')
    patch(T, '		recus+=1', '''		recus+=1
		if libre and vierge and essais[i]=="":
			e.retour="refusé • réponse vide, illisible ou tronquée"
			e.dernier[nom]=e.retour
			e.noter(nom+" • "+modele+" • "+e.retour)
			continue
		if ancien_relais_3b and i>0:
			e.retour="refusé • ancien relais • contexte du geste précédent"
			e.noter(nom+" • "+modele+" • "+e.retour)
			continue''')
    patch(T, '	prochain=Time.get_ticks_msec()+2000', '''	if libre:
		if vierge:etat+=" • pistes vierges"
		else:etat+=" • ancien relais • seul le premier essai part de zéro"
	prochain=Time.get_ticks_msec()+2000''')
    patch(T, '	if raison:bilan+=', '''	if ancien_relais_3b:
		bilan+=" • pour trois essais de zéro, touche Copier 3B et relance dans Termux"
	if raison:bilan+=''')
    patch(L, "Le 3B écrit une animation libre. Le 1,5B crée une variante en trois poses.",
          "Qwen 3B invente de zéro. Avec le relais 139 chaque essai part de pistes vierges. Le 1,5B crée une variante en trois poses.")
    patch(L, 'Chaque chiffre est une position de 0 à 8.',
          'Alina compare chaque nouvelle proposition aux gestes connus. Chaque chiffre est une position de 0 à 8.')
    patch(M, "66b082c777912031ca2b5e6f74b19d0ae28795d6", LANCEUR)
    patch(M, "alina137b.sh", "alina139.sh", base[M].count("alina137b.sh"))
    patch(M, digest((ROOT/"docs/alina137b.sh").read_bytes()), digest((ROOT/"docs/alina139.sh").read_bytes()))
    patch(M, "2,10 Go à télécharger.", "Le relais 139 réutilise le 3B installé (2,10 Go au premier téléchargement).")
    return base, {k: v for k, v in src.items() if v != base.get(k)}


def construire():
    base, src = sources()
    entries = []
    dest = PACKS / NOM
    with ZipFile(dest, "w") as archive:
        def write(path, data):
            archive.writestr(ZipInfo(path), data, compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data = texte.encode()
            if k in base:
                old = digest(base[k].encode())
                entry = dict(path=k, op="legacy", old=old, normalized=old, new=digest(data))
            else:
                entry = dict(path=k, op="write", sha256=digest(data))
            entries.append(entry)
            write("payloads/" + k + ".bin", data)
        uid = "139-invention-" + digest(json.dumps(entries).encode())[:12]
        manifest = dict(id=uid, requires=[PARENT], entries=entries,
                        title="139 • Ahsoka • Alina invente de zéro avec Qwen 3B",
                        summary="Rouvre Godot sans enregistrer. Gestes → Copier 3B pour les trois essais indépendants. Garde Auto actif hors combat.")
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
