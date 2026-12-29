class_name Jogador
extends Node3D

const VELOCIDADE := 4.6
const RAIO := 0.42
const PASSO_CHINELO := 0.08
const CHINELO_MAXIMO := 5
const DURACAO_ESQUIVA := 0.18
const RAPIDEZ_ESQUIVA := 21.0
const RECARGA_ESQUIVA := 3.0
const PASSO_TENIS := 0.03

var direcao := Vector2.ZERO
var limite := 35.0
var chinelo := 0
var pressa := 1.0
## A sede pesa nas pernas, mas não nas armas.
var folego := 1.0
## Níveis comprados na loja.
var tenis := 0
var recarga_total := RECARGA_ESQUIVA
## Segundos que faltam da esquiva em curso e para poder dar outra.
var esquivando := 0.0
var recarga := 0.0
var _rumo_esquiva := Vector2.ZERO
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
	var velocidade := VELOCIDADE * (1.0 + PASSO_CHINELO * chinelo + PASSO_TENIS * tenis) * pressa * folego
	position.x = clampf(position.x + direcao.x * velocidade * dt, -limite, limite)
	position.z = clampf(position.z + direcao.y * velocidade * dt, -limite, limite)
	recarga = maxf(0.0, recarga - dt * pressa)
	if esquivando > 0.0:
		var agora := minf(dt, esquivando)
		esquivando -= agora
		position.x = clampf(position.x + _rumo_esquiva.x * RAPIDEZ_ESQUIVA * agora, -limite, limite)
		position.z = clampf(position.z + _rumo_esquiva.y * RAPIDEZ_ESQUIVA * agora, -limite, limite)
	var estica := esquivando / DURACAO_ESQUIVA
	scale = Vector3(1.0 - 0.2 * estica, 1.0 - 0.2 * estica, 1.0 + 0.4 * estica)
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


## Arrancada para onde está andando; parado, para onde olha.
func esquivar() -> bool:
	if recarga > 0.0:
		return false
	recarga = recarga_total
	esquivando = DURACAO_ESQUIVA
	_rumo_esquiva = direcao.normalized() if direcao.length_squared() > 0.01 else Vector2(sin(rotation.y), cos(rotation.y))
	_mirando = 0.0
	rotation.y = atan2(_rumo_esquiva.x, _rumo_esquiva.y)
	return true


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
	esquivando = 0.0
	recarga = 0.0
	scale = Vector3.ONE
	_mirando = 0.0
	_corpo.levantar()


func mordido() -> void:
	if _pisca <= 0.0:
		_pisca = 1.0

