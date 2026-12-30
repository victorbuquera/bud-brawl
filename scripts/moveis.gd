class_name Moveis
extends RefCounted
## O que cada melhoria põe no dispensário. Todo nível acrescenta alguma coisa, e
## o último traz a peça dourada.

const LUGARES := {
	"vida": [Vector3(-4.0, 0, -1.5), 0.12],
	"dano": [Vector3(-4.1, 0, 1.5), 0.15],
	"passo": [Vector3(4.1, 0, -1.7), -0.12],
	"entrega": [Vector3(4.15, 0, 1.4), -0.15],
	"esquiva": [Vector3(-0.9, 0, 1.75), 0.0],
	"chance": [Vector3(0.45, 1.33, 0.85), 0.0],
	"troca": [Vector3(1.55, 0, 1.75), -0.08],
}
const MADEIRA := Color("b9794a")
const METAL := Color("b9c6d6")
const ESCURO := Color("2c2440")
const OURO := Color("ffcf33")
const CORES: Array[Color] = [Color("e8505b"), Color("3fa9e8"), Color("7ed957"), Color("b06fe0"), OURO]


static func montar(chave: String, nivel: int) -> ArrayMesh:
	var m := Malha.new()
	match chave:
		"vida":
			_cafe(m, nivel)
		"dano":
			_academia(m, nivel)
		"passo":
			_sapateira(m, nivel)
		"entrega":
			_entregas(m, nivel)
		"esquiva":
			_cadarcos(m, nivel)
		"chance":
			_socorro(m)
		"troca":
			_cartas(m, nivel)
	return m.pronta()


## Mesa posta: garrafa de café, pães, frutas, bolo e, no fim, a caneca dourada.
static func _cafe(m: Malha, nivel: int) -> void:
	m.caixa(Vector3(0, 1.0, 0), Vector3(2.9, 0.12, 1.1), MADEIRA)
	for x: float in [-1.3, 1.3]:
		for z: float in [-0.42, 0.42]:
			m.caixa(Vector3(x, 0.47, z), Vector3(0.13, 0.94, 0.13), MADEIRA.darkened(0.3))
	for i in 9:
		m.caixa(Vector3((i - 4) * 0.3, 0.9, 0.57), Vector3(0.3, 0.34, 0.04), Color("e8505b") if i % 2 else Color("fdf6e6"))
	var mesa := 1.06
	m.vara(Vector3(-1.15, mesa, 0), Vector3(-1.15, mesa + 0.6, 0), 0.19, 0.17, 9, Color("e8505b"))
	m.vara(Vector3(-1.15, mesa + 0.6, 0), Vector3(-1.15, mesa + 0.78, 0), 0.14, 0.1, 9, ESCURO)
	m.caixa(Vector3(-0.93, mesa + 0.35, 0), Vector3(0.1, 0.34, 0.08), ESCURO)
	_caneca(m, Vector3(-0.75, mesa, 0.3), 0.13, Color("fdf6e6"))
	if nivel >= 2:
		m.vara(Vector3(-0.32, mesa, -0.05), Vector3(-0.32, mesa + 0.2, -0.05), 0.24, 0.34, 9, Color("c98a52"))
		for p: Vector3 in [Vector3(-0.47, 0.28, 0), Vector3(-0.17, 0.28, -0.02), Vector3(-0.32, 0.4, -0.05)]:
			m.bola(p + Vector3.UP * mesa, Vector3(0.18, 0.12, 0.13), 7, 4, Color("e0a04a"))
	if nivel >= 3:
		m.vara(Vector3(0.38, mesa, 0.05), Vector3(0.38, mesa + 0.18, 0.05), 0.14, 0.33, 9, Color("5fc4d8"))
		for fruta: Array in [[Vector3(0.24, 0.28, 0.08), Color("ff8a1f")], [Vector3(0.5, 0.28, 0.1), Color("e8303f")], [Vector3(0.38, 0.42, 0.02), Color("7ed957")]]:
			m.bola(fruta[0] + Vector3.UP * mesa, Vector3.ONE * 0.15, 7, 5, fruta[1])
	if nivel >= 4:
		m.vara(Vector3(1.05, mesa, 0), Vector3(1.05, mesa + 0.06, 0), 0.36, 0.36, 12, Color("fdf6e6"))
		m.vara(Vector3(1.05, mesa + 0.06, 0), Vector3(1.05, mesa + 0.36, 0), 0.3, 0.3, 12, Color("8a4b2c"))
		m.vara(Vector3(1.05, mesa + 0.36, 0), Vector3(1.05, mesa + 0.46, 0), 0.32, 0.3, 12, Color("ffb3d1"))
		m.bola(Vector3(1.05, mesa + 0.53, 0), Vector3.ONE * 0.09, 7, 4, Color("e8303f"))
	if nivel >= 5:
		m.vara(Vector3(0.05, mesa, -0.4), Vector3(0.05, mesa + 0.62, -0.4), 0.3, 0.12, 8, MADEIRA.darkened(0.2))
		_caneca(m, Vector3(0.05, mesa + 0.62, -0.4), 0.3, OURO)


