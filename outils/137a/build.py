"""Construit la 137a standard ou sa variante --compat-121y-bis."""
import argparse
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path
import subprocess
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
EXAMEN = "examen127/Examen.gd"
EXT = "atelier128/Extension.gd"
SECOURS = ["AtelierSecours109k", "RechercheSecours109g", "Secours109"]
PROTEGES = {LAB, DIAG, *("ovni/" + s + ".gd" for s in SECOURS)}
ARCHIVE_BIS = "44fc9cafeac7305daf4cf10cedc591af4830bc54:correctifs/121y-bis.zip"
SHA_BIS = "9a05bedaf650e9f2be4bd44f048ef99e66ec2939ecf5f8e2e21c514a1e80413e"
ATELIER_BIS = "64216e89db8f857d5fc77f5d7b59f300e07f27aa4824adfca017fd294cf00a0a"


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new, n=1):
    assert text.count(old) == n, old
    return text.replace(old, new)


def distribution():
    base = {}
    for path in sorted(PACKS.glob("1*.zip")):
        if not "121p-" <= path.name <= "137-Tactiques-Alina.zip":
            continue
        with ZipFile(path) as archive:
            manifest = json.loads(archive.read("manifest.json"))
            for entry in manifest["entries"]:
                p = entry["path"]
                if p not in PROTEGES | {EXAMEN, EXT}:
                    continue
                if entry["op"] == "anchor":
                    base[p] = swap(base[p], entry["anchor"], entry["replacement"])
                else:
                    base[p] = archive.read("payloads/" + p + ".bin").decode()
    assert manifest["id"].startswith("137-tactiques-")
    return base, manifest["id"]


def charger_bis(base):
    # Les anciens paquets 121t à 122 restent hors du répertoire de publication.
    data = subprocess.check_output(["git", "show", ARCHIVE_BIS], cwd=HERE)
    if digest(data) != SHA_BIS:
        raise ValueError("Archive 121y-bis inattendue")
    with ZipFile(BytesIO(data)) as archive:
        for path in PROTEGES:
            base[path] = archive.read("payloads/" + path + ".bin").decode()
    if digest(base[LAB].encode()) != ATELIER_BIS or ATELIER_BIS not in base[DIAG]:
        raise ValueError("Atelier 121y-bis incompatible avec son menu")


def atelier(s, version):
    s = swap(s, f"Laboratoire {version}", "Laboratoire 137a")
    s = swap(s, f"Alina {version} • combat", "Alina 137a • combat")
    s = swap(s, "Sinon, lance bash ~/alina121h.sh ou copie la commande ci-dessous.",
             "Pour Qwen 1,5B déjà installé, relance bash ~/alina130i.sh si la session est arrêtée.")
    s = s[:s.index("func erreur_relais121g(")] + (HERE / "Liaison.gdpart").read_text() + "\n" + s[s.index("func tester121g("):]
    s = swap(s, '''	if transitoire and auto121i and not fond121i and essais121i<DELAIS121I.size():
		var delai:int=DELAIS121I[essais121i]
		essais121i+=1''', '''	if rappel121i:rappel121i.stop()
	if transitoire and auto121i and not fond121i and not ferme:
		# Même minuteur après les cinq premières tentatives, au plus une fois par 30 s.
		var delai:int=DELAIS121I[essais121i]
		essais121i=mini(essais121i+1,DELAIS121I.size()-1)''')
    s = swap(s, "func restaurer121h():", "func restaurer121h(modele_disponible:=false):")
    s = swap(s, '''	reprise121h=true
	lancer121g(cle_i,true)''', '''	reprise121h=true
	if not modele_disponible:
		attendre_modele137a()
		return
	lancer121g(cle_i,true)''')
    s = swap(s, '''		var temporaire:bool=resultat!=OK or http in [0,502,503,504]
		differer121i("18771 indisponible" if temporaire else "relais non vérifié",erreur_relais121g(resultat,http),temporaire and cle==cle_i)''',
             '''		incident_relais137a(resultat,http,cle==cle_i)''')
    i = s.index("\tvar j:=JSON.new()", s.index("func modele121h("))
    s = s[:i] + "\tif not sante137a(resultat,http,body,true):return\n" + s[s.index("\tvar menu=get_parent()", i):]
    if version == "121y-bis":
        # Le contrôle initial de 18770 précède maintenant le test du relais.
        # Le même réveil facultatif doit aussi fonctionner à cette étape.
        s = swap(s, '\tvar charge:=http==503 or etat=="loading"',
                 '\tif resultat==HTTPRequest.RESULT_CANT_CONNECT:reveil121x()\n'
                 '\tvar charge:=http==503 or etat=="loading"')
    s = swap(s, 'if auto121i:differer121i("relais non vérifié","Code incorrect. Réassocie le relais Termux.",false)',
             "if auto121i:incident_relais137a(resultat,http,true)")
    return s


