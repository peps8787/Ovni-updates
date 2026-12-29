# Alina 121h · Reconnecter Alina à Termux

## Si Termux affiche « Ancien relais Alina reconnu »

1. **Garde la session ouverte.** Tu peux laisser le calcul en cours se terminer. Inutile de relancer la commande en boucle.
2. Lance **Mise facile**. Ferme puis rouvre le projet Godot sans enregistrer les anciens scripts. Vérifie **CHRONOS 121h** et **Menu IA ON**. Si Guardian est verrouillé, utilise **Vérifier et réarmer Guardian**, puis **Démarrer**.
3. Entre deux combats, ouvre **Laboratoire → Relais Termux → Réactiver tout**. Avec **Code enregistré**, laisse le champ vide. Si le code a changé, saisis les douze chiffres de Termux uniquement dans le jeu.
4. Attends **Relais vérifié • modèle Termux prêt**. Si l’écran **B2 • Termux** s’ouvre, reste dessus pendant la rédaction. Tu peux consulter les brouillons dans **Mes corrections**.

**Vérifier** contrôle la signature du relais sur le port 18771 et la disponibilité du modèle sur le port 18770. **Réactiver tout** effectue ces deux contrôles puis enregistre ton choix pour les prochaines ouvertures de l’IA. Une signature incorrecte conserve l’association précédente.

## Ce que reprend Alina

| Fonction | Après « Réactiver tout » |
| --- | --- |
| Dialogue IA et Code avancé | Le jeu sélectionne le modèle local de Termux pour les prochaines demandes. |
| Studio 3D | « 3D via Termux » est coché pour les nouveaux projets. Les travaux mis en pause restent en pause. |
| Mes corrections | Alina récupère le ticket d’analyse existant et suit son calcul sans le relancer. Tout brouillon reste à valider. |
| Mes propositions · Droïde B2 | Une fois l’analyse récupérée, le bouton remet la file en mode Auto et ouvre les demandes en attente. Les règles restent à tester et à valider. |
| Mes compagnons | Alina réactive les séries. Avec l’ancien relais, garde le jeu au premier plan pendant les essais. Avec le relais complet, attends « Termux expérimente » avant de quitter le jeu et garde Termux ouvert. |

Le pilotage neuronal, l’observation des combats et l’apprentissage des ordres de Rex restent dans le jeu. **Bilan Rex** permet de consulter les tactiques reprises. Le salon privé garde son choix **Termux ON** séparé pour que tu décides quand envoyer ses messages au modèle du téléphone.

Le redémarrage vérifie les services sans rouvrir le B2 ni réactiver un atelier suspendu manuellement. **STOP**, Guardian, les limites de température et le choix **Sans modèle** restent prioritaires. Pour quitter **Sans modèle**, sélectionne **Dialogue IA** puis touche **Réactiver tout**. **Désactiver** retire l’association et la préférence de reconnexion. Le serveur Termux se ferme dans sa propre session.

## Si un service manque

- **Relais 18771 inaccessible** · Si tu as déjà le script 121g, tu peux lancer `bash ~/alina121g.sh`. Pour installer le script 121h, utilise **Copier la commande** dans le jeu puis colle-la dans Termux. Pour le relancer ensuite, utilise `bash ~/alina121h.sh`. La commande vérifie un relais déjà actif sans fermer de processus.
- **Modèle 18770 en chargement** · Attends le chargement puis réessaie. Si le modèle est arrêté et Chronos installé, lance `bash ~/chronos70.sh` dans une autre session Termux.
- **Calcul en attente** · Si tu as quitté le laboratoire, retourne dans **Mes corrections → Récupérer** puis, si nécessaire, dans **Mes propositions · Droïde → Réessayer**. Ne supprime ni les tickets ni les journaux.
- **Code exposé** · Masque tout code sur tes captures. Pour le renouveler, attends la fin des calculs et récupère les résultats. Dans la session qui exécute le relais, arrête-le avec Ctrl+C. Déplace le fichier `~/.local/share/alina109i/code` sous un autre nom privé puis relance le relais. Saisis le nouveau code seulement dans **Relais Termux** et touche **Réactiver tout**. Garde le dossier des brouillons.

## Vérification sur copies jetables

Construire depuis la racine du dépôt avec `python3 outils/121h/build.py`. Le constructeur vérifie le ZIP 121g de référence puis génère le correctif et le script intégré à la commande.

Sur Linux, tester avec un profil isolé et un projet 121h jetable où le B2 est importé. Les ports 18770 et 18771 doivent être libres. Exécuter `GODOT=/chemin/vers/godot python3 tests/121h/relais.py /chemin/vers/copie121h`. Les échanges Godot et les relais Python sont réels. Le serveur de génération est simulé. Le test vérifie les deux versions de relais, la reprise des files, les demandes du dialogue, du code et du studio, la relance et les refus.

La transition depuis 121g et la relance ont été vérifiées sous Godot 4.4.1 et 4.8. Les essais de mémoire et de secours sur copies séparées reprennent les contrôles de [121g](Alina121g.md). La disponibilité du modèle Android, la température réelle et la mise en veille dépendent du téléphone.
