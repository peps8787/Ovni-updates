extends SceneTree
# Profil de test vierge. Un même état doit donner deux avis différents
# quand seul l'historique des résultats confirmés change.
const N=preload("res://ovni/NeuronesAlina.gd")
const S={"zone":"parvis","amis":8,"ennemis":7,"groupe":2,"energie":72.,"pv":87.}

func fait(action:String,type:String,t:int)->Dictionary:
	var f=S.duplicate()
	f.merge({"type":type,"action":action,"ms":t,"details":{}})
	if type=="impact":
		f.pv=85
		f.details={"avant":87,"apres":85}
	return f

func bilan(perd:String)->Dictionary:
	var faits=[]
	for i in 10:
		var t:=2000*i
		for action in ["garde","assaut"]:
			faits.append(fait(action,"decision",t))
			faits.append(fait(action,"impact" if action==perd else "frappe_ok",t+500))
			t+=1000
	return {"id":1,"faits":faits}

func _initialize():
	var n=N.new()
	var direct=n.cerveau.duplicate(true)
	var h=n.experience
	var cas={"id":2,"faits":[fait("garde","decision",0),fait("garde","rate_prevu",12),
		fait("garde","tir_bloque",15),fait("garde","impact",601),fait("garde","decision",700),
		fait("assaut","impact",710),fait("garde","decision",800),fait("garde","parade",900),
		fait("garde","impact",910),fait("garde","decision",920),fait("garde","impact",940)]}
	cas.faits.back().details.avant=85
	h.relire([cas,cas])
	assert(h.exemples==1 and h.combats==1)
	assert(n.risque(S,"garde")==n.risque_direct(S,"garde"))
	for perd in ["assaut","garde"]:
		var b=bilan(perd)
		h.relire([b,b])
		assert(h.exemples==20 and h.combats==1)
		var attendu="garde" if perd=="assaut" else "assaut"
		var avis=n.risque(S,perd)
		assert(avis>n.risque_direct(S,perd) and avis-n.risque_direct(S,perd)<=.060001)
		assert(n.risque(S,attendu)<n.risque_direct(S,attendu))
		var hall=S.duplicate()
		hall.zone="hall"
		assert(n.risque(hall,perd)==n.risque_direct(hall,perd))
		# Neutraliser le biais de départ pour comparer les effets des deux bilans.
		n.pilote.percevoir(n,S,4.,false,0.)
		var options={}
		for k in ["assaut","garde"]:
			var v=n.pilote.entrees[k].duplicate()
			v[5]=(n.risque_direct(S,k)-n.risque_direct(S,perd if k==attendu else attendu))
			v[6]=n.risque_direct(S,"garde")+n.risque_direct(S,"assaut")-1.
			options[k]=0.
			for i in 7:options[k]-=v[i]*n.pilote.SORTIES[k][i+1]
		assert(n.decider("Action",options)==attendu)
		assert(n.decider("Action",{"repli":0.})=="repli")
	assert(n.cerveau==direct and n.observations==0 and not n.fiable())
	n.pilote.percevoir(n,S,4.,false,0.)
	n.lecon_rex121("advance",[n.pilote.trace("direct")],true)
	assert(n.sauver())
	var relu=N.new()
	relu.experience.relire([bilan("garde")])
	assert(relu.cerveau.rex_progres==1 and relu.pilote.poids.has("direct"))
	assert(relu.exporter121c().experience==n.exporter121c().experience)
	assert(relu.observations==0 and relu.cerveau.memoire.is_empty())
	print("EXPERIENCE_OK")
	quit()
