# OVNI · Reprise 123j · Mémoire et autocorrection d’Alina

**État du projet** — Le prototype et le banc Linux sont disponibles. La 123i reste la dernière version jouable publiée. La 123j demande encore le raccordement des commandes dans le jeu, les essais d’intégration et la fabrication du correctif Mise facile. Ne pas installer cette archive de développement dans le jeu.

## Pour la prochaine IA

Reprendre la branche [codex/alina-123j](https://github.com/peps8787/Ovni-updates/tree/codex/alina-123j) du dépôt peps8787/Ovni-updates. Base testée 123i, commit `0ba791fdcfc094c301a7d85f25f7283136fa499a`, module `123i-embarquement-419edddc59bc`. Garder le Temple, les commandes, les modes, les sauvegardes, les décisions et Guardian. Les sources et les essais de la 123i accompagnent la passation.

Le joueur veut retrouver tous les combats enregistrés et pouvoir lancer leur autocorrection en une seule opération. Le nombre doit suivre les combats réellement terminés, y compris au-delà de 150. Aucune invention de résultats pour les sessions interrompues. Les exports privés et les résultats de l'essai sur ses données sont à transmettre séparément du dépôt public.

## Diagnostic

- Le compteur cumulatif est `memoire.d.nombre`. La liste rapide `memoire.d.combats` garde 16 entrées. Dans `ovni/Memoire109.gd`, `valide` limite cette liste et `ajouter` enlève la première entrée au dépassement. Le fichier principal est plafonné à 524 288 octets. Augmenter seulement le nombre 16 casserait des contrôles et la rotation des archives.
- `Atelier109.afficher_fiche` utilise cette liste courte pour le sélecteur. `Fiche109p` conserve les bilans par blocs de 15. `Rapport109s.charger` rassemble les bilans, les faits et les anciens journaux. Les données détaillées et les simples bilans ont des niveaux de précision différents.
- Les modules historiques sont vérifiés par `Diagnostic47.gd`. Ne pas modifier leurs empreintes ni contourner les contrôles. Les deux parcours historiques de la 123i ont des versions différentes de certains scripts. Tester la 123h standard et la reprise du duel 121y après 123i.

## Code disponible

1. `outils/123j/Historique.gd` assemble les bilans, vérifie les identifiants, isole les interruptions, distingue les incidents documentés et manquants et lit des archives complémentaires. `conserver` écrit un fichier par combat dans `user://Alina123j/`. `relire_export` récupère les observations détaillées d’un ancien export uniquement lorsque les bilans correspondent. Il ne modifie ni les scores ni les décisions.
2. `outils/123j/Revision.gd` parcourt les combats, regroupe les incidents et compare des stratégies du laboratoire. Les changements proposés proviennent du catalogue du jeu. Les règles admissibles passent par les contrôles de compatibilité, de compilation, de sauvegarde et de relecture. Le gain en simulation ne garantit pas une amélioration en partie réelle. Les simulations de ce prototype restent distinctes du compteur historique.
3. `tests/123j/TestDonnees.gd` et `tests/123j/essai.sh` reproduisent l’essai sur une copie de développement importée sous Linux avec Godot 4.7.2. Le lanceur crée un profil temporaire distinct et refuse de remplacer un dossier memoire123j existant. Utiliser une nouvelle copie du jeu pour chaque essai.

```sh
bash tests/123j/essai.sh /chemin/vers/copie-123i /chemin/export-recent.json /chemin/export-anterieur.json
```

Le test utilise `assembler` sur les données exportées et vérifie la relecture du journal dans le profil temporaire. Le test ne valide pas encore la collecte des fichiers natifs sur Android. La version de test corrigée normalise les nombres JSON avant de comparer les journaux, ce qui évite de confondre des entiers avec leur représentation décimale après relecture.

## Travail restant, dans l’ordre

1. Créer une extension du laboratoire, chargée après la 123i, compatible avec les contrôles d’intégrité. Raccorder `Historique.conserver` à chaque nouvelle fin de combat confirmée et à la reprise des entrées récentes. Éviter les écritures pendant une partie ou quand la mémoire est bloquée. Tester les reprises après interruption et les copies illisibles.
2. Ajouter « Mémoire · tous les combats » près de « Mes corrections ». Appeler `charger(memoire)` et afficher les identifiants, bilans et lacunes. Prévoir la lecture facultative d’un ancien export local. Le prototype n’ajoute pas d’identifiants absents de la mémoire active par simple import.
3. Ajouter « Auto-corriger » avec le nombre réel de combats. Sur action explicite du joueur, appeler `commencer`, répartir les appels à `pas` sur plusieurs images, afficher les résultats et appeler `enregistrer` une seule fois après contrôle. Créer une instance de révision neuve pour chaque passage. Respecter STOP, mode privé, température, batterie, intégrité, disponibilité hors combat, refus et corrections antérieures. Prévoir l’annulation avant écriture et le retrait via le journal. Ne pas exécuter de code contenu dans un export.
4. Tester les archives réelles, les doublons, les redémarrages, la saturation du stockage, le refus, la reprise et la non-régression au-delà de 150 combats. Tester les gestes Android et les effets en combat. Le dépôt ne contient pas une copie autonome du jeu.
5. Générer et vérifier ensuite seulement le ZIP incrémental 123j avec la dépendance 123i. Utiliser une copie isolée pour valider l’installation, la relance et l’absence de doublons. Conserver les données du joueur hors de GitHub. Le dossier `correctifs/` sur main déclenche la diffusion automatique.
