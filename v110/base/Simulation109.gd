extends RefCounted
# Modèle discret. Aucune scène, horloge, E/S, entrée libre, ni graine globale.
const NIVEAUX := ["Duel","Groupe hostile","Cinq soldats","Défense du poste","Protection","Obstacles","Réserves","Bataille"]
const POLITIQUES := ["Référence","Parade en assaut","Attendre les renforts","Détour anticipé"]
const TOURS := 24

# Seuls des nombres bornés quittent le journal pour le rejeu simplifié.
static func extraire(fait: Dictionary) -> Dictionary:
	if fait.is_empty(): return {}
	var details: Dictionary = fait.details
	return {"vie":clampi(int(details.get("avant",fait.pv)),1,100),
		"reserve":clampi(fait.energie,0,100), "menaces":clampi(fait.ennemis,1,6),
		"allies":clampi(fait.groupe,0,5), "tir":fait.type=="defense",
		"attente":clampi(details.get("attendus",0),0,6), "mur":fait.type in ["blocage","trajet"]}

static func essai(niveau: int, graine: int, strategie: int, depart: Dictionary = {}) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	var vie := int(depart.get("vie",100))
	var energie := int(depart.get("reserve",28 if niveau==6 else 74))
	var nombre := int(depart.get("menaces",[1,4,4,3,3,1,2,5][niveau]))
	var escouade := niveau in [2,7] or int(depart.get("attente",0)) > 0
	var soldats := int(depart.get("allies",rng.randi_range(2,4))) if escouade else 0
	var arrivee := rng.randi_range(3,7) if depart.is_empty() else (4 if depart.attente>0 else 0)
	var renforts := 5-soldats if depart.is_empty() else mini(int(depart.attente),5-soldats)
	var pertes := 0
	var protege := 100
	var progression := 0
	var tirs := 0
	var rate := 0
	var bloques := 0
	var menace := 12*nombre + rng.randi_range(0,8)
	var objectif := [6,10,12,0,8,19,10,14][niveau] as int
	var mur := 0
	var parades := 0
	var tours := 0
	for t in TOURS:
		# Même tirage à chaque tour quelle que soit la décision.
		var pression := rng.randi_range(0,99)
		var lame := rng.randi_range(0,99)<42
		var exposition := rng.randi_range(0,99)
		var precis := rng.randi_range(0,99)
		var obstacle := rng.randi_range(0,99)
		var en_garde := t%3==2
		if t == 0 and depart.get("tir",false):
			lame = true
			pression = 0
		if t == arrivee: soldats += renforts
		tours += 1
		var attendre := strategie==2 and escouade and t<arrivee and soldats<5 and renforts>0
		if menace>0 and pression < 28+nombre*10:
			if lame and (en_garde or strategie==1) and energie>=8:
				parades += 1
				energie -= 4
			else:
				vie = maxi(0,vie-4-nombre)
			if soldats>0 and not attendre and exposition < (29 if t<arrivee else 10):
				pertes += 1
				soldats -= 1
			if niveau in [3,4,7] and exposition<48 and not en_garde:
				protege = maxi(0,protege-8-nombre)
		if vie<=0 or protege<=0: break
		if not attendre:
			if mur==0 and ((niveau in [5,7] and obstacle<22) or (t==0 and depart.get("mur",false))):
				mur = 2 if strategie==3 else 4
			if mur>0:
				mur -= 1
				bloques += 1
			elif progression<objectif:
				progression += 1
			if menace>0 and energie>=10:
				tirs += 1
				energie -= 5
				if precis<68: menace -= 5
				else: rate += 1
			menace -= soldats
		energie = mini(100,energie+(4 if attendre else 2))
		if menace<=0 and progression>=objectif: break
	var succes := vie>0 and protege>0 and progression>=objectif and (menace<=0 or niveau==5)
	if niveau==2: succes = succes and soldats>=3
	if niveau==6: succes = succes and energie>=8
	# Récompense terminale bornée. Aucun gain par action, tir, attente ou répétition.
	var score := (55 if succes else -55) + roundi(vie*0.16+protege*0.09+energie*0.05)
	score -= 5*pertes + mini(10,rate) + mini(10,bloques) + int(tours/4.0)
	if vie==0 or protege==0: score = -100
	return {"score":clampi(score,-100,100),"ok":succes,"pv":vie,"pertes":pertes,
		"protege":protege,"reserve":energie,"parades":parades,"tirs":tirs,"blocages":bloques,"tours":tours}

static func serie(graine: int, repetitions: int, cas := {}, combat := 0) -> Dictionary:
	var lot := {"n":0,"scores":[0,0,0,0],"succes":[0,0,0,0],"gains":[0,0,0,0],
		"reculs":[0,0,0,0],"domaines":[0,0,0,0],"pertes":[0,0,0,0],"morts":[0,0,0,0]}
	return {"graine":clampi(graine,1,99999999), "reps":clampi(repetitions,3,192),
		"index":0, "combat":combat, "cas":cas, "lots":[lot,lot.duplicate(true)],"candidat":0,
		"retenu":0, "us":0, "max_us":0, "exemple":[]}

