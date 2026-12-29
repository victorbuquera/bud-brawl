class_name Efeitos
extends Node3D
## Ondas e leques que crescem no chão e somem. Reaproveita os mesmos nós.

const QUANTOS := 24
const DURACAO := 0.3

var _nos: Array[MeshInstance3D] = []
var _idades := PackedFloat32Array()
var _proximo := 0


func _ready() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2(2, 2)
	for i in QUANTOS:
		var no := MeshInstance3D.new()
		no.mesh = plano
		var material := ShaderMaterial.new()
		material.shader = preload("res://shaders/onda.gdshader")
		no.material_override = material
		no.visible = false
		add_child(no)
		_nos.append(no)
		_idades.append(1.0)


func onda(centro: Vector2, raio: float, cor: Color) -> void:
	leque(centro, Vector2(0, 1), raio, 3.2, cor)


func leque(centro: Vector2, direcao: Vector2, alcance: float, meia_abertura: float, cor: Color) -> void:
	var no := _nos[_proximo]
	_idades[_proximo] = 0.0
	_proximo = (_proximo + 1) % QUANTOS
	no.position = Vector3(centro.x, 0.12, centro.y)
	no.rotation.y = atan2(direcao.x, direcao.y)
	no.scale = Vector3(alcance, 1, alcance)
	var material: ShaderMaterial = no.material_override
	material.set_shader_parameter("cor", cor)
	material.set_shader_parameter("idade", 0.0)
	material.set_shader_parameter("meia_abertura", meia_abertura)
	no.visible = true


func limpar() -> void:
	for no in _nos:
		no.visible = false


func _process(dt: float) -> void:
	for i in _nos.size():
		if not _nos[i].visible:
			continue
		_idades[i] += dt / DURACAO
		if _idades[i] >= 1.0:
			_nos[i].visible = false
		else:
			(_nos[i].material_override as ShaderMaterial).set_shader_parameter("idade", _idades[i])
