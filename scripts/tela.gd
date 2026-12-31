class_name Tela
extends CanvasLayer

signal teste_pedido(ligado: bool)
signal quantidade_pedida(n: int)
signal nivel_pedido
signal medicao_pedida
signal evolucao_escolhida(indice: int)
signal troca_pedida
signal recomeco_pedido
signal som_pedido
signal loja_pedida
signal loja_na_pausa_pedida
signal pausa_pedida
signal volta_pedida
signal encerrar_pedido

const QUANTIDADES: Array[int] = [500, 1000, 2000, 4000]
const ESPERA_ESCOLHA := 400
const ESPERA_FIM := 600
const ESCURO := Color("21182f")
const FUNDO := Color("33254f")
const VERDE := Color("6fe05f")
const OURO := Color("ffd23f")
const CLIMA := Color("9fdcff")
const AZUL := Color("4fc3f7")
const PERIGO := Color("ff4d5a")
const LARANJA := Color("ffa63d")
const LARGURA_CARTOES := 560.0
## Deitado há largura sobrando: a carta estica e fica mais baixa.
const LARGURA_DEITADO := 760.0
const ALTURA_CARTAO := 134.0

var marcas := Marcas.new()
var _tema := Theme.new()
var _margem := MarginContainer.new()
var _nivel := Label.new()
var _experiencia := ProgressBar.new()
var _ouro := Label.new()
var _ficha_ouro: PanelContainer
var _ouro_na_tela := 0
var _pulo_ouro: Tween
var _abates := Label.new()
var _relogio := Label.new()
var _numeros := Label.new()
var _botao_teste := Button.new()
var _botao_som := Button.new()
var _armas := HFlowContainer.new()
var _armas_vistas := ""
var _poderes := HBoxContainer.new()
var _poderes_vistos := ""
var esquiva := BotaoEsquiva.new()
## Contador de cortes seguidos do Seda.
var _contador := Label.new()
## Redemoinho e Queda da Brasa, só com o Seda.
var golpes: Array[BotaoEsquiva] = [BotaoEsquiva.new(), BotaoEsquiva.new()]
## O ataque do Seda; no PC serve só para mostrar a barra dos Mil Cortes.
var ataque := BotaoEsquiva.new()
var _linha_chefe := HBoxContainer.new()
var _nome_chefe := Label.new()
var _vida_chefe := ProgressBar.new()
var _faixa := PanelContainer.new()
var _aviso := Label.new()
var _icone_aviso := TextureRect.new()
var _painel := VBoxContainer.new()
var _escolha := ColorRect.new()
var _cartoes := VBoxContainer.new()
var _aceita_escolha_em := 0
var _fim := ColorRect.new()
var _resumo := GridContainer.new()
var _botao_de_novo := Button.new()
var _aceita_recomeco_em := 0
var _pausa := ColorRect.new()
var _botao_pausa := Button.new()
var _botao_encerrar := Button.new()
var _botao_da_loja := Button.new()
var _titulo_fim := Label.new()
var loja: Loja


func _ready() -> void:
	_montar_tema()
	marcas.fonte = _tema.default_font
	add_child(marcas)
	_margem.theme = _tema
	_margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_margem)
	var coluna := _solta(VBoxContainer.new())
	coluna.add_theme_constant_override("separation", 8)
	_margem.add_child(coluna)

	_medida(_experiencia, 24, AZUL)
	coluna.add_child(_experiencia)
	_texto(_nivel, 16)
	_nivel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nivel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_experiencia.add_child(_nivel)

	_montar_topo(coluna)
	for eixo: String in ["h_separation", "v_separation"]:
		_solta(_armas).add_theme_constant_override(eixo, 5)
	coluna.add_child(_armas)
	_poderes.hide()
	coluna.add_child(_solta(_poderes))
	_montar_chefe(coluna)
	_montar_aviso(coluna)

	var meio := _solta(Control.new())
	meio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(meio)
	_texto(_contador, 34)
	_contador.add_theme_color_override("font_color", OURO)
	_contador.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_contador.size_flags_horizontal = Control.SIZE_SHRINK_END
	_contador.hide()
	coluna.add_child(_contador)
	var botoes := _solta(HBoxContainer.new())
	botoes.custom_minimum_size.y = BotaoEsquiva.LADO
	botoes.alignment = BoxContainer.ALIGNMENT_END
	botoes.add_theme_constant_override("separation", 12)
	coluna.add_child(botoes)
	for i in golpes.size():
		golpes[i].icone = [preload("res://icones/redemoinho.svg"), preload("res://icones/queda.svg")][i]
		golpes[i].legenda = ["Botão dir.", "E"][i]
		golpes[i].hide()
		golpes[i].size_flags_vertical = Control.SIZE_SHRINK_END
		botoes.add_child(golpes[i])
	esquiva.size_flags_vertical = Control.SIZE_SHRINK_END
	botoes.add_child(esquiva)
	ataque.icone = preload("res://icones/fininho.svg")
	ataque.legenda = "Clique"
	ataque.lado = 128.0
	ataque.hide()
	botoes.add_child(ataque)
	_montar_teste(coluna)
	_montar_escolha()
	_montar_fim()
	_montar_pausa()
	loja = Loja.new(_tema)
	add_child(loja)
	get_viewport().size_changed.connect(_ajustar_margens)
	_ajustar_margens()


