# Mise facile • Diagnostiquer un correctif en attente

## Incident 52

Le message « 0 installé(s) • 1 à réessayer automatiquement • 52 • Temple et mesure FPS » indique que le gestionnaire a identifié le paquet et l’a laissé en attente. La capture ne précise pas pourquoi. La cause exacte sur Android et la réussite de la reprise sur cet appareil restent à confirmer.

## Que vérifier en premier ?

1. Conserver une copie du projet et de ses journaux. Relancer le projet avec Mise facile activée. Si 52d vient de s’installer, relancer une deuxième fois pour charger le gestionnaire modifié.
2. Relever le premier motif affiché et les lignes « Mise facile » dans la sortie Godot. Noter le numéro du correctif, la version de Godot, la dernière installation réussie et le chemin relatif concerné. Masquer les données privées.
3. Suivre la branche correspondante du tableau. Tester sur une copie avant publication.

| Motif | Vérification et action |
|---|---|
| Prérequis en attente | Comparer les identifiants de `requires` avec les journaux `.temple_modules/<id>/journal.json`. Traiter la dépendance manquante en premier. |
| Fichier en attente | Chercher le correctif précédent qui réserve le même chemin. Résoudre son erreur avant de réessayer. |
| Passage introuvable ou ambigu | Comparer le texte du script avec `anchor` et `replacement` dans le manifeste. Vérifier la casse, les espaces et les tabulations. Choisir un passage unique et stable. |
| GitHub indisponible ou téléchargement interrompu | Vérifier le réseau, la disponibilité de la Release, la taille et le SHA-256 du ZIP. Conserver les contrôles d’intégrité. |

Ne pas créer de faux journal, effacer l’historique ou forcer un remplacement global pour faire disparaître l’alerte.

## Ce que les essais ont montré

Sous Godot 4.7.2 sans rendu, la 52 s’installe sur la base 51 de test. Deux variantes ont reproduit un refus de la 52 puis une installation réussie de la 52b.

- Un panneau FPS plus ancien dans `play/Controls.gd` ne contenait pas le passage attendu.
- Un changement d’espacement dans `powers/Projection.gd` suffisait à empêcher la correspondance.

Ces essais reproduisent deux causes possibles. Ils ne permettent pas d’identifier celle du téléphone.

## Particularité des versions 52 et 52b

La [52](../correctifs/52-Temple.zip) demande la 51. La [52b](../correctifs/52b-Compat-Temple.zip) est une variante de secours qui utilise le même identifiant `52-secteurs-temple-f52a`. Le gestionnaire peut ainsi lever l’attente après réussite et éviter une double installation. La 52b conserve la visibilité par zones et la mesure FPS. Elle laisse en place les requêtes physiques et le comptage des unités existants.

Le journal commun ne garantit donc pas que toutes les optimisations de la 52 sont présentes. Vérifier les fichiers listés dans le journal avant de préparer une mise à jour qui dépend de ces optimisations. La [52d](../correctifs/52d-Diagnostic.zip) ajoute le motif de l’échec au message de reprise.

## Avant de publier la suite

- Donner un identifiant inédit à chaque évolution indépendante. Tester les deux chemins de mise à jour, depuis la 52 et depuis la 52b.
- Vérifier qu’un échec laisse les fichiers du paquet intacts, puis qu’une relance après succès ne réinstalle rien.
- En combat, ouvrir le panneau FPS pendant cinq secondes. Vérifier la moyenne, le pic, le mode Libre et les paliers de 10 à 120. Contrôler le retour du hall avant les marches et du parvis au demi-tour.
- Garder les soldats et les réglages FPS existants. Confirmer séparément les performances sur Android.
