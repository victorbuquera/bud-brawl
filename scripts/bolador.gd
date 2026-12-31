class_name Bolador
extends RefCounted
## O planejador de builds do Highphone: que poderes se pode marcar, que combos o
## plano fecha e quanto ele pesa no sorteio das cartas. O plano é uma lista de
## chaves em `Progresso.cidade.celular.plano`.

## A arma do personagem ocupa um lugar dos `Principal.MAXIMO_DE_ARMAS`.
const CABEM := Principal.MAXIMO_DE_ARMAS - 1
## Peso, no sorteio, das cartas do plano que ainda faltam, por nível do aplicativo.
const PESO: Array[float] = [1.0, 1.1, 1.2, 1.3]
const COR_PLANTA := Color("7fe06f")
const COR_FUMO := Color("ff9a4d")
const COR_FERRAMENTA := Color("5fd0ff")


## Os poderes pela chave: é ela que fica gravada, não a posição.
static func poderes() -> Dictionary:
	return {
		"folha": [Folha, COR_PLANTA], "vaso": [Vaso, COR_PLANTA], "sementes": [Sementes, COR_PLANTA], "trepadeira": [Trepadeira, COR_PLANTA],
		"polen": [Polen, COR_PLANTA], "isqueiro": [Isqueiro, COR_FUMO], "cachimbo": [Cachimbo, COR_FUMO], "vaporizador": [Vaporizador, COR_FUMO],
		"bastao": [Bastao, COR_FUMO], "tesoura": [Tesoura, COR_FERRAMENTA], "dichavador": [Dichavador, COR_FERRAMENTA], "bandeja": [Bandeja, COR_FERRAMENTA],
		"regador": [Regador, COR_FERRAMENTA], "ventilador": [Ventilador, COR_FERRAMENTA], "gambiarra": [Gambiarra, COR_FERRAMENTA], "quantum": [QuantumBoard, COR_FERRAMENTA],
	}


static func conferir(plano: Array) -> Array:
	var todos := poderes()
	var bons := []
	for chave: Variant in plano:
		if chave is String and todos.has(chave) and chave not in bons and bons.size() < CABEM:
			bons.append(chave)
	return bons


static func tipos(plano: Array) -> Array:
	var todos := poderes()
	return plano.map(func(chave: String) -> Script: return todos[chave][0])


## O que passa a valer com tudo na mão, contando a arma do personagem.
static func combos(plano: Array, principal: Script) -> Array[Dictionary]:
	var na_mao := tipos(plano) + [principal]
	return Combos.lista().filter(func(c: Dictionary) -> bool: return c.armas.all(func(t: Script) -> bool: return t in na_mao))


static func fusoes(plano: Array) -> Array[Dictionary]:
	var na_mao := tipos(plano)
	return Combos.fusoes().filter(func(f: Dictionary) -> bool: return f.armas.all(func(t: Script) -> bool: return t in na_mao))


## Embaralha: a carta que está no plano tem `peso` vezes a chance de sair antes.
static func embaralhar(cartas: Array[Dictionary], peso: float) -> void:
	for i in cartas.size():
		cartas[i]["_sorte"] = pow(randf(), 1.0 / (peso if cartas[i].get("plano", false) else 1.0))
	cartas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a._sorte > b._sorte)
	for c in cartas:
		c.erase("_sorte")


## O que cada combo faz, numa linha. Os números estão no REGRAS.md.
const EFEITOS := {
	"Nuvem explosiva": "A chama explode a nuvem.",
	"Fumacê": "O vento aumenta a nuvem e a divide em três.",
	"Bastão em brasa": "O golpe queima e solta labaredas.",
	"Choque molhado": "O raio dá o dobro em quem está molhado.",
	"Nuvem carregada": "Cada nuvem solta raios.",
	"Vaso regado": "O vaso atira mais rápido.",
	"Adubação": "As mudas crescem mais rápido e atiram em dobro.",
	"Poda explosiva": "Cortar um galho solta folhas afiadas.",
	"Lança-chamas": "O vapor vira fogo e vai mais longe.",
	"Selva de fumaça": "Galho na fumaça dura mais e fere mais.",
	"Vaso adubado": "Com a Folha perto, o vaso atira em dobro.",
	"Pólen fluorescente": "O pólen fere mais que o dobro.",
	"Estufa portátil": "Dentro da luz, o Bud recupera vida.",
	"Primavera": "A nuvem de pólen fica maior.",
	"Bandeja empoeirada": "A bandejada deixa todos tontos.",
	"Bola elétrica": "A bolinha solta um raio onde bate.",
	"Skate em brasa": "O skate queima quem atropela.",
	"Fininho aceso": "Os cortes põem fogo.",
	"Onda de corte": "O terceiro golpe manda um corte para a frente.",
}
