class_name Loja
extends ColorRect
## O dispensário entre as partidas: melhorias de um lado, estufa do outro.

signal porta_aberta
signal passeio_pedido
signal som_pedido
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
	"quantum": preload("res://icones/quantum.svg"),
}
const FLORES: Array[Texture2D] = [preload("res://icones/flor.svg"), preload("res://icones/indica.svg"), preload("res://icones/sativa.svg"), preload("res://icones/meio_a_meio.svg"), preload("res://icones/colo_de_vo.svg"), preload("res://icones/puxa_papo.svg")]

var progresso: Progresso
var na_estufa := false
var no_aquario := false
var _aquario := Aquario.new()
## Última semente cruzada, anunciada no alto da estufa até sair da aba.
var _nasceu := -1
var _ouro := Label.new()
var _abas: Array[Button] = []
var _lista := VBoxContainer.new()
var _corpo := BoxContainer.new()
var _margem := MarginContainer.new()
var _vitrine := Vitrine.new()
var _aceita_em := 0
var _porta: Button
var _passear: Button
var _grade: GridContainer
var _cuidado := Cuidado.new()
var _cuidando := -1


func _init(tema: Theme) -> void:
	theme = tema
	color = Color("17302a")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()
	_margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_margem)
	_corpo.add_theme_constant_override("separation", 12)
	_margem.add_child(_corpo)
	var frente := VBoxContainer.new()
	frente.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_corpo.add_child(frente)
	var topo := HBoxContainer.new()
	frente.add_child(topo)
	var titulo := _rotulo("Dispensário do Bud", 30, Tela.OURO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)
	var bolso := PanelContainer.new()
	bolso.add_theme_stylebox_override("panel", Tela.caixa(Color("0e1f1b"), Tela.OURO, 2, 18, 5))
	topo.add_child(bolso)
	var moedas := HBoxContainer.new()
	bolso.add_child(moedas)
	moedas.add_child(Tela._imagem(preload("res://icones/ouro.svg"), 32))
	Tela._texto(_ouro, 25)
	_ouro.add_theme_color_override("font_color", Tela.OURO)
	moedas.add_child(_ouro)
	topo.add_child(Tela.botao_de_som(func() -> void: som_pedido.emit()))
	_vitrine.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frente.add_child(_vitrine)
	frente.add_child(_aquario)
	_vitrine.add_child(Toldo.new())
	var lado := VBoxContainer.new()
	lado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lado.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lado.add_theme_constant_override("separation", 10)
	_corpo.add_child(lado)
	var abas := HBoxContainer.new()
	lado.add_child(abas)
	for i in 3:
		var b := _botao(["Loja", "Estufa", "Aquário"][i], func() -> void: _trocar(i == 1, i == 2))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.icon = [preload("res://icones/ouro.svg"), preload("res://icones/flor.svg"), preload("res://icones/peixe.svg")][i]
		b.add_theme_constant_override("icon_max_width", 28)
		b.add_theme_font_size_override("font_size", 22)
		abas.add_child(b)
		_abas.append(b)
	_lista.add_theme_constant_override("separation", 8)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.add_child(_lista)
	lado.add_child(rolagem)
	_porta = _botao("Abrir a porta!", _sair)
	var abrir := _porta
	abrir.custom_minimum_size.y = 72
	abrir.add_theme_font_size_override("font_size", 28)
	abrir.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 3, 18))
	abrir.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 3, 18))
	abrir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_passear = _botao("Passear", func() -> void:
		if Time.get_ticks_msec() >= _aceita_em:
			hide()
			passeio_pedido.emit())
	_passear.custom_minimum_size = Vector2(170, 72)
	_passear.add_theme_font_size_override("font_size", 24)
	var saidas := HBoxContainer.new()
	saidas.add_child(_passear)
	saidas.add_child(abrir)
	lado.add_child(saidas)
	add_child(_cuidado)
	_cuidado.som.connect(func(qual: String) -> void: mexeu.emit(qual))
	_cuidado.acabou.connect(func(estrelas: int) -> void:
		if estrelas > 0:
			_tentar(progresso.cuidar(_cuidando, estrelas), "plantar", "", _cuidando)
		else:
			_refazer())
	resized.connect(_arrumar)
	visibility_changed.connect(func() -> void:
		if is_inside_tree():
			get_viewport().disable_3d = visible)


## `no_meio`: aberta pela pausa, com a partida esperando lá fora.
func abrir(dados: Progresso, no_meio := false) -> void:
	_porta.text = "Voltar para a partida" if no_meio else "Abrir a porta!"
	progresso = dados
	_passear.visible = not no_meio and progresso.estufa_aberta()
	_aceita_em = Time.get_ticks_msec() + ESPERA
	show()
	_arrumar()
	_vitrine.mostrar_estufa(false, true)
	_trocar(false)


