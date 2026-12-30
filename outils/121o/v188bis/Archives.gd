extends "res://createur/restauration/AileHistorique.gd"

# Transformer l'ancienne porte de retour en vraie arcade.
func wall(p:Vector3,d:Vector3):
	if p.z>18. and d.x>40.:
		for s in [-1,1]:super.wall(Vector3(12.75*s,5,p.z),Vector3(19.5,10,.6))
		super.wall(Vector3(0,7.5,p.z),Vector3(6,5,.6))
	else:super.wall(p,d)

func part(p:Vector3,d:Vector3,color:Color,kind:int=0,glow:bool=false,rot:=Vector3.ZERO):
	if p.z>17.6 and absf(p.x)<2.9 and d.y>6.:return
	super.part(p,d,color,kind,glow,rot)
