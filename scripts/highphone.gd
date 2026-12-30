class_name Highphone
extends Control
## O Highphone, o celular do Bud: aparelho, tela inicial e aplicativos. Só abre
## na cidade. O que se escolhe nele fica em `Progresso.cidade.celular`.

enum App { INICIO, MISSOES, COLECAO, MENSAGENS, PERSONALIZAR }

## Na ordem de `App`, sem o INICIO. A grade da tela inicial tem lugar para mais.
const APPS: Array[Dictionary] = [
	{ "nome": "Missões", "icone": preload("res://icones/bilhete.svg"), "cor": Color("e07b2e") },
	{ "nome": "Coleção", "icone": preload("res://icones/peixe.svg"), "cor": Color("1f8f86") },
	{ "nome": "Mensagens", "icone": preload("res://icones/mensagem.svg"), "cor": Color("3f9e3b") },
	{ "nome": "Personalizar", "icone": preload("res://icones/pintura.svg"), "cor": Color("d0508f") },
]
## O progresso guarda a posição destas duas listas: novo entra no fim.
## `preso` começa bloqueado, até entrar em `celular.livres`.
const TOQUES: Array[Dictionary] = [
	{ "nome": "Brisa", "som": "cel_brisa", "preso": false },
	{ "nome": "Vibração", "som": "cel_vibra", "preso": false },
	{ "nome": "Gotinha", "som": "cel_gotinha", "preso": false },
	{ "nome": "Reggae", "som": "cel_reggae", "preso": true },
	{ "nome": "Latido", "som": "latido", "preso": true },
	{ "nome": "Flauta", "som": "cel_flauta", "preso": true },
]
const FUNDOS: Array[Dictionary] = [
	{ "nome": "Noite", "alto": Color("2a1c57"), "baixo": Color("7b4bb8"), "astro": Color("ffe9a8"), "morro": Color("2f6b4a"), "frente": Color("1d4a3a"), "preso": false },
	{ "nome": "Manhã", "alto": Color("3f9fd8"), "baixo": Color("a9e3ef"), "astro": Color("fff3b0"), "morro": Color("58b85a"), "frente": Color("2f8a46"), "preso": false },
	{ "nome": "Fim de tarde", "alto": Color("8a3f8f"), "baixo": Color("ff9a5a"), "astro": Color("ffe07a"), "morro": Color("7a3f6a"), "frente": Color("4a2752"), "preso": true },
	{ "nome": "Estufa", "alto": Color("12402f"), "baixo": Color("3f9e5b"), "astro": Color("d6a8ff"), "morro": Color("1f6b43"), "frente": Color("0f3324"), "preso": true },
]
const PARTES: Array[String] = ["Manhã", "Tarde", "Noite"]
const COLUNAS := 3
## O aparelho na tela de 960 de altura: maior tamanho, borda, testa e queixo.
const MAIOR := Vector2(500, 880)
const BORDA := 20.0
const TESTA := 48.0
const QUEIXO := 82.0
const CORPO := Color("8e5bd6")
const CORPO_ESCURO := Color("5f3a9c")
const CLARO := Color("d9cdf2")
const SOBE_EM := 0.22

var passeio: Passeio
var app := App.INICIO
## Com quem se está trocando mensagens, ou -1 na lista.
var conversa := -1
var _aparelho := Control.new()
var _papel := Papel.new()
var _dentro := MarginContainer.new()
var _pagina := VBoxContainer.new()
var _inicio: Button


static func conferir(lido: Variant) -> Dictionary:
	var c := { "toque": 0, "fundo": 0, "livres": [], "lidas": {} }
	if not lido is Dictionary:
		return c
	for chave: String in c:
		if typeof(lido.get(chave)) == typeof(c[chave]):
			c[chave] = lido[chave]
	c.livres = c.livres.filter(func(n: Variant) -> bool: return n is String)
	for quem: Variant in c.lidas.keys():
		if not c.lidas[quem] is int:
			c.lidas.erase(quem)
	for o_que: String in ["toque", "fundo"]:
		if not livre(c, o_que, c[o_que]):
			c[o_que] = 0
	return c


