extends SceneTree
const Profils=preload("res://auto134/Modeles.gd")
const Geste=preload("res://auto134/Geste.gd")

func _initialize():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var petit={"id":"qwen2.5-1.5b-instruct-q4_k_m.gguf","meta":{"n_params":1540000000}}
	var grand={"id":"/modele/Qwen2.5-3B-Instruct-Q4_K_M.gguf","meta":{"n_params":3090000000}}
	assert(Profils.profil({"data":[petit]})=="Qwen 1,5B")
	assert(Profils.profil({"data":[grand]})=="Qwen 3B")
	for id in ["qwen2.5-13b","qwen-3bizarre","other-3b","qwen2.5-0.3b","3b",null]:
		assert(Profils.profil({"data":[{"id":id}]})=="")
	grand.meta=petit.meta
	assert(Profils.profil({"data":[grand]})=="")
	assert(Profils.profil({"data":[petit,grand]})=="")
	for x in [null,[],{},{"data":[]},{"data":[null]}]:assert(Profils.profil(x)=="")
	var q=Geste.demande([],"")
	assert(JSON.stringify(q).to_utf8_buffer().size()<8192 and q.max_tokens==230 and q.messages.size()==1)
	var lanceur="alina140.sh" if OS.get_environment("VERSION_BANC") in ["140","140a"] else "alina139.sh" if OS.get_environment("VERSION_BANC")=="139" else "alina137b.sh"
	assert("sha256sum -c -" in Profils.COMMANDE_3B and lanceur in Profils.COMMANDE_3B)
	print("PROFILS_OK")
	quit()
