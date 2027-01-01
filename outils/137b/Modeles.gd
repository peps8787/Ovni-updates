extends RefCounted
const COMMANDE_3B="cd \"$HOME\" && (command -v curl >/dev/null || pkg install -y curl) && curl -fsSL --proto '=https' --proto-redir '=https' https://raw.githubusercontent.com/peps8787/Ovni-updates/66b082c777912031ca2b5e6f74b19d0ae28795d6/docs/alina137b.sh -o alina137b.sh.part && echo '275eea04e2c566653ce45fc616ab85b0fb57bb94e89d8f30b240395468ed8028  alina137b.sh.part' | sha256sum -c - && mv alina137b.sh.part alina137b.sh && bash alina137b.sh"
const AIDE="Commande 3B copiée • Dans Termux, arrête l’ancien relais avec Ctrl+C puis colle la commande. 2,10 Go à télécharger. Garde ton association."

# Le choix copié vers Termux ne constitue jamais une preuve du modèle chargé.
static func profil(d):
	if not d is Dictionary or not d.get("data") is Array or d.data.size()!=1 or not d.data[0] is Dictionary:return ""
	var m=d.data[0]
	if not m.get("id") is String:return ""
	var nom=m.id.get_file().to_lower()
	var re=RegEx.new()
	if re.compile("^qwen(?:2[._]5)?[-_](1[._]5b|3b)(?:[-_.]|$)")!=OK:return ""
	var trouve=re.search(nom)
	if not trouve:return ""
	var grand=trouve.get_string(1)=="3b"
	var meta=m.get("meta")
	if meta is Dictionary and meta.has("n_params"):
		var n=meta.n_params
		if not (n is float or n is int) or not is_finite(n):return ""
		if grand and (n<2800000000 or n>3400000000):return ""
		if not grand and (n<1400000000 or n>1800000000):return ""
	return "Qwen 3B" if grand else "Qwen 1,5B"