static func livre(celular: Dictionary, o_que: String, qual: int) -> bool:
	var lista := TOQUES if o_que == "toque" else FUNDOS
	return qual >= 0 and qual < lista.size() and (not lista[qual].preso or "%s_%d" % [o_que, qual] in celular.livres)


func _init(p: Passeio) -> void:
	passeio = p
	hide()
	theme = p.jogo.tela._tema
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var sombra := ColorRect.new()
	sombra.color = Color(0.08, 0.05, 0.14, 0.55)
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Tocar fora do aparelho guarda ele no bolso.
	sombra.gui_input.connect(func(evento: InputEvent) -> void:
		if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
			fechar())
	add_child(sombra)
	_aparelho.mouse_filter = Control.MOUSE_FILTER_STOP
	_aparelho.draw.connect(_desenhar_aparelho)
	add_child(_aparelho)
	_papel.clip_contents = true
	_aparelho.add_child(_papel)
	_aparelho.add_child(_dentro)
	_pagina.add_theme_constant_override("separation", 10)
	_dentro.add_child(_pagina)
	_inicio = Button.new()
	_inicio.focus_mode = Control.FOCUS_NONE
	_inicio.icon = preload("res://icones/folha.svg")
	_inicio.expand_icon = true
	_inicio.tooltip_text = "Início"
	for estado: String in ["normal", "hover", "pressed"]:
		_inicio.add_theme_stylebox_override(estado, Tela.caixa(CORPO_ESCURO if estado != "hover" else CORPO_ESCURO.lightened(0.12), Tela.ESCURO if estado != "pressed" else Tela.OURO, 4, 30, 6))
	_inicio.pressed.connect(func() -> void:
		if app == App.INICIO:
			fechar()
		else:
			_ir(App.INICIO))
	_aparelho.add_child(_inicio)
	resized.connect(_arrumar)


func abrir() -> void:
	show()
	_ir(App.INICIO, false)
	_arrumar()
	var alvo := _aparelho.position.y
	_aparelho.position.y = size.y
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(_aparelho, "position:y", alvo, SOBE_EM)
	passeio.jogo.sons.tocar("toque")


func fechar() -> void:
	if visible:
		hide()
		passeio.jogo.sons.tocar("toque", 0.85)


## O botão de voltar: da conversa para a lista, do aplicativo para o início e
## do início para o bolso.
func voltar() -> void:
	if app == App.INICIO:
		fechar()
	elif conversa >= 0:
		_ir(App.MENSAGENS)
	else:
		_ir(App.INICIO)


## O toque escolhido, quando chega mensagem.
func soar() -> void:
	passeio.jogo.sons.tocar(TOQUES[passeio.jogo.progresso.cidade.celular.toque].som)


func _ir(para: App, com_som := true) -> void:
	app = para
	conversa = -1
	if com_som:
		passeio.jogo.sons.tocar("toque")
	_refazer()


## Em pé fica no meio; deitado, à direita, para o Bud continuar à vista.
func _arrumar() -> void:
	if not visible:
		return
	var topo: float = passeio._margem.get_theme_constant("margin_top") + 26.0
	var cabe := Vector2(size.x - 24.0, size.y - topo - 12.0)
	var t := Vector2(minf(MAIOR.x, cabe.x), minf(MAIOR.y, cabe.y))
	_aparelho.size = t
	_aparelho.position = Vector2((size.x - t.x) * 0.5 if size.x < size.y else size.x * 0.72 - t.x * 0.5, topo + (cabe.y - t.y) * 0.5)
	var vidro := Rect2(BORDA, TESTA, t.x - BORDA * 2.0, t.y - TESTA - QUEIXO)
	_papel.position = vidro.position
	_papel.size = vidro.size
	_dentro.position = vidro.position
	_dentro.size = vidro.size
	_inicio.size = Vector2(60, 60)
	_inicio.position = Vector2(t.x * 0.5 - 30.0, t.y - QUEIXO + 9.0)
	_aparelho.queue_redraw()


