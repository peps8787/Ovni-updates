# Reprise Codex · Alina 140

**La 140 est publiée dans Mise facile.** Repartir du dernier `main` de `peps8787/Ovni-updates`. Conserver cette publication et ses empreintes. Le travail restant porte sur la connexion réelle à Workers AI et les vérifications Android.

Le [test facultatif dans Termux](JT-correctifs.md#tester-le-32b-avant-de-jouer) réutilise le lanceur épinglé de la 140. Il demande une création sur pistes vierges et vérifie les quatorze courbes avant d’enregistrer le jeton. L’accès réel se vérifie sur le téléphone. Demander uniquement le message de résultat et le bilan anonymisé dans Gestes. La copie préremplie, le jeton et le code d’association doivent rester privés. Le ZIP et la commande du jeu restent inchangés.

## Ce qui a été livré

| Élément | Où le vérifier |
| --- | --- |
| [ZIP publié](https://github.com/peps8787/Ovni-updates/releases/download/maj-afc011887b7a5dd1/140-Cloudflare-32B.zip) | [Catalogue et réinstallation](../tests/140/resultats/publication.log) · [Action GitHub](https://github.com/peps8787/Ovni-updates/actions/runs/53142921681) |
| Lanceur vérifié et épinglé [bd8ced6](https://github.com/peps8787/Ovni-updates/commit/bd8ced6dd5ca59521fd0bf4491d7c02a423964c1) | [alina140.sh](alina140.sh) · configuration privée, API Workers AI, secours local par essai et conservation du quota |
| Correctif [2d4707d](https://github.com/peps8787/Ovni-updates/commit/2d4707d3f337743ca2a2d400a36fea614f769a3b) | [Construction sur la 139](../outils/140/build.py) · [gestes et abris du duo](../outils/140/duo140/) |
| Vérifications | [Résultats et commandes](../tests/140/README.md) · [procédure sur téléphone](JT-correctifs.md) |

La base requise est `139-invention-681e94117e59`. Le nouveau correctif porte l’identifiant `140-cloudflare-22f41cf833de`. Le jeu conserve les deux variantes du laboratoire, Guardian, STOP, les validations manuelles et la déconnexion volontaire. Le profil de connexion indique le modèle local chargé. Pour savoir qui a effectivement produit chaque essai, consulter **Gestes → Dernière série du relais 140**.

## Preuves et limites

- Godot 4.4.1 sous Linux. Sur les deux parcours, huit fichiers installés, cinq sauvegardes et une seconde vérification « Jeu à jour ». Aucun test sur le téléphone du joueur.
- [Série mixte](../tests/140/resultats/mixte.log). Le banc a simulé une réponse 32B puis le code 3036. Après fermeture forcée du jeu, le vrai 3B a terminé la même série. VortexSwipe a porté un coup sur chacune des deux scènes de test. BladeSentry a été classé au repos. Les trois origines sont relues après sauvegarde. Ces noms proviennent du banc de test, chaque joueur génère ses propres gestes.
- [B2 et 212](../tests/140/resultats/abris.log). Le moteur local compose leurs gestes et utilise les réussites par côté. Le banc place un obstacle et une menace. La distance parcourue, les deux hauteurs masquées, la flexion et la sortie d’abri sont vérifiées. Reste à observer la fréquence et les blocages en partie libre.
- Aucun jeton privé, code d’association ou identifiant du joueur dans le dépôt. Le tableau de bord a demandé une connexion. Le 32B distant reste à valider avec une vraie requête autorisée. Un compte renseigné seul ne confirme aucun accès.

## À faire en premier sur le téléphone

1. Installer depuis **Mise facile → Vérifier maintenant**, rouvrir le projet et confirmer **CHRONOS / 140**. Contrôler que l’ancien carnet et l’association sont conservés.
2. Sur un compte Workers Free, utiliser [la procédure REST](https://developers.cloudflare.com/workers-ai/get-started/rest-api/) avec un jeton Workers AI limité au compte. Le joueur le saisit exclusivement dans Termux. Le bouton **Copier 32B** fournit la commande générique. En cas de port occupé, attendre la fin d’un calcul puis arrêter l’ancien relais par Ctrl+C dans sa session. Relance normale avec `bash ~/alina140.sh`.
3. Laisser Auto actif hors combat, vue des cartes fermée. Dans **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**, lancer **Créer avec Qwen**. Vérifier la réception d’un essai indiqué **Qwen 32B** et, séparément, son acceptation par le banc. Si le jeu reste en 3B, relever le motif affiché. Demander uniquement des extraits anonymisés. Ne jamais collecter le jeton, le code du relais ou le fichier de configuration.
4. Vérifier la reprise après passage dans Termux et relance du jeu avec le relais maintenu. Vérifier que STOP annule un ticket en cours et que le bilan des trois essais reste lisible sur écran étroit. Ne pas épuiser le quota volontairement. Les scénarios de quota et de minuit UTC sont reproductibles hors ligne avec `python3 tests/140/relais.py`.
5. Essayer les deux modes du Temple, puis **B2 / 212 → Inventions**. Relever les abris atteints, les tentatives, les gestes joués, les impacts et les FPS. L’école produit de nouveaux gestes hors combat. Une fermeture complète du jeu laisse seulement la série déjà confiée à Termux poursuivre si Android maintient ce processus.
6. Si un correctif est nécessaire, préserver la 140 et ses sauvegardes, construire une nouvelle version dépendant de la 140 et vérifier les deux parcours avant publication. Les analyses de combat et les autres compagnons restent locaux. Conserver cette séparation et la validation manuelle des modifications du jeu.

[Ancien plan de la 139 vers la 140](Passation140-avant.md) · contexte historique.
