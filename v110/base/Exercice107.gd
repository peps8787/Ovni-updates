extends RefCounted
# Fragments des sources livrées, indexés à la construction. Le rapport est du
# texte. Jamais de load, eval ou exécution d'un fragment ou d'une leçon.
const DOSSIER="user://exercices_alina/"
const COURS={
 "perception": [
  [
   "ovni/Autonomie107.gd • analyser • L205–237",
   "func analyser(centre:Vector3,dt:float)->Vector2i:\n\tvar nombre:=Vector2i.ZERO\n\tvar meilleur:=INF\n\tvar cible=null\n\tfor groupe in [jeu.guards,jeu.manual.units]:\n\t\tfor u in groupe:\n\t\t\tif not is_instance_valid(u) or u.global_position.distance_squared_to(centre)>225. or not disponible(u):continue\n\t\t\tif u.allied:\n\t\t\t\tnombre.x+=1\n\t\t\t\tcontinue\n\t\t\tif not hostile(u):continue\n\t\t\tvar d:float=u.global_position.distance_to(centre)\n\t\t\tvar moi:float=u.global_position.distance_to(global_position)\n\t\t\tif moi>19. or (autonomie==\"Défendre\" and d>6.):continue\n\t\t\tnombre.y+=1\n\t\t\tvar note:=d+.35*moi-(.75 if u==menace else 0.)\n\t\t\tif note<meilleur and degage(u):\n\t\t\t\tmeilleur=note\n\t\t\t\tcible=u\n\tif cible!=menace:ranger()\n\tmenace=cible\n\testimation=Vector3.ZERO\n\tif cible:\n\t\tif menace_id==cible.get_instance_id():\n\t\t\testimation=plat((cible.global_position-derniere_cible)/maxf(.05,dt)).limit_length(5.)*avance\n\t\tmenace_id=cible.get_instance_id()\n\t\tderniere_cible=cible.global_position\n\t\ttrace.observe_enemy(derniere_cible)\n\t\tif meilleur<7. and alerte<=0.:\n\t\t\tjeu.actions.hint(\"Alina • Menace proche, %.0f m\"%centre.distance_to(derniere_cible))\n\t\t\talerte=6.\n\telse:menace_id=0\n\treturn nombre"
  ],
  [
   "ovni/Autonomie107.gd • hostile • L193–194",
   "func hostile(u)->bool:\n\treturn disponible(u) and not u.allied and not u.story_survival() and u!=jeu.actions.held and u!=jeu.actions.pull_target and u!=jeu.io.pull_target"
  ],
  [
   "ovni/Corps70.gd • regard • L82–94",
   "func regard():\n\tvar source:=global_position+Vector3.UP*1.45\n\tvar point:Vector3=jeu.walker.global_position+Vector3.UP*1.42\n\tvar ecart:=point-source\n\tdistance=ecart.length()\n\tyeux=false\n\tif distance>36. or distance<.01:return\n\tif distance>2. and Vector3(sin(cap),0,cos(cap)).dot(ecart.normalized())<.12:return\n\tvar ray:=PhysicsRayQueryParameters3D.create(source,point,4)\n\tyeux=get_world_3d().direct_space_state.intersect_ray(ray).is_empty()\n\tif yeux:\n\t\tderniere=jeu.walker.global_position\n\t\tmemoire=5.0"
  ],
  [
   "characters/BattleSense.gd • jedi_danger • L109–110",
   "func jedi_danger(hp:float,recent:float,foes_near:int,allies_near:int)->bool:\n\treturn hp<=40. or (hp<70. and foes_near>=3 and recent>=11. and foes_near>allies_near+1)"
  ],
  [
   "ovni/Chronos60.gd • cadence • L12–31",
   "func cadence(amis:float, autres:float, base:float, faible:bool)->float:\n\tif not is_finite(amis+autres) or minf(amis,autres)<0.0:\n\t\treset()\n\t\treturn base\n\tvar ratio := amis / maxf(amis+autres,0.001)\n\tvar variation := absf(ratio-precedent) if precedent>=0 else 0.0\n\tprecedent = ratio\n\tzone = 0\n\tvar delai := base\n\tif minf(amis,autres)<=0.0:\n\t\tzone = 1\n\t\tdelai += .08\n\telif variation>=.09:\n\t\tzone = 3\n\t\tif not faible: delai -= .04\n\telif absf(ratio-.5)>.22:\n\t\tzone = 2\n\t\tdelai += .05\n\tintervalle = roundi(1000.*delai)\n\treturn delai"
  ],
  [
   "characters/zt/01_decide_personnalite.gd • decide • L3–32",
   "static func decide(allies: float, enemies: float,\n        morale: float, danger: float,\n        personality: String) -> String:\n\n    var ratio := allies / maxf(enemies, 1.0)\n    var aggression := 0.0\n\n    match personality:\n        \"arrogant\":\n            aggression = 0.30\n        \"stratege\":\n            aggression = 0.0\n        \"lache\":\n            aggression = -0.30\n\n    var score := (\n        ratio * 0.45\n        + morale * 0.35\n        - danger * 0.40\n        + aggression\n    )\n\n    if score > 0.75:\n        return \"ATTACK\"\n    if score > 0.45:\n        return \"HOLD\"\n    if score > 0.20:\n        return \"REGROUP\"\n\n    return \"RETREAT\""
  ],
  [
   "ovni/Competences107.gd • elire • L74–87",
   "func elire(offres:Dictionary)->String:\n\tvar best:=-INF\n\tvar retenue:=\"\"\n\tfor k in offres:\n\t\tif not Catalogue.has(k):continue\n\t\tvar note:=float(Catalogue[k][4])+float(offres[k])+confiance(k)*4.+float(liens.get(k,0))\n\t\tnote+=.4*float(contextes.get(zone+\"/\"+k,0))\n\t\tif k==\"garde\":note+=2.*confiance(\"IO\")+2.*confiance(\"parade\")\n\t\tif k==\"assaut\":note+=2.*confiance(\"frappe\")\n\t\tif k==\"repli\":note+=2.*confiance(\"PRO\")\n\t\tif note>best:\n\t\t\tbest=note\n\t\t\tretenue=k\n\treturn retenue"
  ]
 ],
 "halte": [
  [
   "ovni/Autonomie107.gd • demander • L137–159",
   "func demander(mode:String,temporaire:=false):\n\tif rendu or (temporaire and (autonomie!=\"Libre\" or pacifique or epargne)):return\n\tif mode not in [\"Libre\",\"Suivre\",\"Attendre\",\"Observer\",\"Saluer\",\"Protéger\",\"Défendre\",\"Rex\",\"Menaces\",\"Base\",\"Patrouille\",\"Point\"]:return\n\tranger()\n\tmenace=null\n\ttrace.forget()\n\tessais.clear()\n\tlatere=Vector3.ZERO\n\tdetour=0.\n\tblocage=0.\n\tdirection=Vector3.ZERO\n\tvelocity=Vector3.ZERO\n\tdecision=0.\n\tgeste=0.\n\tif mode==\"Saluer\":\n\t\tgeste=4.8\n\t\treturn\n\tautonomie=mode\n\tintention_fin=9. if temporaire else 0.\n\tposte=base107 if mode==\"Base\" else global_position\n\tboucle=0\n\tpause=0.\n\tobjectif=poste"
  ]
 ],
 "trajet": [
  [
   "ovni/Autonomie107.gd • chemin • L402–426",
   "func chemin(but:Vector3,dt:float)->Vector3:\n\tvar ici:=global_position\n\tif ici.z>79. and but.z<=79. and absf(ici.x)>14.:but=Vector3(signf(ici.x)*11.,ici.y,81.)\n\tif ici.z>=38. and but.z<38. and absf(ici.x)>3.4:but=Vector3(0,ici.y,40.)\n\telif ici.z<=28. and but.z>28. and absf(ici.x)>3.4:but=Vector3(0,ici.y,26.)\n\telif ici.z>=28. and ici.z<=38.:but=Vector3(0,ici.y,27. if but.z<28. else 39.) if (but.z<28. or but.z>38.) else but\n\tvar v:=plat(but-ici)\n\tvar course:=v.normalized()*minf(2.15,v.length())\n\tvar contact:=KinematicCollision3D.new()\n\tif blocage>.48 or detour>7.:\n\t\tcote=-cote\n\t\tlatere=Vector3.ZERO\n\t\tblocage=0.\n\t\tdetour=0.\n\tif test_move(global_transform,course+Vector3.UP*(sol(ici+course)-dernier_sol),contact):\n\t\tvar n:=plat(contact.get_normal()).normalized()\n\t\tif latere.is_zero_approx() or absf(latere.dot(n))>.8:\n\t\t\tlatere=n.cross(Vector3.UP)\n\t\t\tif latere.dot(v)<-.05 or (absf(latere.dot(v))<=.05 and cote<0.):latere=-latere\n\t\tdetour+=dt\n\t\tif autorise(ici+latere*1.12):return voie(latere)\n\telse:\n\t\tlatere=Vector3.ZERO\n\t\tdetour=0.\n\treturn voie(v)"
  ],
  [
   "ovni/Corps70.gd • voie • L113–124",
   "func voie(v:Vector3)->Vector3:\n\tif v.length_squared()<.01:return Vector3.ZERO\n\tvar t:=global_transform\n\tfor angle in [0.,.52,-.52,1.04,-1.04,1.55,-1.55]:\n\t\tvar d:=v.normalized().rotated(Vector3.UP,float(angle)*cote)\n\t\tvar dest:=global_position+d*1.12\n\t\tif not sur_carte(dest):continue\n\t\tif dest.z<39. and jeu.manual.flux and not jeu.manual.flux.ia_active and position.z>=39.:continue\n\t\tvar marche:=sol(dest)-dernier_sol\n\t\tif not is_finite(marche) or absf(marche)>.76:continue\n\t\tif not test_move(t,d*1.12+Vector3.UP*marche):return d\n\treturn Vector3.ZERO"
  ],
  [
   "engine/PlayerV2.gd • ground_at • L44–48",
   "func ground_at(game,p:Vector3,previous:float)->float:\n\tif game.manual:\n\t\tif game.manual.beach: return game.manual.field.height(p.z)\n\t\tif game.manual.bis and p.z<28.: return game.manual.gallery.floor_y(p,previous)\n\treturn Relief.height_at(p.z)"
  ]
 ],
 "detour": [
  [
   "ovni/Autonomie107.gd • chemin • L402–426",
   "func chemin(but:Vector3,dt:float)->Vector3:\n\tvar ici:=global_position\n\tif ici.z>79. and but.z<=79. and absf(ici.x)>14.:but=Vector3(signf(ici.x)*11.,ici.y,81.)\n\tif ici.z>=38. and but.z<38. and absf(ici.x)>3.4:but=Vector3(0,ici.y,40.)\n\telif ici.z<=28. and but.z>28. and absf(ici.x)>3.4:but=Vector3(0,ici.y,26.)\n\telif ici.z>=28. and ici.z<=38.:but=Vector3(0,ici.y,27. if but.z<28. else 39.) if (but.z<28. or but.z>38.) else but\n\tvar v:=plat(but-ici)\n\tvar course:=v.normalized()*minf(2.15,v.length())\n\tvar contact:=KinematicCollision3D.new()\n\tif blocage>.48 or detour>7.:\n\t\tcote=-cote\n\t\tlatere=Vector3.ZERO\n\t\tblocage=0.\n\t\tdetour=0.\n\tif test_move(global_transform,course+Vector3.UP*(sol(ici+course)-dernier_sol),contact):\n\t\tvar n:=plat(contact.get_normal()).normalized()\n\t\tif latere.is_zero_approx() or absf(latere.dot(n))>.8:\n\t\t\tlatere=n.cross(Vector3.UP)\n\t\t\tif latere.dot(v)<-.05 or (absf(latere.dot(v))<=.05 and cote<0.):latere=-latere\n\t\tdetour+=dt\n\t\tif autorise(ici+latere*1.12):return voie(latere)\n\telse:\n\t\tlatere=Vector3.ZERO\n\t\tdetour=0.\n\treturn voie(v)"
  ],
  [
   "ovni/Corps70.gd • voie • L113–124",
   "func voie(v:Vector3)->Vector3:\n\tif v.length_squared()<.01:return Vector3.ZERO\n\tvar t:=global_transform\n\tfor angle in [0.,.52,-.52,1.04,-1.04,1.55,-1.55]:\n\t\tvar d:=v.normalized().rotated(Vector3.UP,float(angle)*cote)\n\t\tvar dest:=global_position+d*1.12\n\t\tif not sur_carte(dest):continue\n\t\tif dest.z<39. and jeu.manual.flux and not jeu.manual.flux.ia_active and position.z>=39.:continue\n\t\tvar marche:=sol(dest)-dernier_sol\n\t\tif not is_finite(marche) or absf(marche)>.76:continue\n\t\tif not test_move(t,d*1.12+Vector3.UP*marche):return d\n\treturn Vector3.ZERO"
  ]
 ],
 "garde": [
  [
   "ovni/Autonomie107.gd • orienter_vers • L394–397",
   "func orienter_vers(point:Vector3,temps:float):\n\tvar vers:=plat(point-global_position)\n\tif not vers.is_zero_approx():cap=lerp_angle(cap,atan2(vers.x,vers.z),minf(.86,temps*5.))\n\tyeux=false"
  ],
  [
   "ovni/Autonomie107.gd • parer • L481–495",
   "func parer(dt:float,segment:Array):\n\tvar tirs:Array=jeu.actions.shots\n\tfor i in range(tirs.size()-1,maxi(-1,tirs.size()-13),-1):\n\t\tvar tir=tirs[i]\n\t\tif tir.returned or not is_instance_valid(tir.node) or not hostile(tir.source) or tir.left<=0.:continue\n\t\tvar a:Vector3=tir.node.global_position\n\t\tif global_position.distance_squared_to(a)>16.:continue\n\t\tvar b:Vector3=a+tir.direction*minf(tir.left,38.*dt)\n\t\tvar points:=Geometry3D.get_closest_points_between_segments(a,b,segment[0],segment[1])\n\t\tif points[0].distance_to(points[1])>.37 or jeu.manual.blocked(segment[0],a):continue\n\t\tjeu.obo.release_object(\"tir\",tir.node)\n\t\ttirs.remove_at(i)\n\t\tenergie-=4.\n\t\tsavoir.resultat(\"parade\",true)\n\t\treturn"
  ]
 ],
 "parade": [
  [
   "ovni/Autonomie107.gd • parer • L481–495",
   "func parer(dt:float,segment:Array):\n\tvar tirs:Array=jeu.actions.shots\n\tfor i in range(tirs.size()-1,maxi(-1,tirs.size()-13),-1):\n\t\tvar tir=tirs[i]\n\t\tif tir.returned or not is_instance_valid(tir.node) or not hostile(tir.source) or tir.left<=0.:continue\n\t\tvar a:Vector3=tir.node.global_position\n\t\tif global_position.distance_squared_to(a)>16.:continue\n\t\tvar b:Vector3=a+tir.direction*minf(tir.left,38.*dt)\n\t\tvar points:=Geometry3D.get_closest_points_between_segments(a,b,segment[0],segment[1])\n\t\tif points[0].distance_to(points[1])>.37 or jeu.manual.blocked(segment[0],a):continue\n\t\tjeu.obo.release_object(\"tir\",tir.node)\n\t\ttirs.remove_at(i)\n\t\tenergie-=4.\n\t\tsavoir.resultat(\"parade\",true)\n\t\treturn"
  ],
  [
   "powers/Sabre.gd • world_blade • L153–154",
   "func world_blade(t:float)->Array:\n\treturn [to_global(base(t)),to_global(tip(t))]"
  ]
 ],
 "rex": [
  [
   "Parvis.gd • jedi_support_goal • L542–569",
   "func jedi_support_goal(at:Vector3,desired:Vector3)->Vector3:\n\tvar ai=actions.command_ai\n\tvar rex=get_rex()\n\tif not ai.active(rex) or not rex.allied: return desired\n\tvar commander=ai.allies.rex\n\tvar destination:Vector3=ai.destination(rex)\n\tvar support:Vector3=destination\n\tif commander.defensive or commander.order in [\"back\",\"cover\"]:\n\t\t# Reste devant/proche de Rex pour couvrir son repli, sans partir seul.\n\t\tsupport=rex.position+Vector3(0,0,-6.)\n\t\tif desired.z<support.z-4.:\n\t\t\tdesired.z=support.z-4.\n\t\tvar offset:Vector3=desired-support\n\t\toffset.y=0.\n\t\treturn ai.constrain(support+offset.limit_length(11.))\n\tif commander.order in [\"advance\",\"flank\",\"spread\"]:\n\t\t# Accompagne la progression, garde sa liberté au contact.\n\t\tvar forward:Vector3=destination-rex.position\n\t\tforward.y=0.\n\t\tif forward.length()<.1: forward=Vector3.FORWARD\n\t\tsupport=rex.position+forward.normalized()*7.\n\t\tif commander.order==\"flank\":\n\t\t\tvar side:float=1. if at.x>=rex.position.x else -1.\n\t\t\tsupport+=Vector3.RIGHT*side*5.\n\t\tvar offset:Vector3=desired-support\n\t\toffset.y=0.\n\t\treturn ai.constrain(support+offset.limit_length(19.))\n\treturn desired"
  ],
  [
   "ovni/Autonomie107.gd • temoins • L241–257",
   "func temoins(rex):\n\tvar suite:={}\n\tif rex:\n\t\tvar commande=jeu.actions.command_ai.allies.rex\n\t\tvar but:Vector3=jeu.actions.command_ai.destination(rex)\n\t\tvar ecart:float=rex.global_position.distance_to(but)\n\t\tif vu.has(\"Rex\") and vu.Rex.id==rex.get_instance_id() and vu.Rex.ordre==commande.order and vu.Rex.but.distance_to(but)<.5:\n\t\t\tif absf(ecart-vu.Rex.d)>.35:savoir.resultat(\"Rex\",ecart<vu.Rex.d)\n\t\tsuite.Rex={\"id\":rex.get_instance_id(),\"ordre\":commande.order,\"but\":but,\"d\":ecart}\n\tfor nom in [\"IO\",\"PRO\"]:\n\t\tvar actif:bool=jeu.io.enabled if nom==\"IO\" else jeu.pro_mode\n\t\tif not actif:continue\n\t\tvar hp:float=jeu.io.hp if nom==\"IO\" else jeu.pro_hp\n\t\tvar recul:bool=jeu.io.retreating if nom==\"IO\" else jeu.pro_retreat\n\t\tif vu.has(nom) and vu[nom].recul and hp!=vu[nom].hp:savoir.resultat(nom,hp>vu[nom].hp)\n\t\tsuite[nom]={\"hp\":hp,\"recul\":recul}\n\tvu=suite"
  ]
 ],
 "repli": [
  [
   "characters/BattleSense.gd • jedi_danger • L109–110",
   "func jedi_danger(hp:float,recent:float,foes_near:int,allies_near:int)->bool:\n\treturn hp<=40. or (hp<70. and foes_near>=3 and recent>=11. and foes_near>allies_near+1)"
  ],
  [
   "ovni/Autonomie107.gd • chemin • L402–426",
   "func chemin(but:Vector3,dt:float)->Vector3:\n\tvar ici:=global_position\n\tif ici.z>79. and but.z<=79. and absf(ici.x)>14.:but=Vector3(signf(ici.x)*11.,ici.y,81.)\n\tif ici.z>=38. and but.z<38. and absf(ici.x)>3.4:but=Vector3(0,ici.y,40.)\n\telif ici.z<=28. and but.z>28. and absf(ici.x)>3.4:but=Vector3(0,ici.y,26.)\n\telif ici.z>=28. and ici.z<=38.:but=Vector3(0,ici.y,27. if but.z<28. else 39.) if (but.z<28. or but.z>38.) else but\n\tvar v:=plat(but-ici)\n\tvar course:=v.normalized()*minf(2.15,v.length())\n\tvar contact:=KinematicCollision3D.new()\n\tif blocage>.48 or detour>7.:\n\t\tcote=-cote\n\t\tlatere=Vector3.ZERO\n\t\tblocage=0.\n\t\tdetour=0.\n\tif test_move(global_transform,course+Vector3.UP*(sol(ici+course)-dernier_sol),contact):\n\t\tvar n:=plat(contact.get_normal()).normalized()\n\t\tif latere.is_zero_approx() or absf(latere.dot(n))>.8:\n\t\t\tlatere=n.cross(Vector3.UP)\n\t\t\tif latere.dot(v)<-.05 or (absf(latere.dot(v))<=.05 and cote<0.):latere=-latere\n\t\tdetour+=dt\n\t\tif autorise(ici+latere*1.12):return voie(latere)\n\telse:\n\t\tlatere=Vector3.ZERO\n\t\tdetour=0.\n\treturn voie(v)"
  ]
 ],
 "veille": [
  [
   "characters/zt/03_memoire_ennemi.gd • remembers_enemy • L16–17",
   "func remembers_enemy() -> bool:\n    return confidence > 0.0"
  ],
  [
   "characters/zt/03_memoire_ennemi.gd • observe_enemy • L7–9",
   "func observe_enemy(position: Vector3) -> void:\n    last_enemy_position = position\n    confidence = 1.0"
  ],
  [
   "characters/zt/03_memoire_ennemi.gd • update • L11–14",
   "func update(delta: float) -> void:\n    confidence = maxf(\n        0.0, confidence - delta / memory_duration\n    )"
  ]
 ],
 "assaut": [
  [
   "ovni/Autonomie107.gd • choisir • L259–392",
   "func choisir():\n\tchoix+=1\n\tregard()\n\tvar temps:=tempo\n\ttempo=0.\n\tvar joueur:Vector3=jeu.walker.global_position\n\tvar rex=jeu.get_rex() if cycle<=0. or autonomie==\"Rex\" else null\n\tif not disponible(rex) or not rex.allied:rex=null\n\tif cycle<=0.:\n\t\tcycle=1.\n\t\ttemoins(rex)\n\tvar centre:=joueur\n\tif autonomie==\"Défendre\":centre=poste\n\tif autonomie==\"Rex\" and rex:centre=rex.global_position\n\tsavoir.zone=\"parvis\" if position.z>79. else \"marches\" if position.z>38. else \"hall\"\n\tcahier.noter(\"perception\",savoir.zone)\n\tif savoir.liens.has(\"anticipation\") and menace:cahier.noter(\"anticipation\",savoir.zone)\n\tif appui and permis() and not jeu.duo.actif and (autonomie!=\"Rex\" or rex):appui.soutien107(jeu.manual,self)\n\tvar nombre:=Vector2i.ZERO\n\tif permis() and (autonomie!=\"Rex\" or rex):\n\t\tnombre=analyser(centre,temps)\n\telse:\n\t\tmenace=null\n\t\ttrace.forget()\n\tdecision=clampf(rythme.cadence(nombre.x,nombre.y,.145,Engine.get_frames_per_second()<28),.125,.23)\n\tdanger=jeu.actions.command_ai.sense.jedi_danger(minf(vie,jeu.pro_hp),maxf(degats_recents,jeu.pro_recent_damage),nombre.y,nombre.x)\n\ttactique=Profil.decide(nombre.x+1,nombre.y,energie/100.,1. if danger else .15,\"stratege\")\n\tif energie<(24. if epargne else 13.):epuisee=true\n\tif energie>=45.:epuisee=false\n\tvar offres:={\"trajet\":0}\n\tif geste>0. or autonomie in [\"Attendre\",\"Observer\"] or (autonomie==\"Rex\" and not rex):\n\t\toffres={\"halte\":0}\n\telif vie<=22. and menace and autonomie!=\"Défendre\":\n\t\toffres={\"repli\":0}\n\telif epuisee:\n\t\toffres={\"repli\":0} if menace and global_position.distance_to(menace.global_position)<4. else {\"repos\":0}\n\telif menace:\n\t\tvar proche:bool=menace.global_position.distance_to(centre)<4.\n\t\toffres.garde=5 if (danger or autonomie==\"Protéger\") else 0\n\t\tif not epargne or proche or global_position.distance_to(menace.global_position)<2.:\n\t\t\toffres.assaut=(9 if autonomie==\"Menaces\" else 0)+(5 if tactique==\"ATTACK\" else 0)+(8 if proche else 0)\n\t\tif tactique==\"RETREAT\" and not proche and autonomie!=\"Défendre\":offres.repli=0\n\telif autonomie==\"Rex\":offres.rex=0\n\telif trace.remembers_enemy() and trace.confidence>.78:offres.veille=0\n\taction=savoir.elire(offres)\n\tcahier.noter(action,savoir.zone)\n\tzone_tir=false\n\tif menace and action in [\"assaut\",\"garde\"]:\n\t\tvar portee:=global_position.distance_to(menace.global_position)\n\t\tvar seuil:=4.6-.15*float(savoir.contextes.get(savoir.zone+\"/pistolet\",0))-.25*float(savoir.liens.get(\"pistolet\",0))\n\t\tzone_tir=preference==\"Pistolet\" or (preference==\"Auto\" and portee>seuil and not (action==\"garde\" and autonomie==\"Protéger\" and portee<7.))\n\tvar rayon:=.36\n\tvar but:=global_position\n\tintention=action\n\tmatch action:\n\t\t\"halte\":\n\t\t\tintention=\"Saluer\" if geste>0. else (\"Rex indisponible\" if autonomie==\"Rex\" else \"En attente\")\n\t\t\"repos\":intention=\"Reprendre des forces\"\n\t\t\"veille\":\n\t\t\tintention=\"Surveiller le dernier contact\"\n\t\t\torienter_vers(trace.last_enemy_position,temps)\n\t\t\"repli\":\n\t\t\tvar recul:=plat(global_position-menace.global_position).normalized()\n\t\t\tif recul.is_zero_approx():recul=Vector3.BACK\n\t\t\tbut=global_position+recul*3.+plat(centre-global_position).limit_length(1.3)\n\t\t\tintention=\"Repli\"\n\t\t\"assaut\",\"garde\":\n\t\t\tvar vers:Vector3=menace.global_position+estimation\n\t\t\tif action==\"garde\":\n\t\t\t\tbut=centre+plat(vers-centre).limit_length(1.55)\n\t\t\t\tintention=\"Interposition\"\n\t\t\t\trayon=.38\n\t\t\telse:\n\t\t\t\tbut=vers\n\t\t\t\trayon=1.18\n\t\t\t\tintention=\"Interception\"\n\t\t\tif autonomie==\"Défendre\":but=poste+plat(but-poste).limit_length(3.)\n\t\t\tif autonomie==\"Rex\":but=centre+plat(but-centre).limit_length(4.)\n\t\t\tif zone_tir and (action==\"assaut\" or plat(but-global_position).length()<=rayon):\n\t\t\t\tbut=global_position\n\t\t\t\tintention=\"Pistolet\"\n\t\t\telif not zone_tir and global_position.distance_to(menace.global_position)<=1.53:\n\t\t\t\tbut=global_position\n\t\t\t\tintention=\"Sabre\"\n\t\t\tif plat(but-global_position).length()<=rayon:orienter_vers(vers,temps)\n\t\t\"rex\":\n\t\t\tbut=centre+Vector3(1.65,0,1.3)\n\t\t\tif centre.z>=49. and global_position.z>=49.:\n\t\t\t\tbut=centre+(jeu.jedi_support_goal(global_position,but)-centre).limit_length(3.)\n\t\t\trayon=1.1\n\t\t\tintention=\"Escorte de Rex\"\n\t\t\"trajet\":\n\t\t\tmatch autonomie:\n\t\t\t\t\"Base\",\"Point\",\"Défendre\":\n\t\t\t\t\tbut=poste\n\t\t\t\t\tintention=\"Rejoindre le poste\"\n\t\t\t\t\"Patrouille\":\n\t\t\t\t\tvar delta109:Vector3=[Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT,Vector3.BACK][boucle]*3.\n\t\t\t\t\tbut=poste+delta109\n\t\t\t\t\tif not sur_carte(but) or plat(but-global_position).length()<.7 or detour>5.:\n\t\t\t\t\t\tboucle=(boucle+1)%4\n\t\t\t\t\t\tdetour=0.\n\t\t\t\t\tintention=\"Patrouille\"\n\t\t\t\t_:\n\t\t\t\t\tbut=joueur\n\t\t\t\t\trayon=2.15 if autonomie==\"Suivre\" else 1.8\n\t\t\t\t\tif autonomie==\"Libre\" and plat(joueur-global_position).length()<4.:\n\t\t\t\t\t\tbut=joueur+Vector3(1.65,0,-1.7)\n\t\t\t\t\t\trayon=.85\n\t\t\t\t\tintention=\"Te suivre\"\n\tif action not in [\"assaut\",\"garde\"]:ranger()\n\tif not essais.is_empty() and essais.t<=0.:\n\t\tvar gain:float=essais.d-plat(essais.p-global_position).length()\n\t\tsavoir.resultat(essais.k,gain>.15)\n\t\tessais.clear()\n\tobjectif=but\n\tvar longueur:=plat(but-global_position).length()\n\tif longueur<=rayon:\n\t\tlatere=Vector3.ZERO\n\t\tdirection=Vector3.ZERO\n\t\tdetour=0.\n\t\tblocage=0.\n\t\tif action==\"trajet\" and autonomie in [\"Base\",\"Point\",\"Défendre\"]:intention=\"Poste atteint\"\n\t\tif not essais.is_empty():\n\t\t\tif plat(essais.p-global_position).length()<rayon+.1:savoir.resultat(essais.k,true)\n\t\t\tessais.clear()\n\t\treturn\n\tif longueur>5. and not epargne and not epuisee:intention=\"Te rejoindre\"\n\telif intention==\"Te suivre\":intention=\"Accompagner\"\n\tdirection=chemin(but,temps)\n\t# Freiner en approchant du point, même quand les perceptions sont espacées.\n\tdirection*=minf(1.,(longueur-rayon*.75)/maxf(.1,decision*2.45))\n\tif essais.is_empty():\n\t\tessais={\"d\":longueur,\"p\":but,\"k\":\"detour\" if latere!=Vector3.ZERO else action,\"t\":.85}"
  ],
  [
   "ovni/Autonomie107.gd • chemin • L402–426",
   "func chemin(but:Vector3,dt:float)->Vector3:\n\tvar ici:=global_position\n\tif ici.z>79. and but.z<=79. and absf(ici.x)>14.:but=Vector3(signf(ici.x)*11.,ici.y,81.)\n\tif ici.z>=38. and but.z<38. and absf(ici.x)>3.4:but=Vector3(0,ici.y,40.)\n\telif ici.z<=28. and but.z>28. and absf(ici.x)>3.4:but=Vector3(0,ici.y,26.)\n\telif ici.z>=28. and ici.z<=38.:but=Vector3(0,ici.y,27. if but.z<28. else 39.) if (but.z<28. or but.z>38.) else but\n\tvar v:=plat(but-ici)\n\tvar course:=v.normalized()*minf(2.15,v.length())\n\tvar contact:=KinematicCollision3D.new()\n\tif blocage>.48 or detour>7.:\n\t\tcote=-cote\n\t\tlatere=Vector3.ZERO\n\t\tblocage=0.\n\t\tdetour=0.\n\tif test_move(global_transform,course+Vector3.UP*(sol(ici+course)-dernier_sol),contact):\n\t\tvar n:=plat(contact.get_normal()).normalized()\n\t\tif latere.is_zero_approx() or absf(latere.dot(n))>.8:\n\t\t\tlatere=n.cross(Vector3.UP)\n\t\t\tif latere.dot(v)<-.05 or (absf(latere.dot(v))<=.05 and cote<0.):latere=-latere\n\t\tdetour+=dt\n\t\tif autorise(ici+latere*1.12):return voie(latere)\n\telse:\n\t\tlatere=Vector3.ZERO\n\t\tdetour=0.\n\treturn voie(v)"
  ]
 ],
 "frappe": [
  [
   "powers/Sabre.gd • active_sweep • L150–151",
   "func active_sweep() -> bool:\n\treturn elapsed>=.075 and previous_elapsed<=.29"
  ],
  [
   "ovni/Autonomie107.gd • avancer_pose • L428–479",
   "func avancer_pose(dt:float,longueur:float):\n\trestaurer_tete()\n\tsuper.avancer_pose(dt,longueur)\n\tif geste>0.:return\n\tvar sk:Skeleton3D=alina.sk\n\tvar proche:bool=is_instance_valid(menace) and action in [\"assaut\",\"garde\"] and permis()\n\tvar vue:Vector3=menace.global_position if proche else jeu.walker.global_position\n\tvar vec:=plat(vue-global_position)\n\tif tete>=0:\n\t\trotation_tete=sk.get_bone_pose_rotation(tete)\n\t\tvar ecart:=wrapf(atan2(vec.x,vec.z)-cap,-PI,PI)\n\t\tazimut=move_toward(azimut,clampf(ecart,-.68,.68) if absf(ecart)<2.4 else 0.,dt*3.)\n\t\tsk.set_bone_pose_rotation(tete,rotation_tete*Quaternion(Vector3.UP,azimut))\n\t\tcorrection=true\n\tif not proche or not hostile(menace) or energie<5.:\n\t\tif lame.visible or pistolet.visible:ranger()\n\t\treturn\n\tif zone_tir:\n\t\tif lame.visible:ranger()\n\t\tviser107(sk)\n\t\treturn\n\tpistolet.hide()\n\tif not lame.visible:\n\t\tlame.show()\n\t\tlame.set_process(true)\n\tlame.advance(dt)\n\tvar axe:=Vector3(sin(cap),0,cos(cap))\n\tif vec.length()<=1.93 and axe.dot(vec.normalized())>.72 and energie>=13. and prochain_contact<=0. and degage(menace) and lame.swing():\n\t\tcible_arc=menace\n\t\tfrappe=false\n\t\tenergie-=9.\n\t\tprochain_contact=.72 if epargne else .55\n\tvar bras=alina.bras[1]\n\tvar inv:Basis=sk.global_basis.inverse()*alina.global_basis\n\tvar lateral:float=sin(lame.angle_at(lame.elapsed))*.52\n\talina.orienter(bras[0],bras[1],inv*Vector3(.32+lateral,-.62,.68).normalized())\n\talina.orienter(bras[1],bras[2],inv*Vector3(lateral,.17,1.).normalized())\n\tlame.rotation.y=cap+PI\n\tvar poing:=sk.to_global(sk.get_bone_global_pose(bras[2]).origin)\n\tlame.global_position=poing-lame.global_basis*lame.base(lame.elapsed)\n\tvar segment:Array=lame.world_blade(lame.elapsed)\n\tif cible_arc==menace and not frappe and lame.active_sweep() and vec.length()<=2.1:\n\t\tvar point:Vector3=menace.centre()\n\t\tif Geometry3D.get_closest_point_to_segment(point,segment[0],segment[1]).distance_to(point)<.52 and degage(menace) and not jeu.manual.blocked(poing,point):\n\t\t\tfrappe=true\n\t\t\tvar pv:float=menace.health\n\t\t\tjeu.manual.slice_target(menace,poing,(point-poing).normalized(),12.,\"Sabre Alina\",-107)\n\t\t\tsavoir.resultat(\"frappe\",is_instance_valid(menace) and menace.health<pv)\n\tif not frappe and cible_arc!=null and lame.previous_elapsed<=.29 and lame.elapsed>.29:\n\t\tsavoir.resultat(\"frappe\",false)\n\t\tcible_arc=null\n\tif action==\"garde\" and energie>=8.:parer(dt,segment)"
  ],
  [
   "play/Operation.gd • slice_target • L994–1000",
   "func slice_target(actor,origin:Vector3,dir:Vector3,amount:float,cause:String,source:=-1):\n\tif actor.has_method(\"contact\"):\n\t\tvar hit:=surface(actor,origin,dir)\n\t\tif not hit.is_empty():\n\t\t\tgame.actions.saber_contact(actor,hit.part,hit.point,game.camera.global_basis.x,dir,source,amount)\n\t\t\treturn\n\tactor.take_damage(amount,source,cause)"
  ]
 ],
 "pistolet": [
  [
   "ovni/Autonomie107.gd • viser107 • L553–583",
   "func viser107(sk:Skeleton3D):\n\tvar but:Vector3=menace.centre()\n\tvar bras=alina.bras[1]\n\tvar visee:Vector3=(but-(global_position+Vector3.UP*1.32)).normalized()\n\tif visee.dot(Vector3(sin(cap),0,cos(cap)))<.65:\n\t\tpistolet.hide()\n\t\treturn\n\tvar inv:=sk.global_basis.inverse()\n\talina.orienter(bras[0],bras[1],inv*(visee-Vector3.UP*.43).normalized())\n\talina.orienter(bras[1],bras[2],inv*(visee+Vector3.UP*.23).normalized())\n\tpistolet.global_position=sk.to_global(sk.get_bone_global_pose(bras[2]).origin)\n\tpistolet.look_at(but)\n\tpistolet.show()\n\tif prochain_contact>0. or energie<10.:return\n\tprochain_contact=.18\n\tvar bouche:=pistolet.to_global(Vector3(0,.09,-.3))\n\tif not degage(menace) or not visee_libre(bouche,but):return\n\tvar veteran:bool=appui!=null and appui.precision107>0.\n\tprochain_contact=(.28 if veteran else .64)*(1.5 if epargne else 1.)\n\tenergie-=2. if veteran else 3.\n\tcoups107+=1\n\tvar touche:bool=(coups107*43+17)%100<(80 if veteran else 63)\n\tif not touche:\n\t\tvar manque:=but+Vector3(.78,1.,0.)\n\t\tif visee_libre(bouche,manque):jeu.manual.trace(bouche,manque,Color.CYAN)\n\t\tsavoir.resultat(\"pistolet\",false)\n\t\treturn\n\tvar pv:float=menace.health\n\tjeu.manual.trace(bouche,but,Color.CYAN)\n\tjeu.manual.bullet(menace,bouche,8. if veteran else 4.,-107,\"Pistolet Alina\")\n\tsavoir.resultat(\"pistolet\",is_instance_valid(menace) and menace.health<pv)"
  ],
  [
   "ovni/Autonomie107.gd • visee_libre • L545–551",
   "func visee_libre(a:Vector3,b:Vector3)->bool:\n\tif jeu.manual.blocked(a,b) or jeu.manual.blocked(global_position+Vector3.UP*1.1,a):return false\n\tif en_travers(jeu.walker.global_position+Vector3.UP*1.1,a,b):return false\n\tfor groupe in [jeu.guards,jeu.manual.units]:\n\t\tfor u in groupe:\n\t\t\tif is_instance_valid(u) and u!=menace and u.get(\"allied\") and disponible(u) and en_travers(u.centre(),a,b):return false\n\treturn true"
  ],
  [
   "play/Operation.gd • bullet • L985–992",
   "func bullet(actor,origin:Vector3,amount:float,source:int,cause:String):\n\tif actor.has_method(\"contact\"):\n\t\tvar ray:Vector3=forward() if cause==\"Blaster\" else (actor.centre()-origin).normalized()\n\t\tvar hit:=surface(actor,origin,ray)\n\t\tif not hit.is_empty():\n\t\t\tgame.actions.impact(actor,hit.part,ray,hit.point,cause==\"Renvoi\",source,1.,amount,cause)\n\t\t\treturn\n\tactor.take_damage(amount,source,cause)"
  ]
 ],
 "soutien": [
  [
   "play/Appui188.gd • soutien107 • L190–235",
   "func soutien107(op,corps):\n\tif op.finished or op.frozen or temps<bilan107 or corps.rendu or not corps.permis() or corps.suspendue:return\n\tbilan107=temps+1.\n\tif veteran107 and alina107.size()==6:return\n\tvar blesses:=0\n\tvar pression:=0\n\tvar proches:=0\n\tfor soldat in groupe(op):\n\t\tif not corps.disponible(soldat):continue\n\t\tif soldat.allied:\n\t\t\tif soldat.health<soldat.max_health*.6:blesses+=1\n\t\telif corps.hostile(soldat):\n\t\t\tif soldat.global_position.distance_squared_to(op.game.walker.global_position)<1600.:pression+=1\n\t\t\tif soldat.global_position.distance_squared_to(corps.global_position)<324.:proches+=1\n\t# Même seuil que le vétéran, une seule activation par bataille.\n\tif not veteran107 and temps>=30. and proches>=8 and vie107<=75.:\n\t\tveteran107=true\n\t\tcorps.cahier.noter(\"precision\",corps.savoir.zone)\n\t\tprecision107=15.\n\t\top.say(\"Alina • Précision 80 % pendant 15 s\")\n\t\treturn\n\tif temps<analyse107 or pression<3 or corps.epargne or alina107.size()>=6:return\n\tvar choix:=[]\n\tif blesses>=2:choix.append(2)\n\tif pression>=10 or vie107<50. or op.game.pro_hp<50.:choix.append(5)\n\tif pression>=8 and not op.entered and not op.deck:choix.append(1)\n\tif pression>=5:choix.append_array([3,0,4])\n\tfor i in choix:\n\t\tif complet45(op,i) or alina107.has(i) or (i==1 and air>0.) or (i==5 and protection>0.):continue\n\t\tvar actifs:=0\n\t\tfor j in N[i]:\n\t\t\tif renfort(op,TYPES[i],j):actifs+=1\n\t\tif N[i]>0 and actifs==0:continue\n\t\talina107[i]=true\n\t\tanalyse107=temps+25.\n\t\tif i==5:protection=20.\n\t\tif i==1:\n\t\t\tair=30.\n\t\t\tauto_air107=30.\n\t\t\tpilote_ia107=weakref(corps)\n\t\t\tsalve=2.\n\t\t\tappui=modele(op)\n\t\top.say(\"Alina • \"+NOMS[i])\n\t\tcorps.cahier.noter(\"soutien\",corps.savoir.zone)\n\t\tcorps.savoir.resultat(\"soutien\",true)\n\t\treturn"
  ]
 ],
 "precision": [
  [
   "play/Appui188.gd • soutien107 • L190–235",
   "func soutien107(op,corps):\n\tif op.finished or op.frozen or temps<bilan107 or corps.rendu or not corps.permis() or corps.suspendue:return\n\tbilan107=temps+1.\n\tif veteran107 and alina107.size()==6:return\n\tvar blesses:=0\n\tvar pression:=0\n\tvar proches:=0\n\tfor soldat in groupe(op):\n\t\tif not corps.disponible(soldat):continue\n\t\tif soldat.allied:\n\t\t\tif soldat.health<soldat.max_health*.6:blesses+=1\n\t\telif corps.hostile(soldat):\n\t\t\tif soldat.global_position.distance_squared_to(op.game.walker.global_position)<1600.:pression+=1\n\t\t\tif soldat.global_position.distance_squared_to(corps.global_position)<324.:proches+=1\n\t# Même seuil que le vétéran, une seule activation par bataille.\n\tif not veteran107 and temps>=30. and proches>=8 and vie107<=75.:\n\t\tveteran107=true\n\t\tcorps.cahier.noter(\"precision\",corps.savoir.zone)\n\t\tprecision107=15.\n\t\top.say(\"Alina • Précision 80 % pendant 15 s\")\n\t\treturn\n\tif temps<analyse107 or pression<3 or corps.epargne or alina107.size()>=6:return\n\tvar choix:=[]\n\tif blesses>=2:choix.append(2)\n\tif pression>=10 or vie107<50. or op.game.pro_hp<50.:choix.append(5)\n\tif pression>=8 and not op.entered and not op.deck:choix.append(1)\n\tif pression>=5:choix.append_array([3,0,4])\n\tfor i in choix:\n\t\tif complet45(op,i) or alina107.has(i) or (i==1 and air>0.) or (i==5 and protection>0.):continue\n\t\tvar actifs:=0\n\t\tfor j in N[i]:\n\t\t\tif renfort(op,TYPES[i],j):actifs+=1\n\t\tif N[i]>0 and actifs==0:continue\n\t\talina107[i]=true\n\t\tanalyse107=temps+25.\n\t\tif i==5:protection=20.\n\t\tif i==1:\n\t\t\tair=30.\n\t\t\tauto_air107=30.\n\t\t\tpilote_ia107=weakref(corps)\n\t\t\tsalve=2.\n\t\t\tappui=modele(op)\n\t\top.say(\"Alina • \"+NOMS[i])\n\t\tcorps.cahier.noter(\"soutien\",corps.savoir.zone)\n\t\tcorps.savoir.resultat(\"soutien\",true)\n\t\treturn"
  ]
 ],
 "Rex": [
  [
   "ovni/Autonomie107.gd • temoins • L241–257",
   "func temoins(rex):\n\tvar suite:={}\n\tif rex:\n\t\tvar commande=jeu.actions.command_ai.allies.rex\n\t\tvar but:Vector3=jeu.actions.command_ai.destination(rex)\n\t\tvar ecart:float=rex.global_position.distance_to(but)\n\t\tif vu.has(\"Rex\") and vu.Rex.id==rex.get_instance_id() and vu.Rex.ordre==commande.order and vu.Rex.but.distance_to(but)<.5:\n\t\t\tif absf(ecart-vu.Rex.d)>.35:savoir.resultat(\"Rex\",ecart<vu.Rex.d)\n\t\tsuite.Rex={\"id\":rex.get_instance_id(),\"ordre\":commande.order,\"but\":but,\"d\":ecart}\n\tfor nom in [\"IO\",\"PRO\"]:\n\t\tvar actif:bool=jeu.io.enabled if nom==\"IO\" else jeu.pro_mode\n\t\tif not actif:continue\n\t\tvar hp:float=jeu.io.hp if nom==\"IO\" else jeu.pro_hp\n\t\tvar recul:bool=jeu.io.retreating if nom==\"IO\" else jeu.pro_retreat\n\t\tif vu.has(nom) and vu[nom].recul and hp!=vu[nom].hp:savoir.resultat(nom,hp>vu[nom].hp)\n\t\tsuite[nom]={\"hp\":hp,\"recul\":recul}\n\tvu=suite"
  ]
 ],
 "IO": [
  [
   "ovni/Autonomie107.gd • temoins • L241–257",
   "func temoins(rex):\n\tvar suite:={}\n\tif rex:\n\t\tvar commande=jeu.actions.command_ai.allies.rex\n\t\tvar but:Vector3=jeu.actions.command_ai.destination(rex)\n\t\tvar ecart:float=rex.global_position.distance_to(but)\n\t\tif vu.has(\"Rex\") and vu.Rex.id==rex.get_instance_id() and vu.Rex.ordre==commande.order and vu.Rex.but.distance_to(but)<.5:\n\t\t\tif absf(ecart-vu.Rex.d)>.35:savoir.resultat(\"Rex\",ecart<vu.Rex.d)\n\t\tsuite.Rex={\"id\":rex.get_instance_id(),\"ordre\":commande.order,\"but\":but,\"d\":ecart}\n\tfor nom in [\"IO\",\"PRO\"]:\n\t\tvar actif:bool=jeu.io.enabled if nom==\"IO\" else jeu.pro_mode\n\t\tif not actif:continue\n\t\tvar hp:float=jeu.io.hp if nom==\"IO\" else jeu.pro_hp\n\t\tvar recul:bool=jeu.io.retreating if nom==\"IO\" else jeu.pro_retreat\n\t\tif vu.has(nom) and vu[nom].recul and hp!=vu[nom].hp:savoir.resultat(nom,hp>vu[nom].hp)\n\t\tsuite[nom]={\"hp\":hp,\"recul\":recul}\n\tvu=suite"
  ]
 ],
 "PRO": [
  [
   "ovni/Autonomie107.gd • temoins • L241–257",
   "func temoins(rex):\n\tvar suite:={}\n\tif rex:\n\t\tvar commande=jeu.actions.command_ai.allies.rex\n\t\tvar but:Vector3=jeu.actions.command_ai.destination(rex)\n\t\tvar ecart:float=rex.global_position.distance_to(but)\n\t\tif vu.has(\"Rex\") and vu.Rex.id==rex.get_instance_id() and vu.Rex.ordre==commande.order and vu.Rex.but.distance_to(but)<.5:\n\t\t\tif absf(ecart-vu.Rex.d)>.35:savoir.resultat(\"Rex\",ecart<vu.Rex.d)\n\t\tsuite.Rex={\"id\":rex.get_instance_id(),\"ordre\":commande.order,\"but\":but,\"d\":ecart}\n\tfor nom in [\"IO\",\"PRO\"]:\n\t\tvar actif:bool=jeu.io.enabled if nom==\"IO\" else jeu.pro_mode\n\t\tif not actif:continue\n\t\tvar hp:float=jeu.io.hp if nom==\"IO\" else jeu.pro_hp\n\t\tvar recul:bool=jeu.io.retreating if nom==\"IO\" else jeu.pro_retreat\n\t\tif vu.has(nom) and vu[nom].recul and hp!=vu[nom].hp:savoir.resultat(nom,hp>vu[nom].hp)\n\t\tsuite[nom]={\"hp\":hp,\"recul\":recul}\n\tvu=suite"
  ]
 ],
 "repos": [
  [
   "ovni/Autonomie107.gd • _physics_process • L497–537",
   "func _physics_process(dt:float):\n\tif rendu:return\n\tif is_instance_valid(jeu) and is_instance_valid(jeu.manual) and jeu.manual.finished:conclure107()\n\tif not is_instance_valid(jeu) or not is_instance_valid(alina) or not is_instance_valid(jeu.manual) or not is_instance_valid(jeu.walker) or not is_instance_valid(jeu.duo) or jeu.manual.finished:\n\t\tquitter()\n\t\treturn\n\tif jeu.duo.actif or jeu.manual.frozen:\n\t\tranger()\n\t\trestaurer_tete()\n\t\tsuper._physics_process(dt)\n\t\treturn\n\tif vie<=0.:\n\t\talina.restaurer()\n\t\talina.rotation=Vector3(-1.48,cap,0.)\n\t\talina.global_position=global_position+Vector3.UP*.16\n\t\treturn\n\ttouche_depuis+=dt\n\tdegats_recents=maxf(0.,degats_recents-6.*dt)\n\tif appui and vie<100. and touche_depuis>4. and (appui.alina107.has(2) or appui.utilises.has(2)) and cycle<=0.:\n\t\tfor med in appui.groupe(jeu.manual):\n\t\t\tif disponible(med) and med.allied and med.has_meta(\"secours188\") and med.global_position.distance_to(global_position)<12.:\n\t\t\t\tvie=minf(100.,vie+5.)\n\t\t\t\tappui.vie107=vie\n\t\t\t\tbreak\n\tif not permis() and action in [\"assaut\",\"garde\",\"repli\"]:\n\t\tdecision=0.\n\t\tranger()\n\tcycle-=dt\n\ttempo+=dt\n\tsauvegarde+=dt\n\tif sauvegarde>=25.:\n\t\tsauvegarde=0.\n\t\tsavoir.enregistrer()\n\talerte-=dt\n\tprochain_contact-=dt\n\tif not essais.is_empty():essais.t-=dt\n\ttrace.update(dt)\n\tvar taux:=11. if direction.is_zero_approx() else (3. if epargne or epuisee else -1. if velocity.length()>3. else 1.)\n\tif lame.visible or pistolet.visible:taux=1.5\n\tenergie=clampf(energie+dt*taux,0.,100.)\n\tsuper._physics_process(dt)"
  ]
 ],
 "impact": [
  [
   "ovni/Autonomie107.gd • intercepter107 • L596–625",
   "func intercepter107(u,a:Vector3,b:Vector3)->bool:\n\tif vie<=0. or rendu or suspendue or jeu.manual.finished or jeu.manual.frozen or jeu.duo.actif or not jeu.actions.moving or jeu.enemies_static():return false\n\tif global_position.distance_squared_to(a)>9. and a.distance_squared_to(b)<1.5:return false\n\tif not is_instance_valid(u) or u.allied or a.is_equal_approx(b):return false\n\tvar torse:=global_position+Vector3.UP*1.05\n\tvar croisement:=Geometry3D.get_closest_points_between_segments(global_position+Vector3.UP*.42,global_position+Vector3.UP*1.52,a,b)\n\tif croisement[0].distance_squared_to(croisement[1])>.34*.34 or jeu.manual.blocked(a,torse):return false\n\tif action==\"garde\" and lame.visible and energie>=8. and permis():\n\t\tvar seg:Array=lame.world_blade(lame.elapsed)\n\t\tvar pts:=Geometry3D.get_closest_points_between_segments(a,b,seg[0],seg[1])\n\t\tif pts[0].distance_to(pts[1])<.37:\n\t\t\tenergie-=4.\n\t\t\tsavoir.resultat(\"parade\",true)\n\t\t\treturn true\n\tcahier.noter(\"impact\",savoir.zone)\n\tvar perte:=2. if appui and appui.protection>0. else 4.\n\ttouche_depuis=0.\n\tdegats_recents+=perte\n\tvie=maxf(0.,vie-perte)\n\tif appui:appui.vie107=vie\n\tdecision=0.\n\tif vie<=0.:\n\t\tdirection=Vector3.ZERO\n\t\tvelocity=Vector3.ZERO\n\t\tmenace=null\n\t\tintention=\"À terre\"\n\t\tranger()\n\t\trestaurer_tete()\n\t\tjeu.actions.hint(\"Alina est à terre\")\n\treturn true"
  ]
 ],
 "explosif": [
  [
   "play/Appui188.gd • obus107 • L353–391",
   "func obus107(op,source:Vector3,axe:Vector3):\n\t# Couches 1 (sol, marches) et 4 (murs). Les unités légères du hall\n\t# n'ont pas toutes un corps physique, d'où la seconde passe sur les centres.\n\tvar espace:PhysicsDirectSpaceState3D=op.get_world_3d().direct_space_state\n\tvar coupure:=espace.intersect_ray(PhysicsRayQueryParameters3D.create(source,source+axe*270.,5))\n\tvar impact:Vector3=coupure.position+coupure.normal*.09 if not coupure.is_empty() else source+axe*270.\n\tvar portee:=source.distance_to(impact)\n\tvar touche:=not coupure.is_empty()\n\tvar acteurs:Array=op.game.guards+op.units if op.temple_v9 else groupe(op)\n\tfor u in acteurs:\n\t\tif not exposable107(u):continue\n\t\tvar d:Vector3=u.centre()-source\n\t\tvar t:=d.dot(axe)\n\t\tif t<=0. or t>=portee or d.cross(axe).length()>.78:continue\n\t\tif not espace.intersect_ray(PhysicsRayQueryParameters3D.create(source,u.centre(),5)).is_empty():continue\n\t\timpact=u.centre()\n\t\tportee=t\n\t\ttouche=true\n\top.trace(source,impact,Color(\"ff9938\"))\n\tif not touche:return\n\top.spark(impact)\n\tonde107(op,impact)\n\tvar vus:={}\n\tfor u in acteurs:\n\t\tif not exposable107(u) or vus.has(u):continue\n\t\tvar d:float=impact.distance_to(u.centre())\n\t\tif d>=RAYON107:continue\n\t\tif d>.01 and not espace.intersect_ray(PhysicsRayQueryParameters3D.create(impact,u.centre(),5)).is_empty():continue\n\t\tvus[u]=true\n\t\tu.take_damage(36.*(1.-d/RAYON107),-1,\"Canonnière explosive\")\n\t# Le tir du joueur ne dépend pas de la mémoire facultative d’Alina.\n\tvar diag107=op.get_node_or_null(\"/root/DiagnosticTemple47\")\n\tif not diag107 or not diag107.ouvert60() or not diag107.presence70():return\n\tvar corps=active107()\n\tif corps!=diag107.corps70 or corps.jeu!=op.game:return\n\tvar savoir=corps.get(\"savoir\")\n\tvar cahier=corps.get(\"cahier\")\n\tif is_instance_valid(savoir) and is_instance_valid(cahier):\n\t\tcahier.noter(\"explosif\",savoir.zone)"
  ],
  [
   "play/Appui188.gd • exposable107 • L350–351",
   "func exposable107(u)->bool:\n\treturn is_instance_valid(u) and not u.is_queued_for_deletion() and u.is_visible_in_tree() and not u.allied and not u.escaped and u.health>0. and not u.get(\"deploying\") and not u.get(\"suspended\") and not u.get(\"ragdoll\") and not (u.has_method(\"story_survival\") and u.story_survival())"
  ]
 ],
 "anticipation": [
  [
   "ovni/Autonomie107.gd • analyser • L205–237",
   "func analyser(centre:Vector3,dt:float)->Vector2i:\n\tvar nombre:=Vector2i.ZERO\n\tvar meilleur:=INF\n\tvar cible=null\n\tfor groupe in [jeu.guards,jeu.manual.units]:\n\t\tfor u in groupe:\n\t\t\tif not is_instance_valid(u) or u.global_position.distance_squared_to(centre)>225. or not disponible(u):continue\n\t\t\tif u.allied:\n\t\t\t\tnombre.x+=1\n\t\t\t\tcontinue\n\t\t\tif not hostile(u):continue\n\t\t\tvar d:float=u.global_position.distance_to(centre)\n\t\t\tvar moi:float=u.global_position.distance_to(global_position)\n\t\t\tif moi>19. or (autonomie==\"Défendre\" and d>6.):continue\n\t\t\tnombre.y+=1\n\t\t\tvar note:=d+.35*moi-(.75 if u==menace else 0.)\n\t\t\tif note<meilleur and degage(u):\n\t\t\t\tmeilleur=note\n\t\t\t\tcible=u\n\tif cible!=menace:ranger()\n\tmenace=cible\n\testimation=Vector3.ZERO\n\tif cible:\n\t\tif menace_id==cible.get_instance_id():\n\t\t\testimation=plat((cible.global_position-derniere_cible)/maxf(.05,dt)).limit_length(5.)*avance\n\t\tmenace_id=cible.get_instance_id()\n\t\tderniere_cible=cible.global_position\n\t\ttrace.observe_enemy(derniere_cible)\n\t\tif meilleur<7. and alerte<=0.:\n\t\t\tjeu.actions.hint(\"Alina • Menace proche, %.0f m\"%centre.distance_to(derniere_cible))\n\t\t\talerte=6.\n\telse:menace_id=0\n\treturn nombre"
  ],
  [
   "characters/zt/03_memoire_ennemi.gd • observe_enemy • L7–9",
   "func observe_enemy(position: Vector3) -> void:\n    last_enemy_position = position\n    confidence = 1.0"
  ]
 ]
}
var observations:={}
var lieux:={}
var sources:={}
var lignes:=0
var resume:=""

