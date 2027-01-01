# Essais du relais 140a

La [construction](../../outils/140a/build.py) relit la [140](../../correctifs/140-Cloudflare-32B.zip) et vérifie son empreinte avant de produire le [ZIP 140a](../../correctifs/140a-Relais-32B.zip). Quatre remplacements avec sauvegarde. Aucun compte, modèle, geste ou carnet dans le paquet.

| Élément | Valeur |
| --- | --- |
| Prérequis | `140-cloudflare-22f41cf833de` |
| Identifiant | `140a-relais-fb9f31476c31` |
| SHA-256 du ZIP | `f76ce8c9c5553be7fba480c92997afad8fa04fba714f73a1536882fbbb4d410e` |
| Relais | [e3c43f7](https://github.com/peps8787/Ovni-updates/blob/e3c43f7f27880130cbd7c6735f713241a2c8457e/docs/alina140a.sh) |
| SHA-256 du lanceur | `08b1e815d89cc6f7f2ab37defd18981016b4a6d4efd146d4275022d162d9bca2` |

[Publication](https://github.com/peps8787/Ovni-updates/releases/tag/maj-f76ce8c9c5553be7) · [Action GitHub du correctif 9d1eaac](https://github.com/peps8787/Ovni-updates/actions/runs/53151284517) · [Téléchargement et réinstallations](resultats/publication.log)

## Résultat du 32B local

[Qwen2.5-Coder-32B-Instruct Q2_K et trajet jusqu’au carnet](resultats/qwen32.log). Une demande sur CPU avec le message du relais et le schéma sous llama.cpp b13880 a donné **Dual Spin Thruster**. Le modèle a produit 14 courbes mobiles distinctes, le rythme, le titre et le saut. Le lecteur a contrôlé les 17 champs sans modifier leurs valeurs. Le calcul a pris 574 s sur la machine de test. Cette durée locale ne mesure pas le délai de Workers AI.

Sur la copie standard issue de la publication, le banc a rejoué cette sortie dans une enveloppe REST simulée. La liaison locale entre le relais et le jeu utilise le protocole habituel. Le banc de contact a accepté l’attaque de 0,91 s. Après fermeture forcée à 1/3 et reprise du même ticket, le carnet a relu ce geste avec l’origine **Qwen 32B**. Le quota et les calculs du 3B étaient simulés dans cette série. Le test du vrai 3B figure séparément ci-dessous.

Pour vérifier le combat séparément, le même geste a été relu seul dans le carnet. **Un départ et un impact** ont été mesurés dans TEST 188, puis dans TEST V188 bis, sur cible placée. Le premier lancement de cet essai a manqué la fermeture à 1/3 lorsque les réponses simulées se sont succédé trop vite. Le double de transport attend désormais le signal du premier enregistrement. Seul le banc a changé.

## Autres résultats et périmètre

- Les [résultats du relais](resultats/lecture.log) regroupent deux séries. Les [tests du lecteur](../140/lecture.py) couvrent les sept formes acceptées, huit refus, les codes 3036 et 3040, la reprise UTC, le transport, l’annulation et la chaleur. Les [tests supplémentaires](diagnostic.py) vérifient les erreurs anonymes, les doublons en amont du lecteur, les pistes manquantes, le secours indépendant et la compatibilité des motifs avec la 140. Le service distant est simulé.
- [Parcours standard](resultats/standard.log) et [parcours 121y-bis](resultats/compat.log) sous Linux et Godot 4.4.1 sans rendu. Le lanceur du jeu installe le ZIP sur une copie de la 140. Les quatre sauvegardes et les empreintes concordent. Sur un profil isolé, le [test des refus](Refus.gd) vérifie que le jeu conserve tous les scripts si le prérequis manque ou si le dernier fichier a divergé. Un second passage affiche « Jeu à jour ». Au redémarrage, le bilan précédent est relu. Tests du menu, de Guardian et des trois secours, des boutons, de la reprise, des archives et de la géométrie sur quatre tailles d’écran.
- [Commande Copier 32B](publication.py) exécutée dans un dossier vide, avec le dernier appel Bash remplacé par un contrôle du chemin et des arguments. Le script public correspond au SHA-256 attendu. Une fausse réponse de téléchargement altérée ne remplace pas le fichier existant et ne lance rien.
- Le [Playground de Cloudflare](https://playground.ai.cloudflare.com/models?model=%40cf%2Fqwen%2Fqwen2.5-coder-32b-instruct) a affiché deux sorties avec des fragments répétés, sur la consigne initiale puis un premier gabarit. Ces essais en flux ne permettent pas d’identifier la réponse REST du téléphone. Le [schéma du modèle](https://developers.cloudflare.com/workers-ai/models/qwen2.5-coder-32b-instruct/sync-input.json) décrit le mode JSON. La [liste générale](https://developers.cloudflare.com/workers-ai/features/json-mode/) ne mentionne pas explicitement ce modèle. Le relais utilise le schéma en mode synchrone et revient à la consigne seule si le service refuse la requête en HTTP 400 ou 422 hors quota. Le lecteur valide les deux chemins.
- [Série mixte](resultats/mixte.log) avec le premier geste simulé puis le vrai Qwen 2.5 3B Instruct Q4_K_M sur CPU avec llama.cpp b13880. Godot fermé de force à 1/3 a repris le même ticket. Le 3B a produit les deux propositions après le quota simulé. Le jeu en a gardé une et rejeté une pour manque de courbes indépendantes. Les deux gestes retenus et les trois origines sont relus. L’association, la configuration privée factice et le fichier du modèle sont conservés. Le premier geste issu du banc simulé a donné un départ et un impact sur chacune des deux scènes de test du Temple. Ces rencontres contrôlées ne permettent pas de conclure sur l’efficacité d’un geste distant en partie libre.
- [STOP et Suspendre auto](resultats/interruptions.log) sur le parcours 121y-bis avec la 140a et des modèles simulés. Chaque arrêt a annulé le ticket actif sans perdre les paramètres privés de test.
- Le ZIP du catalogue public fait 15 409 octets. Il correspond octet pour octet au ZIP vérifié. Réinstallation sur les deux parcours avec les tests Refus, Transition avant/après, Installation et Menu.
- Aucun test d’un appel REST authentifié sur le compte du joueur, de la continuité d’Android en arrière-plan, du presse-papiers Android ou de la consommation du compte. Un essai **Qwen 32B** dans **Gestes** sur le téléphone confirme la réception dans ce jeu. Le carnet et les compteurs d’impacts ont des critères distincts.

## Reproduire sur des copies

Prévoir Python 3.11 ou plus récent pour le test facultatif du 32B, Godot 4.4.1 dans le PATH et des dossiers de sortie neufs. Les [copies de laboratoire](../139/README.md) utilisent les ressources de Temple 4.4.1 et les archives historiques. Le banc de cette exécution part de `peps8787/Ovni@a13d462`. Des ancrages historiques hors laboratoire divergent, notamment dans Clone et le parvis. Une double déclaration de poste_alina121 dans la copie d’Operation a été retirée avant les tests. Les copies de travail ne sont jamais distribuées. La variante 121y-bis porte sur les scripts protégés du laboratoire.

```bash
python3 -B outils/140a/build.py
python3 -B tests/140/lecture.py
python3 -B tests/140a/diagnostic.py
python3 -B tests/140a/publication.py
bash tests/140a/verifier.sh "$BASE_140" "$SORTIE"
bash tests/140a/verifier.sh "$BASE_140_BIS" "$SORTIE_BIS"
python3 -B tests/140/mixte.py "$SORTIE/jeu" --relais140a --stop
python3 -B tests/140/mixte.py "$SORTIE/jeu" --relais140a --suspendre
python3 -B tests/140/mixte.py "$SORTIE/jeu" --relais140a --gguf "$GGUF_3" --temple
python3 -B tests/140a/publication.py "$PUBLIC"
bash tests/140a/verifier.sh "$BASE_140" "$SORTIE_PUBLIC" "$PUBLIC"
```

En série mixte, réserver les ports 18770 et 18771. Le [double de transport](transport.py) remplace uniquement curl pour Workers AI. La première réponse par défaut reprend le banc 138 dans une enveloppe de chat, avec balises JSON et une piste en tableau. La seconde simule l’épuisement du quota. Avec `--gguf`, le lanceur complet contrôle le 3B Q4_K_M et lance llama-server. Sans ce paramètre, la partie Python du relais appelle un modèle HTTP de test. L’environnement temporaire contient une configuration et un code d’association factices.

Pour isoler la production du 32B du transport distant, [qwen32.py](qwen32.py) utilise le [GGUF officiel Q2_K](https://huggingface.co/Qwen/Qwen2.5-Coder-32B-Instruct-GGUF/tree/9d3053fce650fe1cdbdb75998c2a87add9d178ef), llama-server et le port local 18772. Le schéma est transmis avec la syntaxe de llama.cpp. Le test de série exige un premier geste accepté au banc. Les créations, leur classement et leurs contacts peuvent varier.

```bash
python3 -B tests/140a/qwen32.py "$GGUF_32" "$ESSAI_JSON"
python3 -B tests/140/mixte.py "$SORTIE/jeu" --relais140a --reponse32 "$ESSAI_JSON"
python3 -B tests/140/mixte.py "$SORTIE/jeu" --relais140a --reponse32 "$ESSAI_JSON" --temple
```

Avec `--reponse32 --temple` et sans GGUF 3B, les deux secours simulent des réponses tronquées pour laisser uniquement le geste du 32B dans le carnet. Le test exige qu’il soit classé comme attaque. La simulation attend le signal du premier enregistrement avant de retourner le quota afin que la fermeture à 1/3 soit reproductible.
