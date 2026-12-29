class_name Tela
extends CanvasLayer

signal teste_pedido(ligado: bool)
signal quantidade_pedida(n: int)
signal nivel_pedido
signal medicao_pedida
signal evolucao_escolhida(indice: int)
signal recomeco_pedido

const QUANTIDADES: Array[int] = [500, 1000, 2000, 4000]
const ESPERA_ESCOLHA := 400

var _placar := Label.new()
var _numeros := Label.new()
var _aviso := Label.new()
var _botao_teste := Button.new()
var _painel := VBoxContainer.new()
var _margem := MarginContainer.new()
var _barra := ProgressBar.new()
var _escolha := ColorRect.new()
var _cartoes := VBoxContainer.new()
var _aceita_escolha_em := 0


func _ready() -> void:
	_margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_margem)
	var coluna := VBoxContainer.new()
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margem.add_child(coluna)

	var topo := HBoxContainer.new()
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(topo)
	_texto(_placar, 20)
	_placar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(_placar)
	_botao(_botao_teste, "Modo teste")
	_botao_teste.toggle_mode = true
	_botao_teste.toggled.connect(func(l: bool) -> void: teste_pedido.emit(l))
	topo.add_child(_botao_teste)

	_barra.show_percentage = false
	_barra.max_value = 1.0
	_barra.step = 0.0
	_barra.custom_minimum_size = Vector2(0, 12)
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color("4fc24a")
	_barra.add_theme_stylebox_override("fill", cheio)
	coluna.add_child(_barra)

	_texto(_numeros, 17)
	coluna.add_child(_numeros)

	var meio := Control.new()
	meio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	meio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(meio)

	_texto(_aviso, 26)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(_aviso)

	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(_painel)
	var linha := HBoxContainer.new()
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel.add_child(linha)
	for n in QUANTIDADES:
		var b := Button.new()
		_botao(b, str(n))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: quantidade_pedida.emit(n))
		linha.add_child(b)
	var linha2 := HBoxContainer.new()
	linha2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel.add_child(linha2)
	var evoluir := Button.new()
	_botao(evoluir, "Evoluir armas")
	evoluir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	evoluir.pressed.connect(func() -> void: nivel_pedido.emit())
	linha2.add_child(evoluir)
	var medir := Button.new()
	_botao(medir, "Medir tudo")
	medir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	medir.pressed.connect(func() -> void: medicao_pedida.emit())
	linha2.add_child(medir)
	_painel.hide()
	_montar_escolha()
	get_viewport().size_changed.connect(_ajustar_margens)
	_ajustar_margens()


## Parte de 0 a 1 da vida do personagem.
func vida(_parte: float) -> void:
	pass


func mostrar_fim(_nivel: int, _derrotados: int, _segundos: int) -> void:
	pass


func fechar_fim() -> void:
	pass


func progresso(parte: float) -> void:
	_barra.value = parte


func oferecer(opcoes: Array[Dictionary]) -> void:
	for velho in _cartoes.get_children():
		_cartoes.remove_child(velho)
		velho.queue_free()
	var titulo := Label.new()
	_texto(titulo, 30)
	titulo.text = "Subiu de nível! Escolha:"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cartoes.add_child(titulo)
	for i in opcoes.size():
		var b := Button.new()
		_botao(b, "%d. %s\n%s" % [i + 1, opcoes[i].titulo, opcoes[i].texto])
		b.custom_minimum_size = Vector2(0, 124)
		b.add_theme_font_size_override("font_size", 21)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(_escolher.bind(i))
		_cartoes.add_child(b)
	# Quem está clicando para atirar não deve escolher um cartão sem querer.
	_aceita_escolha_em = Time.get_ticks_msec() + ESPERA_ESCOLHA
	_escolha.show()


func fechar_escolha() -> void:
	_escolha.hide()


func _unhandled_key_input(evento: InputEvent) -> void:
	if _escolha.visible and evento.pressed and not evento.echo:
		var i: int = evento.physical_keycode - KEY_1
		if i >= 0 and i < _cartoes.get_child_count() - 1:
			_escolher(i)


func _escolher(i: int) -> void:
	if _escolha.visible and Time.get_ticks_msec() >= _aceita_escolha_em:
		evolucao_escolhida.emit(i)


func _montar_escolha() -> void:
	_escolha.color = Color(0.08, 0.05, 0.14, 0.72)
	_escolha.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_escolha)
	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	for lado in ["margin_left", "margin_right"]:
		margem.add_theme_constant_override(lado, 36)
	_escolha.add_child(margem)
	_cartoes.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartoes.add_theme_constant_override("separation", 16)
	margem.add_child(_cartoes)
	_escolha.hide()


func placar(texto: String) -> void:
	_placar.text = texto


func numeros(texto: String) -> void:
	_numeros.text = texto


func avisar(texto: String) -> void:
	_aviso.text = texto


func mostrar_teste(ligado: bool) -> void:
	_painel.visible = ligado
	_botao_teste.set_pressed_no_signal(ligado)
	_botao_teste.text = "Voltar ao jogo" if ligado else "Modo teste"


func _ajustar_margens() -> void:
	var topo := 12.0
	if OS.has_feature("mobile"):
		var escala := get_viewport().get_visible_rect().size.y / maxf(1.0, DisplayServer.window_get_size().y)
		topo += DisplayServer.get_display_safe_area().position.y * escala
	_margem.add_theme_constant_override("margin_top", int(topo))
	for lado in ["margin_left", "margin_right", "margin_bottom"]:
		_margem.add_theme_constant_override(lado, 14)


static func _texto(l: Label, tamanho: int) -> void:
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0.13, 0.1, 0.2))


static func _botao(b: Button, texto: String) -> void:
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", 18)
