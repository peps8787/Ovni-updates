extends RefCounted

static func exemple(g):
	var n:int=g.numero+1
	while g.cartes.has("poste_"+str(n)):n+=1
	var y:=3+n%5
	return {"note":"Reprendre le poste de garde","demandes":[],"attendre":600,"fini":true,
		"actions":["carte|poste_%d|Poste %d|vide"%[n,n],"taille|18|12","depart|2|%d"%y,
		"mission|Poste de garde|Repousse les deux groupes derrière les barricades",
		"decor|piste|Allée|route|0|%d|18|2|sable"%y,
		"decor|mur1|Abri|mur|5|%d|1|3|jade"%(y-3),
		"decor|mur2|Barrage|mur|10|%d|1|3|ambre"%(y+1),
		"decor|pilier|Tour|tour|13|2|2|2|azur",
		"groupe|a|Appui|ami|soutien|3|%d|2|0"%(y+1),
		"groupe|e|Avant garde|ennemi|assaut|8|%d|2|0"%y,
		"groupe|f|Réserve|ennemi|garde|14|%d|2|0"%(y+1),
		"but|fin|Sécuriser le poste|eliminer|14|%d|4"%y]}

static func enregistrer(g):
	var r=exemple(g)
	var resultat=g.construire(r,int(Time.get_unix_time_from_system()))
	if not resultat.has("plan"):return resultat.erreur
	var ev={"type":"creation","auteur":"Générateur local","source":[g.active.id,g.active.version],
		"reponse":JSON.stringify(r),"contexte":{"local":true},"plan":resultat.plan,"prochaine":resultat.plan.prochaine}
	if not g.noter(ev):return g.erreur
	return ""

static func demande(g):
	var modele=exemple(g)
	var consigne="Crée une mission jouable en français. Réponds avec un seul objet JSON comme cet exemple. Conserve la première action avec son identifiant unique. Personnalise les noms, la mission et les abris. Garde le départ et les groupes accessibles, fini doit être vrai."
	return {"model":"local","stream":false,"temperature":.25,"max_tokens":580,
		"messages":[{"role":"system","content":consigne},{"role":"user","content":JSON.stringify(modele)}]}