## Em pé, a vitrine fica em cima; deitado, ao lado da lista.
func _arrumar() -> void:
	var em_pe := size.y > size.x
	_corpo.vertical = em_pe
	_vitrine.custom_minimum_size.y = clampf(size.y - 790.0, 230.0, 360.0) if em_pe else 0.0
	_aquario.custom_minimum_size.y = _vitrine.custom_minimum_size.y
	var lados := int(maxf(14.0, (size.x - (560.0 if em_pe else 1300.0)) * 0.5))
	_margem.add_theme_constant_override("margin_left", lados)
	_margem.add_theme_constant_override("margin_right", lados)
	_margem.add_theme_constant_override("margin_bottom", 14)


func folga_do_topo(quanto: int) -> void:
	_margem.add_theme_constant_override("margin_top", quanto)
	_cuidado.folga = quanto


func _trocar(estufa: bool, aquario := false) -> void:
	no_aquario = aquario and progresso.estufa_aberta()
	na_estufa = estufa and progresso.estufa_aberta()
	estufa = na_estufa
	_nasceu = -1
	for i in [1, 2]:
		_abas[i].disabled = not progresso.estufa_aberta()
	_vitrine.visible = not no_aquario
	_aquario.visible = no_aquario
	_vitrine.mostrar_estufa(estufa)
	for i in 3:
		var acesa: bool = i == (2 if no_aquario else int(estufa))
		for estado: String in ["normal", "hover"]:
			_abas[i].add_theme_stylebox_override(estado, Tela.caixa(Color("3f7d55") if acesa else Color("1f4038"), Tela.OURO if acesa else Color("3a6b5a"), 3 if acesa else 2, 14))
	_refazer()


func cuidando() -> bool:
	return _cuidado.visible


func _cuidar(i: int) -> void:
	if progresso.pode_cuidar(i) and not cuidando():
		_cuidando = i
		_cuidado.comecar(_vitrine, progresso.vasos[i].flor)


func _sair() -> void:
	if cuidando():
		_cuidado.desistir()
	elif visible and Time.get_ticks_msec() >= _aceita_em:
		hide()
		porta_aberta.emit()


func _refazer() -> void:
	_ouro.text = str(progresso.ouro)
	_abas[1].text = "Estufa" if progresso.marcos.has("plantou") else "Estufa nova!" if progresso.estufa_aberta() else "Jogue para abrir"
	_abas[2].text = "Aquário!" if range(Pescaria.PEIXES.size()).any(progresso.pode_morar) else "Aquário"
	_vitrine.atualizar(progresso)
	_aquario.atualizar(progresso)
	Tela._esvaziar(_lista)
	if no_aquario:
		var peixario := Peixario.new()
		peixario.montar(progresso, func(qual: int) -> void:
			if progresso.colocar_no_aquario(qual):
				mexeu.emit("agua")
				_refazer.call_deferred())
		_lista.add_child(peixario)
	elif na_estufa:
		var novidade := _novidade()
		if novidade != "":
			_lista.add_child(_faixa(novidade))
		for i in progresso.vasos.size():
			_lista.add_child(_vaso(i))
		_lista.add_child(_estoque())
		if progresso.sabe_cruzar():
			for flor: int in Progresso.RECEITAS:
				_lista.add_child(_receita(flor))
		elif progresso.marcos.has("cuidou"):
			_lista.add_child(_faixa("Colha uma planta de 3 estrelas\npara aprender a cruzar variedades.", false))
	else:
		_grade = GridContainer.new()
		_grade.columns = 2
		_grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grade.add_theme_constant_override("h_separation", 8)
		_grade.add_theme_constant_override("v_separation", 8)
		_lista.add_child(_grade)
		for m in Progresso.MELHORIAS:
			_grade.add_child(_melhoria(m))


## Uma dica por vez, só enquanto a pessoa ainda não fez aquilo.
func _novidade() -> String:
	if _nasceu >= 0:
		return "Nasceu a %s!\nA semente é sua para sempre." % Progresso.FLORES[_nasceu].nome
	if not progresso.marcos.has("plantou"):
		return "A estufa abriu! Plante uma flor:\nela cresce enquanto você joga."
	if not progresso.marcos.has("cuidou") and range(progresso.vasos.size()).any(progresso.pode_cuidar):
		return "Toque em Cuidar: capricho vira estrela,\ne estrela vira ouro na entrega."
	if progresso.cidade.raras > 0:
		return "O cachorro achou uma semente rara!\nPlante em Rara: é uma híbrida de 2 estrelas."
	if progresso.sabe_cruzar() and progresso.hibridas.is_empty():
		return "Agora você sabe cruzar!\nJunte duas flores e libere outra semente."
	return ""