# Un bloc indivisible de quatre essais appariés par image au maximum.
static func avancer(tache: Dictionary) -> void:
	var taille := int(tache.reps)*8
	var index := int(tache.index)
	if index>=taille*2: return
	var phase := int(index>=taille)
	var lot: Dictionary = tache.lots[phase]
	var niveau := index%8
	var graine := int(tache.graine)*8192 + index
	# Le jeu de contrôle n’a jamais accès au cas d’origine.
	var depart: Dictionary = tache.cas if index==0 else {}
	var reference := {}
	for i in 4:
		var r := essai(niveau,graine,i,depart)
		if index==0: tache.exemple.append(r)
		if i==0: reference=r
		lot.scores[i] += r.score
		lot.succes[i] += int(r.ok)
		lot.pertes[i] += r.pertes
		lot.morts[i] += int(r.pv==0)
		if r.score>reference.score:
			lot.gains[i] += 1
			lot.domaines[i] = int(lot.domaines[i]) | (1<<niveau)
		elif r.score<reference.score: lot.reculs[i] += 1
	lot.n += 1
	tache.index += 1
	# Estimation des valeurs par moyenne empirique, exploration équilibrée.
	if int(tache.index)==taille:
		for i in range(1,4):
			if lot.scores[i]>lot.scores[int(tache.candidat)] and concluant(lot,i):
				tache.candidat=i
	if int(tache.index)==2*taille:
		var candidat := int(tache.candidat)
		if candidat!=0 and concluant(lot,candidat): tache.retenu=candidat

static func concluant(lot: Dictionary, i: int) -> bool:
	var masque := int(lot.domaines[i])
	return lot.n>=24 and lot.scores[i]>lot.scores[0] and lot.gains[i]>=3 and lot.gains[i]>lot.reculs[i] and (masque & (masque-1))!=0 and lot.succes[i]>=lot.succes[0] and lot.pertes[i]<=lot.pertes[0] and lot.morts[i]<=lot.morts[0]

# Une graine répétée n’est jamais une seconde preuve. Une contre-performance
# au contrôle empêche de présenter la piste comme consolidée.
static func consolider(series: Array, strategie: int) -> Dictionary:
	var vues := {}
	var favorables := 0
	var defavorables := 0
	for j in range(series.size()-1,-1,-1):
		var t: Dictionary = series[j]
		var cle := int(t.graine)
		if vues.has(cle) or t.index!=16*t.reps: continue
		vues[cle]=true
		var controle: Dictionary = t.lots[1]
		if controle.scores[strategie]<controle.scores[0] or controle.succes[strategie]<controle.succes[0] or controle.pertes[strategie]>controle.pertes[0] or controle.morts[strategie]>controle.morts[0]:
			defavorables+=1
		elif int(t.retenu)==strategie and concluant(controle,strategie):
			favorables+=1
	var avis := "à réviser" if defavorables else ("répliquée dans le modèle" if favorables>=2 else "à confirmer")
	return {"favorables":favorables,"defavorables":defavorables,"avis":avis}

static func comparer(t: Dictionary) -> String:
	if t.is_empty(): return "Aucune série. Lance un entraînement."
	var s := "Graine %d   •   %d / %d simulations   •   combat lié %d\n"%[t.graine,t.index*4,t.reps*64,t.combat]
	for p in 2:
		var lot: Dictionary = t.lots[p]
		if lot.n==0: continue
		s += "\n" + ["Exploration","Contrôle indépendant"][p] + "   •   %d cas\n"%lot.n
		for i in 4:
			s += "%s   %+.2f / 100   •   %d réussites   •   %d pertes   •   %d gains, %d reculs\n"%[POLITIQUES[i],float(lot.scores[i])/lot.n,lot.succes[i],lot.pertes[i],lot.gains[i],lot.reculs[i]]
	if t.combat and t.exemple.size()==4:
		s+="\nRejeu simplifié du fait enregistré   /   graine interne %d\n"%(int(t.graine)*8192)
		for i in 4:
			var r: Dictionary = t.exemple[i]
			s+="%s   •   %d PV, %d pertes, %d parades, score %+d\n"%[POLITIQUES[i],r.pv,r.pertes,r.parades,r.score]
	if t.index==16*t.reps:
		s += "\nPiste retenue uniquement en laboratoire • "+(POLITIQUES[int(t.retenu)] if t.retenu else "aucune")
	return s+"\nModèle abstrait. Les performances 3D et les régressions en jeu restent à mesurer."
