extends RefCounted
# Analyse déterministe. Aucun accès aux nœuds, au disque, à l'horloge ni au réseau.
var precedent := -1.0
var zone := 0
var intervalle := 500

func reset():
	precedent = -1.0
	zone = 0
	intervalle = 500

func cadence(amis:float, autres:float, base:float, faible:bool)->float:
	if not is_finite(amis+autres) or minf(amis,autres)<0.0:
		reset()
		return base
	var ratio := amis / maxf(amis+autres,0.001)
	var variation := absf(ratio-precedent) if precedent>=0 else 0.0
	precedent = ratio
	zone = 0
	var delai := base
	if minf(amis,autres)<=0.0:
		zone = 1
		delai += .08
	elif variation>=.09:
		zone = 3
		if not faible: delai -= .04
	elif absf(ratio-.5)>.22:
		zone = 2
		delai += .05
	intervalle = roundi(1000.*delai)
	return delai

static func valide(a:Array)->bool:
	if a.size() not in [15,22] or a[1] not in ["exterieur","hall","choix_G2"]:return false
	for i in a.size():
		if i==1:continue
		if typeof(a[i]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(a[i]) or absf(a[i])>1.0e11:return false
		if i!=2 and a[i]<0:return false
	if a[4]>2000 or a[5]>2000:return false
	if a.size()==22 and (a[21]>3 or a[20]>1000 or a[15]>1000):return false
	return true

static func bilan(rows:Array)->String:
	var fps:Array[float]=[]
	var pire := INF
	var phase := ""
	var lent := 0
	var physique := 0
	var rendu := 0
	var charge := 0
	var plans := 0
	var pic := 0
	var perception := 0
	var effectif := 0
	var bascules := 0
	var lent_plan := 0
	var total := 0.0
	var cap_bas := 0
	for a in rows.slice(-118):
		if not a is Array or not valide(a) or a[4]<=0:continue
		var objectif := minf(60.,float(a[5])) if a[5]>0 else 60.
		var budget := 1000./objectif
		fps.append(float(a[4]))
		total += float(a[4])
		if a[4]<pire:
			pire=a[4]
			phase=a[1]
		if objectif<60.:cap_bas+=1
		var ralenti:bool=a[4]<objectif*.9
		if ralenti:
			lent+=1
			if a[8]>=budget*.45:physique+=1
			if a[9]>=600 or a[10]>=1000000:rendu+=1
			if a[7]>=budget*.8:charge+=1
		if a.size()==22 and a[15]>0:
			plans+=int(a[15])
			pic=maxi(pic,int(a[17]))
			perception=maxi(perception,int(a[18]))
			effectif=maxi(effectif,int(a[19]))
			if a[21]==3:bascules+=1
			if ralenti and a[17]>budget*300.:lent_plan+=1
	if fps.is_empty():return "CHRONOS • Mesures insuffisantes."
	fps.sort()
	var n:=fps.size()
	var s:="CHRONOS • %d relevés récents • %.1f FPS en moyenne, P10 %.1f, minimum %.1f (%s). %d sous 90 %% de la cible (60 FPS ou plafond inférieur)."%[n,total/n,fps[ceili(.1*n)-1],pire,phase,lent]
	if plans>0:
		s+="\n%d plans, jusqu’à %d unités. Pics commandement %.2f ms et perception %.2f ms (incluse). %d relevés finissant sur une bascule."%[plans,effectif,pic/1000.,perception/1000.,bascules]
	else:s+="\nAucun plan mesuré. Coût IA indéterminé."
	if cap_bas>0:s+="\nPlafond inférieur à 60 sur %d relevés."%cap_bas
	s+="\nPistes à tester, sans application automatique"
	if n<5:return s+" • refaire une capture plus longue avant de conclure."
	if lent==0:return s+" • cadence stable à cette cible. Refaire le test pendant les renforts."
	if lent_plan>0:s+="\n• Pics de planification pendant %d relevés lents. Profiler BattleSense et tester un cache des positions par plan."%lent_plan
	if physique>0:s+="\n• Physique lourde pendant %d relevés lents. Mesurer les paires de collision et les corps au repos."%physique
	if rendu>0:s+="\n• Dessin chargé pendant %d relevés lents. Comparer les ombres et le niveau de détail à caméra identique."%rendu
	if charge>0:s+="\n• Traitement élevé pendant %d relevés lents. Profiler les boucles de mise à jour par unité."%charge
	if lent_plan+physique+rendu+charge==0:s+="\n• Cause non isolée. Comparer CPU, GPU et chauffe sur la même scène."
	return s+"\nComparer le P10 sur trois passages identiques en ne changeant qu’un paramètre."