static func _faixa(texto: String, destaque := true) -> Control:
	var quadro := PanelContainer.new()
	quadro.mouse_filter = Control.MOUSE_FILTER_PASS
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("4a3a16") if destaque else Color("1f4038"), Tela.OURO if destaque else Color("3a6b5a"), 2, 16, 8))
	var l := _rotulo(texto, 18, Tela.OURO if destaque else Color("c9e8d4"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quadro.add_child(l)
	return quadro


func _receita(flor: int) -> Control:
	var dados: Dictionary = Progresso.RECEITAS[flor]
	var minha := progresso.liberada(flor)
	var pode := progresso.pode_cruzar(flor)
	var b := _botao("Liberada" if minha else "Cruzar" if pode else "Falta flor", func() -> void:
		if progresso.cruzar(flor):
			_nasceu = flor
			_tentar(true, "conquista"))
	b.disabled = not pode
	if pode:
		b.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 2, 12))
		b.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 2, 12))
	var pais: Array = dados.pais.map(func(pai: int) -> String: return Progresso.FLORES[pai].nome)
	var linha := _linha(FLORES[flor], Progresso.FLORES[flor].nome if minha else " + ".join(pais), dados.efeito, [b])
	if not minha:
		linha.get_child(0).get_child(0).modulate = Color(0.12, 0.1, 0.2)
	return linha


func _melhoria(m: Dictionary) -> Control:
	var nivel := progresso.nivel(m.chave)
	var cheia: bool = nivel >= m.maximo
	var custo := progresso.custo(m)
	var b := _botao("No máximo" if cheia else str(custo), func() -> void: _tentar(progresso.comprar(m), "caixa", m.chave))
	b.disabled = cheia or progresso.ouro < custo
	if not cheia:
		_por_moeda(b)
	var da := not cheia and progresso.ouro >= custo
	if da:
		b.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 2, 12))
		b.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 2, 12))
	b.custom_minimum_size.y = 42
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	var quadro := PanelContainer.new()
	quadro.mouse_filter = Control.MOUSE_FILTER_PASS
	quadro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("4a3a16") if cheia else Color("24483e"), Tela.OURO if cheia else Color("5f9e7c") if da else Color("35604f"), 2, 16, 8))
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 5)
	quadro.add_child(coluna)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(linha)
	linha.add_child(Casa.new(ICONES[m.chave], nivel - 1, m.maximo - 1, 62))
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.alignment = BoxContainer.ALIGNMENT_CENTER
	meio.add_theme_constant_override("separation", 0)
	linha.add_child(meio)
	for par: Array in [[m.nome, 18, Color.WHITE], [m.texto, 14, Color("c9e8d4")]]:
		var l := _rotulo(par[0], par[1], par[2])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_constant_override("line_spacing", -2)
		meio.add_child(l)
	coluna.add_child(b)
	return quadro


func _vaso(i: int) -> Control:
	var v := progresso.vasos[i]
	if v.flor < 0:
		var opcoes: Array[Button] = []
		for flor in Progresso.FLORES.size():
			if not progresso.liberada(flor):
				continue
			var custo: int = Progresso.FLORES[flor].custo
			var b := _botao("Grátis" if custo == 0 else str(custo), func() -> void: _tentar(progresso.plantar(i, flor), "plantar", "", i))
			b.icon = FLORES[flor]
			b.add_theme_constant_override("icon_max_width", 34)
			b.disabled = progresso.ouro < custo
			opcoes.append(b)
		if progresso.cidade.raras > 0:
			var rara := _botao("Rara x%d" % progresso.cidade.raras, func() -> void: _tentar(progresso.plantar_rara(i), "plantar", "", i))
			rara.icon = preload("res://icones/sementes.svg")
			rara.add_theme_constant_override("icon_max_width", 34)
			for estado: String in ["normal", "hover"]:
				rara.add_theme_stylebox_override(estado, Tela.caixa(Color("4a3a16"), Tela.OURO, 2, 12))
			opcoes.append(rara)
		return _linha(preload("res://icones/vaso.svg"), "Vaso vazio", "", opcoes)
	var dados := Progresso.FLORES[v.flor]
	if progresso.pronta(i):
		return _linha(FLORES[v.flor], dados.nome, "No ponto!", [_botao("Colher +%d" % Progresso.COLHEITA, func() -> void: _tentar(progresso.colher(i), "achou", "", i))], -1.0, v.estrelas)
	var cuidar := _botao("Cuidada" if v.regado else "Cuidar", _cuidar.bind(i))
	cuidar.disabled = v.regado
	return _linha(FLORES[v.flor], dados.nome, "Cresce enquanto você joga", [cuidar], progresso.crescida(i), v.estrelas)


