class_name Fagulhas
extends MultiMeshInstance3D
## Todas as partículas do jogo num desenho só. A CPU só escreve cada uma ao
## nascer; o voo é conta do shader.

const MAXIMO := 512
## Com a tela cheia de golpes, o resto do quadro passa sem fagulha nova.
const POR_QUADRO := 90
const MIGALHAS: Array[Color] = [Color("ffb52e"), Color("ffe58a"), Color("ff7a2f"), Color("fff3c4")]
const FOGO: Array[Color] = [Color("ffd23f"), Color("ff8a1f"), Color("f0431c")]
const VERDES: Array[Color] = [Color("7ed957"), Color("4fc24a"), Color("2f9440")]
const FESTA: Array[Color] = [Color("ffd23f"), Color("ff5d73"), Color("5fd0ff"), Color("7ed957"), Color("fff4ec")]
const VENTO: Array[Color] = [Color("e8faff"), Color("bfeaff")]
const AREIA: Array[Color] = [Color("f3e0ae"), Color("e6cf95"), Color("cdb376")]
const POEIRA: Array[Color] = [Color("b9b3a8"), Color("9a958d")]
const FUMACA: Array[Color] = [Color("eef2ea"), Color("cfd8d4"), Color("b9c4c4")]
const INDICA: Array[Color] = [Color("8e5bd6"), Color("c39bff"), Color("5d3aa8")]
const SATIVA: Array[Color] = [Color("b6f04a"), Color("ffe14a"), Color("7ed957")]
const PAPEL: Array[Color] = [Color("fdf6e6"), Color("e6d8bb"), Color("ffe58a")]
const OURO: Array[Color] = [Color("ffd23f"), Color("fff0a0")]
const RESINA: Array[Color] = [Color("ffb52e"), Color("e08a1a"), Color("ffd98a")]
const LED: Array[Color] = [Color("ff6be0"), Color("ffc4f4"), Color("fff3c4")]
const BRILHO: Array[Color] = [Color("a8efff"), Color("5fd0ff")]

var _agora := 0.0
var _proxima := 0
var _cota := POR_QUADRO
var _material := ShaderMaterial.new()


func _init() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Vector2 in [Vector2(0, 1), Vector2(0.8, 0), Vector2(-0.8, 0), Vector2(0, -1), Vector2(-0.8, 0), Vector2(0.8, 0)]:
		st.add_vertex(Vector3(p.x, p.y, 0))
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = st.commit()
	multimesh.custom_aabb = AABB(Vector3(-45, -1, -45), Vector3(90, 12, 90))
	multimesh.instance_count = MAXIMO
	for i in MAXIMO:
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO))
	_material.shader = preload("res://shaders/fagulha.gdshader")
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## O relógio é o da partida: as partículas param junto com ela nos cartões.
func avancar(dt: float) -> void:
	_agora += dt
	_cota = POR_QUADRO
	_material.set_shader_parameter("agora", _agora)


func soltar(onde: Vector3, velocidade: Vector3, cor: Color, tamanho: float, duracao: float, gravidade := 9.0, largura := 1.0) -> void:
	if _cota <= 0:
		return
	_cota -= 1
	multimesh.set_instance_transform(_proxima, Transform3D(Basis(velocidade, Vector3(_agora, duracao, tamanho), Vector3(gravidade, randf() * TAU, largura)), onde))
	multimesh.set_instance_color(_proxima, cor)
	_proxima = (_proxima + 1) % MAXIMO


## Espalha para todos os lados e um pouco para cima.
func estourar(onde: Vector3, quantas: int, cores: Array[Color], rapidez: float, tamanho := 0.12, duracao := 0.5, gravidade := 9.0, largura := 1.0) -> void:
	for i in quantas:
		var rumo := Vector2.from_angle(randf() * TAU) * rapidez * randf_range(0.4, 1.0)
		soltar(onde, Vector3(rumo.x, rapidez * randf_range(0.4, 1.0), rumo.y), cores.pick_random(), tamanho * randf_range(0.7, 1.2), duracao * randf_range(0.7, 1.1), gravidade, largura)


## Jato em cone rente ao chão, para fogo e vento.
func jorrar(onde: Vector3, frente: Vector2, meia_abertura: float, quantas: int, cores: Array[Color], rapidez: float, tamanho: float, duracao: float, gravidade: float, largura := 1.0) -> void:
	for i in quantas:
		var rumo := frente.rotated(randf_range(-meia_abertura, meia_abertura)) * rapidez * randf_range(0.5, 1.0)
		soltar(onde, Vector3(rumo.x, randf_range(0.0, 0.8), rumo.y), cores.pick_random(), tamanho * randf_range(0.7, 1.2), duracao * randf_range(0.7, 1.0), gravidade, largura)


func limpar() -> void:
	_agora += 100.0
	_material.set_shader_parameter("agora", _agora)


func total() -> int:
	var n := 0
	for i in MAXIMO:
		var t := multimesh.get_instance_transform(i).basis.y
		n += int(t.y > 0.0 and _agora - t.x < t.y)
	return n
