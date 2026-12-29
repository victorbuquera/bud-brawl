class_name Vitrine
extends TextureRect
## O dispensário em 3D no alto da loja: balcão de um lado, estufa do outro.
## Tem mundo próprio, para a cidade poder ficar desligada enquanto a loja abre.

const PECAS := "res://modelos/loja/%s"
const ESTUFA := 18.0
const TERRA := Color("5a3a28")
const CORES: Array[Color] = [Color("7cc95a"), Color("8f66dc"), Color("c8f04a"), Color("ffd84a"), Color("ff8fc0"), Color("4fd0c0")]
const MOLHADA := Color("3a241a")
const PLACAS := 5
const ALTURA_DA_LUZ := 3.62
## Quanto a luz sobe no minigame, para a planta grande caber embaixo.
const SUBIDA := 2.05

var _tela := SubViewport.new()
var _camera := Camera3D.new()
var _bud := Boneco.new()
var _objetos := {}
## Nível em que cada móvel foi desenhado pela última vez.
var _niveis := {}
var _placas: MeshInstance3D
var _lampadas: MeshInstance3D
var _vasos: Array[MeshInstance3D] = []
var _estado: Array[String] = []
var _prontas: Array[bool] = []
var _kaykit := _com_textura("res://modelos/loja/furniturebits_texture.png")
var _pintado := Malha.material()
var _na_estufa := false
## Quando o minigame está aberto, a cena é desenhada no tamanho dele.
var _palco: Control
var _planta: Node3D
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
	if _palco != null:
		return
	var ate := ESTUFA if _na_estufa else 0.0
	_camera.position.x = lerpf(_camera.position.x, ate, 1.0 - exp(-9.0 * dt))
	for i in _vasos.size():
		if _prontas[i]:
			_vasos[i].rotation.z = sin(_tempo * 3.0 + i) * 0.06


func mostrar_estufa(sim: bool, ja := false) -> void:
	_na_estufa = sim
	_bud.position = Vector3(ESTUFA - 5.0, 0, 0.9) if sim else Vector3(0, 0.25, -0.7)
	_bud.rotation.y = 0.5 if sim else 0.0
	if ja:
		_enquadrar(ESTUFA if sim else 0.0)


## Deitada, a vitrine é quase quadrada: a câmera desce e olha para as prateleiras
## altas, em vez de encher o quadro de chão.
func _enquadrar(x: float) -> void:
	var larga := clampf((size.x / maxf(size.y, 1.0) - 1.0) / 1.1, 0.0, 1.0)
	_camera.look_at_from_position(Vector3(x, lerpf(5.6, 7.0, larga), 20.5), Vector3(x, lerpf(3.9, 1.85, larga), -0.6))


func atualizar(progresso: Progresso) -> void:
	# A Quantum Board toma o lugar das lâmpadas velhas.
	_lampadas.visible = progresso.nivel("quantum") == 0
	for chave: String in _objetos:
		var nivel := progresso.nivel(chave)
		_objetos[chave].visible = nivel > 0
		if nivel > 0 and _niveis.get(chave) != nivel:
			_niveis[chave] = nivel
			_objetos[chave].mesh = _acender(nivel) if chave == "quantum" else Moveis.montar(chave, nivel)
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


## Chega perto da bancada, tira os vasos e devolve o lugar da planta.
func aproximar(palco: Control) -> Node3D:
	_palco = palco
	palco.resized.connect(_medir)
	for v in _vasos:
		v.hide()
	for luz: Node3D in [_placas, _lampadas]:
		luz.position.y = SUBIDA
	_bud.position = Vector3(ESTUFA - 1.75, 0, 0.7)
	_bud.rotation.y = 0.35
	_planta = Node3D.new()
	_planta.position = Vector3(ESTUFA, 1.0, -0.7)
	_tela.add_child(_planta)
	_medir()
	return _planta


func afastar() -> void:
	_palco.resized.disconnect(_medir)
	_palco = null
	_planta.queue_free()
	for luz: Node3D in [_placas, _lampadas]:
		luz.position.y = 0.0
	mostrar_estufa(true, true)
	_medir()


## De 0 a 1 em cada lado da cena.
func na_tela(ponto: Vector3) -> Vector2:
	return _camera.unproject_position(ponto) / Vector2(_tela.size)


func _ligar() -> void:
	_tela.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED
	_medir()


