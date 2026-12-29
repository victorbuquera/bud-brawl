class_name Jogador
extends Node3D

const VELOCIDADE := 4.6
const PASSO_CHINELO := 0.08
const CHINELO_MAXIMO := 5

var direcao := Vector2.ZERO
var limite := 35.0
var chinelo := 0
var _material := Malha.material()
var _corpo := MeshInstance3D.new()
var _mira := Vector2.ZERO
var _mirando := 0.0
var _passo := 0.0
var _pisca := 0.0


func _ready() -> void:
	_material.set_shader_parameter("cor_pisca", Color("ff4d4d"))
	var sombra := MeshInstance3D.new()
	var s := Malha.new()
	s.disco(0.5, 0.03, 10, Color(0.2, 0.15, 0.32))
	sombra.mesh = s.pronta()
	sombra.material_override = Malha.material()
	add_child(sombra)
	_corpo.mesh = _desenhar()
	_corpo.material_override = _material
	add_child(_corpo)


func avancar(dt: float) -> void:
	var velocidade := VELOCIDADE * (1.0 + PASSO_CHINELO * chinelo)
	position.x = clampf(position.x + direcao.x * velocidade * dt, -limite, limite)
	position.z = clampf(position.z + direcao.y * velocidade * dt, -limite, limite)
	_mirando = maxf(0.0, _mirando - dt)
	var frente := _mira if _mirando > 0.0 else direcao
	if frente.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(frente.x, frente.y), 1.0 - exp(-(30.0 if _mirando > 0.0 else 14.0) * dt))
	if direcao.length_squared() > 0.001:
		_passo += dt * 12.0
		_corpo.position.y = absf(sin(_passo)) * 0.1
		_corpo.rotation.z = sin(_passo) * 0.08
	else:
		_corpo.position.y = lerpf(_corpo.position.y, 0.0, 1.0 - exp(-10.0 * dt))
		_corpo.rotation.z = lerpf(_corpo.rotation.z, 0.0, 1.0 - exp(-10.0 * dt))
	_pisca = maxf(0.0, _pisca - dt * 3.0)
	_material.set_shader_parameter("pisca", _pisca * 0.7)


func plano() -> Vector2:
	return Vector2(position.x, position.z)


func mirar(para: Vector2) -> void:
	_mira = para
	_mirando = 0.35


func mordido() -> void:
	if _pisca <= 0.0:
		_pisca = 1.0


static func _desenhar() -> ArrayMesh:
	var m := Malha.new()
	var pele := Color("e8b088")
	var moletom := Color("35b8a6")
	var barba := Color("5b3a29")
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.15, 0.16, 0), Vector3(0.2, 0.32, 0.24), Color("2d3a66"))
		m.caixa(Vector3(lado * 0.4, 0.58, 0.05), Vector3(0.16, 0.42, 0.2), Color("2a9485"))
		m.caixa(Vector3(lado * 0.13, 1.17, 0.265), Vector3(0.17, 0.08, 0.03), Color("ffd9d9"))
		m.caixa(Vector3(lado * 0.13, 1.16, 0.28), Vector3(0.07, 0.06, 0.03), Color("7a1f2b"))
	var madeira := Color("9a6236")
	m.caixa(Vector3(0.4, 0.62, 0.3), Vector3(0.09, 0.09, 0.4), madeira)
	m.caixa(Vector3(0.4, 0.62, 0.5), Vector3(0.36, 0.09, 0.09), madeira)
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(0.4 + lado * 0.15, 0.62, 0.62), Vector3(0.08, 0.09, 0.24), madeira)
	m.caixa(Vector3(0.4, 0.64, 0.7), Vector3(0.3, 0.04, 0.05), Color("f2e6d0"))
	m.caixa(Vector3(0, 0.58, 0), Vector3(0.62, 0.54, 0.4), moletom)
	m.caixa(Vector3(0, 0.45, 0.21), Vector3(0.36, 0.18, 0.04), Color("2a9485"))
	m.caixa(Vector3(0, 1.1, 0), Vector3(0.54, 0.46, 0.5), pele)
	m.caixa(Vector3(0, 0.95, 0.06), Vector3(0.58, 0.2, 0.46), barba)
	m.caixa(Vector3(0, 1.37, 0), Vector3(0.6, 0.2, 0.56), Color("e8505b"))
	m.caixa(Vector3(0, 1.5, 0), Vector3(0.44, 0.12, 0.42), Color("e8505b"))
	return m.pronta()
