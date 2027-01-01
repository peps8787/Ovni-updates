# 140d · Vérifications du relais et du carnet

[Guide du joueur](../../docs/JT-correctifs.md#140d--qwen-32b-et-carnet-de-gestes) · [Passation](../../docs/Passation140d.md) · [Construction](../../outils/140d/build.py) · [Publication GitHub Actions](https://github.com/peps8787/Ovni-updates/actions/runs/53173378340) · [Version Mise facile](https://github.com/peps8787/Ovni-updates/releases/tag/maj-d4bda30fba89ea2c)

| Élément | Valeur |
| --- | --- |
| Parent | `140c-chat-c396f5221f49` |
| Correctif | `140d-gestes-32d0586abe05` |
| Publication du ZIP | [10f42e8](https://github.com/peps8787/Ovni-updates/commit/10f42e89eeb9e9ef4367d13ccb2bf3f5c041d13c) |
| SHA-256 du ZIP | `d4bda30fba89ea2cc50030ea0a5421169b456e371043b66901c643f6c13ec3d0` |
| Relais épinglé | [6f291b6](https://github.com/peps8787/Ovni-updates/blob/6f291b6473875fb41902ccfd369a69b10b8b202c/docs/alina140d.sh) |
| SHA-256 du relais | `cbd86b4dd8dc0cdf92e2ac05cfa17fd21d29fa38bdc654b41a4b4101b7c1c3ab` |

## Ce qui a été rejoué

Le [diagnostic historique](diagnostic.py) contient la transcription des 17 lignes obtenues sur Android. Le test reconstitue les champs utiles de l’enveloppe HTTP 200. La permutation des articulations du téléphone est inconnue. Les essais suivants utilisent des profils jetables sous Linux. Il n’y a eu ni nouvelle génération sur le compte Cloudflare du joueur, ni exécution sur son téléphone.

- [Lecteur 140d](rejeu.py) et [résultats](resultats/relais.log). Le lecteur 140c reproduit les deux refus. La 140d traite les copies identiques une fois, même avec les six 9 du texte intact. G, I, K, M, O et Q donnent respectivement `58371`, `31758`, `87531`, `13578`, `37158` et `51738`. Les huit autres pistes, le saut 2 et le rythme `35746` restent intacts. Vérifications sur trois ordres de pistes, en lecture simple et doublée. Les copies divergentes, notamment 8 contre 9, les clés répétées, les refus, les outils, les fins filtrées ou tronquées et les 9 hors convention restent refusés. Trois HTTP 200 simulés donnent trois propositions 32B sans appel 3B.
- [Liaison signée](liaison.py) avec [le client Godot](Liaison.gd). Le relais, le client, le lecteur du jeu et le banc 3D tournent réellement. L’hôte de l’atelier et les deux moteurs sont simulés. Le premier essai suit l’ordre fixe de `PISTES`. Il est admis hors combat et relu sous Qwen 32B. Le deuxième appel distant simule le quota 3036. Le 3B local simulé dépasse son délai, puis renvoie un doublon au troisième essai. Le banc le refuse. Deux pertes de lecture et une interruption de STOP sont testées. La simulation attend la lecture de chaque état par Godot, ce qui évite de le manquer si deux bancs tournent en parallèle.
- [Secours réel](secours.py) et [résultat](resultats/secours.log). Le lanceur complet contrôle le GGUF Qwen 2.5 3B Instruct Q4_K_M et réutilise une association et une configuration de test. Seuls les appels Workers AI sont simulés. La première réponse est la transcription, le deuxième appel simule le quota. Les deux calculs suivants du vrai 3B par llama-server ont donné des réponses conformes au schéma. Ce test contrôle le relais indépendamment du banc 3D. Le résultat du modèle local peut varier.
- [Migration et volume](Carnet.gd). Une copie de la 140c enregistre 12 gestes de test, une archive et des statistiques. La 140d conserve ces entrées et le programme tactique, accepte le 13ᵉ geste au banc, puis refuse le doublon. Les essais à 128, 129 et 768 entrées utilisent un remplissage synthétique pour tester la persistance, le verrouillage après troncature et la navigation. Ils ne mesurent ni la variété des créations ni les performances du téléphone. Un geste hors combat ne démontre aucun impact au Temple.

## Contrôle de la diffusion

Le [workflow](https://github.com/peps8787/Ovni-updates/actions/runs/53173378340) a réussi sur le commit du ZIP. Le [contrôle public](resultats/publication.log) vérifie que la version suit la 140c dans le catalogue et que les 22 002 octets téléchargés sont identiques au ZIP local, empreinte comprise. La commande refuse un téléchargement du relais altéré sans écraser la copie vérifiée.

Les bases importées ont été préparées depuis les copies 139 en appliquant les quatre ZIP de la 140 à la 140c dans l’ordre avec le lanceur du jeu. Le [parcours standard](resultats/normal.log) et le [parcours 121y-bis](resultats/bis.log) utilisent Godot 4.4.1 sous Linux sans affichage. Le lanceur reçoit un catalogue de test qui désigne le fichier public téléchargé. Les contrôles portent sur le refus d’un prérequis absent et d’un fichier divergent, le menu 140c, l’installation unique, les cinq sauvegardes et empreintes, le second passage « Jeu à jour », puis le menu 140d, Guardian, les trois secours, STOP et les boutons de l’école. La comparaison des fichiers de `ovni/` couvre notamment `Diagnostic47.gd`, `Atelier109.gd` et `Depart.gd`.

## Reproduire sur des copies

Utiliser Godot 4.4.1 sous Linux dans le PATH et deux copies importées de la 140c, standard et 121y-bis, avec le modèle 3D de la 135. Les chemins de sortie doivent être neufs et hors des projets. Pour un contrôle avant diffusion du ZIP, lancer `publication.py` sans argument et omettre le dernier argument de `verifier.sh`. Le test de la commande Termux télécharge le script épinglé et simule son lancement. Le test de secours avec GGUF exige llama-server, curl et les ports 18770 et 18771 libres.

```bash
bash -n docs/alina140d.sh
python3 -B tests/140d/diagnostic.py
python3 -B tests/140c/chat.py
python3 -B tests/140d/rejeu.py
python3 -B tests/140d/secours.py "$GGUF_3"
python3 -B outils/140d/build.py
python3 -B tests/140d/publication.py "$PUBLIC"
bash tests/140d/verifier.sh "$BASE_140C" "$SORTIE" "$PUBLIC"
bash tests/140d/verifier.sh "$BASE_140C_BIS" "$SORTIE_BIS" "$PUBLIC"
```
