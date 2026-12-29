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
const ESPERA_FIM := 600

var _placar := Label.new()
var _numeros := Label.new()
var _aviso := Label.new()
var _botao_teste := Button.new()
var _painel := VBoxContainer.new()
var _margem := MarginContainer.new()
var _barra := ProgressBar.new()
var _barra_vida := ProgressBar.new()
var _escolha := ColorRect.new()
var _cartoes := VBoxContainer.new()
var _aceita_escolha_em := 0
var _fim := ColorRect.new()
var _resumo := Label.new()
var _botao_de_novo := Button.new()
var _aceita_recomeco_em := 0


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
	_placar.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	topo.add_child(_placar)
	_botao(_botao_teste, "Modo teste")
	_botao_teste.toggle_mode = true
	_botao_teste.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_botao_teste.toggled.connect(func(l: bool) -> void: teste_pedido.emit(l))
	topo.add_child(_botao_teste)

	_medida(_barra_vida, 22, Color("f0384a"))
	_barra_vida.value = 1.0
	coluna.add_child(_barra_vida)
	_medida(_barra, 12, Color("4fc24a"))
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
	_montar_fim()
	get_viewport().size_changed.connect(_ajustar_margens)
	_ajustar_margens()


## Parte de 0 a 1 da vida do personagem.
func vida(parte: float) -> void:
	_barra_vida.value = parte


func mostrar_fim(nivel: int, derrotados: int, segundos: int) -> void:
	@warning_ignore("integer_division")
	var minutos := segundos / 60
	_resumo.text = "Você aguentou %d:%02d\nNível: %d\nDerrotados: %d" % [minutos, segundos % 60, nivel, derrotados]
	# O dedo que estava andando na hora da derrota não deve recomeçar sem querer.
	_aceita_recomeco_em = Time.get_ticks_msec() + ESPERA_FIM
	_fim.show()


func fechar_fim() -> void:
	_fim.hide()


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
		# Um clique que começou antes da espera não pode escolher ao soltar.
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		b.pressed.connect(_escolher.bind(i))
		_cartoes.add_child(b)
	# Quem está clicando para atirar não deve escolher um cartão sem querer.
	_aceita_escolha_em = Time.get_ticks_msec() + ESPERA_ESCOLHA
	_escolha.show()


func fechar_escolha() -> void:
	_escolha.hide()


func _unhandled_key_input(evento: InputEvent) -> void:
	if _fim.visible:
		if evento.pressed and not evento.echo and evento.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_recomecar()
		return
	if _escolha.visible and evento.pressed and not evento.echo:
		var i: int = evento.physical_keycode - KEY_1
		if i >= 0 and i < _cartoes.get_child_count() - 1:
			_escolher(i)


func _escolher(i: int) -> void:
	if _escolha.visible and Time.get_ticks_msec() >= _aceita_escolha_em:
		evolucao_escolhida.emit(i)


func _recomecar() -> void:
	if _fim.visible and Time.get_ticks_msec() >= _aceita_recomeco_em:
		recomeco_pedido.emit()


func _montar_fim() -> void:
	_fim.color = Color(0.08, 0.05, 0.14, 0.86)
	_fim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fim)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 32)
	_fim.add_child(coluna)
	var titulo := Label.new()
	_texto(titulo, 46)
	titulo.text = "A larica venceu!"
	titulo.add_theme_color_override("font_color", Color("ffd23f"))
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)
	_texto(_resumo, 28)
	_resumo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(_resumo)
	_botao(_botao_de_novo, "De novo")
	_botao_de_novo.custom_minimum_size = Vector2(320, 104)
	_botao_de_novo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_botao_de_novo.add_theme_font_size_override("font_size", 34)
	# Vale o instante em que o dedo encosta, não o em que ele solta.
	_botao_de_novo.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	for estado: String in ["normal", "hover", "pressed"]:
		var fundo := StyleBoxFlat.new()
		fundo.bg_color = Color("3f9e3b") if estado != "hover" else Color("4fb84a")
		fundo.set_corner_radius_all(16)
		_botao_de_novo.add_theme_stylebox_override(estado, fundo)
	_botao_de_novo.pressed.connect(_recomecar)
	coluna.add_child(_botao_de_novo)
	_fim.hide()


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
	# Espaços fixos dentro de cada arma: a linha só quebra depois de um "+".
	_placar.text = texto.replace(" ", "\u00a0").replace("+\u00a0", "+ ")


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


static func _medida(barra: ProgressBar, altura: float, cor: Color) -> void:
	barra.show_percentage = false
	barra.max_value = 1.0
	barra.step = 0.0
	barra.custom_minimum_size = Vector2(0, altura)
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = cor
	cheio.set_corner_radius_all(4)
	barra.add_theme_stylebox_override("fill", cheio)
	var vazio := StyleBoxFlat.new()
	vazio.bg_color = Color(0.08, 0.05, 0.14, 0.8)
	vazio.set_corner_radius_all(4)
	barra.add_theme_stylebox_override("background", vazio)


static func _botao(b: Button, texto: String) -> void:
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", 18)