## Menos de três cortes não aparecem; cada novo faz o número pulsar.
func cortes_seguidos(quantos: int) -> void:
	_contador.visible = quantos >= 3
	if not _contador.visible:
		return
	_contador.text = "%d CORTES" % quantos
	_contador.pivot_offset = _contador.size
	_contador.scale = Vector2.ONE * 1.35
	_contador.create_tween().tween_property(_contador, "scale", Vector2.ONE, 0.15)


func _montar_tema() -> void:
	var fonte := FontVariation.new()
	fonte.base_font = ThemeDB.fallback_font
	fonte.variation_embolden = 0.9
	_tema.default_font = fonte
	_tema.default_font_size = 18
	_tema.set_stylebox("normal", "Button", caixa(Color("4a3670"), Color("7a5cb5"), 2, 12))
	_tema.set_stylebox("hover", "Button", caixa(Color("5b4488"), Color("a487e0"), 2, 12))
	_tema.set_stylebox("pressed", "Button", caixa(Color("382858"), OURO, 2, 12))
	_tema.set_stylebox("panel", "PanelContainer", caixa(Color(FUNDO, 0.94), Color("7a5cb5"), 3, 18, 14))


func _montar_topo(coluna: Control) -> void:
	var topo := _solta(HBoxContainer.new())
	coluna.add_child(topo)
	var contas := _solta(HBoxContainer.new())
	contas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contas.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	contas.add_theme_constant_override("separation", 4)
	topo.add_child(contas)
	for par: Array in [["ouro", _ouro], ["abates", _abates]]:
		var ficha := _solta(PanelContainer.new())
		ficha.add_theme_stylebox_override("panel", caixa(Color(FUNDO, 0.88), Color("7a5cb5"), 2, 14, 4))
		contas.add_child(ficha)
		if par[1] == _ouro:
			_ficha_ouro = ficha
			ficha.add_theme_stylebox_override("panel", caixa(Color(Color("4a3a16"), 0.94), OURO, 3, 16, 5))
		var dentro := _solta(HBoxContainer.new())
		ficha.add_child(dentro)
		dentro.add_child(_imagem(load("res://icones/%s.svg" % par[0]), 32 if par[1] == _ouro else 28))
		_texto(par[1], 24 if par[1] == _ouro else 19)
		par[1].custom_minimum_size.x = 34
		dentro.add_child(par[1])
	_ouro.add_theme_color_override("font_color", OURO)
	_texto(_relogio, 32)
	_relogio.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	topo.add_child(_relogio)
	var direita := _solta(VBoxContainer.new())
	direita.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direita.add_theme_constant_override("separation", 2)
	topo.add_child(direita)
	_botao(_botao_teste, "Teste")
	_botao_teste.custom_minimum_size = Vector2(84, 40)
	_botao_teste.add_theme_font_size_override("font_size", 16)
	_botao_teste.toggle_mode = true
	# Ferramenta de quem faz o jogo: não aparece nas versões de PC e de celular.
	_botao_teste.visible = OS.is_debug_build()
	_botao_teste.toggled.connect(func(l: bool) -> void: teste_pedido.emit(l))
	_botao(_botao_som, "")
	_botao_som.icon = preload("res://icones/engrenagem.svg")
	_botao_som.custom_minimum_size = Vector2(44, 40)
	_botao_som.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_botao_som.add_theme_constant_override("icon_max_width", 26)
	_botao_som.pressed.connect(func() -> void: som_pedido.emit())
	var botoes := _solta(HBoxContainer.new())
	botoes.size_flags_horizontal = Control.SIZE_SHRINK_END
	_botao(_botao_pausa, "")
	_botao_pausa.icon = preload("res://icones/pausa.svg")
	_botao_pausa.custom_minimum_size = Vector2(52, 40)
	_botao_pausa.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_botao_pausa.add_theme_constant_override("icon_max_width", 26)
	_botao_pausa.pressed.connect(func() -> void: pausa_pedida.emit())
	botoes.add_child(_botao_pausa)
	botoes.add_child(_botao_som)
	botoes.add_child(_botao_teste)
	direita.add_child(botoes)
	_texto(_numeros, 14)
	_numeros.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	direita.add_child(_numeros)


