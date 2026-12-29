class_name Loja
extends ColorRect
## O dispensário entre as partidas: melhorias de um lado, estufa do outro.

signal porta_aberta
signal mexeu(som: String)

const ESPERA := 400
const ICONES := {
	"vida": preload("res://icones/coracao.svg"),
	"dano": preload("res://icones/estilingue.svg"),
	"passo": preload("res://icones/chinelo.svg"),
	"esquiva": preload("res://icones/esquiva.svg"),
	"entrega": preload("res://icones/pacote.svg"),
	"vaso": preload("res://icones/vaso.svg"),
	"chance": preload("res://icones/larica.svg"),
}
const FLORES: Array[Texture2D] = [preload("res://icones/flor.svg"), preload("res://icones/indica.svg"), preload("res://icones/sativa.svg")]

var progresso: Progresso
var na_estufa := false
var _ouro := Label.new()
var _abas: Array[Button] = []
var _lista := VBoxContainer.new()
var _coluna := VBoxContainer.new()
var _aceita_em := 0


func _init(tema: Theme) -> void:
	theme = tema
	color = Color("241a38")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()
	var meio := CenterContainer.new()
	meio.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(meio)
	_coluna.add_theme_constant_override("separation", 12)
	meio.add_child(_coluna)
	var topo := HBoxContainer.new()
	_coluna.add_child(topo)
	var titulo := _rotulo("Dispensário do Bud", 28, Tela.VERDE)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)
	topo.add_child(Tela._imagem(preload("res://icones/ouro.svg"), 34))
	Tela._texto(_ouro, 26)
	_ouro.add_theme_color_override("font_color", Tela.OURO)
	topo.add_child(_ouro)
	var abas := HBoxContainer.new()
	_coluna.add_child(abas)
	for i in 2:
		var b := _botao(["Loja", "Estufa"][i], func() -> void: _trocar(i == 1))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		abas.add_child(b)
		_abas.append(b)
	_lista.add_theme_constant_override("separation", 8)
	_lista.custom_minimum_size.y = 660
	_coluna.add_child(_lista)
	var abrir := _botao("Abrir a porta!", _sair)
	abrir.custom_minimum_size.y = 80
	abrir.add_theme_font_size_override("font_size", 28)
	abrir.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 3, 18))
	abrir.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 3, 18))
	_coluna.add_child(abrir)


func abrir(dados: Progresso) -> void:
	progresso = dados
	_aceita_em = Time.get_ticks_msec() + ESPERA
	_coluna.custom_minimum_size.x = minf(560, get_viewport_rect().size.x - 28)
	show()
	_trocar(false)


func _trocar(estufa: bool) -> void:
	na_estufa = estufa
	for i in 2:
		_abas[i].modulate = Color.WHITE if (i == 1) == estufa else Color(1, 1, 1, 0.55)
	_refazer()


func _sair() -> void:
	if visible and Time.get_ticks_msec() >= _aceita_em:
		hide()
		porta_aberta.emit()


func _refazer() -> void:
	_ouro.text = str(progresso.ouro)
	Tela._esvaziar(_lista)
	if na_estufa:
		for i in progresso.vasos.size():
			_lista.add_child(_vaso(i))
		_lista.add_child(_estoque())
	else:
		for m in Progresso.MELHORIAS:
			_lista.add_child(_melhoria(m))


func _melhoria(m: Dictionary) -> Control:
	var nivel := progresso.nivel(m.chave)
	var cheia: bool = nivel >= m.maximo
	var custo := progresso.custo(m)
	var b := _botao("Tudo" if cheia else str(custo), func() -> void: _tentar(progresso.comprar(m), "escolher"))
	b.disabled = cheia or progresso.ouro < custo
	if not cheia:
		_por_moeda(b)
	return _linha(ICONES[m.chave], "%s  %d/%d" % [m.nome, nivel, m.maximo], m.texto, [b])


func _vaso(i: int) -> Control:
	var v := progresso.vasos[i]
	if v.flor < 0:
		var opcoes: Array[Button] = []
		for flor in Progresso.FLORES.size():
			var custo: int = Progresso.FLORES[flor].custo
			var b := _botao("Grátis" if custo == 0 else str(custo), func() -> void: _tentar(progresso.plantar(i, flor), "plantar"))
			b.icon = FLORES[flor]
			b.add_theme_constant_override("icon_max_width", 34)
			b.disabled = progresso.ouro < custo
			opcoes.append(b)
		return _linha(preload("res://icones/vaso.svg"), "Vaso vazio", "", opcoes)
	var dados := Progresso.FLORES[v.flor]
	if progresso.pronta(i):
		return _linha(FLORES[v.flor], dados.nome, "No ponto!", [_botao("Colher +%d" % Progresso.COLHEITA, func() -> void: _tentar(progresso.colher(i), "achou"))])
	var regar := _botao("Regada" if v.regado else "Regar", func() -> void: _tentar(progresso.regar(i), "agua"))
	regar.disabled = v.regado
	return _linha(FLORES[v.flor], dados.nome, "Cresce enquanto você joga: %d%%" % int(progresso.crescida(i) * 100.0), [regar])


func _estoque() -> Control:
	var caixa := VBoxContainer.new()
	var texto := _rotulo("Estoque para entregar. Flor paga mais que lanche,\ne indica e sativa ainda dão poder na entrega.", 15, Color("d9cdf2"))
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(texto)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 10)
	caixa.add_child(linha)
	for flor in FLORES.size():
		linha.add_child(Tela._imagem(FLORES[flor], 46))
		linha.add_child(_rotulo(str(progresso.estoque[flor]), 26, Color.WHITE))
	return caixa


func _tentar(deu: bool, som: String) -> void:
	if deu:
		mexeu.emit(som)
		_refazer()


func _linha(icone: Texture2D, titulo: String, texto: String, botoes: Array) -> Control:
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Tela.FUNDO, Color("7a5cb5"), 2, 16, 9))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	quadro.add_child(linha)
	linha.add_child(Tela._imagem(icone, 54))
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.alignment = BoxContainer.ALIGNMENT_CENTER
	meio.add_theme_constant_override("separation", 0)
	linha.add_child(meio)
	meio.add_child(_rotulo(titulo, 20, Color.WHITE))
	if texto != "":
		var l := _rotulo(texto, 15, Color("d9cdf2"))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		meio.add_child(l)
	for b: Button in botoes:
		b.custom_minimum_size = Vector2(96, 54)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		linha.add_child(b)
	return quadro


static func _por_moeda(b: Button) -> void:
	b.icon = preload("res://icones/ouro.svg")
	b.add_theme_constant_override("icon_max_width", 26)


static func _botao(texto: String, ao_clicar: Callable) -> Button:
	var b := Button.new()
	Tela._botao(b, texto)
	b.add_theme_stylebox_override("disabled", Tela.caixa(Color("2b2040"), Color("4a3b66"), 2, 12))
	b.pressed.connect(ao_clicar)
	return b


static func _rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	Tela._texto(l, tamanho)
	l.text = texto
	l.add_theme_color_override("font_color", cor)
	return l
