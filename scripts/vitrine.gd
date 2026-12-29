class_name Vitrine
extends TextureRect
## O dispensário em 3D no alto da loja: balcão de um lado, estufa do outro.
## Tem mundo próprio, para a cidade poder ficar desligada enquanto a loja abre.

const PECAS := "res://modelos/loja/%s"
## As peças da Kenney são miúdas perto do herói.
const MIUDO := 3.0
const ESTUFA := 18.0
const TERRA := Color("5a3a28")
const MOLHADA := Color("3a241a")
## O que aparece na loja quando a melhoria é comprada: peça, lugar e giro.
const OBJETOS := {
	"vida": ["display-bread", Vector3(-4.9, 0, 1.0), 0.35],
	"dano": ["mannequin", Vector3(-2.75, 0, 1.3), 0.3],
	"passo": ["clothing-table", Vector3(2.9, 0, 1.3), -0.2],
	"esquiva": ["clothing-rack", Vector3(4.7, 0, -1.7), 0.0],
	"entrega": ["shelf-boxes", Vector3(-4.7, 0, -1.7), 0.0],
	"chance": ["gacha-machine", Vector3(5.2, 0, 1.0), -0.3],
}

var _tela := SubViewport.new()
var _camera := Camera3D.new()
var _bud := Boneco.new()
var _objetos := {}
var _vasos: Array[MeshInstance3D] = []
var _estado: Array[String] = []
var _prontas: Array[bool] = []
var _kenney := _com_textura("res://modelos/loja/Textures/colormap.png")
var _kaykit := _com_textura("res://modelos/loja/furniturebits_texture.png")
var _pintado := Malha.material()
var _na_estufa := false
var _tempo := 0.0


func _ready() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.own_world_3d = true
	_tela.msaa_3d = Viewport.MSAA_2X
	_tela.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_tela)
	texture = _tela.get_texture()
	var ar := WorldEnvironment.new()
	ar.environment = Environment.new()
	ar.environment.background_mode = Environment.BG_COLOR
	ar.environment.background_color = Color("1c142b")
	_tela.add_child(ar)
	_camera.fov = 34
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.current = true
	_tela.add_child(_camera)
	_montar_loja()
	_montar_estufa()
	_tela.add_child(_bud)
	_bud.montar(Malha.material())
	mostrar_estufa(false, true)
	resized.connect(_medir)
	visibility_changed.connect(_ligar)
	_ligar()


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	_tempo += dt
	_bud.avancar(dt, 0.0, false)
	var ate := ESTUFA if _na_estufa else 0.0
	_camera.position.x = lerpf(_camera.position.x, ate, 1.0 - exp(-9.0 * dt))
	for i in _vasos.size():
		if _prontas[i]:
			_vasos[i].rotation.z = sin(_tempo * 3.0 + i) * 0.06


func mostrar_estufa(sim: bool, ja := false) -> void:
	_na_estufa = sim
	_bud.position = Vector3(ESTUFA - 5.0, 0, 0.9) if sim else Vector3(0, 0, -1.4)
	_bud.rotation.y = 0.5 if sim else 0.0
	if ja:
		_camera.look_at_from_position(Vector3(ESTUFA if sim else 0.0, 7.6, 20.5), Vector3(ESTUFA if sim else 0.0, 1.35, -0.6))


func atualizar(progresso: Progresso) -> void:
	for chave: String in _objetos:
		_objetos[chave].visible = progresso.nivel(chave) > 0
	while _vasos.size() < progresso.vasos.size():
		var no := _figura(null, _pintado)
		_vasos.append(no)
		_estado.append("")
		_prontas.append(false)
	for i in _vasos.size():
		_vasos[i].visible = i < progresso.vasos.size()
		if not _vasos[i].visible:
			continue
		var meio := (progresso.vasos.size() - 1) * 0.5
		_vasos[i].position = Vector3(ESTUFA + (i - meio) * 1.85, 1.0, -0.7)
		var v := progresso.vasos[i]
		var agora := "%d %.2f %s" % [v.flor, progresso.crescida(i), v.regado]
		_prontas[i] = progresso.pronta(i)
		if agora != _estado[i]:
			_estado[i] = agora
			_vasos[i].rotation.z = 0.0
			_vasos[i].mesh = _vaso(v.flor, progresso.crescida(i), v.regado)


