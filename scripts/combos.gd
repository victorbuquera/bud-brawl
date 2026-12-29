class_name Combos
extends RefCounted
## Efeitos extras de ter duas armas juntas. Cada arma aplica o seu lado do
## combo consultando jogo.tem(); aqui ficam só os nomes e os pares.


static func lista() -> Array[Dictionary]:
	return [
		{ "nome": "Bolha explosiva", "armas": [Cachimbo, Isqueiro] },
		{ "nome": "Bolha ao vento", "armas": [Cachimbo, Ventilador] },
		{ "nome": "Vaso adubado", "armas": [Vaso, Folha] },
	]


## Armas que somem e viram outra quando todas chegam ao nível máximo.
static func fusoes() -> Array[Dictionary]:
	return [{ "armas": [Folha, Isqueiro], "vira": FolhaEmChamas }]


## Dica do cartão: com quem esta arma se funde, ou vazio.
static func dica_de_fusao(tipo: Script) -> String:
	if tipo == Folha:
		return "No máximo, junto com o Isqueiro: vira outra arma!"
	if tipo == Isqueiro:
		return "No máximo, junto com a Folha: vira outra arma!"
	return ""


## Combos que passam a valer quando a arma nova se junta às atuais.
static func que_completam(nova: Script, atuais: Array[Arma]) -> Array[Dictionary]:
	return lista().filter(func(c: Dictionary) -> bool:
		return nova in c.armas and c.armas.all(func(t: Script) -> bool: return t == nova or atuais.any(func(a: Arma) -> bool: return is_instance_of(a, t))))