func noter(k:String,zone:String):
	observations[k]=int(observations.get(k,0))+1
	lieux[zone]=true
	if observations[k]>1:return
	for ref in COURS.get(k,[]):
		var id:String=ref[0]
		if not sources.has(id):
			sources[id]=ref[1]
			lignes+=ref[1].count("\n")+1

func lecon(savoir)->String:
	var cible:=""
	var importance:=-1.
	for k in savoir.session:
		var v=savoir.session[k]
		var poids:=float(v[0]+v[1])+(20. if k in ["frappe","pistolet","parade","detour"] else 0.)
		if poids>importance:
			cible=k
			importance=poids
	if cible=="":return "J’ai observé la scène sans résultat mesurable. Je dois refaire l’essai."
	var n=savoir.session[cible]
	var mots:={"frappe":"coups au sabre","pistolet":"tirs au pistolet","parade":"interceptions","detour":"détours","trajet":"déplacements","soutien":"appuis déclenchés","rex":"trajets avec Rex","garde":"placements en protection","repli":"replis","assaut":"approches"}
	var phrase:="Je retiens cette méthode." if n[0]>n[1] else "Je change d’approche."
	if n[0]+n[1]<3:phrase="Je dois refaire l’essai."
	return "%s • Succès %d/%d. "%[str(mots.get(cible,cible)).capitalize(),n[0],n[0]+n[1]]+phrase

