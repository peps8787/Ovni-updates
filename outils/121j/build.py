"""Assembler la 121j sur les seuls fichiers publics 121i et 121h vérifiés."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121i-observation-f044cd8fb05c"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
B2 = "ovni/Droide109t.gd"
SCRIPTS = ["AtelierSecours109k", "RechercheSecours109g", "Secours109"]


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new, n=1):
    if text.count(old) != n:
        raise ValueError(f"Ancre inattendue {old!r}")
    return text.replace(old, new)


def sources():
    base = {}
    for version, sha, paths in [
        ("121h", "2fb5894422e5e809beda1a699d1d2a2894bd556d3c4e84cc4aab6097bd7418e0", [B2]),
        ("121i", "19fa941d42b2386d189e1255be855ed8700afa122493964a66d8e1caa7c3691a",
         [LAB, DIAG] + ["ovni/" + s + ".gd" for s in SCRIPTS])
    ]:
        path = PACKS / (version + "-Alina.zip")
        if digest(path.read_bytes()) != sha:
            raise ValueError(version)
        with ZipFile(path) as z:
            for name in paths:
                base[name] = z.read("payloads/" + name + ".bin")
    return base


def droide(s):
    s = swap(s, "donnees=charge", "donnees=charge\n\t\tdisque121j=FileAccess.get_sha256(FICHIER)")
    s = swap(s, "if donnees.auto:suivant.call_deferred()", "if donnees.auto:reprendre121j.call_deferred()")
    s = swap(s, "return true\n\nfunc restaurer", "disque121j=FileAccess.get_sha256(FICHIER)\n\treturn true\n\nfunc restaurer")
    s = swap(s, "func annuler():", "func annuler():\n\toublier121j()")
    s = swap(s, "if (req or piste.en_cours) and not autorise():", "if (req or piste.en_cours or lot121j) and not autorise():")
    s = swap(s, "cours.select(0)", "cours.disabled=false\n\tcours.select(0)")
    s = swap(s, '\tif courant>=0:\n\t\tselection.select(courant)', '''	if lot121j:
		afficher121j()
		return
	if courant>=0:
		bouton("Vérifier les réussites",examiner121j,libre and not req and piste.animation!=null and piste.squelette!=null,"09685e")
		selection.select(courant)''')
    s = swap(s, 'texte.text+="\\n\\nHypothèses du modèle • non vérifiées\\n"',
             'texte.text+="\\n\\n"+f.get("origine121j","Hypothèses du modèle • non vérifiées")+"\\n"')
    s = swap(s, '("Citée par Alina" if etude.get("source",0)==n else "Transmise")',
             '("Référence locale" if f.has("origine121j") else ("Citée par Alina" if etude.get("source",0)==n else "Transmise"))')
    s = swap(s, "func automatique():", "func automatique():\n\toublier121j()")
    s = swap(s, "func bilan(m):", """func bilan(m):
	if lecture121j:
		mesure121j=m
		return""")
    s = swap(s, "donnees.file.append([i,parent,description(m)])",
             """var revision=[i,parent,description(m)]
	if not revision in donnees.file:donnees.file.append(revision)""")
    s = swap(s, "func suivant():", "func suivant():\n\tif lot121j or lecture121j:return")
    return (s + (HERE / "b2.gdpart").read_text(encoding="utf-8")).encode()


def labo(s):
    s = swap(s, "Laboratoire 121i", "Laboratoire 121j")
    s = swap(s, "Alina 121i •", "Alina 121j •")
    s = swap(s, 'detail(fiche_code,"Suggestion  •  "+p.METHODES',
             '''if k=="b2":
		detail(fiche_code,"Le suivi et le tir se testent séparément. La leçon porte sur le suivi. La piste permet de comparer les deux règles.",18,"77e9c2")
		if not edition121i:bouton(actions,"Piste B2",ouvrir_t,"09685e")
	detail(fiche_code,"Suggestion  •  "+p.METHODES''')
    # Garder les identifiants historiques pour éviter les doubles comptes.
    s = swap(s, 'if f.mission==3 or not m.has("reussi"):continue', 'if f.mission>=2 or not m.has("reussi"):continue')
    s = swap(s, 'detail(fiche_code,"%s  ·  %d%s  %s"%[x.source,x.nombre,', '''var libelle:String=x.source
		if k=="b2" and libelle.begins_with("B2 #"):
			var numero:=libelle.get_slice(" ",1).trim_prefix("#")
			var mission:=libelle.get_slice("mission ",1)
			if numero.is_valid_int() and mission in ["0","1","2"]:
				libelle="Fiche n°%d • "%(numero.to_int()+1)+["suivi","tir","initiative"][mission.to_int()]
				detail(fiche_code,libelle+"  ·  "+x.detail,18,"c4d7e5")
				continue
		detail(fiche_code,"%s  ·  %d%s  %s"%[libelle,x.nombre,''')
    return s.encode()


def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121j.dat", DIAG: "Secours109-D121j.dat", B2: "Secours109-B121j.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121j", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (6, 24, 30):
                s = swap(s, f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s = swap(s, '"121g","121h","121i"]', '"121g","121h","121i","121j"]')
        else:
            s = swap(s, '"121g","121h","121i"]', '"121g","121h","121i","121j"]', 2)
            s = swap(s, 'if v.version=="121i" and v.diag==disque', '''if v.version=="121j" and v.diag==disque and empreinte(RACINE+B2_121J)!=B2_SHA121J:
				return droide121j(v)
			if v.version in ["121i","121j"] and v.diag==disque''')
            s = swap(s, "const SOURCES := {", 'const B2_121J:="Droide109t.gd"\nconst B2_SHA121J:="'
                     + digest(out[B2]) + '"\nconst SOURCES := {\n  "' + digest(out[DIAG]) + '": "'
                     + copies[DIAG] + '",\n  B2_SHA121J: "' + copies[B2] + '",')
            s = swap(s, "[AUTO,DIAG,EXP121G,OBS121I]", "[AUTO,DIAG,EXP121G,OBS121I,B2_121J]")
            b = s[s.index("func observation121i("):].replace("observation121i", "droide121j")
            b = b.replace("OBS121I", "B2_121J").replace("OBS_SHA121I", "B2_SHA121J")
            b = b.replace("Observation 121i", "B2 121j").replace("Observation •", "B2 •")
            # Les preuves de l’observateur et de sa copie restent celles de la 121i.
            for path_i in ("source", "OBS121I"):
                s = swap(s, f"preuve121g(v.id,{path_i},OBS_SHA121I)", f'preuve121g("{BASE}",{path_i},OBS_SHA121I)')
            s += "\n" + b
        out[path] = (s[:start] + "\n  " + json.dumps(entry) + "," + s[start:]).encode()


def build(dest):
    if PACKS.resolve() in dest.resolve().parents:
        raise ValueError("Construire le candidat hors du répertoire de diffusion.")
    base = sources()
    out = {B2: droide(base[B2].decode()), LAB: labo(base[LAB].decode())}
    s = swap(base[DIAG].decode(), "CHRONOS 121i", "CHRONOS 121j", 3)
    s = swap(s, "CHRONOS   /   121i", "CHRONOS   /   121j")
    for path in (LAB, B2):
        s = swap(s, digest(base[path]), digest(out[path]))
    out[DIAG] = s.encode()
    uid = "121j-b2-" + digest(out[DIAG])[:12]
    secours(base, out, uid)
    manifest = dict(id=uid, requires=[BASE], title="121j • Alina • Vérification des règles B2",
                    summary="Rouvre le projet sans enregistrer. Mes propositions · Droïde permet de vérifier et valider ensemble le suivi et le tir sur la piste locale.",
                    entries=[])
    dest.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(dest, "w") as z:
        def write(name, data):
            z.writestr(ZipInfo(name, (2026, 1, 1, 0, 0, 0)), data, compress_type=ZIP_DEFLATED)
        for k, data in sorted(out.items()):
            entry = dict(path=k, op="write", sha256=digest(data))
            if k in base:
                old = digest(base[k])
                entry = dict(path=k, op="legacy", old=old, normalized=old, new=digest(data))
            manifest["entries"].append(entry)
            write("payloads/" + k + ".bin", data)
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()))


if __name__ == "__main__":
    build(Path(sys.argv[1]))