func _estoque() -> Control:
	var caixa := VBoxContainer.new()
	var texto := _rotulo("Estoque para entregar. Quanto mais estrelas, mais\nouro na entrega e mais tempo de poder.", 15, Color("d9cdf2"))
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(texto)
	var linha := GridContainer.new()
	linha.columns = 3
	linha.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	linha.add_theme_constant_override("h_separation", 26)
	caixa.add_child(linha)
	for flor in FLORES.size():
		if not progresso.liberada(flor) and progresso.estoque[flor] == 0:
			continue
		var coluna := VBoxContainer.new()
		linha.add_child(coluna)
		var total := HBoxContainer.new()
		total.alignment = BoxContainer.ALIGNMENT_CENTER
		coluna.add_child(total)
		total.add_child(Tela._imagem(FLORES[flor], 46))
		total.add_child(_rotulo(str(progresso.estoque[flor]), 26, Color.WHITE))
		for estrelas in range(Progresso.ESTRELAS, 0, -1):
			if progresso.quantas(flor, estrelas) > 0:
				var parte := _estrelas(estrelas)
				parte.add_child(_rotulo("x%d" % progresso.quantas(flor, estrelas), 16, Tela.OURO))
				coluna.add_child(parte)
	return caixa


static func _estrelas(quantas: int) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_theme_constant_override("separation", 1)
	for i in Progresso.ESTRELAS:
		var t := Tela._imagem(preload("res://icones/estrela.svg"), 20)
		t.modulate = Color.WHITE if i < quantas else Color(0.2, 0.25, 0.3, 0.8)
		linha.add_child(t)
	return linha


## Listras de toldo por cima da vitrine.
class Toldo:
	extends Control

	func _init() -> void:
		set_anchors_preset(Control.PRESET_TOP_WIDE)
		custom_minimum_size.y = 26
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var quantas := maxi(7, roundi(size.x / 44.0)) | 1
		var passo := size.x / quantas
		for i in quantas:
			var cor := Color("3f9e3b") if i % 2 else Color("fdf6e6")
			draw_circle(Vector2((i + 0.5) * passo, 14), passo * 0.5, cor.darkened(0.12), true, -1.0, true)
			draw_rect(Rect2(i * passo, 0, passo + 0.5, 14), cor)


func _tentar(deu: bool, som: String, chave := "", vaso := -1) -> void:
	if deu:
		mexeu.emit(som)
		_refazer()
		_vitrine.festejar(chave, vaso)


func _linha(icone: Texture2D, titulo: String, texto: String, botoes: Array, crescida := -1.0, estrelas := 0) -> Control:
	var quadro := PanelContainer.new()
	# Deixa o dedo que arrasta em cima da linha rolar a lista.
	quadro.mouse_filter = Control.MOUSE_FILTER_PASS
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("24483e"), Color("5f9e7c"), 2, 16, 8))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	quadro.add_child(linha)
	linha.add_child(Tela._imagem(icone, 48))
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.alignment = BoxContainer.ALIGNMENT_CENTER
	meio.add_theme_constant_override("separation", 0)
	linha.add_child(meio)
	var nome := HBoxContainer.new()
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nome.add_theme_constant_override("separation", 10)
	nome.add_child(_rotulo(titulo, 20, Color.WHITE))
	if estrelas > 0:
		nome.add_child(_estrelas(estrelas))
	meio.add_child(nome)
	if texto != "":
		var l := _rotulo(texto, 15, Color("d9cdf2"))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		meio.add_child(l)
	if crescida >= 0.0:
		var barra := ProgressBar.new()
		barra.max_value = 1.0
		barra.value = crescida
		barra.show_percentage = false
		barra.custom_minimum_size.y = 14
		barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		barra.add_theme_stylebox_override("background", Tela.caixa(Color("0e1f1b"), Color("35604f"), 1, 7))
		barra.add_theme_stylebox_override("fill", Tela.caixa(Tela.VERDE, Tela.VERDE, 0, 7))
		meio.add_child(barra)
	var onde: Container = linha
	if botoes.size() > 3:
		onde = GridContainer.new()
		onde.columns = 3
		linha.add_child(onde)
	for b: Button in botoes:
		b.custom_minimum_size = Vector2(96, 50)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		onde.add_child(b)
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
