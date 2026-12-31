# Temple et parvis · 130k

Après Mise facile, fermer et rouvrir le projet Godot. Commencer une nouvelle partie.

* **TEST V188 bis • Parvis et Temple** conserve les deux escouades de 45 et 50. La deuxième se mobilise aussi quand le joueur franchit la ligne des galeries à 49 m dans le Temple. La réserve passe de 40 à 88. Les 48 soldats supplémentaires arrivent par les trois allées du fond, par groupes de huit au maximum selon les pertes et les places disponibles. Les soldats essaient un autre chemin si un passage les bloque. Le duel démarre au retour sur le parvis.
* **TEST 188 • Bataille d’origine** lance le duel dès le haut des marches. L’extraction de G1 continue en parallèle. Le hall passe de 20 à 32 gardes et le hangar de 24 à 36. Les défenseurs du hangar peuvent se déplacer sur leur plateforme. La mission se termine au hangar après la neutralisation des menaces actives du Temple.
* **Sur le parvis**, deux navettes arrivent à six secondes d’intervalle. Chacune transporte douze soldats, dont deux tireurs aux portes. Viser les tireurs, intercepter les appareils ou défendre le haut des marches. Le duel terminé, le marqueur désigne les renforts encore en combat. Les survivants isolés en bas dans la vallée se retirent à la victoire sans augmenter le nombre d’éliminations.
* **Test map à Lina** propose « Carte locale » pour créer une mission jouable dans une nouvelle entrée. « Demander une carte » demande une mission à Termux. La génération automatique reprend dans la galerie ouverte et laisse la priorité au combat quand on quitte l’atelier. Les avis tactiques reçus en retard sont affichés comme bilans sans donner d’ordre. STOP, Guardian et les contrôles du relais restent en place.

## Vérification sur une copie de travail

Reconstruire le ZIP avec `python3 outils/130k/build.py` depuis la racine du dépôt. Installer le correctif sur une copie importée en 130j avec la campagne 126h. Utiliser un profil temporaire distinct de la sauvegarde du joueur. Exécuter avec Godot en mode headless les scripts de tests/130k via `-s`. Pour Parvis.gd, passer successivement `-- Test188` et `-- Test188Bis`.

Galeries simule une percée, les pertes et la marche depuis le fond. Parvis accélère les vols, appelle directement le déplacement et simule la résolution de G1, les dégâts et les fins de mission. Atelier utilise un relais et des réponses de modèle simulés. Ces vérifications ne mesurent ni la fluidité sur Android ni les délais du téléphone avec son modèle Termux.
