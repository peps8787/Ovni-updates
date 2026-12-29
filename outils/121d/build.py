"""Reconstruction 121d depuis les seules archives publiques."""
from pathlib import Path
import runpy
import json
import zipfile

HERE = Path(__file__).resolve().parent
ancien = runpy.run_path(str(HERE.parent / "121c/build.py"))
sha, once = ancien["sha"], ancien["once"]
base = ancien["sources"]("121c")
LAB, NET, EXP, DIAG = (ancien[k] for k in ("LAB", "NET", "EXP", "DIAG"))
BASE = "121c-memoire-7bb358eb8df8"
out = {}
lab = once(base[LAB].decode(), "Laboratoire 121c", "Laboratoire 121d")
assert lab.count("experience.relire(memoire.d.combats)") == 2
out[LAB] = lab.replace("experience.relire(memoire.d.combats)", "experience.relire(memoire.d.combats,neurones120)").encode()
exp = base[EXP].decode()
exp = once(exp, "var exemples := 0", """var consultations := 0
var erreur_totale := 0.
var exemples := 0""")
exp = once(exp, "func retenir(s:Dictionary,perte:bool) -> void:", """func retenir(s:Dictionary,perte:bool,reseau) -> void:
	# Évaluer le réseau de base sans ajouter de résultats aux essais en direct.
	if reseau:
		var estimation:float=reseau.risque_direct(s,s.action)
		erreur_totale+=absf(estimation-float(perte))
		consultations+=1""")
exp = once(exp, "func relire(bilans:Array) -> void:", """func relire(bilans:Array,reseau=null) -> void:
	consultations=0
	erreur_totale=0.""")
for valeur in ("true", "false"):
    exp = once(exp, f"retenir(choix,{valeur})", f"retenir(choix,{valeur},reseau)")
exp = once(exp, "return \"Expérience de combat", 'return ("%d consultations sur historique\\n"%consultations)+"Expérience de combat')
exp = once(exp, 'return {"combats":combats', 'return {"consultations":consultations,"erreur_absolue_moyenne":erreur_totale/consultations if consultations else null,"combats":combats')
out[EXP] = exp.encode()
net = once(base[NET].decode(), "Pilotage 121c", "Pilotage 121d")
net = once(net, "var choix:String=pilote.choisir(domaine,options)", """var choix:String=pilote.choisir(domaine,options)
	# Autonomie107 compte déjà les arbitrages Action à plusieurs options.
	# Inclure les autres appels réels sans compter deux fois cet arbitrage.
	if choix!="" and (domaine!="Action" or options.size()==1):consultations+=1""")
net = once(net, "%d consultations   •   %d choix modifiés", "%d consultations en direct   •   %d actions modifiées")
net = once(net, 'if dernier!="":s+=', '''if consultations==0:s+="\\nAucune décision du pilote enregistrée en direct. Lance une bataille avec Menu IA activé."
	if dernier!="":s+=''')
out[NET] = net.encode()
menu = base[DIAG].decode().replace("CHRONOS 121c","CHRONOS 121d").replace("CHRONOS   /   121c","CHRONOS   /   121d")
for path, data in out.items():
    menu = once(menu, sha(base[path]), sha(data))
out[DIAG] = menu.encode()
diag = sha(out[DIAG])
uid = "121d-pilote-" + diag[:12]
copies = {LAB:"AtelierSecours109k-121d.dat", DIAG:"Secours109-D121d.dat"}
for path, name in copies.items():
    out["ovni/"+name] = out[path]
for script in ("AtelierSecours109k", "RechercheSecours109g", "Secours109"):
    path = "ovni/"+script+".gd"
    text = base[path].decode()
    start = text.index("[", text.index("const VERSIONS"))+1
    entry = json.JSONDecoder().raw_decode(text[start:].lstrip())[0]
    assert entry["id"] == BASE
    entry.update(id=uid,version="121d",diag=diag)
    if script=="AtelierSecours109k":
        entry.update(sha=sha(out[LAB]),source=copies[LAB])
    elif script=="Secours109":
        text = once(text, '"121b","121c"]','"121b","121c","121d"]')
        text = once(text, "const SOURCES := {", 'const SOURCES := {\n  "'+diag+'": "'+copies[DIAG]+'",')
    else:
        for i in (18,24):
            text = once(text,f"VERSIONS[{i}]",f"VERSIONS[{i+1}]")
        text = once(text,'if version.version in ["109s"', 'if version.version=="121d":return trouve.get("ovni/Diagnostic47.gd")==version.diag and confirme(VERSIONS[1])\n\tif version.version in ["109s"')
    out[path]=(text[:start]+"\n  "+json.dumps(entry)+","+text[start:]).encode()
manifest=dict(id=uid,requires=[BASE],title="121d • Consultations du réseau d’Alina",summary="Ferme et rouvre le projet sans enregistrer. Mes progrès distingue le direct de la relecture.",entries=[])
archive=ancien["PACKS"]/"121d-Alina.zip"
with zipfile.ZipFile(archive,"w") as z:
    def write(name,data):
        z.writestr(zipfile.ZipInfo(name,(2026,1,1,0,0,0)),data,compress_type=zipfile.ZIP_DEFLATED)
    for path,data in out.items():
        entry=dict(path=path,op="write",sha256=sha(data))
        if path in base:
            old=sha(base[path])
            entry=dict(path=path,op="legacy",old=old,normalized=old,new=sha(data))
        manifest["entries"].append(entry)
        write("payloads/"+path+".bin",data)
    write("manifest.json",json.dumps(manifest,ensure_ascii=False).encode())
print(uid,sha(archive.read_bytes()))
