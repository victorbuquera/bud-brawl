class_name Loja
extends ColorRect
## O dispensário entre as partidas: os andares do prédio, as salas de cada um e
## o que se faz nelas. As regras são do Progresso; o 3D é da Vitrine.

signal porta_aberta
signal passeio_pedido
signal som_pedido
signal mexeu(som: String)

const ESPERA := 400
## Modo de desenvolvedor: tantos toques seguidos no quadro, com até este tempo
## (em milissegundos) entre um e outro.
const TOQUES_DO_SEGREDO := 3
const ENTRE_OS_TOQUES := 600
const ICONES_DAS_SALAS := {
	"loja": preload("res://icones/ouro.svg"), "vitrine": preload("res://icones/pacote.svg"), "alcapao": preload("res://icones/alcapao.svg"), "aquario": preload("res://icones/peixe.svg"),
	"quente": preload("res://icones/flor.svg"), "prensa": preload("res://icones/dichavador.svg"), "quarto": preload("res://icones/sofa.svg"),
	"fria": preload("res://icones/roxa.svg"), "bancada": preload("res://icones/sementes.svg"), "porta": preload("res://icones/cadeado.svg"),
	"sol": preload("res://icones/sol.svg"), "festa": preload("res://icones/violao.svg"), "antena": preload("res://icones/antena.svg"), "arvore": preload("res://icones/colheita.svg"),
}
## O que a vitrine mostra na aba de melhorias de cada andar.
const NA_ARVORE: Array[String] = ["loja", "prensa", "bancada", "festa"]
const ICONES := {
	"vida": preload("res://icones/coracao.svg"),
	"dano": preload("res://icones/estilingue.svg"),
	"passo": preload("res://icones/chinelo.svg"),
	"esquiva": preload("res://icones/esquiva.svg"),
	"entrega": preload("res://icones/pacote.svg"),
	"vaso": preload("res://icones/vaso.svg"),
	"chance": preload("res://icones/larica.svg"),
	"quantum": preload("res://icones/quantum.svg"),
	"troca": preload("res://icones/trocar.svg"),
}
const FLORES: Array[Texture2D] = [preload("res://icones/flor.svg"), preload("res://icones/indica.svg"), preload("res://icones/sativa.svg"), preload("res://icones/meio_a_meio.svg"), preload("res://icones/colo_de_vo.svg"), preload("res://icones/puxa_papo.svg"), preload("res://icones/roxa.svg"), preload("res://icones/geada.svg"), preload("res://icones/heranca.svg")]

var progresso: Progresso
var na_estufa := false
var no_aquario := false
var andar := 0
var sala := "loja"
## A hora do dia da cidade, que o cochilo no quartinho adianta.
var clima: Clima
var _titulo: Label
var _colheita := Label.new()
var _abas_das_salas := HBoxContainer.new()
var _nomes := PanelContainer.new()
var _nome_da_loja := LineEdit.new()
var _nome_do_cachorro := LineEdit.new()
var _codigo := [1, 1, 1]
## O que a última pista ou tentativa disse, até sair da sala.
var _recado := ""
var _aquario := Aquario.new()
## Última semente cruzada, anunciada no alto da estufa até sair da aba.
var _nasceu := -1
var _ouro := Label.new()
## Um botão por andar.
var _abas: Array[Button] = []
var _lista := VBoxContainer.new()
var _corpo := BoxContainer.new()
var _margem := MarginContainer.new()
var _vitrine := Vitrine.new()
var _aceita_em := 0
var _toques := 0
var _ultimo_toque := 0
var _porta: Button
var _passear: Button
var _grade: GridContainer
var _cuidado := Cuidado.new()
var _cuidando := -1
var _prensagem := Prensagem.new()
## O que está na prensa: a planta escolhida e o tipo em jogo.
var _na_prensa := -1
var _tipo_na_prensa := 0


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
	_titulo = _rotulo("", 28, Tela.OURO)
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_titulo.clip_text = true
	_titulo.resized.connect(_caber_o_titulo)
	topo.add_child(_titulo)
	var lapis := _botao("", _abrir_nomes)
	lapis.icon = preload("res://icones/lapis.svg")
	lapis.add_theme_constant_override("icon_max_width", 24)
	lapis.custom_minimum_size = Vector2(44, 44)
	topo.add_child(lapis)
	var bolso := PanelContainer.new()
	bolso.add_theme_stylebox_override("panel", Tela.caixa(Color("0e1f1b"), Tela.OURO, 2, 18, 5))
	topo.add_child(bolso)
	var moedas := HBoxContainer.new()
	bolso.add_child(moedas)
	moedas.add_child(Tela._imagem(preload("res://icones/ouro.svg"), 32))
	Tela._texto(_ouro, 25)
	_ouro.add_theme_color_override("font_color", Tela.OURO)
	moedas.add_child(_ouro)
	moedas.add_child(Tela._imagem(preload("res://icones/colheita.svg"), 30))
	Tela._texto(_colheita, 25)
	_colheita.add_theme_color_override("font_color", Tela.VERDE)
	moedas.add_child(_colheita)
	topo.add_child(Tela.botao_de_som(func() -> void: som_pedido.emit()))
	_vitrine.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frente.add_child(_vitrine)
	_vitrine.tocou.connect(_tocar_em)
	_vitrine.tocou_no_quadro.connect(_tocar_no_quadro)
	_vitrine.acordou.connect(_acordar)
	frente.add_child(_aquario)
	_vitrine.add_child(Toldo.new())
	var lado := VBoxContainer.new()
	lado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lado.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lado.add_theme_constant_override("separation", 10)
	_corpo.add_child(lado)
	var andares := HBoxContainer.new()
	andares.add_theme_constant_override("separation", 6)
	lado.add_child(andares)
	for i in Predio.ANDARES.size():
		var b := _botao("", func() -> void: _ir(i))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 48
		b.add_theme_constant_override("icon_max_width", 24)
		b.add_theme_font_size_override("font_size", 17)
		andares.add_child(b)
		_abas.append(b)
	_abas_das_salas.add_theme_constant_override("separation", 6)
	lado.add_child(_abas_das_salas)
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
	add_child(_prensagem)
	_montar_nomes()
	_prensagem.som.connect(func(qual: String) -> void: mexeu.emit(qual))
	_prensagem.acabou.connect(_saiu_da_prensa)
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
	# Trocar de jogo com a loja aberta recarrega a cena, mas a janela é a mesma.
	tree_entered.connect(func() -> void: get_viewport().disable_3d = visible)


