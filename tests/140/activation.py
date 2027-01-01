"""Tester l'activation hors ligne, avec un dossier privé jetable et des accès fictifs."""
from contextlib import redirect_stdout
from io import StringIO
import json
from pathlib import Path
import tempfile
import time
from unittest.mock import patch

DEPOT = Path(__file__).resolve().parents[2]
RELAIS = (DEPOT / "docs/alina140.sh").read_bytes()
SCRIPT = (DEPOT / "outils/140/activer.sh").read_text()
CODE = SCRIPT.split("<<'ACTIVER'\n", 1)[1].split("\nACTIVER\n", 1)[0]
COMPTE = "a" * 32
JETON = "z" * 40
PISTES = "orientation buste tete genouG genouD pas brasG hautG coudeG lameG brasD hautD coudeD lameD".split()
GESTE = dict(dict.fromkeys(PISTES, "456"), idee="Essai", rythme="112", saut=0)


def exercice(home, statut=200, rep=None, *, appels=1, libre="o", prive=True, secret=JETON, actif=False):
    source = CODE
    saisie = libre + "\n"
    if prive:
        source = source.replace('COMPTE = ""', 'COMPTE = "' + COMPTE + '"')
    else:
        saisie = COMPTE + "\n" + saisie
    if rep is None:
        rep = dict(success=True, result=dict(response=json.dumps(GESTE)))
    terminal = StringIO()
    with patch.object(Path, "home", return_value=home), \
         patch("socket.socket") as port, \
         patch("builtins.open", side_effect=[StringIO(), StringIO(saisie)]), \
         patch("getpass.getpass", return_value=secret) as masque, \
         patch("subprocess.check_output", return_value=RELAIS), \
         patch("subprocess.Popen") as curl, redirect_stdout(terminal):
        port.return_value.__enter__.return_value.connect_ex.return_value = 0 if actif else 1
        curl.return_value.returncode = 0
        curl.return_value.communicate.return_value = (f"{json.dumps(rep)}\n{statut}".encode(), None)
        try:
            exec(source, {})
        except SystemExit as exc:
            print(exc)
        assert curl.call_count == appels
        if appels:
            masque.assert_called_once()
            commande = curl.call_args.args[0]
            assert JETON not in str(commande) and COMPTE not in str(commande)
            cfg = curl.return_value.communicate.call_args.args[0].decode()
            assert "/accounts/" + COMPTE + "/ai/run/@cf/qwen/qwen2.5-coder-32b-instruct" in cfg
            assert "Authorization: Bearer " + JETON in cfg
        if libre != "o" or actif:
            masque.assert_not_called()
    sortie = terminal.getvalue()
    assert JETON not in sortie and COMPTE not in sortie
    return sortie


def tester(home):
    dossier = home / ".local/share/alina109i"
    config = dossier / "workers140.json"
    lanceur = home / "alina140.sh"
    assert 'COMPTE = ""' in CODE
    assert "déjà lancé" in exercice(home, actif=True, appels=0)
    assert "Annulé" in exercice(home, libre="n", appels=0)
    assert "format incorrect" in exercice(home, secret=COMPTE, appels=0)
    assert not config.exists() and not lanceur.exists()
    lanceur.write_bytes(b"fichier inconnu")
    assert "Empreinte" in exercice(home, appels=0)
    assert lanceur.read_bytes() == b"fichier inconnu"
    lanceur.unlink()
    print("AVANT_OK • ports occupés, forfait, empreinte et confusion compte/jeton")
    for prive in (False, True):
        assert "Qwen 32B vérifié" in exercice(home, prive=prive)
        assert not (dossier / "code").exists()
        assert lanceur.read_bytes() == RELAIS
        assert json.loads(config.read_bytes()) == dict(compte=COMPTE, jeton=JETON)
        assert dossier.stat().st_mode & 0o777 == 0o700 and config.stat().st_mode & 0o777 == 0o600
    print("ACTIVATION_OK • compte saisi et prérempli, réponse simulée, droits 0700/0600")
    config.write_text('{"ancien":true}')
    for statut, rep, message in [
        (401, {}, "Accès refusé"),
        (403, {"errors": [{"message": JETON}]}, "Accès refusé"),
        (0, {}, "Échec"),
        (200, {"success": True, "result": {"response": "{}"}}, "illisible"),
        (429, {"errors": [{"code": 3040}]}, "occupé"),
        (429, {"errors": [{"code": 3036}]}, "Quota atteint"),
    ]:
        assert message in exercice(home, statut, rep)
        assert config.read_text() == '{"ancien":true}'
    assert "Quota déjà atteint" in exercice(home, appels=0)
    quota = dossier / ("quota140-" + COMPTE + ".json")
    assert json.loads(quota.read_bytes()) == int(time.time() // 86400)
    quota.write_text("0")
    assert "Qwen 32B vérifié" in exercice(home)
    print("REPRISE_OK • ancien accès préservé en cas de refus, réseau, réponse invalide, 3040 et 3036")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as dossier:
        tester(Path(dossier))