static func _caneca(m: Malha, onde: Vector3, raio: float, cor: Color) -> void:
	m.vara(onde, onde + Vector3.UP * raio * 1.9, raio, raio, 9, cor)
	m.vara(onde + Vector3.UP * raio * 1.9, onde + Vector3.UP * raio * 1.95, raio * 0.8, raio * 0.8, 9, Color("4a2a1a"))
	for y: float in [0.5, 1.4]:
		m.caixa(onde + Vector3(raio * 1.25, raio * y, 0), Vector3(raio * 0.6, raio * 0.25, raio * 0.3), cor)
	m.caixa(onde + Vector3(raio * 1.5, raio * 0.95, 0), Vector3(raio * 0.25, raio * 1.1, raio * 0.3), cor)


## Cantinho da academia: halteres, peso de alça, supino e anilhas de ouro.
static func _academia(m: Malha, nivel: int) -> void:
	m.caixa(Vector3(0, 0.03, 0.1), Vector3(3.0, 0.06, 1.9), Color("3a4a78"))
	_halter(m, Vector3(0.75, 0.22, 0.75), 0.55, 0.17, CORES[0])
	if nivel >= 2:
		m.bola(Vector3(-0.95, 0.32, 0.7), Vector3(0.28, 0.27, 0.26), 9, 6, CORES[1])
		for x: float in [-1.12, -0.78]:
			m.vara(Vector3(x, 0.45, 0.7), Vector3(x, 0.76, 0.7), 0.045, 0.045, 5, METAL)
		m.vara(Vector3(-1.16, 0.76, 0.7), Vector3(-0.74, 0.76, 0.7), 0.055, 0.055, 5, METAL)
	if nivel >= 3:
		for x: float in [-0.62, 0.62]:
			m.caixa(Vector3(x, 0.65, -0.45), Vector3(0.12, 1.3, 0.14), ESCURO)
		m.caixa(Vector3(0, 0.5, 0.05), Vector3(0.5, 0.14, 1.3), CORES[0])
		m.caixa(Vector3(0, 0.24, 0.05), Vector3(0.14, 0.42, 1.0), ESCURO)
		_halter(m, Vector3(0, 1.35, -0.45), 2.2, 0.3 if nivel == 3 else 0.42, OURO if nivel >= 5 else CORES[3])
	if nivel >= 4:
		_halter(m, Vector3(0.05, 0.22, 0.98), 0.55, 0.17, CORES[2])
	if nivel >= 5:
		for x: float in [-1.28, 1.28]:
			m.vara(Vector3(x - 0.05, 1.35, -0.45), Vector3(x + 0.05, 1.35, -0.45), 0.3, 0.3, 12, OURO.lightened(0.3))


static func _halter(m: Malha, centro: Vector3, largura: float, raio: float, cor: Color) -> void:
	var meio := Vector3.RIGHT * largura * 0.5
	m.vara(centro - meio, centro + meio, 0.045, 0.045, 6, METAL)
	for lado: float in [-1.0, 1.0]:
		var fora := centro + meio * lado
		m.vara(fora - Vector3.RIGHT * 0.08, fora + Vector3.RIGHT * 0.08, raio, raio, 12, cor)
		m.vara(fora - Vector3.RIGHT * (0.08 + 0.09 * lado), fora + Vector3.RIGHT * (0.08 - 0.09 * lado), raio * 0.7, raio * 0.7, 12, cor.darkened(0.25))


