# Passation du relais 140a

Le [correctif 140a](../correctifs/140a-Relais-32B.zip) s’ajoute à `140-cloudflare-22f41cf833de` sans remplacer l’archive précédente. Son identifiant est `140a-relais-fb9f31476c31`. Voir la [procédure courte sur téléphone](JT-correctifs.md#140a--relais-32b), les [essais et limites](../tests/140a/README.md) et la [construction](../outils/140a/build.py).

## Résultat de la publication

[GitHub Actions](https://github.com/peps8787/Ovni-updates/actions/runs/53151284517) a publié le [ZIP 140a](https://github.com/peps8787/Ovni-updates/releases/tag/maj-f76ce8c9c5553be7) depuis le commit `9d1eaac`. Le catalogue, les empreintes, les refus et les [deux réinstallations](../tests/140a/resultats/publication.log) sont vérifiés.

Le [32B local Q2_K](../tests/140a/resultats/qwen32.log) a créé **Dual Spin Thruster** sans exemple. Le relais a lu les 17 champs sans retouche. Le jeu a conservé l’attaque de 0,91 s après relance. Rejouée seule sur cible placée, elle a produit un impact dans chaque mode du Temple. Le [3B local Q4_K_M](../tests/140a/resultats/mixte.log) a pris le relais après un code 3036 simulé dans une série distincte. Les tests de transport Workers AI sont simulés. L’accès REST du téléphone reste à confirmer par la première série du jeu.

## Continuité de l’installation

Mise facile change quatre scripts, avec vérification des empreintes et sauvegarde des quatre originaux. Le menu indique 140a. Les fichiers de Guardian, les secours, la mémoire, le format du carnet et le bouton Copier 3B restent inchangés. L’association, la configuration privée, le blocage de quota par compte et le modèle local restent dans leurs emplacements habituels. Godot n'écrit pas dans le dossier privé de Termux.

Le bouton **Copier 32B** installe [alina140a.sh au commit e3c43f7](https://github.com/peps8787/Ovni-updates/blob/e3c43f7f27880130cbd7c6735f713241a2c8457e/docs/alina140a.sh). La première [révision 555b268](https://github.com/peps8787/Ovni-updates/blob/555b26830ccd20e3613c84b75328e17b98df5ecc/docs/alina140a.sh) lisait déjà sept formats. La révision intégrée ajoute la demande structurée et les motifs anonymes. Le bouton contrôle le SHA-256 avant de remplacer le lanceur. Il lance le script sans forcer la reconfiguration. Si cette révision tourne déjà, ne répète pas la copie. Si le fichier d’accès est absent, la saisie se fait localement. Un fichier privé illisible ou trop ouvert est préservé et le relais reste local.

Deux anciens jetons ont été signalés comme exposés. Recommander leur révocation et, si nécessaire, le remplacement local par un jeton Workers AI limité au compte. Ne jamais collecter de secret, d’historique, de capture de terminal ou de fichier privé. Le test d’activation de la 140 est historique et épinglé à l’ancien lecteur. Ne pas le faire relancer pour la 140a.

## Chemin d’une réponse

Seules les demandes de mouvement sur pistes vierges conformes au schéma du jeu sont éligibles. Qwen choisit le titre, le saut, le rythme et les quatorze courbes à chaque essai. Les pistes changent d’ordre. Aucune pose ni réponse précédente n’est fournie. Le mode JSON structuré est demandé au service. En cas de refus HTTP 400 ou 422 hors quota, le relais refait la demande sans l’option de schéma et conserve cette compatibilité pour la session. Une sortie inutilisable déclenche le secours local sans réparation des valeurs.

Dans **Gestes**, une ligne **Qwen 32B** confirme que le jeu a reçu un geste distant lisible. Le banc de nouveauté et de contact décide ensuite de son entrée au carnet. Un impact reste une mesure de combat distincte. Une ligne 3B affiche le motif du secours, y compris le format, la troncature ou les pistes refusées. La 140 reçoit le motif générique qu’elle connaît. Au code 3036, le 3B reprend l’essai courant et les suivants jusqu’au prochain jour UTC. STOP et la suspension annulent le ticket.

La forme exacte des deux anciennes réponses du joueur reste inconnue. Les essais publics en flux, les essais locaux et les transports simulés ne prouvent pas l’activation REST de son compte. Sur Android, seule la prochaine série de **Gestes** peut confirmer cette réception. Ne jamais demander au joueur de recommencer l’installation ni d’exposer ses données pour obtenir cette preuve.

[Passation historique de la 140](Passation140.md)
