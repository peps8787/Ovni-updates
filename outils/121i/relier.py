"""Branche le suivi au réseau et aux deux chemins d’export, sans dépendance de chargement externe."""
from zipfile import ZipFile
from hashlib import sha256
import json
from textwrap import indent

NEU="ovni/NeuronesAlina.gd"

def neurones(base,packs,swap):
    with ZipFile(packs/"121f-Alina.zip") as z:
        e,=[e for e in json.loads(z.read("manifest.json"))["entries"] if e["path"]==NEU]
        base[NEU]=z.read("payloads/"+NEU+".bin")
        assert sha256(base[NEU]).hexdigest()==e["new"]
    s=base[NEU].decode().replace("Pilotage 121f","Pilotage 121i")
    s=swap(s,"var pilote=Pilotage.new()","var parcours121i\nvar pilote=Pilotage.new()")
    s=swap(s,"lectures121e+=1","lectures121e+=1\n\tif parcours121i:parcours121i.contexte=[s,distance,danger,degats]")
    s=swap(s,'var choix:String=pilote.choisir(domaine,options)','''var choix:String=pilote.choisir(domaine,options)
	if parcours121i and domaine=="Action" and choix!="":parcours121i.decision(self,options,choix)''')
    s=swap(s,'en_attente.append([situation,action,echec])','''var suivi:Dictionary=parcours121i.avant(self,situation,action,echec) if parcours121i else {}
	en_attente.append([situation,action,echec,suivi])''')
    s=swap(s,'apprendre(s[0],s[1],s[2])','apprendre(s[0],s[1],s[2])\n\t\tif parcours121i:parcours121i.apres(self,s[3])')
    # Ne pas multiplier un succès par huit dans un historique presque unicolore.
    s=swap(s,'for j in mini(7,cerveau.memoire.size()-1):','''var revisions:=mini(7,cerveau.memoire.size()-1)
	var negatifs:int=echecs.reduce(func(a,b):return a+b,0)
	if mini(negatifs,cerveau.memoire.size()-negatifs)*5<cerveau.memoire.size():revisions=0
	for j in revisions:''')
    return s.encode()

def labo(s,swap,local):
    s=swap(s,'"Innovation","Observation physique"]','"Innovation","Observation physique","Comparer les batailles","Questions"]')
    s=swap(s,"for i in MENU.size()-1:","for i in MENU.size()-3:")
    s=swap(s,"liste.move_child(vue121i,4)",'''liste.move_child(vue121i,4)
	for index in [23,24]:
		var choix121i:=bouton(liste,MENU[index],afficher.bind(index))
		liste.move_child(choix121i,index-18)''')
    s=swap(s,"22: page121i()",'''22: page121i()
		23: comparer121i()
		24: questions121i()''')
    s=swap(s,"texte.text=progression()",'''texte.text=progression()+"\\n"+resume121i()
			bouton(actions,MENU[23],afficher.bind(23))
			bouton(actions,MENU[24],afficher.bind(24))''')
    s=swap(s,"i not in [15,GENERALE,PROGRAMMATION,19]","i not in [15,GENERALE,PROGRAMMATION,19,24]")
    s=swap(s,"if observation121i:observation121i.commencer", "parcours.commencer(obs.journal_s.session,obs.journal_s.numero)\n\tif observation121i:observation121i.commencer")
    s=swap(s,"var ok: bool = memoire.ajouter(b)","""var ok: bool = memoire.ajouter(b)
	if journal_s and parcours.bataille.get("session")==journal_s.session:fin_parcours121i(b if ok else {})""")
    s=swap(s,"func arreter(pause_mobile:=false) -> void:",'func arreter(pause_mobile:=false) -> void:\n\tfin_parcours121i({})')
    s=swap(s,"if observation121i:bilan.observation121i=observation121i.exporter()",'''bilan.merge(parcours.exporter(inclure121i))
	if observation121i:bilan.observation121i=observation121i.exporter()''')
    s=swap(s,"func oublier121h():","func oublier121h():\n\tmode121i(false)")
    return (s+"\nclass Parcours121i:\n"+indent(local("parcours.gdpart")+local("didactique.gdpart"),"\t")+"\n"+local("tactique.gdpart")+local("questions.gdpart")).encode()

def menu(s,swap,local):
    s=swap(s,"if not atelier109.neurones120:return","if not atelier109.neurones120:return\n\tatelier109.neurones120.parcours121i=atelier109.parcours")
    s=swap(s,"\t\tcorps70.associer107(self)","\t\tcorps70.associer107(self)\n\t\tif is_instance_valid(atelier109):atelier109.parcours.lier(corps70,atelier109.neurones120)")
    s=swap(s,"func liberer70():","func liberer70():\n\tif is_instance_valid(atelier109):atelier109.fin_parcours121i({})")
    s=swap(s,'atelier109.observation121i.couper("Pause")','atelier109.pause121i()\n\t\tatelier109.observation121i.couper("Pause")')
    s=swap(s,"func mesurer121i(dt:float):",'''func mesurer121i(dt:float):
	if is_instance_valid(atelier109) and atelier109.parcours.bataille:
		if ouvert60() and not prive79 and presence70() and not get_tree().paused:
			atelier109.suivre121i(corps70)
		else:atelier109.pause121i()''')
    s=swap(s,'var ligne70:=HBoxContainer.new()', '''bouton_tactique121i=bouton69(v,"Réflexion Termux · OFF",reflechir121i,"205168")
	var ligne70:=HBoxContainer.new()''')
    s=swap(s,'func refresh():','func refresh():\n\tactualiser121i()')
    s=swap(s,'bouton69(outils70,"Joindre image"', 'bouton69(outils70,"Questions",questions121i,"09685e").custom_minimum_size.x=125\n\tbouton69(outils70,"Joindre image"')
    s=swap(s,"var outils70:HBoxContainer","var outils70:HFlowContainer")
    s=swap(s,"outils70=HBoxContainer.new()","outils70=HFlowContainer.new()")
    return s+"\n"+local("menu.gdpart")