## Desenha no tamanho real da tela do aparelho, não no da interface esticada.
func _medir() -> void:
	var lugar := size if _palco == null else _palco.size
	if is_visible_in_tree() and lugar.x > 1.0:
		if _palco == null:
			_enquadrar(_camera.position.x)
		else:
			var longe := maxf(4.5, 7.2 * lugar.x / lugar.y) / (2.0 * tan(deg_to_rad(_camera.fov * 0.5)))
			_camera.look_at_from_position(Vector3(ESTUFA, 3.8, longe), Vector3(ESTUFA, 2.95, -0.7))
		_tela.size = Vector2i((lugar * get_viewport().get_final_transform().get_scale()).max(Vector2(16, 16)))


func _montar_loja() -> void:
	var moveis := SurfaceTool.new()
	_por(moveis, "rug_oval_B.gltf", Vector3(0, 0, 3.0), 0.0, 1.25)
	_figura(moveis.commit(), _kaykit)
	var m := Malha.new()
	_piso(m, 0.0, Color("a8683c"))
	_parede(m, 0.0, Color("2f6b50"), Color("7c4a2c"))
	placa(m, Transform3D(Basis.IDENTITY, Vector3(0, 3.5, -2.8)), 0.95)
	for lado: float in [-1.0, 1.0]:
		for andar: float in [2.75, 5.0, 7.0]:
			_prateleira(m, Vector3(lado * 3.35, andar, -2.6), int(andar * 4.0 + lado))
	_luzinhas(m, 0.0, 4.55)
	_luzinhas(m, 0.0, 8.6)
	_balcao(m)
	_figura(m.pronta(), _pintado)
	_letreiro("DISPENSÁRIO", Vector3(0, 6.6, -2.7), Color("8cf07a"), Color("14532d"))
	_letreiro("DO BUD", Vector3(0, 5.6, -2.7), Color("ffd23f"), Color("8a4b10"))
	for chave: String in Moveis.LUGARES:
		var no := _figura(null, _pintado)
		no.position = Moveis.LUGARES[chave][0]
		no.rotation.y = Moveis.LUGARES[chave][1]
		_objetos[chave] = no


func _montar_estufa() -> void:
	var moveis := SurfaceTool.new()
	for i in 3:
		_por(moveis, "table_medium_long.gltf", Vector3(ESTUFA + (i - 1) * 3.0, 0, -0.7), 0.0, 1.0)
	_figura(moveis.commit(), _kaykit)
	var m := Malha.new()
	_piso(m, ESTUFA, Color("8a7a5c"))
	_vidraca(m)
	for lado: float in [-1.0, 1.0]:
		for z: float in [-1.9, 1.5]:
			m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3(ESTUFA + lado * 5.6, 0, z))
			if lado > 0.0 or z < 0.0:
				Planta.pe(m)
		for y: float in [4.7, 7.2]:
			_pendurada(m, Vector3(ESTUFA + lado * (4.9 if y < 5.0 else 2.2), y, -2.3))
	m.transformacao = Transform3D.IDENTITY
	_figura(m.pronta(), _pintado)
	var velhas := Malha.new()
	for lado: float in [-1.0, 1.0]:
		var x := ESTUFA + lado * 2.4
		velhas.caixa(Vector3(x, ALTURA_DA_LUZ + 0.1, -0.7), Vector3(3.7, 0.16, 0.6), Color("4a4260"))
		velhas.caixa(Vector3(x, ALTURA_DA_LUZ, -0.7), Vector3(3.5, 0.08, 0.5), Color("fff3c4"))
		_cabos(velhas, x, 1.4)
	_lampadas = _figura(velhas.pronta(), _pintado)
	_placas = _figura(null, _pintado)
	_objetos["quantum"] = _placas


## Uma placa por nível, do meio da bancada para as pontas.
static func _acender(quantas: int) -> ArrayMesh:
	var m := Malha.new()
	for i in mini(quantas, PLACAS):
		var x := ((i + 1) >> 1) * (2.1 if i % 2 else -2.1)
		m.transformacao = Transform3D(Basis.from_scale(Vector3(1.3, 1.5, 1.3)), Vector3(ESTUFA + x, ALTURA_DA_LUZ, -0.7))
		QuantumBoard.desenhar(m)
		m.transformacao = Transform3D.IDENTITY
		_cabos(m, ESTUFA + x, 0.8)
	return m.pronta()


