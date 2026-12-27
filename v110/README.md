# Alina 110 · Sauvegarde de travail

Cette branche conserve les **27 scripts de départ** préparés pour la 110. Ils correspondent aux versions publiées jusqu’à la [109c](../docs/Alina109c.md). Le [correctif Guardian](../docs/Guardian109.md) est conservé séparément dans [109-Corrigee.zip](../correctifs/109-Corrigee.zip) au même titre que les autres mises à jour.

## État de la sauvegarde

- [base/](base/) contient les fichiers de référence du dossier `res://ovni/` utilisés pour préparer la 110. Le projet de jeu complet reste dans son dépôt d’origine.
- Les dossiers `code/` et `grand/` étaient vides lors de la sauvegarde. Les fichiers `.gitkeep` conservent leur place dans Git.
- [SHA256SUMS](SHA256SUMS) permet de vérifier les 27 fichiers avec `sha256sum --check SHA256SUMS` depuis `v110/`.

## Point de reprise

Aujourd’hui, [Recherche109c.gd](base/Recherche109c.gd#L11) sélectionne les conditions numériques admissibles dans [Autonomie107.gd](base/Autonomie107.gd). [Revision109.gd](base/Revision109.gd) indique le chemin et l’empreinte du script. [Atelier109.gd](base/Atelier109.gd) gère les propositions et [Suivi109b.gd](base/Suivi109b.gd) permet de comparer les résultats.

La 110 doit encore permettre à Alina d’explorer les scripts du jeu, de repérer les fonctions, puis de relier leurs appels et leurs dépendances. L’objectif est de l’aider à expliquer le choix d’une ligne après une bataille, tout en conservant **Enregistrer le brouillon**, **Accepter et appliquer**, le suivi des résultats et les contrôles de Guardian.

Cette sauvegarde ne contient aucun paquet 110 pour **Mise facile**. L’exploration de l’ensemble du jeu reste à développer et à tester.

## Feuille de route 110 à 115

L’objectif est qu’Alina t’aide à développer le jeu directement depuis Godot. Ces six étapes sont prévues pour les prochaines versions.

- [ ] **110 — Exploration** · Parcourir tous les scripts du jeu, identifier les fonctions et montrer leurs appels et leurs dépendances.
- [ ] **111 — Diagnostic** · Rechercher elle-même les causes des bugs, localiser les lignes concernées et expliquer comment vérifier ses hypothèses.
- [ ] **112 — Programmation** · Écrire ses propres corrections et proposer de nouvelles fonctionnalités.
- [ ] **113 — Expérimentation** · Tester ses modifications dans une copie du jeu et comparer les résultats avec la version d’origine.
- [ ] **114 — Apprentissage** · Mémoriser ses réussites et ses erreurs, réutiliser les leçons tirées des essais et mesurer ses progrès au fil des parties.
- [ ] **115 — Collaboration** · Comprendre tes demandes en langage naturel, chercher dans le code, programmer, tester et te présenter son travail.

### Garder la main sur les modifications

Pour chaque proposition, tu dois pouvoir choisir **Brouillon**, **Accepter** ou **Refuser**, puis **Restaurer** la version précédente si nécessaire. Alina attend ton accord avant d’appliquer un changement au jeu principal.

### Exemple de collaboration visée

> Alina, améliore le comportement des ennemis.

Alina retrouve les fonctions qui guident les ennemis, repère un problème et propose une modification. Elle rejoue une situation comparable dans une copie du jeu, puis te présente le code modifié, les résultats et les risques pour que tu décides.
