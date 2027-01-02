**[JT officiel de la bataille d’Iska](JT-Iska.md)** — Campagne, fronts indépendants et ordre de développement des trois batailles.

# 156 · Iska · Plage de Nacre

Dans **Mise facile → Vérifier maintenant**, laisse terminer la file puis ferme et rouvre le projet Godot. La plage passe de 96 à 300 m de long. Le chemin entre la lisière et la porte passe de 62 à 124 m. Dans **Plan**, dézoome et fais glisser la carte pour suivre la côte. Le relais reste celui de la 155.

[Contrôles de la 156](../tests/156/README.md)

# 155 · Alina

[Relais automatique Cloudflare, Groq et Qwen local](Passation155.md)

# 154 · Traversée d’Iska et Groq

[Relais, parcours et préparation des textures](Passation154.md)

# 153 · Bataille d’Iska • Plage de Nacre

Dans **Mise facile → Vérifier maintenant**, laisse terminer l’installation puis ferme et rouvre le projet Godot. Ouvre la bataille d’Iska. La plage classique s’ouvre sur le rivage avec la forêt derrière les troupes. Le bouton de vue générale conserve le plan large. Le relais reste en 152b. Aucune commande Termux supplémentaire.

[Journal JK](JK-Iska-153.md) · [Passation](Passation153.md) · [Contrôles](../tests/153/README.md)

# 152b · Iska et les réponses 429 de Cloudflare

Après Mise facile et relance, touche **Copier 120B**, arrête le relais précédent dans Termux avec Ctrl+C puis colle la commande. Vérifie **Alina 152b**. Laisse **Auto** et lance **Création 120B**.

Le relais utilise le point d’accès REST natif du GPT-OSS 120B. Il demande à attendre si la capacité est occupée. Pour un refus temporaire, il respecte Retry-After lorsqu’il est présent. La reprise reste annulable avec STOP. Aucun texte brut du fournisseur ni secret ne figure dans les diagnostics.

- **3040** indique une capacité temporairement indisponible. Le jeu réessaie.
- **3036** indique que Cloudflare signale le quota quotidien épuisé. La séance s’arrête.
- **429 • cause inconnue** indique que le fournisseur n’a pas précisé la cause. Le jeu réessaie.

