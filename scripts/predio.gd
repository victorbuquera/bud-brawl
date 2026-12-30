class_name Predio
extends RefCounted
## As tabelas do prédio do dispensário: andares, salas, a árvore de melhorias de
## cada andar e o que falta para os segredos. Quem guarda tudo é o Progresso.

enum Sala { QUENTE, FRIA, SOL }

const ANDARES: Array[Dictionary] = [
	{ "nome": "Térreo", "custo": 0, "texto": "" },
	{ "nome": "1º andar", "custo": 80, "texto": "Sala quente para plantar, a prensa do Caio\ne um quartinho com sofá." },
	{ "nome": "2º andar", "custo": 600, "texto": "Sala fria, onde nasce a planta roxa,\nbancada de cruzar e uma porta trancada." },
	{ "nome": "Terraço", "custo": 1500, "texto": "Plantas no sol, festa para gente especial\ne uma antena velha." },
]
## As abas de cada andar.
const SALAS: Array[Array] = [
	[["loja", "Loja"], ["vitrine", "Vitrine"], ["alcapao", "Alçapão"], ["aquario", "Aquário"], ["arvore", "Melhorias"]],
	[["quente", "Sala quente"], ["prensa", "Prensa"], ["quarto", "Quartinho"], ["arvore", "Melhorias"]],
	[["fria", "Sala fria"], ["bancada", "Bancada"], ["porta", "Porta"], ["arvore", "Melhorias"]],
	[["sol", "Plantas"], ["festa", "Festa"], ["antena", "Antena"], ["arvore", "Melhorias"]],
]
## Dois galhos por andar. Cada melhoria pede `pede` níveis da que vem antes dela,
## e o preço, em colheita, cresce com o nível.
const ARVORES: Array[Array] = [
	[
		{ "nome": "Balcão", "nos": [
			{ "chave": "troco", "nome": "Troco certo", "texto": "+5% de ouro por entrega", "maximo": 5, "custo": 24, "pede": 0, "icone": preload("res://icones/ouro.svg") },
			{ "chave": "prateleira", "nome": "Prateleira nova", "texto": "Mais uma flor na vitrine", "maximo": 2, "custo": 60, "pede": 2, "icone": preload("res://icones/pacote.svg") },
		] },
		{ "nome": "Alçapão", "nos": [
			{ "chave": "guardado", "nome": "Bem guardado", "texto": "+10% de colheita por partida", "maximo": 5, "custo": 30, "pede": 0, "icone": preload("res://icones/folha.svg") },
			{ "chave": "fundo", "nome": "Fundo falso", "texto": "Escondido, ainda vende metade", "maximo": 1, "custo": 120, "pede": 2, "icone": preload("res://icones/bau.svg") },
		] },
	],
	[
		{ "nome": "Sala quente", "nos": [
			{ "chave": "raiz", "nome": "Raiz forte", "texto": "+8 de vida máxima", "maximo": 8, "custo": 18, "pede": 0, "icone": preload("res://icones/coracao.svg") },
			{ "chave": "calor", "nome": "Calorzinho", "texto": "Plantas crescem 10% mais rápido", "maximo": 3, "custo": 54, "pede": 2, "icone": preload("res://icones/sol.svg") },
			{ "chave": "cha", "nome": "Chá da casa", "texto": "Recupera vida aos poucos", "maximo": 3, "custo": 72, "pede": 1, "icone": preload("res://icones/cafe.svg") },
		] },
		{ "nome": "Prensa", "nos": [
			{ "chave": "prensa", "nome": "Mão pesada", "texto": "+4% de dano em tudo", "maximo": 8, "custo": 18, "pede": 0, "icone": preload("res://icones/dichavador.svg") },
			{ "chave": "rosin", "nome": "Rosin", "texto": "A prensa faz rosin, que vale mais", "maximo": 1, "custo": 60, "pede": 2, "icone": preload("res://icones/rosin.svg") },
			{ "chave": "chapa", "nome": "Chapa quente", "texto": "Armas 4% mais rápidas", "maximo": 3, "custo": 54, "pede": 1, "icone": preload("res://icones/isqueiro.svg") },
			{ "chave": "ferramenta", "nome": "Ferramenta extra", "texto": "Começa com uma arma a mais", "maximo": 1, "custo": 210, "pede": 1, "icone": preload("res://icones/estilingue.svg") },
		] },
	],
	[
		{ "nome": "Gente nova", "nos": [
			{ "chave": "cida", "nome": "Dona Cida", "texto": "Joga com o globo do bingo e mais vida", "maximo": 1, "custo": 90, "pede": 0, "icone": preload("res://icones/bingo.svg") },
			{ "chave": "ralado", "nome": "Ralado", "texto": "Joga o skate, que vai e volta", "maximo": 1, "custo": 180, "pede": 1, "icone": preload("res://icones/bumerangue.svg") },
			{ "chave": "seda", "nome": "Seda", "texto": "Corta com um fininho afiado", "maximo": 1, "custo": 320, "pede": 1, "icone": preload("res://icones/fininho.svg") },
		] },
		{ "nome": "Sementes", "nos": [
			{ "chave": "roxa", "nome": "Semente roxa", "texto": "Só nasce na sala fria", "maximo": 1, "custo": 60, "pede": 0, "icone": preload("res://icones/roxa.svg") },
			{ "chave": "vaso_frio", "nome": "Vaso gelado", "texto": "Mais um vaso na sala fria", "maximo": 2, "custo": 75, "pede": 1, "icone": preload("res://icones/vaso.svg") },
			{ "chave": "geada", "nome": "Semente Geada", "texto": "Na entrega: trava a horda", "maximo": 1, "custo": 135, "pede": 1, "icone": preload("res://icones/geada.svg") },
		] },
	],
	[
		{ "nome": "Céu aberto", "nos": [
			{ "chave": "vento", "nome": "Vento a favor", "texto": "Anda 2% mais rápido", "maximo": 5, "custo": 30, "pede": 0, "icone": preload("res://icones/ventilador.svg") },
			{ "chave": "vaso_sol", "nome": "Vaso ao sol", "texto": "Mais um vaso no terraço", "maximo": 2, "custo": 75, "pede": 2, "icone": preload("res://icones/vaso.svg") },
		] },
		{ "nome": "Festa", "nos": [
			{ "chave": "convite", "nome": "Lista VIP", "texto": "A festa paga 15% a mais", "maximo": 4, "custo": 36, "pede": 0, "icone": preload("res://icones/estrela.svg") },
			{ "chave": "fama", "nome": "Boca a boca", "texto": "+1 de colheita por entrega", "maximo": 3, "custo": 60, "pede": 2, "icone": preload("res://icones/violao.svg") },
		] },
	],
]

