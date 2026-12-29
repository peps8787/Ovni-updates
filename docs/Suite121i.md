> Note de développement antérieure au correctif de connexion. Voir [la fiche 121i](Alina121i.md) pour l'utilisation et les essais de la version finale.

# Alina 121i · Reprise après aa3dd6c

Repartir de la tête de codex/alina-121i. La branche main reste en 121h. Le [ZIP de test](../essais/121i/121i-Alina.zip) est hors diffusion. Lire [les objectifs](Passation121i.md) et [les limites du laboratoire](Reprise121i.md).

## Travaux déposés

- 2f74fd6 relie les choix du pilote, résultats contrôlés, effets différés ambigus, empreintes et réévaluation. Les 48 épisodes récents et six batailles sont conservés. Quand une classe représente moins de 20 % de la mémoire, les sept révisions supplémentaires sont suspendues. Mesurer ce changement contre un témoin 121h.
- e28354b ajoute Questions, exercices, rétention après relance et comparaison de batailles. Le joueur sélectionne la règle testée. Les notes ne sont ni interprétées ni exécutées. Les exercices logiques ne démontrent aucun transfert au combat.
- c51d100 teste le mode facultatif Réflexion Termux, OFF au démarrage. Relais 121h réel sur Linux, réponses du modèle simulées. AVIS_OK avec désactivation, chaleur, panne et réponse invalide.
- cd2bf5c distingue les refus avec voisins ou décor et le survivant au sol. Godot 4.4.1 Linux, banc complet sur copie reconstruite, BANC_121I_OK avec campagne et Test188. 17 choix et 4 apprentissages reliés dans ce passage. Aucun gain de victoire établi.
- aa3dd6c ajoute des statistiques descriptives et une vérification bornée des traversées. MURS_OK sur volume physique, porte ouverte, changement de hauteur, intervention, chute et interruption. Le banc complet précédent précède ce changement.

## À faire avant diffusion

Depuis la racine, sur copies jetables importées, avec GODOT pointant vers le moteur choisi et les deux ports locaux libres pour le dernier test.

    python -B outils/121i/build.py /tmp/121i-Alina.zip
    cmp /tmp/121i-Alina.zip essais/121i/121i-Alina.zip
    python -B tests/121i/banc.py COPIE_121H --test188 --campagne
    python -B tests/121i/avis.py COPIE_121I

Rejouer les deux lanceurs et secours Guardian. Vérifier les réponses obsolètes lors de changements de cible, les interruptions Android, les deux exports et Téléchargements sur téléphone. Comparer les modes ON et OFF à profil identique et en ordre inverse. Mesurer les coûts sur appareil et les erreurs sur scènes annotées inédites. Vérifier les mises à jour successives dans la file différée et les pertes tardives. Les alertes physiques restent des hypothèses. Garder STOP, les autorisations et les journaux privés. Ne pas publier de sauvegarde ni de clé. Revoir le titre et le résumé de l’archive de test avant toute diffusion.