func _desenhar_aparelho() -> void:
	var t := _aparelho.size
	# A antena é uma folha, no canto.
	var pe := Vector2(158, 8)
	for f: Array in [[Vector2(-40, -26), Color("5fd457")], [Vector2(30, -32), Color("2f9440")]]:
		var rumo: Vector2 = f[0]
		var folha := PackedVector2Array()
		for i in 21:
			var vai := i / 10.0 if i <= 10 else 2.0 - i / 10.0
			folha.append(pe + rumo * vai + rumo.orthogonal() * 0.3 * sin(PI * vai) * (1.0 if i <= 10 else -1.0))
		_aparelho.draw_colored_polygon(folha.slice(0, 20), f[1])
		_aparelho.draw_polyline(folha, Tela.ESCURO, 5.0, true)
	for y: float in [150.0, 220.0]:
		_aparelho.draw_style_box(Tela.caixa(CORPO_ESCURO, Tela.ESCURO, 4, 5), Rect2(t.x - 6.0, y, 12, 54))
	_aparelho.draw_style_box(Tela.caixa(CORPO, Tela.ESCURO, 5, 46), Rect2(Vector2.ZERO, t))
	_aparelho.draw_style_box(Tela.caixa(Color(1, 1, 1, 0.16), Color.TRANSPARENT, 0, 6), Rect2(46, 9, t.x - 92.0, 6))
	_aparelho.draw_style_box(Tela.caixa(Tela.ESCURO, Tela.ESCURO, 0, 12), Rect2(BORDA - 5.0, TESTA - 5.0, t.x - BORDA * 2.0 + 10.0, t.y - TESTA - QUEIXO + 10.0))
	var fonte := passeio.jogo.tela._tema.default_font
	_aparelho.draw_string(fonte, Vector2(0, 36), "Highphone", HORIZONTAL_ALIGNMENT_CENTER, t.x, 18, Color("f1e8ff"))


func _refazer() -> void:
	var p := passeio.jogo.progresso
	Tela._esvaziar(_pagina)
	_papel.fundo = p.cidade.celular.fundo
	_papel.liso = app != App.INICIO
	_papel.queue_redraw()
	for lado: String in ["left", "right", "top", "bottom"]:
		_dentro.add_theme_constant_override("margin_" + lado, 14)
	if app == App.INICIO:
		_montar_inicio(p)
		return
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	_pagina.add_child(topo)
	var atras := Loja._botao("Voltar", voltar)
	atras.custom_minimum_size = Vector2(96, 48)
	topo.add_child(atras)
	topo.add_child(Tela._imagem(Amigos.GENTE[conversa].icone if conversa >= 0 else APPS[app - 1].icone, 36))
	var titulo := Loja._rotulo(Amigos.GENTE[conversa].nome if conversa >= 0 else APPS[app - 1].nome, 25, Tela.OURO)
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	topo.add_child(titulo)
	var rolo := ScrollContainer.new()
	rolo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pagina.add_child(rolo)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 10)
	rolo.add_child(lista)
	match app:
		App.MISSOES:
			_montar_missoes(p, lista)
		App.COLECAO:
			var peixes := Peixario.new()
			lista.add_child(peixes)
			peixes.montar(p)
		App.MENSAGENS:
			if conversa >= 0:
				_montar_conversa(p, lista)
				_descer.call_deferred(rolo)
			else:
				_montar_contatos(p, lista)
		App.PERSONALIZAR:
			_montar_personalizar(p, lista)