static func _cabos(m: Malha, x: float, afastados: float) -> void:
	for lado: float in [-afastados, afastados]:
		m.vara(Vector3(x + lado, ALTURA_DA_LUZ + 0.1, -0.7), Vector3(x + lado, 14.0, -0.7), 0.02, 0.02, 4, Color("4a4260"))


## Tábuas mais claras perto do meio, como se a luz do teto caísse ali.
static func _piso(m: Malha, x: float, cor: Color) -> void:
	for i in 12:
		for j in 7:
			var onde := Vector3(x - 8.25 + i * 1.5, -0.05, -2.0 + j * 2.0)
			var tom := cor.darkened(0.08 * ((i * 5 + j * 3) % 3))
			m.caixa(onde, Vector3(1.44, 0.1, 1.94), _iluminar(tom, Vector2(onde.x - x, onde.z - 1.0).length() / 9.0))
	m.caixa(Vector3(x, -0.12, 4.0), Vector3(18, 0.1, 15), cor.darkened(0.6))


static func _iluminar(cor: Color, longe: float) -> Color:
	return cor.lightened(0.22).lerp(cor.darkened(0.5), clampf(longe, 0.0, 1.0))


static func _parede(m: Malha, x: float, cor: Color, madeira: Color) -> void:
	for i in 18:
		var k := x - 8.5 + i
		var longe := absf(k - x) / 9.0
		m.caixa(Vector3(k, 0.8, -3.0), Vector3(0.95, 1.6, 0.16), _iluminar(madeira.darkened(0.1 * (i % 2)), longe))
		for j in 6:
			var y := 2.6 + j * 2.0
			m.caixa(Vector3(k, y, -3.1), Vector3(1.0, 2.0, 0.1), _iluminar(cor.darkened(0.05 * (i % 2)), Vector2(k - x, (y - 4.0) * 0.8).length() / 9.0))
	m.caixa(Vector3(x, 1.65, -2.95), Vector3(18, 0.14, 0.24), madeira.lightened(0.25))


## Parede de vidro com mato do lado de fora.
static func _vidraca(m: Malha) -> void:
	for i in 9:
		var x := ESTUFA - 8.0 + i * 2.0
		for j in 6:
			var y := 1.7 + j * 2.1
			m.caixa(Vector3(x, y, -3.2), Vector3(2.0, 2.1, 0.05), _iluminar(Color("8fd3c4"), Vector2(x - ESTUFA, y - 4.0).length() / 14.0))
			m.caixa(Vector3(x, y - 1.05, -3.0), Vector3(2.0, 0.12, 0.12), Color("f4f1ea"))
		m.caixa(Vector3(x - 1.0, 6.0, -3.0), Vector3(0.12, 13.0, 0.14), Color("f4f1ea"))
		m.transformacao = Transform3D(Basis.from_scale(Vector3(1.5, 1.2 + 0.4 * (i % 3), 0.3)), Vector3(x, 0.6, -3.1))
		Planta.saia(m, 0.7, 0.9, 5, 0.3, i)
		m.transformacao = Transform3D.IDENTITY
	m.caixa(Vector3(ESTUFA, 0.35, -2.95), Vector3(18, 0.7, 0.3), Color("b5623c"))


## Tábua com potes de flor de várias cores.
static func _prateleira(m: Malha, onde: Vector3, sorte: int) -> void:
	m.caixa(onde, Vector3(3.3, 0.12, 0.6), Color("c98a52"))
	for lado: float in [-1.3, 1.3]:
		m.caixa(onde + Vector3(lado, -0.18, 0.05), Vector3(0.1, 0.3, 0.4), Color("6b3f25"))
	for i in 5:
		_pote(m, onde + Vector3((i - 2) * 0.62, 0.06, 0.05), [Color("7cc95a"), Color("8f66dc"), Color("c8f04a"), Color("4fa84a")][(i * 3 + sorte) % 4], 0.8 + 0.2 * ((i + sorte) % 2))


static func _pote(m: Malha, onde: Vector3, cor: Color, alto: float) -> void:
	m.vara(onde, onde + Vector3.UP * 0.5 * alto, 0.22, 0.22, 8, Color("d5eee6"))
	m.vara(onde + Vector3.UP * 0.06, onde + Vector3.UP * 0.4 * alto, 0.232, 0.232, 8, cor)
	m.vara(onde + Vector3.UP * 0.5 * alto, onde + Vector3.UP * (0.5 * alto + 0.1), 0.2, 0.2, 8, Color("e8b04a"))
	m.caixa(onde + Vector3(0, 0.23 * alto, 0.225), Vector3(0.2, 0.15, 0.03), Color("fdf6e6"))


