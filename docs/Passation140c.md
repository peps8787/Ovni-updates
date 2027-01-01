# Instructions pour le prochain Codex · Préparer la 140d

**État lors de la passation** · La [140c](https://github.com/peps8787/Ovni-updates/releases/tag/maj-5d48736a54d581b7) est installée et reproduit le défaut. La 140d reste à construire. Le joueur demande que le 32B fonctionne réellement et que le correctif validé soit distribué dans Mise facile. Il a déjà fait la mise à jour, relancé le relais, réutilisé son accès et exécuté le diagnostic. Inutile de lui faire recommencer ces manipulations sur la 140c.

## Mission à reprendre

Dans [peps8787/Ovni-updates](https://github.com/peps8787/Ovni-updates), vérifier la dernière branche `main`, lire `AGENTS.md` et regarder `git status -sb`. Le commit `d954c3a` contient le test historique. Cette passation est documentaire. Au moment de sa rédaction, aucune 140d n’est publiée. Si des travaux sont arrivés entre-temps, les examiner et préserver ceux de l’utilisateur.

À la reprise de l’implémentation, corriger les deux défauts du relais, prouver la lecture avec les 17 lignes réelles du 32B, puis vérifier le trajet jusqu’au jeu. La distribution visée est **Mise facile** après validation. Conserver l’association Termux, le secours 3B par essai, le mode local volontaire, les sauvegardes, les progrès tactiques, les deux variantes de Guardian et les sorties historiques.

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

## 1. Corriger le lecteur dans un nouveau relais

Partir de [docs/alina140c.sh](alina140c.sh) et créer `docs/alina140d.sh`. Laisser les scripts et ZIP historiques inchangés.

- **Même réponse dans deux champs.** Dans `contenu140`, reconnaître le cas exact où les deux seuls champs de contenu présents sont `response` et `choices`. Exiger une liste d’un seul choix, un message et deux chaînes identiques. Comparer les textes bruts avant tout décodage ou conversion de chiffres. Continuer par la branche chat afin que `complet` vérifie les motifs de fin, le rôle, les refus et les appels d’outil aux différents niveaux. En cas de divergence, rejeter la proposition. Ne jamais privilégier arbitrairement un champ.
- **Échelle des courbes.** Dans `demande140` et `lignes140`, une convention proposée consiste à annoncer que 8 et 9 désignent le maximum **uniquement pour les 14 pistes D à Q**. Après contrôle des repères simples ou doublés et des éventuelles paires, traduire les 9 de ces pistes en 8 pour Godot. Préserver tous les autres chiffres, les répétitions volontaires, les zéros initiaux et la longueur de chaque piste. Documenter la convention retenue. Ne pas modifier le titre A, le saut B, le rythme C, les objets JSON natifs, le schéma du jeu ou les sorties du 3B par une substitution générale.
- **Validation.** Maintenir `lire140`, `valider140` et les 17 champs requis. Le saut va de 0 à 4, le rythme contient 2 à 6 chiffres de 1 à 8 et les pistes livrées à Godot contiennent 2 à 6 chiffres de 0 à 8. Le rythme réel de cinq chiffres est valide même si la consigne en demande quatre. Conserver la permutation de la demande à la lecture et pendant une éventuelle reprise.
- **Attribution.** Une seule proposition par essai. Déclarer `Qwen 32B` seulement après validation complète de la réponse distante. En cas de refus réel, conserver le motif et la possibilité de secours 3B. Respecter STOP, la chaleur et le quota 3036 par compte jusqu’au prochain jour UTC. Garder les indicateurs compatibles, notamment `suivi140b`, et synchroniser le marqueur de version du relais avec le contrôle dans `Modeles.gd`.
- **Confidentialité.** Réutiliser la configuration privée de Termux et le transport HTTPS existant. Aucun jeton, identifiant de compte, code d’association, fichier privé, capture ni corps HTTP brut dans le dépôt ou les journaux. Ne rien demander de tel au joueur. Les essais locaux utilisent des profils jetables. Le texte du diagnostic reste réservé aux tests et ne doit pas servir de geste prédéfini ni être envoyé au modèle.

## 2. Prouver séparément chaque correction

Conserver [diagnostic.py](../tests/140d/diagnostic.py) comme témoin 140c. Créer un test distinct pour la 140d, par exemple `tests/140d/rejeu.py`. Importer `TEXTE`, `miroir` et `charger` depuis le diagnostic. Dans un HOME temporaire avec `ALINA_LOCAL_140` vide, appeler explicitement `charger("140d")`. Par défaut, le chargeur historique sélectionne la 140c.

| Cas à rejouer | Résultat attendu |
| --- | --- |
| Deux copies du texte original via `miroir()`, HTTP 200 | Une proposition lisible, 17 champs, origine 32B, un seul appel distant et aucun appel local pour cet essai |
| Texte original dans chaque champ isolé | Même proposition pour le même ordre de pistes |
| Deux copies identiques sans 9 | Une seule proposition, valeurs inchangées |
| Deux textes différents, même si seule une position 8 ou 9 change | Conflit détecté avant conversion |
| Deux choix, troisième contenu, clé JSON répétée, refus, appel d’outil, fin tronquée ou filtrée | Aucun résultat déclaré 32B |
| 9 introduit dans B, C ou une piste JSON native | Refus, aucune correction silencieuse |
| Pistes permutées, zéros initiaux, répétitions légitimes et anciens repères doublés | Chaque valeur rejoint la bonne piste, sans perte de chiffres |
| STOP, surchauffe, accès refusé, quota, lecture interrompue, délai du modèle local | Conserver les protections et l’attribution de chaque essai |

Pour vérifier la convention proposée, contrôler les six valeurs suivantes sur la transcription originale. Les lettres sont celles de la réponse. Les noms d’articulations dépendent de la permutation utilisée pour le test.

| Ligne | Reçue | Attendue dans le jeu |
| --- | --- | --- |
| G | `59371` | `58371` |
| I | `31759` | `31758` |
| K | `97531` | `87531` |
| M | `13579` | `13578` |
| O | `37159` | `37158` |
| Q | `51739` | `51738` |

Vérifier aussi B = 2, C = `35746` et les huit pistes restantes inchangées. Le texte original doit entrer tel quel dans le lecteur. Un test qui remplace les 9 avant l’appel ne prouve pas la correction. Rejouer le test de transport de [chat.py](../tests/140c/chat.py) avec le nouveau lecteur et un compteur des appels aux deux moteurs.

## 3. Construire et tester l’intégration

| Référence de départ | Valeur |
| --- | --- |
| Archive | `correctifs/140c-Chat-32B.zip` |
| Identifiant parent | `140c-chat-c396f5221f49` |
| SHA-256 du ZIP | `5d48736a54d581b7b08f198fd3babf084597511ee38cec24e592c6e351325642` |
| Relais 140c | `b15ff406ef5883923fa51370e34713533e471839` |
| Godot | 4.4.1 sous Linux, en mode headless |

1. Valider le nouveau script par `bash -n docs/alina140d.sh` puis lancer les essais Python. Publier d’abord le relais et les tests sans ZIP. Vérifier que le script téléchargé à l’URL GitHub du commit complet a le même SHA-256 que le fichier local.
2. Adapter [outils/140c/build.py](../outils/140c/build.py) sous `outils/140d/`. Partir du ZIP 140c vérifié. Épingler le nouveau commit et le SHA-256 dans les commandes 32B et 3B. Préserver `--local` pour Copier 3B. Vérifier les libellés du menu, du laboratoire et l’avertissement d’ancien relais. Contrôler que seuls les fichiers nécessaires changent et que le manifeste référence le bon parent.
3. Adapter [les essais de la 140c](../tests/140c/README.md) dans `tests/140d/`. Utiliser le texte Android dans la liaison HTTP signée et le test Godot. Remplacer les assertions propres à l’ancien exemple ZYPX. Le service simulé de liaison accepte tous les textes non vides. Vérifier aussi la décision réelle du banc Godot, la relecture du carnet et le refus des doublons sur un profil jetable. Ne pas forcer une admission ni modifier les règles du banc pour réussir le test.
4. Si cet espace de travail est encore disponible, vérifier `/workspace/scratch/godot` et les copies ciblées `/workspace/scratch/controle140c-normal/jeu` et `/workspace/scratch/controle140c-bis/jeu`. Sinon utiliser des copies importées équivalentes de la 140c. Travailler dans des dossiers de sortie neufs. Tester le prérequis absent, un fichier divergent, la sauvegarde et les empreintes, puis un deuxième passage « Jeu à jour ». Contrôler les deux variantes de Guardian et l’intégrité du répertoire `ovni`.

## 4. Publier et transmettre les résultats

Après réussite des tests, l’ajout du nouveau ZIP dans `correctifs/` sur `main` déclenche [Publier les correctifs Godot](../.github/workflows/publier.yml). Vérifier le succès du workflow, la présence de la version dans le catalogue et le téléchargement public. Comparer les octets et le SHA-256 du ZIP public à la construction testée. Rejouer l’installation du ZIP téléchargé sur les deux variantes. Vérifier aussi qu’un téléchargement altéré du relais ne remplace pas le fichier existant.

Laisser dans `tests/140d/README.md` les commandes reproductibles, les résultats nettoyés, les empreintes, les commits et les liens publics. Actualiser le guide d’installation et le début de `AGENTS.md` selon l’état réellement atteint. En cas de blocage, préciser les étapes restantes et ne pas annoncer une publication qui n’a pas été vérifiée.

Répondre au joueur en français et brièvement. Distinguer le **rejeu du texte réel du téléphone** avec enveloppe reconstruite, le **test Godot** et une éventuelle **nouvelle exécution Android**. Ne pas prétendre avoir effectué un appel sur son compte. Après publication vérifiée, expliquer une seule fois comment mettre à jour le jeu et le relais. Une nouvelle ligne **Qwen 32B** dans le bilan de Gestes confirme la réception par le jeu. Le message « 32B configuré » confirme seulement la configuration. Le banc décide ensuite de l’admission au carnet, et les impacts en combat sont mesurés séparément.