func _montar_inicio(p: Progresso) -> void:
	var clima := passeio.jogo.clima
	var alto := HBoxContainer.new()
	alto.alignment = BoxContainer.ALIGNMENT_CENTER
	alto.add_theme_constant_override("separation", 12)
	var folga := Tela._solta(Control.new())
	folga.custom_minimum_size.y = 26
	_pagina.add_child(folga)
	_pagina.add_child(Tela._solta(alto))
	alto.add_child(Tela._imagem(preload("res://icones/lua.svg") if clima.parte() == Clima.Parte.NOITE else preload("res://icones/sol.svg"), 62))
	alto.add_child(Loja._rotulo(PARTES[clima.parte()], 50, Color.WHITE))
	var vao := Tela._solta(Control.new())
	vao.custom_minimum_size.y = 34
	_pagina.add_child(vao)
	var grade := GridContainer.new()
	grade.columns = COLUNAS
	grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grade.add_theme_constant_override("h_separation", 0)
	grade.add_theme_constant_override("v_separation", 22)
	_pagina.add_child(Tela._solta(grade))
	for i in APPS.size():
		grade.add_child(_icone_do_app(i, p.mensagens_novas() if i + 1 == App.MENSAGENS else 0))


func _icone_do_app(i: int, novas: int) -> Control:
	var a := APPS[i]
	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.add_theme_constant_override("separation", 6)
	Tela._solta(coluna)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(98, 98)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.icon = a.icone
	b.expand_icon = true
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for estado: String in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(estado, Tela.caixa(a.cor.lightened(0.12) if estado == "hover" else a.cor, Tela.OURO if estado == "pressed" else Tela.ESCURO, 4, 26, 16))
	b.pressed.connect(_ir.bind(i + 1))
	coluna.add_child(b)
	if novas > 0:
		var bolha := Loja._rotulo(str(novas), 19, Color.WHITE)
		bolha.add_theme_stylebox_override("normal", Tela.caixa(Tela.PERIGO, Tela.ESCURO, 3, 17))
		bolha.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bolha.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bolha.position = Vector2(74, -10)
		bolha.size = Vector2(34, 34)
		b.add_child(bolha)
	var nome := Loja._rotulo(a.nome, 17, Color.WHITE)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(nome)
	return coluna


func _montar_missoes(p: Progresso, lista: Control) -> void:
	var alguma := false
	for quem in Amigos.GENTE.size():
		var m := p.missao(quem)
		if m.is_empty():
			continue
		alguma = true
		var g := Amigos.GENTE[quem]
		var pronta := p.missao_pronta(quem)
		var caixa := _quadro(lista, Color("24483e") if pronta else Color("3a2b5e"), Tela.VERDE if pronta else Color("7a5cb5"))
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 10)
		caixa.add_child(linha)
		linha.add_child(Tela._imagem(g.icone, 52))
		var textos := VBoxContainer.new()
		textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		textos.add_theme_constant_override("separation", 2)
		linha.add_child(textos)
		textos.add_child(_texto(m.nome, 20, Color.WHITE))
		textos.add_child(_texto(m.resumo, 16, CLARO))
		if m.quanto > 1:
			var medida := ProgressBar.new()
			Tela._medida(medida, 16, Tela.VERDE)
			medida.value = float(p.andamento(quem)) / m.quanto
			textos.add_child(medida)
			textos.add_child(_texto("%d de %d" % [p.andamento(quem), m.quanto], 15, Color.WHITE))
		var premio := HBoxContainer.new()
		textos.add_child(premio)
		for par: Array in Amigos.pagamento(m.premio):
			premio.add_child(Tela._imagem(par[0], 26))
			premio.add_child(Loja._rotulo(par[1], 16, Tela.OURO))
		if pronta:
			textos.add_child(_texto("Pronta! Fale com %s." % g.nome, 16, Tela.VERDE))
	if not alguma:
		lista.add_child(Loja._faixa("Nenhuma missão em andamento.\nConverse com os vizinhos.", false))
	var feitas := 0
	for quem in Amigos.GENTE.size():
		feitas += p.amigo(quem).feitas
	if feitas > 0:
		lista.add_child(_texto("Missões feitas: %d" % feitas, 17, CLARO))