func _montar_chefe(coluna: Control) -> void:
	_solta(_linha_chefe).add_theme_constant_override("separation", 8)
	coluna.add_child(_linha_chefe)
	_linha_chefe.add_child(_imagem(preload("res://icones/chefe.svg"), 40))
	var lado := _solta(VBoxContainer.new())
	lado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lado.add_theme_constant_override("separation", 0)
	_linha_chefe.add_child(lado)
	_texto(_nome_chefe, 18)
	_nome_chefe.add_theme_color_override("font_color", OURO)
	lado.add_child(_nome_chefe)
	_medida(_vida_chefe, 18, PERIGO)
	lado.add_child(_vida_chefe)
	_linha_chefe.hide()


func _montar_aviso(coluna: Control) -> void:
	_faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faixa.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.add_child(_faixa)
	var linha := _solta(HBoxContainer.new())
	linha.add_theme_constant_override("separation", 12)
	_faixa.add_child(linha)
	_arrumar_imagem(_icone_aviso, 48)
	linha.add_child(_icone_aviso)
	_texto(_aviso, 21)
	_aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	linha.add_child(_aviso)
	_faixa.hide()


func _montar_teste(coluna: Control) -> void:
	coluna.add_child(_solta(_painel))
	var linha := _solta(HBoxContainer.new())
	_painel.add_child(linha)
	for n in QUANTIDADES:
		_botao_do_painel(linha, str(n), func() -> void: quantidade_pedida.emit(n))
	var linha2 := _solta(HBoxContainer.new())
	_painel.add_child(linha2)
	_botao_do_painel(linha2, "Evoluir armas", func() -> void: nivel_pedido.emit())
	_botao_do_painel(linha2, "Medir tudo", func() -> void: medicao_pedida.emit())
	_painel.hide()


func _botao_do_painel(linha: Control, texto: String, ao_clicar: Callable) -> void:
	var b := Button.new()
	_botao(b, texto)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(ao_clicar)
	linha.add_child(b)


func _pular_ouro() -> void:
	if _pulo_ouro != null and _pulo_ouro.is_running():
		return
	_ficha_ouro.pivot_offset = _ficha_ouro.size * Vector2(0, 0.5)
	_pulo_ouro = create_tween()
	_pulo_ouro.tween_property(_ficha_ouro, "scale", Vector2.ONE * 1.16, 0.07)
	_pulo_ouro.tween_property(_ficha_ouro, "scale", Vector2.ONE, 0.16)


func placar(nivel: int, abates: int, ouro: int, segundos: int) -> void:
	_nivel.text = "Nível %d" % nivel
	_abates.text = str(abates)
	_ouro.text = str(ouro)
	if ouro > _ouro_na_tela:
		_pular_ouro()
	_ouro_na_tela = ouro
	_relogio.text = _tempo(segundos)


## `em_alta` são as armas que o clima está ajudando agora.
func mostrar_armas(armas: Array[Arma], em_alta: Array[Arma] = [], faltam: Array[Script] = []) -> void:
	var agora := " ".join(armas.map(func(a: Arma) -> String: return a.descricao() + ("+" if a in em_alta else ""))) + "|" + " ".join(faltam.map(func(t: Script) -> String: return t.resource_path))
	if agora == _armas_vistas:
		return
	_armas_vistas = agora
	_esvaziar(_armas)
	var largura := get_viewport().get_visible_rect().size.x - 24.0
	var lado := minf(54.0, floorf((largura + 5.0) / clampi(armas.size() + faltam.size(), 1, 10) - 5.0))
	for a in armas:
		var casa := Casa.new(a.icone(), a.nivel, a.maximo(), lado)
		casa.em_alta = a in em_alta
		_armas.add_child(casa)
	for tipo in faltam:
		var casa := Casa.new(Combos.icone_de(tipo), 0, 0, lado)
		casa.falta = true
		_armas.add_child(casa)