# Journal local de données numériques. Les extraits copiés ne sont jamais relus
# comme instructions. Seuls ces champs et les conseils constants vont au modèle.
const JOURNAL108="user://alina_combats108.json"
const TESTS108={
	"pistolet":"Tester la ligne de tir avec un allié qui traverse.",
	"frappe":"Revalider distance et cible au moment de l’impact.",
	"parade":"Comparer l’instant de parade et le passage du projectile.",
	"trajet":"Comparer distance avant et après déplacement, prévoir un détour.",
	"detour":"Mesurer le progrès après contournement et borner les tentatives.",
	"garde":"Vérifier que le protecteur laisse le passage libre.",
	"repli":"Vérifier le gain de distance après un repli.",
	"assaut":"Tester une approche avec obstacle puis sans obstacle.",
	"rex":"Tester la perte de cible et la reprise de l’escorte.",
	"soutien":"Vérifier le délai entre deux appuis."
}
var mesures108:=0
var proches108:=0
var pic108:=0
var plans108:={"protection":0,"flancs":0,"couverture":0}

func relire108()->Array:
	var f:=FileAccess.open(JOURNAL108,FileAccess.READ)
	if not f or f.get_length()>65536:return []
	var donnees=JSON.parse_string(f.get_as_text())
	if not donnees is Array:return []
	var resultat:=[]
	for ligne in donnees.slice(-24):
		if not ligne is Array or ligne.size()!=7+2*TESTS108.size():continue
		var propre:=[]
		for n in ligne:
			if not (n is float or n is int) or not is_finite(n) or n<0 or n>1000000 or n!=floorf(n):break
			propre.append(int(n))
		if propre.size()!=ligne.size() or propre[0]>1 or propre[1]>5 or propre[2]>propre[3]:continue
		resultat.append(propre)
	return resultat