## Quem acabou de ser comprado ou mexido dá um pulo, e o Bud comemora.
func festejar(chave := "", vaso := -1) -> void:
	_bud.comemorar()
	var no: Node3D = _vasos[vaso] if vaso >= 0 and vaso < _vasos.size() else _objetos.get(chave)
	if no != null:
		var cheio := Vector3.ONE
		no.scale = cheio * 0.6
		create_tween().tween_property(no, "scale", cheio, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _ligar() -> void:
	_tela.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED
	_medir()


## Desenha no tamanho real da tela do aparelho, não no da interface esticada.
func _medir() -> void:
	if is_visible_in_tree() and size.x > 1.0:
		_tela.size = Vector2i((size * get_viewport().get_final_transform().get_scale()).max(Vector2(16, 16)))


func _montar_loja() -> void:
	var miudas := SurfaceTool.new()
	var moveis := SurfaceTool.new()
	_comodo(miudas, "floor.glb", 0.0)
	_por(miudas, "shelf-bags.glb", Vector3(-2.3, 0, -1.8), 0.0, MIUDO)
	_por(miudas, "shelf-end.glb", Vector3(2.4, 0, -1.8), 0.0, MIUDO)
	_por(miudas, "cash-register.glb", Vector3(0, 0, 0.5), 0.0, MIUDO)
	_por(moveis, "rug_oval_B.gltf", Vector3(0, 0, 2.6), 0.0, 1.1)
	_figura(miudas.commit(), _kenney)
	_figura(moveis.commit(), _kaykit)
	var pintura := Malha.new()
	placa(pintura, Transform3D(Basis.IDENTITY, Vector3(0, 3.35, -2.0)), 1.0)
	# Fundo alto, que só aparece com o aparelho deitado.
	pintura.caixa(Vector3(ESTUFA * 0.5, 6.0, -3.6), Vector3(40, 12, 0.2), Color("3a3352"))
	_figura(pintura.pronta(), _pintado)
	for chave: String in OBJETOS:
		var dados: Array = OBJETOS[chave]
		var st := SurfaceTool.new()
		_por(st, dados[0] + ".glb", Vector3.ZERO, 0.0, MIUDO)
		var no := _figura(st.commit(), _kenney)
		no.position = dados[1]
		no.rotation.y = dados[2]
		no.hide()
		_objetos[chave] = no


func _montar_estufa() -> void:
	var miudas := SurfaceTool.new()
	var moveis := SurfaceTool.new()
	_comodo(miudas, "floor-wood.glb", ESTUFA)
	for i in 3:
		_por(moveis, "table_medium_long.gltf", Vector3(ESTUFA + (i - 1) * 3.0, 0, -0.7), 0.0, 1.0)
	_figura(miudas.commit(), _kenney)
	_figura(moveis.commit(), _kaykit)
	var pintura := Malha.new()
	for lado: float in [-1.0, 1.0]:
		# Lâmpadas de cultivo penduradas em cima da bancada.
		var x := ESTUFA + lado * 2.4
		pintura.caixa(Vector3(x, 3.55, -0.9), Vector3(3.6, 0.16, 0.5), Color("e9e4f5"))
		pintura.caixa(Vector3(x, 3.45, -0.9), Vector3(3.4, 0.08, 0.4), Color("f08bff"))
		for ponta: float in [-1.4, 1.4]:
			pintura.vara(Vector3(x + ponta, 3.6, -0.9), Vector3(x + ponta, 12.0, -0.9), 0.02, 0.02, 4, Color("8b84a0"))
		pintura.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 1.3), Vector3(ESTUFA + 5.2, 0, 1.4 if lado > 0.0 else -1.7))
		Planta.pe(pintura)
		pintura.transformacao = Transform3D.IDENTITY
	_figura(pintura.pronta(), _pintado)


