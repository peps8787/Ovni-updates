# Alina 109u · Leçons et montages du droïde

## Ouvrir l’atelier

1. Lance **Mise facile**. La 109u s’installe après la [109t](Alina109t.md) et réutilise son modèle B2. Laisse Godot terminer l’import. Ferme et rouvre le projet **sans enregistrer les anciens scripts**. Vérifie que le laboratoire affiche **109u**. Si Guardian signale encore un changement après la réouverture, consulte le [guide de reprise](Reprise109k.md).
2. Garde Chronos actif dans Termux. Si le [relais 109q](Alina109q.md) est déjà associé, garde cette association. Relance seulement une session arrêtée avec `bash ~/alina109i.sh`. Si le port est occupé, vérifie la session en cours. Si tu utilises le [modèle seul](Chronos70.md), utilise `bash ~/chronos70.sh`.
3. Entre deux combats, ouvre **Menu IA → Alina → Mes propositions · Droïde**. Avec un journal vierge, Alina reçoit deux exercices, le suivi et le tir virtuel. Elle écrit les règles sur ton téléphone. Si tu as déjà des fiches, sélectionne celle que tu veux reprendre.
4. Laisse l’atelier au premier plan pendant la génération. **Auto OFF** conserve les demandes et coupe leur envoi. Touche ce bouton pour réactiver la file. **STOP immédiat** interrompt la requête du jeu. Après une interruption, rouvre l’atelier puis touche **Réessayer** si nécessaire. Si tu as volontairement déconnecté Chronos, choisis à nouveau le modèle local. Une demande interrompue peut devoir recommencer.

## Lire une fiche et décider

- **Bibliothèque** donne accès aux neuf chapitres RB-4 de Claude corrigés par ChatGPT/Codex et à six exercices de ChatGPT/Codex. L’atelier peut aussi retrouver tes propres leçons dans le carnet. « Transmise » signifie qu’Alina a reçu l’extrait. « Citée » indique le passage qu’elle a désigné.
- **Préciser la leçon** demande une nouvelle explication de la même proposition. **Faire réviser** demande une nouvelle version, y compris pour une fiche refusée. Les explications peuvent contenir des erreurs. Compare le programme, l’extrait cité et les mesures.
- **Tester** lance une piste de huit secondes. Vérifie par exemple vers qui le droïde se déplace, puis compare les tirs aux touches. Seule la rubrique **Mesures du laboratoire** rapporte les essais exécutés. Un résultat sur cette piste ne garantit pas la réussite dans une autre scène.
- **Valider** active une proposition admissible sur la piste. **Refuser**, **Retirer** et **Restaurer** permettent de garder la main sur chaque version. **Essai groupé** réunit les règles actives. Le suivi et le tir se gèrent séparément. Le droïde reste dans l’atelier.
- **Copier le journal** copie les réponses et les mesures. Relis le contenu avant de le partager, il peut inclure des extraits de ton carnet. La mémoire est locale. Les poids de Qwen restent inchangés.

## Construire une pièce

**Marche B2** et **Voir les os** permettent d’examiner la référence. **Créer une pièce** ouvre un emplacement sur la copie de travail. Alina choisit une forme, ses dimensions, ses axes, sa couleur, son matériau et son point d’attache. **Tester le montage** indique les centres et les dimensions produits. Vérifie aussi le placement à l’écran. **Montage validé** réaffiche les pièces acceptées.

Le montage accepte huit emplacements. Si une pièce sert de support, retire ses enfants ou fais réviser leur attache avant de la retirer. Un parent absent ou une boucle bloque le montage. En cas de journal illisible, **Restaurer la sauvegarde** est proposé si une copie valide existe. Le journal est limité à 512 Kio. Une écriture qui dépasse cette limite est refusée.

## Contrôler le rendu

Demande « bilan optimisation » à Chronos dans une scène 3D. L’observation relève notamment lumières, ombres, effets, matériaux et origines de maillages hors champ. Elle ne mesure pas directement leur coût GPU. L’optimiseur compare un réglage à la fois sur trois relevés avant et après. Il peut revenir sur le niveau de détail, la résolution 3D, l’anticrénelage ou les ombres. La pause manuelle reste disponible. Les mesures en pause ou avec une simulation ralentie sont exclues.

Sur le téléphone, contrôle le toucher, la lisibilité et l’animation, le passage par Termux, la reprise après veille, la mémoire et la chauffe. Compare les FPS en combat actif sur un trajet similaire avec le même plafond. Les essais Linux ne donnent aucune estimation de gain sur Android.

[Référence B2 d’Oscar Creativo et licence dans la 109t](Alina109t.md#référence) · Modèle conservé à l’identique.
