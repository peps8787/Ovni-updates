def combat():
    entries=[]
    def patch(path,a,b):
        entries.append(dict(path=path,op='anchor',anchor=a,replacement=b))
    for root in ('','origine119/'):
        p=root+'powers/Actions.gd'
        a='if pression121k and g in pression121k.groupe and pression121k.tirer(g):continue'
        patch(p,a,'''if not g.allied and not spectator and game.manual and not game.manual.finished and not game.manual.frozen and not game.enemies_static():
				var candidate121x=game.get_node_or_null("CorpsChronos70")
				if is_instance_valid(candidate121x) and candidate121x.has_method("intercepter107") and not candidate121x.rendu and not candidate121x.suspendue and candidate121x.vie>0. and not game.duo.actif:
					var but121x:Vector3=candidate121x.global_position+Vector3.UP*1.05
					var dist121x:float=g.centre().distance_to(but121x)
					var autre121x=command_ai.target_cache.get(g.index)
					var proche121x:float=g.centre().distance_to(p+Vector3.UP*1.35)
					if is_instance_valid(autre121x) and autre121x.health>0. and autre121x.allied:
						proche121x=minf(proche121x,g.centre().distance_to(autre121x.centre()))
					if dist121x<=(90. if g.rank==3 else 55.) and (dist121x<=proche121x or (g.index+g.salvo)%3==0) and not game.get_node("Projection").blocked(g.centre()+Vector3.UP*.38,but121x):
						if command_ai.sense.ready_to_fire(g,-107,but121x,age):
							g.salvo+=1
							if (g.salvo*43+g.index*17)%100>=lerpf(85.,48.,smoothstep(2.,18.,dist121x)):but121x+=miss_offset(g,but121x,1.1)
							var avant121x:int=shots.size()
							spawn_bolt(g,but121x,null,0,false)
							if shots.size()>avant121x and pression121k and not pression121k.fiche.is_empty() and g in pression121k.groupe and pression121k.actif:
								pression121k.fiche.tirs+=1
								shots.back().suivi121x=pression121k.numero
						else:g.fire_at=age+.16
						continue''')
        name='alina120'  if root else 'alina107'
        a='if shot.has("pression121k"):'
        patch(p,a,'var pv121x:float='+name+'.vie if is_instance_valid('+name+') and '+name+'.has_method("intercepter107") else 0.\n		'+a)
        a=f'and {name}.intercepter107(shot.source,a,b):'
        patch(p,a,a+'''
			if pression121k and shot.get("suivi121x",-1)==pression121k.numero and not pression121k.fiche.is_empty():
				if '''+name+'''.vie<pv121x:pression121k.fiche.impacts+=1
				else:pression121k.fiche.parades+=1''')
        for k in ('Unit','HallGuard'):
            p=root+'play/'+k+'.gd'
            a='if target==null: return\n	var aim:Vector3=target.position+Vector3.UP*1.25'
            patch(p,a,'''var alina121x=op.game.get_node_or_null("CorpsChronos70") if not allied else null
	if is_instance_valid(alina121x) and alina121x.has_method("intercepter107") and alina121x.vie>0. and not alina121x.rendu and not alina121x.suspendue and not op.game.duo.actif:
		var d121x:float=global_position.distance_to(alina121x.global_position)
		if d121x<38. and (d121x<best or (index+int(op.elapsed))%3==0) and not op.blocked(centre(),alina121x.global_position+Vector3.UP*1.25):
			best=d121x
			target=alina121x
	'''+a)
            if k=='Unit':
                a='if title=="IO":\n		if best<=3.35:'
                patch(p,a,'''if title=="IO" and target==alina121x:
		if best<=3.35:op.game.io.start_swing()
		else:
			op.game.actions.techniques.lightning(op.game.actions,centre(),aim)
			delay=1.8
		target.intercepter107(self,centre(),aim,7. if best<=3.35 else 4.5)
		return
	'''+a)
            a='if target==op.game.walker: op.incoming(self)'
            patch(p,a,'if target==alina121x:target.intercepter107(self,centre(),aim,1.25)\n		el'+a)
    p='taba/Marine.gd'
    a='if target: alerted=true'
    patch(p,a,"""if not allied:
		var c121x=op.game.get_node_or_null("CorpsChronos70")
		if is_instance_valid(c121x) and c121x.has_method("intercepter107") and c121x.vie>0. and not c121x.rendu and not c121x.suspendue and position.distance_to(c121x.position)<best and not op.blocked(centre(),c121x.position+Vector3.UP):
			target=c121x
	"""+a)
    a='if not target: return\n	var aim:Vector3=target.position+Vector3.UP*1.25'
    patch(p,a,'if not is_instance_valid(target):return\n	if target.has_method("intercepter107") and (allied or target.vie<=0. or target.rendu or target.suspendue):target=null;return\n	'+a)
    a='if target==op.game.walker: op.incoming(self)'
    patch(p,a,'if target.has_method("intercepter107"):target.intercepter107(self,centre(),aim,1.25)\n		el'+a)
    p='play/Duel121L.gd' 
    a='var renvoi121t:=false'
    patch(p,a,a+'''
var orbe121x:MeshInstance3D
var projections121x:=0
func protection121x():
	bouclier121s=1.5
	boss.set_meta("absorption121s",true)
	if not is_instance_valid(orbe121x):
		orbe121x=MeshInstance3D.new()
		var sphere:=SphereMesh.new()
		sphere.radius=1.55
		sphere.height=3.1
		var m:=StandardMaterial3D.new()
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=Color(.19,.62,1.,.19)
		sphere.material=m
		orbe121x.mesh=sphere
		boss.add_child(orbe121x)
		orbe121x.position.y=1.1
	orbe121x.show()

func projection121x(u,dir:Vector3):
	var but=null
	var court:=10.
	for autre in cibles():
		if autre==u or autre==jeu.walker or autre==alina() or not autre.has_method("take_damage"):continue
		var distance:float=u.centre().distance_to(autre.centre())
		if distance<1. or distance>=court or op.blocked(u.centre(),autre.centre()):continue
		court=distance
		but=autre
	if but:
		dir=(but.centre()-u.centre()).normalized()
		projections121x+=1
	u.launch(dir*13.+Vector3.UP*1.5,Vector3(2.,1.,.4),boss.index,"Projection")

''')
    a='u.launch(Vector3.DOWN*14. if prise.bas else prise.dir*11.+Vector3.UP*3.,Vector3(2.,1.,.4),boss.index,"Projection")'
    patch(p,a,'projection121x(u,prise.dir)')
    patch(p,'boss.defense121v(dt)','boss.defense121v(dt)\n	if is_instance_valid(orbe121x):orbe121x.visible=bouclier121s>dt')
    patch(p,'renvoi121t=true','renvoi121t=true\n		protection121x()')
    patch(p,'pouvoir121s="360°"\n				impact121s(liste)','''pouvoir121s="360°"
				for victime in liste:
					if victime==jeu.walker or victime==alina() or not victime.has_method("begin_lift") or victime.global_position.distance_to(boss.global_position)>6.:continue
					var haut:Vector3=victime.global_position+Vector3.UP*1.7
					if op.blocked(boss.centre(),victime.centre()) or op.blocked(victime.centre(),haut):continue
					victime.begin_lift()
					if victime.suspended:
						prises121t.append({"u":victime,"point":haut,"dir":axe,"t":.48,"bas":false})
						liste=liste.duplicate()
						liste.erase(victime)
						for receveur in liste:
							if receveur==jeu.walker or receveur==alina() or not receveur.has_method("take_damage"):continue
							if victime.centre().distance_to(receveur.centre())<10. and not op.blocked(victime.centre(),receveur.centre()):
								liste=liste.duplicate()
								liste.erase(receveur)
								break
						break
				impact121s(liste)''')
    a='boss.position+=boss.repousse121l*dt'
    patch(p,a,'''if preparation<=0. and suite<=0. and (not cible or distance<=1.5):
		var mobile121x:Vector3=axe.rotated(Vector3.UP,PI*.5) if cible else (jeu.walker.global_position-boss.global_position).slide(Vector3.UP).normalized()
		for angle121x in [0.,PI*.5,-PI*.5,PI]:
			var pas121x:Vector3=mobile121x.rotated(Vector3.UP,angle121x)*minf(.4,dt*3.)
			var vers121x:Vector3=boss.position+pas121x
			if not op.zone121k(vers121x) or (decalage!=Vector3.ZERO and vers121x.z<38. and absf(vers121x.x)>2.45):continue
			if op.blocked(boss.centre(),boss.centre()+pas121x.normalized()*.65):continue
			boss.position=vers121x
			break
	'''+a)
    a="if not op.blocked(boss.centre(),boss.centre()+pas):boss.position+=pas"
    patch(p,a,"""for angle_x in [0.,.78,-.78,1.52,-1.52]:
				var essai_x:Vector3=pas.rotated(Vector3.UP,angle_x)
				var arrivee_x:Vector3=boss.position+essai_x
				if not op.zone121k(arrivee_x):continue
				if decalage!=Vector3.ZERO and arrivee_x.z<38. and absf(arrivee_x.x)>2.45:continue
				if not op.blocked(boss.centre(),boss.centre()+essai_x.normalized()*maxf(.42,essai_x.length())):
					boss.position=arrivee_x
					break""")
    p='play/Adversaire121L.gd'
    patch(p,'var entree121l:=true','var entree121l:=true\nvar tireurs121v:={}\nvar reserve121v:=42.\nvar pression121v:=0.\nvar riposte121v:=0.\nfunc defense121v(dt:float):\n\treserve121v=minf(42.,reserve121v+dt*24.)\n\tpression121v=maxf(0.,pression121v-dt)\n\triposte121v=maxf(0.,riposte121v-dt)')
    patch(p,'var avant:=health','if get_meta("absorption121s",false) and "sabre" not in cause.to_lower():amount*=.35\n\tif source_id>=0:\n\t\tvar direct:=minf(reserve121v,amount)\n\t\treserve121v-=direct\n\t\tif amount>direct:\n\t\t\tpression121v=.85\n\t\t\tamount=direct+(amount-direct)*.035\n\tvar avant:=health')
    for p in ['play/Adversaire121L.gd','origine119/play/Adversaire121L.gd']:
        a='if parade121l and ("tir" in cause.to_lower()'
        patch(p,a,'if source_id>=0 and ("tir" in cause.to_lower() or "blaster" in cause.to_lower() or "pistolet" in cause.to_lower()):tireurs121v[source_id]=true\n	'+a)
    return entries