## `no_meio`: aberta pela pausa, com a partida esperando lá fora.
func abrir(dados: Progresso, no_meio := false) -> void:
	_porta.text = "Voltar para a partida" if no_meio else "Abrir a porta!"
	progresso = dados
	_passear.visible = not no_meio and progresso.ja_saiu()
	progresso.receber()
	_nomes.hide()
	_aceita_em = Time.get_ticks_msec() + ESPERA
	show()
	_arrumar()
	_vitrine.mostrar("loja", true)
	_ir(0)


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
	_prensagem.folga = quanto
	_nomes.add_theme_constant_override("margin_top", quanto)


## Atalho: a sala quente, o aquário ou o balcão.
func _trocar(estufa: bool, aquario := false) -> void:
	_ir(1 if estufa and progresso.estufa_aberta() else 0, "quente" if estufa else "aquario" if aquario else "loja")


## As salas que já dá para usar; as do térreo aparecem aos poucos.
func _salas_do(qual: int) -> Array:
	return Predio.SALAS[qual].filter(func(par: Array) -> bool:
		match par[0]:
			"aquario":
				return progresso.ja_saiu()
			"arvore":
				return progresso.ja_saiu()
			"vitrine", "alcapao":
				return progresso.predio.andares >= 2
		return true)


## Vai para um andar e uma sala dele. Andar ainda fechado mostra a obra.
func _ir(qual: int, para := "") -> void:
	andar = qual
	var salas := _salas_do(qual)
	if qual >= progresso.predio.andares:
		sala = "obra"
	else:
		sala = para if salas.any(func(par: Array) -> bool: return par[0] == para) else salas[0][0]
	no_aquario = sala == "aquario"
	na_estufa = sala == "quente"
	_nasceu = -1
	_recado = ""
	_vitrine.visible = not no_aquario
	_aquario.visible = no_aquario
	if not no_aquario:
		_vitrine.mostrar(NA_ARVORE[andar] if sala == "arvore" else salas[0][0] if sala == "obra" else sala)
	Tela._esvaziar(_abas_das_salas)
	_abas_das_salas.visible = sala != "obra" and salas.size() > 1
	for par: Array in salas:
		var b := _botao(par[1], func() -> void: _ir(andar, par[0]))
		b.icon = ICONES_DAS_SALAS[par[0]]
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 30)
		b.add_theme_font_size_override("font_size", 15)
		b.custom_minimum_size = Vector2(0, 70)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		_acender_aba(b, par[0] == sala)
		_abas_das_salas.add_child(b)
	_refazer()


