class_name Nevoa
extends MultiMeshInstance3D
## A fumaça da bomba: nuvens macias que crescem, se misturam e somem.

const MAXIMO := 96
const CORES: Array[Color] = [Color(0.97, 0.99, 0.96, 0.62), Color(0.86, 0.92, 0.88, 0.6), Color(0.77, 0.87, 0.79, 0.55)]
const RODAS := { 1.5: 6, 5.0: 13, 9.0: 20 }

var _agora := 0.0
var _proxima := 0
var _material := ShaderMaterial.new()


func _init() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.add_vertex(Vector3(p.x, p.y, 0))
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = st.commit()
	multimesh.custom_aabb = AABB(Vector3(-60, -1, -60), Vector3(120, 12, 120))
	multimesh.instance_count = MAXIMO
	_material.shader = preload("res://shaders/nevoa.gdshader")
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	limpar()


func limpar() -> void:
	visible = false
	for i in MAXIMO:
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO))


func avancar(dt: float) -> void:
	_agora += dt
	_material.set_shader_parameter("agora", _agora)


## O estouro: três rodas de nuvens que se abrem a partir do meio.
func estourar(centro: Vector2) -> void:
	limpar()
	visible = true
	for longe: float in RODAS:
		for i: int in RODAS[longe]:
			var rumo := Vector2.from_angle(TAU * (i + randf_range(-0.3, 0.3)) / RODAS[longe])
			var vai := rumo * longe * randf_range(0.85, 1.15)
			_soltar(Vector3(centro.x, randf_range(0.5, 1.2), centro.y), Vector3(vai.x, 0.4, vai.y) * 1.8, randf_range(2.8, 4.0), randf_range(2.8, 3.8))


## Uma nuvem a mais, para a fumaça durar enquanto a horda está presa.
func repor(centro: Vector2, raio: float) -> void:
	var onde := centro + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * raio
	_soltar(Vector3(onde.x, randf_range(0.4, 1.0), onde.y), Vector3(randf_range(-0.8, 0.8), 0.5, randf_range(-0.8, 0.8)), randf_range(2.6, 3.8), randf_range(1.9, 2.7))


## Uma baforada: poucas nuvens pequenas saindo da boca.
func baforar(onde: Vector3, rumo: Vector3) -> void:
	visible = true
	for i in 5:
		_soltar(onde + rumo * 0.08 * i, rumo * randf_range(0.5, 1.1) + Vector3(randf_range(-0.15, 0.15), randf_range(0.35, 0.7), 0), randf_range(0.3, 0.55), randf_range(1.6, 2.8))


## Um puf: a nuvem que esconde quem chega ou some.
func sopro(onde: Vector3, quantas: int) -> void:
	visible = true
	for i in quantas:
		var vai := Vector2.from_angle(TAU * i / quantas) * randf_range(0.5, 1.5)
		_soltar(onde + Vector3(vai.x * 0.2, randf_range(-0.5, 0.6), vai.y * 0.2), Vector3(vai.x, randf_range(0.2, 0.9), vai.y), randf_range(0.8, 1.3), randf_range(1.0, 1.8))


func _soltar(onde: Vector3, velocidade: Vector3, tamanho: float, duracao: float) -> void:
	multimesh.set_instance_transform(_proxima, Transform3D(Basis(velocidade, Vector3(_agora, duracao, tamanho), Vector3.ZERO), onde))
	multimesh.set_instance_color(_proxima, CORES.pick_random())
	_proxima = (_proxima + 1) % MAXIMO
