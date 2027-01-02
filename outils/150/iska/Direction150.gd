extends RefCounted

# Un essai local réutilise le front, les collisions et le classement du jeu.
static func composer(p,numero):
	var rng=RandomNumberGenerator.new()
	rng.seed=5009+numero*7919
	var bilan=p.carnet.get_value("iska","bilan",[])
	var pertes=0
	if p.ligne148(bilan,[0,0,0,0,0,0],[350,203,301,100000,100000,1]):pertes=int(bilan[1])
	var expose=pertes>=24
	var axe=1 if numero%2 else -1
	var gauche=0
	for b in p.fixes148:gauche+=1 if b.get_center().x<0 else -1
	if absi(gauche)>1:axe=1 if gauche>0 else -1
	var nom="Passe du levant" if axe>0 else "Passe du couchant"
	var choix=[]
	# Réserver deux chemins entre les étages de la plage.
	for z in [8,0,-9,-18,-24]:
		for sens in [axe,-axe]:
			var x=sens*rng.randi_range(5,13)
			var b=[x,z+rng.randi_range(-1,1),rng.randi_range(2,4),2,1 if z<0 else 2,1 if sens==axe else 0]
			var essai=choix.duplicate(true)
			essai.append(b)
			if p.placer148(essai,p.fixes148):choix=essai
	var groupes=[rng.randi_range(97,117),rng.randi_range(112,129)]
	var vagues=[]
	var regles=[]
	for i in 3:
		var voie=axe*[4,-2,1][i]
		vagues.append([[voie,80+i*6,3+i,9,3,2],[-voie,90,2+i,7+i,2+i,3]])
		regles.append([0,i+1,0,6+i,3,4+i])
		regles.append([1,i+1,0,11,0,voie])
	regles.append_array([[0,0,1,16,2,10],[0,3,2,40,0,0]])
	return {"nom":nom,"renfort":15 if expose else rng.randi_range(22,31),"vagues":vagues,
		"intention":("Je renforce plus tôt après %d pertes. "%pertes if expose else "Je couvre les deux flancs. ")+"Approche par la "+("droite." if axe>0 else "gauche."),
		"abris":choix,"groupes":groupes,"regles":regles}

static func expliquer(p):
	var plan=p.simulation.plan if p.simulation else p.plan147
	var lignes=["ALINA   /   ISKA       •       "+p.info.text,""]
	if not plan:
		lignes.append("J’attends un plan. « Alina locale » fonctionne sans Termux. « Création » utilise le budget 120B.")
	else:
		var source=("Alina locale" if p.local150 else "GPT-OSS 120B") if p.simulation else p.source150()
		lignes.append(plan.nom+"   •   "+source+"\n"+plan.get("intention",""))
		var g=plan.get("groupes",[120,115])
		lignes.append("Je déploie 46 renforts à %d s ou dès 24 pertes. Objectif au nord, en (0, −29)."%plan.renfort)
		for i in 3:
			lignes.append("\nVAGUE %d    /    %d adversaires"%[i+1,[g[0],g[1],350-g[0]-g[1]][i]])
			for camp in 2:
				lignes.append(("Alliés   " if camp==0 else "Adversaires   ")+("axe %d m, largeur %d %%, avance %d, tir %d/10, écart %d, repli %d"%plan.vagues[i][camp]))
		lignes.append("\nABRIS    /    coordonnées x, z en mètres")
		for b in plan.get("abris",[]):
			lignes.append("%s   (%d, %d)    •    %d × %d m, hauteur %d m"%[["Orange","Turquoise","Jaune"][b[5]],b[0],b[1],b[2],b[3],b[4]])
		lignes.append("\nORDRES CONDITIONNELS")
		for r in plan.get("regles",[]):
			lignes.append("%s • %s • %s %d → %s %d"%[["Alliés","Adversaires"][r[0]],"vague %d"%r[1] if r[1] else "toutes",["secondes ≥","pertes ≥","ennemis ≤"][r[2]],r[3],["axe","avance","tir","écart"][r[4]],r[5]])
		if not p.ticket:
			var doc=p.rapport148a()
			if doc.banc_3d:
				var b=doc.banc_3d
				lignes.append("\nBANC 90 s    /    %d pertes, %d adversaires éliminés"%[b.pertes_alliees,b.adversaires_elimines])
			if doc.test_3d:
				var t=doc.test_3d
				lignes.append("PARTIE    /    %d pertes, %d adversaires éliminés"%[t.pertes_alliees,t.adversaires_elimines])
				for a in t.get("ordres_termux",[]):
					lignes.append("Termux • vague %d à %.1f s • axe %d, avance %d, écart %d"%[a[0],a[1]*.1,a[2],a[3],a[4]])
	if not p.variante149:lignes.append("\nSÉANCE\n"+"\n".join(p.historique150))
	return "\n".join(lignes)