## O nome da loja encolhe até caber entre a borda e o lápis.
func _caber_o_titulo() -> void:
	var tamanho := 28
	while tamanho > 13 and _titulo.get_theme_font("font").get_string_size(_titulo.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x > _titulo.size.x - 8.0:
		tamanho -= 1
	if _titulo.get_theme_font_size("font_size") != tamanho:
		_titulo.add_theme_font_size_override("font_size", tamanho)


static func _acender_aba(b: Button, acesa: bool) -> void:
	for estado: String in ["normal", "hover"]:
		b.add_theme_stylebox_override(estado, Tela.caixa(Color("3f7d55") if acesa else Color("1f4038"), Tela.OURO if acesa else Color("3a6b5a"), 3 if acesa else 2, 14, 7))


func cuidando() -> bool:
	return _cuidado.visible or _prensagem.visible


func _cuidar(i: int) -> void:
	if progresso.pode_cuidar(i) and not cuidando():
		_cuidando = i
		_cuidado.comecar(_vitrine, progresso.vasos[i].flor)


func _sair() -> void:
	if _nomes.visible:
		_nomes.hide()
	elif _prensagem.visible:
		_prensagem.desistir()
	elif cuidando():
		_cuidado.desistir()
	elif visible and Time.get_ticks_msec() >= _aceita_em:
		hide()
		porta_aberta.emit()


func _refazer() -> void:
	var p := progresso
	_ouro.text = p.ouro_na_tela()
	_colheita.text = p.colheita_na_tela()
	_titulo.text = p.predio.nome_loja
	_caber_o_titulo.call_deferred()
	for i in _abas.size():
		var aberto: bool = i < p.predio.andares
		var proximo: bool = i == p.predio.andares and p.ja_saiu()
		_abas[i].disabled = not aberto and not proximo
		_abas[i].text = ["Térreo", "1º", "2º", "Terraço"][i] if aberto else str(Predio.ANDARES[i].custo) if proximo else ""
		_abas[i].icon = null if aberto else preload("res://icones/ouro.svg") if proximo else preload("res://icones/cadeado.svg")
		_abas[i].icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if proximo else HORIZONTAL_ALIGNMENT_CENTER
		_acender_aba(_abas[i], i == andar)
	_vitrine.hora = clima.parte() if clima != null else 0
	_vitrine.atualizar(p)
	_aquario.atualizar(p)
	Tela._esvaziar(_lista)
	if _recado != "":
		_lista.add_child(_faixa(_recado))
	match sala:
		"loja":
			_mostrar_loja()
		"vitrine":
			_mostrar_vitrine()
		"alcapao":
			_mostrar_alcapao()
		"aquario":
			var peixario := Peixario.new()
			peixario.montar(p, func(qual: int) -> void:
				if p.colocar_no_aquario(qual):
					mexeu.emit("agua")
					_refazer.call_deferred())
			_lista.add_child(peixario)
		"quente", "fria", "sol":
			_mostrar_plantas(["quente", "fria", "sol"].find(sala))
		"prensa":
			_mostrar_prensa()
		"quarto":
			_mostrar_quarto()
		"bancada":
			_mostrar_bancada()
		"porta":
			_mostrar_porta()
		"festa":
			_mostrar_festa()
		"antena":
			_mostrar_antena()
		"arvore":
			_mostrar_arvore()
		"obra":
			_mostrar_obra()


func _mostrar_loja() -> void:
	for texto: String in progresso.predio.recados:
		_lista.add_child(_faixa(texto, false))
	_avisar_vistoria()
	if progresso.pode_abrir_andar():
		var obra: Dictionary = Predio.ANDARES[progresso.predio.andares]
		_lista.add_child(_faixa("Dá para abrir o %s! Toque no preço ali em cima." % obra.nome if obra.nome != "Terraço" else "Dá para abrir o terraço! Toque no preço ali em cima."))
	_grade = GridContainer.new()
	_grade.columns = 2
	_grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grade.add_theme_constant_override("h_separation", 8)
	_grade.add_theme_constant_override("v_separation", 8)
	_lista.add_child(_grade)
	for m in Progresso.MELHORIAS:
		_grade.add_child(_melhoria(m))


## Só a antena consertada conta que vem vistoria.
func _avisar_vistoria() -> void:
	if progresso.predio.antena and progresso.predio.vistoria:
		_lista.add_child(_faixa("A antena pegou o rádio da polícia:\nvem vistoria na próxima partida!" if not progresso.predio.escondido else "Vem vistoria, mas o estoque está escondido."))


func _mostrar_obra() -> void:
	var obra: Dictionary = Predio.ANDARES[andar]
	_lista.add_child(_faixa("%s\n%s" % [obra.nome, obra.texto], false))
	var b := _botao("Abrir por %d" % obra.custo, func() -> void:
		if progresso.abrir_andar():
			mexeu.emit("conquista")
			_ir(andar)
			_vitrine.festejar())
	b.disabled = not progresso.pode_abrir_andar()
	b.custom_minimum_size.y = 70
	b.add_theme_font_size_override("font_size", 25)
	_por_moeda(b)
	_pintar_de_verde(b)
	_lista.add_child(b)
	if b.disabled:
		_lista.add_child(_faixa("Faltam %d de ouro." % (obra.custo - progresso.ouro), false))


func _mostrar_vitrine() -> void:
	var p := progresso
	_lista.add_child(_faixa("A vitrine vende sozinha enquanto você joga.\nMais barato vende mais rápido.", false))
	if p.predio.escondido:
		_lista.add_child(_faixa("O estoque está no alçapão: %s." % ("vende pela metade" if p.arvore("fundo") > 0 else "nada à venda")))
	for vaga in p.vagas():
		var flor: int = p.predio.vitrine[vaga]
		var trocar := _botao("Escolher" if flor < 0 else "Trocar", func() -> void:
			p.trocar_exposta(vaga)
			mexeu.emit("toque")
			_refazer())
		var botoes := [trocar]
		if flor >= 0:
			botoes.append(_botao(Predio.PRECOS[p.predio.precos[vaga]].nome, func() -> void:
				p.mudar_preco(vaga)
				mexeu.emit("caixa")
				_refazer()))
		var texto := "Toque para pôr flor ou extração" if flor < 0 else "%d de ouro cada, uma a cada %d s. Tem %d." % [p.preco_na_vitrine(vaga), roundi(p.espera_na_vitrine(vaga)), p.tem(flor)]
		_lista.add_child(_linha(preload("res://icones/pacote.svg") if flor < 0 else _icone_de(flor), "Vaga livre" if flor < 0 else Extracao.nome(flor), texto, botoes))
	if p.vagas() < Predio.VAGAS:
		_lista.add_child(_faixa("Tem lugar para mais uma vaga: veja em Melhorias.", false))
	_lista.add_child(_estoque())


func _mostrar_alcapao() -> void:
	var p := progresso
	_avisar_vistoria()
	var dentro: bool = p.predio.escondido
	var b := _botao("Tirar" if dentro else "Esconder", func() -> void:
		p.esconder(not dentro)
		_tentar(true, "porta"))
	_pintar_de_verde(b)
	_lista.add_child(_linha(preload("res://icones/alcapao.svg"), "Estoque escondido" if dentro else "Estoque à vista",
		"A polícia não acha nada. Mas também não dá para vender nem entregar flor." if dentro else "Vende e entrega. Se a polícia fizer vistoria, leva uma parte.", [b]))
	if not p.predio.bilhete:
		if not dentro:
			_lista.add_child(_linha(preload("res://icones/bilhete.svg"), "Tem um papel ali no fundo", "", [_botao("Ler", func() -> void:
				p.ler_bilhete()
				_tentar(true, "achou"))]))
	else:
		_lista.add_child(_faixa(Predio.BILHETE))
	_lista.add_child(_estoque())


func _mostrar_plantas(qual: int) -> void:
	var p := progresso
	if qual == Predio.Sala.QUENTE:
		var novidade := _novidade()
		if novidade != "":
			_lista.add_child(_faixa(novidade))
	elif qual == Predio.Sala.SOL:
		_lista.add_child(_faixa("No sol, a planta cresce bem mais rápido.", false))
	elif p.arvore("roxa") == 0 and p.arvore("geada") == 0:
		_lista.add_child(_faixa("Aqui só nasce planta do frio.\nA semente roxa está em Melhorias."))
	for i: int in p.vasos_da(qual):
		_lista.add_child(_vaso(i))
	_lista.add_child(_estoque())
	if qual == Predio.Sala.QUENTE and p.marcos.has("cuidou") and not p.sabe_cruzar():
		_lista.add_child(_faixa("Colha uma planta de 3 estrelas\npara aprender a cruzar variedades.", false))


static func _icone_de(cod: int) -> Texture2D:
	return FLORES[cod] if Extracao.tipo_de(cod) == Extracao.Tipo.FLOR else Extracao.TIPOS[Extracao.tipo_de(cod)].icone


func _mostrar_prensa() -> void:
	var p := progresso
	var minhas := range(FLORES.size()).filter(func(flor: int) -> bool: return p.estoque[flor] > 0)
	if _na_prensa not in minhas:
		_na_prensa = p.estoque.find(p.estoque.max())
	if minhas.is_empty():
		_lista.add_child(_faixa("Colha umas flores para prensar.", false))
	else:
		var trocar := _botao("Trocar", func() -> void:
			_na_prensa = minhas[(minhas.find(_na_prensa) + 1) % minhas.size()]
			mexeu.emit("toque")
			_refazer())
		trocar.disabled = minhas.size() < 2
		_lista.add_child(_linha(FLORES[_na_prensa], Progresso.FLORES[_na_prensa].nome, "É a planta que vai para a prensa. Tem %d." % p.estoque[_na_prensa], [trocar]))
	for tipo: int in [Extracao.Tipo.HAXIXE, Extracao.Tipo.ROSIN]:
		var dados := Extracao.TIPOS[tipo]
		if not p.sabe_extrair(tipo):
			_lista.add_child(_linha(preload("res://icones/cadeado.svg"), dados.nome, "Vale mais que haxixe. Libera em Melhorias.", [_botao("Ver", func() -> void: _ir(1, "arvore"))]))
			continue
		var b := _botao("Prensar", _prensar.bind(tipo))
		b.disabled = not p.pode_extrair(tipo, _na_prensa)
		_pintar_de_verde(b)
		_lista.add_child(_linha(dados.icone, dados.nome, "%d flores rendem de 1 a 3, conforme o capricho. Cada um vale %d de ouro." % [dados.flores, roundi(p.valor(Extracao.codigo(tipo, _na_prensa)))], [b]))
	var feitos := HFlowContainer.new()
	feitos.alignment = FlowContainer.ALIGNMENT_CENTER
	feitos.add_theme_constant_override("h_separation", 16)
	for tipo: int in [Extracao.Tipo.HAXIXE, Extracao.Tipo.ROSIN]:
		for flor in FLORES.size():
			var cod := Extracao.codigo(tipo, flor)
			if p.tem(cod) > 0:
				var um := HBoxContainer.new()
				um.add_child(Tela._imagem(_icone_de(cod), 38))
				um.add_child(_rotulo("%s x%d" % [Extracao.nome(cod), p.tem(cod)], 18, Color.WHITE))
				feitos.add_child(um)
	if feitos.get_child_count() > 0:
		_lista.add_child(_faixa("Prontos para vender. Ponha na Vitrine, no térreo.", false))
		_lista.add_child(feitos)
	else:
		feitos.free()
	_lista.add_child(_estoque())


func _prensar(tipo: int) -> void:
	if progresso.pode_extrair(tipo, _na_prensa) and not cuidando():
		_tipo_na_prensa = tipo
		_prensagem.comecar(_vitrine, tipo, _na_prensa)


func _saiu_da_prensa(estrelas: int) -> void:
	var cod := Extracao.codigo(_tipo_na_prensa, _na_prensa)
	if estrelas > 0 and progresso.extrair(_tipo_na_prensa, _na_prensa, estrelas):
		_recado = "Você ganhou: %d %s!" % [estrelas, Extracao.nome(cod)]
	_refazer()


func _mostrar_quarto() -> void:
	var p := progresso
	var ate := (clima.parte() + 1) % 3 if clima != null else 0
	var dormindo := _vitrine.cochilando()
	var b := _botao("Zzz..." if dormindo else "Cochilar", func() -> void:
		clima.acertar(clima.hora + clima.ate_o_proximo())
		p.cochilar()
		_recado = ""
		_vitrine.cochilar()
		_tentar(true, "baforada"))
	b.disabled = dormindo
	if dormindo:
		ate = clima.parte()
	_pintar_de_verde(b)
	_lista.add_child(_linha(preload("res://icones/sofa.svg"), "Cochilar até " + Banquinho.ATE[ate], "Muda a hora na cidade. Descansado, sai com +%d de vida na próxima partida%s." % [Predio.VIDA_DO_COCHILO, " (já vale)" if p.predio.cochilou else ""], [b]))
	_mostrar_pista(0)
	_lista.add_child(_faixa("Quem sai para a rua?\nToque na pessoa ou escolha aqui.", false))
	for quem in Predio.TURMA.size():
		if not Predio.TURMA[quem].has("so_mora"):
			_lista.add_child(_pessoa(quem))


func _acordar() -> void:
	if sala == "quarto":
		_recado = "%s %s acordou com tudo." % [["Amanheceu!", "Caiu a tarde!", "Anoiteceu!"][clima.parte()], progresso.quem_vai().nome]
		mexeu.emit("escolher")
		_refazer()


func _mostrar_bancada() -> void:
	var p := progresso
	if _nasceu >= 0:
		_lista.add_child(_faixa("Nasceu a %s!\nA semente é sua para sempre." % Progresso.FLORES[_nasceu].nome))
	if p.sabe_cruzar():
		for flor: int in Progresso.RECEITAS:
			_lista.add_child(_receita(flor))
	else:
		_lista.add_child(_faixa("Colha uma planta de 3 estrelas\npara aprender a cruzar variedades.", false))
	_mostrar_pista(1)


## A pista só chama a atenção de quem leu o bilhete.
func _mostrar_pista(i: int) -> void:
	var d := progresso.predio
	if not d.bilhete or d.cofre:
		return
	if d.pistas[i]:
		_lista.add_child(_faixa(Predio.PISTAS[i].achou % d.codigo[i], false))
	else:
		_lista.add_child(_botao(Predio.PISTAS[i].botao, func() -> void: _tentar(progresso.ver_pista(i), "achou")))


func _mostrar_porta() -> void:
	var p := progresso
	if p.predio.cofre:
		_lista.add_child(_linha(FLORES[Progresso.Flor.HERANCA], "Semente da Herança", "A mais valiosa do prédio. Plante na sala quente ou no terraço.", []))
		return
	_lista.add_child(_faixa("O dono antigo trancou com um cadeado\nde três números." + ("\nPistas achadas: %d de 3" % p.predio.pistas.count(true) if p.predio.bilhete else "\nEle deve ter deixado algum recado no prédio."), false))
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 14)
	_lista.add_child(linha)
	for i in _codigo.size():
		var b := _botao(str(_codigo[i]), func() -> void:
			_codigo[i] = _codigo[i] % 9 + 1
			mexeu.emit("toque")
			_refazer())
		b.custom_minimum_size = Vector2(92, 84)
		b.add_theme_font_size_override("font_size", 42)
		linha.add_child(b)
	var abrir := _botao("Tentar abrir", func() -> void:
		var deu := p.abrir_cofre(_codigo)
		_recado = "Abriu! Lá dentro tinha uma semente rara." if deu else "Não foi dessa vez."
		mexeu.emit("conquista" if deu else "desistiu")
		_refazer()
		if deu:
			_vitrine.festejar())
	abrir.custom_minimum_size.y = 60
	_pintar_de_verde(abrir)
	_lista.add_child(abrir)