## Uma parte do que se colhe na partida fica guardada, ganhando ou perdendo.
const PARTE_DA_COLHEITA := 0.1
const COLHEITA_POR_ENTREGA := 2

const VAGAS := 3
## Barato, justo e caro: quanto se cobra e de quantos em quantos segundos vende.
const PRECOS: Array[Dictionary] = [
	{ "nome": "Barato", "vezes": 0.7, "espera": 25.0 },
	{ "nome": "Justo", "vezes": 1.0, "espera": 45.0 },
	{ "nome": "Caro", "vezes": 1.6, "espera": 95.0 },
]
## A vistoria leva um pedaço do que estiver à vista.
const CHANCE_DA_VISTORIA := 0.35
const LEVA := 0.25
const LEVA_ATE := 6

const NO_SOL := 1.4
## Cochilar no sofá: vida a mais só na próxima partida.
const VIDA_DO_COCHILO := 10

const CONVIDADOS: Array[Dictionary] = [
	{ "nome": "Vó Nair do Bingo", "fala": "As meninas subiram quatro andares por isso, hein?" },
	{ "nome": "DJ Neblina", "fala": "Trouxe a caixa de som. E a fome." },
	{ "nome": "Seu Onofre, o crítico", "fala": "Dou nota de zero a dez. Nunca dei dez." },
	{ "nome": "A banda do porão", "fala": "A gente toca três músicas. São a mesma." },
	{ "nome": "Doutora Lurdes", "fala": "É para uma pesquisa. Séria. Pode caprichar." },
]
const FLORES_DA_FESTA := 3
const COLHEITA_DA_FESTA := 8

## As duas primeiras estão largadas na cidade; as outras, com os vizinhos.
const PECAS: Array[Dictionary] = [
	{ "nome": "Haste torta", "onde": "Alguém jogou fora: procure na reciclagem", "icone": preload("res://icones/antena.svg") },
	{ "nome": "Bobina de cobre", "onde": "Caiu perto da caixa d'água", "icone": preload("res://icones/antena.svg") },
	{ "nome": "Cabo comprido", "onde": "O Zé Bota tem um para vender", "icone": preload("res://icones/antena.svg") },
	{ "nome": "Válvula de rádio", "onde": "Dona Cida guarda uma para freguês antigo", "icone": preload("res://icones/antena.svg") },
]
const PECAS_NA_CIDADE := 2
const CABO := 2
const VALVULA := 3
const PRECO_DO_CABO := 80
const PEDIDOS_DA_VALVULA := 2