func noter108(savoir,victoire:bool)->String:
	var ligne:=[int(victoire),pic108,proches108,mesures108,plans108.protection,plans108.flancs,plans108.couverture]
	for k in TESTS108:
		ligne.append_array(savoir.session.get(k,[0,0]))
	var historique:=relire108()
	historique.append(ligne)
	if historique.size()>24:historique.pop_front()
	var tmp:=JOURNAL108+".tmp"
	var fichier:=FileAccess.open(tmp,FileAccess.WRITE)
	var ok:=false
	if fichier:
		var texte:=JSON.stringify(historique)
		fichier.store_string(texte)
		fichier.close()
		if FileAccess.get_file_as_string(tmp)==texte:
			ok=DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(JOURNAL108))==OK
	return synthese108([ligne]) + ("" if ok else " • journal non sauvegardé")

func synthese108(historique:Array)->String:
	if historique.is_empty():return "Aucun combat enregistré en 108."
	var total:=[]
	total.resize(7+2*TESTS108.size())
	total.fill(0)
	var max_groupe:=0
	for ligne in historique:
		for i in ligne.size():total[i]+=ligne[i]
		max_groupe=maxi(max_groupe,ligne[1])
	var titre:="%d combat(s), %d victoire(s). Escouade max %d/5. "%[historique.size(),total[0],max_groupe]
	if max_groupe>0:
		titre+="Plans protection/flancs/couverture %d/%d/%d. "%[total[4],total[5],total[6]]
	if total[3]>0:titre+="À 3 m du poste ou moins %d/%d relevés. "%[total[2],total[3]]
	var cible:=""
	var echecs:=0
	var essais:=0
	var i:=7
	for k in TESTS108:
		var compte:int=total[i]+total[i+1]
		if total[i+1]>echecs or (total[i+1]==echecs and compte>essais):
			cible=k
			echecs=total[i+1]
			essais=compte
		i+=2
	if cible!="":titre+="%s • %d échecs sur %d. "%[cible.capitalize(),echecs,essais]
	if total[3]>=10 and total[2]*2<total[3]:return titre+"À tester en code • stabiliser les postes et mesurer les obstacles et le retard."
	if cible!="":return titre+"À tester en code • "+TESTS108[cible]
	return titre+"Échantillon limité. Mesurer les distances et les décisions avant toute correction."

