class_name Vitrine
extends TextureRect
## O dispensário em 3D no alto da loja, sala por sala, com a câmera andando
## pelo prédio. O desenho das salas novas mora em `salas.gd`.
## Tem mundo próprio, para a cidade poder ficar desligada enquanto a loja abre.

## Tocaram em alguém da turma, no quartinho.
signal tocou(quem: int)
signal acordou
## Tocaram no quadro da folha, na parede do térreo.
signal tocou_no_quadro

const PECAS := "res://modelos/loja/%s"
## Em que sala fica cada vaso, na ordem de Predio.Sala.
const DOS_VASOS: Array[String] = ["quente", "fria", "sol"]
const NAS_PAREDES := { "prensa": ["PRENSA DO CAIO", Vector3(0, 6.95, -2.7)], "vitrine": ["NOSSAS FLORES", Vector3(0, 6.1, -2.7)] }
## O modelo e as cores de cada um de Predio.CONVIDADOS.
const CONVIDADOS: Array[Array] = [
	[preload("res://modelos/personagem/freguesa.gltf"), { "Skin": "e0a27a", "Pants": "35608f", "Shirt": "8cf07a", "Detail": "ffd23f", "Belt": "5b3a29", "Face": Vizinho.OLHOS, "Hair": "f4f1ea" }],
	[preload("res://modelos/personagem/ciclista.gltf"), { "Skin": "7a4e34", "Pants": "2b2636", "Shirt": "5fd0ff", "Detail": "ff5d73", "Belt": "2b2636", "Face": Vizinho.OLHOS, "Hair": "ff5d73" }],
	[preload("res://modelos/personagem/engravatado.gltf"), { "Skin": "f0bf9a", "Black": "5b3a29", "Belt": "2b1d1a", "Shirt": "fff4ec", "Details": "e8505b", "Face": Vizinho.OLHOS, "Hair": "d9d4e0" }],
	[preload("res://modelos/personagem/cauboi.gltf"), { "Skin": "c98660", "Jacket": "2b2636", "Top": "e8505b", "Scarf": "ffd23f", "HatBrown": "2b1d1a", "HatLightBrown": "8e5bd6", "Pants": "3a2f5c", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" }],
	[preload("res://modelos/personagem/freguesa.gltf"), { "Skin": "7a4e34", "Pants": "35528f", "Shirt": "f7f3ee", "Detail": "5fd0ff", "Belt": "2b2636", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" }],
]
## Onde fica o quadro da folha, na sala do térreo.
const ONDE_O_QUADRO := Vector3(0, 3.5, -2.8)
const TERRA := Color("5a3a28")
const MOLHADA := Color("3a241a")
const PLACAS := 5
const ALTURA_DA_LUZ := 3.62
## Quanto a luz sobe no minigame, para a planta grande caber embaixo.
const SUBIDA := 2.05
## O cochilo: quanto dura e onde nascem os roncos.
const COCHILO := 4.2
const RONCO := Vector3(0.45, 0.5, 0.4)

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
var sala := "loja"
## Manhã, tarde ou noite na janela do quartinho.
var hora := 0
var _janela := Janela.new(Salas.origem("quarto"))
var _pele := Malha.material()
var _dormindo := -1.0
var prensa: Extracao
var turma: Turma
var _nome_da_prensa: Label3D
var _roncos: Array[Label3D] = []
var _progresso: Progresso
var _ar := Environment.new()
var _olho := Vector3.ZERO
var _alvo := Vector3.ZERO
var _olho_ate := Vector3.ZERO
var _alvo_ate := Vector3.ZERO
## Cada sala é um nó, montado só na primeira vez que se entra nela.
var _salas := {}
var _vivos := {}
var _estados := {}
var _da_arvore := {}
var _letreiros: Array[Label3D] = []
var _precos: Array[Label3D] = []
var _convidado: Node3D
var _quem_veio := -1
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
	ar.environment = _ar
	_ar.background_mode = Environment.BG_COLOR
	_ar.background_color = Salas.ESCURO
	_tela.add_child(ar)
	_camera.fov = 34
	# Só a primeira camada: os shaders entendem que é a luz de dentro, sem hora do dia.
	_camera.cull_mask = 1
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.current = true
	_tela.add_child(_camera)
	_montar("loja")
	_montar("quente")
	_tela.add_child(_bud)
	_bud.montar(_pele)
	mostrar("loja", true)
	resized.connect(_medir)
	visibility_changed.connect(_ligar)
	_ligar()


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	_tempo += dt
	if sala == "quarto":
		turma.avancar(dt, _no_quadro, self)
	else:
		_bud.avancar(dt, 0.0, false)
	_dormir(dt)
	if prensa != null:
		prensa.avancar(dt)
	if _palco != null:
		return
	var k := 1.0 - exp(-7.0 * dt)
	_olho = _olho.lerp(_olho_ate, k)
	_alvo = _alvo.lerp(_alvo_ate, k)
	_camera.look_at_from_position(_olho, _alvo)
	_ar.background_color = _ar.background_color.lerp(Salas.CEU.get(sala, Salas.ESCURO), k)
	# As salas de onde se saiu somem quando o elevador chega.
	if _olho.distance_to(_olho_ate) < 0.05:
		for outra: String in _salas:
			_salas[outra].visible = outra == sala
	for i in _vasos.size():
		if _prontas[i]:
			_vasos[i].rotation.z = sin(_tempo * 3.0 + i) * 0.06


## Leva a câmera até a sala; `ja` chega sem passear pelo prédio.
func mostrar(qual: String, ja := false) -> void:
	sala = qual
	_largar_o_sono()
	if not _salas.has(qual):
		_montar(qual)
	_salas[qual].show()
	if _progresso != null:
		atualizar(_progresso)
	_bud.position = Salas.origem(qual) + Salas.BUD[qual][0]
	_bud.rotation.y = Salas.BUD[qual][1]
	# No quartinho quem aparece é a turma, com o Bud dela.
	_bud.visible = qual != "quarto"
	if turma != null:
		turma.calar()
	mouse_filter = Control.MOUSE_FILTER_STOP if qual in ["quarto", "loja"] else Control.MOUSE_FILTER_IGNORE
	# No quartinho a luz da janela também passa pelo corpo dele.
	_pele.shader = _janela.sala.shader if qual == "quarto" else Malha.SHADER
	_enquadrar()
	if ja:
		_olho = _olho_ate
		_alvo = _alvo_ate
		_camera.look_at_from_position(_olho, _alvo)
		_ar.background_color = Salas.CEU.get(sala, Salas.ESCURO)
		for outra: String in _salas:
			_salas[outra].visible = outra == sala


## Deitada, a vitrine é quase quadrada: a câmera desce e olha para as prateleiras
## altas, em vez de encher o quadro de chão. O alçapão se vê de cima.
func _enquadrar() -> void:
	var larga := clampf((size.x / maxf(size.y, 1.0) - 1.0) / 1.1, 0.0, 1.0)
	var o := Salas.origem(sala)
	if sala == "alcapao":
		_olho_ate = o + Vector3(0, lerpf(15.0, 14.0, larga), lerpf(12.0, 13.0, larga))
		_alvo_ate = o + Vector3(0, 0.3, lerpf(0.6, 1.0, larga))
		return
	var folga: Vector2 = Salas.FOLGA.get(sala, Vector2.ZERO) * larga
	# Quarto maior, câmera mais longe; em pé quase tudo já cabe.
	if sala == "quarto" and _progresso != null:
		for quem: int in Salas.LADO_DE:
			if _progresso.pode_escalar(quem):
				folga.y += lerpf(2.6, 0.6, larga)
	_olho_ate = o + Vector3(0, lerpf(5.6, 7.0, larga) + folga.x, 20.5 + folga.y)
	_alvo_ate = o + Vector3(0, lerpf(3.9, 1.85, larga) + folga.x, -0.6)


## No quartinho dá para tocar em cada um da turma; no térreo, no quadro.
func _gui_input(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	if sala == "quarto":
		accept_event()
		tocou.emit(turma.em(evento.position, _no_quadro))
	elif sala == "loja" and _area_do_quadro().has_point(evento.position):
		accept_event()
		tocou_no_quadro.emit()


## O quadro como aparece na tela, com uma folga para o dedo.
func _area_do_quadro() -> Rect2:
	var meio := Salas.origem("loja") + ONDE_O_QUADRO
	var canto := _no_quadro(meio + Vector3(-0.85, 0.75, 0))
	return Rect2(canto, _no_quadro(meio + Vector3(0.85, -0.75, 0)) - canto).abs().grow(12.0)


func cochilando() -> bool:
	return _dormindo >= 0.0


## Dorme no sofá enquanto o céu corre na janela até o próximo pedaço do dia.
## Quem chama já acertou a hora; aqui é só a imagem.
func cochilar() -> void:
	_dormindo = 0.0
	turma.dormir(true)


func _largar_o_sono() -> void:
	_dormindo = -1.0
	if turma != null:
		turma.dormir(false)
	for z in _roncos:
		z.hide()


func _dormir(dt: float) -> void:
	if sala != "quarto":
		return
	if not cochilando():
		_pintar_a_hora(hora)
		return
	_dormindo += dt
	# A hora já é a de depois: volta uma e vem vindo.
	_pintar_a_hora(hora - 1.0 + smoothstep(0.5, COCHILO - 0.5, _dormindo))
	var dormem := _dormindo < COCHILO - 0.7
	turma.dormir(dormem)
	var gente := turma.presentes()
	for i in _roncos.size():
		var parte := fposmod(_dormindo * 0.6 - i / 3.0, 1.0)
		var z := _roncos[i]
		z.visible = _dormindo * 0.6 > i / 3.0 and dormem
		z.position = turma.cabeca(gente[i % gente.size()]) + RONCO + Vector3(0.5 * parte + 0.15 * sin(parte * 9.0), 1.7 * parte, 0)
		z.scale = Vector3.ONE * (0.5 + 0.7 * parte)
		z.modulate.a = smoothstep(0.0, 0.15, parte) * (1.0 - smoothstep(0.7, 1.0, parte))
		z.outline_modulate.a = z.modulate.a
	if _dormindo >= COCHILO:
		_largar_o_sono()
		acordou.emit()


func _pintar_a_hora(instante: float) -> void:
	_janela.pintar(instante)
	for nome: String in ["origem", "ambiente", "rumo", "feixe", "abajur"]:
		_pele.set_shader_parameter(nome, _janela.sala.get_shader_parameter(nome))


## Um ponto do mundo, em pontos deste quadro.
func _no_quadro(ponto: Vector3) -> Vector2:
	return na_tela(ponto) * size


func atualizar(progresso: Progresso) -> void:
	_progresso = progresso
	_bud.por_oculos(progresso.oculos_no_rosto())
	if turma != null:
		turma.atualizar(progresso)
	# A Quantum Board toma o lugar das lâmpadas velhas.
	_lampadas.visible = progresso.nivel("quantum") == 0
	for chave: String in _objetos:
		var nivel := progresso.nivel(chave)
		_objetos[chave].visible = nivel > 0
		if nivel > 0 and _niveis.get(chave) != nivel:
			_niveis[chave] = nivel
			_objetos[chave].mesh = _acender(nivel) if chave == "quantum" else Moveis.montar(chave, nivel)
	for chave: String in _da_arvore:
		var nivel := progresso.arvore(chave)
		_da_arvore[chave].visible = nivel > 0
		if nivel > 0 and _niveis.get(chave) != nivel:
			_niveis[chave] = nivel
			_da_arvore[chave].mesh = Salas.objeto(chave, nivel)
	for qual: String in _vivos:
		var agora := Salas.estado(qual, progresso)
		if _estados.get(qual) != agora:
			_estados[qual] = agora
			var m := Malha.new()
			Salas.vivo(m, qual, progresso)
			_vivos[qual].mesh = m.pronta() if agora != "" else null
	_escrever(progresso)
	_receber(progresso.predio.festa)
	while _vasos.size() < progresso.vasos.size():
		var no := _figura(null, _pintado)
		_vasos.append(no)
		_estado.append("")
		_prontas.append(false)
	for i in _vasos.size():
		_vasos[i].visible = i < progresso.vasos.size()
		if not _vasos[i].visible:
			continue
		var onde := progresso.sala_de(i)
		var irmaos := progresso.vasos_da(onde)
		_vasos[i].position = Salas.origem(DOS_VASOS[onde]) + Vector3((irmaos.find(i) - (irmaos.size() - 1) * 0.5) * 1.85, 1.0, -0.7)
		var v := progresso.vasos[i]
		var agora := "%d %.2f %s" % [v.flor, progresso.crescida(i), v.regado]
		_prontas[i] = progresso.pronta(i)
		if agora != _estado[i]:
			_estado[i] = agora
			_vasos[i].rotation.z = 0.0
			_vasos[i].mesh = _vaso(v.flor, progresso.crescida(i), v.regado)


## O nome da loja em duas linhas e o preço de cada flor à venda.
func _escrever(p: Progresso) -> void:
	var nome: String = p.predio.nome_loja.to_upper()
	var corte := -1
	for i in nome.length():
		if nome[i] == " " and (corte < 0 or absi(i * 2 - nome.length()) < absi(corte * 2 - nome.length())):
			corte = i
	var linhas := [nome if corte < 0 else nome.left(corte), "" if corte < 0 else nome.substr(corte + 1)]
	for i in 2:
		_letreiros[i].text = linhas[i]
		_letreiros[i].font_size = mini(110, 1210 / maxi(1, linhas[i].length()))
	for i in _precos.size():
		var flor: int = p.predio.vitrine[i]
		_precos[i].text = "" if i >= p.vagas() else "Vazio" if flor < 0 else "Escondido" if p.predio.escondido else "Acabou" if p.tem(flor) == 0 else "%d de ouro" % p.preco_na_vitrine(i)


## O convidado da festa em pessoa, enquanto o pedido dele vale.
func _receber(festa: Dictionary) -> void:
	if not _salas.has("festa"):
		return
	var quem: int = festa.get("quem", -1)
	if quem != _quem_veio:
		_quem_veio = quem
		if _convidado != null:
			_convidado.queue_free()
			_convidado = null
		if quem >= 0:
			_convidado = Vizinho.vestir(CONVIDADOS[quem][0], CONVIDADOS[quem][1])
			_convidado.position = Vector3(2.7, 0, 0.9)
			_convidado.rotation.y = -0.5
			_salas.festa.add_child(_convidado)
	if _convidado != null:
		var tocador: AnimationPlayer = _convidado.find_children("*", "AnimationPlayer", true, false)[0]
		var gesto := "Victory" if festa.feita else "Idle"
		tocador.get_animation(gesto).loop_mode = Animation.LOOP_LINEAR
		if tocador.current_animation != gesto:
			tocador.play(gesto)


## Quem acabou de ser comprado ou mexido dá um pulo, e o Bud comemora.
func festejar(chave := "", vaso := -1) -> void:
	if sala != "quarto":
		_bud.comemorar()
	var no: Node3D = _vasos[vaso] if vaso >= 0 and vaso < _vasos.size() else _objetos.get(chave, _da_arvore.get(chave))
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
	var o := Salas.origem(sala)
	_bud.position = o + Vector3(-1.75, 0, 0.7)
	_bud.rotation.y = 0.35
	_planta = Node3D.new()
	_planta.position = o + Vector3(0, 1.0, -0.7)
	_tela.add_child(_planta)
	_medir()
	return _planta


## Chega perto da prensa, no minigame dela.
func aproximar_da_prensa(palco: Control) -> void:
	if sala != "prensa":
		mostrar("prensa", true)
	for outra: String in _salas:
		_salas[outra].visible = outra == sala
	# O quadro do minigame ficaria em cima do letreiro.
	_nome_da_prensa.hide()
	_palco = palco
	palco.resized.connect(_medir)
	_medir()


func afastar() -> void:
	if _nome_da_prensa != null:
		_nome_da_prensa.show()
	_palco.resized.disconnect(_medir)
	_palco = null
	if _planta != null:
		_planta.queue_free()
		_planta = null
	for luz: Node3D in [_placas, _lampadas]:
		luz.position.y = 0.0
	mostrar(sala, true)
	_medir()


## De 0 a 1 em cada lado da cena.
func na_tela(ponto: Vector3) -> Vector2:
	return _camera.unproject_position(ponto) / Vector2(_tela.size)


func _ligar() -> void:
	if not is_visible_in_tree():
		_largar_o_sono()
	_tela.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED
	_medir()


## Desenha no tamanho real da tela do aparelho, não no da interface esticada.
func _medir() -> void:
	var lugar := size if _palco == null else _palco.size
	if is_visible_in_tree() and lugar.x > 1.0:
		if _palco == null:
			_enquadrar()
			_olho = _olho_ate
			_alvo = _alvo_ate
			_camera.look_at_from_position(_olho, _alvo)
		elif sala == "prensa":
			var longe := maxf(6.4, 7.4 * lugar.x / lugar.y) / (2.0 * tan(deg_to_rad(_camera.fov * 0.5)))
			_camera.look_at_from_position(Salas.origem(sala) + Vector3(0, 3.7, longe), Salas.origem(sala) + Vector3(0, 2.6, 0.3))
		else:
			var longe := maxf(4.5, 7.2 * lugar.x / lugar.y) / (2.0 * tan(deg_to_rad(_camera.fov * 0.5)))
			_camera.look_at_from_position(Salas.origem(sala) + Vector3(0, 3.8, longe), Salas.origem(sala) + Vector3(0, 2.95, -0.7))
		_tela.size = Vector2i((lugar * get_viewport().get_final_transform().get_scale()).max(Vector2(16, 16)))


func _montar(qual: String) -> void:
	var no := Node3D.new()
	no.position = Salas.origem(qual)
	_salas[qual] = no
	_tela.add_child(no)
	if qual == "loja":
		_montar_loja()
	elif qual == "quente":
		_montar_estufa()
	else:
		var m := Malha.new()
		Salas.fixo(m, qual)
		_figura(m.pronta(), _janela.sala if qual == "quarto" else _pintado, no)
		_vivos[qual] = _figura(null, _pintado, no)
	if qual == "prensa":
		prensa = Extracao.new()
		prensa.position = Vector3(0, 0, -0.6)
		no.add_child(prensa)
		prensa.montar(_pintado)
	if qual == "quarto":
		turma = Turma.new()
		no.add_child(turma)
		turma.montar(_pele, self)
		var vidro := QuadMesh.new()
		vidro.size = Janela.VIDRO
		_figura(vidro, _janela.vidro, no).position = Janela.MEIO + Vector3(0, 0, 0.15)
		for i in 3:
			_roncos.append(_letreiro("Z", RONCO, Color("fff4ec"), Color("3b2f5c"), no))
			_roncos[i].hide()
	if NAS_PAREDES.has(qual):
		var nome := _letreiro(NAS_PAREDES[qual][0], NAS_PAREDES[qual][1], Color("ffd23f"), Color("4a2c4a"), no)
		nome.font_size = 80
		if qual == "prensa":
			_nome_da_prensa = nome
	if qual == "vitrine":
		for x in Salas.FLORES_DA_VAGA:
			var l := _letreiro("", Vector3(x, 1.0, 0.0), Color("fff4ec"), Color("21182f"), no)
			l.font_size = 52
			_precos.append(l)
	for chave: String in Salas.OBJETOS:
		if Salas.OBJETOS[chave][0] == qual:
			var o := _figura(null, _janela.sala if qual == "quarto" else _pintado, no)
			o.position = Salas.OBJETOS[chave][1]
			o.rotation.y = Salas.OBJETOS[chave][2]
			_da_arvore[chave] = o


func _montar_loja() -> void:
	var moveis := SurfaceTool.new()
	_por(moveis, "rug_oval_B.gltf", Vector3(0, 0, 3.0), 0.0, 1.25)
	_figura(moveis.commit(), _kaykit, _salas.loja)
	var m := Malha.new()
	_piso(m, 0.0, Color("a8683c"))
	_parede(m, 0.0, Color("2f6b50"), Color("7c4a2c"))
	placa(m, Transform3D(Basis.IDENTITY, ONDE_O_QUADRO), 0.95)
	for lado: float in [-1.0, 1.0]:
		for andar: float in [2.75, 5.0, 7.0]:
			_prateleira(m, Vector3(lado * 3.35, andar, -2.6), int(andar * 4.0 + lado))
	_luzinhas(m, 0.0, 4.55)
	_luzinhas(m, 0.0, 8.6)
	_balcao(m)
	_figura(m.pronta(), _pintado, _salas.loja)
	_letreiros.append(_letreiro("", Vector3(0, 6.6, -2.7), Color("8cf07a"), Color("14532d"), _salas.loja))
	_letreiros.append(_letreiro("", Vector3(0, 5.6, -2.7), Color("ffd23f"), Color("8a4b10"), _salas.loja))
	for chave: String in Moveis.LUGARES:
		var no := _figura(null, _pintado, _salas.loja)
		no.position = Moveis.LUGARES[chave][0]
		no.rotation.y = Moveis.LUGARES[chave][1]
		_objetos[chave] = no


func _montar_estufa() -> void:
	var moveis := SurfaceTool.new()
	for i in 3:
		_por(moveis, "table_medium_long.gltf", Vector3((i - 1) * 3.0, 0, -0.7), 0.0, 1.0)
	_figura(moveis.commit(), _kaykit, _salas.quente)
	var m := Malha.new()
	_piso(m, 0.0, Color("8a7a5c"))
	_vidraca(m)
	for lado: float in [-1.0, 1.0]:
		for z: float in [-1.9, 1.5]:
			m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3(lado * 5.6, 0, z))
			if lado > 0.0 or z < 0.0:
				Planta.pe(m, 1 if lado > 0.0 else 2 if z < 0.0 else 4)
		for y: float in [4.7, 7.2]:
			_pendurada(m, Vector3(lado * (4.9 if y < 5.0 else 2.2), y, -2.3))
	m.transformacao = Transform3D.IDENTITY
	_figura(m.pronta(), _pintado, _salas.quente)
	var velhas := Malha.new()
	for lado: float in [-1.0, 1.0]:
		var x := lado * 2.4
		velhas.caixa(Vector3(x, ALTURA_DA_LUZ + 0.1, -0.7), Vector3(3.7, 0.16, 0.6), Color("4a4260"))
		velhas.caixa(Vector3(x, ALTURA_DA_LUZ, -0.7), Vector3(3.5, 0.08, 0.5), Color("fff3c4"))
		_cabos(velhas, x, 1.4)
	_lampadas = _figura(velhas.pronta(), _pintado, _salas.quente)
	_placas = _figura(null, _pintado, _salas.quente)
	_objetos["quantum"] = _placas


## Uma placa por nível, do meio da bancada para as pontas.
static func _acender(quantas: int) -> ArrayMesh:
	var m := Malha.new()
	for i in mini(quantas, PLACAS):
		var x := ((i + 1) >> 1) * (2.1 if i % 2 else -2.1)
		m.transformacao = Transform3D(Basis.from_scale(Vector3(1.3, 1.5, 1.3)), Vector3(x, ALTURA_DA_LUZ, -0.7))
		QuantumBoard.desenhar(m)
		m.transformacao = Transform3D.IDENTITY
		_cabos(m, x, 0.8)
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
		var x := -8.0 + i * 2.0
		for j in 6:
			var y := 1.7 + j * 2.1
			m.caixa(Vector3(x, y, -3.2), Vector3(2.0, 2.1, 0.05), _iluminar(Color("8fd3c4"), Vector2(x, y - 4.0).length() / 14.0))
			m.caixa(Vector3(x, y - 1.05, -3.0), Vector3(2.0, 0.12, 0.12), Color("f4f1ea"))
		m.caixa(Vector3(x - 1.0, 6.0, -3.0), Vector3(0.12, 13.0, 0.14), Color("f4f1ea"))
		m.transformacao = Transform3D(Basis.from_scale(Vector3(1.5, 1.2 + 0.4 * (i % 3), 0.3)), Vector3(x, 0.6, -3.1))
		Planta.saia(m, 0.7, 0.9, 5, 0.3, i)
		m.transformacao = Transform3D.IDENTITY
	m.caixa(Vector3(0, 0.35, -2.95), Vector3(18, 0.7, 0.3), Color("b5623c"))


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


func _letreiro(texto: String, onde: Vector3, cor: Color, borda: Color, pai: Node3D) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 110
	l.outline_size = 34
	l.pixel_size = 0.0082
	l.modulate = cor
	l.outline_modulate = borda
	l.position = onde
	pai.add_child(l)
	return l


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
	m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * lerpf(0.35, 1.08, crescida)), Vector3(0, 0.62, 0))
	Planta.especie(m, flor, crescida)
	m.transformacao = Transform3D.IDENTITY
	if regado:
		for i in 5:
			var a := TAU * i / 5.0
			m.bola(Vector3(cos(a) * 0.4, 0.68, sin(a) * 0.4), Vector3(0.06, 0.08, 0.06), 5, 3, Color("8ad8ff"))
	return m.pronta()


func _figura(malha: Mesh, material: Material, pai: Node = _tela) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(no)
	return no


static func _por(st: SurfaceTool, peca: String, onde: Vector3, giro: float, escala: float) -> void:
	var partes := []
	var cena: Node = load(PECAS % peca).instantiate()
	Pecas.coletar(cena, Transform3D.IDENTITY, partes)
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
