extends "res://embarquement123i/Vol.gd"

# La normale de la porte est l'axe X de la coque. Ne pas faire pivoter le
# vaisseau vers son propre passager ou pendant la traversée du seuil.
static func face(v,bord:float,dt:float):
	var jet=v.world.pilot.cabine123e
	if jet.nav==v.equipe123.coque and jet.etape>=3:return
	var d:Vector3=v.world.walker.global_position-v.global_position
	if d.x*d.x+d.z*d.z<9.:return
	var angle:=atan2(-d.z*bord,d.x*bord)
	v.rotation.y=rotate_toward(v.rotation.y,angle,dt*1.9)

static func placer(p,bord:float,rang:int):
	var z:float=-.64 if rang%2==0 else .64
	p.bord=bord
	p.place123i=Vector3(bord*1.69,0.,z)
	p.porte=Vector3(bord*PONT.BORD,0.,z*.38)

var marches:=false

func preparer(v):
	super.preparer(v)
	# Conserver l'ouverture sur le parvis. Seuls les renforts des marches
	# et de la terrasse haute se réorientent pendant l'approche.
	marches=v.landing.z>=41. and v.landing.z<=85.
	if not marches:return
	for i in v.passengers.size():
		var p=v.passengers[i]
		if p.poste:placer(p,cote,i)
		else:
			p.bord=cote
			p.porte=Vector3(cote*PONT.BORD,0.,-.18 if i%2==0 else .18)
			if v.passengers.size()<=12:
				p.place123i=Vector3(cote*(1.06-.54*floorf(p.rang/2.)),0.,-.55 if i%2==0 else .55)
		p.unit.position=coque.to_global(p.place123i)

func autoriser(v,p)->bool:
	if marches and not p.has("ordre"):
		# La file de déploiement valide une place devant le seuil, jamais
		# un point sous le plancher qui vient de se poser sur les marches.
		var rang:int=maxi(0,p.rang)
		var local:=Vector3(cote*(2.45+.36*floorf(rang/4.)),0.,((rang%4)-1.5)*.64)
		p.goal=v.world.actions.command_ai.constrain(coque.to_global(local))
	return super.autoriser(v,p)

func vol(v,dt:float):
	if marches and not v.friendly and v.world.manual and not v.world.manual.frozen and not v.world.manual.finished and not v.passengers.is_empty() and not v.passengers[0].has("ordre"):
		# Une fois le premier rappel en place, conserver les ancrages au sol.
		if v.elapsed<depart:face(v,cote,dt)
		for p in v.passengers:
			if p.sorti or not is_instance_valid(p.unit):continue
			var d:Vector3=v.world.walker.position-p.unit.position
			p.unit.rotation.y=atan2(d.x,d.z)
	super.vol(v,dt)