func _mostrar_festa() -> void:
	var p := progresso
	var f: Dictionary = p.predio.festa
	if f.is_empty():
		_lista.add_child(_faixa("Hoje não veio ninguém.", false))
		return
	var quem: Dictionary = Predio.CONVIDADOS[f.quem]
	_lista.add_child(_faixa("%s\n\"%s\"" % [quem.nome, quem.fala], false))
	if f.feita:
		_lista.add_child(_faixa("Festa boa! Depois da próxima partida vem outra pessoa."))
	else:
		var b := _botao("Servir", func() -> void: _tentar(p.servir(), "caixa"))
		b.disabled = not p.pode_servir()
		_pintar_de_verde(b)
		_lista.add_child(_linha(FLORES[f.flor], "%d de %s" % [Predio.FLORES_DA_FESTA, Progresso.FLORES[f.flor].nome],
			"De %d estrela%s ou mais (tem %d). Paga %d de ouro e %d de colheita." % [f.estrelas, "" if f.estrelas == 1 else "s", p.a_partir_de(f.flor, f.estrelas), p.paga_da_festa(), Predio.COLHEITA_DA_FESTA], [b], -1.0, f.estrelas))
	_lista.add_child(_estoque())


func _mostrar_antena() -> void:
	var p := progresso
	_avisar_vistoria()
	if p.predio.antena:
		_lista.add_child(_faixa("Funcionando! A rua e a hora da polícia aparecem\nno mapa da cidade, e a vistoria é avisada aqui.", false))
	else:
		_lista.add_child(_faixa("Consertada, ela pega o rádio da polícia.", false))
		for i in Predio.PECAS.size():
			var tem: bool = p.predio.pecas[i]
			var linha := _linha(Predio.PECAS[i].icone, Predio.PECAS[i].nome, "Já está aqui" if tem else Predio.PECAS[i].onde, [])
			if not tem:
				linha.get_child(0).get_child(0).modulate = Color(0.35, 0.35, 0.45)
			_lista.add_child(linha)
		var b := _botao("Consertar", func() -> void: _tentar(p.consertar_antena(), "conquista"))
		b.disabled = false in p.predio.pecas
		b.custom_minimum_size.y = 60
		_pintar_de_verde(b)
		_lista.add_child(b)
	_mostrar_pista(2)


