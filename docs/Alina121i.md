# Alina 121i · Connexion automatique à Termux

## Sur le téléphone

1. Dans le projet Godot, touche **Mise facile**. Après installation, ferme le jeu et rouvre le projet sans enregistrer les anciens scripts. Vérifie le titre **CHRONOS / 121i**. Si Guardian est verrouillé, utilise **Vérifier et réarmer Guardian**. En cas de refus, garde le verrou et relève le nom du fichier indiqué.
2. Garde une seule session du relais dans Termux. Si la 121g ou la 121h répond déjà, garde-la ouverte. Si la 121h est installée et arrêtée, lance `bash ~/alina121h.sh`. Le jeu ne lance aucun processus Android et ne ferme aucun service sur le téléphone.
3. Mets **CHRONOS ON**. Avec le code déjà enregistré, la ligne **Alina** du menu IA indique le contrôle du relais 18771 puis celui du modèle 18770. Attends **Termux connecté**. Cette mention décrit le dernier contrôle réussi.
4. Si le menu indique **à associer**, ouvre **Alina → Relais Termux**. Pour une première installation, utilise **Copier la commande** puis colle-la dans Termux. Entre les 12 chiffres privés dans le jeu une seule fois et touche **Associer**. Garde ce code hors des captures et de GitHub.
5. Pour vérifier le trajet complet, termine un combat avec Alina puis ouvre **Analyser un combat**. Lance une analyse et consulte **Mes corrections**. Le résultat reste un brouillon à valider. La vérification de la liaison seule ne crée aucune correction.

## Commandes et incidents

- **Connexion auto · OFF** conserve le code et bloque les nouvelles reprises automatiques du relais. Les fonctions directes du modèle, la gestion des tickets et le salon privé ont leurs propres commandes. **Désactiver** retire le code quand les travaux en cours le permettent. **STOP** arrête CHRONOS et annule la reprise prévue.
- **Vérifier** relit le code enregistré. **Réactiver tout** peut aussi relancer les séries des compagnons et la file B2. Le message d'un ancien script Termux peut encore proposer ce bouton. Il est facultatif pour la connexion.
- **18771 indisponible** indique que le relais ne répond pas. **18770 en chargement** indique que le modèle se prépare. En cas de panne temporaire, au plus cinq reprises sont espacées de 2, 4, 8, 16 et 30 secondes. Si le modèle seul manque, vérifie la session Chronos et, si elle est arrêtée, lance `bash ~/chronos70.sh` dans une autre session. Après les essais automatiques, touche **Vérifier**.
- **403** ou **relais non vérifié** interrompt les essais automatiques de cette tentative. L'association enregistrée est conservée. Vérifie la session et le code affiché par le relais choisi. Ne coupe pas un processus inconnu.
- Au retour de Termux, une session associée qui était active peut reprendre après le contrôle de Guardian. Un STOP ou une désactivation volontaire bloque la reprise. En cas de mise en veille par Android, vérifie que le processus est toujours ouvert.

## En bataille

**Réflexion Termux** reste OFF au départ. Sur demande, Alina envoie au modèle local un résumé tactique limité et affiche un conseil. Le pilote reste maître des commandes. Un conseil en retard après un changement de cible est écarté. Les observations physiques restent des hypothèses. Le laboratoire ajoute aussi **Comparer les batailles** et **Questions**. L'historique conserve six batailles et 48 décisions récentes. Le relevé des poids avant chaque apprentissage se fait au moment du traitement de chaque entrée de la file.

Les journaux, les codes et les exports du joueur restent sur son appareil. Le correctif n'ajoute aucune publication de ces données.

## Reproduire les essais

Utiliser des copies jetables du projet déjà importé avec les ressources de jeu, le modèle B2 de la 109t, les journaux antérieurs et les deux ports locaux libres. Exécuter les essais réseau successivement. Le constructeur refuse de produire directement dans le répertoire distribué.

```bash
python3 -B outils/121i/build.py /tmp/121i-Alina.zip
cmp /tmp/121i-Alina.zip correctifs/121i-Alina.zip
python3 -B tests/121i/banc.py COPIE_121H --test188 --campagne
python3 -B tests/121h/relais.py COPIE_121I auto
python3 -B tests/121h/relais.py COPIE_121I
python3 -B tests/121i/avis.py COPIE_121I
```

Banc sous Godot 4.8 Linux sans rendu, sur projet reconstitué. Les tests utilisent les scripts de relais du dépôt, des codes temporaires, un modèle HTTP simulé et des notifications Godot simulées. Couverture des lanceurs standard et Play, du passage successif 121f → g → h → i, des secours et des exports sur profils de test. L'archive requiert la 121h. Le lanceur garde sa commande manuelle **Mise facile**.

À vérifier sur téléphone réel, notamment la veille de Termux, les temps de réponse du modèle installé, le rendu des écrans, les performances et la sauvegarde dans Téléchargements. Aucune conclusion sur les gains de FPS ni sur la justesse des avis du modèle ne découle de ces essais.
