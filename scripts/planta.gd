class_name Planta
extends RefCounted
## Desenhos de maconha usados em todas as plantas do jogo.

const CLARO := Color("5cc94e")
const ESCURO := Color("2f9147")
## Jeito de cada Progresso.Flor: cores, largura e número de dedos da folha,
## altura do caule e rodas de folhas (altura, tamanho, quantas, queda).
const JEITOS: Array[Dictionary] = [
	{ "claro": CLARO, "escuro": ESCURO, "largo": 0.14, "dedos": 7, "caule": 0.95, "grosso": 0.07, "saias": [[0.2, 0.62, 5, 0.0], [0.5, 0.5, 5, -0.2]] },
	# Indica: baixa, cheia, folha larga e escura.
	{ "claro": Color("3f8f56"), "escuro": Color("23593f"), "largo": 0.25, "dedos": 5, "caule": 0.6, "grosso": 0.1, "saias": [[0.12, 0.78, 6, 0.12], [0.3, 0.68, 6, -0.1], [0.48, 0.5, 5, -0.4]] },
	# Sativa: alta e magra, de dedos finos.
	{ "claro": Color("93d65c"), "escuro": Color("5fae3f"), "largo": 0.07, "dedos": 7, "caule": 1.2, "grosso": 0.05, "saias": [[0.25, 0.62, 4, 0.2], [0.55, 0.55, 4, 0.05], [0.85, 0.44, 4, -0.15], [1.08, 0.3, 4, -0.45]] },
	# Meio a Meio: cada metade da folha puxa a um dos pais.
	{ "claro": Color("8fd64a"), "escuro": Color("7a4fc0"), "largo": 0.17, "dedos": 7, "caule": 0.85, "grosso": 0.07, "saias": [[0.2, 0.66, 5, 0.0], [0.5, 0.54, 5, -0.2]] },
	# Colo de Vó: redonda e caída, como um abajur.
	{ "claro": Color("86cfb4"), "escuro": Color("4f9a88"), "largo": 0.21, "dedos": 5, "caule": 0.75, "grosso": 0.08, "saias": [[0.35, 0.66, 6, 0.55], [0.62, 0.55, 6, 0.3]] },
	# Puxa-Papo: três braços abertos, de folhas para cima.
	{ "claro": Color("3fc79a"), "escuro": Color("1f7f78"), "largo": 0.12, "dedos": 5, "caule": 0.55, "grosso": 0.07, "saias": [[0.15, 0.6, 5, -0.35], [0.4, 0.46, 5, -0.7]] },
	# Roxinha: até a folha é roxa.
	{ "claro": Color("9a4fc4"), "escuro": Color("5a2a86"), "largo": 0.16, "dedos": 7, "caule": 0.8, "grosso": 0.08, "saias": [[0.15, 0.72, 6, 0.05], [0.42, 0.58, 6, -0.2], [0.66, 0.4, 5, -0.5]] },
	# Geada: folha azulada e dura, espetada para cima.
	{ "claro": Color("a9e4f2"), "escuro": Color("4f9fc0"), "largo": 0.1, "dedos": 5, "caule": 0.9, "grosso": 0.07, "saias": [[0.2, 0.62, 5, -0.45], [0.5, 0.52, 5, -0.7]] },
	# Herança: velha de casa, caule grosso e folha dourada.
	{ "claro": Color("d8c24a"), "escuro": Color("6f8f2f"), "largo": 0.2, "dedos": 7, "caule": 0.95, "grosso": 0.14, "saias": [[0.25, 0.76, 6, 0.25], [0.55, 0.62, 6, 0.0], [0.8, 0.42, 5, -0.35]] },
]
const FLORES: Array[Color] = [Color("7cc95a"), Color("8f66dc"), Color("c8f04a"), Color("ffd84a"), Color("ff8fc0"), Color("4fd0c0"), Color("d23fd0"), Color("e6f8ff"), Color("ffc21f")]
const DEDOS: Array[Vector2] = [Vector2(0, 1.0), Vector2(0.5, 0.9), Vector2(-0.5, 0.9), Vector2(1.0, 0.68), Vector2(-1.0, 0.68), Vector2(1.6, 0.4), Vector2(-1.6, 0.4)]