func _comodo(st: SurfaceTool, piso: String, x: float) -> void:
	for i in 6:
		for j in 5:
			_por(st, piso, Vector3(x - 7.5 + i * 3.0, 0, -1.5 + j * 3.0), 0.0, MIUDO)
		_por(st, "wall.glb", Vector3(x - 7.5 + i * 3.0, 0, -3.0), 0.0, MIUDO)


## Letreiro com a folha, usado dentro da loja e na fachada.
static func placa(m: Malha, onde: Transform3D, tamanho: float) -> void:
	m.transformacao = onde * Transform3D(Basis.from_scale(Vector3.ONE * tamanho), Vector3.ZERO)
	m.caixa(Vector3.ZERO, Vector3(1.7, 1.5, 0.16), Color("ffd23f"))
	m.caixa(Vector3(0, 0, 0.03), Vector3(1.5, 1.3, 0.16), Color("1f4a2c"))
	m.transformacao = m.transformacao * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, -0.35, 0.2))
	Planta.folha(m, 0.9, Color("8cf07a"), Color("56c94c"))
	m.transformacao = Transform3D.IDENTITY


static func _vaso(flor: int, crescida: float, regado: bool) -> ArrayMesh:
	var m := Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0.5, 0), 0.34, 0.48, 10, Color("e07a45"))
	m.vara(Vector3(0, 0.46, 0), Vector3(0, 0.62, 0), 0.55, 0.57, 10, Color("f59a66"))
	m.disco(0.48, 0.63, 10, MOLHADA if regado else TERRA)
	if flor < 0:
		return m.pronta()
	var porte: Vector3 = [Vector3(1.0, 1.0, 1.0), Vector3(1.15, 0.85, 1.15), Vector3(0.85, 1.25, 0.85)][flor]
	var cor: Color = [Color("7cc95a"), Color("8f66dc"), Color("c8f04a")][flor]
	m.transformacao = Transform3D(Basis.from_scale(porte * lerpf(0.35, 1.25, crescida)), Vector3(0, 0.62, 0))
	m.vara(Vector3.ZERO, Vector3(0, 0.95, 0), 0.07, 0.04, 5, Planta.ESCURO)
	Planta.saia(m, 0.2, 0.62, 5, 0.0)
	if crescida > 0.3:
		Planta.saia(m, 0.5, 0.5, 5, -0.2, 0.6)
	if crescida > 0.6:
		var antes := m.transformacao
		m.transformacao = antes * Transform3D(Basis.IDENTITY, Vector3(0, 0.75, 0))
		Planta.flor(m, 0.17 + 0.1 * crescida, 0.4, cor)
		m.transformacao = antes
	m.transformacao = Transform3D.IDENTITY
	if regado:
		for i in 5:
			var a := TAU * i / 5.0
			m.bola(Vector3(cos(a) * 0.4, 0.68, sin(a) * 0.4), Vector3(0.06, 0.08, 0.06), 5, 3, Color("8ad8ff"))
	return m.pronta()


func _figura(malha: Mesh, material: Material) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tela.add_child(no)
	return no


static func _por(st: SurfaceTool, peca: String, onde: Vector3, giro: float, escala: float) -> void:
	var partes := []
	var cena: Node = load(PECAS % peca).instantiate()
	Mapa.coletar(cena, Transform3D.IDENTITY, partes)
	cena.free()
	var base := Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * escala), onde)
	for parte: Array in partes:
		for s in parte[0].get_surface_count():
			# Vidro não usa a textura e o sombreador da loja é opaco.
			if (parte[0].surface_get_material(s) as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			st.append_from(parte[0], s, base * parte[1])


static func _com_textura(arquivo: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/cidade.gdshader")
	m.set_shader_parameter("textura", load(arquivo))
	return m
