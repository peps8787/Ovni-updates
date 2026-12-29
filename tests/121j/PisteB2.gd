extends SceneTree
# Uniquement dans une copie jetable du jeu importée, avec HOME dédié.
const J=preload("res://ovni/Journal109u.gd")
const R=preload("res://ovni/Regles109t.gd")

func _initialize():go.call_deferred()

func preparer(m):
	var d={"fiches":[],"file":[],"journal":[],"auto":true,"actives":[-1,-1,-1],"pieces":{}}
	for i in 2:
		var p={"idee":"Test sur piste","comparaison":"<=","seuil":1,"intensite":1,"risque":"Test","test":"Sur piste",
			"si":["distance_alina","distance_cible"][i],"vers":["alina","cible"][i],"action":["avancer","attendre"][i],
			"os_Alina":R.OS_ALINA[i],"os_B2":R.OS_B2[i]}
		var mesure={"trajet":0,"arret":0,"reprise":0,"tirs":0,"touches":0,"suivi":0,"garde":0,"reussi":false}
		d.fiches.append({"mission":i,"brut":JSON.stringify(p),"etat":"testée","mesure":mesure,"parent":-1})
		d.file.append([i,i,"demande de test"])
	d.file.append([1,1])
	d.file.append([0,0,"","","precision"])
	assert(J.sauver(m,d))

func appuyer(parent,nom):
	for b in parent.get_children():
		if b is Button and b.text==nom:
			assert(not b.disabled)
			b.pressed.emit()
			return
	assert(false,nom)

func go():
	var args=OS.get_cmdline_user_args()
	if not "--copie-jetable" in args:quit(2);return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	d.ouvrir109()
	var a=d.atelier109
	for i in 3:await process_frame
	var reprise="reprise" in args
	var prive=OS.get_environment("CAS_B2")
	if not reprise:
		assert(not FileAccess.file_exists(J.FICHIER))
		if prive.is_empty():preparer(a.memoire)
		else:assert(DirAccess.copy_absolute(prive,ProjectSettings.globalize_path(J.FICHIER))==OK)
	var avant=J.lire(J.FICHIER)
	var sha=FileAccess.get_sha256(J.FICHIER)
	var n=avant.fiches.size()
	assert(n>=2)
	a.changer121i("b2")
	assert(a.parcours.profil.questions.has("b2"))
	for lot in 3:
		var note=a.parcours.evaluer(3,lot)
		assert(note.bons==note.total and note.faux_positifs==0)
	appuyer(a.actions,"Piste B2")
	var b=a.vue_s
	for i in 3:await process_frame
	assert(b and not b.erreur and b.piste.squelette and b.piste.animation)
	if reprise:
		assert(not b.lot121j and avant.actives==[n-2,n-1,-1])
		for i in 2:
			b.choisir(n-2+i)
			b.decider("retirée")
		assert(J.lire(J.FICHIER).actives==[-1,-1,-1])
		assert(not b.examiner121j() and not b.lot121j)
		print("RETRAIT_OK")
	else:
		assert(not b.req and b.lot121j.size()==2)
		assert(FileAccess.get_sha256(J.FICHIER)==sha and b.donnees.actives==[-1,-1,-1])
		assert(b.groupe121j.reussi and b.groupe121j.suivi_ok and b.groupe121j.tir_ok)
		print("MESURES ",b.groupe121j)
		appuyer(b.actions,"Garder mes fiches")
		assert(not b.req and not b.lot121j and FileAccess.get_sha256(J.FICHIER)==sha)
		appuyer(b.actions,"Vérifier les réussites")
		assert(b.lot121j.size()==2)
		if "stop" in args:
			d.urgence()
			assert(not d.ouvert60() and FileAccess.get_sha256(J.FICHIER)==sha)
			print("STOP_OK")
			quit()
			return
		if "refus" in args:
			b.lot121j[0].fiche.mesure.suivi=1
			b.valider121j()
			assert(b.erreur and FileAccess.get_sha256(J.FICHIER)==sha)
			print("PERIME_OK")
			quit()
			return
		if "stockage" in args:
			a.memoire.bloque=true
			b.valider121j()
			assert(b.erreur and FileAccess.get_sha256(J.FICHIER)==sha and b.donnees.actives==[-1,-1,-1])
			print("STOCKAGE_OK")
			quit()
			return
		appuyer(b.actions,"Valider les réussites")
		var apres=J.lire(J.FICHIER)
		assert(not b.erreur and apres.actives==[n,n+1,-1])
		assert(FileAccess.get_sha256(J.FICHIER+".bak")==sha)
		assert(apres.fiches.slice(0,n)==avant.fiches)
		var classes=apres.journal.back().details.revisions_archivees
		assert(classes.size()+apres.file.size()==avant.file.size())
		for job in apres.file:assert(job.size()!=3)
		if prive.is_empty():assert(apres.file.size()==2)
		print("VALIDATION_OK ",classes.size()," révisions archivées")
	quit()
