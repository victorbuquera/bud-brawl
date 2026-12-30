class_name Titulo
extends CanvasLayer
## A tela de título: logo em cima, o Bud e o Caramelo na frente da loja com um
## pouco de fumaça, e os botões Jogar, Opções e Jogos salvos.
## Só existe ao abrir o jogo; `Principal` a joga fora quando a partida começa.

signal jogar_pedido
signal opcoes_pedidas
signal saves_pedidos

## Na calçada da loja, do lado de cá da rua.
const LUGAR := Vector3(10, 0, -34.6)
const CARAMELO_AO_LADO := Vector3(1.15, 0, 0.35)
const CAMERA := Vector3(0.5, 1.75, 7.3)
const OLHA_PARA := Vector3(0.5, 1.5, 0)
const ENTRE_NUVENS := 0.3
const LOGO := Vector2(410, 328)

var _mundo := Node3D.new()
var _bud := Jogador.new()
var _caramelo := Cachorro.new()
var _nuvens := Nevoa.new()
var _proxima_nuvem := 0.0
var _margem := MarginContainer.new()
var _logo := TextureRect.new()
var _botoes := BoxContainer.new()
var _jogar: Button


func _init(tema: Theme) -> void:
	add_child(_mundo)
	_mundo.position = LUGAR
	_mundo.add_child(_bud)
	_bud.rotation.y = 0.12
	_mundo.add_child(_caramelo)
	_caramelo.position = CARAMELO_AO_LADO
	_caramelo.rotation.y = -0.3
	# Sentado e abanando o rabo, sem sair do lugar.
	_caramelo.carona = true
	# As nuvens são postas em lugar do mundo, e não do cenário.
	_nuvens.top_level = true
	_mundo.add_child(_nuvens)
	# Escurece o alto, senão a fachada briga com o logo.
	var cores := Gradient.new()
	cores.set_color(0, Color(Tela.FUNDO, 0.96))
	cores.set_color(1, Color(Tela.FUNDO, 0.0))
	var degrade := GradientTexture2D.new()
	degrade.gradient = cores
	degrade.fill_to = Vector2(0, 1)
	var ceu := TextureRect.new()
	ceu.texture = degrade
	ceu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ceu.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ceu.anchor_bottom = 0.5
	add_child(Tela._solta(ceu))
	_margem.theme = tema
	_margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_margem)
	var coluna := VBoxContainer.new()
	_margem.add_child(coluna)
	Tela._arrumar_imagem(_logo, 0.0)
	_logo.texture = preload("res://icones/logo.svg")
	_logo.custom_minimum_size = LOGO
	_logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.add_child(_logo)
	var meio := Control.new()
	meio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(Tela._solta(meio))
	_botoes.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_botoes.add_theme_constant_override("separation", 12)
	coluna.add_child(_botoes)
	_jogar = _novo_botao("Jogar", jogar_pedido, 76, 32)
	for estado: String in ["normal", "hover"]:
		_jogar.add_theme_stylebox_override(estado, Tela.caixa(Color("3f9e3b") if estado == "normal" else Color("4fb84a"), Tela.VERDE, 3, 18))
	_novo_botao("Opções", opcoes_pedidas, 56, 22)
	_novo_botao("Jogos salvos", saves_pedidos, 56, 22)


func _ready() -> void:
	get_viewport().size_changed.connect(_arrumar)
	_arrumar()


func _novo_botao(texto: String, sinal: Signal, altura: float, letra: int) -> Button:
	var b := Loja._botao(texto, func() -> void: sinal.emit())
	b.custom_minimum_size = Vector2(330, altura)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", letra)
	_botoes.add_child(b)
	return b


## Em pé, os botões vão um embaixo do outro; deitado, lado a lado.
func _arrumar() -> void:
	var tela := get_viewport().get_visible_rect().size
	_botoes.vertical = tela.y > tela.x
	var topo := 24.0
	if OS.has_feature("mobile"):
		topo += DisplayServer.get_display_safe_area().position.y * tela.y / maxf(1.0, DisplayServer.window_get_size().y)
	_margem.add_theme_constant_override("margin_top", int(topo))
	_margem.add_theme_constant_override("margin_bottom", 32)


func avancar(dt: float, camera: Camera3D) -> void:
	_bud.avancar(dt)
	_caramelo.avancar(dt, LUGAR)
	_nuvens.avancar(dt)
	_proxima_nuvem -= dt
	if _proxima_nuvem <= 0.0:
		_proxima_nuvem = ENTRE_NUVENS
		_nuvens.visible = true
		# Rente ao chão e dos lados, para não cobrir os dois.
		var lado := -1.0 if randf() < 0.5 else 1.0
		var onde := LUGAR + Vector3(0.5 + lado * randf_range(1.3, 3.4), randf_range(0.0, 0.5), randf_range(-1.5, 0.3))
		_nuvens._soltar(onde, Vector3(-lado * 0.3, 0.45, 0), randf_range(0.7, 1.2), randf_range(3.5, 5.0))
	camera.look_at_from_position(LUGAR + CAMERA, LUGAR + OLHA_PARA)


## Enter também começa o jogo. Os menus que abrem por cima pegam a tecla antes.
func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.pressed and not evento.echo and evento.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		jogar_pedido.emit()