## Folha de sete dedos: nasce na origem, aponta para +Z e cai na ponta.
static func folha(m: Malha, tamanho: float, claro := CLARO, escuro := ESCURO, largo := 0.14, dedos := 7) -> void:
	for dedo: Vector2 in DEDOS.slice(0, dedos):
		var frente := Vector3(sin(dedo.x), 0, cos(dedo.x)) * tamanho * dedo.y
		var lado := Vector3(frente.z, 0, -frente.x) * largo
		var meio := frente * 0.5 + Vector3.UP * tamanho * 0.1
		var ponta := frente + Vector3.DOWN * tamanho * 0.12
		for s: float in [-1.0, 1.0]:
			var borda := frente * 0.45 + lado * s
			var cor := claro if s > 0.0 else escuro
			for fora: Vector3 in [Vector3.UP, Vector3.DOWN]:
				m.triangulo(Vector3.ZERO, borda, meio, fora, cor)
				m.triangulo(meio, borda, ponta, fora, cor)


## Flor em cone, com os pelinhos laranja.
static func flor(m: Malha, raio: float, altura: float, cor := Color("7cc95a")) -> void:
	for j in 3:
		var parte := j / 3.0
		var largo := raio * (1.0 - parte * 0.55)
		for i in 5:
			var a := TAU * (i + 0.5 * (j % 2)) / 5.0
			var onde := Vector3(cos(a) * largo * 0.6, altura * parte + raio * 0.4, sin(a) * largo * 0.6)
			m.bola(onde, Vector3.ONE * largo * 0.6, 5, 3, cor if (i + j) % 2 else cor.darkened(0.15))
			if i % 2 == 0:
				m.vara(onde, onde * Vector3(1.9, 1.0, 1.9) + Vector3.UP * raio * 0.35, raio * 0.07, raio * 0.03, 3, Color("ff9a3d"))
	m.bola(Vector3(0, altura, 0), Vector3(raio * 0.42, raio * 0.6, raio * 0.42), 5, 3, cor.lightened(0.12))


## Roda de folhas em volta do caule.
static func saia(m: Malha, altura: float, tamanho: float, quantas: int, queda: float, giro := 0.0, qual := 0) -> void:
	var antes := m.transformacao
	for i in quantas:
		m.transformacao = antes * Transform3D(Basis(Vector3.UP, giro + TAU * i / quantas) * Basis(Vector3.RIGHT, queda), Vector3(0, altura, 0))
		m.transformacao = m.transformacao * Transform3D(Basis.IDENTITY, Vector3(0, 0, tamanho * 0.18))
		folha_de(m, tamanho, qual)
	m.transformacao = antes


static func folha_de(m: Malha, tamanho: float, qual: int) -> void:
	var j := JEITOS[qual]
	folha(m, tamanho, j.claro, j.escuro, j.largo, j.dedos)


