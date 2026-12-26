# Mise facile • Diagnostiquer un correctif en attente

## Incident 52

Le message « 0 installé(s) • 1 à réessayer automatiquement • 52 • Temple et mesure FPS » indique que le gestionnaire a identifié le paquet et l’a laissé en attente. La capture suivante, après la 52d, précise le motif pour la 52b.

### Cas Android confirmé pour la 52b

**Passage introuvable, installation annulée • `play/PlanV10.gd`.** La 52 et la 52b recherchaient toutes deux `func assemble(game,beach:bool):`. Le message apparaît si le fichier manque ou si le texte diffère. La version consultée du dépôt du jeu utilise `play/Maps.gd` avec chargement progressif. La capture seule ne distingue pas ces deux cas sur le téléphone.

La [52e](../correctifs/52e-Temple.zip) reprend le même identifiant et ne modifie que `play/Controls.gd`. Elle s’appuie sur le panneau FPS existant. Quand le chargement progressif est actif, elle le laisse gérer le hall. Elle gère la visibilité extérieure et ajoute la mesure FPS. Comme la 52b, elle conserve les calculs physiques et le comptage existants. Ne pas créer de fichier PlanV10 factice.

Godot a reproduit les deux refus sur une copie sans PlanV10, puis installé la 52e et affiché « Jeu à jour » au second passage. Confirmation sur le téléphone encore attendue.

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

- Donner un identifiant inédit à chaque évolution indépendante. Tester les trois variantes installées, 52, 52b et 52e. Le journal commun ne garantit pas la présence de PlanV10.gd.
- Vérifier qu’un échec laisse les fichiers du paquet intacts, puis qu’une relance après succès ne réinstalle rien.
- En combat, ouvrir le panneau FPS pendant cinq secondes. Vérifier la moyenne, le pic, le mode Libre et les paliers de 10 à 120. Contrôler le retour du hall avant les marches et du parvis au demi-tour.
- Garder les soldats et les réglages FPS existants. Confirmer séparément les performances sur Android.

## Contrôle de non-régression pour les prochaines publications

La première réparation a conservé la même dépendance au plan V10 que le paquet initial. Elle pouvait donc réussir sur les copies de développement et échouer sur la version à chargement progressif.

| Copie de test | Vérification avant diffusion |
|---|---|
| Temple avec `play/Maps.gd` sans `play/PlanV10.gd` | Le correctif commun s’installe sans créer de plan factice. Le chargement progressif reste maître de la visibilité du hall. |
| Temple avec plan V10 | Tester l’approche du hall, le demi-tour et le retour sur le parvis. Vérifier que les collisions restent actives. |
| Script présent avec signature différente | Vérifier le nombre de correspondances pour chaque remplacement. En cas de conflit, conserver les fichiers et signaler le chemin concerné. |
| Relance après un refus | Rejouer la file complète dans son ordre de publication, y compris les paquets refusés. Contrôler que la reprise vide la file et que la deuxième vérification ne réinstalle rien. |

Avant de diffuser, comparer les chemins du manifeste aux fichiers réellement disponibles dans chaque version prise en charge. Isoler les modifications propres à une carte si elles bloquent une fonctionnalité commune. Un ZIP valide sur GitHub ne suffit pas à démontrer sa compatibilité.

Pour chaque essai, consigner la version de départ, la carte, le premier message de refus, les fichiers modifiés et le résultat au second lancement. Les essais de visibilité de la 52e ont été réalisés dans Godot sans rendu, avec et sans chargement progressif. Les performances et le rendu sur Android restent à vérifier.