## Ícone e segundos que restam de cada item de poder ativo.
func mostrar_poderes(poderes: Dictionary) -> void:
	var ativos := poderes.keys().filter(func(i: Texture2D) -> bool: return poderes[i] > 0.0)
	var agora := " ".join(ativos.map(func(i: Texture2D) -> String: return "%s %d" % [i.resource_path, ceili(poderes[i])]))
	if agora == _poderes_vistos:
		return
	_poderes_vistos = agora
	_esvaziar(_poderes)
	_poderes.visible = not ativos.is_empty()
	for icone: Texture2D in ativos:
		var ficha := _solta(PanelContainer.new())
		ficha.add_theme_stylebox_override("panel", caixa(Color(FUNDO, 0.88), VERDE, 2, 14, 4))
		var dentro := _solta(HBoxContainer.new())
		dentro.add_child(_imagem(icone, 32))
		var segundos := Label.new()
		_texto(segundos, 20)
		segundos.text = str(ceili(poderes[icone]))
		segundos.custom_minimum_size.x = 26
		dentro.add_child(segundos)
		ficha.add_child(dentro)
		_poderes.add_child(ficha)


## Parte negativa esconde a barra.
func chefe(nome: String, parte: float) -> void:
	_linha_chefe.visible = parte >= 0.0
	_nome_chefe.text = nome
	_vida_chefe.value = parte


func progresso(parte: float) -> void:
	_experiencia.value = parte


func numeros(texto: String) -> void:
	_numeros.text = texto


func avisar(texto: String, icone: Texture2D = null, cor := Color("7a5cb5")) -> void:
	_faixa.visible = texto != ""
	_aviso.text = texto
	_icone_aviso.texture = icone
	_icone_aviso.visible = icone != null
	_faixa.add_theme_stylebox_override("panel", caixa(Color(FUNDO, 0.94), cor, 3, 18, 12))


## A engrenagem que abre as Opções, na loja e na cidade.
static func botao_de_som(ao_clicar: Callable) -> Button:
	var b := Button.new()
	_botao(b, "")
	b.icon = preload("res://icones/engrenagem.svg")
	b.custom_minimum_size = Vector2(52, 48)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", 28)
	b.pressed.connect(ao_clicar)
	return b


func mostrar_teste(ligado: bool) -> void:
	_painel.visible = ligado
	_botao_teste.set_pressed_no_signal(ligado)
	_botao_teste.text = "Voltar" if ligado else "Teste"


func mostrar_fim(nivel: int, derrotados: int, ouro: int, entregas: int, segundos: int, titulo := "A larica venceu!", colheita := 0) -> void:
	_titulo_fim.text = titulo
	_esvaziar(_resumo)
	for par: Array in [
		[null, "Você aguentou", _tempo(segundos)],
		[null, "Nível", str(nivel)],
		[preload("res://icones/abates.svg"), "Derrotados", str(derrotados)],
		[preload("res://icones/ouro.svg"), "Ouro", str(ouro)],
		[preload("res://icones/pacote.svg"), "Entregas", str(entregas)],
		[preload("res://icones/colheita.svg"), "Guardado no prédio", "+%d" % colheita],
	]:
		_resumo.add_child(_imagem(par[0], 40))
		for i in [1, 2]:
			var l := Label.new()
			_texto(l, 24)
			l.text = par[i]
			if i == 1:
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			else:
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				l.add_theme_color_override("font_color", OURO)
			_resumo.add_child(l)
	# O dedo que estava andando na hora da derrota não deve recomeçar sem querer.
	_aceita_recomeco_em = Time.get_ticks_msec() + ESPERA_FIM
	marcas.hide()
	_fim.show()


func fechar_fim() -> void:
	marcas.show()
	_fim.hide()


## `trocas` é quantas vezes ainda dá para trocar as cartas; -1 esconde o botão.
func oferecer(opcoes: Array[Dictionary], trocas := -1) -> void:
	_esvaziar(_cartoes)
	var titulo := Label.new()
	_texto(titulo, 34)
	titulo.text = "Subiu de nível!"
	titulo.add_theme_color_override("font_color", OURO)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if trocas < 0 else HORIZONTAL_ALIGNMENT_LEFT
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# O botão vai na linha do título para não tirar altura das cartas.
	var alto := _solta(HBoxContainer.new())
	alto.add_child(titulo)
	if trocas >= 0:
		alto.add_child(_botao_de_trocar(trocas))
	_cartoes.add_child(alto)
	for i in opcoes.size():
		_cartoes.add_child(_cartao(i, opcoes[i]))
	# Quem está clicando para atirar não deve escolher um cartão sem querer.
	_aceita_escolha_em = Time.get_ticks_msec() + ESPERA_ESCOLHA
	_escolha.show()


