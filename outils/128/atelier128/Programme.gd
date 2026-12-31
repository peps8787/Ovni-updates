extends RefCounted
# Machine à pile sans appel de méthode, boucle, expression Godot ni accès fichier.
# Chaque programme est une suite finie et validée. Les registres vivent dans Partie.
const LECTURES=["tour","pv","bouclier","pertes","x","y","distance","ennemis","alliés"]
const OPERATIONS=["+","-","*","/","%","<",">","==","min","max","et","ou"]
const SORTIES=["vie","protection","impact","gel","avance","recul","portee","degats","si"]
static func verifier(code):
	var niveau=0
	for op in code:
		if op in LECTURES or (op.is_valid_int() and op.length()<8) or (op.begins_with("$") and op.substr(1).is_valid_identifier()):
			niveau+=1
		elif op in OPERATIONS:
			if niveau<2:return "Deux valeurs requises avant "+op
			niveau-=1
		elif op in SORTIES or (op.begins_with("=") and op.substr(1).is_valid_identifier()):
			if niveau<1:return "Valeur requise avant "+op
			niveau-=1
		else:return "Instruction inconnue • "+op
	return "Il reste des valeurs sans destination." if niveau else ""

static func calcul(a,b,op):
	match op:
		"+":return a+b
		"-":return a-b
		"*":return a*b
		"/":return int(a/b) if b else 0
		"%":return a%b if b else 0
		"<":return int(a<b)
		">":return int(a>b)
		"==":return int(a==b)
		"min":return mini(a,b)
		"max":return maxi(a,b)
		"et":return int(a!=0 and b!=0)
	return int(a!=0 or b!=0)

static func jouer(j,r,acteur=null):
	var pile=[]
	var h=acteur if acteur else j.heros
	var point=h.case if acteur else Vector2i(r.x,r.y)
	var proche
	var distance=INF
	var valeurs={"tour":j.tour,"pv":h.pv,"bouclier":h.get("bouclier",0) if acteur else j.bouclier,"pertes":j.pertes,"x":h.case.x,"y":h.case.y,"distance":99999,"ennemis":0,"alliés":0}
	for u in j.unites:
		if not j.actif(u) or u==h:continue
		if u.camp==h.camp:
			valeurs["alliés"]+=j.effectif(u)
			continue
		valeurs.ennemis+=j.effectif(u)
		var d=point.distance_to(u.case)
		if d<distance:
			distance=d
			proche=u
			valeurs.distance=ceili(d)
	for op in r.programme:
		if op in LECTURES:pile.append(int(valeurs[op]))
		elif op.is_valid_int():pile.append(op.to_int())
		elif op.begins_with("$"):pile.append(j.registres.get(op.substr(1),0))
		elif op in OPERATIONS:
			var b=pile.pop_back()
			var a=pile.pop_back()
			pile.append(clampi(calcul(a,b,op),-10000000,10000000))
		else:
			var v=pile.pop_back()
			match op:
				"si":
					if not v:return
				"vie":h.pv=clampi(h.pv+v,0,h.get("max_pv",h.profil[0]))
				"protection":
					if acteur:h.bouclier=clampi(h.get("bouclier",0)+v,0,100)
					else:j.bouclier=clampi(j.bouclier+v,0,100)
				"degats":h.profil[2]=clampi(v,1,50)
				"portee":h.profil[1]=clampi(v,1,maxi(j.p.largeur,j.p.hauteur))
				"impact":
					if proche and proche.pv>0:
						var n=j.effectif(proche)
						proche.pv=clampi(proche.pv-v,0,proche.get("max_pv",proche.profil[0]))
						if proche.camp=="ennemi":j.pertes+=n-j.effectif(proche)
						j.tirs.append([point,proche.case,h.camp])
				"gel":
					if proche:proche.gel=j.tour+maxi(0,v)-1
				"avance","recul":
					var cible=h if op=="avance" else proche
					if acteur and cible==h and proche:point=proche.case
					if cible and cible.pv>0:
						var dir=Vector2i(Vector2(point-cible.case).normalized().round())
						if op=="recul":dir=-dir
						for i in clampi(v,0,maxi(j.p.largeur,j.p.hauteur)):
							var dest=cible.case+dir
							if not Rect2i(0,0,j.p.largeur,j.p.hauteur).has_point(dest) or j.murs.has(dest) or j.occupe(dest):break
							cible.case=dest
				_:j.registres[op.substr(1)]=v
