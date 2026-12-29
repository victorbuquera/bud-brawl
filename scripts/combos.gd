class_name Combos
extends RefCounted
## Efeitos extras de ter duas armas juntas. Cada arma aplica o seu lado do
## combo consultando jogo.tem(); aqui ficam só os nomes e os pares.


static func lista() -> Array[Dictionary]:
	return [
		{ "nome": "Hélice de fogo", "armas": [Folha, Isqueiro] },
		{ "nome": "Bolha explosiva", "armas": [Cachimbo, Isqueiro] },
		{ "nome": "Bolha ao vento", "armas": [Cachimbo, Ventilador] },
		{ "nome": "Vaso adubado", "armas": [Vaso, Folha] },
	]


## Combos que passam a valer quando a arma nova se junta às atuais.
static func que_completam(nova: Script, atuais: Array[Arma]) -> Array[Dictionary]:
	var tenho := atuais.map(func(a: Arma) -> Script: return a.get_script())
	return lista().filter(func(c: Dictionary) -> bool:
		return nova in c.armas and c.armas.all(func(t: Script) -> bool: return t == nova or t in tenho))