## A flor de cada espécie, nascendo em `pe`; cabe em 0,6 de altura por `escala`.
static func florada(m: Malha, qual: int, pe: Vector3, escala: float) -> void:
	var antes := m.transformacao
	var em := func(p: Vector3, tamanho := 1.0) -> void: m.transformacao = antes * Transform3D(Basis.from_scale(Vector3.ONE * escala * tamanho), pe + p * escala)
	var cor := FLORES[qual]
	var escuro: Color = JEITOS[qual].escuro
	em.call(Vector3.ZERO)
	match qual:
		Progresso.Flor.INDICA:
			for i in 4:
				var a := TAU * i / 4.0 + 0.4
				em.call(Vector3(cos(a) * 0.3, -0.12, sin(a) * 0.3))
				flor(m, 0.15, 0.16, cor.darkened(0.12))
			em.call(Vector3.ZERO)
			flor(m, 0.31, 0.3, cor)
		Progresso.Flor.SATIVA:
			for i in 7:
				var largo := 0.15 * (1.0 - 0.1 * i)
				for k in 3:
					var a := TAU * k / 3.0 + i * 1.0
					var onde := Vector3(cos(a) * largo * 0.6, 0.075 * i, sin(a) * largo * 0.6)
					m.bola(onde, Vector3(largo, largo * 1.15, largo) * 0.6, 5, 3, cor if (i + k) % 2 else cor.darkened(0.14))
					if k == i % 3:
						m.vara(onde, onde + Vector3(cos(a), 0.7, sin(a)) * 0.15, 0.014, 0.006, 3, Color("ff8a2a"))
			m.bola(Vector3(0, 0.53, 0), Vector3(0.045, 0.07, 0.045), 5, 3, cor.lightened(0.2))
		Progresso.Flor.MEIO_A_MEIO:
			for lado: float in [-1.0, 1.0]:
				em.call(Vector3.ZERO)
				m.vara(Vector3(0, -0.12, 0), Vector3(lado * 0.2, 0.08, 0), 0.04, 0.035, 5, escuro)
				em.call(Vector3(lado * 0.2, 0.06, 0))
				flor(m, 0.18, 0.32, cor if lado < 0.0 else Color("9a63e0"))
		Progresso.Flor.COLO_DE_VO:
			# Pompons de crochê.
			for p: Vector3 in [Vector3(0, 0.3, 0), Vector3(0.26, 0.1, 0.08), Vector3(-0.25, 0.12, 0.1), Vector3(0.04, 0.08, -0.26), Vector3(0.02, 0.04, 0.28)]:
				m.vara(Vector3(0, -0.1, 0), p, 0.03, 0.025, 4, escuro)
				var r := 0.19 if p.x == 0.0 else 0.145
				m.bola(p, Vector3.ONE * r, 9, 6, cor)
				for k in 5:
					var a := TAU * k / 5.0
					m.bola(p + Vector3(cos(a), 0.35, sin(a)) * r * 0.82, Vector3.ONE * r * 0.3, 5, 3, cor.lightened(0.45))
				m.bola(p + Vector3(0, r * 0.9, 0), Vector3.ONE * r * 0.35, 5, 3, Color("fff2b0"))
		Progresso.Flor.PUXA_PAPO:
			for i in 3:
				var a := TAU * i / 3.0 + PI / 6.0
				var ponta := Vector3(cos(a) * 0.36, 0.2, sin(a) * 0.36)
				em.call(Vector3.ZERO)
				m.vara(Vector3(0, -0.14, 0), ponta, 0.045, 0.03, 5, escuro)
				em.call(ponta - Vector3(0, 0.04, 0))
				flor(m, 0.13, 0.26, cor)
			em.call(Vector3.ZERO)
			flor(m, 0.12, 0.38, cor.lightened(0.15))
		Progresso.Flor.ROXA:
			# Um cacho pesado que afina para cima, com brilho de resina.
			for i in 4:
				em.call(Vector3(0, 0.13 * i - 0.08, 0))
				flor(m, 0.3 - 0.055 * i, 0.2, cor if i % 2 else cor.darkened(0.25))
			em.call(Vector3.ZERO)
			for i in 9:
				var a := i * 2.4
				m.bola(Vector3(cos(a) * 0.27 * (1.0 - i * 0.07), i * 0.06, sin(a) * 0.27 * (1.0 - i * 0.07)), Vector3.ONE * 0.035, 4, 3, Color("ffe9ff"))
		Progresso.Flor.GEADA:
			# Pontas de gelo em volta de um miolo branco.
			m.bola(Vector3(0, 0.12, 0), Vector3(0.2, 0.24, 0.2), 7, 5, cor)
			for i in 11:
				var a := i * 2.4
				var rumo := Vector3(cos(a), 0.25 + 0.14 * i, sin(a)).normalized()
				m.vara(Vector3(0, 0.1, 0) + rumo * 0.12, Vector3(0, 0.1, 0) + rumo * 0.42, 0.06, 0.004, 4, Color("8fd8f5") if i % 2 else cor)
		Progresso.Flor.HERANCA:
			# Cinco flores douradas numa coroa e a maior no meio.
			for i in 5:
				var a := TAU * i / 5.0
				em.call(Vector3(cos(a) * 0.29, -0.04, sin(a) * 0.29))
				flor(m, 0.13, 0.2, cor.darkened(0.18))
			em.call(Vector3.ZERO)
			flor(m, 0.24, 0.46, cor)
			m.bola(Vector3(0, 0.62, 0), Vector3.ONE * 0.07, 6, 4, Color("fff4b0"))
		_:
			flor(m, 0.27, 0.4, cor)
	m.transformacao = antes