const BILHETE := "\"Se você achou isto, a loja agora é sua.\nGuardei o melhor atrás da porta de cima.\nPrimeiro, onde se descansa. Depois, onde\nse mistura. Por último, onde se vê o céu.\""
## Andar e sala de cada pista, na ordem do cadeado, e como ela aparece.
const PISTAS: Array[Dictionary] = [
	{ "sala": "quarto", "botao": "Olhar embaixo do sofá", "achou": "Riscado na madeira do sofá: %s" },
	{ "sala": "bancada", "botao": "Olhar atrás da bancada", "achou": "Pintado atrás da bancada: %s" },
	{ "sala": "antena", "botao": "Olhar o pé da antena", "achou": "Raspado no pé da antena: %s" },
]

const LETRAS := 18
const NOME_DA_LOJA := "Dispensário do Bud"
const NOME_DO_CACHORRO := "Caramelo"

## Quem sai para a rua. A chave é a da árvore; o Bud já vem com o prédio.
static var TURMA: Array[Dictionary] = [
	{ "chave": "", "nome": "Bud", "texto": "Estilingue na mão e chinelo no pé.", "vida": 0, "passo": 1.0, "arma": Estilingue },
	{ "chave": "cida", "nome": "Dona Cida", "texto": "Globo do Bingo: bolinhas que quicam de um em um.\n+30 de vida, passo 8% mais lento.", "vida": 30, "passo": 0.92, "arma": Bingo,
		"modelo": preload("res://modelos/personagem/freguesa.gltf"), "cores": { "Skin": "c98660", "Pants": "7a5cb5", "Shirt": "ffb3c7", "Detail": "e8505b", "Belt": "5b3a29", "Face": Vizinho.OLHOS, "Hair": "e4e0ea" } },
	{ "chave": "ralado", "nome": "Ralado", "texto": "Skate Bumerangue: atropela na ida e na volta.\nPasso 12% mais rápido, -20 de vida.", "vida": -20, "passo": 1.12, "arma": Shape,
		"modelo": preload("res://modelos/personagem/ciclista.gltf"), "cores": { "Skin": "c98660", "Pants": "6b6f55", "Shirt": "ff7a2f", "Detail": "ffd23f", "Belt": "2b2636", "Face": Vizinho.OLHOS, "Hair": "d9b25a" } },
	{ "chave": "seda", "nome": "Seda", "texto": "Fininho: três cortes em sequência e golpes especiais.\n+10 de vida, passo 6% mais rápido.", "vida": 10, "passo": 1.06, "arma": Fininho,
		"modelo": preload("res://modelos/personagem/casual.gltf"), "cores": { "Skin": "c98660", "Pants": "2a2e3a", "Shirt": "4c586e", "Belt": "1d2028", "Face": Vizinho.OLHOS, "Hair": "2b2636" },
		"roupa": { "mascara": "1d2028", "Torso": "4c586e", "UpperArm": "4c586e", "LowerArm": "4c586e", "UpperLeg": "2a2e3a", "LowerLeg": "2a2e3a", "Foot": "1d2028" } },
]


static func no(chave: String) -> Dictionary:
	for andar in ARVORES:
		for galho: Dictionary in andar:
			for n: Dictionary in galho.nos:
				if n.chave == chave:
					return n
	return {}


## A melhoria que vem antes desta no mesmo galho; vazio na primeira.
static func antes_de(chave: String) -> Dictionary:
	for andar in ARVORES:
		for galho: Dictionary in andar:
			for i in range(1, galho.nos.size()):
				if galho.nos[i].chave == chave:
					return galho.nos[i - 1]
	return {}


static func andar_de(chave: String) -> int:
	for i in ARVORES.size():
		for galho: Dictionary in ARVORES[i]:
			if galho.nos.any(func(n: Dictionary) -> bool: return n.chave == chave):
				return i
	return 0


## Nome digitado: sem quebra de linha, sem espaço sobrando e curto.
static func limpar_nome(texto: String, padrao: String) -> String:
	var limpo := " ".join(texto.replace("\n", " ").replace("\t", " ").split(" ", false)).left(LETRAS).strip_edges()
	return padrao if limpo == "" else limpo
