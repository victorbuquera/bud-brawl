class_name ItemChao
extends Node3D

enum Tipo { COMIDA, IMA, BAU, INDICA, SATIVA, BASEADO, AVIAO, FUMACA, AGUA }

const RAIO := 1.1
const DESTAQUES: Array[Color] = [Color("7ee06a"), Color("ff6b6b"), Color("ffd23f"), Color("a26bff"), Color("c8f04a"), Color("fdf6e6"), Color("ff7a1f"), Color("8fe3b0"), Color("4fc3f7")]
const CHAO := Color("5c6468")
const SOMBRA := Color("2a2142")

static var _figuras: Array[Mesh] = []
static var _bases: Array[Mesh] = []
static var _material: ShaderMaterial

var tipo: Tipo
var _figura := MeshInstance3D.new()
var _base := MeshInstance3D.new()
var _idade := 0.0


func _init(novo: Tipo) -> void:
	tipo = novo
	if _figuras.is_empty():
		_preparar()
	_figura.mesh = _figuras[tipo]
	_base.mesh = _bases[tipo]
	for no: MeshInstance3D in [_figura, _base]:
		no.material_override = _material
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(no)
	_animar()


func _process(dt: float) -> void:
	_idade += dt
	_animar()


func _animar() -> void:
	_figura.rotation.y = _idade * 1.1
	_figura.position.y = 0.45 + sin(_idade * 2.6) * 0.1
	var pulso := 1.0 + sin(_idade * 5.0) * 0.07
	_base.scale = Vector3(pulso, 1, pulso)


static func gema() -> ArrayMesh:
	var m := Malha.new()
	var uv := Vector2(0, 0.6)
	for i in 4:
		var a := TAU * i / 4
		var b := TAU * (i + 1) / 4
		var p := Vector3(cos(a), 0, sin(a)) * 0.15
		var q := Vector3(cos(b), 0, sin(b)) * 0.15
		var clara := i % 2 == 0
		m.triangulo(Vector3(0, 0.24, 0), p, q, p + q + Vector3.UP * 0.1, Color("a8efff") if clara else Color("5fd0ff"), uv)
		m.triangulo(Vector3(0, -0.2, 0), p, q, p + q + Vector3.DOWN * 0.1, Color("3fa9e8") if clara else Color("2f8fd6"), uv)
	return m.pronta()


## Deitada para trás para a cara da moeda aparecer na câmera de cima.
static func moeda() -> ArrayMesh:
	var m := Malha.new()
	var uv := Vector2(0, 0.6)
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.75), Vector3.ZERO)
	for anel: Array in [[0.34, 0.03, Color("5a3208"), Color("5a3208")], [0.29, 0.06, Color("ffc42e"), Color("d98a12")], [0.17, 0.085, Color("fff6c2"), Color("ffd23f")]]:
		var roda := PackedVector2Array()
		for i in 8:
			roda.append(Vector2.from_angle(TAU * (i + 0.5) / 8) * anel[0])
		m.prisma(roda, -anel[1], anel[1], anel[2], anel[3], uv)
	return m.pronta()


static func _preparar() -> void:
	_material = Malha.material()
	_figuras.assign([_prato_feito(), _ima(), _bau(), _flor(false), _flor(true), _baseado(), _aviao(), _lata(), _garrafa()])
	for cor in DESTAQUES:
		var m := Malha.new()
		m.disco(0.78, 0.03, 14, cor)
		m.disco(0.62, 0.05, 14, CHAO)
		m.disco(0.36, 0.07, 10, SOMBRA)
		_bases.append(m.pronta())


