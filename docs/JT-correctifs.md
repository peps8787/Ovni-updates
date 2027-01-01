# JT des correctifs · 137

## Créations d’Ahsoka

La [137](Gestes137.md) ajoute des séquences complètes pour le repos, la marche, la garde et la frappe. Le laboratoire et le Temple lisent les mêmes poses. La création locale fonctionne sans Termux. Qwen peut dessiner une trajectoire soumise aux mêmes essais. Le bouton **Créer de zéro** se trouve dans **Ahsoka • Auto → École**. Les essais de la 136a restent disponibles en combat.

## Essais en pleine partie

Après Mise facile, fermer et rouvrir le projet. Activer l’atelier des compagnons et le mode Libre ou Menaces dans le Temple. Dans **Mes compagnons → Ahsoka • Auto → Journal des essais**, chercher « Combat local ». Le journal garde les 24 dernières entrées. Les séances complètes du modèle 3D et les propositions Qwen reprennent hors combat. Les avis tactiques de Termux restent disponibles.

- En partie, Alina teste une variante locale d’Ahsoka à la fois, sur la vitesse d’approche ou la distance de déclenchement du sabre. Elle prépare puis évalue sur deux passages distincts du minuteur. Elle attend la fin de la frappe pour appliquer un réglage.
- Après au moins trois secondes, la cadence visée est de 15 s dès 20 FPS et de 30 s à 10–19 FPS. Sous 10 FPS ou après une image de plus de 120 ms, le prochain essai attend au moins deux secondes de retour au calme. La surchauffe, la suspension ou STOP interrompent les essais. Aucun rattrapage en rafale.
- Le banc existant vérifie les trois approches, la couverture, le rappel et le détour. Un score inférieur reste refusé. À égalité, une distance plus courte peut être retenue si elle aurait conservé tous les départs réussis observés (au moins un) et différé au moins deux ratés. Cette estimation sur les douze derniers arcs exploitables du réglage en cours ne prédit pas les touches futures.
- Les fenêtres interrompues sans résultat sont ignorées. Les impacts sont pris en compte immédiatement. Les échantillons de combat restent en mémoire. Les programmes et leur journal utilisent la sauvegarde de la 136 à la sortie du combat, à la suspension ou à la fermeture normale. Un arrêt brutal peut perdre les dernières modifications.
- Les règles générales d’Alina et les corrections manuelles sont inchangées.

Pour reconstruire, exécuter `python3 outils/136a/build.py` depuis la racine. Sur une copie importée avec Godot 4.4.1 et un profil de test vide, appliquer le ZIP après la 136. Copier `tests/136a/Combat.gd` à la racine du jeu et lancer `TEST_DUO=1 godot --headless --fixed-fps 60 -s Combat.gd -- Test188`, puis répéter avec `Test188Bis` et un autre profil. Ce test contrôle les scènes en injectant les FPS, des événements de frappe et une alerte thermique. Il ne mesure pas les performances sur Android.


## Mission 1 en test

Dans Mes compagnons → Ahsoka • Auto, vérifier que les essais sont actifs. Conserver l’autorisation de l’atelier et le relais associé pour Qwen. Fermer la vue des cartes. Les deux rotations indépendantes commencent par Ahsoka, Ahsoka, B2, Ahsoka, Ahsoka, 212. La création automatique de cartes, les essais de carte et l’import automatique de navette sont suspendus. Les tickets déjà transmis peuvent finir.

Hors combat, vérifier le journal des essais après 60 secondes et l’école de mouvement sur deux minutes. Le moteur génère des programmes dans les limites du langage de la 135. Un candidat refusé ne remplace pas le programme retenu. En combat Libre ou Menaces, contrôler la marche, les attaques et le soutien. Vérifier les avis tactiques Termux puis comparer les mesures au retour. Vérifier STOP, pause thermique, redémarrage et conservation des programmes. Aucun test Android réalisé ici.

## Retours du joueur à reproduire séparément

- Anakin arrive, reste bloqué et tombe sans utiliser ses pouvoirs. Enregistrer positions, cible, portée, visibilité et délais de chaque pouvoir. Rejouer l’encerclement et vérifier bulle, dégagement, projection d’un soldat contre un autre et attaques au sabre.
- À réception du dossier de navigation d’Alina, comparer les mêmes trajets avec et sans ses règles, sur les alliés puis le boss. Garder Alina inchangée. Mesurer temps immobile, gain de distance, collisions, détours et FPS.
- Les alliés restent groupés. Tester une dispersion vers des postes distincts pour gagner du terrain. Relever les refus de poste et la couverture.
- Rex demande une reproduction précise du défaut avant diagnostic.
- Canonniers de Taba, conserver les modèles réussis et isoler la panne d’intégration en partie. Navettes, reprendre le ticket existant de mise à l’échelle.

Ces points restent ouverts et ne sont pas inclus dans le correctif de planification.
