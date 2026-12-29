# Alina 121j · Piste B2

Base de développement [121i](Alina121i.md). La diffusion passe par le ZIP dans `correctifs/` sur `main` et la publication GitHub Actions. Une branche de travail seule ne déclenche aucune installation.

## Ce que les questions vérifient

Le laboratoire choisit des sujets prédéfinis à partir des événements locaux. Dans ces quatre exercices, le résultat attendu est « A et B ». Le texte d'une leçon reste une note. Seul le choix de règle est évalué sur les cas proposés. Ces réponses ne modifient aucune commande de combat.

| Sujet | Deux conditions à réunir | Interprétation |
| --- | --- | --- |
| Tir bloqué | Ligne dégagée et cible hostile | Autoriser le tir dans l'exercice. Une ligne obstruée ne compte pas comme un tir raté. |
| Déplacement | Ordre de marche maintenu et contact avec le mur | Signaler une paroi probable. |
| Assaut | Impact dans les deux premières secondes et aucune touche préalable | Suspecter un départ trop tôt. Il reste à en déterminer la cause. |
| Programmation B2 | Distance supérieure au seuil et ordre de suivi actif | Suivre Alina. La mission de tir est évaluée séparément. |

## Cas à reproduire sur la piste

Le B2 démarre à 1,5 m de son alliée. Une instruction qui attend une distance inférieure ou égale à 1 m avant d'avancer risque de rester inactive. Sur la mission de tir, attendre à moins de 1 m ne déclenche aucun tir vers la cible à 5 m. Le banc doit conserver ces échecs et mesurer séparément les variantes. Seule une décision humaine peut activer des règles sur la piste. Les initiatives, les pièces, les seuils de combat et les leçons restent en dehors du lot.

## Installer et essayer

1. Lance **Mise facile**. Après l’installation, ferme le jeu et rouvre le projet Godot sans enregistrer les scripts de la session précédente. Vérifie le titre **Laboratoire 121j**. Garde ton association Termux.
2. Entre deux combats, ouvre **Questions → Programmation B2 → Piste B2** ou **Mes propositions · Droïde**. Avec Auto activé, Alina examine les fiches à l’ouverture. Avec Auto coupé, touche **Vérifier les réussites**. Le modèle B2 doit être importé, avec son squelette et son animation.
3. Lis les résultats des huit secondes simulées. Les variantes locales essaient de corriger les comparaisons de distance et l’action de tir des fiches en échec. La piste mesure les règles séparément puis vérifie leur compatibilité. Chaque proposition indique son origine. Ces essais se font sur le téléphone, sans demander à Termux de réécrire les règles.
4. **Garder mes fiches** laisse le journal et la file intacts. **Valider les réussites** active le lot uniquement sur la piste. Le journal garde les anciennes fiches, la version précédente du fichier et le détail des révisions automatiques classées. Les demandes manuelles et les précisions restent dans la file. Sélectionne une fiche puis **Retirer** pour enlever sa règle.
5. Les quatre leçons restent indépendantes de cette validation. Pour en enseigner une, touche **Donner une leçon**, rédige ta note et choisis la règle logique à tester. Utilise **Tester**, puis **Tester le transfert**. Rouvre le jeu pour **Vérifier après relance**.

## Contrôles de la version

Depuis la racine du dépôt, reconstruire avec `python3 outils/121j/build.py /tmp/121j-Alina.zip` et comparer les octets au ZIP diffusé. Pour le test de la piste, copier `tests/121j/PisteB2.gd` à la racine d’une copie jetable 121j importée. Utiliser un HOME temporaire vide sans redirection XDG et sans session Termux. Lancer `godot --headless -s PisteB2.gd -- --copie-jetable` puis la même commande avec `reprise` à la fin. Les variantes `stop`, `refus` et `stockage` nécessitent chacune un nouveau profil vide.

Essais sous Godot 4.7.2 pour Linux sur un projet reconstitué, sans rendu. Le scénario de test du dépôt donne 240 pas de suivi sur 240, 30 arrêts sur 30, 60 pas de reprise sur 60 et 8 touches sur 8 tirs. Le tir vise une cible fixe sans obstacle. Ces chiffres ne prédisent ni la réussite en bataille ni les performances du téléphone. Les deux lanceurs 109m, la relance de Guardian, la restauration des scripts et le contrôle de rétention des leçons ont été testés sur des copies jetables.
