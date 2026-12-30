class_name Moradores
extends RefCounted
## A ficha dos seis moradores combinados com o Victor: o que cada um é, onde
## passa o dia, do que gosta e com quem se relaciona. Por enquanto dizem só a `fala`:
## a aparência já foi aprovada; faltam as cenas, os corações e os presentes.
## A Dona Cida já é vizinha e mantém a aparência que tem em `Predio.TURMA`.

## `rotina` segue a ordem de Clima.Parte (manhã, tarde, noite). Os lugares são
## nomes, não pontos do mapa: "bar" ainda não existe na cidade.
const GENTE: Array[Dictionary] = [
	{ "chave": "cida", "nome": "Dona Cida", "quem": "Da feira; organiza as festas das estações.",
		"rotina": ["na feira", "no portão de casa", "em casa, vendo novela"],
		"ama": "flores", "odeia": "barulho" },
	{ "chave": "tiao", "nome": "Tião", "quem": "Pescador; ensina os peixes de cada época.",
		"rotina": ["no lago", "no lago", "no bar"],
		"fala": "Peixe não tem pressa. Eu também não.",
		"ama": "isca boa", "odeia": "pressa",
		"modelo": preload("res://modelos/personagem/casual.gltf"),
		"cores": { "Skin": "8a5638", "Shirt": "6b8f3a", "Pants": "8a7a52", "Belt": "3a2a20", "Face": Vizinho.OLHOS, "Hair": "b9b4bd" } },
	{ "chave": "nina", "nome": "Nina", "quem": "Grafiteira; os desenhos dela têm pistas da Ordem da Brisa.",
		"rotina": ["dormindo", "na praça", "grafitando"],
		"fala": "Se minha vó perguntar, você não me viu de spray.",
		"ama": "tinta spray", "odeia": "bronca",
		"modelo": preload("res://modelos/personagem/freguesa.gltf"),
		"cores": { "Skin": "c98660", "Pants": "2b2636", "Shirt": "7a4fd0", "Detail": "5fd0ff", "Belt": "2b2636", "Face": Vizinho.OLHOS, "Hair": "e05aa0" } },
	{ "chave": "arlindo", "nome": "Seu Arlindo", "quem": "Viúvo, dono do bar; sabe as histórias do bairro.",
		"rotina": ["arrumando o bar", "no balcão do bar", "no balcão do bar"],
		"fala": "Senta. Fiado não tem, história tem.",
		"ama": "peixe fresco", "odeia": "fiado",
		"modelo": preload("res://modelos/personagem/engravatado.gltf"),
		"cores": { "Skin": "e0a27a", "Black": "4b3b34", "Belt": "2b2636", "Shirt": "f4ead2", "Details": "a8323e", "Face": Vizinho.OLHOS, "Hair": "8d8894" } },
	{ "chave": "duda", "nome": "Duda", "quem": "Entregadora de moto; espalha os recados.",
		"rotina": ["fazendo entregas", "fazendo entregas", "na praça, com a Nina"],
		"fala": "Se for recado, eu levo. Se for café, eu aceito.",
		"ama": "café", "odeia": "trânsito",
		"modelo": preload("res://modelos/personagem/freguesa.gltf"),
		"cores": { "Skin": "7a4e34", "Pants": "2b2636", "Shirt": "e8505b", "Detail": "fff4ec", "Belt": "2b2636", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" } },
	{ "chave": "osvaldo", "nome": "Professor Osvaldo", "quem": "Aposentado, entende de plantas raras e desconfia da Ordem.",
		"rotina": ["no jardim", "na feira", "no bar, com o Tonho"],
		"fala": "Cuidado onde pisa. Essa muda é mais velha que você.",
		"ama": "sementes raras", "odeia": "plantas pisadas",
		"modelo": preload("res://modelos/personagem/engravatado.gltf"),
		"cores": { "Skin": "f0bf9a", "Black": "6b7a5a", "Belt": "5b3a29", "Shirt": "fff4ec", "Details": "8a5530", "Face": Vizinho.OLHOS, "Hair": "eeeaf2" } },
]

## Quem, com quem, o quê. A Cida não sabe que a Nina grafita.
const RELACOES: Array[Array] = [
	["nina", "cida", "é neta; esconde dela os grafites"],
	["duda", "nina", "é a melhor amiga e guarda o segredo"],
	["tiao", "arlindo", "são rivais de pesca"],
	["osvaldo", "cida", "gosta dela"],
]


## Onde cada um fica de manhã, à tarde e à noite. `FORA` é quem está em casa,
## dormindo ou entregando: não aparece na cidade. O lugar da Dona Cida no
## portão é o de `Passeio.LUGARES`.
const FORA := Vector3.ZERO
const PONTOS := {
	"cida": [Vector3(-10.6, 0, 33.6), Vector3(7.4, 0, -26.6), FORA],
	"tiao": [Vector3(6.6, 0, 50.4), Vector3(6.6, 0, 50.4), Vector3(-10.6, 0, -31.5)],
	"nina": [FORA, Vector3(-13.6, 0, 13.6), Vector3(-13.6, 0, 13.6)],
	"arlindo": [Vector3(-12.8, 0, -31.6), Vector3(-12.8, 0, -31.6), Vector3(-12.8, 0, -31.6)],
	"duda": [FORA, FORA, Vector3(-12.2, 0, 14.0)],
	"osvaldo": [Vector3(32.8, 0, -10.4), Vector3(-9.2, 0, 33.6), Vector3(-6.9, 0, -28.4)],
}


## Para onde vão, à noite, os vizinhos que já moravam na cidade. De dia ficam
## onde sempre estiveram. Seu Tonho joga xadrez no bar.
const NOITE := {
	"ze": Vector3(-10.5, 0, -29.0),
	"caio": FORA,
	"tonho": Vector3(-8.4, 0, -30.9),
	"lila": Vector3(-7.0, 0, 13.6),
}
## Em cima de qual mesa do bar fica o tabuleiro.
const XADREZ := Vector3(-8.6, 0.84, -29.8)


## O tabuleiro do Seu Tonho, com uma partida pela metade.
static func xadrez() -> ArrayMesh:
	var m := Malha.new()
	m.caixa(Vector3(0, 0.02, 0), Vector3(0.9, 0.04, 0.9), Color("5a3424"))
	for i in 8:
		for k in 8:
			m.caixa(Vector3(-0.35 + i * 0.1, 0.045, -0.35 + k * 0.1), Vector3(0.1, 0.01, 0.1), Color("f4ead2") if (i + k) % 2 else Color("3a2a20"))
	for par: Array in [[1, 0, true], [4, 0, true], [6, 1, true], [2, 2, true], [5, 3, true], [3, 4, false], [1, 5, false], [6, 6, false], [4, 7, false], [2, 7, false]]:
		var p := Vector3(-0.35 + par[0] * 0.1, 0.05, -0.35 + par[1] * 0.1)
		var cor := Color("fff4ec") if par[2] else Color("2b2636")
		m.vara(p, p + Vector3(0, 0.13, 0), 0.04, 0.018, 6, cor)
		m.bola(p + Vector3(0, 0.15, 0), Vector3.ONE * 0.027, 6, 4, cor)
	return m.pronta()


## O que cada um usa na cabeça, para `Vizinho.na_cabeca()`. Nulo se não usa nada.
static func enfeite(chave: String) -> ArrayMesh:
	var m := Malha.new()
	match chave:
		"tiao":
			# Chapéu de pescador e barba.
			m.vara(Vector3(0, 0.95, 0), Vector3(0, 1.02, 0), 0.98, 0.82, 14, Color("c7b27a"))
			m.vara(Vector3(0, 1.02, 0), Vector3(0, 1.38, 0), 0.72, 0.52, 14, Color("d8c48c"))
			m.bola(Vector3(0, 0.04, 0.52), Vector3(0.46, 0.22, 0.2), 10, 6, Color("cfcad3"))
		"nina":
			# Dois coques.
			for lado: float in [-1.0, 1.0]:
				m.bola(Vector3(lado * 0.46, 0.98, -0.12), Vector3(0.3, 0.3, 0.3), 10, 6, Color("e05aa0"))
		"arlindo":
			# Bigode grosso e sobrancelhas.
			for lado: float in [-1.0, 1.0]:
				m.bola(Vector3(lado * 0.19, 0.24, 0.64), Vector3(0.26, 0.12, 0.12), 8, 5, Color("9a95a0"))
				m.caixa(Vector3(lado * 0.27, 0.68, 0.66), Vector3(0.25, 0.07, 0.08), Color("8d8894"))
		"duda":
			# Óculos de moto erguidos na testa.
			m.vara(Vector3(-0.1, 0.9, 0.72), Vector3(0.1, 0.9, 0.72), 0.04, 0.04, 6, Color("2b2636"))
			for lado: float in [-1.0, 1.0]:
				m.bola(Vector3(lado * 0.25, 0.9, 0.68), Vector3(0.21, 0.16, 0.1), 10, 6, Color("2b2636"))
				m.bola(Vector3(lado * 0.25, 0.9, 0.75), Vector3(0.15, 0.11, 0.06), 10, 6, Color("5fd0ff"))
		"osvaldo":
			# Óculos quadrados e barba branca.
			for lado: float in [-1.0, 1.0]:
				for y: float in [0.38, 0.62]:
					m.caixa(Vector3(lado * 0.28, y, 0.7), Vector3(0.38, 0.05, 0.05), Color("5b3a29"))
				for x: float in [-0.18, 0.18]:
					m.caixa(Vector3(lado * 0.28 + x, 0.5, 0.7), Vector3(0.05, 0.28, 0.05), Color("5b3a29"))
			m.caixa(Vector3(0, 0.52, 0.7), Vector3(0.2, 0.05, 0.05), Color("5b3a29"))
			m.bola(Vector3(0, 0.02, 0.5), Vector3(0.36, 0.26, 0.2), 10, 6, Color("eeeaf2"))
		_:
			return null
	return m.pronta()