func _botao_de_trocar(trocas: int) -> Button:
	var b := Button.new()
	_botao(b, ("Trocar (%d)" % trocas) + ("" if OS.has_feature("mobile") else "  [R]"))
	b.icon = preload("res://icones/trocar.svg")
	b.add_theme_constant_override("icon_max_width", 34)
	b.custom_minimum_size.x = 156 if OS.has_feature("mobile") else 188
	b.disabled = trocas == 0
	# Como nos cartões: um clique que começou antes da espera não vale.
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.pressed.connect(_pedir_troca)
	return b


func _pedir_troca() -> void:
	if _escolha.visible and Time.get_ticks_msec() >= _aceita_escolha_em:
		troca_pedida.emit()


## Cor da carta: arma nova, melhoria ou bônus.
func _cor_da_carta(opcao: Dictionary) -> Color:
	return OURO if opcao.nova or opcao.get("premio", "") != "" else AZUL if opcao.has("etiqueta") else VERDE


func _cartao(i: int, opcao: Dictionary) -> Button:
	var cor := _cor_da_carta(opcao)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, ALTURA_CARTAO)
	# Um clique que começou antes da espera não pode escolher ao soltar.
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	# A que está no plano do Bolador tem fundo dourado e brilha mais que as outras.
	var plano: bool = opcao.get("plano", false)
	var papel := Color("54401a") if plano else FUNDO
	for estado: Array in [["normal", papel, cor if plano else cor.darkened(0.15)], ["hover", papel.lightened(0.1), cor], ["pressed", papel.darkened(0.2), cor]]:
		var fundo := caixa(estado[1], estado[2], 5 if plano else 3, 20)
		fundo.shadow_color = Color(cor, 0.6 if plano else 0.22)
		fundo.shadow_size = 16 if plano else 7
		b.add_theme_stylebox_override(estado[0], fundo)
	b.pressed.connect(_escolher.bind(i))
	var margem := _solta(MarginContainer.new())
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	for par: Array in [["margin_left", 3], ["margin_top", 3], ["margin_bottom", 3], ["margin_right", 14]]:
		margem.add_theme_constant_override(par[0], par[1])
	b.add_child(margem)
	var linha := _solta(HBoxContainer.new())
	linha.add_theme_constant_override("separation", 14)
	margem.add_child(linha)
	linha.add_child(_lado_do_icone(opcao, cor))
	var coluna := _solta(VBoxContainer.new())
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 7)
	linha.add_child(coluna)
	coluna.add_child(_topo_da_carta(opcao, cor))
	var frase := _frase_da_carta(opcao)
	if frase != "":
		var l := Label.new()
		_texto(l, 18)
		l.text = frase
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_constant_override("line_spacing", -1)
		l.add_theme_color_override("font_color", OURO if opcao.has("ganhos") else Color("efe6ff"))
		coluna.add_child(l)
	if not opcao.get("ganhos", []).is_empty():
		var ganhos := _fileira()
		for g: Dictionary in opcao.ganhos:
			ganhos.add_child(_ficha_de_ganho(g))
		coluna.add_child(ganhos)
	var pe := _pe_da_carta(opcao)
	if pe.get_child_count() > 0:
		coluna.add_child(pe)
	else:
		pe.free()
	# Botão não cresce com o que tem dentro.
	coluna.minimum_size_changed.connect(func() -> void: b.custom_minimum_size.y = maxf(ALTURA_CARTAO, coluna.get_combined_minimum_size().y + 24))
	return b


## O ícone grande sobre a cor da carta, de cima a baixo.
func _lado_do_icone(opcao: Dictionary, cor: Color) -> PanelContainer:
	var lado: PanelContainer = _solta(PanelContainer.new())
	var fundo := caixa(ESCURO.lerp(cor, 0.15), cor, 0, 0)
	fundo.corner_radius_top_left = 17
	fundo.corner_radius_bottom_left = 17
	fundo.content_margin_left = 4
	fundo.content_margin_right = 4
	lado.add_theme_stylebox_override("panel", fundo)
	var casa := Casa.new(opcao.icone, opcao.nivel, opcao.maximo, 116, true)
	casa.sem_caixa = true
	lado.add_child(casa)
	return lado