## Florzinha gorda e roxa (indica) ou comprida e clara (sativa).
static func _flor(sativa: bool) -> ArrayMesh:
	var m := Malha.new()
	var cores: Array[Color] = [Color("8a5fd0"), Color("5f3fa0")]
	if sativa:
		cores = [Color("a5d84a"), Color("7fbf3a")]
	var andares := 5 if sativa else 3
	var gorda := 0.2 if sativa else 0.3
	m.vara(Vector3(0, -0.18, 0), Vector3(0, 0.05, 0), 0.05, 0.06, 5, Color("4f8a3a"))
	for j in andares:
		var parte := float(j) / andares
		var raio := gorda * (1.0 - parte * 0.65)
		for i in 5:
			var a := TAU * (i + 0.5 * (j % 2)) / 5.0
			var onde := Vector3(cos(a) * raio * 0.75, 0.08 + j * 0.15, sin(a) * raio * 0.75)
			m.bola(onde, Vector3(0.6, 0.75, 0.6) * raio, 5, 3, cores[(i + j) % 2])
			if (i + j) % 2 == 0:
				m.vara(onde * 1.1, onde * Vector3(1.9, 1.0, 1.9) + Vector3.UP * 0.12, 0.02, 0.008, 3, Color("ff9a3d"))
	m.bola(Vector3(0, 0.08 + andares * 0.15, 0), Vector3(0.12, 0.16, 0.12), 5, 3, cores[0])
	for i in 4:
		var a := TAU * i / 4.0
		var p := Vector3(cos(a), 0, sin(a))
		var q := Vector3(-sin(a), 0, cos(a)) * 0.09
		m.triangulo(p * 0.1 + q, p * 0.1 - q, p * 0.55 + Vector3.UP * 0.12, Vector3.UP, Color("4fc24a"))
	return m.pronta()


static func _baseado() -> ArrayMesh:
	var m := Malha.new()
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.7).scaled(Vector3.ONE * 0.68), Vector3(0, 0, -0.45))
	Bastao._desenhar(m)
	return m.pronta()


static func _aviao() -> ArrayMesh:
	var m := Malha.new()
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.5).scaled(Vector3.ONE * 0.75), Vector3(0, 0.25, 0))
	Socorro.desenhar_aviao(m)
	return m.pronta()


## Lata de fumaça, com a folha no rótulo.
static func _lata() -> ArrayMesh:
	var m := Malha.new()
	m.vara(Vector3(0, -0.15, 0), Vector3(0, 0.55, 0), 0.3, 0.3, 10, Color("4fa84a"))
	for y: float in [-0.05, 0.42]:
		m.vara(Vector3(0, y, 0), Vector3(0, y + 0.07, 0), 0.32, 0.32, 10, Color("ffd23f"))
	m.vara(Vector3(0, 0.55, 0), Vector3(0, 0.68, 0), 0.16, 0.12, 8, Color("b9c4c4"))
	for p: Vector3 in [Vector3(0, 0.85, 0), Vector3(0.18, 1.0, 0.05), Vector3(-0.12, 1.08, -0.05)]:
		m.bola(p, Vector3(0.18, 0.15, 0.18), 6, 4, Color("eef2ea"))
	return m.pronta()


static func _garrafa() -> ArrayMesh:
	var m := Malha.new()
	m.vara(Vector3(0, -0.2, 0), Vector3(0, 0.42, 0), 0.27, 0.27, 10, Color("3fa9e8"))
	m.vara(Vector3(0, 0.42, 0), Vector3(0, 0.6, 0), 0.27, 0.12, 10, Color("bfeaff"))
	m.vara(Vector3(0, 0.05, 0), Vector3(0, 0.26, 0), 0.285, 0.285, 10, Color("e8faff"))
	m.vara(Vector3(0, 0.6, 0), Vector3(0, 0.76, 0), 0.14, 0.14, 8, Color("ffd23f"))
	return m.pronta()


