def modele_present():
    try:
        with socket.create_connection(("127.0.0.1", 18770), timeout=0.6):
            return True
    except OSError:
        return False


def retrouver_relais():
    # Même test signé que dans Godot. Ne jamais fermer un autre service.
    from http.client import HTTPConnection, HTTPException
    session = HTTPConnection("127.0.0.1", 18771, timeout=4)
    try:
        question = encoded({"action": "test", "nonce": secrets.token_hex(16)})
        session.request("POST", "/alina109i", question, {
            "Content-Type": "application/json",
            "X-Alina": hmac.digest(key, question, "sha256").hex()
        })
        rep = session.getresponse()
        if rep.status == 403:
            raise SystemExit("Port 18771 • test refusé. Vérifie la session du relais et son code. Aucun processus arrêté.")
        texte = rep.read(32769)
        attendu = hmac.digest(key, question + b"\n" + texte, "sha256").hex()
        if (rep.status != 200 or len(texte) > 32768
                or not hmac.compare_digest(attendu, rep.getheader("X-Alina", ""))):
            raise ValueError()
        info = json.loads(texte)
        if not isinstance(info, dict) or info.get("etat") != "pret":
            raise ValueError()
    except (HTTPException, OSError, ValueError, TypeError):
        raise SystemExit("Port 18771 occupé • relais non vérifié. Garde la session existante. Réessaie après son démarrage.")
    finally:
        session.close()
    if info.get("duo") != 117:
        raise SystemExit("Ancien relais Alina reconnu. Attends la fin du calcul, puis Ctrl+C dans sa session et bash ~/alina121g.sh pour activer les compagnons.")
    print("Relais Alina déjà actif et vérifié • B2, compagnons et analyses. Garde sa session ouverte.")
    if not modele_present():
        print("Le modèle ne répond pas sur 18770. Lance bash ~/chronos70.sh dans une autre session.")
    print("Si nécessaire, saisis ce code privé uniquement dans le jeu :", key.decode())
    raise SystemExit(0)


try:
    server = HTTPServer(("127.0.0.1", 18771), Relay)
except OSError as err:
    import errno
    if err.errno != errno.EADDRINUSE:
        raise SystemExit("Écoute locale impossible sur 18771. Vérifie les droits de Termux.")
    retrouver_relais()