func _topo_da_carta(opcao: Dictionary, cor: Color) -> HBoxContainer:
	var topo: HBoxContainer = _solta(HBoxContainer.new())
	topo.add_theme_constant_override("separation", 8)
	var nome := Label.new()
	_texto(nome, 24)
	nome.text = opcao.titulo
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(nome)
	var etiqueta: String = opcao.etiqueta if opcao.has("etiqueta") else "NO SEU PLANO" if opcao.get("plano", false) else "ARMA NOVA" if opcao.nova else "NÍVEL MÁXIMO" if opcao.get("premio", "") != "" else "NÍVEL %d DE %d" % [opcao.nivel + 2, opcao.maximo + 1]
	var selo: PanelContainer = _solta(PanelContainer.new())
	var fundo := caixa(cor, cor, 0, 10)
	fundo.content_margin_left = 9
	fundo.content_margin_right = 9
	fundo.content_margin_top = 1
	fundo.content_margin_bottom = 2
	selo.add_theme_stylebox_override("panel", fundo)
	selo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var escrito := Label.new()
	_texto(escrito, 13)
	escrito.add_theme_constant_override("outline_size", 0)
	escrito.add_theme_color_override("font_color", ESCURO)
	escrito.text = etiqueta
	selo.add_child(escrito)
	topo.add_child(selo)
	return topo


## Uma frase só: o que a carta traz de novo. Vazia quando ela só melhora números.
func _frase_da_carta(opcao: Dictionary) -> String:
	if not opcao.has("ganhos"):
		return opcao.texto.replace("\n", " ")
	if opcao.premio != "":
		return "Novo: " + opcao.premio[0].to_lower() + opcao.premio.substr(1)
	return "Novo: " + opcao.jeito if opcao.jeito != "" else ""


func _fileira() -> HFlowContainer:
	var f: HFlowContainer = _solta(HFlowContainer.new())
	f.add_theme_constant_override("h_separation", 6)
	f.add_theme_constant_override("v_separation", 6)
	return f


func _ficha_de_ganho(ganho: Dictionary) -> PanelContainer:
	var ficha: PanelContainer = _solta(PanelContainer.new())
	var fundo := caixa(ESCURO, ESCURO, 0, 9)
	fundo.content_margin_left = 6
	fundo.content_margin_right = 8
	fundo.content_margin_top = 1
	fundo.content_margin_bottom = 2
	ficha.add_theme_stylebox_override("panel", fundo)
	var dentro := _solta(HBoxContainer.new())
	dentro.add_theme_constant_override("separation", 5)
	dentro.add_child(_imagem(ganho.icone, 18))
	for par: Array in [[ganho.nome, Color("d9cdf2")], [ganho.valor, VERDE]]:
		if par[0] != "":
			dentro.add_child(_palavra(par[0], 15, par[1]))
	ficha.add_child(dentro)
	return ficha


