# Alina 109i · Continuer une analyse quand Android suspend le jeu

Après la prise en charge du combat, Termux poursuit le calcul et écrit la proposition sur le téléphone. Au retour, Alina vérifie le combat et la correction avant de l’ajouter à **Mes corrections**. Tu décides toujours si elle sera appliquée.

## Première installation

1. Dans **Mise facile**, installe la 109h puis la 109i. Ferme et rouvre le projet Godot sans réenregistrer les anciens scripts. Si nécessaire, réarme Guardian et démarre CHRONOS.
2. Ouvre **Menu IA → Alina → Relais Termux → Copier la commande**.
3. Dans Termux, arrête l’ancien serveur avec **Ctrl+C**. Colle la commande et valide. Elle vérifie le [lanceur](alina109i.sh), installe Python et curl si nécessaire, puis lance ton modèle avec le fichier existant `~/chronos70.sh`. Le premier démarrage nécessite Internet. Si le fichier manque, installe d’abord [Chronos 70](Chronos70.md).
4. Note le **code privé à 12 chiffres** affiché dans Termux. Si les messages du modèle le masquent, remonte dans le terminal. Reviens dans le jeu, redémarre CHRONOS si nécessaire et saisis le code dans **Relais Termux → Associer**. Attends **Relais associé**. Garde ce code pour toi.

Si le presse-papiers est indisponible, voici la même commande à exécuter dans Termux.

```bash
curl -fsSL --proto '=https' --proto-redir '=https' https://raw.githubusercontent.com/peps8787/Ovni-updates/main/docs/alina109i.sh -o ~/alina109i.sh.part && echo '891aacb8bfc7c2f8048c4e1cefd0a760e9b557a7d65d601d8e7bfcd3d31852ef  alina109i.sh.part' | (cd ~ && sha256sum -c -) && mv ~/alina109i.sh.part ~/alina109i.sh && bash ~/alina109i.sh
```

## Les fois suivantes

Si tu as arrêté Termux, relance **une seule commande** avant le combat.

```bash
bash ~/alina109i.sh
```

Laisse la session ouverte. Le lanceur réutilise le serveur local s’il est déjà actif. Sinon il le démarre. L’association est mémorisée. Sans association, la 109i conserve le fonctionnement direct de la 109h.

- Après un combat avec incident, attends **Termux analyse le combat** dans **Mes corrections** avant de changer d’application. À ce stade, le relais a reçu la demande. Pendant **Transmission à Termux**, elle peut encore être interrompue.
- Une fois la proposition écrite, Termux affiche **brouillon enregistré**. Les fichiers JSON restent dans `~/.local/share/alina109i/brouillons/`, dossier privé de Termux. Une réponse invalide, une erreur du modèle ou une variation nulle produit un état de fin sans nouveau brouillon.
- Rouvre le jeu et démarre CHRONOS si nécessaire. Si le relais était inaccessible, relance-le puis touche **Mes corrections → Récupérer** avant le combat suivant. Un ticket lie la réponse au dernier combat. Les doublons et les lignes déjà réservées sont ignorés. Un brouillon peut rester dans Termux sans être importé, par exemple si le journal de 100 fiches est plein.
- **Annuler l’analyse**, **STOP** et le début du combat suivant abandonnent le ticket et demandent au relais d’arrêter le calcul. Une coupure de connexion peut empêcher cette demande d’arriver. Les fichiers déjà écrits restent dans Termux. **Désactiver** retire l’association dans le jeu. **Ctrl+C** ferme le relais et le modèle qu’il a lancé.

## Limites et vérifications

Le jeu doit encore pouvoir transmettre le bilan. Pendant la suspension totale de Godot, ses contrôles de température et Guardian ne peuvent pas s’exécuter. Ils reprennent avant l’import. Le calcul du relais est limité à 300 secondes. Arrête la session si le téléphone chauffe. Si Android suspend aussi Termux, le calcul peut attendre. S’il tue Termux avant l’écriture, il faut relancer l’analyse.

Le relais écoute uniquement sur `127.0.0.1:18771`. Le code d’association authentifie les requêtes et réponses du relais. Le modèle Chronos reste sur `127.0.0.1:18770`. Le calcul utilise le modèle local. Aucune permission de stockage partagé n’est nécessaire.

Test Linux avec Godot 4.4.1 et un modèle simulé. Le test arrête temporairement le processus Godot avec SIGSTOP et vérifie le fichier avant de le réveiller. Il couvre aussi le redémarrage, la reprise après une alerte thermique simulée, STOP, un code incorrect et le mode direct. Essai sur téléphone à confirmer.

```bash
GODOT=/chemin/vers/godot python3 tests/109i/relais.py /chemin/vers/projet/ovni
```
