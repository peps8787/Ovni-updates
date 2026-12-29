# Alina 120 • Réseau neuronal en combat

Depuis la 119, touche **Mise facile**, puis ferme et rouvre le projet Godot sans enregistrer les anciens scripts. Active **Menu IA** avant la bataille. L’apprentissage neuronal fonctionne localement, sans démarrer Termux.

Dans **Lancer la bataille**, **TEST 188** et **Campagne complète**, Alina compare la garde et l’assaut quand elle voit une menace et que les deux actions sont permises. Avec le Menu IA désactivé au départ, la campagne reste en observation seule. Le TEST 188 conserve son soutien d’origine, sans la gestion d’escouade 107. STOP et Guardian restent prioritaires.

## Vérification

Ouvre **Laboratoire → Mes progrès** après un engagement. Les consultations comptent les comparaisons. Les choix modifiés comptent les arbitrages qui changent l’action prévue. Un zéro peut simplement indiquer qu’Alina et le réseau étaient d’accord. Le dernier avis affiche les deux risques estimés. Les compteurs sont cumulés, et le bilan est également inclus sous `neurones120` dans l’export téléphone.

* Le réseau 13 → 8 → 1 démarre avec les poids entraînés. Dès le premier engagement, il peut départager deux choix proches, dans une limite de deux points de score. Une décision imposée, un repli et les actions hors comparaison gardent la priorité.
* Après 200 épreuves récentes, le conseil peut être renforcé si la perte logarithmique moyenne baisse de plus de 0,02 face à la moyenne par action, avec au moins 20 observations de chaque action en mémoire. L’écart de risque doit alors dépasser 10 points de pourcentage pour imposer le choix entre les deux actions permises. Ces chiffres mesurent la prédiction, sans garantir davantage de victoires.
* L’apprentissage retient au plus une issue par consultation, dans les 600 ms, pour la même action et la même cible. Le premier dégât subi, la première parade ou la première touche confirmée fournissent le résultat. Un trajet, un placement, un tir retenu ou un raté prévu ne sont pas assimilés à un échec.
* Le fichier local `user://neurones_alina.json` conserve les poids, 2 000 exemples au maximum et les 200 derniers écarts. Une sauvegarde antérieure valide fournit ses poids et est copiée en `.avant120` avant migration. Les épreuves repartent à zéro pour les anciennes étiquettes. Un fichier incompatible est conservé et signalé, sans écrasement.

## Contrôles de livraison

Essais en mode sans affichage sur Godot 4.4.1 avec les trois scènes, un tir et des scores de test contrôlés, vérification du repli et relecture des résultats. Installation, Guardian, secours et relance vérifiés. Simulation de Mise facile et test de sauvegarde sur Godot 4.7.2. Aucun test matériel Android.