func _palavra(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	_texto(l, tamanho)
	l.add_theme_constant_override("outline_size", 4)
	l.text = texto
	l.add_theme_color_override("font_color", cor)
	return l


## Clima, combo e fusão, em ícones.
func _pe_da_carta(opcao: Dictionary) -> HFlowContainer:
	var pe := _fileira()
	pe.add_theme_constant_override("h_separation", 14)
	var climas: Array = opcao.get("climas", [])
	if not climas.is_empty():
		var c := _grupo(pe)
		for qual: Clima.Tipo in climas:
			c.add_child(_imagem(Clima.icone_de(qual), 22))
		c.add_child(_palavra("Melhor " + " e ".join(climas.map(func(q: Clima.Tipo) -> String: return Clima.QUANDO[q])), 14, CLIMA))
	for combo: Dictionary in opcao.get("combos", []):
		var c := _grupo(pe)
		c.add_child(_palavra("Combo com", 14, LARANJA))
		c.add_child(_imagem(combo.com, 26))
	var fusoes: Array = opcao.get("fusoes", [])
	if not fusoes.is_empty():
		var c := _grupo(pe)
		c.add_child(_palavra("Os 2 no máximo:", 14, LARANJA))
		for k in fusoes.size():
			if k > 0:
				c.add_child(_palavra(" ou", 14, LARANJA))
			c.add_child(_palavra("+", 18, Color.WHITE))
			c.add_child(_imagem(fusoes[k].com, 28))
			c.add_child(_palavra("=", 18, Color.WHITE))
			c.add_child(_imagem(fusoes[k].vira, 28))
	return pe


func _grupo(pai: Control) -> HBoxContainer:
	var g: HBoxContainer = _solta(HBoxContainer.new())
	g.add_theme_constant_override("separation", 4)
	pai.add_child(g)
	return g


func fechar_escolha() -> void:
	_escolha.hide()


func _unhandled_key_input(evento: InputEvent) -> void:
	var apertou: bool = evento.pressed and not evento.echo
	if loja.visible:
		if apertou and (_pausa.visible or loja.cuidando()) and evento.physical_keycode == KEY_ESCAPE:
			loja._sair()
		return
	if apertou and evento.physical_keycode in [KEY_ESCAPE, KEY_P]:
		if _pausa.visible:
			volta_pedida.emit()
		else:
			pausa_pedida.emit()
		return
	if _pausa.visible:
		if apertou and evento.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
			volta_pedida.emit()
		return
	if _fim.visible:
		if evento.pressed and not evento.echo and evento.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_recomecar()
		return
	if _escolha.visible and evento.pressed and not evento.echo:
		var i: int = evento.physical_keycode - KEY_1
		if i >= 0 and i < _cartoes.get_child_count() - 1:
			_escolher(i)
		elif evento.physical_keycode == KEY_R:
			_pedir_troca()


func _escolher(i: int) -> void:
	if _escolha.visible and Time.get_ticks_msec() >= _aceita_escolha_em:
		evolucao_escolhida.emit(i)


func _recomecar() -> void:
	if _fim.visible and Time.get_ticks_msec() >= _aceita_recomeco_em:
		recomeco_pedido.emit()


func _montar_escolha() -> void:
	var meio := _cobrir(_escolha)
	_cartoes.custom_minimum_size.x = LARGURA_CARTOES
	_cartoes.add_theme_constant_override("separation", 14)
	meio.add_child(_cartoes)


func _montar_fim() -> void:
	var meio := _cobrir(_fim)
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", caixa(FUNDO, OURO, 4, 26, 26))
	meio.add_child(quadro)
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = 400
	coluna.add_theme_constant_override("separation", 20)
	quadro.add_child(coluna)
	_texto(_titulo_fim, 42)
	_titulo_fim.add_theme_color_override("font_color", OURO)
	_titulo_fim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(_titulo_fim)
	_resumo.columns = 3
	_resumo.add_theme_constant_override("h_separation", 12)
	_resumo.add_theme_constant_override("v_separation", 8)
	coluna.add_child(_resumo)
	_botao(_botao_de_novo, "De novo")
	_botao_de_novo.custom_minimum_size = Vector2(320, 92)
	_botao_de_novo.add_theme_font_size_override("font_size", 32)
	# Vale o instante em que o dedo encosta, não o em que ele solta.
	_botao_de_novo.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_botao_de_novo.add_theme_stylebox_override("normal", caixa(Color("3f9e3b"), VERDE, 3, 18))
	_botao_de_novo.add_theme_stylebox_override("hover", caixa(Color("4fb84a"), VERDE, 3, 18))
	_botao_de_novo.add_theme_stylebox_override("pressed", caixa(Color("2f7d2c"), VERDE, 3, 18))
	_botao_de_novo.pressed.connect(_recomecar)
	coluna.add_child(_botao_de_novo)
	var ir := Button.new()
	_botao(ir, "Loja e estufa")
	ir.icon = preload("res://icones/flor.svg")
	ir.add_theme_constant_override("icon_max_width", 34)
	ir.custom_minimum_size.y = 68
	ir.add_theme_font_size_override("font_size", 24)
	ir.pressed.connect(func() -> void:
		if Time.get_ticks_msec() >= _aceita_recomeco_em:
			loja_pedida.emit())
	coluna.add_child(ir)


func _montar_pausa() -> void:
	var meio := _cobrir(_pausa)
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", caixa(FUNDO, OURO, 4, 26, 26))
	meio.add_child(quadro)
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = 360
	coluna.add_theme_constant_override("separation", 18)
	quadro.add_child(coluna)
	var titulo := Label.new()
	_texto(titulo, 42)
	titulo.text = "Pausa pro café"
	titulo.add_theme_color_override("font_color", OURO)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)
	var voltar := Button.new()
	_botao(voltar, "Continuar")
	voltar.custom_minimum_size.y = 88
	voltar.add_theme_font_size_override("font_size", 32)
	voltar.add_theme_stylebox_override("normal", caixa(Color("3f9e3b"), VERDE, 3, 18))
	voltar.add_theme_stylebox_override("hover", caixa(Color("4fb84a"), VERDE, 3, 18))
	voltar.pressed.connect(func() -> void: volta_pedida.emit())
	coluna.add_child(voltar)
	_botao(_botao_da_loja, "Loja e estufa")
	_botao_da_loja.icon = preload("res://icones/flor.svg")
	_botao_da_loja.add_theme_constant_override("icon_max_width", 34)
	_botao_da_loja.custom_minimum_size.y = 68
	_botao_da_loja.add_theme_font_size_override("font_size", 24)
	_botao_da_loja.pressed.connect(func() -> void: loja_na_pausa_pedida.emit())
	coluna.add_child(_botao_da_loja)
	var som := Button.new()
	_botao(som, "Opções")
	som.icon = preload("res://icones/engrenagem.svg")
	som.add_theme_constant_override("icon_max_width", 32)
	som.custom_minimum_size.y = 64
	som.add_theme_font_size_override("font_size", 24)
	som.pressed.connect(func() -> void: som_pedido.emit())
	coluna.add_child(som)
	_botao(_botao_encerrar, "")
	_botao_encerrar.custom_minimum_size.y = 64
	_botao_encerrar.add_theme_font_size_override("font_size", 22)
	_botao_encerrar.pressed.connect(_encerrar)
	coluna.add_child(_botao_encerrar)


