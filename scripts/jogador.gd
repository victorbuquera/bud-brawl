class_name Jogador
extends Node3D

const VELOCIDADE := 4.6
const RAIO := 0.42
const PASSO_CHINELO := 0.08
const CHINELO_MAXIMO := 5

var direcao := Vector2.ZERO
var limite := 35.0
var chinelo := 0
var pressa := 1.0
var _material := Malha.material()
var _corpo := Boneco.new()
var _mira := Vector2.ZERO
var _mirando := 0.0
var _pisca := 0.0


func _ready() -> void:
	_material.set_shader_parameter("cor_pisca", Color("ff4d4d"))
	var sombra := MeshInstance3D.new()
	var s := Malha.new()
	s.disco(0.5, 0.03, 10, Color(0.2, 0.15, 0.32))
	sombra.mesh = s.pronta()
	sombra.material_override = Malha.material()
	add_child(sombra)
	add_child(_corpo)
	_corpo.montar(_material)


func avancar(dt: float) -> void:
	var velocidade := VELOCIDADE * (1.0 + PASSO_CHINELO * chinelo) * pressa
	position.x = clampf(position.x + direcao.x * velocidade * dt, -limite, limite)
	position.z = clampf(position.z + direcao.y * velocidade * dt, -limite, limite)
	_mirando = maxf(0.0, _mirando - dt)
	var frente := _mira if _mirando > 0.0 else direcao
	if frente.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(frente.x, frente.y), 1.0 - exp(-(30.0 if _mirando > 0.0 else 14.0) * dt))
	var ritmo := direcao.length() * velocidade
	# Mirando para trás, as pernas correm de ré em vez de deslizar.
	if direcao.dot(Vector2(sin(rotation.y), cos(rotation.y))) < -0.1:
		ritmo = -ritmo
	_corpo.avancar(dt, ritmo, _mirando > 0.0)
	_pisca = maxf(0.0, _pisca - dt * 3.0)
	_material.set_shader_parameter("pisca", _pisca * 0.7)


func plano() -> Vector2:
	return Vector2(position.x, position.z)


func mirar(para: Vector2) -> void:
	_mira = para
	_mirando = 0.35


func atirou(intervalo: float) -> void:
	_corpo.atirou(intervalo)


func comemorar() -> void:
	_corpo.comemorar()


func cair() -> void:
	_corpo.cair()


## Só a queda continua depois do fim da partida.
func avancar_queda(dt: float) -> void:
	_pisca = maxf(0.0, _pisca - dt * 3.0)
	_material.set_shader_parameter("pisca", _pisca * 0.7)
	_corpo.avancar(dt, 0.0, false)


func levantar() -> void:
	_mirando = 0.0
	_corpo.levantar()


func mordido() -> void:
	if _pisca <= 0.0:
		_pisca = 1.0

