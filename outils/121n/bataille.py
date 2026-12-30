from pathlib import Path

HERE = Path(__file__).parent

def bataille():
    entries=[]
    def patch(path, before, after):
        entries.append(dict(path=path, op="anchor", anchor=before, replacement=after))
    origin="origine119/"
    for prefix in ("",origin):
        app=prefix+"Appui188.gd" if prefix else "play/Appui188.gd"
        hud=prefix+"play/Controls.gd"
        op=prefix+"play/Operation.gd"
        a='if not flux:\n\t\t\textraction=load("res://models/NavetteV188.glb").instantiate()'
        patch(op,a,a.replace("not flux","not flux and not temple121k()"))
        a='op.soutien188.vise.x-=d.x*.004\n\t\t\top.soutien188.vise.y=clampf(op.soutien188.vise.y-d.y*.004,-1.3,1.)'
        patch(hud,a,'''var sensibilite121n:=lerpf(.0016,.004,clampf(d.length()/24.,0.,1.))
			op.soutien188.vise.x-=d.x*sensibilite121n
			op.soutien188.vise.y=clampf(op.soutien188.vise.y-d.y*sensibilite121n,-1.3,1.)''')
        a='func frappe(op,source:Vector3,axe:Vector3,force:float):'
        pool='groupe(op)' if prefix else '(op.game.guards+op.units if op.temple_v9 else groupe(op))'
        reach='125.' if prefix else '270.'
        patch(app,a,(HERE/'visee.gdpart').read_text().replace('POOL',pool).replace('PORTEE',reach)+a+'''
	if pilote and axe!=Vector3.ZERO:
		var cible_n=viser121n(op,source,axe)
		if cible_n:
			op.trace(source,cible_n.centre(),Color.CYAN)
			op.spark(cible_n.centre())
			cible_n.take_damage(force,-1,"Canonnière")
		else:op.trace(source,source+axe*100.,Color.CYAN)
		return''')
        a='delai-=dt\n\tif tir and delai<=0.' if prefix else 'delai-=dt\n\tif demande107:'
        patch(app,a,'actualiser121n(op,dt)\n\t'+a)
        if prefix:
            a='draw_arc(Vector2(w,h)*.5,12.,0.,TAU,32,Color.CYAN,2.)'
            patch(hud,a,a+'\n\t\t\top.soutien188.marque121n(self,size)')
        else:
            a='h.draw_arc(Vector2(w,y)*.5,12.,0.,TAU,32,Color.CYAN,2.)'
            patch(app,a,a+'\n\t\tmarque121n(h,Vector2(w,y))')
    a='func pro_damage(amount: float):'
    patch(origin+'Parvis.gd',a,a+'\n\tif manual and manual.get("soutien188") and manual.soutien188.pilote:return')
    a='func take_damage(amount: float, source_id: int=-3,cause:String="Autre") -> void:'
    patch(origin+'characters/Clone.gd',a,a+'\n\tif allied and get_meta("bouclier188",false):return')
    a='func modele(op)->Node3D:'
    patch(app,a,(HERE/'bonus.gdpart').read_text()+a)
    a='soutien188.temps+=dt'
    patch(op,a,a+'\n\tif temple121k():soutien188.bonus121n(self,dt)\n\tif entered and temple121k():passage121n(dt)')
    a='button("Bord","Canonnière",w*.5-95,111,190,54)'
    patch(hud,a,a+'''
	if op.temple121k() and not op.frozen and not op.finished and not menu and not stats_open and not combos_open:
		var aide=op.soutien188
		button("Bonus121n","Bonus %d/6"%(6-aide.utilises.size()),w*.5-270,111,166,54,aide.panneau)
		if aide.panneau:
			for i in 6:
				button("Aide121n"+str(i),("✓ " if aide.utilises.has(i) else "")+aide.NOMS[i],w*.5-265+(i%2)*270,178+floori(i/2.)*68,260,62,not aide.utilises.has(i))
			return''')
    a='func tap(id:String):'
    patch(hud,a,a+'''
	if id=="Bonus121n" or id.begins_with("Aide121n"):
		if op.finished or op.frozen or op.soutien188.pilote:return
		if id=="Bonus121n":op.soutien188.panneau=not op.soutien188.panneau
		elif op.soutien188.panneau:op.soutien188.choisir121n(op,int(id.right(1)))
		queue_redraw()
		return''')
    a='func press(id:int,at:Vector2):'
    patch(hud,a,a+'''
	if op.soutien188.panneau and not op.frozen and not op.finished and buttons.has("Bonus121n"):
		for key in buttons:
			if buttons[key].has_point(at):tap(key);return
		op.soutien188.panneau=false
		return''')
    a='func frame(dt:float):'
    patch(op,a,(HERE/'porte.gdpart').read_text()+a)
    a='if p.z<28. and not entered:'
    patch(op,a,'''if p.z<28. and not entered and temple121k() and not soutien188.pilote:
			entered=true
			passage121n(0.)
			say("Hall • les survivants rejoignent le groupe")
		elif p.z<28. and not entered and not temple121k():''')
    a='if not called(u) and order<2:\n\t\tvar best:=32.*32.'
    patch(op,a,'''if u.has_meta("escorte121n") and order<2 and not called(u) and u.position.distance_to(p)>8.:
		var place_n:=int(u.get_meta("escorte121n"))
		auto_goal=p+Vector3((place_n%5-2)*1.5,0,2.+floori(place_n/5.)%4*1.6)
	elif not called(u) and order<2:
		var best:=32.*32.''')
    return entries