func mostrar_pausa(sim: bool, pode_encerrar := true) -> void:
	_botao_encerrar.text = "Encerrar a partida"
	_botao_encerrar.visible = pode_encerrar
	_botao_da_loja.visible = pode_encerrar
	_pausa.visible = sim


## Pede o segundo toque, para ninguém perder a partida por engano.
func _encerrar() -> void:
	if _botao_encerrar.text == "Encerrar a partida":
		_botao_encerrar.text = "Toque de novo para encerrar"
	else:
		encerrar_pedido.emit()


func _cobrir(fundo: ColorRect) -> CenterContainer:
	fundo.theme = _tema
	fundo.color = Color(0.08, 0.05, 0.14, 0.78)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var meio := CenterContainer.new()
	meio.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(meio)
	fundo.hide()
	return meio


func _ajustar_margens() -> void:
	var tela := get_viewport().get_visible_rect().size
	var topo := 10.0
	if OS.has_feature("mobile"):
		var escala := tela.y / maxf(1.0, DisplayServer.window_get_size().y)
		topo += DisplayServer.get_display_safe_area().position.y * escala
	_margem.add_theme_constant_override("margin_top", int(topo))
	loja.folga_do_topo(int(topo) + 4)
	for lado: String in ["margin_left", "margin_right", "margin_bottom"]:
		_margem.add_theme_constant_override(lado, 12)
	_cartoes.custom_minimum_size.x = minf(LARGURA_DEITADO if tela.x > tela.y else LARGURA_CARTOES, tela.x - 32)
	# No PC deitado, a barra do chefe de ponta a ponta ficaria longa demais para ler.
	_linha_chefe.custom_minimum_size.x = minf(700, tela.x - 24)
	_linha_chefe.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


static func caixa(fundo: Color, borda: Color, grossura: int, canto: int, folga := 0) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = fundo
	c.border_color = borda
	c.set_border_width_all(grossura)
	c.set_corner_radius_all(canto)
	if folga > 0:
		c.set_content_margin_all(folga)
	return c


static func _tempo(segundos: int) -> String:
	@warning_ignore("integer_division")
	return "%d:%02d" % [segundos / 60, segundos % 60]


static func _solta(c: Control) -> Control:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func _esvaziar(c: Control) -> void:
	for velho in c.get_children():
		c.remove_child(velho)
		velho.queue_free()


static func _imagem(textura: Texture2D, lado: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = textura
	_arrumar_imagem(t, lado)
	return t


static func _arrumar_imagem(t: TextureRect, lado: float) -> void:
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(lado, lado)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func _texto(l: Label, tamanho: int) -> void:
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", ESCURO)


static func _medida(barra: ProgressBar, altura: float, cor: Color) -> void:
	barra.show_percentage = false
	barra.max_value = 1.0
	barra.step = 0.0
	barra.custom_minimum_size = Vector2(0, altura)
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.add_theme_stylebox_override("fill", caixa(cor, ESCURO, 3, 9))
	barra.add_theme_stylebox_override("background", caixa(Color(ESCURO, 0.85), ESCURO, 3, 9))


static func _botao(b: Button, texto: String) -> void:
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 52)
