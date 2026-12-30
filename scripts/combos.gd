class_name Combos
extends RefCounted
## Efeitos extras de ter duas armas juntas. Cada arma aplica o seu lado do
## combo consultando jogo.tem(); aqui ficam só os nomes e os pares.


static func lista() -> Array[Dictionary]:
	return [
		{ "nome": "Nuvem explosiva", "armas": [Cachimbo, Isqueiro] },
		{ "nome": "Fumacê", "armas": [Cachimbo, Ventilador] },
		{ "nome": "Bastão em brasa", "armas": [Bastao, Isqueiro] },
		{ "nome": "Choque molhado", "armas": [Gambiarra, Regador] },
		{ "nome": "Nuvem carregada", "armas": [Gambiarra, Cachimbo] },
		{ "nome": "Vaso regado", "armas": [Vaso, Regador] },
		{ "nome": "Adubação", "armas": [Sementes, Regador] },
		{ "nome": "Poda explosiva", "armas": [Tesoura, Trepadeira] },
		{ "nome": "Lança-chamas", "armas": [Vaporizador, Isqueiro] },
		{ "nome": "Selva de fumaça", "armas": [Trepadeira, Cachimbo] },
		{ "nome": "Vaso adubado", "armas": [Vaso, Folha] },
		{ "nome": "Pólen fluorescente", "armas": [Polen, QuantumBoard] },
		{ "nome": "Estufa portátil", "armas": [QuantumBoard, Regador] },
		{ "nome": "Primavera", "armas": [Polen, Ventilador] },
		{ "nome": "Bandeja empoeirada", "armas": [Bandeja, Polen] },
		{ "nome": "Bola elétrica", "armas": [Bingo, Gambiarra] },
		{ "nome": "Skate em brasa", "armas": [Shape, Isqueiro] },
		{ "nome": "Fininho aceso", "armas": [Fininho, Isqueiro] },
		{ "nome": "Onda de corte", "armas": [Fininho, Ventilador] },
	]


## Armas que somem e viram outra quando todas chegam ao nível máximo.
static func fusoes() -> Array[Dictionary]:
	return [
		{ "armas": [Folha, Isqueiro], "vira": FolhaEmChamas },
		{ "armas": [Folha, Dichavador], "vira": Trituradora },
	]


## Dica do cartão: com quem esta arma se funde, ou vazio.
static func dica_de_fusao(tipo: Script) -> String:
	if tipo == Folha:
		return "No máximo, com o Isqueiro ou o Dichavador: vira outra arma!"
	if tipo == Isqueiro or tipo == Dichavador:
		return "No máximo, junto com a Folha: vira outra arma!"
	return ""


## Combos que passam a valer quando a arma nova se junta às atuais.
static func que_completam(nova: Script, atuais: Array[Arma]) -> Array[Dictionary]:
	return lista().filter(func(c: Dictionary) -> bool:
		return nova in c.armas and c.armas.all(func(t: Script) -> bool: return t == nova or atuais.any(func(a: Arma) -> bool: return is_instance_of(a, t))))
