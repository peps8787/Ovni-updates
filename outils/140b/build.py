"""Ajouter la 140b à la file publique sans modifier un seul paquet historique."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PACKS = ROOT / "correctifs"
NOM = "140b-Relais-Progres.zip"
PARENT = "140a-relais-fb9f31476c31"
BASE_SHA = "f76ce8c9c5553be7fba480c92997afad8fa04fba714f73a1536882fbbb4d410e"
REVISION = "fdc42dbda39126cc8ba08e109febfcf731e617b2"
SHA = "4b65639d96b800686acb7f731f7d3d7ac663700670c8ab0c2c267bf8b8732095"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina140b.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina140b.sh.part && "
    f"echo '{SHA}  alina140b.sh.part' | sha256sum -c - && "
    "mv alina140b.sh.part alina140b.sh && bash ~/alina140b.sh"
)
M, L = "auto134/Modeles.gd", "auto134/Labo.gd"
T, X = "auto134/ProgrammeTermux.gd", "atelier128/Extension.gd"
E, P = "auto134/Ecole.gd", "auto134/Programme.gd"


def digest(data):
    return sha256(data).hexdigest()


def originaux():
    base = {}
    assert digest((PACKS / "140a-Relais-32B.zip").read_bytes()) == BASE_SHA
    assert digest((ROOT / "docs/alina140b.sh").read_bytes()) == SHA
    for fichier in sorted(PACKS.glob("1*.zip")):
        if not "134-" <= fichier.name <= "140a-Relais-32B.zip":
            continue
        with ZipFile(fichier) as archive:
            m = json.loads(archive.read("manifest.json"))
            for e in m["entries"]:
                k = e["path"]
                if k != P and not (k == E and fichier.name.startswith("140-")) and not (
                        k in (L, T, M, X) and m["id"] == PARENT):
                    continue
                if e["op"] == "anchor":
                    assert base[k].count(e["anchor"]) == 1
                    base[k] = base[k].replace(e["anchor"], e["replacement"])
                else:
                    data = archive.read(f"payloads/{k}.bin")
                    assert digest(data) == e.get("new", e.get("sha256"))
                    base[k] = data.decode()
    assert digest(base[P].encode()) == "3a5bc849d79f9975adf5e99d73440c66792c105ff75a0195f4176b81d972e1b0"
    assert digest(base[E].encode()) == "a2d4587e8a18cf9eb8cec1f8df46744d3d3fe4a02f08224e858372de185b38d5"
    return base


def sources():
    base = originaux()
    src = base.copy()

    def patch(k, avant, apres, n=1):
        assert src[k].count(avant) == n, (k, avant)
        src[k] = src[k].replace(avant, apres)

    def ajouter(k, ancre, nom):
        patch(k, ancre, (HERE / (nom+".gdpart")).read_text()+"\n"+ancre)

    def constante(nom, valeur):
        debut = f"const {nom}="
        ligne, = (l for l in src[M].splitlines() if l.startswith(debut))
        patch(M, ligne, debut + json.dumps(valeur, ensure_ascii=False))

    patch(X, "CHRONOS   /   140a", "CHRONOS   /   140b", 2)
    constante("COMMANDE_32B", COMMANDE)
    constante("COMMANDE_3B", COMMANDE+" --local")
    constante("AIDE_32B", "Commande 140b copiée • À la fin du calcul, Ctrl+C dans Termux puis colle une fois. "
              "Garde ton association et le 3B. Accès Workers AI réutilisé. Relance avec bash ~/alina140b.sh.")
    constante("AIDE", "Commande locale copiée • Ctrl+C dans Termux puis colle une fois. "
              "Le 3B travaille seul. Pour demander le 32B, utilise Copier 32B.")
    patch(M, '"local":"mode local"', '"local":"mode local","delai3b":"délai du 3B dépassé"')
    patch(M, '32B • format de réponse inconnu', 'réponse 32B illisible')
    patch(M, 'elif rep.origines[i]!="Qwen 3B"', '''elif rep.motifs[i]=="delai3b" and rep.essais[i]!="":return false
		elif rep.origines[i]!="Qwen 3B"''')
    ajouter(M, "static func detail140(", "Suivi")
    patch(T, "var detail140=\"\"", 'var incidents=0\nvar detail140=""')
    patch(T, '\tdetail140=""', '\tincidents=0\n\tdetail140=""', 2)
    patch(T, "question.diagnostic140a=true", "question.diagnostic140a=true\n\t\t\tquestion.suivi140b=true")
    ajouter(T, "func arreter(", "Arret")
    patch(T, src[T][src[T].index("\t\tvar sortie=a.requete_i"):src[T].index("\n\teffacer(s)\n\nfunc effacer")],
          "\t\tannulation(a,s.get_tree().root,ticket,empreinte,true)")
    patch(T, "s.req.timeout=15", "s.req.use_threads=true\n\ts.req.timeout=45")
    patch(T, '''			s.a.incident_relais137a(resultat,http,true)
			prochain=Time.get_ticks_msec()+3000''', '''			incidents+=1
			if incidents<=2:
				etat="Liaison interrompue • reprise du même ticket"
				prochain=Time.get_ticks_msec()+incidents*3000
			else:
				s.a.incident_relais137a(resultat,http,true)
				prochain=Time.get_ticks_msec()+10000''')
    patch(T, 'var phase=rep.get("etat")', 'incidents=0\n\tvar phase=rep.get("etat")')
    patch(T, 'e.noter(nom+" • "+modele+" • Termux a confirmé la série")',
          'e.noter(nom+" • Termux a confirmé la série")')
    patch(T, 'e.retour="refusé • réponse vide, illisible ou tronquée"',
          '''e.retour="refusé • réponse vide, illisible ou tronquée"
			if rep.has("motifs") and rep.motifs[i]=="delai3b":e.retour="délai du 3B • essai ignoré"''')
    patch(T, '''		if detail140:etat+=" • "+detail140
		if vierge:etat+=" • pistes vierges"
		else:etat+=" • ancien relais • seul le premier essai part de zéro"''',
          '''		var actif=Sources140.suivi(rep,recus) if vierge else ""
		if actif:etat=actif+" • %d retenu(s)"%retenus
		elif vierge:
			etat="Calcul en attente • %d/3 traités • %d retenu(s)"%[recus,retenus]
			if detail140:etat+=" • dernier essai • "+detail140
		else:etat+=" • ancien relais • seul le premier essai part de zéro"''')
    patch(T, 'var bilan=(detail140 if detail140 else modele)+" • propositions reçues %d/3 • retenues %d"',
          '''var source="Gestes" if mouvement and modele=="Qwen 3B" else modele
	var bilan=source+" • essais traités %d/3 • retenus %d"''')
    patch(E, '("relais 3B" if s.serie.modele=="Qwen 3B" else s.serie.modele)+" • "+',
          '("" if s.serie.mouvement and s.serie.modele=="Qwen 3B" else s.serie.modele+" • ")+')
    patch(E, 'var attente=(s.serie.modele if s.serie.modele else "Qwen")+" • "+cible',
          'var attente="Qwen • "+cible')
    patch(E, 'return (s.serie.modele if s.serie.modele else "Qwen")+" disponible • prochain essai pour "+cible',
          'return "Qwen disponible • prochain essai pour "+cible')
    patch(L, "Avec le relais 140a, le 32B invente chaque geste sur pistes vierges.",
          "Copier 32B installe le relais 140b. Le bandeau indique le calcul en cours. Seule la ligne Qwen 32B du bilan confirme une réponse lisible.")
    patch(L, 'texte.text=ecole.dernier.get("Ahsoka","Aucune réponse de Qwen pour Ahsoka dans cette session.")',
          '''texte.text=ecole.dernier.get("Ahsoka","")
	if ecole.s.serie.ticket and ecole.s.serie.nom=="Ahsoka":
		texte.text=ecole.etat_qwen()+"\\n"+texte.text''')

    ajouter(P, "static func tester(code,nom):", "Defis")
    patch(P, '''	return {"ok":impacts==3 and aide and flanc and rappel and metres>0.,"points":snappedf(score,.01),
		"situations":situations(code,nom)''', '''	var acquis=situations(code,nom)
	var base=snappedf(score,.01)
	var avance=defis(code,nom,acquis,base)
	return {"ok":impacts==3 and aide and flanc and rappel and metres>0.,"points":snappedf(base+avance.size(),.01),
		"base":base,"defis":avance,"situations":acquis''')
    patch(E, 'var avant=resultats.get(nom,{}).get("situations",[])',
          'var avant=resultats.get(nom,{}).get("situations",[])\n\tvar acquis=resultats.get(nom,{}).get("defis",[])', 2)
    patch(E, 'elif P.perte(avant,b.situations):motif="régression • "+P.perte(avant,b.situations)',
          '''elif P.perte(avant,b.situations):motif="régression • "+P.perte(avant,b.situations)
	elif P.perte(acquis,b.defis):motif="régression • "+P.perte(acquis,b.defis)''')
    patch(E, 'if v:\n\t\tfor cas in b.situations:', '''if nom=="Ahsoka" and b.defis:
		comparaison+=" • défis %d/%d"%[b.defis.size(),P.DEFIS.size()]
		for cas in b.defis:
			if cas not in acquis:comparaison+=" • + "+cas
	if v:
		for cas in b.situations:''')
    patch(E, 'if b.points==note:comparaison+=" • égalité sur les approches"',
          'if b.points==note:comparaison+=" • égalité au banc"')
    patch(E, '''		var b=P.tester(candidat,nom)
		if not b.ok or P.perte(avant,b.situations):continue''',
          '''		if nom=="Ahsoka" and avant.size()==P.CAS.size() and resultats[nom].points>=112.62 and i>=6 and i<9:
			candidat=P.ajuster(rng,ancien,i)
		var b=P.tester(candidat,nom)
		if not b.ok or P.perte(avant,b.situations) or P.perte(acquis,b.defis):continue''')
    patch(L, '''		if selection=="Ahsoka" and is_equal_approx(points,MAX_APPROCHES_AHSOKA):
			titre.text+=" • plafond du test d’approche"''',
          '''		if selection=="Ahsoka" and ecole.gestes:
			titre.text+=" • %d gestes appris"%ecole.gestes.back().id''')
    patch(L, r'''	texte.text+="\n\n%s\n%s"%[type,P.source(source,selection)]''',
          r'''	if selection=="Ahsoka":
		texte.text+="\nApproches • %.2f pts"%bilan.base
		if is_equal_approx(bilan.base,MAX_APPROCHES_AHSOKA) and bilan.situations.size()==P.CAS.size():
			texte.text+="\nDéfis tactiques • %d/%d • +%d pts"%[bilan.defis.size(),P.DEFIS.size(),bilan.defis.size()]
			if bilan.defis.size()==P.DEFIS.size():
				texte.text+="\nBanc validé • les essais de gestes continuent"
			else:
				for d in P.DEFIS:
					if d[0] not in bilan.defis:
						texte.text+="\nÀ travailler • "+d[0]
						break
	texte.text+="\n\n%s\n%s"%[type,P.source(source,selection)]''')
    patch(L, 'Gestes appris avec Qwen • %d • ouvre Gestes pour les revoir',
          'Gestes en mémoire • %d • ouvre Gestes pour les revoir')
    return base, src


def construire():
    original, src = sources()
    dest = PACKS / NOM
    entries = []
    with ZipFile(dest, "w") as archive:
        def ecrire(k, data):
            archive.writestr(ZipInfo(k), data, compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data = texte.encode()
            ancien = digest(original[k].encode())
            assert ancien != digest(data)
            entries.append(dict(path=k, op="legacy", old=ancien, normalized=ancien, new=digest(data)))
            ecrire(f"payloads/{k}.bin", data)
        uid = "140b-relais-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="140b • Suivi 32B, reprise et défis tactiques",
                         summary="Rouvre Godot puis Gestes → Copier 32B. Dans Termux, Ctrl+C après le calcul puis colle une fois. "
                                 "Le relais reprend ton association, ton accès et le 3B.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
