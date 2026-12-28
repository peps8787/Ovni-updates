# Alina 109t · Mes propositions et rendu adaptatif

## Premier lancement sur Android

1. Dans **Mise facile**, installe la mise à jour après la 109s officielle. Le ZIP contient le modèle et son animation. Laisse Godot terminer l’import. Ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie que le laboratoire affiche **109t**. Si Guardian indique un changement, consulte le [guide de reprise](Reprise109k.md).
2. Garde le modèle local de Chronos actif dans Termux. Si tu as déjà le relais associé, conserve ton code et relance-le au besoin avec `bash ~/alina109i.sh`. Le serveur seul se lance avec `bash ~/chronos70.sh` pour une installation sans relais. [Installation de Chronos](Chronos70.md) · [Relais associé](Alina109q.md).
3. Entre deux combats, ouvre **Menu IA → Alina → Mes propositions · Droïde**. Laisse le jeu au premier plan. La première ouverture demande automatiquement deux programmes à Alina. Le sélecteur en haut permet de passer de **Suivre Alina** à **Tirer**. La génération prend du temps et les réponses peuvent être différentes sur chaque appareil.
4. Si Termux était fermé, démarre-le puis touche **Réessayer**. **Auto OFF** conserve la file et empêche le départ des demandes. **STOP immédiat** ferme Chronos et coupe la requête du jeu. Rouvre volontairement l’atelier pour reprendre les demandes en attente.

La connexion à un relais déjà associé est contrôlée par une requête signée. Le modèle reçoit les exercices directement sur le téléphone au port 18770. L’application ne peut pas lancer Termux à la place du joueur. Les fiches du droïde restent locales. Les analyses de combats continuent à utiliser leur circuit habituel. Termine toute analyse en attente avant d’ouvrir le droïde.

## Voir, essayer, réviser

- **Marche B2** montre l’animation Motion déjà fournie. **Ébauche** revient au corps simplifié. **Articulation** signale en jaune l’os choisi par Alina. Elle associe un os du personnage du jeu à un os du B2 à chaque fiche, à partir de noms extraits des deux squelettes. Une association incorrecte bloque la validation. Le fichier 3D original reste intact.
- **Tester** lance la règle sélectionnée pendant huit secondes dans une scène séparée. Le repère turquoise représente Alina. Elle tourne, s’arrête et repart. Le repère violet représente le joueur qui s’éloigne. Le bloc rouge est la cible. Les compteurs de suivi sont exprimés en pas de simulation à 30 Hz. Pour le tir, vérifie le nombre de tirs, les touches et l’immobilité du droïde.
- **Valider** active une version testée sur la piste. **Refuser** classe un brouillon. **Retirer** rétablit la version précédente disponible de la même fonction. **Essai groupé** combine les règles validées. Les décisions restent indépendantes. Le droïde ne participe pas encore au combat du Temple.
- Après un essai, Alina reçoit la règle précédente et les mesures. Elle peut proposer une correction, améliorer sa version ou développer une idée après réussite des deux exercices. Choisis la nouvelle fiche dans la liste. **Faire réviser** reprend la fiche sélectionnée, même ancienne. **Nouvelle idée** demande une initiative. Le texte du modèle peut contredire le programme. Seuls les résultats de la piste indiquent ce qui s’est réellement passé.
- **Copier le journal** garde les réponses, les versions, les mesures et les décisions. La mémoire est locale, sans entraînement des poids du modèle. Chaque proposition est une instruction conditionnelle avec un vocabulaire limité. Les scripts libres du modèle ne sont jamais exécutés.

## Optimiser sans interrompre le combat

Le raccourci **Optimiser**, l’option **Optimiser le jeu sur mon téléphone** et la commande « optimise » pilotent le même réglage. Le dialogue de Chronos laisse un combat actif se poursuivre. Pour arrêter la partie le temps de discuter, utilise la pause manuelle. L’optimisation respecte cette pause.

Alina compare les réglages disponibles de détail, résolution 3D, anticrénelage et ombres du soleil. Elle teste un seul changement à la fois sur trois relevés, conserve une préférence locale par moteur de rendu et plafond de FPS, puis annule les essais sans gain suffisant. Les périodes en pause, les écrans du laboratoire et les combats figés sont exclus. Les réglages graphiques sont réversibles. Aucun soldat supprimé, aucune réduction de la cadence des unités, aucun changement du plafond de FPS.

Compare les relevés sur le même trajet et avec le même plafond. Les essais sur ordinateur vérifient le fonctionnement. Le gain réel dépend du téléphone.

## Référence

[STAR WARS DROIDE B2 BY OSCAR CREATIVO](https://sketchfab.com/3d-models/star-wars-droide-b2-by-oscar-creativo-bb52ea58e9f04427b9b9bf4b829e0810) par [OSCAR CREATIVO](https://sketchfab.com/oscar_creativo). Licence déclarée dans le GLB [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Modèle fourni inchangé. Échelle et lecture de l’animation adaptées en mémoire.
