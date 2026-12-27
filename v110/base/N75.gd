extends Node
signal fragment(texte,stats)
signal fin(texte,coupe,stats,erreur)
var chat
var actif:=true

func cancel_request():
	if actif and chat!=null:chat.stop_generation()
	actif=false

func lancer(paquet:Dictionary,_code:bool):
	process_mode=Node.PROCESS_MODE_ALWAYS
	chat=get_parent().chat75
	var flux=await chat.complete(paquet.messages,{})
	if not actif:return
	if flux==null:
		fin.emit("",false,"","Qwen • contexte trop long ou indisponible")
		return
	var texte:=""
	var n:=0
	var limite:int=mini(paquet.max_tokens,2304)
	while actif and n<limite:
		var token=await flux.next_token()
		if not actif:return
		if token==null:break
		n+=1
		texte+=str(token)
		fragment.emit(texte,"Qwen  •  intégré • "+str(n)+" fragments")
	if not actif:return
	if n>=limite:chat.stop_generation()
	actif=false
	fin.emit(texte,n>=limite,"Qwen  •  intégré • "+str(n)+" fragments","" if not texte.is_empty() else "Qwen • réponse vide")
