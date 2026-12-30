const REFLEXION_W="user://reflexion121w.txt"
const ACCORD_W="user://accord121w.txt"
func accord121w():
	if memoire.bloque or FileAccess.file_exists(ACCORD_W) or not hors_combat.call() or not verifier.call():return
	var journal:Array=memoire.d.journal
	if journal.size()<8:return
	var empreinte:=""
	for i in 8:empreinte+=str(journal[i].id)
	if empreinte.sha256_text()!="b66aa1f761d745a9a89e3728ef425f47c4d3410bca5de5c9c960341cd3dfc55d":return
	var f:Dictionary=journal[6]
	if f.ligne!=624 or f.combat!=9 or f.cle!="frappe" or f.statut not in ["brouillon","acceptée"]:return
	var original:="\t\tif Geometry3D.get_closest_point_to_segment(point,segment[0],segment[1]).distance_to(point)<.52 and degage(menace) and not jeu.manual.blocked(poing,point):"
	if f.original!=original or f.propose!=original.replace("<.52","<0.546"):return
	if f.statut=="brouillon":
		for autre in journal:
			if not is_same(autre,f) and autre.ligne==624 and autre.statut in ["proposée","brouillon","acceptée"]:return
		if incoherence110(f)!="":return
		statut=SUIVI.decider(memoire,f,"acceptée")
		var precedent=index_fiche
		index_fiche=6
		var ok:bool=f.statut=="acceptée" and decision_verifiee_q(memoire.lire(memoire.FICHIER),f)
		index_fiche=precedent
		if not ok:
			statut="L624 à vérifier dans Mes corrections."
			return
	if not memoire.ecrire(ACCORD_W,"fait"):return
	if cle_i!="" and not get_parent().prive79 and memoire.ecrire(PREF121H,"termux"):
		memoire.ecrire(REFLEXION_W,"on")

