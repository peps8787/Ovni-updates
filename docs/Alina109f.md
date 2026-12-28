# Alina 109f

Dans **Mise facile**, installe la 109c et **109 corrigée** avant la 109f. Si tu as des scripts ouverts dans Godot, ferme-les sans réenregistrer une ancienne version. Garde une copie du projet et de son dossier caché `.temple_modules`. Ferme puis rouvre le projet après l’installation.

## Analyser un combat

Démarre le [serveur local dans Termux](Chronos70.md) sur le port 18770. Active Guardian et CHRONOS et termine une bataille du Temple avec Alina en autonomie. Alina enregistre son bilan, puis lance une analyse si elle a repéré des incidents. Tu peux consulter **Menu IA → Alina → Analyser un combat**. Les tirs bloqués et les ratés prévus sont comptés séparément. Un ancien bilan peut encore les confondre avec des dégâts non confirmés.

Dans **Mes corrections**, une analyse peut prendre jusqu’à cinq minutes. Le compteur indique la durée. **Annuler l’analyse** interrompt la requête. **Relancer l’IA** permet de réessayer après avoir vérifié le serveur ou laissé refroidir le téléphone. STOP arrête CHRONOS. Un serveur accessible peut encore échouer à générer une réponse.

## Décider plus tard

Le modèle local choisit un seuil dans une fonction liée à l’incident et propose une variation. Le jeu reconstitue la ligne depuis la source vérifiée. Si la proposition est conforme et inédite, elle devient automatiquement un brouillon. Une observation seule, un refus ou une ligne inchangée ne crée aucune correction. Le journal conserve jusqu’à 100 fiches et ne supprime pas les corrections pour faire de la place.

- **Valider pour le prochain combat** vérifie la source et les conflits puis compile une copie en mémoire. La décision est locale et persistante. Le fichier installé reste intact.
- **Refuser** classe la proposition sans l’appliquer. **Rétablir la ligne d’origine** retire une correction active.
- **Mes progrès** compare jusqu’à cinq combats avant et après. Les constats restent dans le journal et alimentent les prochaines analyses. Vérifie la justification du modèle. La difficulté et la durée des combats peuvent influencer les résultats.

## Combat et croiseur

En Auto, en garde Protéger au point d’interposition, Alina peut désormais utiliser le pistolet hors de portée du sabre avec une ligne de tir libre. Dans le croiseur, une fois Aélis escortée et les deux sections déployées, neutraliser le dernier hostile du hangar déclenche l’embarquement. Le sabotage reste facultatif.

Essais sous Godot 4.4.1 sur Linux. Le rendu, la température et les délais sur téléphone Android restent à vérifier.
