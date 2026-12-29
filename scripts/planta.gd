class_name Planta
extends RefCounted
## Desenhos de maconha usados em todas as plantas do jogo.

const CLARO := Color("5cc94e")
const ESCURO := Color("2f9147")
const DEDOS: Array[Vector2] = [Vector2(0, 1.0), Vector2(0.5, 0.9), Vector2(-0.5, 0.9), Vector2(1.0, 0.68), Vector2(-1.0, 0.68), Vector2(1.6, 0.4), Vector2(-1.6, 0.4)]


## Folha de sete dedos: nasce na origem, aponta para +Z e cai na ponta.
static func folha(m: Malha, tamanho: float, claro := CLARO, escuro := ESCURO) -> void:
	for dedo in DEDOS:
		var frente := Vector3(sin(dedo.x), 0, cos(dedo.x)) * tamanho * dedo.y
		var lado := Vector3(frente.z, 0, -frente.x) * 0.14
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
static func saia(m: Malha, altura: float, tamanho: float, quantas: int, queda: float, giro := 0.0) -> void:
	var antes := m.transformacao
	for i in quantas:
		m.transformacao = antes * Transform3D(Basis(Vector3.UP, giro + TAU * i / quantas) * Basis(Vector3.RIGHT, queda), Vector3(0, altura, 0))
		m.transformacao = m.transformacao * Transform3D(Basis.IDENTITY, Vector3(0, 0, tamanho * 0.18))
		folha(m, tamanho)
	m.transformacao = antes


## Pé adulto, no lugar dos arbustos da cidade.
static func pe(m: Malha) -> void:
	m.vara(Vector3.ZERO, Vector3(0, 1.3, 0), 0.07, 0.04, 5, ESCURO)
	saia(m, 0.3, 0.72, 5, 0.1)
	saia(m, 0.65, 0.6, 5, -0.1, 0.6)
	saia(m, 1.0, 0.42, 4, -0.3, 0.2)
	var antes := m.transformacao
	m.transformacao = antes * Transform3D(Basis.IDENTITY, Vector3(0, 1.05, 0))
	flor(m, 0.24, 0.42)
	m.transformacao = antes


static func muda(m: Malha) -> void:
	m.disco(0.3, 0.03, 8, Color("5a3a28"))
	m.vara(Vector3.ZERO, Vector3(0, 0.5, 0), 0.05, 0.04, 5, ESCURO)
	saia(m, 0.22, 0.5, 4, -0.15)
	var antes := m.transformacao
	m.transformacao = antes * Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0))
	flor(m, 0.19, 0.26)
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