## Um par de tênis por nível; o de ouro, com asas, vai em cima.
static func _sapateira(m: Malha, nivel: int) -> void:
	for x: float in [-1.4, 1.4]:
		m.caixa(Vector3(x, 0.8, 0), Vector3(0.12, 1.6, 0.8), MADEIRA.darkened(0.25))
	for y: float in [0.1, 0.84, 1.6]:
		m.caixa(Vector3(0, y, 0), Vector3(2.9, 0.1, 0.86), MADEIRA)
	for i in mini(nivel, 4):
		_par(m, Vector3(-0.66 + 1.32 * (i % 2), 0.15 + 0.74 * (i >> 1), 0), 1.0, CORES[i])
	if nivel >= 5:
		_par(m, Vector3(0, 1.65, 0), 1.25, OURO)
		m.prisma(PackedVector2Array([Vector2(-0.35, 1.95), Vector2(-1.05, 2.45), Vector2(-0.95, 2.15), Vector2(-1.0, 1.95), Vector2(-0.8, 1.9)]), 0.28, 0.34, Color.WHITE, Color("d9e4f0"))


static func _par(m: Malha, onde: Vector3, escala: float, cor: Color) -> void:
	for pe: Array in [[-0.2, -0.1], [0.18, 0.08]]:
		m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * escala), onde + Vector3(pe[1], 0, pe[0]) * escala)
		m.prisma(PackedVector2Array([Vector2(-0.4, 0), Vector2(0.42, 0), Vector2(0.44, 0.1), Vector2(-0.42, 0.1)]), -0.14, 0.14, Color.WHITE, Color("dfe6ee"))
		m.prisma(PackedVector2Array([Vector2(-0.4, 0.1), Vector2(0.42, 0.1), Vector2(0.36, 0.22), Vector2(0.1, 0.28), Vector2(-0.06, 0.46), Vector2(-0.38, 0.48)]), -0.12, 0.12, cor, cor.darkened(0.2))
		for i in 3:
			m.caixa(Vector3(0.12 - i * 0.075, 0.29 + i * 0.075, 0), Vector3(0.05, 0.035, 0.27), Color.WHITE)
	m.transformacao = Transform3D.IDENTITY


## Pacotes para entregar, depois a motinho, depois o baú dourado.
static func _entregas(m: Malha, nivel: int) -> void:
	_pacote(m, Vector3(-1.05, 0, 0.1), 0.72)
	if nivel >= 2:
		_pacote(m, Vector3(-1.1, 0.72, 0.05), 0.58)
	if nivel >= 3:
		_pacote(m, Vector3(-0.3, 0, -0.55), 0.78)
		_pacote(m, Vector3(-0.95, 0, 0.85), 0.42)
	if nivel < 4:
		return
	var pintura := CORES[0]
	for x: float in [-0.12, 1.22]:
		m.vara(Vector3(x, 0.26, 0.42), Vector3(x, 0.26, 0.62), 0.26, 0.26, 12, ESCURO)
		m.vara(Vector3(x, 0.26, 0.4), Vector3(x, 0.26, 0.64), 0.13, 0.13, 10, METAL)
	m.prisma(PackedVector2Array([Vector2(-0.35, 0.42), Vector2(0.2, 0.26), Vector2(0.85, 0.26), Vector2(0.95, 0.42), Vector2(0.45, 0.42), Vector2(0.32, 0.72), Vector2(-0.38, 0.72)]), 0.38, 0.66, pintura, pintura.darkened(0.2))
	m.caixa(Vector3(0.05, 0.78, 0.52), Vector3(0.62, 0.12, 0.26), ESCURO)
	m.prisma(PackedVector2Array([Vector2(0.85, 0.3), Vector2(1.05, 0.35), Vector2(0.92, 1.12), Vector2(0.78, 1.1)]), 0.36, 0.68, pintura, pintura.darkened(0.2))
	m.vara(Vector3(0.86, 1.16, 0.2), Vector3(0.86, 1.16, 0.84), 0.04, 0.04, 6, ESCURO)
	m.bola(Vector3(1.0, 1.0, 0.52), Vector3(0.09, 0.12, 0.12), 8, 5, Color("fff3c4"))
	_pacote(m, Vector3(-0.22, 0.84, 0.52), 0.52, OURO if nivel >= 5 else Color("3f9e5b"))
	if nivel >= 5:
		m.vara(Vector3(-0.45, 1.3, 0.4), Vector3(-0.45, 1.95, 0.4), 0.025, 0.025, 5, METAL)
		m.prisma(PackedVector2Array([Vector2(-0.45, 1.95), Vector2(-0.45, 1.6), Vector2(0.05, 1.78)]), 0.38, 0.42, OURO, OURO.darkened(0.2))


