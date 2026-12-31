extends SceneTree
# Lecture d’exports facultatifs sur profil éphémère, du plus récent au plus ancien.
const M=preload("res://ovni/Memoire109.gd")
const N=preload("res://ovni/NeuronesAlina.gd")
const J=preload("res://ovni/Journal109s.gd")
const R=preload("res://ovni/Rapport109s.gd")
const H=preload("res://memoire129/Historique.gd")
const Reflexes=preload("res://atelier131/Reactions.gd")
func _initialize():run.call_deferred()

func rejouer(n,combats):
	var sortie=[]
	for b in combats:
		for f in b.faits:
			if f.type!="decision" or f.action not in ["garde","assaut"]:continue
			for distance in [2.,5.,8.]:
				var s=f.duplicate()
				n.pilote.percevoir(n,s,distance,true,0.)
				sortie.append(n.pilote.choisir("Action",{"garde":0.,"assaut":0.}))
	return sortie

func run():
	var args=OS.get_cmdline_user_args()
	if OS.get_environment("BANC_131")!="1" or not OS.has_feature("linux") or not args or FileAccess.file_exists(M.FICHIER) or FileAccess.file_exists(R.CACHE):
		quit(2)
		return
	var x=JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var m=M.new()
	assert(m.valide(x.memoire))
	m.d=x.memoire
	var n=N.new()
	assert(n.valide(x.cerveau121c.reseau))
	n.cerveau=x.cerveau121c.reseau
	n.pilote.poids=n.cerveau.pilotage121
	n.experience.relire(m.d.combats,n)
	var avant=rejouer(n,m.d.combats)
	print("AVANT ",m.d.nombre," bilans, ",m.d.combats.size()," détaillés, ",n.experience.combats," combats avec lien, ",n.experience.exemples," observations")
	assert(J.ecrire(R.CACHE,J.sceller({"version":1,"nombre":m.d.nombre,"combats":x.incidents.combats,"partiel":false})))
	var hist=H.new()
	hist.charger(m)
	for path in args.slice(1):
		print("IMPORT ",hist.relire_export(m,path))
		hist.charger(m)
	var r=Reflexes.new()
	var debut=Time.get_ticks_msec()
	var a={"neurones120":n,"memoire":m}
	r.lancer(m,[])
	assert(r.travail)
	r.appliquer(a,r.travail.wait_to_finish())
	r.travail=null
	var apres=rejouer(n,m.d.combats)
	var differences=0
	for i in avant.size():
		if avant[i]!=apres[i]:differences+=1
	print("APRES ",hist.ids.size()," bilans, ",r.resultats.archives," détaillés, ",n.experience.combats," combats avec lien, ",n.experience.exemples," observations • ",differences," changements / ",avant.size()," • ",Time.get_ticks_msec()-debut," ms")
	assert(r.resultats.archives>=m.d.combats.size())
	var compte=n.experience.exemples
	r.lancer(m,[])
	assert(r.travail)
	r.appliquer(a,r.travail.wait_to_finish())
	r.travail=null
	assert(n.experience.exemples==compte and apres==rejouer(n,m.d.combats))
	assert(n.cerveau.observations==x.cerveau121c.reseau.observations and m.valide(m.d))
	r.free()
	print("MEMOIRE_OK")
	quit()