func _montar_contatos(p: Progresso, lista: Control) -> void:
	var algum := false
	for quem in Amigos.GENTE.size():
		var a := p.amigo(quem)
		if a.feitas == 0 and not a.aceita:
			continue
		algum = true
		var g := Amigos.GENTE[quem]
		var nova := p.mensagem_nova(quem)
		var baloes := _baloes(p, quem)
		var b := Loja._botao("", func() -> void:
			conversa = quem
			passeio.jogo.sons.tocar("toque")
			p.ler_mensagens(quem)
			_refazer())
		b.custom_minimum_size.y = 84
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		if nova:
			b.add_theme_stylebox_override("normal", Tela.caixa(Color("24483e"), Tela.VERDE, 3, 16))
		lista.add_child(b)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 12)
		linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		b.add_child(Tela._solta(linha))
		linha.add_child(Tela._imagem(g.icone, 54))
		var textos := VBoxContainer.new()
		textos.alignment = BoxContainer.ALIGNMENT_CENTER
		textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		textos.add_theme_constant_override("separation", 0)
		linha.add_child(Tela._solta(textos))
		textos.add_child(Loja._rotulo(g.nome, 20, Tela.VERDE if nova else Color.WHITE))
		var ultima := Loja._rotulo((baloes[-1][1] as String).replace("\n", " "), 15, CLARO)
		ultima.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		ultima.clip_text = true
		textos.add_child(ultima)
	if not algum:
		lista.add_child(Loja._faixa("Nenhuma mensagem ainda.\nQuem você ajuda na cidade passa a escrever.", false))


## O que já se disse, na ordem: [é do Bud, texto]. São as falas das missões.
func _baloes(p: Progresso, quem: int) -> Array[Array]:
	var a := p.amigo(quem)
	var missoes: Array = Amigos.GENTE[quem].missoes
	var baloes: Array[Array] = []
	for i in missoes.size():
		if i > a.feitas or (i == a.feitas and a.descansa):
			break
		baloes.append([false, missoes[i].pede])
		if i < a.feitas or a.aceita:
			baloes.append([true, "Pode deixar!"])
	return baloes


func _montar_conversa(p: Progresso, lista: Control) -> void:
	for balao: Array in _baloes(p, conversa):
		var linha := MarginContainer.new()
		linha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_theme_constant_override("margin_left" if balao[0] else "margin_right", 190 if balao[0] else 60)
		lista.add_child(linha)
		_quadro(linha, Color("3f9e3b") if balao[0] else Color("fff4ec"), Tela.ESCURO).add_child(_texto(balao[1], 18, Color.WHITE if balao[0] else Tela.ESCURO, balao[0]))
	var a := p.amigo(conversa)
	if a.aceita or a.descansa or a.feitas >= Amigos.GENTE[conversa].missoes.size():
		return
	var responde := Loja._botao("Pode deixar!", func() -> void:
		if p.aceitar_missao(conversa):
			passeio.jogo.sons.tocar("pedido")
			_refazer())
	Passeio._verde(responde)
	responde.custom_minimum_size.y = 60
	_pagina.add_child(responde)


func _descer(rolo: ScrollContainer) -> void:
	await get_tree().process_frame
	if is_instance_valid(rolo):
		rolo.scroll_vertical = int(rolo.get_v_scroll_bar().max_value)