def secours(base, out, uid, version):
    # Chaque branche garde sa table de secours et ses propres copies.
    copies = {LAB: "AtelierSecours109k-137a.dat", DIAG: "Secours109-D137a.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SECOURS:
        path = "ovni/" + script + ".gd"
        s = base[path]
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["version"] == version and entry["diag"] == digest(base[DIAG].encode())
        entry.update(id=uid, version="137a", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            table = json.JSONDecoder().raw_decode(s[start-1:])[0]
            for ref in ("121c", "109r", "109f"):
                i = next(i for i, v in enumerate(table) if v["version"] == ref)
                s = swap(s, f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s = swap(s, f'"{version}"]', f'"{version}","137a"]')
        else:
            assert entry["auto"] in base[DIAG]
            s = swap(s, f'"{version}"]', f'"{version}","137a"]', 6)
            s = swap(s, "const SOURCES := {", f'const SOURCES := {{\n  "{digest(out[DIAG])}": "{copies[DIAG]}",')
        out[path] = (s[:start] + "\n  " + json.dumps(entry) + "," + s[start:]).encode()


def ecole(base):
    entries = []

    def patch(path, old, new):
        assert base[path].count(old) == 1 and new not in base[path], old
        entries.append(dict(op="anchor", path=path, anchor=old, replacement=new))

    titre = 'titre.text!="CHRONOS   /   137":\n\t\t\t\ttitre.text="CHRONOS   /   137"'
    patch(EXT, titre, titre.replace("137", "137a"))
    # Sortir de l'état « connecté » quand le relais disparaît pendant les essais.
    # L'atelier possède déjà le minuteur de reprise et les préférences du joueur.
    src = base[EXAMEN]
    i = src.index('		if phase==0 and (http==0')
    j = src.index('	if phase==3:\n		if not g.studio131.profil', i)
    patch(EXAMEN, src[i:j], '''		if phase==0:
			annuler()
			a.incident_relais137a(resultat,http,true)
		elif phase==1:
			annuler()
			a.sante137a(resultat,http,body,true)
		elif a.transitoire137a(resultat,http):
			annuler()
			a.differer121i(service130+" • "+cause130,"Termux • "+service130+" • "+cause130,true)
		else:echec("Termux • connexion "+service130+" • "+cause130)
		return
	if phase==0:
		if a.verifier_i(headers,body,nonce,association).get("etat")!="pret":
			annuler()
			a.incident_relais137a(resultat,http,true)
			return
		echecs18771=0
		reprise18771=0
		lancer(1)
		return
	if phase==1:
		if not a.sante137a(resultat,http,body,true):
			annuler()
			return
		var occupation=motif_occupation()
		if occupation:
			echec(occupation)
			return
		lancer(3 if g.get("studio131") and g.studio131.actif else 2)
		return
	var json=JSON.new()
	if json.parse(body.get_string_from_utf8())!=OK or not json.data is Dictionary:
		echec("Réponse locale illisible")
		return
	var d=json.data
''')
    patch(EXAMEN, 'var cause130="délai dépassé" if resultat==HTTPRequest.RESULT_TIMEOUT else "erreur %d, HTTP %d"%[resultat,http]',
          'var cause130=a.cause137a(resultat,http)')
    patch(EXAMEN, '"création 18770","profil 18770"', '"programme 18770","profil 18770"')
    return entries


def construire(compat=False):
    base, parent = distribution()
    version = "121y-bis" if compat else "121p"
    if compat:
        charger_bis(base)
    out = {LAB: atelier(base[LAB], version).encode()}
    menu = swap(base[DIAG], digest(base[LAB].encode()), digest(out[LAB]))
    menu = swap(menu, f"CHRONOS {version}", "CHRONOS 137a", 3)
    out[DIAG] = swap(menu, f"CHRONOS   /   {version}", "CHRONOS   /   137a").encode()
    entries = ecole(base)
    dest = PACKS / "137a-Liaison-Alina.zip"
    if compat:
        # Le lanceur réserve les chemins d'un paquet refusé jusqu'au succès
        # d'une variante du même id. Les deux installent la même étape logique.
        with ZipFile(dest) as archive:
            standard = json.loads(archive.read("manifest.json"))
        assert standard["requires"] == [parent]
        assert [e for e in standard["entries"] if e["op"] == "anchor"] == entries
        uid = standard["id"]
        dest = PACKS / "137a-Compat-121y-bis.zip"
    else:
        uid = "137a-liaison-" + digest(b"".join(out.values()) + json.dumps(entries).encode())[:12]
    secours(base, out, uid, version)
    manifest = dict(id=uid, requires=[parent], entries=entries,
                    title="137a • Reconnexion d’Alina à Termux",
                    summary="Ferme et rouvre le projet. Garde une seule session Termux. En cas de refus HTTP 403, ouvre Relais Termux et associe le code de cette session.")
    if compat:
        manifest["title"] += " • compatibilité 121y-bis"
    with ZipFile(dest, "w") as archive:
        def write(path, data):
            archive.writestr(ZipInfo(path), data, compress_type=ZIP_DEFLATED)
        for k, data in sorted(out.items()):
            if k in base:
                old = digest(base[k].encode())
                entry = dict(path=k, op="legacy", old=old, normalized=old, new=digest(data))
            else:
                entry = dict(path=k, op="write", sha256=digest(data))
            entries.append(entry)
            write("payloads/" + k + ".bin", data)
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--compat-121y-bis", action="store_true")
    construire(parser.parse_args().compat_121y_bis)
