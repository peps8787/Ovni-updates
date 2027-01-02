"""Reprise 52e + 121y. Joindre à la publication 52e AVANT 150a dans le catalogue."""
import json
import sys
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from build import PACKS, empreinte

base = Path(sys.argv[1])
duel = "play/Duel121L.gd"
mission = "v188bis/Mission.gd"
attendus = {
    duel: "f5a165ef1d91b6912a7cbb573c2b601ba51968dd43630d52f4f70263925440b8",
    mission: "a3b3247d44d2946aca635bcc6e5fbb202647e7f964815ab6dd2fc371003f61dc",
}
source = PACKS / "150-Compat-52e.zip"
assert empreinte(source.read_bytes()) == "38d1f0e7b282b4875beda97f81c31c505f6625f56ab619c752f054780663407e"
with ZipFile(source) as z:
    contenu = {n: z.read(n) for n in z.namelist()}
m = json.loads(contenu["manifest.json"])
for e in m["entries"]:
    k = e["path"]
    if k not in attendus:
        continue
    fichier = f"payloads/{k}.bin"
    ref = contenu[fichier].decode()
    ancien = (base/k).read_bytes()
    assert empreinte(ancien) == attendus[k]
    texte = ancien.decode()
    if k == mission:
        # Conserver le seuil de ralliement propre à la 121t.
        ligne = next(l for l in texte.splitlines() if "if stage>=5 and u.allied" in l)
        standard = "\tif stage==6 and u.allied:return Vector3(0.,0.,27.)"
        assert empreinte(texte.replace(ligne, standard).encode()) == e["old"]
        texte = ref.replace(standard, ligne)
    else:
        debut = "func cloture121s():"
        fin = texte.index("\nvar mental121u", texte.index(debut))
        texte = texte[:texte.index(debut)] + ref[ref.index(debut):ref.index("\nfunc recul121s")] + texte[fin:]
        assert texte.count(" and hostiles121s().is_empty()") == 1
        texte = texte.replace(" and hostiles121s().is_empty()", "")
        # La 121y possède déjà un détour. Revenir au parvis si aucun détour ne réussit.
        retour = ref[ref.index("\tif decalage!=Vector3.ZERO and cible==null"):].split("\tif preparation>0.:",1)[0]
        repere = "\tvar feu121v:bool=boss.pression121v>0."
        assert texte.count(repere)==1 and len(retour.splitlines())==5
        texte = texte.replace("\tif not cible and repli and preparation", "\tvar avant150:Vector3=boss.position\n\tif not cible and repli and preparation")
        texte = texte.replace(repere, retour.replace("if decalage", "if boss.position==avant150 and decalage")+repere)
    contenu[fichier] = texte.encode()
    e.update(old=attendus[k], normalized=attendus[k], new=empreinte(contenu[fichier]))
contenu["manifest.json"] = json.dumps(m, ensure_ascii=False).encode()
with ZipFile(PACKS.parent/"compatibilite/150-Compat-121y.zip","w") as z:
    for nom,data in contenu.items():
        z.writestr(ZipInfo(nom), data, compress_type=ZIP_DEFLATED)
