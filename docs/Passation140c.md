# Reprise du 32B après le diagnostic Android de la 140c

**État lors de la passation** · La [140c](https://github.com/peps8787/Ovni-updates/releases/tag/maj-5d48736a54d581b7) est installée et reproduit le défaut. La 140d reste à construire. Le joueur demande que le 32B fonctionne réellement et que le correctif validé soit distribué dans Mise facile. Il a déjà fait la mise à jour, relancé le relais, réutilisé son accès et exécuté le diagnostic. Inutile de lui faire recommencer ces manipulations sur la 140c.

## Preuve obtenue sur le téléphone

À 17 h 34, le relais 140c a refusé la réponse avec « enveloppe • chat • plusieurs contenus », puis lancé le 3B local au premier essai. À 17 h 43, un **nouvel appel de diagnostic** à Workers AI avec la consigne de la 140c a obtenu HTTP 200, un seul choix, fin `stop`. Le 32B répond. Le diagnostic n'a pas transmis ce geste au jeu.

Le lecteur a identifié **le même texte de 17 lignes** dans `result.response` et `result.choices[0].message.content`. Il les compte comme deux contenus. En isolant chaque copie, les deux échouent aussi avec « valeur ou champ invalide ». Les lignes **G, I, K, M, O et Q** contiennent chacune un 9. Les pistes du jeu vont de 0 à 8. B vaut 2 et C vaut 35746, deux valeurs acceptées par le jeu. La permutation aléatoire des articulations de cette demande n’a pas été affichée. Ne pas prétendre avoir reconstitué la pose exacte du téléphone.

## Reproduire immédiatement, sans réseau ni compte

Depuis la racine du dépôt avec Python 3, exécuter

```bash
python3 -B tests/140d/diagnostic.py
python3 -B tests/140c/chat.py
```

Le [premier test](../tests/140d/diagnostic.py) contient les 17 lignes transcrites et reconstruit uniquement les champs utiles de la réponse. Il vérifie les deux refus sur le vrai lecteur 140c. Le témoin sans 9 reste refusé en double et passe seul. Le remplacement de 9 par 8 dans ce témoin isole la cause. Il n'a modifié aucun relais. Le test doit rester une preuve de la défaillance historique. Ajouter des assertions distinctes pour le nouveau lecteur.

## Travail restant pour le prochain Codex

1. Partir de [docs/alina140c.sh](alina140c.sh) dans un nouveau fichier. Dans `contenu140`, traiter comme un seul résultat le couple `response` et `choices` quand le choix est unique et les deux textes identiques. Garder la branche chat et tous les contrôles de fin, rôle, refus et outils. Comparer les textes avant toute conversion. Refuser les conflits, choix multiples, troncatures et clés répétées. Ne pas choisir arbitrairement la première valeur.
2. Traiter séparément l’écart d’échelle dans `demande140` et `lignes140`. Une option consiste à déclarer explicitement 8 et 9 comme deux codes du maximum pour les seules pistes D à Q du protocole distant, convertis en 8 pour Godot. Préserver les valeurs 0 à 8, les zéros initiaux, le saut B, le rythme C et la validation finale des 17 champs. Ne pas remplacer globalement les chiffres ni inventer de champs. Conserver les protections du format JSON natif et du 3B. Tester aussi le cas où deux réponses diffèrent seulement par 8 et 9.
3. Rejouer le cas du téléphone avec plusieurs permutations. Vérifier un seul appel pour un résultat lisible, aucun appel 3B pour cet essai, origine Qwen 32B et transmission au client Godot. Le banc de nouveauté et de contact garde sa propre décision. Rejouer STOP, chaleur, quota par compte UTC et secours par essai. Ne jamais demander ni enregistrer de jeton, de code privé ou de capture entière.
4. Suivre [le constructeur](../outils/140c/build.py) et [les contrôles de publication](../tests/140c/README.md). Conserver les archives et scripts publiés. Base `correctifs/140c-Chat-32B.zip`, identifiant `140c-chat-c396f5221f49`, SHA-256 `5d48736a54d581b7b08f198fd3babf084597511ee38cec24e592c6e351325642`. Épingler le nouveau relais par commit et SHA-256, tester les deux variantes de Guardian, puis publier le ZIP sur main. Contrôler le workflow, le catalogue et le téléchargement public. Si le même espace Cloud est disponible, les copies de test se trouvent dans `/workspace/scratch/controle140c-normal/jeu` et `/workspace/scratch/controle140c-bis/jeu`. Travailler sur des copies neuves.
5. Distinguer lecture de la réponse, réception dans Gestes et admission au carnet. Seule une nouvelle ligne **Qwen 32B** dans le bilan du jeu confirme la réception sur le téléphone. Le message « 32B configuré » au démarrage ne suffit pas.
