class_name MenuSom
extends CanvasLayer
## Volume da música, dos efeitos e dos passos, cada um na sua barra, e o
## caminho para os jogos salvos.
## Abre da partida, da cidade e da loja.

signal fechou
signal saves_pedidos

const NOMES := { "Musica": "Música", "Efeitos": "Efeitos", "Passos": "Passos" }
## O que toca ao soltar a barra, para ouvir como ficou.
const AMOSTRAS := { "Efeitos": "achou", "Passos": "pisada_areia" }

var sons: Sons
var barras := {}
var _fundo := ColorRect.new()
var _liga := Button.new()
var _quadro := PanelContainer.new()


func _init(quais: Sons, tema: Theme) -> void:
	sons = quais
	layer = 20
	hide()
	_fundo.theme = tema
	_fundo.color = Color(0.08, 0.05, 0.14, 0.78)
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fundo)
	var meio := CenterContainer.new()
	meio.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.add_child(meio)
	_quadro.add_theme_stylebox_override("panel", Tela.caixa(Tela.FUNDO, Tela.OURO, 4, 26, 24))
	meio.add_child(_quadro)
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = 400
	coluna.add_theme_constant_override("separation", 14)
	_quadro.add_child(coluna)
	var titulo := Loja._rotulo("Opções", 36, Tela.OURO)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)
	for canal: String in Sons.CANAIS:
		var topo := HBoxContainer.new()
		var nome := Loja._rotulo(NOMES[canal], 23, Color.WHITE)
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		topo.add_child(nome)
		var quanto := Loja._rotulo("", 23, Tela.OURO)
		topo.add_child(quanto)
		coluna.add_child(topo)
		var barra := Barra.new()
		barra.mudou.connect(func(valor: float) -> void:
			sons.definir_volume(canal, valor)
			quanto.text = "%d%%" % roundi(valor * 100.0))
		barra.soltou.connect(func() -> void:
			sons.guardar_opcoes()
			if AMOSTRAS.has(canal):
				sons.tocar(AMOSTRAS[canal]))
		coluna.add_child(barra)
		barras[canal] = barra
	Tela._botao(_liga, "")
	_liga.custom_minimum_size.y = 60
	_liga.add_theme_constant_override("icon_max_width", 30)
	_liga.add_theme_font_size_override("font_size", 21)
	_liga.pressed.connect(func() -> void:
		sons.alternar()
		_mostrar_liga()
		sons.tocar("toque"))
	coluna.add_child(_liga)
	var saves := Loja._botao("Jogos salvos", func() -> void: saves_pedidos.emit())
	saves.custom_minimum_size.y = 60
	saves.add_theme_font_size_override("font_size", 21)
	coluna.add_child(saves)
	var pronto := Loja._botao("Pronto", fechar)
	pronto.custom_minimum_size.y = 72
	pronto.add_theme_font_size_override("font_size", 27)
	pronto.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 3, 18))
	pronto.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 3, 18))
	coluna.add_child(pronto)
	var versao := Loja._rotulo("Versão %s" % ProjectSettings.get_setting("application/config/version"), 17, Color(1, 1, 1, 0.6))
	versao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(versao)


func abrir() -> void:
	for canal: String in barras:
		barras[canal].definir(sons.volumes[canal])
	_mostrar_liga()
	show()
	sons.tocar("toque")


func fechar() -> void:
	if visible:
		hide()
		sons.tocar("toque")
		fechou.emit()


func _mostrar_liga() -> void:
	_liga.text = "Som ligado" if sons.ligado else "Som desligado"
	_liga.icon = preload("res://icones/som.svg") if sons.ligado else preload("res://icones/mudo.svg")


## Com o menu aberto, nenhuma tecla chega ao jogo.
func _input(evento: InputEvent) -> void:
	if visible and evento is InputEventKey:
		if evento.pressed and not evento.echo and evento.physical_keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER]:
			fechar()
		get_viewport().set_input_as_handled()


## Barra gorda, boa de arrastar com o dedo.
class Barra extends Control:
	signal mudou(valor: float)
	signal soltou

	const BOTAO := 18.0

	var valor := 0.0
	var _pega := false

	func _init() -> void:
		custom_minimum_size = Vector2(0, 48)

	func definir(novo: float) -> void:
		valor = clampf(snappedf(novo, 0.05), 0.0, 1.0)
		queue_redraw()
		mudou.emit(valor)

	func _gui_input(evento: InputEvent) -> void:
		if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
			_pega = evento.pressed
			if _pega:
				_seguir(evento.position.x)
			else:
				soltou.emit()
			accept_event()
		elif evento is InputEventMouseMotion and _pega:
			_seguir(evento.position.x)
			accept_event()

	func _seguir(x: float) -> void:
		definir((x - BOTAO) / maxf(1.0, size.x - BOTAO * 2.0))

	func _draw() -> void:
		var x := lerpf(BOTAO, size.x - BOTAO, valor)
		var y := size.y * 0.5
		draw_style_box(Tela.caixa(Color(Tela.ESCURO, 0.9), Color("7a5cb5"), 2, 11), Rect2(0, y - 11, size.x, 22))
		if valor > 0.0:
			draw_style_box(Tela.caixa(Tela.VERDE, Tela.ESCURO, 2, 11), Rect2(0, y - 11, x, 22))
		draw_circle(Vector2(x, y), BOTAO, Tela.ESCURO, true, -1, true)
		draw_circle(Vector2(x, y), BOTAO - 3, Tela.OURO, true, -1, true)