static func _pacote(m: Malha, onde: Vector3, lado: float, cor := Color("e8a55b")) -> void:
	m.caixa(onde + Vector3.UP * lado * 0.5, Vector3(lado, lado, lado * 0.8), cor)
	m.caixa(onde + Vector3.UP * lado * 0.9, Vector3(lado * 1.06, lado * 0.16, lado * 0.86), cor.darkened(0.2))
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI / 2), onde + Vector3(0, lado * 0.15, lado * 0.46))
	Planta.folha(m, lado * 0.52, Color("4fc24a"), Color("2f7a3c"))
	m.transformacao = Transform3D.IDENTITY


## Carretéis de cadarço empilhados, com a ponta solta no chão.
static func _cadarcos(m: Malha, nivel: int) -> void:
	for i in nivel:
		var onde := Vector3((i - 1) * 0.68, 0, 0) if i < 3 else Vector3((i - 3) * 0.68 - 0.34, 0.6, 0)
		for y: float in [0.0, 0.5]:
			m.vara(onde + Vector3.UP * y, onde + Vector3.UP * (y + 0.09), 0.32, 0.32, 10, MADEIRA.lightened(0.15))
		for j in 5:
			m.vara(onde + Vector3.UP * (0.09 + j * 0.082), onde + Vector3.UP * (0.165 + j * 0.082), 0.26, 0.26, 10, CORES[i].lightened(0.18 * (j % 2)))
		m.vara(onde + Vector3(0.2, 0.3, 0.2), onde + Vector3(0.24, 0.04, 0.42), 0.035, 0.035, 5, CORES[i])
		m.vara(onde + Vector3(0.24, 0.04, 0.42), onde + Vector3(0.25, -0.02, 0.52), 0.045, 0.03, 5, Color.WHITE)


## Maleta de primeiros socorros aberta em cima do balcão.
static func _socorro(m: Malha) -> void:
	m.caixa(Vector3(0, 0.3, 0), Vector3(0.95, 0.6, 0.34), Color("e8303f"))
	m.caixa(Vector3(0, 0.6, 0), Vector3(1.0, 0.06, 0.38), Color("b81f30"))
	m.caixa(Vector3(0, 0.76, 0), Vector3(0.36, 0.07, 0.09), ESCURO)
	for x: float in [-0.16, 0.16]:
		m.caixa(Vector3(x, 0.68, 0), Vector3(0.07, 0.14, 0.09), ESCURO)
	m.caixa(Vector3(0, 0.3, 0.18), Vector3(0.14, 0.42, 0.03), Color.WHITE)
	m.caixa(Vector3(0, 0.3, 0.18), Vector3(0.42, 0.14, 0.03), Color.WHITE)


## Banquinho com o baralho e uma mão de cartas em leque; a última é a dourada.
static func _cartas(m: Malha, nivel: int) -> void:
	m.caixa(Vector3(0, 0.42, 0), Vector3(1.1, 0.1, 0.7), MADEIRA)
	for x: float in [-0.44, 0.44]:
		m.caixa(Vector3(x, 0.19, 0), Vector3(0.12, 0.38, 0.56), MADEIRA.darkened(0.3))
	for i in 3:
		m.caixa(Vector3(-0.34 + 0.02 * i, 0.5 + i * 0.05, 0.2), Vector3(0.24, 0.045, 0.32), Color.WHITE if i % 2 else CORES[3])
	var leque := mini(nivel, 4)
	for i in leque:
		var giro := Transform3D(Basis(Vector3.BACK, ((leque - 1) * 0.5 - i) * 0.42), Vector3(0.08, 0.4, -0.12 + i * 0.05))
		var de_ouro := i == 3
		var alto := 1.02 if de_ouro else 0.9
		m.transformacao = giro
		m.caixa(Vector3(0, alto * 0.5 + 0.06, 0), Vector3(0.58, alto, 0.03), OURO if de_ouro else Color.WHITE)
		m.caixa(Vector3(0, alto * 0.5 + 0.06, 0.018), Vector3(0.46, alto - 0.13, 0.01), OURO.lightened(0.45) if de_ouro else CORES[i])
		m.transformacao = giro * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, alto * 0.32, 0.035))
		Planta.folha(m, 0.46, Color("4fc24a") if de_ouro else Color.WHITE, Color("2f7a3c") if de_ouro else Color("d9e4f0"))
	m.transformacao = Transform3D.IDENTITY