## Dois galhos lado a lado; cada melhoria abre a de baixo.
func _mostrar_arvore() -> void:
	_lista.add_child(_faixa("Toda partida guarda um pouco de colheita,\nmesmo perdendo. Aqui se compra com ela.", false))
	var galhos := HBoxContainer.new()
	galhos.add_theme_constant_override("separation", 8)
	_lista.add_child(galhos)
	for galho: Dictionary in Predio.ARVORES[andar]:
		var coluna := VBoxContainer.new()
		coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		coluna.size_flags_stretch_ratio = 1.0
		coluna.add_theme_constant_override("separation", 0)
		galhos.add_child(coluna)
		var nome := _rotulo(galho.nome, 20, Tela.OURO)
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coluna.add_child(nome)
		for n: Dictionary in galho.nos:
			if n != galho.nos[0]:
				coluna.add_child(Ramo.new(progresso.no_aberto(n.chave)))
			coluna.add_child(_no(n))
	if andar == 2 and range(1, Predio.TURMA.size()).any(progresso.pode_escalar):
		_lista.add_child(_botao("Trocar quem sai, no sofá do 1º andar", func() -> void: _ir(1, "quarto")))


## Três toques seguidos no quadro ligam ou desligam o ouro e a colheita sem fim.
func _tocar_no_quadro() -> void:
	var agora := Time.get_ticks_msec()
	_toques = _toques + 1 if agora - _ultimo_toque <= ENTRE_OS_TOQUES else 1
	_ultimo_toque = agora
	if _toques < TOQUES_DO_SEGREDO:
		return
	_toques = 0
	progresso.alternar_sem_fim()
	mexeu.emit("toque")
	_refazer()