Références — [erreurs Workers AI](https://developers.cloudflare.com/workers-ai/platform/errors/) et [attente de capacité](https://developers.cloudflare.com/workers-ai/features/reject-if-busy/).

# 152a · Création 120B sans plafond de trois essais

Après Mise facile et relance du jeu, touche **Copier 120B**, arrête le précédent relais dans Termux avec Ctrl+C puis colle la commande. Vérifie la mention **Alina 152a**.

**Auto** redemande un projet en cas de plan refusé et s’arrête au premier plan validé. Touche **Auto** pour passer à **Continu** avant de lancer **Création 120B**. Le jeu continue alors à comparer les projets jusqu’à **STOP** et conserve le meilleur plan validé. Les appels consomment les neurones du compte et peuvent être facturés selon ton offre.

Après HTTP 429, le jeu attend le délai indiqué par Cloudflare. Sans délai fourni, il attend une minute puis double l’attente après chaque nouveau refus jusqu’à une heure entre deux demandes. STOP annule la reprise. Un quota épuisé signalé explicitement, un refus d’accès, OFF ou une pause thermique interrompent la séance.

# 152 · Iska, une carte et sa mission avec le 120B

Après Mise facile et relance, touche **Copier 120B** dans Mon atelier. Arrête le relais précédent avec Ctrl+C dans Termux puis colle la commande une fois. Vérifie que le terminal annonce **Alina 152**. L’association, les paramètres privés et les modèles locaux sont réutilisés.

**Création 120B** demande une carte de 9 × 8 secteurs, le biome, les constructions, les formations des deux camps, les vagues et les vols. **Plan** montre le déploiement au sol. **Test 3D** démarre la mission validée. **Mission originale** et **Alina locale** restent séparées.

Le 120B choisit le poste à prendre, le nombre de KO et de chars requis, la durée de capture et le temps disponible. Le moteur place les 157 alliés au sol et les 350 adversaires en trois vagues. Quatre transports déposent 30 soldats puis 16 renforts. Les placements et sites d’atterrissage tiennent compte des collisions. Les unités, les quatre véhicules terrestres et les types de bâtiments proviennent du jeu. Le modèle donne ses instructions à la création. Le jeu exécute ensuite les règles en temps réel.

# 151c · Création 120B sur Iska

Après Mise facile et relance, touche **Copier 120B**. Arrête le relais précédent avec Ctrl+C dans Termux et colle la commande une fois. Le relais 151c réutilise la configuration enregistrée. Dans Mon atelier, **Création 120B** demande au modèle de choisir les objets, leurs dimensions, leurs positions et les ordres. Le jeu vérifie les collisions et les vagues. En cas d’échec, il conserve la dernière création validée. **Alina locale** fonctionne séparément.

# 151b · Construction directe sur Iska

Dans Mon atelier, Création construit immédiatement un terrain local et cadre le premier objet. Les dimensions choisies déterminent les caisses, les générateurs décoratifs et les barricades. Le projet distant peut remplacer cette première construction. Le jeu garde le meilleur essai validé et STOP revient au dernier plan validé. Test 3D lance le combat. Mission originale reste sans aménagement.

# 151a · Création sur Iska

Dans **Mon atelier**, **Création** commence un nouveau projet. Le jeu vérifie les trois vagues en arrière-plan et indique la progression. **STOP** garde le dernier projet validé. Attends **Test 3D prêt** puis touche **Test 3D** pour jouer. Le journal reste accessible séparément.

# 151 · Alina pilote les transports sur Iska

Après Mise facile et redémarrage, ouvre **ISKA → Mon atelier**. Choisis une création locale ou distante et lance **Test 3D**. Le **Journal d’Alina** présente les deux départs. Deux appareils déposent 30 soldats, puis deux autres amènent 16 renforts au moment prévu ou dès 24 pertes. Alina choisit les zones selon le front et les obstacles. Tu gardes tes commandes. La mission originale sans plan reste inchangée.

# 150a · Bouton NAVETTE

Après **Mise facile → vérifier maintenant**, ferme et rouvre le projet sans enregistrer les anciens scripts. Sur le parvis de V188 et V188 bis, touche **NAVETTE** en haut à droite de **Bonus**. Le bouton **Observer navettes** sert à regarder les appareils. La 150a exige la 150 et restaure aussi les commandes du Temple si les scripts 149 connus ont été remis en place.

# JT des correctifs · 150

### Si la 150 a été refusée sur `play/Controls.gd` (empreinte `2de2a46c…`)

Touche **Mise facile → vérifier maintenant** une fois. Le lanceur reconnaît la variante 52e et installe la même 150. Attends **1 correctif installé** puis ferme et rouvre le projet sans enregistrer les anciens scripts. Garde le dossier du jeu, le cache et l’association Termux. Si la 150 est déjà installée, **Jeu à jour** est normal.

## 150 · Alina sur Iska, navette et duel au Temple

1. Dans **Mise facile → Vérifier maintenant**, laisse les correctifs se terminer puis ferme et rouvre le projet. Si tu pars de la 145, le lanceur doit d’abord installer les versions intermédiaires.
2. Sur **ISKA**, ouvre **Journal d’Alina** pour voir ses choix. Dans **Mon atelier**, un premier plan se prépare sans frais quand le laboratoire est actif et le carnet vide. Pour en essayer un autre, touche **Alina locale** puis **Test 3D** quand il est prêt. En équipe, rejoins les balises à pied pour récupérer de la vie et de la Force.
3. Pour remplacer le relais 148, touche **Copier 120B**. Attends la fin du calcul, fais **Ctrl+C** dans la session du relais, puis colle la commande une seule fois à l’invite. Vérifie que Termux affiche **Alina 150**. Garde la session ouverte. Pour les prochains démarrages, utilise `bash ~/alina150.sh`. L’association est conservée.
4. **Création** utilise le nombre d’appels 120B choisi. Les créations locales de combat utilisent le modèle du téléphone. Garde **Termux auto** et **Réflexion Termux** activés pour les essayer. Le choix OFF est mémorisé. La protection thermique reste active.
5. Au **Temple**, sur le parvis extérieur, engage le combat et touche **Navette**. Pilote à gauche, vise le sol à droite et règle l’altitude. Quand le cercle apparaît, touche **Déposer 4**. Tu as trois groupes. Dans **V188 bis**, le duel se termine à la mort du boss. **V188** continue vers la suite du Temple.

[Passation et limites de la 150](Passation150.md) · [Essais reproductibles](../tests/150/README.md)

# JT des correctifs · 149

## 149 · Ton personnage et l’équipe d’Alina sur Iska

1. **Mise facile → Vérifier maintenant**, puis rouvre le projet. Garde le relais 148 si tu l’utilises pour la création. Tu peux jouer à cette mission hors ligne.
2. Ouvre **ISKA • Bataille de la plage → Assaut Bleu +**. Le bouton de droite affiche le mode choisi. Touche **Vol • équipe** une fois pour afficher **À pied • équipe**, puis **Jouer**.
3. Sur la plage, glisse pour regarder autour de toi. Touche **Sabres** pour sortir les deux lames, puis **Blaster** pour reprendre le tir. **Pouvoirs** suspend le temps jusqu’à ton choix. Touche à côté pour fermer.
4. Si tu pars en vol, tu peux toucher **Descendre** ou rester aux commandes. Décale la navette quand un char te vise. Après le combat, survole le cercle pendant qu’Alina prend le poste avec toi. En **Vol • solo**, descends pour capturer le poste.
5. Pour reprendre le projet d’Alina, touche **Mon atelier → Test 3D**. **Export JSON** donne le plan sélectionné et ses résultats. Termine la partie avant l’export pour inclure son bilan.

## 148a · Exporter le projet d’Alina sur Iska

1. Dans **Mise facile → Vérifier maintenant**, installe la mise à jour et rouvre le projet. Si tu as déjà le relais 148, garde-le.
2. Ouvre **ISKA • Bataille de la plage**. Termine la création ou touche **STOP** pour conserver le dernier projet validé. Pour inclure ton résultat, termine une partie avec **Test 3D** puis reviens à la plage.
3. Touche **Export JSON** à droite de **Copier 120B**. Le jeu enregistre le plan sélectionné dans **Téléchargements**, sous le nom `Iska_Alina_…json`. Si Android refuse ce dossier, le jeu indique le résultat et propose la copie du texte lorsque le presse-papiers est disponible.

Le fichier décrit les abris, les ordres et les vagues, avec les mesures disponibles pour ce plan. Les anciennes sauvegardes peuvent ne pas avoir de mesures de simulation. L’export fonctionne hors ligne, sans consommer de neurones.

## 148 · Alina aménage la plage et teste ses changements

1. Dans **Mise facile → Vérifier maintenant**, installe les mises à jour proposées puis ferme et rouvre le projet.
2. Ouvre **ISKA • Bataille de la plage → Copier 120B**. Termine le travail en cours dans Termux, fais **Ctrl+C** dans l’ancien relais puis colle la commande une seule fois. Vérifie **Alina 148** et laisse la session ouverte. Pour les prochains démarrages, utilise `bash ~/alina148.sh`. L’association et l’accès Cloudflare existants sont conservés.
3. Avec CHRONOS actif, choisis ton budget en touchant **120B × 2**. Une demande suffit pour essayer un projet. Deux ou trois permettent de corriger les essais en fonction des résultats. Appuie sur **Création** et garde la plage ouverte. La pause de dix minutes a été supprimée pour cet atelier.
4. Suis le travail dans le panneau d’Alina et la vue **Plan**. Les abris modifient les trajets et bloquent les tirs. Le jeu simule 90 secondes de bataille par proposition recevable. Alina peut changer les effectifs des vagues, les renforts et les ordres des deux camps. **STOP** garde le dernier projet validé.
5. Pour vérifier le moteur, regarde dans Termux la ligne **Iska • atelier 148 • 120B • termine**, puis attends **Test 3D prêt** dans le jeu. **Test 3D** lance directement la bataille retenue. Termine la partie pour que son bilan soit disponible à la prochaine création. **Mission originale** conserve la plage de référence.

La simulation et le rejeu sont locaux. Le 120B utilise le quota partagé à chaque demande. Si le quota est épuisé, le dernier projet validé reste jouable. Tu peux reprendre la création après le renouvellement du quota.

## 147 · Les stratégies d’Alina sur la plage d’Iska

1. Termine la série en cours. Dans **Mise facile → Vérifier maintenant**, installe les correctifs proposés puis ferme et rouvre le projet. Si tu pars de la 142, conserve les versions intermédiaires.
2. Ouvre **ISKA • Bataille de la plage → Copier 120B**. Dans la session de l’ancien relais Termux, fais **Ctrl+C** puis colle la commande une fois. Vérifie **Alina 147**. Pour les sessions suivantes, lance `bash ~/alina147.sh`. L’association et la configuration Cloudflare existantes restent valables.
3. Avec CHRONOS actif et Termux connecté, appuie sur **Création**. Laisse la plage ouverte, hors pause. Une demande prépare les deux camps et les trois vagues. Alina simule ensuite 90 secondes de jeu localement. **STOP** interrompt la création. Une proposition refusée laisse le dernier plan disponible.
4. Quand **GPT-OSS 120B** et le nom du plan apparaissent, touche **Test 3D** pour piloter directement la canonnière. Les ordres changent à chaque vague. La bataille et les relectures ne demandent aucun nouvel appel Iska.
5. Termine la partie pour enregistrer son bilan. **Retour à la plage** permet de créer un autre plan à partir de cette expérience. **Meilleur plan** apparaît si un meilleur essai enregistré diffère du plan courant. **Mission originale** lance la version de référence.

Une création Iska coûte au maximum un appel au 120B, avec dix minutes minimum entre deux demandes et six demandes par jour UTC. Une erreur après envoi compte dans cette limite. Si le quota partagé est épuisé, un ancien plan reste jouable. [Passation](Passation147.md) · [Contrôles](../tests/147/README.md)

## 146 · Assaut de Nacre

[Commandes de vol, rappel, combat et capture](../tests/146/README.md)

## 145 · Iska, bataille de la plage

1. Sur la 144, choisis **Mise facile → Vérifier maintenant**. Ferme et rouvre le projet.
2. Appuie sur **ISKA • Bataille de la plage** dans le menu principal.
3. Choisis une des six vues. Fais glisser un doigt pour tourner et pince pour zoomer. **Plan** montre les positions, **Pause** fige les effets et **Menu** revient au jeu. Après **Masquer**, touche l’image pour retrouver les commandes.

Première mise en scène des deux camps, sans modification de la campagne. [Détails et tests](../tests/145/README.md).

## 144 · Duel à deux lames pendant la bataille du Temple

1. Depuis la 143, ouvre **Mise facile → Vérifier maintenant**, ferme le projet et rouvre-le. Le titre doit indiquer **CHRONOS / 144**. Le relais 143 reste compatible.
2. Garde **Ahsoka • Auto** actif. Lance **Test 188** ou **Test 188 bis** avec Alina en **Libre** ou **Menaces**, les ennemis mobiles et le combat autorisé. Si Alina est en mode pacifique, donne-lui l’ordre **« Reprends le combat »**, puis **« Attaque les ennemis »** pour passer en **Menaces**.
3. En approche, regarde les pas, les deux bras et la garde. Au contact, la lame laisse un sillage bref pendant les mouvements rapides. Ahsoka enchaîne les attaques du carnet et se replace. Si un adversaire arrive sur Alina ou qu’un tir menace son torse, Ahsoka peut revenir la couvrir. Une parade peut échouer si la lame arrive trop tard.

Les gestes sans contact servent aussi en approche. Une urgence peut les interrompre. Une animation compte comme un départ, seule une baisse réelle de PV compte comme un impact. Les gestes déjà présents se jouent sans demander de nouveau calcul à Termux. Le carnet, la durée des gestes, les choix d’Alina et les règles de validation restent en place.

[Détails et vérifications](../tests/144/README.md)

## 143 · Alina choisit la durée des animations d’Ahsoka

1. Termine la série en cours. Depuis la 142, ouvre **Mise facile → Vérifier maintenant**, puis ferme et rouvre le projet. Vérifie **CHRONOS / 143**.
2. Ouvre **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes → Copier 120B**. Pour rester en local, choisis **Copier 3B**. Dans la session Termux de l’ancien relais, fais **Ctrl+C** puis colle la commande une seule fois. Vérifie **Alina 143**. L’association et la configuration Workers AI existantes sont conservées. Pour les démarrages suivants, utilise `bash ~/alina143.sh` ou `bash ~/alina143.sh --local`.
3. Laisse Auto actif hors combat ou demande une création dans **Gestes**. La mention **Durée choisie par Alina** indique sa consigne. La première ligne du geste indique le temps de lecture normal. L’aperçu au ralenti ×½ prend deux fois ce temps. Les mouvements déjà enregistrés gardent leur rythme.

Le banc 3D accepte les gestes au-delà de 3,9 secondes, sans plafond de durée prédéfini. Une consigne trop brève peut être allongée pour respecter la vitesse des articulations. Un geste long peut être interrompu si la situation change. Les contrôles de nouveauté, de collision et de contact restent actifs.

[Essais et limites](../tests/143/README.md) · [Relais Termux](alina143.sh) · [Construction du correctif](../outils/143/build.py)

# JT des correctifs · 142

## 142 · GPT-OSS 120B pour les gestes et cartes 3D

1. Termine le calcul en cours. Ouvre **Mise facile → Vérifier maintenant**, installe et rouvre Godot. Vérifie **CHRONOS / 142**.
2. Ouvre **Gestes → Copier 120B** ou **test map à Lina → Copier 120B**. Dans Termux, arrête l’ancien relais avec **Ctrl+C** puis colle la commande une fois. Garde cette session ouverte. Pour les prochaines sessions, lance `bash ~/alina142.sh`.
3. Cherche **GPT-OSS 120B** dans le bilan des essais ou sur la nouvelle carte. **Qwen 32B** indique le premier secours et **Qwen 3B** le calcul local. Le quota Cloudflare est partagé. Une fois épuisé, le relais passe directement au 3B. Les anciens gestes et cartes gardent leur origine.

## 141 · Cartes 3D de zéro

1. Termine la série en cours. Depuis la 140d, lance **Mise facile → Vérifier maintenant**. Ferme et rouvre Godot sans enregistrer les anciens scripts. Vérifie **CHRONOS / 141**.
2. Ouvre **test map à Lina → Copier 32B**. Dans la session Termux de l’ancien relais, fais **Ctrl+C** et colle la commande une fois. Vérifie **Alina 141**. Garde la session ouverte. Tes paramètres Workers AI, ton association et ton 3B sont réutilisés. Les prochains démarrages du relais se font avec `bash ~/alina141.sh`.
3. Reste dans **test map à Lina** hors combat. Si le bouton affiche **Reprendre**, touche-le. Une série de compagnons déjà lancée finit d’abord. La création démarre toute seule et reprend après 90 secondes entre deux cartes. **Créer de zéro** permet de démarrer plus tôt. **Pause** suspend les créations. Quitter la galerie rend le relais aux compagnons.
4. Regarde la nouvelle carte. **Qwen 32B** sur sa fiche confirme une création distante acceptée. **Qwen 3B** accompagne une création locale et son motif. Le message de configuration seul ne confirme aucune création. **Test libre 3D** permet de parcourir la carte. Tu peux conserver une ancienne sélection pendant une création et retrouver la plus récente dans le menu.

Les mondes utilisent des formes 3D, des collisions, des hauteurs variées et des missions au sol. Un plan refusé ne remplace jamais une ancienne carte. Le quota quotidien de Workers AI est partagé avec les gestes. Quand il est épuisé, Alina utilise le 3B jusqu’au changement de jour UTC.

[Essais et limites](../tests/141/README.md) · [Passation](Passation141.md)

## 140d · Qwen 32B et carnet de gestes

1. Une fois la série en cours terminée, lance **Mise facile → Vérifier maintenant** depuis la 140c. Ferme et rouvre Godot sans enregistrer les anciens scripts. Vérifie **CHRONOS / 140d**.
2. Ouvre **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes → Copier 32B**. Dans la session Termux où tourne l’ancien relais, fais **Ctrl+C** puis colle la commande une fois. Vérifie **Alina 140d**. L’association, les paramètres Workers AI et le 3B existants sont réutilisés.
3. Garde Termux ouvert et Auto actif hors combat. **Créer avec Qwen** permet de demander une série. Dans **Gestes → Dernière série**, regarde la nouvelle ligne de chaque essai. **Qwen 32B** confirme que le jeu a reçu une proposition distante valide. **Qwen 3B** indique le calcul local et son motif. « 32B configuré » confirme uniquement la configuration.

Les prochains démarrages du relais se font avec `bash ~/alina140d.sh`. Le bouton **Copier 3B** sélectionne le fonctionnement local. En cas de quota quotidien épuisé, le 3B prend le relais jusqu’au prochain jour UTC. Une panne temporaire suit sa propre temporisation.

Les deux copies identiques renvoyées par Cloudflare comptent pour un seul geste. Les chiffres 8 et 9 désignent la même position maximale dans les courbes D à Q du texte distant. Le saut, le rythme et les règles du banc 3D restent inchangés. Le jeu peut refuser une variante ou retenir un geste hors combat. Un contact au banc et un impact en bataille se mesurent séparément.

Le carnet conserve les gestes déjà présents et ne retire plus le plus ancien à la treizième création. Le compteur de **Gestes** indique la position dans le carnet et le nombre actuel de gestes. Les flèches permettent de passer du dernier au premier. Le nombre d’essais par série reste de trois. Les anciens gestes déjà retirés avant la mise à jour ne sont pas reconstitués.

[Publication](https://github.com/peps8787/Ovni-updates/releases/tag/maj-d4bda30fba89ea2c) · [Vérifications et limites](../tests/140d/README.md) · [Construction](../outils/140d/build.py)

## 140c · Réponses chat du 32B

La mise à jour se fait en deux étapes. Mise facile remplace les scripts du jeu. **Copier 32B** fournit ensuite la commande qui met à jour le relais de Termux.

1. Suspends Auto et laisse la série finir. Depuis la 140b, lance **Mise facile → Vérifier maintenant**. Ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 140c**.
2. Ouvre **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes → Copier 32B**. Dans la session Termux où tourne l’ancien relais, fais **Ctrl+C** puis colle la commande une fois. Vérifie **Alina 140c**. L’association, le modèle local et les paramètres Workers AI existants sont conservés.
3. Garde Termux ouvert et reprends Auto hors combat. **Créer avec Qwen** permet de demander une série. Les prochains démarrages du relais se font avec `bash ~/alina140c.sh`. Le bouton **Copier 3B** sélectionne le mode exclusivement local.

### Reconnaître la réponse du 32B

| Indication | Signification |
| --- | --- |
| Ancien relais | Le jeu voit encore un ancien relais pendant le calcul. Reprends l’étape 2 à la fin de la série. |
| 32B • demande envoyée à Workers AI | La demande est partie. Une réponse reste attendue. |
| 32B • format incompatible • chat • nouvel essai 32B | Le relais retente une fois avec une autre forme de requête. |
| 32B • proposition lisible • 17 champs vérifiés | Le relais a vérifié la réponse distante. |
| Qwen 32B dans le bilan de Gestes | Le jeu a reçu cette proposition du 32B. Le banc décide ensuite si elle entre au carnet. |
| Secours 3B | Le calcul de cet essai a lieu sur le téléphone. Le motif accompagne la ligne. Le 3B est chargé au démarrage pour rester disponible. |

Les anciens gestes et les bilans enregistrés gardent leur origine. Le seul libellé « enveloppe • chat » de la 140b indique une réponse de type chat refusée par le lecteur. Il ne contient pas la réponse elle-même. La 140c précise le motif d'un éventuel refus sans afficher le texte distant.

Pour remplacer un code d’association qui a été partagé, arrête le relais, exécute `bash ~/alina140c.sh --nouveau-code`, puis `bash ~/alina140c.sh`. Saisis le nouveau code dans **Relais Termux → Code privé → Associer**. Cette rotation est indépendante de la mise à jour.

[ZIP de Mise facile](https://github.com/peps8787/Ovni-updates/releases/tag/maj-5d48736a54d581b7) · [Essais et limites](../tests/140c/README.md) · [Construction](../outils/140c/build.py)

---

Historique des versions précédentes

## 140b · Relais et progression

1. Laisse la série se terminer ou touche **Suspendre auto**. Lance **Mise facile → Vérifier maintenant**. Ferme et rouvre le projet sans enregistrer d’anciens scripts. Vérifie **CHRONOS / 140b**.
2. Dans **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**, touche **Copier 32B**. Dans la session Termux qui affiche le relais, arrête l’ancienne version avec **Ctrl+C** puis colle la commande une fois. Vérifie **Alina 140b**. L’association, le 3B et l’accès Workers AI déjà enregistrés sont réutilisés. Aux prochains démarrages, la commande est `bash ~/alina140b.sh`.
3. Laisse Termux ouvert et reprends Auto hors combat. **Créer avec Qwen** demande un essai à la prochaine disponibilité. Le bouton **Copier 3B** sélectionne le fonctionnement local seul. L’ancien lanceur 121h peut reconnaître un relais actif sans le mettre à jour.

**Si ton code privé a été exposé**, après installation de la 140b, arrête le relais, exécute `bash ~/alina140b.sh --nouveau-code`, puis `bash ~/alina140b.sh`. Dans le jeu, entre le nouveau code dans **Relais Termux → Code privé → Associer**. Cette opération volontaire remplace le code local. Pour simplement consulter le code existant en privé, utilise `bash ~/alina140b.sh --code`. Garde les codes et jetons hors des captures. Révoque tout jeton Cloudflare divulgué chez le fournisseur.

### Suivre un essai

| Ligne affichée | Signification |
| --- | --- |
| 32B • demande en cours | Le relais interroge Workers AI. La durée est celle de cette demande. |
| Secours 3B | Le calcul est local. Le motif accompagne cette ligne. |
| 3B local | Aucune demande distante pour cet essai. Vérifie le mode choisi ou l’accès enregistré. |
| Qwen 32B dans le bilan de Gestes | Le jeu a reçu une proposition distante lisible. Le banc décide ensuite de son entrée au carnet. |
| Délai du 3B dépassé | Cet essai reste vide. La série peut continuer. |

Le modèle indiqué près de la version du programme est celui du dernier acquis si c’était un geste. Les essais suivants peuvent employer un autre modèle. Sur la 140b, le bilan distingue les essais traités des gestes retenus. Les interruptions de lecture conservent le ticket. Un calcul sur un téléphone ralenti peut durer plusieurs minutes. Android peut suspendre le processus.

Le relais demande le 32B pour les gestes libres compatibles. Si le service refuse le schéma ou renvoie un texte inexploitable, il peut faire une demande supplémentaire sans schéma, une seule fois par session. Les appels peuvent consommer le quota et être facturés sur un forfait payant. Le code 3036 maintient le secours 3B jusqu’à minuit UTC. Ne colle aucun jeton dans le jeu.

### Progression

Les trois approches restent notées sur 112,62 points. Avec cette note et les six décisions initiales validées, six défis tactiques rapportent chacun un point. Une ancienne version est réévaluée sans perdre son carnet. Le jeu refuse une variante qui perd un défi acquis. Le bilan de combat reste séparé. Les gestes peuvent continuer à être appris une fois les défis réussis.

[Essais et limites de la 140b](../tests/140b/README.md) · [Lanceur Termux](alina140b.sh)

---


## 140a · Relais 32B

### Depuis la 140

1. Lance **Mise facile → Vérifier maintenant** puis ferme et rouvre le projet sans enregistrer les anciens scripts. Le menu affiche **CHRONOS / 140a**. Conserve le carnet et l’association. Le laboratoire protégé peut encore afficher 137a.
2. Pour mettre à jour le script de Termux, ouvre **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes → Copier 32B**. Attends la fin du calcul, arrête l’ancien relais dans Termux avec **Ctrl+C** puis colle la commande une fois. Le bouton installe le [relais vérifié](alina140a.sh) dans le dossier privé de Termux. Si la révision actuelle affiche déjà « Alina 140a », garde-la. Aux prochains démarrages, utilise simplement `bash ~/alina140a.sh`.
3. Sur **Workers Free**, un accès privé enregistré est repris automatiquement. Si le fichier manque, saisis l’adresse du compte et le jeton limité à Workers AI uniquement dans Termux. Le jeton est masqué. Le relais ne vérifie pas ton forfait. Workers Paid peut entraîner des frais. [Documentation Cloudflare](https://developers.cloudflare.com/workers-ai/get-started/rest-api/).
4. Laisse Termux ouvert et Auto actif hors combat, vue des cartes fermée. Le prochain essai vérifie l’accès sans test supplémentaire. **Créer avec Qwen** permet de le demander tout de suite.

Révoque tout jeton déjà exposé. Si l’un d’eux était enregistré, après arrêt du relais utilise `bash ~/alina140a.sh --cloudflare` pour enregistrer son remplaçant. La commande normale ne redemande pas un accès présent. Pour une session entièrement locale, utilise `bash ~/alina140a.sh --local`. Ne partage ni le jeton, ni le code, ni le contenu de Termux.

### Lire le résultat dans Gestes

**Dernière série • origine de chaque essai** conserve le bilan. Le profil de connexion indique le modèle local chargé, même si les pistes viennent du 32B.

| Affichage | Ce que le jeu a reçu |
| --- | --- |
| Qwen 32B | Le relais a lu les quatorze pistes, le titre, le saut et le rythme. Le banc contrôle ensuite la nouveauté et le contact. |
| Qwen 3B • quota atteint | Le code 3036 déclenche le secours pour cet essai et les suivants. Au prochain essai après minuit UTC, le relais retente le 32B. |
| Qwen 3B • 32B • format de réponse inconnu, réponse tronquée ou piste ou champ refusé | Le relais a écarté la réponse. Le 3B repart de zéro. Aucun champ manquant n’est inventé par le relais. |
| Qwen 3B • accès Cloudflare refusé | Vérifie la validité du jeton et ses droits sur le bon compte. |
| Qwen 3B • mode local | Session locale ou configuration privée absente ou illisible. |

Chaque demande part de pistes vierges, sans pose enregistrée ni réponse précédente. Seule la consigne générique et son schéma vont à Workers AI. Les autres ateliers restent locaux. Un geste retenu rejoint le carnet. Un impact exige une rencontre en combat.

[Tests et limites de la 140a](../tests/140a/README.md) · [Passation](Passation140a.md)

---

Les procédures ci-dessous sont historiques. Pour le relais actuel, utilise [la procédure 140b](#140b--relais-et-progression).

# JT des correctifs · 140

## 140 · Ahsoka avec Qwen 32B et abris du B2 et du 212

### Activer le 32B sur le téléphone

1. Installe la 139 si nécessaire, puis ouvre **Mise facile → Vérifier maintenant**. Après la mise à jour, rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 140**. Le numéro du laboratoire protégé peut rester à 137a.
2. Sur le compte Cloudflare voulu, vérifie le forfait **Workers Free**. Ouvre [Workers AI](https://dash.cloudflare.com/?to=/:account/ai/workers-ai) puis **Use REST API**. Prépare un jeton limité à ce compte, avec les droits Workers AI Read et Edit. [Instructions officielles](https://developers.cloudflare.com/workers-ai/get-started/rest-api/). Garde le jeton privé. Un identifiant de compte seul ne donne aucun droit.
3. Dans **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**, touche **Copier 32B**. Attends la fin du calcul en cours. Dans Termux, arrête l’ancien relais avec **Ctrl+C** puis colle la commande du jeu. Donne l’adresse du compte ou son identifiant, puis colle le jeton uniquement à la saisie masquée de Termux. Le relais réutilise le 3B vérifié ou le télécharge au premier lancement (2,10 Go). Le 32B s’exécute chez Cloudflare.
4. Garde Termux ouvert et l’association existante. Si nécessaire, utilise le code local à 12 chiffres dans **Relais Termux**. Laisse Alina, l’atelier et Auto actifs hors combat, vue des cartes fermée. Une série peut aussi être demandée avec **Créer avec Qwen**.
5. Contrôle **Gestes → Dernière série du relais 140**. Chaque résultat affiche son origine. Seule la mention **Qwen 32B** sur un essai confirme la réception d’un mouvement distant valide. Le banc peut encore refuser un doublon ou une pose inadéquate. Le 3B reste chargé, même quand les trois essais viennent du 32B.

### Tester le 32B avant de jouer

Si tu veux vérifier l’accès tout de suite, utilise cette méthode à la place du bouton **Copier 32B** de l’étape 3. Garde la 140 installée et prépare le jeton du bon compte en suivant l’étape 2. Le test fait **une demande** sur le quota du compte. Il vérifie la forme du geste reçu. Le jeu évaluera la nouveauté et les impacts des gestes de la série suivante.

1. Télécharge [activer.sh](../outils/140/activer.sh) dans les téléchargements Android. La version publique demande ton identifiant de compte. Si tu as déjà le fichier privé `Alina-32B.sh`, ton compte y est prérempli. Garde ce fichier pour toi.
2. Dans Termux, attends la fin du calcul et arrête l’ancien relais avec **Ctrl+C**. Lance `bash /sdcard/Download/activer.sh` ou, pour le fichier privé, `bash /sdcard/Download/Alina-32B.sh`. Si Android refuse l’accès au fichier, la commande `termux-setup-storage` permet d’autoriser Termux à lire les téléchargements.
3. Le programme contrôle l’empreinte du relais 140. Vérifie **Workers Free** dans ton tableau de bord avant de répondre **o**. Le programme ne peut pas lire ton forfait. Colle ton jeton uniquement à la saisie masquée de Termux et valide. L’écran reste vide pendant la saisie.
4. **Qwen 32B vérifié • 14 pistes reçues** confirme la réponse du service. Le jeton est alors enregistré dans le dossier privé de Termux et le relais démarre. Le 3B reste chargé. Le message « en attente du premier résultat » concerne le prochain geste du jeu.
5. Attends que le relais soit prêt, puis suis les étapes 4 et 5 ci-dessus. Tu peux supprimer la copie téléchargée après installation. Les prochaines fois, lance simplement `bash ~/alina140.sh`.

Si le test échoue, l’ancien accès reste intact. Pour « Accès refusé », vérifie les droits **Workers AI Read et Edit** sur le bon compte. Au code 3036, le test mémorise le blocage jusqu’à minuit UTC. En attendant, **Copier 3B** permet de continuer en local. Une fois le relais configuré, la reprise du 32B après renouvellement du quota est automatique.

### Quota et confidentialité

- Le [relais 140](alina140.sh) envoie seulement la consigne de création libre d’Ahsoka et les noms des pistes. Les journaux, les combats, les sauvegardes, les anciennes poses et les autres compagnons restent locaux. Guardian, STOP et la validation manuelle des correctifs du jeu sont conservés.
- Au code Cloudflare 3036, le 3B reprend l’essai en cours et les suivants. Au prochain essai après minuit UTC, le relais retente le 32B. Les surcharges, pertes de réseau, refus d’accès et réponses invalides déclenchent un secours temporaire avec motif. Le [quota gratuit](https://developers.cloudflare.com/workers-ai/platform/pricing/) est partagé par compte. Un compte Workers Paid peut être facturé au-delà de l’allocation gratuite. Le relais ne vérifie pas le forfait.
- Relance normale avec `bash ~/alina140.sh`. Utilise `bash ~/alina140.sh --local` pour une session locale ou `bash ~/alina140.sh --cloudflare` pour reconfigurer. Après arrêt, `bash ~/alina140.sh --oublier` efface la configuration locale. Révoque aussi le jeton chez Cloudflare si nécessaire.

### Voir le duo apprendre et se déplacer

Dans **Ahsoka • Auto**, choisis **B2** ou **212** puis **Inventions**. Une fois les trois programmes disponibles, Alina compose localement des gestes libres et des gestes d’abri. Le carnet conserve 16 créations. L’aperçu ne compte pas comme un lancement en combat.

En partie, chaque compagnon cherche un emplacement accessible qui coupe la ligne de vue de sa menace. Il rejoint l’abri par ses déplacements habituels et joue son geste une fois protégé. Le bilan distingue essais et abris atteints. Les réussites par côté influencent les créations suivantes. Sans abri valide, le compagnon poursuit sa tactique. La création s’arrête quand le jeu est fermé.

[Sources du correctif](../outils/140/build.py) · [Essais et limites](../tests/140/README.md)

# JT des correctifs · 139

## 139 · Alina invente de zéro avec Qwen 3B

### Sur le téléphone

1. Lance **Mise facile • vérifier maintenant**. Après l’installation, ferme et rouvre Godot sans enregistrer les anciens scripts. Vérifie **CHRONOS / 139**. La 138 est le prérequis. Le laboratoire protégé peut toujours indiquer **137a**.
2. Ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**. Touche **Copier 3B**, puis dans Termux arrête l’ancien relais avec **Ctrl+C** et colle la commande. Le [relais 139](alina139.sh) réutilise le modèle vérifié et l’association. Au premier téléchargement du modèle, prévoir 2,10 Go. Les fois suivantes, lance `bash ~/alina139.sh`.
3. Laisse Termux ouvert et garde Alina, l’atelier et Auto actifs hors combat. Ferme la vue des cartes. Les cartes peuvent rester en pause. L’école partage les créneaux entre les trois compagnons. La fiche d’Ahsoka lui donne la priorité. **Créer avec Qwen** est facultatif.
4. Le bandeau **pistes vierges** indique que chaque calcul part sans exemple. Le journal indique les réponses reçues, les motifs de refus et les gestes retenus. **De zéro** accompagne le nom proposé par le 3B. Feuillette les gestes pour les revoir au ralenti. Un nom différent ne suffit jamais à valider une création.
5. Les mouvements classés **attaque** sont jouables au Temple en **Libre** ou **Menaces**. Un départ compte une utilisation, un impact compte des dégâts mesurés. Les autres mouvements se jouent au repos, près d’Alina. Le saut reste visuel.

### Ce qui change

Dans la 138, le relais montrait la réponse précédente au 3B lors des deux derniers essais. Le relais 139 isole les trois calculs. Le modèle reçoit le sens des articulations, les limites des valeurs et les compteurs du répertoire. Il choisit le nom, les quatorze courbes, le rythme et le saut. Le jeu ne lui fournit aucune pose. Il contrôle ensuite les trajectoires et les teste sur le squelette du jeu.

Une simple accélération, un décalage, un changement d’amplitude, une lecture inversée, un miroir ou une retouche limitée à un bras ne suffisent pas. Alina compare les mouvements aux créations libres du carnet de douze gestes et aux 48 dernières créations libres sorties du carnet depuis cette mise à jour. Une série peut se terminer sans geste retenu. Auto poursuit les essais lors des créneaux suivants.

Avec le relais **137b**, seule la première réponse part de zéro. La 139 écarte les deux autres, y compris après relance. Le 1,5B continue de proposer des variantes. Les anciens gestes et leurs compteurs restent lisibles. **STOP**, **Suspendre auto** et la déconnexion volontaire restent disponibles.

[Résultats des essais et limites](../tests/139/README.md)

## 138 · Mouvements libres d’Ahsoka

1. Lance **Mise facile • vérifier maintenant** puis ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 138**. Le laboratoire protégé peut toujours indiquer **137a**.
2. Garde Qwen 3B lancé dans Termux. Si tu as déjà le lanceur 137b, utilise `bash ~/alina137b.sh`. Sinon, touche **Copier 3B** dans **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**. Arrête l’ancien relais puis colle la commande. Garde ton association.
3. Active Alina, l’atelier et Auto. Reste hors combat et ferme la vue des cartes. Les cartes peuvent rester en pause. Alina lance ses essais automatiquement. **Créer avec Qwen** donne la priorité à Ahsoka.
4. Regarde **création libre** dans **Gestes**. Chaque ligne représente une partie du corps et se lit de gauche à droite. Les chiffres indiquent des positions successives. Le carnet indique la durée, la catégorie, les départs et les impacts. **Variante** désigne un ancien geste ou une proposition du 1,5B.

Le 3B reçoit une chronologie vide et les résultats du répertoire. Il compose quatorze pistes de deux à six valeurs chacune, le rythme et un éventuel saut. Il choisit les orientations du corps, du buste et de la tête, les appuis, la flexion de chaque genou et les trajectoires des deux bras et des lames. Le jeu interpole ces valeurs et raccorde la séquence à la garde. Il limite les vitesses, garde les pieds au sol en dehors du saut et conserve la navigation et les collisions du personnage. Le saut est visuel. Le modèle fournit des données, aucun code à exécuter.

Le banc 3D écarte les données invalides, les poses immobiles, les trajectoires trop proches et les lames sous le sol. Les attaques libres ont priorité au Temple en **Libre** ou **Menaces**. Une lame doit réellement croiser la cible pendant la séquence. Les deux mains sont testées, avec au plus un impact et les protections du jeu. Sans contact au banc, la création peut se jouer à l’arrêt près d’Alina. Le carnet conserve les douze derniers gestes validés.

[Lire les essais Linux, les pistes produites par Qwen et les résultats des deux combats](../tests/138/README.md). La fluidité et le maintien de Termux en arrière-plan sur Android restent à vérifier.

## 137b · Gestes d’Ahsoka et reprise de Qwen

### Sur le téléphone

1. Au lancement, touche **Mise facile • vérifier maintenant**. Après l’installation, ferme et rouvre le projet Godot **sans enregistrer les anciens scripts**. Vérifie **CHRONOS / 137b**. Le laboratoire protégé peut encore afficher **137a**. Cette mise à jour conserve les deux variantes de Guardian et leurs fichiers de secours.
2. Active Alina et l’atelier. Ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**. Tu peux garder la création des cartes en pause. Ferme la vue des cartes et reste hors combat pour lancer les essais.
3. Si Qwen 1,5B fonctionne déjà, tu peux le garder. Pour passer à **Qwen 2.5 3B**, touche **Copier 3B**. Dans Termux, arrête l’ancien relais avec **Ctrl+C** puis colle la commande. Le premier téléchargement fait **2,10 Go**. Garde Termux ouvert et attends le message de disponibilité. Pour les lancements suivants, utilise `bash ~/alina137b.sh`. Le 1,5B installé se relance avec `bash ~/alina130i.sh`. Un seul relais à la fois. Garde ton association et ton code privé.
4. Retourne dans **Gestes**. Le premier essai part automatiquement quand le modèle est prêt. **Créer avec Qwen** donne la priorité à Ahsoka à la prochaine disponibilité. Le bandeau indique le modèle détecté, le motif d’attente ou le nombre de réponses. Tu peux parcourir les gestes retenus et les revoir au ralenti, main gauche puis main droite.
5. Dans **TEST 188** ou **TEST V188 bis**, choisis **Libre** ou **Menaces**, puis avance pour engager le combat. Ahsoka alterne les attaques apprises en commençant par la plus récente. De retour dans **Gestes**, regarde le numéro du geste, les **départs au Temple** et les **impacts**. L’aperçu ne modifie aucun de ces compteurs.

### Comprendre le résultat

| Affichage | Ce qui a été vérifié |
| --- | --- |
| Invention locale, 112,62 points, décisions 6/6 | Le jeu a testé les tactiques et les approches du compagnon. |
| Ticket confirmé | Le relais a reçu la demande. Le calcul peut prendre du temps. |
| Propositions reçues et retenues | Le modèle propose trois séquences. Le journal explique chaque refus, y compris les doublons. |
| Geste appris | Les positions du corps et des deux lames ont passé le banc 3D sur six cibles. Le jeu garde les douze dernières séquences validées. |
| Départ, puis impact | Le compagnon a commencé une attaque dans le Temple. Un impact est compté si la cible perd des points de vie. |

Les gestes sont des variantes de frappe à deux sabres. Qwen choisit les bras, les arcs des sabres, le pivot et la flexion pendant l’élan, le contact et le retour. Le jeu conserve ses règles de contact, de sécurité des alliés et de dégâts. Il écarte les poses invalides et les trajectoires dont l’écart moyen de pointe reste sous 16 cm.

Si Godot se ferme pendant une série, rouvre le jeu avec la même association et la connexion automatique active. Le jeu retrouve dans le carnet la série et le nombre de réponses déjà examinées. Il lit les résultats encore disponibles chez Termux. Si le relais a lui aussi redémarré, il peut signaler une interruption. Le journal distingue ce cas d’un refus de geste. **STOP** et **Suspendre auto** effacent la reprise locale et demandent l’annulation du calcul au relais joignable.

### Vérification sous Linux

Les [essais de la version diffusée](../tests/137b/README.md) décrivent l’installation, la reprise après fermeture forcée et les deux scènes de combat. La disponibilité du modèle en arrière-plan, le rendu et la fluidité sur téléphone restent à vérifier sur l’appareil.

## 137a · Installation sur une base 121y-bis

Si **Mise facile** a affiché « Version incompatible pour ovni/Atelier109.gd » avec une empreinte commençant par `64216e89` et finissant par `cf00a0a`, la mise à jour s’est arrêtée avant toute écriture. Ce fichier appartient au laboratoire 121y-bis, qui peut encore être présent avec le menu 137.

Touche **Mise facile • vérifier maintenant**. Le lanceur essaie les deux variantes dans le même passage. La console peut encore afficher le refus du premier ZIP. Vérifie le bilan final du lanceur. Après « 1 correctif(s) installé(s) », ferme puis rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 137a** et **Laboratoire 137a**. Garde le relais et le code déjà enregistrés.

La variante conserve le réveil facultatif de Termux, la préférence de réflexion et les versions de la mémoire, des révisions et de l’autonomie propres à cette installation. Le lanceur contrôle les empreintes des cinq scripts protégés avant de les remplacer. Les deux ZIP partagent le même identifiant de mise à jour. Une installation ayant déjà la 137a reste intacte.

### Vérification sur copies

Depuis un dépôt contenant le commit historique `44fc9ca`, lancer `python3 outils/137a/build.py --compat-121y-bis`. Le constructeur lit le ZIP historique dans Git et vérifie son empreinte. Seule la variante de compatibilité est générée. Le ZIP standard reste inchangé.

Sur des copies importées de la 137, utiliser un profil isolé par copie. Lancer [Compat.gd](../tests/137a/Compat.gd) avec `TEST_DUO=1`, en passant après `--` le chemin absolu de `correctifs` puis `121y-bis` ou `121p` selon le laboratoire. Le test actionne le bouton du lanceur et remplace les téléchargements par les ZIP locaux. Sur 121y-bis, il vérifie d’abord le refus de la 137a standard seule, puis l’installation avec les deux ZIP. Relancer sur le même profil avec `deja` et contrôler le menu et Guardian. Les essais sous Linux couvrent Godot 4.4.1 et 4.7.2.

## 137a · Alina se reconnecte à Termux

### Sur le téléphone

1. Lance **Mise facile • vérifier maintenant**. Ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 137a**. La 137a suit la 137 et conserve ses tactiques.
2. Garde une seule session Termux. Si le relais 130i fonctionne déjà, laisse-le ouvert. Si tu as installé ce relais et qu’il est arrêté, relance `bash ~/alina130i.sh`.
3. Ouvre **Menu IA → Alina → Laboratoire → Relais Termux**. Avec une association enregistrée et **Connexion auto** activée, le jeu reprend la vérification. **Vérifier** utilise le code déjà enregistré.
4. Si tu lis **18771 • accès refusé • HTTP 403**, saisis dans **Code privé** les 12 chiffres de la session Termux ouverte, puis touche **Associer**. Le jeu conserve le précédent code jusqu’à validation de la réponse signée. Garde le code privé et masque-le sur les captures.
5. Le libellé **connecté · 121h + modèle prêt** confirme le dernier contrôle du relais et du modèle. 121h désigne ici le protocole compatible du relais 130i. Dans **Mes compagnons → Ahsoka • Auto → Journal des essais**, une ligne **Ahsoka • Qwen** consigne l’évaluation de sa proposition. « Refusé • identique » signifie qu’Alina a déjà ce programme.

### Diagnostic

Le relais 130i réserve le port 18771 avant le lancement de Chronos. Il commence à traiter les demandes quand le port 18770 du modèle s’ouvre. Si le démarrage prend du temps, des requêtes déjà expirées peuvent arriver ensemble. Avec un code de test différent et un démarrage retardé de 26 secondes, le banc sous 137 a reproduit trois messages « Connexion coupée • HTTP » puis un refus 403 côté jeu. Ce message générique à lui seul ne permet pas de déduire le motif sur un autre appareil.

La reconnexion automatique commence maintenant par une requête locale de disponibilité sur 18770, sans identifiant. Alina attend le modèle avant le test signé sur 18771 et contrôle à nouveau le modèle avant d’annoncer la connexion. Les échecs temporaires déclenchent un essai après 2, 4, 8, 16 puis 30 secondes, et ensuite toutes les 30 secondes au maximum. Un refus 403 ou une réponse non authentifiée arrête cette série. La mise en veille, STOP et la désactivation de la connexion automatique annulent la reprise. La pause du créateur de cartes n’interrompt pas l’école.

### Contrôles sur copies

Construire avec `python3 outils/137a/build.py`. Sur une copie importée de la 136c et avec un profil isolé, lancer [Transition.gd](../tests/137a/Transition.gd) avec `TEST_DUO=1`, en passant après `--` le dossier absolu de correctifs, `137-Tactiques-Alina.zip` et `137a-Liaison-Alina.zip`. Le test utilise le lanceur du projet avec les ZIP locaux. Rouvrir le projet pour vérifier le menu, Guardian et les trois contrôles de secours. [Interruptions.gd](../tests/137a/Interruptions.gd) exerce les erreurs HTTP, le minuteur unique, la veille, la déconnexion et STOP sur un profil vide.

Le banc [liaison.py](../tests/137a/liaison.py) nécessite Godot dans le PATH, le projet de test mis à jour et les ports locaux 18770 et 18771 libres. Il utilise un répertoire temporaire et un code de test généré par le relais 130i. Les deux premières commandes emploient un modèle HTTP simulé. La dernière lance le script 130i avec llama-server et le vrai fichier Qwen 2.5 1,5B Q4_K_M déjà présent, vérifié par le script. Les essais sous Linux ne mesurent pas la disponibilité de Termux sur Android.

```bash
python3 tests/137a/liaison.py "$PROJET" --retard 26 --charge 42
REFUS=1 python3 tests/137a/liaison.py "$PROJET" --retard 26
REFUS=1 python3 tests/137a/liaison.py "$PROJET" --gguf "$GGUF"
```

## 137 · Alina invente des tactiques pour Ahsoka, B2 et le 212

### Installer et observer les essais

La 137 demande la **136c**. Si la 137 est publiée sur GitHub, utilise **Mise facile • vérifier maintenant**. Si tu as reçu `Installation-137.zip`, tu peux l’installer directement depuis l’éditeur Godot.

1. Arrête le jeu. Extrais le dossier **Installation137** à côté de `project.godot`. Laisse le ZIP intérieur intact.
2. Ouvre **Installation137/Installer137.tscn**. Lance la scène actuelle (F6 sur ordinateur) puis touche **Installer la 137 sur ce projet**. Le lanceur sauvegarde les cinq scripts dans `.temple_modules` et garde le journal de l’installation.
3. Après l’installation, arrête la scène. Ferme et rouvre le projet **sans enregistrer les anciens scripts**. Vérifie **CHRONOS / 137**.

Active Alina et l’atelier dans **Menu IA → Alina → Laboratoire → Mes compagnons**. Ouvre **Ahsoka • Auto**, puis choisis **Ahsoka**, **B2** ou **212**. Laisse le jeu ouvert hors combat. **Programme** sépare le bilan du Temple des décisions simulées. **Code** affiche les règles du compagnon choisi dans l’ordre où elles s’appliquent. **Journal des essais** indique les cas nouvellement réussis ou la raison d’un refus. Les anciens programmes restent utilisables. Il n’est pas nécessaire de réassocier Termux.

### Ce qu’Alina peut programmer

Après le premier programme, six des douze variantes locales modifient une consigne conditionnelle. Les autres explorent les réglages existants. Alina peut ajouter, modifier ou réordonner jusqu’à trois consignes par compagnon. Qwen peut proposer les mêmes consignes si le relais est disponible. Les données sont validées avant utilisation. Le jeu garde la main sur les collisions, les tirs, les dégâts et les soins.

| Situation simulée | Distances de la cible | Décision recherchée |
| --- | --- | --- |
| Au moins six pas bloqués | 4 et 8 m | Changer de flanc |
| Entre deux attaques, quand la voie est libre | 1 et 1,8 m | Ahsoka change de flanc, B2 et le 212 reculent |
| Alina à 60 PV, à 3 m du compagnon | 1 et 6 m | Couvrir Alina ou venir la soigner |

La reprise nécessite plus de 0,24 s d’attente avant la prochaine attaque et une cible à 2 m au maximum. Le renfort peut se déclencher jusqu’à 65 PV. Le rappel, les secours déjà décidés et une frappe en cours restent prioritaires. Une règle de base peut déjà réussir certains cas.

Un candidat qui perd des points d’approche ou une décision déjà réussie est refusé. À points égaux, une nouvelle tactique peut être retenue en réussissant un cas supplémentaire. Les variantes de réglage de Qwen à tactiques inchangées et les essais légers d’Ahsoka en combat conservent les critères de la 136c. **6/6** mesure les décisions demandées en simulation. Les effets sur les déplacements, les touches et les victoires sont à observer en partie.

### Construction et contrôles

Depuis la racine du dépôt, construire le correctif et, si nécessaire, l’installateur local dans un dossier distinct de `correctifs/`.

```bash
python3 outils/137/build.py
python3 outils/137/local.py ../Installation-137.zip
```

Utiliser une copie de test importée en 136c. Pour le parcours Mise facile, lancer [Installation.gd](../tests/129/Installation.gd) avec le chemin absolu de `correctifs` puis `137-Tactiques-Alina.zip` après `--`. Pour le parcours local, extraire le dossier Installation137 sur une autre copie et lancer [InstallationLocale.gd](../tests/137/InstallationLocale.gd). Relancer le projet après chaque installation. Copier les tests à la racine du projet de test et utiliser un profil temporaire distinct par essai.

```bash
export TEST_DUO=1
XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 -s Inventions.gd
XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 -s Consignes.gd
```

Sous Linux avec Godot 4.4.1 et 4.7.2, sur des copies reconstituées du laboratoire, les deux installations ont réussi. Les cinq sauvegardes et les cinq empreintes du journal concordent. Un second passage ne réinstalle rien. Sous 4.7.2, l’installateur local refuse aussi une archive modifiée et l’absence du prérequis sans toucher aux scripts.

- [Inventions](../tests/137/Inventions.gd) vérifie les anciens carnets, le format des propositions, le refus d’une régression, la lecture de Code, la sauvegarde et STOP. Les réponses Qwen sont simulées.
- [Consignes](../tests/137/Consignes.gd) exerce la rotation locale seule, puis le changement de côté, le recul, la protection de la frappe en cours et les soins dans une arène contrôlée.
- Les essais 136 à 136c couvrent aussi Guardian, les secours, la pause des cartes, la reprise, la veille, la chaleur, les essais légers, l’attente de Qwen et les scores. Adapter uniquement le titre attendu à 137 dans la copie de Pause.gd. L’import de modèles avec le rendu désactivé sous 4.4.1 signale des textures nulles dans le moteur de rendu factice. Les essais ne valident ni le rendu, ni les batailles complètes du Temple, ni Android, ni un serveur Qwen réel.

## 136c · Lire les essais et l’attente de Qwen

Dans **Mes compagnons → Ahsoka • Auto**, « Essais locaux actifs » indique que les recherches locales sont autorisées. Le bandeau indique aussi l’activité qui retarde Qwen et, le cas échéant, le délai minimal avant une nouvelle demande. Une analyse de combat, un avis tactique ou la lecture d’une série de compagnons peuvent par exemple réserver le modèle. Le délai ne garantit pas que la tâche précédente sera finie.

Le numéro de version compte les programmes retenus. La 136c conserve la sélection de la 136b et précise dans le journal quand le score reste identique, y compris si une variante de Qwen est retenue. Les entrées déjà enregistrées gardent leur libellé d’origine.

Le test tactique d’Ahsoka commence à 5, 8 et 11 mètres. Il vérifie aussi le rappel, le contournement et la couverture. À 112,62 points, l’écran affiche « plafond du test d’approche ». Plusieurs programmes peuvent atteindre cette note. Elle ne mesure ni les performances en combat réel ni la qualité des mouvements évaluée dans **École**.

### Contrôles de la 136c

Reconstruire avec `python3 outils/136c/build.py` depuis la racine. Installer `136c-Essais-Alina.zip` sur une copie de la 136b comme indiqué plus bas, puis rouvrir le projet. Copier les deux scripts de [tests/136c](../tests/136c) à la racine du projet de test et utiliser un profil temporaire distinct pour chacun.

```bash
TEST_DUO=1 XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 -s Attente.gd
TEST_DUO=1 XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 -s Scores.gd
```

Le premier test simule les tâches concurrentes et une réponse de chargement du modèle sans envoyer de requête. Le second vérifie les quinze couples vitesse et distance des trois approches, puis les égalités, les refus et le titre du journal. Les contrôles portent sur le laboratoire sous Linux. Ils ne mesurent pas la disponibilité du relais sur le téléphone ni les progrès en bataille.

## 136b · Apprendre avec les cartes en pause

Après la 136a, installe **Mise facile** et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 136b**. Garde **test map à Lina** en pause et ferme cette vue. Ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto**. Hors combat, le premier programme validé remplace « En préparation ». Le **Journal des essais** montre aussi les propositions refusées.

- **Essais locaux actifs** confirme que les essais continuent sur l’appareil. Qwen est facultatif. Le bandeau précise par exemple si le relais Termux est sans association ou si sa connexion automatique est coupée.
- **Auto en pause** indique le premier blocage rencontré. Si le message indique « Atelier suspendu », reviens à **Mes compagnons → Activer l’atelier**. Si tu as suspendu les essais dans le panneau d’Ahsoka, touche **Reprendre auto**.
- La pause des cartes laisse fonctionner l’école commune et les essais légers d’Ahsoka en combat. Elle conserve le réglage des cartes et ne coupe plus une demande Qwen de l’école en cours. Les contrôles de Guardian, STOP, la veille, les protections thermiques et la déconnexion volontaire restent en place.

### Contrôles de la 136b

Exécuter `python3 outils/136b/build.py` depuis la racine du dépôt. Sur une copie importée de la 136a, utiliser [Installation.gd](../tests/129/Installation.gd) avec le dossier absolu de `correctifs` puis `136b-Ecole-Alina.zip` en arguments après `--`. Fermer puis relancer Godot. Copier les trois scripts de [tests/136b](../tests/136b) à la racine du projet de test. Utiliser uniquement des profils temporaires vierges, en réutilisant celui de Pause pour sa reprise.

```bash
export TEST_DUO=1
profils=$(mktemp -d)
XDG_DATA_HOME="$profils/pause" godot --headless --fixed-fps 60 -s Pause.gd
XDG_DATA_HOME="$profils/pause" godot --headless --fixed-fps 60 -s Pause.gd -- reprise
XDG_DATA_HOME="$profils/relais" godot --headless --fixed-fps 60 -s Relais.gd
XDG_DATA_HOME="$profils/terrain" godot --headless --fixed-fps 60 -s Terrain.gd
```

Sur des copies reconstituées du laboratoire sous Linux avec Godot 4.4.1 et 4.7.2, le lanceur installe le correctif une fois puis indique « Jeu à jour ». Les sept empreintes du journal concordent. Les contrôles du menu, de Guardian, des secours, du premier programme avec les cartes en pause, de la séance de mouvements, de la reprise, des motifs de suspension et de STOP ont réussi. Le relais utilise une réponse simulée. L’arène plane sans adversaires vérifie la présence d’Ahsoka et l’évaluation tactique. Les combats complets du Temple, le vrai modèle Termux et Android restent à vérifier.

## 136a · Essais en pleine partie

Après Mise facile, fermer et rouvrir le projet. Activer l’atelier des compagnons et le mode Libre ou Menaces dans le Temple. Dans **Mes compagnons → Ahsoka • Auto → Journal des essais**, chercher « Combat local ». Le journal garde les 24 dernières entrées. Les séances complètes du modèle 3D et les propositions Qwen reprennent hors combat. Les avis tactiques de Termux restent disponibles.

- En partie, Alina teste une variante locale d’Ahsoka à la fois, sur la vitesse d’approche ou la distance de déclenchement du sabre. Elle prépare puis évalue sur deux passages distincts du minuteur. Elle attend la fin de la frappe pour appliquer un réglage.
- Après au moins trois secondes, la cadence visée est de 15 s dès 20 FPS et de 30 s à 10–19 FPS. Sous 10 FPS ou après une image de plus de 120 ms, le prochain essai attend au moins deux secondes de retour au calme. La surchauffe, la suspension ou STOP interrompent les essais. Aucun rattrapage en rafale.
- Le banc existant vérifie les trois approches, la couverture, le rappel et le détour. Un score inférieur reste refusé. À égalité, une distance plus courte peut être retenue si elle aurait conservé tous les départs réussis observés (au moins un) et différé au moins deux ratés. Cette estimation sur les douze derniers arcs exploitables du réglage en cours ne prédit pas les touches futures.
- Les fenêtres interrompues sans résultat sont ignorées. Les impacts sont pris en compte immédiatement. Les échantillons de combat restent en mémoire. Les programmes et leur journal utilisent la sauvegarde de la 136 à la sortie du combat, à la suspension ou à la fermeture normale. Un arrêt brutal peut perdre les dernières modifications.
- Les règles générales d’Alina et les corrections manuelles sont inchangées.

Pour reconstruire, exécuter `python3 outils/136a/build.py` depuis la racine. Sur une copie importée avec Godot 4.4.1 et un profil de test vide, appliquer le ZIP après la 136. Copier `tests/136a/Combat.gd` à la racine du jeu et lancer `TEST_DUO=1 godot --headless --fixed-fps 60 -s Combat.gd -- Test188`, puis répéter avec `Test188Bis` et un autre profil. Ce test contrôle les scènes en injectant les FPS, des événements de frappe et une alerte thermique. Il ne mesure pas les performances sur Android.


## Mission 1 en test

Dans Mes compagnons → Ahsoka • Auto, vérifier que les essais sont actifs. Conserver l’autorisation de l’atelier et le relais associé pour Qwen. Fermer la vue des cartes. Les deux rotations indépendantes commencent par Ahsoka, Ahsoka, B2, Ahsoka, Ahsoka, 212. La création automatique de cartes, les essais de carte et l’import automatique de navette sont suspendus. Les tickets déjà transmis peuvent finir.

Hors combat, vérifier le journal des essais après 60 secondes et l’école de mouvement sur deux minutes. Le moteur génère des programmes dans les limites du langage de la 135. Un candidat refusé ne remplace pas le programme retenu. En combat Libre ou Menaces, contrôler la marche, les attaques et le soutien. Vérifier les avis tactiques Termux puis comparer les mesures au retour. Vérifier STOP, pause thermique, redémarrage et conservation des programmes. Aucun test Android réalisé ici.

## Retours du joueur à reproduire séparément

- Anakin arrive, reste bloqué et tombe sans utiliser ses pouvoirs. Enregistrer positions, cible, portée, visibilité et délais de chaque pouvoir. Rejouer l’encerclement et vérifier bulle, dégagement, projection d’un soldat contre un autre et attaques au sabre.
- À réception du dossier de navigation d’Alina, comparer les mêmes trajets avec et sans ses règles, sur les alliés puis le boss. Garder Alina inchangée. Mesurer temps immobile, gain de distance, collisions, détours et FPS.
- Les alliés restent groupés. Tester une dispersion vers des postes distincts pour gagner du terrain. Relever les refus de poste et la couverture.
- Rex demande une reproduction précise du défaut avant diagnostic.
- Canonniers de Taba, conserver les modèles réussis et isoler la panne d’intégration en partie. Navettes, reprendre le ticket existant de mise à l’échelle.

Ces points restent ouverts et ne sont pas inclus dans le correctif de planification.
