class_name MenuSaves
extends CanvasLayer
## A lista dos jogos guardados: continuar outro, começar um novo ou apagar.

signal escolhido(qual: int)

var sons: Sons
var _fundo := ColorRect.new()
var _quadro := PanelContainer.new()
var _lista := VBoxContainer.new()
var _aviso: Label
## Qual está com a pergunta "Tem certeza?" aberta, ou -1.
var _certeza := -1
## Na tela de título ninguém está jogando ainda: o jogo atual também se escolhe.
var _no_titulo := false


func _init(quais: Sons, tema: Theme) -> void:
	sons = quais
	layer = 21
	hide()
	_fundo.theme = tema
	_fundo.color = Color(0.08, 0.05, 0.14, 0.86)
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fundo)
	var meio := CenterContainer.new()
	meio.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.add_child(meio)
	_quadro.add_theme_stylebox_override("panel", Tela.caixa(Tela.FUNDO, Tela.OURO, 4, 26, 20))
	meio.add_child(_quadro)
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = 460
	coluna.add_theme_constant_override("separation", 12)
	_quadro.add_child(coluna)
	var titulo := Loja._rotulo("Jogos salvos", 34, Tela.OURO)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)
	_lista.add_theme_constant_override("separation", 10)
	coluna.add_child(_lista)
	_aviso = Loja._rotulo("Trocar de jogo encerra a partida de agora.\nO ouro dela fica guardado.", 17, Color("cdbff0"))
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(_aviso)
	var voltar := Loja._botao("Voltar", fechar)
	voltar.custom_minimum_size.y = 60
	coluna.add_child(voltar)


func abrir(na_partida: bool, no_titulo := false) -> void:
	_no_titulo = no_titulo
	_certeza = -1
	_aviso.visible = na_partida
	_refazer()
	show()
	sons.tocar("toque")


func fechar() -> void:
	if visible:
		hide()
		sons.tocar("toque")


func _refazer() -> void:
	Tela._esvaziar(_lista)
	for qual in Saves.QUANTOS:
		_lista.add_child(_cartao(qual))


func _cartao(qual: int) -> Control:
	var este := qual == Saves.atual()
	var r := Saves.resumo(qual)
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("2d2148"), Tela.OURO if este else Color("7a5cb5"), 3 if este else 2, 16, 10))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	quadro.add_child(linha)
	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", 2)
	linha.add_child(textos)
	var nome := Loja._rotulo("%d. %s" % [qual + 1, r.nome if not r.is_empty() else "Jogo novo" if este and not _no_titulo else "Vazio"], 21, Tela.OURO if este else Color.WHITE)
	nome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nome.custom_minimum_size.x = 120
	textos.add_child(nome)
	if not r.is_empty():
		textos.add_child(Loja._rotulo("%d andar%s, %d de ouro" % [r.andares, "" if r.andares == 1 else "es", r.ouro], 17, Color.WHITE))
		if not este or _no_titulo:
			textos.add_child(Loja._rotulo("Jogado em " + r.quando, 15, Color("cdbff0")))
	if este and not _no_titulo:
		textos.add_child(Loja._rotulo("Jogando agora", 16, Tela.VERDE))
		return quadro
	if not r.is_empty() and not este:
		var some := Loja._botao("Apagar mesmo?" if _certeza == qual else "Apagar", _apagar.bind(qual))
		some.custom_minimum_size = Vector2(88, 54)
		if _certeza == qual:
			some.add_theme_stylebox_override("normal", Tela.caixa(Color("a8323e"), Tela.PERIGO, 2, 12))
			some.add_theme_stylebox_override("hover", Tela.caixa(Color("c23c4a"), Tela.PERIGO, 2, 12))
		linha.add_child(some)
	var vai := Loja._botao("Começar" if r.is_empty() else "Jogar", func() -> void:
		sons.tocar("escolher")
		escolhido.emit(qual))
	vai.custom_minimum_size = Vector2(110, 54)
	for estado: String in ["normal", "hover"]:
		vai.add_theme_stylebox_override(estado, Tela.caixa(Color("3f9e3b") if estado == "normal" else Color("4fb84a"), Tela.VERDE, 2, 12))
	linha.add_child(vai)
	return quadro


func _apagar(qual: int) -> void:
	if _certeza == qual:
		_certeza = -1
		Saves.apagar(qual)
	else:
		_certeza = qual
	sons.tocar("toque")
	_refazer()


## Vem antes do menu de som, que está por baixo e também ouve o Esc.
func _input(evento: InputEvent) -> void:
	if visible and evento is InputEventKey:
		if evento.pressed and not evento.echo and evento.physical_keycode == KEY_ESCAPE:
			fechar()
		get_viewport().set_input_as_handled()