## Toca em quem está no sofá: senta o próximo que já foi liberado.
func _tocar_em(quem: int) -> void:
	if _vitrine.cochilando():
		return
	var livres := range(Predio.TURMA.size()).filter(progresso.pode_escalar)
	if livres.size() < 2:
		_recado = "Por enquanto só tem o Bud.\nGente nova se libera no 2º andar."
		_vitrine.turma.cumprimentar(0, false)
		mexeu.emit("toque")
		_refazer()
		return
	if quem == progresso.predio.quem:
		_vitrine.turma.cumprimentar(quem, false)
		mexeu.emit("toque")
	elif quem in livres:
		_tentar(progresso.escalar(quem), "escolher")
		_vitrine.turma.cumprimentar(quem, true)


func _pessoa(quem: int) -> Control:
	var dados := Predio.TURMA[quem]
	if not progresso.pode_escalar(quem):
		var ver := [_botao("Ver", func() -> void: _ir(2, "arvore"))] if progresso.predio.andares > 2 else []
		return _linha(preload("res://icones/cadeado.svg"), dados.nome, "Libera no 2º andar, em Melhorias.", ver)
	var vai: bool = progresso.predio.quem == quem
	var b := _botao("Vai" if vai else "Escolher", func() -> void: _tentar(progresso.escalar(quem), "escolher", dados.chave))
	b.disabled = vai or _vitrine.cochilando()
	_pintar_de_verde(b)
	return _linha([preload("res://icones/estilingue.svg"), preload("res://icones/bingo.svg"), preload("res://icones/bumerangue.svg"), preload("res://icones/fininho.svg")][quem], dados.nome, dados.texto, [b])