func _montar_personalizar(p: Progresso, lista: Control) -> void:
	lista.add_child(Loja._rotulo("Toque de mensagem", 20, Color.WHITE))
	for i in TOQUES.size():
		var b := _opcao(p, "toque", i, TOQUES[i].nome)
		b.custom_minimum_size.y = 54
		lista.add_child(b)
	lista.add_child(Loja._rotulo("Papel de parede", 20, Color.WHITE))
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 10)
	grade.add_theme_constant_override("v_separation", 10)
	lista.add_child(grade)
	for i in FUNDOS.size():
		var coluna := VBoxContainer.new()
		coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grade.add_child(coluna)
		var amostra := Papel.new()
		amostra.fundo = i
		amostra.custom_minimum_size.y = 130
		amostra.clip_contents = true
		amostra.modulate = Color.WHITE if livre(p.cidade.celular, "fundo", i) else Color(0.45, 0.45, 0.5)
		coluna.add_child(amostra)
		var b := _opcao(p, "fundo", i, FUNDOS[i].nome)
		b.custom_minimum_size.y = 50
		coluna.add_child(b)


func _opcao(p: Progresso, o_que: String, i: int, nome: String) -> Button:
	var solto := livre(p.cidade.celular, o_que, i)
	var este: bool = p.cidade.celular[o_que] == i
	var b := Loja._botao(nome, func() -> void:
		if p.personalizar(o_que, i):
			if o_que == "toque":
				soar()
			else:
				passeio.jogo.sons.tocar("toque")
			_refazer_no_lugar())
	b.disabled = not solto
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_constant_override("icon_max_width", 28)
	if not solto:
		b.icon = preload("res://icones/cadeado.svg")
		var quem := Amigos.quem_da_toque(i) if o_que == "toque" else -1
		if quem >= 0:
			b.text += " · missões: " + Amigos.GENTE[quem].nome
	elif este:
		for estado: String in ["normal", "hover"]:
			b.add_theme_stylebox_override(estado, Tela.caixa(Color("3f9e3b"), Tela.VERDE, 3, 12))
	return b


## Refaz a página sem perder o ponto em que ela estava rolada.
func _refazer_no_lugar() -> void:
	var onde := (_pagina.get_child(1) as ScrollContainer).scroll_vertical
	_refazer()
	await get_tree().process_frame
	if app == App.PERSONALIZAR and _pagina.get_child_count() > 1:
		(_pagina.get_child(1) as ScrollContainer).scroll_vertical = onde


static func _quadro(em: Control, fundo: Color, borda: Color) -> PanelContainer:
	var q := PanelContainer.new()
	q.mouse_filter = Control.MOUSE_FILTER_PASS
	q.add_theme_stylebox_override("panel", Tela.caixa(fundo, borda, 3, 18, 12))
	em.add_child(q)
	return q


static func _texto(texto: String, tamanho: int, cor: Color, a_direita := false) -> Label:
	var l := Loja._rotulo(texto, tamanho, cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if cor == Tela.ESCURO:
		l.add_theme_constant_override("outline_size", 0)
	if a_direita:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l


## O papel de parede: céu, astro e morros. `liso` é o fundo dos aplicativos.
class Papel:
	extends Control
	var fundo := 0
	var liso := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var t := size
		if liso:
			draw_rect(Rect2(Vector2.ZERO, t), Tela.FUNDO)
			return
		var f := FUNDOS[fundo]
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(t.x, 0), t, Vector2(0, t.y)]), PackedColorArray([f.alto, f.alto, f.baixo, f.baixo]))
		draw_circle(Vector2(t.x * 0.76, t.y * 0.62), t.x * 0.12, f.astro, true, -1.0, true)
		for camada: Array in [[0.74, 0.07, 0.4, f.morro], [0.86, 0.05, 2.6, f.frente]]:
			var morro := PackedVector2Array([t, Vector2(0, t.y)])
			for i in 25:
				var x := i / 24.0
				morro.append(Vector2(x * t.x, t.y * (camada[0] + camada[1] * sin(x * 5.0 + camada[2]))))
			draw_colored_polygon(morro, camada[3])
