# 145 · Bataille de la plage d’Iska

Depuis la 144, utiliser **Mise facile → Vérifier maintenant**, fermer et rouvrir le projet puis choisir **ISKA • Bataille de la plage**. La scène de travail est autonome. Elle ne modifie ni les deux parcours du Temple, ni les sauvegardes. Aucun relais requis.

Les positions proviennent de la V189, après déploiement. Les obstacles et volumes des blindés ont nécessité des décalages. La scène représente les renforts déjà débarqués. Les tirs, les champs, les survols et la fumée sont animés. Les pertes, les objectifs et les vagues ne sont pas simulés. Les deux AAT mesurent 9,75 m de long. Les TABA réutilisent la coque B de la 123.

Sous Godot 4.4.1, le banc Installation.gd de tests/137b/banc installe le paquet depuis la 144 sur un profil jetable. Plage.gd vérifie les protections, le bouton du menu, les effectifs, l’échelle, les six caméras, le zoom, la pause et le retour au menu. Exécuter également tests/144/Temple.gd avec Test188 puis Test188Bis.

Pour reconstruire depuis le projet de travail, utiliser `python3 outils/145/build.py /chemin/vers/projet`. Sans argument, le script réutilise les ressources du ZIP et recalcule le manifeste. Les sources modifiables de la scène et la géométrie d’origine restent dans le dépôt privé du jeu.