func _no(n: Dictionary) -> Control:
	var nivel := progresso.arvore(n.chave)
	var aberto := progresso.no_aberto(n.chave)
	var antes := Predio.antes_de(n.chave)
	var texto: String = n.texto if aberto else "Pede %s no nível %d" % [antes.nome, n.pede] if n.pede > 1 else "Pede %s" % antes.nome
	var quadro := _cartao(n.icone, n.nome, texto, nivel, n.maximo, progresso.custo_do_no(n.chave), progresso.pode_crescer(n.chave), preload("res://icones/colheita.svg"), func() -> void:
		if progresso.crescer(n.chave):
			mexeu.emit("caixa")
			_vitrine.mostrar(Salas.sala_do(n.chave))
			_refazer()
			_vitrine.festejar(n.chave))
	if not aberto:
		quadro.modulate = Color(0.62, 0.62, 0.7)
	return quadro


## O pedaço de galho entre duas melhorias.
class Ramo:
	extends Control

	var vivo := false

	func _init(aceso: bool) -> void:
		vivo = aceso
		custom_minimum_size.y = 18
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var cor := Tela.VERDE if vivo else Color("35604f")
		draw_line(Vector2(size.x * 0.5, 0), Vector2(size.x * 0.5, size.y), cor, 7.0)
		for lado: float in [-1.0, 1.0]:
			draw_circle(Vector2(size.x * 0.5 + lado * 9.0, size.y * 0.5), 5.0, cor, true, -1.0, true)


static func _pintar_de_verde(b: Button) -> void:
	b.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 2, 12))
	b.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 2, 12))


func _montar_nomes() -> void:
	_nomes.set_anchors_preset(Control.PRESET_FULL_RECT)
	_nomes.add_theme_stylebox_override("panel", Tela.caixa(Color(0.05, 0.1, 0.09, 0.93), Color.TRANSPARENT, 0, 0, 20))
	_nomes.hide()
	add_child(_nomes)
	# No alto, para o teclado do celular não cobrir.
	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.custom_minimum_size.x = 420
	coluna.add_theme_constant_override("separation", 12)
	_nomes.add_child(coluna)
	var folga := Control.new()
	folga.custom_minimum_size.y = 60
	coluna.add_child(folga)
	for par: Array in [["Nome da loja", _nome_da_loja], ["Nome do cachorro", _nome_do_cachorro]]:
		coluna.add_child(_rotulo(par[0], 22, Tela.OURO))
		var campo: LineEdit = par[1]
		campo.max_length = Predio.LETRAS
		campo.custom_minimum_size.y = 58
		campo.add_theme_font_size_override("font_size", 26)
		campo.add_theme_stylebox_override("normal", Tela.caixa(Color("fdf6e6"), Color("c9a86a"), 3, 12, 10))
		campo.add_theme_stylebox_override("focus", Tela.caixa(Color.TRANSPARENT, Tela.OURO, 4, 12, 10))
		for cor: String in ["font_color", "caret_color"]:
			campo.add_theme_color_override(cor, Color("21182f"))
		campo.select_all_on_focus = true
		campo.text_submitted.connect(func(_t: String) -> void: _batizar())
		coluna.add_child(campo)
	var pronto := _botao("Pronto", _batizar)
	pronto.custom_minimum_size.y = 64
	pronto.add_theme_font_size_override("font_size", 25)
	_pintar_de_verde(pronto)
	coluna.add_child(pronto)