static func _prato_feito() -> ArrayMesh:
	var m := Malha.new()
	var louca := Color("f4f1ea")
	_tronco(m, 0.3, 0.0, 0.52, 0.12, 10, louca)
	m.disco(0.52, 0.12, 10, louca)
	m.disco(0.42, 0.13, 10, Color("cfd6e6"))
	_monte(m, Vector3(-0.18, 0.13, -0.12), 0.23, 0.2, Color("fffdf2"))
	_monte(m, Vector3(0.18, 0.13, -0.14), 0.22, 0.15, Color("7a3b22"))
	_monte(m, Vector3(-0.22, 0.13, 0.18), 0.17, 0.14, Color("58b847"))
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0.12, 0, 0.18))
	m.disco(0.21, 0.17, 7, Color.WHITE)
	_monte(m, Vector3(0.12, 0.17, 0.18), 0.1, 0.08, Color("ffb81f"))
	return m.pronta()


static func _ima() -> ArrayMesh:
	var m := Malha.new()
	# Deitado para trás, o U continua legível para a câmera que olha de cima.
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0, 0.3, 0))
	var vermelho := Color("ec3b46")
	var escuro := Color("b3202f")
	const FORA := 0.36
	const DENTRO := 0.17
	const PASSOS := 6
	for i in PASSOS:
		var a := Vector2.from_angle(PI + PI * i / PASSOS)
		var b := Vector2.from_angle(PI + PI * (i + 1) / PASSOS)
		m.prisma(PackedVector2Array([a * DENTRO, a * FORA, b * FORA, b * DENTRO]), -0.1, 0.1, vermelho, escuro)
	var meio := (FORA + DENTRO) * 0.5
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * meio, 0.09, 0), Vector3(FORA - DENTRO, 0.18, 0.2), vermelho)
		m.caixa(Vector3(lado * meio, 0.27, 0), Vector3(FORA - DENTRO, 0.18, 0.2), Color("e6ebf5"))
	return m.pronta()


static func _bau() -> ArrayMesh:
	var m := Malha.new()
	var madeira := Color("a9642f")
	var ouro := Color("ffd23f")
	m.caixa(Vector3(0, 0.17, 0), Vector3(0.8, 0.34, 0.52), madeira)
	m.caixa(Vector3(0, 0.36, 0), Vector3(0.84, 0.06, 0.56), ouro)
	m.caixa(Vector3(0, 0.34, 0.29), Vector3(0.16, 0.2, 0.06), Color("fff0a8"))
	# O prisma cresce em Z; girado, vira a tampa ao longo do baú.
	m.transformacao = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, 0.39, 0))
	_tampa(m, 1.0, 0.4, Color("c47a3c"), madeira)
	for x: float in [-0.27, 0.27]:
		m.transformacao.origin.x = x
		_tampa(m, 1.08, 0.05, ouro, ouro)
	return m.pronta()


static func _tampa(m: Malha, escala: float, meia: float, frente: Color, lado: Color) -> void:
	var contorno := PackedVector2Array()
	for p: Vector2 in [Vector2(-0.26, 0), Vector2(0.26, 0), Vector2(0.2, 0.16), Vector2(0.08, 0.23), Vector2(-0.08, 0.23), Vector2(-0.2, 0.16)]:
		contorno.append(p * escala)
	m.prisma(contorno, -meia, meia, lado, frente)


static func _tronco(m: Malha, raio_a: float, y_a: float, raio_b: float, y_b: float, lados: int, cor: Color) -> void:
	for i in lados:
		var a := Vector3(cos(TAU * i / lados), 0, sin(TAU * i / lados))
		var b := Vector3(cos(TAU * (i + 1) / lados), 0, sin(TAU * (i + 1) / lados))
		m.quadro(a * raio_a + Vector3.UP * y_a, b * raio_a + Vector3.UP * y_a, b * raio_b + Vector3.UP * y_b, a * raio_b + Vector3.UP * y_b, a + b, cor)


static func _monte(m: Malha, onde: Vector3, raio: float, altura: float, cor: Color) -> void:
	m.transformacao = Transform3D(Basis.IDENTITY, onde)
	_tronco(m, raio, 0.0, raio * 0.55, altura, 6, cor)
	m.disco(raio * 0.55, altura, 6, cor)
	m.transformacao = Transform3D.IDENTITY
