"""Adapter l'atelier 121h vérifié. Conserver son traitement des tickets et de B2."""

def labo(s, swap, local):
    start = s.index("func configurer121h():")
    end = s.index("\tvar auto_reprise:=reprise121h", start)
    s = swap(s, s[start:end], local("connexion.gdpart"))
    start = s.index('\ttexte.text+="Si Termux est ouvert,')
    end = s.index('\tbouton(actions,"Copier la commande"', start)
    s = swap(s, s[start:end], r'''	texte.text+="Lance une seule session Termux. Si le relais est déjà ouvert, garde-le. Sinon, lance bash ~/alina121h.sh ou copie la commande ci-dessous.\n\nÀ la première connexion, saisis les 12 chiffres privés et touche Associer. Ensuite, CHRONOS ON vérifie automatiquement le relais et le modèle. Vérifier relance le contrôle sans ressaisir le code.\n\nRéactiver tout reprend aussi les séries et le B2. Les corrections restent à valider. Réflexion Termux en bataille se règle séparément."
	if lie:
		bouton(actions,"Connexion auto · "+("ON" if auto121i else "OFF"),bascule_lien121i,"09685e" if auto121i else "1c354c")
	if demande_c or association_i:return
''')
    s = swap(s, 'Lance bash ~/alina121g.sh si déjà installé ou copie la commande dans Termux.',
             'Vérifie la session existante. Si elle est arrêtée, lance bash ~/alina121h.sh ou copie la commande.')
    s = swap(s, 'if not ticket_disque_i().is_empty():\n\t\tsignaler121h(info+',
             'if hors_combat.call() and not ticket_disque_i().is_empty():\n\t\tsignaler121h(info+')
    s = swap(s, '\tannuler_c(pause_mobile)', '\tinterrompre_lien121i()\n\tannuler_c(pause_mobile)')
    s = swap(s, '\tannuler_c(true)\n\tvar anciens:', '''	var relancer:bool=reprise121h and auto121i
	annuler_c(true)
	if relancer:restaurer121h.call_deferred()
	var anciens:''')
    s = swap(s, "var premier_direct:bool=ancien and not duo.direct121h",
             "var premier_direct:bool=ancien and not direct_confirme121i\n\tif not auto_reprise:direct_confirme121i=ancien")
    s = swap(s, 'finir_i("Relais indisponible. Relance ton relais dans Termux puis touche Récupérer.",true)',
             'finir_i("Relais indisponible. Ticket conservé.",true)\n\t\tif auto121i:differer121i("18771 indisponible","Ticket conservé. Vérifie la session Termux.",resultat!=OK or http in [0,502,503,504])')
    for erreur in ["Code incorrect. Réassocie le relais Termux.", "Réponse du relais non vérifiée. Vérifie Termux."]:
        ligne = 'finir_i("'+erreur+'",true)'
        s = swap(s, ligne, ligne+'\n\t\tif auto121i:differer121i("relais non vérifié","'+erreur+'",false)')
    return s

def diagnostic(s,swap):
    s = swap(s, 'if is_instance_valid(atelier109):atelier109.oublier121h()',
             'if is_instance_valid(atelier109) and atelier109.cle_i!="":atelier109.local121i()')
    s = swap(s, 'if charger_modele and not manuel75 and chat75==null and present75() and not (is_instance_valid(atelier109) and atelier109.termux121h):',
             'if charger_modele and not manuel75 and chat75==null and present75() and not (is_instance_valid(atelier109) and (atelier109.auto121i or atelier109.termux121h)):')
    s = swap(s,'if not pause_mobile:reprise65=false','''if not pause_mobile:
		reprise65=false
		retour_lien121i=false''')
    s = swap(s, 'func _notification(what):', '''var retour_lien121i:=false

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if is_instance_valid(atelier109):
			atelier109.sommeil121i(true)
	elif what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN]:
		if is_instance_valid(atelier109):
			atelier109.sommeil121i(false)
		elif retour_lien121i and reprise65 and not verrou:
			retour_lien121i=false
			reprise65=false
			restaurer65()''')
    s = swap(s,'\t\t\treprise65=true', '''			retour_lien121i=is_instance_valid(atelier109) and atelier109.auto121i and not prive79 and not (choix71 and profil70==0) and not (is_instance_valid(lecon85) and lecon85.visible)
			reprise65=true''')
    s = swap(s, '\tpret71=ok\n', '''	pret71=ok
	if not ok and is_instance_valid(atelier109) and atelier109.termux121h and not atelier109.association_i:
		atelier109.differer121i("18770 indisponible","Modèle 18770 indisponible.",true)
''')
    return s