func _abrir_nomes() -> void:
	_nome_da_loja.text = progresso.predio.nome_loja
	_nome_do_cachorro.text = progresso.predio.nome_cachorro
	_nomes.show()
	mexeu.emit("toque")


func _batizar() -> void:
	progresso.batizar(_nome_da_loja.text, _nome_do_cachorro.text)
	_nomes.hide()
	_tentar(true, "escolher")


## Uma dica por vez, só enquanto a pessoa ainda não fez aquilo.
func _novidade() -> String:
	if not progresso.marcos.has("plantou"):
		return "A estufa abriu! Plante uma flor:\nela cresce enquanto você joga."
	if not progresso.marcos.has("cuidou") and range(progresso.vasos.size()).any(progresso.pode_cuidar):
		return "Toque em Cuidar: capricho vira estrela,\ne estrela vira ouro na entrega."
	if progresso.cidade.raras > 0:
		return "%s achou uma semente rara!\nPlante em Rara: é uma híbrida de 2 estrelas." % progresso.predio.nome_cachorro
	if progresso.sabe_cruzar() and progresso.hibridas.is_empty():
		return "Agora você sabe cruzar!\nA bancada fica no 2º andar."
	return ""


static func _faixa(texto: String, destaque := true) -> Control:
	var quadro := PanelContainer.new()
	quadro.mouse_filter = Control.MOUSE_FILTER_PASS
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("4a3a16") if destaque else Color("1f4038"), Tela.OURO if destaque else Color("3a6b5a"), 2, 16, 8))
	var l := _rotulo(texto, 18, Tela.OURO if destaque else Color("c9e8d4"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	var custo := progresso.custo(m)
	return _cartao(ICONES[m.chave], m.nome, m.texto, progresso.nivel(m.chave), m.maximo, custo, progresso.nivel(m.chave) < m.maximo and progresso.ouro >= custo, preload("res://icones/ouro.svg"),
		func() -> void: _tentar(progresso.comprar(m), "caixa", m.chave), _especial(m))


## Só aparece quando falta um nível, como nas cartas de arma, e depois dele.
func _especial(m: Dictionary) -> String:
	if not m.has("especial") or progresso.nivel(m.chave) < m.maximo - 1:
		return ""
	return m.especial if progresso.no_maximo(m.chave) else "No máximo: " + m.especial


## Uma melhoria à venda, em ouro ou em colheita.
func _cartao(icone: Texture2D, nome: String, texto: String, nivel: int, maximo: int, custo: int, da: bool, moeda: Texture2D, ao_comprar: Callable, especial := "") -> Control:
	var cheia := nivel >= maximo
	var b := _botao("No máximo" if cheia else str(custo), ao_comprar)
	b.disabled = not da
	if not cheia:
		b.icon = moeda
		b.add_theme_constant_override("icon_max_width", 26)
	if da:
		_pintar_de_verde(b)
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
	linha.add_child(Casa.new(icone, nivel - 1, maximo - 1, 62))
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.alignment = BoxContainer.ALIGNMENT_CENTER
	meio.add_theme_constant_override("separation", 0)
	linha.add_child(meio)
	for par: Array in [[nome, 18, Color.WHITE], [texto, 14, Color("c9e8d4")], [especial, 14, Tela.OURO]]:
		if par[0] == "":
			continue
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
			if not progresso.liberada(flor) or not Progresso.nasce_em(flor, progresso.sala_de(i)):
				continue
			var custo: int = Progresso.FLORES[flor].custo
			var b := _botao("Grátis" if custo == 0 else str(custo), func() -> void: _tentar(progresso.plantar(i, flor), "plantar", "", i))
			b.icon = FLORES[flor]
			b.add_theme_constant_override("icon_max_width", 34)
			b.disabled = progresso.ouro < custo
			opcoes.append(b)
		if progresso.cidade.raras > 0 and progresso.sala_de(i) != Predio.Sala.FRIA:
			var rara := _botao("Rara x%d" % progresso.cidade.raras, func() -> void: _tentar(progresso.plantar_rara(i), "plantar", "", i))
			rara.icon = preload("res://icones/sementes.svg")
			rara.add_theme_constant_override("icon_max_width", 34)
			for estado: String in ["normal", "hover"]:
				rara.add_theme_stylebox_override(estado, Tela.caixa(Color("4a3a16"), Tela.OURO, 2, 12))
			opcoes.append(rara)
		return _linha(preload("res://icones/vaso.svg"), "Vaso vazio", "", opcoes)
	var dados := Progresso.FLORES[v.flor]
	if progresso.pronta(i):
		return _linha(FLORES[v.flor], dados.nome, "No ponto!", [_botao("Colher +%d" % progresso.rende(), func() -> void: _tentar(progresso.colher(i), "achou", "", i))], -1.0, v.estrelas)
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