static func _balcao(m: Malha) -> void:
	m.caixa(Vector3(0, 0.6, 0.7), Vector3(4.4, 1.2, 0.9), Color("8a5230"))
	for i in 5:
		m.caixa(Vector3((i - 2) * 0.86, 0.62, 1.17), Vector3(0.74, 0.86, 0.06), Color("3f9e5b") if i % 2 else Color("f4e6c4"))
	m.caixa(Vector3(0, 1.26, 0.72), Vector3(4.7, 0.14, 1.15), Color("e0a566"))
	for i in 3:
		_pote(m, Vector3(-1.95 + i * 0.52, 1.33, 0.8), [Color("8f66dc"), Color("7cc95a"), Color("c8f04a")][i], 1.0)
	# Balança e caixa registradora.
	m.caixa(Vector3(1.6, 1.5, 0.7), Vector3(0.9, 0.36, 0.7), Color("e8505b"))
	m.caixa(Vector3(1.6, 1.82, 0.5), Vector3(0.7, 0.34, 0.16), Color("2c3a4f"))
	m.caixa(Vector3(1.6, 1.84, 0.59), Vector3(0.54, 0.2, 0.02), Color("8cf07a"))
	m.caixa(Vector3(1.6, 1.6, 1.04), Vector3(0.7, 0.08, 0.05), Color("ffd23f"))


## Fio de lâmpadas em barriga, de ponta a ponta da parede.
static func _luzinhas(m: Malha, x: float, altura: float) -> void:
	var antes := Vector3(x - 8.0, altura, -2.7)
	for i in range(1, 33):
		var parte := i / 8.0
		var p := Vector3(x - 8.0 + i * 0.5, altura - 0.45 * sin(fmod(parte, 1.0) * PI), -2.7)
		m.vara(antes, p, 0.02, 0.02, 3, Color("21182f"))
		if i % 2:
			m.bola(p + Vector3.DOWN * 0.12, Vector3(0.1, 0.13, 0.1), 6, 4, [Color("ffe58a"), Color("ff9a5c"), Color("8cf07a")][i / 2 % 3])
		antes = p


static func _pendurada(m: Malha, onde: Vector3) -> void:
	m.transformacao = Transform3D(Basis.IDENTITY, onde)
	m.vara(Vector3(0, 0.3, 0), Vector3(0, 8, 0), 0.02, 0.02, 3, Color("4a4260"))
	m.vara(Vector3.ZERO, Vector3(0, 0.4, 0), 0.25, 0.42, 9, Color("f59a66"))
	Planta.saia(m, 0.4, 0.8, 6, -0.5)
	Planta.saia(m, 0.5, 0.6, 5, 0.2, 0.5)
	m.transformacao = Transform3D.IDENTITY


func _letreiro(texto: String, onde: Vector3, cor: Color, borda: Color) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 110
	l.outline_size = 34
	l.pixel_size = 0.0082
	l.modulate = cor
	l.outline_modulate = borda
	l.position = onde
	_tela.add_child(l)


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
	var porte: Vector3 = [Vector3(1.0, 1.0, 1.0), Vector3(1.15, 0.85, 1.15), Vector3(0.85, 1.25, 0.85), Vector3(1.05, 1.1, 1.05), Vector3(1.15, 0.95, 1.15), Vector3(0.95, 1.15, 0.95)][flor]
	m.transformacao = Transform3D(Basis.from_scale(porte * lerpf(0.35, 1.08, crescida)), Vector3(0, 0.62, 0))
	m.vara(Vector3.ZERO, Vector3(0, 0.95, 0), 0.07, 0.04, 5, Planta.ESCURO)
	Planta.saia(m, 0.2, 0.62, 5, 0.0)
	if crescida > 0.3:
		Planta.saia(m, 0.5, 0.5, 5, -0.2, 0.6)
	if crescida > 0.6:
		var antes := m.transformacao
		m.transformacao = antes * Transform3D(Basis.IDENTITY, Vector3(0, 0.75, 0))
		Planta.flor(m, 0.17 + 0.1 * crescida, 0.4, CORES[flor])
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