func bilan108()->String:
	var liste:=relire108()
	if liste.size()<2:return synthese108(liste)
	return "Dernier • "+synthese108([liste.back()])+"\nHistorique • "+synthese108(liste)

func finir(savoir,victoire:bool)->Dictionary:
	for k in savoir.session:
		if not observations.has(k):noter(k,savoir.zone)
	resume=lecon(savoir)
	resume+=" "+noter108(savoir,victoire)
	var date:=Time.get_datetime_string_from_system()
	var contenu:=PackedStringArray(["ALINA • EXERCICE DE BATAILLE 107",date+" • "+("Victoire" if victoire else "Défaite"),resume,"Zones • "+", ".join(lieux.keys()),"Résultats de cette partie, réussites puis échecs"])
	for k in savoir.session:
		var v=savoir.session[k]
		contenu.append("%s • %d / %d"%[k,v[0],v[1]])
	contenu.append("Les résultats des autres IA sont des observations. Un appui déclenché ne garantit pas une victoire.")
	contenu.append("Repères étudiés et nombre de consultations")
	for k in observations:contenu.append("%s × %d"%[k,observations[k]])
	contenu.append("Associations MAPCL reconnues • "+JSON.stringify(savoir.liens))
	contenu.append("Expérience cumulée par lieu, scores bornés de −6 à +6 • "+JSON.stringify(savoir.contextes))
	contenu.append("Exercice suivant • "+savoir.suggestion())
	contenu.append("GDScript • %d lignes étudiées, %d fonctions distinctes. Les branches non parcourues sont incluses pour le contexte."%[lignes,sources.size()])
	for ref in sources:contenu.append("\n# "+ref+"\n"+sources[ref])
	var texte:="\n".join(contenu)+"\n"
	var nom:=date.replace(":","-")+"-"+str(Time.get_ticks_usec())+".txt"
	var ok:=false
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))==OK:
		while FileAccess.file_exists(DOSSIER+nom):nom="a"+nom
		var f:=FileAccess.open(DOSSIER+nom,FileAccess.WRITE)
		if f:
			f.store_string(texte)
			f.close()
			ok=FileAccess.get_sha256(DOSSIER+nom)==texte.sha256_text()
	return {"texte":texte,"resume":resume,"lignes":lignes,"ok":ok,"nom":nom}

func relire(numero:int,copier:bool)->String:
	var chemin:=ProjectSettings.globalize_path(DOSSIER)
	if not DirAccess.dir_exists_absolute(chemin):return "Aucun exercice enregistré."
	var files:=DirAccess.get_files_at(chemin)
	var liste:=[]
	for f in files:
		if f.ends_with(".txt") and f.is_valid_filename():liste.append(f)
	liste.sort()
	liste.reverse()
	if numero<1 or numero>liste.size():return "%d exercice(s) enregistré(s). Le numéro 1 est le plus récent."%liste.size()
	var texte:=FileAccess.get_file_as_string(DOSSIER+liste[numero-1])
	if not texte.begins_with("ALINA • EXERCICE DE BATAILLE 107"):return "Exercice illisible."
	if copier:
		if not DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):return "Presse-papiers indisponible."
		DisplayServer.clipboard_set(texte)
		return "Exercice complet copié • "+str(liste[numero-1])
	return "Exercice %d sur %d • "%[numero,liste.size()]+texte.get_slice("\n",1)+"\n"+texte.get_slice("\n",2)+"\nÉcris « Copie exercice %d » pour toutes les lignes."%numero
