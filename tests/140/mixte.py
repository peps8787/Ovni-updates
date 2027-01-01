"""Cloudflare simulé uniquement dans la copie temporaire. Relais 140 et client Godot réels."""
import argparse, json, os, secrets, shutil, signal, subprocess, sys, tempfile, time
from pathlib import Path
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"137a"))
from liaison import couper_jeu

# Première attaque du banc 138. Le deuxième appel distant épuise le quota.
SIMULATION='''
save(config,dict(compte="b"*32,jeton="x"*40))
cloud=configuration()
tentatives=0
def transmettre(job):
    global tentatives
    tentatives+=1
    assert tentatives<=2
    if tentatives==1:
        time.sleep(2.5)
        return 200,dict(success=True,result={"response":json.dumps(ATTAQUE)})
    time.sleep(4)
    return 429,dict(errors=[dict(code=3036)])
'''

def run(args):
    with tempfile.TemporaryDirectory() as dossier:
        home=Path(dossier)
        cle=home/".local/share/alina109i/code"
        env=dict(os.environ, HOME=dossier, XDG_DATA_HOME=dossier+"/local",
                 XDG_CONFIG_HOME=dossier+"/config",XDG_CACHE_HOME=dossier+"/cache",
                 TEST_DUO="1",TAILLE_BANC="3b", CLE_BANC=str(cle),
                 STOP_BANC="1" if args.stop else "0", RETARD="0",CHARGE="0",RELAIS_139="1")
        if args.suspendre:env["SUSPENDRE_BANC"]="1"
        if not (args.suspendre or args.stop):env["BALISE_BANC"]=str(home/"partiel")
        lanceur="alina140a.sh" if args.relais140a else "alina140.sh"
        source=(HERE.parents[1]/"docs"/lanceur).read_text()
        attaque=(HERE.parent/"138/Libre.gd").read_text().split("const ATTAQUE=",1)[1].split("const ANCIEN",1)[0]
        if not args.relais140a:
            inject=SIMULATION.replace("json.dumps(ATTAQUE)",'json.dumps('+repr(dict(json.loads(attaque),idee="Onde libre"))+')')
            code=source.replace("def tenter140(job):",inject+"\ndef tenter140(job):")
        else:
            # Lancer la vraie 140a avec une association et une configuration préexistantes.
            code=source
            cle.parent.mkdir(parents=True)
            association=f"{secrets.randbelow(10**12):012d}"
            cle.write_text(association)
            config=cle.parent/"workers140.json"
            prive=json.dumps(dict(compte="b"*32,jeton="x"*40))
            config.write_text(prive)
            config.chmod(0o600)
            if args.reponse32:
                premier={"response":args.reponse32.read_text()}
                # Isoler le geste du 32B au Temple. Deux sorties locales tronquées
                # évitent de remplacer sa place par une attaque fictive plus récente.
                if args.temple and not args.gguf:env["ISOLER_32B"]="1"
            else:
                geste=dict(json.loads(attaque),idee="Onde libre")
                geste["brasG"]=list(map(int,geste["brasG"]))
                premier={"choices":[{"finish_reason":"stop","message":{"content":"```JSON\n"+json.dumps(geste)+"\n```"}}]}
            (home/"premier.json").write_text(json.dumps(premier))
            double=home/"curl"
            double.write_text("#!"+sys.executable+"\n"+(HERE.parent/"140a/transport.py").read_text())
            double.chmod(0o700)
            env.update(CURL_BANC=shutil.which("curl"), PATH=dossier+os.pathsep+env["PATH"],ALINA_LOCAL_140="")
        if args.gguf:
            modele=home/".local/share/chronos70/qwen2.5-3b-instruct-q4_k_m.gguf"
            modele.parent.mkdir(parents=True)
            modele.symlink_to(args.gguf.absolute())
            (home/lanceur).write_text(code)
            cmd=["bash",str(home/lanceur)]
        else:
            (home/"relais.py").write_text(code.split("exec python3 -u - <<'PY'\n",1)[1].rsplit("\nPY",1)[0])
            (home/"chronos140.sh").write_text('exec "$PYTHON_BANC" "$BANC" --modele\n')
            env.update(PYTHON_BANC=sys.executable,BANC=str(HERE.parent/"137a/liaison.py"))
            cmd=[sys.executable,"-u",str(home/"relais.py")]
        with (home/"relay.log").open("wb") as sortie:
            process=subprocess.Popen(cmd,env=env,cwd=home,start_new_session=True,stdout=sortie,stderr=subprocess.STDOUT)
        try:
            for i in range(4500):
                if args.relais140a:
                    if b"session ouverte" in (home/"relay.log").read_bytes():break
                elif cle.exists() and cle.stat().st_size==12:break
                assert process.poll() is None,"Démarrage du relais impossible"
                time.sleep(.02)
            else:raise AssertionError("Délai de démarrage du relais")
            assert cle.exists()
            jeu=["godot","--headless","--max-fps","60","-s",str(HERE/"Liaison.gd")]
            if env.get("BALISE_BANC"):couper_jeu(jeu,env,args.projet,home)
            def godot(cmd,mot):
                p=subprocess.run(cmd,cwd=args.projet,env=env,timeout=670,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
                assert cle.read_bytes() not in p.stdout
                print('\n'.join(l for l in p.stdout.decode().splitlines() if not l.startswith(("WARNING:","     at:"))))
                assert mot in p.stdout and b"ERROR:" not in p.stdout and not p.returncode
            godot(jeu,b"LIAISON_OK")
            tickets=list((cle.parent/"brouillons").glob("*.json"))
            assert len(tickets)==1
            r=json.loads(tickets[0].read_bytes())
            if args.relais140a:
                assert cle.read_text()==association and config.read_text()==prive
                assert not any(v.encode() in (home/"relay.log").read_bytes() for v in (association,"b"*32,"x"*40))
                if args.gguf:assert modele.samefile(args.gguf)
                print("PRIVE_OK • association et configuration conservées, aucune donnée privée dans les traces")
            if not env.get("BALISE_BANC"):
                assert r["etat"]=="annule"
                print("ANNULATION_OK")
                return
            assert r["origines"]==["Qwen 32B","Qwen 3B","Qwen 3B"] and r["motifs"]==["","quota","quota"]
            assert r["etat"]=="termine" and len(r["essais"])==3
            if args.relais140a:
                assert r["diagnostic140a"] and (home/"appels").read_text()=="2"
                if args.reponse32:assert json.loads(r["essais"][0])==json.loads(args.reponse32.read_text())
            if args.gguf:assert all(r["essais"])
            print("SERIE_OK • un seul ticket, trois essais",r["origines"])
            if args.temple:
                if env.get("ISOLER_32B"):
                    assert r["essais"][1:]==["",""]
                    print("ISOLEMENT_OK • les deux secours simulés sont tronqués")
                for mode in ["Test188","Test188Bis"]:
                    godot(["godot","--headless","--fixed-fps","60","--quit-after","350","-s",str(HERE/"Temple.gd"),"--",mode],b"TEMPLE_OK")
        finally:
            if process.poll() is None:os.killpg(process.pid,signal.SIGTERM)
            process.wait(timeout=10)

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("projet",type=Path)
    p.add_argument("--gguf",type=Path)
    p.add_argument("--relais140a",action="store_true")
    p.add_argument("--reponse32",type=Path,help="Objet JSON produit hors ligne sur des pistes vierges")
    p.add_argument("--temple",action="store_true")
    p.add_argument("--stop",action="store_true")
    p.add_argument("--suspendre",action="store_true")
    args=p.parse_args()
    if args.reponse32 and not args.relais140a:p.error("--reponse32 exige --relais140a")
    run(args)
