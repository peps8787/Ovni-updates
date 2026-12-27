# Mise facile • 107d à 109 sur le lanceur Play

Si le lancement indique « 107d • Passage introuvable, installation annulée » pour `play/Controls.gd`, conserve le projet et son dossier caché `.temple_modules`. Ferme les scripts ouverts, relance avec **Mise facile au lancement** activée et attends le message de fin. Après installation, ferme et rouvre le projet sans enregistrer une ancienne version des scripts. À partir de la 109, touche **Mise facile • vérifier maintenant** au lancement pour chercher les mises à jour.

## Pourquoi quatre mises à jour peuvent rester en attente

La 107d d’origine cherche le bouton « Libre ». La 53 l’a remplacé par « 120 FPS », que la 107b peut conserver. La 107d échoue alors avant toute écriture. Les fichiers réservés et les dépendances bloquent aussi les 107e, 108 et 109. Même avec la 107d installée, la 109 attend l’empreinte d’un lanceur sans les boutons de la 06.

Les ZIP de compatibilité sont joints aux publications correspondantes. Chaque variante partage l’identifiant et les prérequis de sa version. Le gestionnaire peut ainsi lever le blocage avant de traiter la suite. Un refus intermédiaire peut apparaître dans les logs. C’est le message final qui indique si une mise à jour reste en attente.

| Publication | Variante | Effet |
|---|---|---|
| [107d](https://github.com/peps8787/Ovni-updates/releases/tag/maj-0ee39be2281540b7) | [107d-Compat-FPS.zip](../compatibilite/107d-Compat-FPS.zip) | Reconnaît le bloc « 120 FPS » de la 53 et applique les changements de la 107d, dont le retour de « Libre ». |
| [109](https://github.com/peps8787/Ovni-updates/releases/tag/maj-9a8420a173f9cd06) | [109-Compat-Play.zip](../compatibilite/109-Compat-Play.zip) | Installe les mêmes scripts du laboratoire. Modifie seulement deux passages du lanceur pour garder Play, Menu principal et les journaux existants. |

Si une attente persiste, conserve le premier message complet et la ligne de la console « Mise facile » correspondante. [Le guide de diagnostic](Mise-facile-52.md) explique comment comparer les passages. Ne remplace pas tout le fichier et ne crée pas de faux journal.

## Vérification

Godot 4.7.2 sans rendu, avec les gestionnaires du projet et des copies de test. L’erreur a été reproduite avec le bloc FPS de la 53. Cinq combinaisons de lanceur, panneau FPS et ordre des variantes ont installé la suite jusqu’à la 109. Le second passage affiche « Jeu à jour ». Sur un bouton modifié non reconnu, le gestionnaire laisse les scripts intacts. Le contenu exact du projet Android reste à vérifier sur l’appareil.
