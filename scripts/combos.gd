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


## As contas do cartão, em ícones: com quem esta arma se funde e no que vira.
static func contas_de_fusao(tipo: Script) -> Array[Dictionary]:
	var contas: Array[Dictionary] = []
	for f in fusoes():
		if tipo in f.armas:
			contas.append({ "com": icone_de(f.armas[1 - f.armas.find(tipo)]), "vira": icone_de(f.vira) })
	return contas


static func icone_de(tipo: Script) -> Texture2D:
	var a: Arma = tipo.new()
	var desenho := a.icone()
	a.free()
	return desenho


## Combos que passam a valer quando a arma nova se junta às atuais.
static func que_completam(nova: Script, atuais: Array[Arma]) -> Array[Dictionary]:
	return lista().filter(func(c: Dictionary) -> bool:
		return nova in c.armas and c.armas.all(func(t: Script) -> bool: return t == nova or atuais.any(func(a: Arma) -> bool: return is_instance_of(a, t))))