## A planta da estufa e da rua: `crescida` de 0 a 1 traz folhas e, no fim, flor.
static func especie(m: Malha, qual: int, crescida := 1.0) -> void:
	var j := JEITOS[qual]
	m.vara(Vector3.ZERO, Vector3(0, j.caule, 0), j.grosso, j.grosso * 0.6, 5, j.escuro)
	for i in j.saias.size():
		if i == 0 or crescida > 0.6 * i / (j.saias.size() - 1.0) - 0.3 * int(j.saias.size() == 2):
			var s: Array = j.saias[i]
			saia(m, s[0], s[1], s[2], s[3], 0.6 * i, qual)
	if crescida > 0.6:
		florada(m, qual, Vector3(0, j.caule - 0.12, 0), 0.63 + 0.37 * crescida)


## Pé adulto, no lugar dos arbustos da cidade.
static func pe(m: Malha, qual := 0) -> void:
	if qual > 0:
		var base := m.transformacao
		m.transformacao = base * Transform3D(Basis.from_scale(Vector3.ONE * 1.2), Vector3.ZERO)
		especie(m, qual)
		m.transformacao = base
		return
	m.vara(Vector3.ZERO, Vector3(0, 1.3, 0), 0.07, 0.04, 5, ESCURO)
	saia(m, 0.3, 0.72, 5, 0.1)
	saia(m, 0.65, 0.6, 5, -0.1, 0.6)
	saia(m, 1.0, 0.42, 4, -0.3, 0.2)
	var antes := m.transformacao
	m.transformacao = antes * Transform3D(Basis.IDENTITY, Vector3(0, 1.05, 0))
	flor(m, 0.24, 0.42)
	m.transformacao = antes


static func muda(m: Malha, qual := 0) -> void:
	m.disco(0.3, 0.03, 8, Color("5a3a28"))
	m.vara(Vector3.ZERO, Vector3(0, 0.5, 0), 0.05, 0.04, 5, JEITOS[qual].escuro)
	saia(m, 0.22, 0.5, 4, -0.15, 0.0, qual)
	var antes := m.transformacao
	m.transformacao = antes * Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0))
	flor(m, 0.19, 0.26, FLORES[qual])
	m.transformacao = antes


## Galhos que saem do chão em roda e se fecham por cima de quem está no meio.
static func galhos(m: Malha, raio: float) -> void:
	var antes := m.transformacao
	for i in 7:
		m.transformacao = antes * Transform3D(Basis(Vector3.UP, TAU * i / 7.0), Vector3.ZERO)
		var pontos: Array[Vector3] = [Vector3(0, -0.1, raio), Vector3(0.2, 0.5, raio * 0.95), Vector3(0, 0.95, raio * 0.6), Vector3(-0.25, 0.8, raio * 0.25)]
		for k in 3:
			m.vara(pontos[k], pontos[k + 1], 0.09 - 0.02 * k, 0.07 - 0.02 * k, 5, ESCURO if k % 2 else Color("3f7a35"))
		var roda := m.transformacao
		for k in [1, 2, 3]:
			m.transformacao = roda * Transform3D(Basis(Vector3.UP, k * 2.1 + i), pontos[k])
			folha(m, 0.5 - 0.05 * k)
	m.transformacao = antes


## Folhinha que voa girando quando a tesoura corta um galho.
static func lamina() -> ArrayMesh:
	var m := Malha.new()
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.2))
	folha(m, 0.55, Color("a8f07a"), Color("4fb84a"))
	return m.pronta()
