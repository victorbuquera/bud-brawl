class_name Passeio
extends Node3D
## A cidade sem horda: andar, conversar com os vizinhos e entrar na loja.

enum Quem { CIDA, ZE, CAIO, RALADO }

const PORTA := Vector3(Mapa.FACHADA * Mapa.QUADRA, 0, -34.6)
const CHEGADA := Vector3(Mapa.FACHADA * Mapa.QUADRA, 0, -31.5)
const PASSADA := 1.35
const LUGARES: Array[Vector3] = [Vector3(7.4, 0, -26.6), Vector3(-10, 0, -9.2), Vector3(10, 0, 11.0), Vector3(-30, 0, 8.6)]
const LAGO := Vector3(10, 0, 50)
## Até onde, do meio do lago, dá para pescar da margem.
const MARGEM := 4.7
const ZOOM_DA_PESCA := 0.68

## Pulo do dash: o que anda no mínimo e no máximo, e entre que alturas.
const ALCANCE := 4.6
const PULO_MAXIMO := 12.0
const PULO_BAIXO := 1.15
const PULO_ALTO := 6.0
const CASA := 0.5
## Na escolha de com quem falar, quanto estar na frente vale em distância.
const PESO_DA_FRENTE := 0.7
const COR_DO_ESCOLHIDO := Color("8fe36b")
## Daqui para cima, quem fala é a turma do piquenique.
const TURMA := 10
## Depois dos de `Quem` vêm os de `Amigos.GENTE`.
const AMIGOS := 4
## Daqui para cima, quem fala é um dos `moradores`.
const MORADORES := 100
## Reciclagem e Caixa d'água.
const QUADRA_DA_PECA: Array[int] = [1, 3]
const BALCAO_DO_PASTEL := Vector3(29.7, 0, 9.4)

var jogo: Principal
var vizinhos: Array[Vizinho] = []
## Os de `Moradores.GENTE` que ainda não são vizinhos, pela chave.
var moradores := {}
## Onde começa, em `_obstaculos`, o retângulo de cada um dos `moradores`.
var _obstaculo_dos_moradores := 0
## Leva quem muda de lugar andando, em vez de aparecer lá.
var caminhada := Caminhada.new(self)
## Quem a rotina colocou em algum lugar na última vez: Vizinho -> obstáculo.
var _da_rotina := {}
## Onde cada um dos `vizinhos` fica de dia.
var _lugares: Array[Vector3] = []
var _xadrez := MeshInstance3D.new()
## Só é montado no primeiro passeio, para não atrasar a abertura do jogo.
var bairro: Bairro
var figurantes: Array[Figurante] = []
var bola: Bola
## A bola solta da quadra de basquete.
var quicada: Bola
var cesta: Cesta
var _colecao := MarginContainer.new()
var _peixario := Peixario.new()
## A turma sentada no piquenique.
var turma: Array[Figurante] = []
var piquenique: Piquenique
var viatura: Viatura
## O lanche à venda aqui perto, ou "".
var _lanche := ""
var gols := 0
var rolagem := Rolagem.new()
## Para onde a câmera olha, a partir do Bud.
var desvio := Vector3.ZERO
var _nuvens := Nevoa.new()
var _na_quadra := false
var _pisou := 0.0
var _onde_estava := Vector3.ZERO
var _foto: SubViewport
var _mini := Mapinha.new()
var _mapa := MarginContainer.new()
var _grande := Mapinha.new()
var _esquiva := BotaoEsquiva.new()
## Com quem se está falando, ou -1.
var falando := -1
var _ganho := {}
var pescaria: Pescaria
var zoom := 1.0
var banquinho: Banquinho
var _no_banco := false
var parquinho: Parquinho
var bar: Bar
## A mesa do bar aqui perto, ou -1.
var _mesa_perto := -1
## O brinquedo aqui perto, ou -1.
var _brinquedo := -1
## Senta e levanta: só do banco, para não brigar com pescar ou conversar.
var _assento: Button
var _passar: Button
## O pedaço do dia que já foi avisado.
var _parte := Clima.Parte.MANHA
var _botao_skate := BotaoEsquiva.new()
var _botao_guardar := BotaoEsquiva.new()
## O nome da manobra, miúdo em cima do Bud, e quanto falta para sumir.
var _manobra := Label.new()
var _manobra_falta := 0.0
var _ensinou_gesto := false
var _icone_aviso := TextureRect.new()
var _medindo := -1
var _malhas_medidas: Array = []
var _perto := -1
var _no_lago := false
var _alturas := {}
var _aviso := PanelContainer.new()
var _texto_aviso := Label.new()
var _aviso_falta := 0.0
var _obstaculos: Array[Rect2] = []
var _camada := CanvasLayer.new()
var _margem := MarginContainer.new()
var _setas := Setas.new()
var _ouro := Label.new()
var _olho := Oculos.new()
var _avisou_do_olho := false
var celular: Highphone
var _botao_celular: Button
var _relogio := Label.new()
var _novas := Label.new()
## Quanto falta para o Highphone tocar, depois de chegar na cidade.
var _toca_em := -1.0
var _acao: Button
var _painel := PanelContainer.new()
var _conversa := VBoxContainer.new()
## As peças da antena largadas na rua.
var _pecas: Array[MeshInstance3D] = []
## O que as missões mandam procurar: { no, quem, i }.
var _achados: Array[Dictionary] = []
## Uma fala que toma a vez da conversa: resposta a um recado, segredo ou assunto.
var _na_vez := {}


func _ready() -> void:
	vizinhos.assign([
		Vizinho.new("Dona Cida", preload("res://icones/pacote.svg"), Predio.TURMA[1].modelo, Predio.TURMA[1].cores),
		Vizinho.new("Zé Bota", preload("res://icones/sementes.svg"), preload("res://modelos/personagem/cauboi.gltf"),
			{ "Skin": "e0a27a", "Jacket": "8a5530", "Top": "f0d9a8", "Scarf": "e8505b", "HatBrown": "7a4a2a", "HatLightBrown": "c98a4a", "Pants": "3d5f9a", "Face": Vizinho.OLHOS, "Hair": "b8642e" }),
		Vizinho.new("Caio Gourmet", preload("res://icones/chefe.svg"), preload("res://modelos/personagem/engravatado.gltf"),
			{ "Skin": "f0bf9a", "Black": "4a3f78", "Belt": "ffd23f", "Shirt": "fff4ec", "Details": "ffd23f", "Face": Vizinho.OLHOS, "Hair": "2f2340" }),
		Vizinho.new("Ralado", preload("res://icones/skate.svg"), Predio.TURMA[2].modelo, Predio.TURMA[2].cores),
	])
	vizinhos[Quem.RALADO].na_cabeca(Vizinho.bone())
	var lugares := LUGARES.duplicate()
	for g in Amigos.GENTE.filter(func(a: Dictionary) -> bool: return not a.has("morador")):
		vizinhos.append(Vizinho.new(g.nome, g.icone, g.modelo, g.cores))
		vizinhos[-1].na_cabeca(Amigos.enfeite(g.chave))
		lugares.append(g.lugar)
	for i in vizinhos.size():
		vizinhos[i].position = lugares[i]
		add_child(vizinhos[i])
		_obstaculos.append(Rect2(lugares[i].x - 0.35, lugares[i].z - 0.35, 0.7, 0.7))
	var m := Malha.new()
	_barraca(m, LUGARES[Quem.ZE], Color("b87440"), Color("e8505b"), Color("f7f3ee"), "TROCA-TROCA DO ZÉ")
	_barraca(m, LUGARES[Quem.CAIO], Color("4a3f78"), Color("2f2340"), Color("ffd23f"), "ERVA GOURMET S.A.")
	var barracas := MeshInstance3D.new()
	barracas.mesh = m.pronta()
	barracas.material_override = Malha.material()
	barracas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(barracas)
	_lugares.assign(lugares)
	_xadrez.mesh = Moradores.xadrez()
	_xadrez.material_override = Malha.material()
	_xadrez.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_xadrez.position = Moradores.XADREZ
	add_child(_xadrez)
	_obstaculo_dos_moradores = _obstaculos.size()
	for g in Moradores.GENTE:
		if g.has("modelo"):
			var v := Vizinho.new(g.nome, null, g.modelo, g.cores)
			v.na_cabeca(Moradores.enfeite(g.chave))
			add_child(v)
			moradores[g.chave] = v
			_obstaculos.append(Rect2())
	add_child(rolagem)
	add_child(_nuvens)
	_montar_tela()
	hide()
	_camada.hide()


## Balcão com toldo listrado, atrás do dono.
func _barraca(m: Malha, dono: Vector3, madeira: Color, listra: Color, outra: Color, nome: String) -> void:
	var c := dono + Vector3(0, 0, -2.3)
	m.caixa(c + Vector3(0, 0.45, 0), Vector3(3.4, 0.9, 0.9), madeira)
	m.caixa(c + Vector3(0, 0.95, 0), Vector3(3.7, 0.12, 1.1), madeira.lightened(0.25))
	for lado: float in [-1.0, 1.0]:
		m.caixa(c + Vector3(lado * 1.7, 1.2, -0.5), Vector3(0.12, 2.4, 0.12), madeira.darkened(0.2))
		m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 0.55), c + Vector3(lado * 1.15, 1.0, 0))
		Planta.pe(m)
		m.transformacao = Transform3D.IDENTITY
	for k in 8:
		m.transformacao = Transform3D(Basis(Vector3.RIGHT, 0.4), c + Vector3(-1.75 + k * 0.5, 2.4, -0.25))
		m.caixa(Vector3.ZERO, Vector3(0.5, 0.1, 1.2), listra if k % 2 else outra)
	m.transformacao = Transform3D.IDENTITY
	_obstaculos.append(Rect2(c.x - 1.85, c.z - 0.6, 3.7, 1.2))
	var letreiro := Label3D.new()
	letreiro.text = nome
	letreiro.font_size = 72
	letreiro.outline_size = 24
	letreiro.pixel_size = 0.0075
	letreiro.modulate = Tela.OURO
	letreiro.outline_modulate = Tela.ESCURO
	letreiro.transform = Transform3D(Basis(Vector3.RIGHT, -0.8), c + Vector3(0, 3.1, -0.6))
	add_child(letreiro)


func _montar_tela() -> void:
	add_child(_camada)
	_camada.add_child(_setas)
	_setas.passeio = self
	_margem.theme = jogo.tela._tema
	_margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	_camada.add_child(Tela._solta(_margem))
	var coluna := Tela._solta(VBoxContainer.new())
	coluna.add_theme_constant_override("separation", 10)
	_margem.add_child(coluna)
	var topo := Tela._solta(HBoxContainer.new())
	coluna.add_child(topo)
	var bolso := Tela._solta(PanelContainer.new())
	bolso.add_theme_stylebox_override("panel", Tela.caixa(Color(Color("4a3a16"), 0.94), Tela.OURO, 3, 16, 5))
	topo.add_child(bolso)
	var moedas := Tela._solta(HBoxContainer.new())
	bolso.add_child(moedas)
	moedas.add_child(Tela._imagem(preload("res://icones/ouro.svg"), 32))
	Tela._texto(_ouro, 24)
	_ouro.add_theme_color_override("font_color", Tela.OURO)
	moedas.add_child(_ouro)
	_olho.pressed.connect(trocar_oculos)
	topo.add_child(_olho)
	var vao := Tela._solta(Control.new())
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(vao)
	topo.add_child(Tela.botao_de_som(jogo.abrir_menu_som))
	var voltar := Loja._botao("Voltar para a loja", entrar_na_loja)
	voltar.custom_minimum_size = Vector2(190, 48)
	topo.add_child(voltar)
	var meio := Tela._solta(Control.new())
	meio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(meio)
	_mini.passeio = self
	_mini.custom_minimum_size = Vector2.ONE * Mapinha.LADO
	_mini.size_flags_horizontal = Control.SIZE_SHRINK_END
	_mini.gui_input.connect(func(evento: InputEvent) -> void:
		if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
			abrir_mapa(true))
	coluna.add_child(_mini)
	coluna.move_child(_mini, 1)
	_camada.add_child(_esquiva)
	_botao_skate.icone = preload("res://icones/skate.svg")
	_botao_skate.legenda = "[Q]"
	_camada.add_child(_botao_skate)
	_manobra.theme = jogo.tela._tema
	Tela._texto(_manobra, 19)
	_manobra.hide()
	_camada.add_child(_manobra)
	_botao_guardar.icone = preload("res://icones/estilingue.svg")
	_botao_guardar.legenda = "[R]"
	_camada.add_child(_botao_guardar)
	_montar_mapa()
	pescaria = Pescaria.new(self)
	_camada.add_child(pescaria)
	cesta = Cesta.new(self)
	_camada.add_child(cesta)
	banquinho = Banquinho.new(self)
	add_child(banquinho)
	parquinho = Parquinho.new(self)
	add_child(parquinho)
	bar = Bar.new(self)
	add_child(bar)
	_montar_colecao()
	_montar_celular()
	Tela._solta(_aviso)
	_aviso.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_aviso.add_theme_stylebox_override("panel", Tela.caixa(Color(Color("4a3a16"), 0.95), Tela.OURO, 3, 18, 10))
	_aviso.hide()
	var recado := Tela._solta(HBoxContainer.new())
	recado.add_theme_constant_override("separation", 10)
	_icone_aviso = Tela._imagem(preload("res://icones/sementes.svg"), 44)
	recado.add_child(_icone_aviso)
	Tela._texto(_texto_aviso, 20)
	recado.add_child(_texto_aviso)
	_aviso.add_child(recado)
	coluna.add_child(_aviso)
	_painel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_painel.add_theme_stylebox_override("panel", Tela.caixa(Color(Tela.FUNDO, 0.97), Tela.OURO, 3, 20, 16))
	_conversa.add_theme_constant_override("separation", 12)
	_painel.add_child(_conversa)
	coluna.add_child(_painel)
	_acao = Loja._botao("", agir)
	_verde(_acao)
	_acao.custom_minimum_size = Vector2(360, 76)
	_acao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.add_child(_acao)
	_assento = Loja._botao("", usar_banco)
	_assento.custom_minimum_size = Vector2(250, 56)
	_assento.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_assento.hide()
	coluna.add_child(_assento)
	coluna.move_child(_assento, _acao.get_index())
	_passar = Loja._botao("", passar_ou_pedir)
	_passar.custom_minimum_size = Vector2(360, 60)
	_passar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_passar.hide()
	coluna.add_child(_passar)
	coluna.move_child(_passar, _acao.get_index())


func _montar_mapa() -> void:
	_mapa.theme = jogo.tela._tema
	_mapa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mapa.hide()
	_camada.add_child(_mapa)
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color(Tela.FUNDO, 0.97), Tela.OURO, 3, 20, 12))
	_mapa.add_child(quadro)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	quadro.add_child(coluna)
	var topo := HBoxContainer.new()
	coluna.add_child(topo)
	var titulo := Loja._rotulo("Mapa do bairro", 27, Tela.OURO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)
	var fechar := Loja._botao("Fechar" if OS.has_feature("mobile") else "Fechar  [M]", abrir_mapa.bind(false))
	fechar.custom_minimum_size = Vector2(150, 52)
	topo.add_child(fechar)
	_grande.passeio = self
	_grande.inteiro = true
	_grande.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(_grande)


func _montar_colecao() -> void:
	_colecao.theme = jogo.tela._tema
	_colecao.set_anchors_preset(Control.PRESET_FULL_RECT)
	_colecao.hide()
	_camada.add_child(_colecao)
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color(Tela.FUNDO, 0.98), Tela.OURO, 3, 20, 12))
	_colecao.add_child(quadro)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	quadro.add_child(coluna)
	var topo := HBoxContainer.new()
	coluna.add_child(topo)
	var titulo := Loja._rotulo("Peixário", 27, Tela.OURO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)
	var fechar := Loja._botao("Fechar", abrir_colecao.bind(false))
	fechar.custom_minimum_size = Vector2(150, 52)
	topo.add_child(fechar)
	var rolo := ScrollContainer.new()
	rolo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolo.add_child(_peixario)
	coluna.add_child(rolo)


func _montar_celular() -> void:
	_botao_celular = Loja._botao("", abrir_celular)
	_botao_celular.theme = jogo.tela._tema
	_botao_celular.icon = preload("res://icones/celular.svg")
	_botao_celular.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_botao_celular.add_theme_constant_override("icon_max_width", 48)
	_botao_celular.custom_minimum_size = Vector2(68, 64)
	_botao_celular.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_camada.add_child(_botao_celular)
	Tela._texto(_novas, 18)
	_novas.add_theme_stylebox_override("normal", Tela.caixa(Tela.PERIGO, Tela.ESCURO, 3, 16))
	_novas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_novas.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_novas.position = Vector2(48, -8)
	_novas.size = Vector2(32, 32)
	_botao_celular.add_child(_novas)
	# O relógio fica montado na borda de baixo do minimapa, metade para dentro.
	Tela._texto(_relogio, 20)
	_relogio.add_theme_stylebox_override("normal", Tela.caixa(Color(Tela.ESCURO, 0.9), Color("7a5cb5"), 3, 16, 10))
	_relogio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mini.add_child(_relogio)
	celular = Highphone.new(self)
	_camada.add_child(celular)


func abrir_celular() -> void:
	if ocupado() or jogo.jogador.pulando:
		return
	_toca_em = -1.0
	jogo.controle.soltar()
	celular.abrir()


func _cuidar_do_celular(dt: float) -> void:
	_botao_celular.visible = not ocupado()
	_botao_celular.position = Vector2(12, _margem.get_theme_constant("margin_top") + 60)
	var novas := jogo.progresso.mensagens_novas()
	_novas.visible = novas > 0
	_novas.text = str(novas)
	_novas.position.x = _botao_celular.size.x - 20.0
	_relogio.text = jogo.clima.relogio()
	_relogio.position = (Vector2(_mini.size.x * 0.5, _mini.size.y) - _relogio.size * 0.5).floor()
	if _toca_em > 0.0 and not ocupado():
		_toca_em -= dt
		if _toca_em <= 0.0 and novas > 0:
			celular.soar()
			avisar("Mensagem nova no Highphone!", preload("res://icones/mensagem.svg"))


func lendo_colecao() -> bool:
	return _colecao.visible


func abrir_colecao(abrir: bool) -> void:
	if abrir:
		_peixario.montar(jogo.progresso)
		var lados := int(maxf(12.0, (get_viewport().get_visible_rect().size.x - 720.0) * 0.5))
		for lado: String in ["left", "right"]:
			_colecao.add_theme_constant_override("margin_" + lado, lados)
		_colecao.add_theme_constant_override("margin_bottom", 12)
		_colecao.add_theme_constant_override("margin_top", _margem.get_theme_constant("margin_top"))
	_colecao.visible = abrir
	jogo.sons.tocar("toque")


func abrir_mapa(abrir: bool) -> void:
	if abrir and (celular.visible or falando >= 0 or pescaria.visible or cesta.visible or banquinho.ativo() or parquinho.ativo() or bar.sentado()):
		return
	_mapa.visible = abrir
	jogo.controle.soltar()
	jogo.sons.tocar("toque")


## Conversando, pescando, sentado ou lendo o mapa, o Bud fica parado.
func ocupado() -> bool:
	return falando >= 0 or _mapa.visible or pescaria.visible or cesta.visible or banquinho.ativo() or parquinho.ativo() or bar.sentado() or celular.visible or jogo.menu_som.visible


## O botão de voltar do celular fecha o que estiver aberto.
func largar() -> void:
	if celular.visible:
		celular.voltar()
	elif _colecao.visible:
		abrir_colecao(false)
	elif pescaria.visible:
		pescaria.terminar()
	elif cesta.visible:
		cesta.terminar()
	elif _mapa.visible:
		abrir_mapa(false)
	elif banquinho.ativo():
		banquinho.levantar()
	elif parquinho.ativo():
		parquinho.largar()
	elif bar.sentado():
		bar.levantar()
	else:
		calar()


func avisar(texto: String, icone: Texture2D, segundos := 5.0) -> void:
	# Em pé, o recado no meio ficaria embaixo do botão de esquiva.
	_aviso.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if get_viewport().get_visible_rect().size.x < 760.0 else Control.SIZE_SHRINK_CENTER
	_texto_aviso.text = texto
	_icone_aviso.texture = icone
	_aviso_falta = segundos


func calar_aviso() -> void:
	_aviso_falta = 0.0
	_aviso.hide()


func trocar_skate() -> void:
	var j := jogo.jogador
	if ocupado() or j.pulando:
		return
	j.montar_no_skate(not j.skate.visible)
	jogo.sons.tocar("pouso" if j.skate.visible else "toque", 0.9)
	if j.skate.visible and not _ensinou_gesto:
		_ensinou_gesto = true
		var como := "Puxe com o segundo dedo:" if OS.has_feature("mobile") else "Puxe com o botão esquerdo:"
		avisar(como + "\ncima Ollie, baixo Shove-it,\nesquerda Kickflip,\ndireita Heelflip.", preload("res://icones/skate.svg"), 7.0)


func mostrar_manobra(nome: String) -> void:
	_manobra.text = nome
	_manobra.reset_size()
	_manobra_falta = 0.9
	anotar("manobra")


func guardar_estilingue() -> void:
	var j := jogo.jogador
	if ocupado() or j._corpo.guardando():
		return
	j.guardar(not j.guardou())
	jogo.progresso.cidade.sem_estilingue = j.guardou()
	jogo.progresso.gravar()
	jogo.sons.tocar("estilingue", 0.75 if j.guardou() else 1.15)
	# O estalo de prender nas costas, ou de fechar a mão no cabo.
	var espera := Boneco.GUARDAR * (Boneco.PRENDE_EM if j.guardou() else 1.0 - 0.1)
	create_tween().tween_callback(func() -> void:
		if visible:
			jogo.sons.tocar("pouso", 1.5)
			jogo.fagulhas.estourar(j.position + Vector3.UP * 1.3, 6, Fagulhas.POEIRA, 1.8, 0.09, 0.35)).set_delay(espera)


func trocar_oculos() -> void:
	var p := jogo.progresso
	if p.cidade.oculos == 0:
		return
	p.por_oculos(not p.cidade.de_oculos)
	jogo.sons.tocar("toque")


## O vermelho sobe no banco, enquanto ele fuma, e no resto do tempo vai sumindo.
func _cuidar_do_olho(dt: float) -> void:
	var p := jogo.progresso
	if not banquinho.fumando():
		p.clarear_o_olho(dt)
	jogo.jogador.mostrar_rosto(p.cidade.olho, p.oculos_no_rosto())
	_olho.mostrar(p.cidade.olho, p.oculos_no_rosto(), p.cidade.oculos > 0)
	viatura.desconfia = p.desconfianca()
	viatura.de_oculos = p.cidade.de_oculos
	if not p.na_cara():
		_avisou_do_olho = false
	elif not _avisou_do_olho:
		_avisou_do_olho = true
		avisar("Olho vermelho!\nA polícia desconfia mais até passar.", preload("res://icones/olho.svg"))


func _montar_skate() -> void:
	jogo.jogador.skate.montar(jogo.progresso.cidade.skate, jogo.progresso.cidade.pintura)


func _virar_tempo() -> void:
	match jogo.clima.tipo:
		Clima.Tipo.CHUVA:
			avisar("Começou a chover!\nO dourado e os raros sobem no lago.", jogo.clima.icone())
		Clima.Tipo.VENTANIA:
			avisar("Bateu um vento!\nBom para traíra e piau.", jogo.clima.icone())
		Clima.Tipo.SOL:
			avisar("Abriu um solzão!\nBom para tilápia e tucunaré.", jogo.clima.icone())


static func _verde(b: Button) -> void:
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 3, 18))
	b.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 3, 18))


func _montar_bairro() -> void:
	bairro = Bairro.new()
	add_child(bairro)
	parquinho.montar()
	_medir_alturas()
	bola = Bola.new()
	bola.jogo = jogo
	add_child(bola)
	bola.gol.connect(_fazer_gol)
	quicada = Bola.new(true)
	quicada.jogo = jogo
	add_child(quicada)
	_largar_pecas()
	_chamar_a_turma()
	_foto = Mapinha.fotografar(self)
	_mini.foto = _foto.get_texture()
	_grande.foto = _mini.foto
	viatura = Viatura.new()
	viatura.parou.connect(_blitz)
	figurantes.assign([Cachorro.new(), Ciclista.new(), Sorveteiro.new(), viatura])
	var cachorro := figurantes[0] as Cachorro
	cachorro.bola = bola
	cachorro.achou.connect(_achar_semente)
	for f in figurantes:
		f.jogo = jogo
		add_child(f)


## Um canto livre, perto do meio da quadra de cada peça.
func _largar_pecas() -> void:
	for i in Predio.PECAS_NA_CIDADE:
		var no := MeshInstance3D.new()
		no.mesh = Salas.peca_da_antena(i)
		no.material_override = Malha.material()
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.position = _canto_livre(Bairro.meio_da_quadra(QUADRA_DA_PECA[i]))
		no.scale = Vector3.ONE * 0.9
		add_child(no)
		_pecas.append(no)
	for quem in Amigos.GENTE.size():
		for m: Dictionary in Amigos.GENTE[quem].missoes:
			for i in m.quadras.size() if m.tipo == "achar" else 0:
				var no := MeshInstance3D.new()
				no.mesh = Amigos.achado(Amigos.GENTE[quem].chave)
				no.material_override = Malha.material()
				no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				no.position = _canto_livre(Bairro.meio_da_quadra(m.quadras[i]))
				# Aparece por cima de tudo: guarda-sol e árvore não o escondem.
				var sinal := Label3D.new()
				sinal.text = "!"
				sinal.font_size = 110
				sinal.outline_size = 30
				sinal.pixel_size = 0.0075
				sinal.modulate = Tela.OURO
				sinal.outline_modulate = Tela.ESCURO
				sinal.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				sinal.no_depth_test = true
				sinal.position.y = 1.1
				no.add_child(sinal)
				no.hide()
				add_child(no)
				_achados.append({ "no": no, "quem": quem, "i": i })


func _canto_livre(meio: Vector3) -> Vector3:
	for volta in range(4, 16):
		for k in 12:
			var p := meio + Vector3(cos(TAU * k / 12.0), 0, sin(TAU * k / 12.0)) * volta * 0.4
			if not _paredes().any(func(r: Rect2) -> bool: return r.grow(0.8).has_point(Vector2(p.x, p.z))):
				return p
	return meio


func _cuidar_das_pecas() -> void:
	for i in _pecas.size():
		var no := _pecas[i]
		no.visible = jogo.progresso.falta_peca(i)
		if not no.visible:
			continue
		var t := Time.get_ticks_msec() * 0.001
		no.rotation.y = t * 1.6
		no.position.y = 0.45 + 0.12 * sin(t * 2.6)
		var perto := jogo.jogador.position - no.position
		perto.y = 0.0
		if perto.length() < 1.2 and not jogo.jogador.pulando and jogo.progresso.pegar_peca(i):
			no.hide()
			jogo.sons.tocar("achou")
			jogo.fagulhas.estourar(no.position, 18, Fagulhas.OURO, 4.0, 0.15, 0.8, 4.0)
			var faltam: int = jogo.progresso.predio.pecas.count(false)
			avisar("%s, para a antena!\n%s" % [Predio.PECAS[i].nome, "Agora é só consertar, no terraço." if faltam == 0 else "Falta%s %d." % ["" if faltam == 1 else "m", faltam]], preload("res://icones/antena.svg"), 6.0)


func _cuidar_dos_achados() -> void:
	var p := jogo.progresso
	for a in _achados:
		var no: MeshInstance3D = a.no
		no.visible = p.missao(a.quem).get("tipo") == "achar" and a.i not in p.amigo(a.quem).achados
		if not no.visible:
			continue
		var t: float = Time.get_ticks_msec() * 0.001 + a.i
		no.rotation.y = t * 1.6
		no.position.y = 0.75 + 0.12 * sin(t * 2.6)
		var perto := jogo.jogador.plano().distance_to(Vector2(no.position.x, no.position.z))
		if perto < 1.2 and not jogo.jogador.pulando and p.pegar_achado(a.quem, a.i):
			no.hide()
			jogo.sons.tocar("achou")
			jogo.fagulhas.estourar(no.position, 18, Fagulhas.OURO, 4.0, 0.15, 0.8, 4.0)
			_contar_missao(a.quem)


## Conta para as missões deste tipo e avisa como elas vão.
func anotar(tipo: String) -> void:
	for quem in jogo.progresso.anotar(tipo):
		_contar_missao(quem)


func _contar_missao(quem: int) -> void:
	var p := jogo.progresso
	var g := Amigos.GENTE[quem]
	var m := p.missao(quem)
	avisar("%s: missão pronta!\nVolte para contar." % g.nome if p.missao_pronta(quem) else "%s\n%d de %d" % [m.nome, p.andamento(quem), m.quanto], g.icone, 4.0)


## O que a pessoa sente em volta na hora de abrir o coração.
func _em_volta() -> Array:
	var tem := []
	if jogo.clima.parte() == Clima.Parte.NOITE:
		tem.append("noite")
	if jogo.clima.tipo == Clima.Tipo.CHUVA:
		tem.append("chuva")
	if jogo.jogador.guardou():
		tem.append("sem_estilingue")
	return tem


## Três amigos na toalha do piquenique, de olho vermelho.
func _chamar_a_turma() -> void:
	var meio := Bairro.meio_da_quadra(18)
	piquenique = Piquenique.new(self)
	turma.assign([
		Fumante.new(preload("res://modelos/personagem/ciclista.gltf"), { "Skin": "7a4e34", "Shirt": "f7f3ee", "Pants": "3f7d4a", "Belt": "2b1d1a", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" }, 0.0),
		Fumante.new(preload("res://modelos/personagem/freguesa.gltf"), { "Skin": "e0a27a", "Shirt": "ffd23f", "Pants": "e8505b", "Detail": "ff7a2f", "Belt": "5b3a29", "Face": Vizinho.OLHOS, "Hair": "b0432e" }, 2.1),
		Fumante.new(preload("res://modelos/personagem/casual.gltf"), { "Skin": "c98660", "Shirt": "8e5bd6", "Pants": "3d5f9a", "Belt": "2b1d1a", "Face": Vizinho.OLHOS, "Hair": "e4c46a" }, 4.0),
	])
	for i in turma.size():
		var f := turma[i] as Fumante
		f.jogo = jogo
		f.nuvens = _nuvens
		f.position = meio + Piquenique.LUGARES[i]
		f.rotation.y = [0.0, -0.8, 0.8][i]
		add_child(f)
		f.sentar()
	piquenique.gente = turma
	add_child(piquenique)


func _fazer_gol() -> void:
	gols += 1
	bairro.placar.text = "GOLS %d" % gols
	jogo.sons.tocar("gol")
	jogo.fagulhas.estourar(bola.position + Vector3.UP * 0.8, 26, Fagulhas.FESTA, 4.5, 0.15, 0.9, 7.0, 0.6)
	avisar("GOOOL!", preload("res://icones/estrela.svg"), 1.8)
	anotar("gol")


func _blitz() -> void:
	var p := jogo.progresso
	var visto := "Blitz! Que olho vermelho é esse?" if p.na_cara() else "Blitz! Belos óculos. Alvará conferido." if p.cidade.de_oculos else "Blitz! Alvará conferido."
	var taxa := p.pagar_blitz()
	mostrar_ouro()
	jogo.controle.soltar()
	avisar(visto + "\n" + ("Taxa do carimbo: %d de ouro." % taxa if taxa > 0 else "Sem ouro? Fica para a próxima.") + ("\nO Ralado sabe disfarçar isso." if p.pode_ganhar_oculos() else ""), preload("res://icones/viatura.svg"), 6.0)


func mostrar_ouro() -> void:
	_ouro.text = jogo.progresso.ouro_na_tela()


func ouvindo_violao() -> bool:
	return visible and piquenique != null and piquenique.ouvindo()


func tocando_na_gangorra() -> bool:
	return visible and parquinho != null and parquinho.ritmo != null and parquinho.ritmo.tocando


func na_cesta() -> bool:
	return cesta.andando()


func _achar_semente() -> void:
	if jogo.progresso.achar_semente():
		jogo.sons.tocar("achou")
		avisar("%s achou uma semente rara!\nPlante na sala quente." % jogo.progresso.predio.nome_cachorro, preload("res://icones/sementes.svg"), 6.0)
		_aviso.show()


func comecar() -> void:
	jogo.progresso.visitar()
	if bairro == null:
		_montar_bairro()
	jogo.mapa.partida.hide()
	_foto.render_target_update_mode = SubViewport.UPDATE_ONCE
	bola.voltar()
	quicada.voltar()
	jogo.jogador.pista = Pista.new(jogo)
	Luz.seguir_a_pista(jogo.jogador._no_chao)
	jogo.jogador.chao = 0.03
	cesta.terminar()
	banquinho.terminar()
	parquinho.terminar()
	bar.terminar()
	_parte = Clima.Parte.MANHA
	_nuvens.limpar()
	gols = 0
	bairro.placar.text = "GOLS 0"
	desvio = Vector3.ZERO
	_aviso.hide()
	_aviso_falta = 0.0
	_montar_skate()
	jogo.jogador.montar_no_skate(false)
	jogo.jogador.guardar(jogo.progresso.cidade.sem_estilingue, true)
	pescaria.terminar()
	zoom = 1.0
	piquenique.comecar()
	viatura.vir(jogo.progresso.cidade.ronda, jogo.progresso.cidade.blitz)
	(figurantes[0] as Cachorro).nome = jogo.progresso.predio.nome_cachorro
	(figurantes[0] as Cachorro).vir(not jogo.progresso.cidade.cavou)
	_seguir_rotina()
	jogo.jogador.limite_sul = Bairro.FIM
	jogo.jogador.position = CHEGADA
	jogo.jogador.rotation.y = 0.0
	jogo.jogador.pressa = PASSADA
	for v: Vizinho in vizinhos + moradores.values():
		v.acordar()
	for lado: String in ["left", "right", "bottom"]:
		_margem.add_theme_constant_override("margin_" + lado, 12)
		_mapa.add_theme_constant_override("margin_" + lado, 12)
	for m: MarginContainer in [_margem, _mapa]:
		m.add_theme_constant_override("margin_top", jogo.tela._margem.get_theme_constant("margin_top"))
	_mapa.hide()
	celular.hide()
	_toca_em = 2.0
	_mini.show()
	_ouro.text = jogo.progresso.ouro_na_tela()
	calar()
	show()
	_camada.show()


func terminar() -> void:
	calar()
	pescaria.terminar()
	cesta.terminar()
	banquinho.terminar()
	parquinho.terminar()
	bar.terminar()
	if piquenique != null:
		piquenique.terminar()
	jogo.jogador.montar_no_skate(false)
	jogo.jogador.pista = null
	Luz.esquecer_a_pista(jogo.jogador._no_chao)
	_colecao.hide()
	celular.hide()
	jogo.jogador.na_pista = false
	jogo.jogador.chao = 0.0
	jogo.controle.area_skate = Rect2()
	jogo.controle.area_guardar = Rect2()
	jogo.jogador.guardar(false, true)
	jogo.clima.limpar()
	caminhada.limpar()
	for v: Vizinho in vizinhos + moradores.values():
		v.dormir()
	jogo.jogador.pulando = false
	jogo.controle.area_esquiva = Rect2()
	jogo.mapa.partida.show()
	jogo.horda.definir_obstaculos(jogo.mapa.obstaculos)
	jogo.jogador.limite_sul = Mapa.MEIA_ARENA
	hide()
	_camada.hide()


func avancar(dt: float) -> void:
	bairro.avancar(dt)
	_aviso_falta -= dt
	_aviso.visible = _aviso_falta > 0.0 and (not ocupado() or banquinho.ativo() or parquinho.ativo() or bar.sentado()) and not parquinho.em_cena()
	banquinho.avancar(dt)
	parquinho.avancar(dt)
	bar.avancar(dt)
	_cuidar_do_olho(dt)
	var virou := jogo.clima.passear(dt)
	bairro.acender(jogo.clima.escuro)
	Luz.acender(bairro._postes, jogo.jogador.position, jogo.clima.escuro)
	if jogo.clima.parte() != _parte:
		_parte = jogo.clima.parte()
		_seguir_rotina(true)
		avisar(["Amanheceu!", "Caiu a tarde!", "Anoiteceu!\nA carpa colorida aparece no lago."][_parte], preload("res://icones/lua.svg") if _parte == Clima.Parte.NOITE else preload("res://icones/sol.svg"))
	elif virou:
		_virar_tempo()
	if jogo.controle.trocar_skate:
		jogo.controle.trocar_skate = false
		trocar_skate()
	if jogo.controle.guardar:
		jogo.controle.guardar = false
		guardar_estilingue()
	var no_skate := jogo.jogador.skate
	if no_skate.visible:
		no_skate.rolar(dt, jogo.jogador.embalo.length())
	_manobra_falta -= dt
	_manobra.visible = _manobra_falta > 0.0 and no_skate.visible and not ocupado()
	if _manobra.visible:
		_manobra.modulate.a = minf(1.0, _manobra_falta * 3.0)
		_manobra.position = jogo.camera.unproject_position(jogo.jogador.position + Vector3.UP * (3.4 + jogo.jogador.pista.y)) - _manobra.size * 0.5
	_soar_o_chao()
	pescaria.avancar(dt)
	cesta.avancar(dt)
	_nuvens.avancar(dt)
	var olha := (Cesta.ARO * Vector3(1, 0, 1) - jogo.jogador.position) * 0.5 if cesta.visible else Vector3.ZERO
	desvio = parquinho.desvio(dt) if parquinho.ativo() else desvio.lerp(olha, 1.0 - exp(-5.0 * dt))
	zoom = lerpf(zoom, parquinho.zoom() if parquinho.ativo() else ZOOM_DA_PESCA if pescaria.visible or banquinho.ativo() else 0.85 if bar.sentado() else 1.0, 1.0 - exp(-5.0 * dt))
	viatura.pode_parar = not ocupado() and not jogo.jogador.pulando
	_mover_figurantes(dt)
	piquenique.avancar(dt)
	_cuidar_das_pecas()
	_cuidar_dos_achados()
	if not jogo.jogador.pulando and not banquinho.ativo() and not parquinho.ativo() and not bar.sentado():
		bola.esbarrar(jogo.jogador, Jogador.RAIO, dt)
		quicada.esbarrar(jogo.jogador, Jogador.RAIO, dt)
	bola.esbarrar(figurantes[0], 0.35, dt)
	bola.avancar(dt, jogo.jogador.position)
	quicada.avancar(dt, jogo.jogador.position)
	var onde := jogo.jogador.position
	for i in vizinhos.size():
		vizinhos[i].avancar(dt, onde, tem_novidade(i))
	for i in moradores.size():
		moradores.values()[i].avancar(dt, onde, tem_novidade(MORADORES + i))
	caminhada.avancar(dt, _com_quem_fala())
	_escolher_com_quem_falar()
	if _perto < 0 and piquenique.perto_de() >= 0:
		_perto = TURMA + piquenique.perto_de()
	_lanche = ""
	for par: Array in [["pastel", BALCAO_DO_PASTEL, 2.2], ["picole", figurantes[2].position, 2.7]]:
		if onde.distance_to(par[1]) < par[2] and jogo.progresso.cidade[par[0]] == 0:
			_lanche = par[0]
	var na_porta := onde.distance_to(PORTA) < 2.2
	_no_lago = onde.distance_to(LAGO) < MARGEM and not jogo.jogador.pulando
	_na_quadra = onde.distance_to(Cesta.QUADRA) < 4.6 and not jogo.jogador.pulando
	_no_banco = not jogo.jogador.pulando and not jogo.jogador.na_pista and not banquinho.perto_de(jogo.jogador.plano()).is_empty()
	_mesa_perto = bar.mesa_perto(jogo.jogador.plano()) if not jogo.jogador.pulando and not jogo.jogador.na_pista else -1
	_brinquedo = parquinho.perto_de(jogo.jogador.plano()) if not jogo.jogador.pulando else -1
	# Cada botão muda de visível uma vez só: escondido e mostrado no mesmo quadro,
	# ele esquece o dedo que está em cima e o toque nunca vale.
	var ver_acao := not ocupado() and (_perto >= 0 or _lanche != "" or na_porta or _no_lago or _na_quadra or _brinquedo >= 0)
	if ver_acao:
		var texto := "Falar com %s" % _nome_de(_perto) if _perto >= 0 else "Comprar %s por %d" % [Piquenique.LANCHES[_lanche].um, Progresso.PRECO_LANCHE] if _lanche != "" else "Pescar" if _no_lago else "Arremessar" if _na_quadra else Parquinho.CONVITES[_brinquedo] if _brinquedo >= 0 else "Entrar no dispensário"
		_acao.text = texto if OS.has_feature("mobile") else texto + "  [E]"
	var sentado := banquinho.esperando() and not jogo.menu_som.visible
	var ver_assento := sentado or ((_no_banco or _mesa_perto >= 0) and not ocupado())
	_assento.text = ("Levantar" if sentado else "Sentar e fumar" if _no_banco else "Sentar à mesa") + ("" if OS.has_feature("mobile") else "  [F]")
	var ver_passar := sentado
	if sentado:
		ver_acao = true
		var no_pc := not OS.has_feature("mobile")
		_acao.text = "Fumar mais um" + ("  [E]" if no_pc else "")
		_passar.text = "Passar o tempo até " + Banquinho.ATE[(jogo.clima.parte() + 1) % 3] + ("  [T]" if no_pc else "")
	# Com um vizinho falando no banco, a fala dele ocupa o lugar dos botões.
	if banquinho.visita.falando():
		ver_acao = false
		ver_assento = false
		ver_passar = false
	if parquinho.ativo() and not jogo.menu_som.visible:
		var textos := parquinho.botoes()
		ver_acao = textos[0] != ""
		ver_assento = textos[1] != ""
		for par: Array in [[_acao, textos[0], "  [E]"], [_assento, textos[1], "  [F]"]]:
			par[0].text = par[1] + ("" if OS.has_feature("mobile") else par[2])
	if bar.sentado() and not jogo.menu_som.visible:
		var no_pc := not OS.has_feature("mobile")
		for par: Array in [[_acao, "Pedir um café por %d" % Progresso.PRECO_CAFE, "  [E]"], [_assento, "Levantar", "  [F]"], [_passar, "Pedir um pastel por %d" % Progresso.PRECO_LANCHE, "  [T]"]]:
			par[0].text = par[1] + (par[2] if no_pc else "")
		ver_acao = true
		ver_assento = true
		ver_passar = jogo.progresso.cidade.pastel == 0
	_acao.visible = ver_acao
	_assento.visible = ver_assento
	_passar.visible = ver_passar
	_cuidar_do_celular(dt)
	_mini.visible = not ocupado()
	_setas.visible = not _mapa.visible and not celular.visible and not pescaria.visible and not cesta.visible and not banquinho.ativo() and not parquinho.ativo() and not bar.sentado()
	_setas.queue_redraw()
	(_grande if _mapa.visible else _mini).queue_redraw()
	_esquiva.visible = not ocupado()
	_esquiva.position = get_viewport().get_visible_rect().size - Vector2(12 + BotaoEsquiva.LADO, 100 + BotaoEsquiva.LADO)
	_esquiva.parte = jogo.jogador.parte_da_recarga()
	_botao_skate.visible = _esquiva.visible
	_botao_skate.position = _esquiva.position - Vector2(0, BotaoEsquiva.LADO + 12)
	_botao_skate.parte = 1.0 if jogo.jogador.skate.visible else 0.0
	jogo.controle.area_skate = _botao_skate.get_global_rect() if _botao_skate.visible else Rect2()
	_botao_guardar.visible = _esquiva.visible
	_botao_guardar.position = _botao_skate.position - Vector2(0, BotaoEsquiva.LADO + 12)
	_botao_guardar.parte = 0.0 if jogo.jogador.guardou() else 1.0
	jogo.controle.area_guardar = _botao_guardar.get_global_rect() if _botao_guardar.visible else Rect2()
	jogo.controle.area_esquiva = _esquiva.get_global_rect() if _esquiva.visible else Rect2()


## No skate, o som do chão debaixo das rodas; a pé, um passo para cada piso.
## Na areia, os dois levantam poeira.
func _soar_o_chao() -> void:
	var j := jogo.jogador
	var andou := j.position.distance_to(_onde_estava)
	_onde_estava = j.position
	if j.pulando or (j.na_pista and j.pista.no_ar):
		return
	var chao := j.pista.chao() if j.na_pista else ""
	if chao == "":
		chao = Bairro.chao_em(j.position)
	if j.skate.visible:
		rolagem.rolar(chao, j.embalo.length())
	elif andou < 2.0 and j.pisou():
		jogo.sons.tocar("pisada_" + Bairro.passo_em(j.position))
	if chao != "areia" or andou > 2.0:
		return
	_pisou += andou
	if (j.skate.visible and _pisou > 0.45) or (not j.skate.visible and j.pisou()):
		_pisou = 0.0
		var tras := Vector3(sin(j.rotation.y), 0, cos(j.rotation.y)) * -0.25
		jogo.fagulhas.estourar(j.position + tras + Vector3.UP * 0.08, 6, Fagulhas.AREIA, 1.7, 0.13, 0.5, 7.0)


## O que bloqueia agora. Morador escondido deixa um retângulo vazio na lista, que
## não pode ir junto: viraria uma parede invisível no meio do bairro.
func _paredes() -> Array[Rect2]:
	var paredes := bairro.obstaculos.duplicate()
	for r in _obstaculos:
		if r.has_area():
			paredes.append(r)
	return paredes


## Leva a Dona Cida, os moradores e quem sai à noite para o lugar desta hora.
## Com `andando`, vão a pé até lá; sem, já começam no lugar.
func _seguir_rotina(andando := false) -> void:
	var antes := {}
	for v: Vizinho in vizinhos + moradores.values():
		antes[v] = v.position if v.visible else Moradores.FORA
	_da_rotina.clear()
	caminhada.limpar()
	var parte := jogo.clima.parte()
	var noite := parte == Clima.Parte.NOITE
	_xadrez.visible = noite or jogo.clima.temporal
	var saem := { Quem.ZE: "ze", Quem.CAIO: "caio", AMIGOS: "tonho", AMIGOS + 1: "lila" }
	for quem: int in saem:
		_por(vizinhos[quem], Moradores.NOITE[saem[quem]] if noite else _lugares[quem], quem)
	_por(vizinhos[Quem.CIDA], Moradores.PONTOS.cida[parte], Quem.CIDA)
	var i := _obstaculo_dos_moradores
	for chave: String in moradores:
		_por(moradores[chave], Moradores.PONTOS[chave][parte], i)
		i += 1
	bar.abrigar()
	if andando:
		for v: Vizinho in _da_rotina:
			# No temporal, quem vai para o bar segue o que o bar manda.
			if not (jogo.clima.temporal and bar.coberto(v)):
				caminhada.mandar(v, antes[v], v.position if v.visible else Moradores.FORA, _da_rotina[v])
	jogo.horda.definir_obstaculos(_paredes())


func _por(quem: Vizinho, onde: Vector3, obstaculo: int) -> void:
	_da_rotina[quem] = obstaculo
	quem.visible = onde != Moradores.FORA
	quem.position = onde
	_obstaculos[obstaculo] = Rect2(onde.x - 0.35, onde.z - 0.35, 0.7, 0.7) if quem.visible else Rect2()


## Altura do cenário em cada quadradinho do mapa, tirada das próprias malhas.
## São muitos vértices: a conta corre em outra linha de execução.
func _medir_alturas() -> void:
	for no: MeshInstance3D in bairro.find_children("*", "MeshInstance3D", true, false) + find_children("*", "MeshInstance3D", false, false):
		if no.mesh != null and no.mesh.get_surface_count() > 0:
			_malhas_medidas.append([no.global_transform, no.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]])
	_medindo = WorkerThreadPool.add_task(func() -> void:
		for par: Array in _malhas_medidas:
			var onde: Transform3D = par[0]
			for v: Vector3 in par[1]:
				var p := onde * v
				if p.y > 0.3:
					var casa := Vector2i(floori(p.x / CASA), floori(p.z / CASA))
					_alturas[casa] = maxf(_alturas.get(casa, 0.0), p.y))


func _esperar_medida() -> void:
	if _medindo >= 0:
		WorkerThreadPool.wait_for_task_completion(_medindo)
		_medindo = -1
		_malhas_medidas.clear()


func _exit_tree() -> void:
	_esperar_medida()


func _altura_de(r: Rect2) -> float:
	# Poste e mastro são finos: não vale voar até a ponta.
	if maxf(r.size.x, r.size.y) < 0.4:
		return PULO_BAIXO
	_esperar_medida()
	var alto := 0.0
	for x in range(floori(r.position.x / CASA), floori(r.end.x / CASA) + 1):
		for z in range(floori(r.position.y / CASA), floori(r.end.y / CASA) + 1):
			alto = maxf(alto, _alturas.get(Vector2i(x, z), 0.0))
	return clampf(alto + 0.2, PULO_BAIXO, PULO_ALTO)


## O dash que daria em alguma coisa vira pulo por cima dela, até o primeiro
## lugar do outro lado em que o Bud cabe. Sem lugar antes do fim do mapa, é um
## dash comum. Caminho livre também. Parado, o pulo é no lugar.
func saltar() -> void:
	var de := jogo.jogador.plano()
	var rumo := jogo.jogador._rumo_esquiva
	if rumo == Vector2.ZERO:
		return
	var folga := Jogador.RAIO - 0.02
	var paredes := _paredes()
	for f: Figurante in figurantes + turma:
		if f.raio > 0.0:
			paredes.append(Rect2(f.centro().x, f.centro().z, 0, 0).grow(f.raio))
	var altura := 0.0
	var d := 0.1
	while d < PULO_MAXIMO:
		var p := de + rumo * d
		if absf(p.x) > Mapa.MEIA_ARENA or p.y < -Mapa.MEIA_ARENA or p.y > Bairro.FIM:
			return
		var livre := true
		for r in paredes:
			if r.grow(folga).has_point(p):
				livre = false
				altura = maxf(altura, _altura_de(r))
		if livre and d >= ALCANCE:
			if altura > 0.0:
				jogo.jogador.pular(d, altura)
			return
		d += 0.1


## Com vários ao alcance, fala com o mais perto, contando a favor quem está na
## frente do Bud. O nome do escolhido fica verde.
func _escolher_com_quem_falar() -> void:
	var onde := jogo.jogador.position
	var frente := Vector3(sin(jogo.jogador.rotation.y), 0, cos(jogo.jogador.rotation.y))
	var gente := {}
	for i in vizinhos.size():
		gente[i] = vizinhos[i]
	for i in moradores.size():
		gente[MORADORES + i] = moradores.values()[i]
	_perto = -1
	var melhor := INF
	for quem: int in gente:
		var v: Vizinho = gente[quem]
		var ate := v.position - onde
		if not v.visible or ate.length() >= Vizinho.ALCANCE:
			continue
		var nota := ate.length() - PESO_DA_FRENTE * frente.dot(ate.normalized())
		if nota < melhor:
			melhor = nota
			_perto = quem
	if _perto >= 0 and not ocupado():
		gente[_perto]._placa.modulate = COR_DO_ESCOLHIDO


## Quem está no caminho deles é empurrado de leve, sem entrar em parede.
func _mover_figurantes(dt: float) -> void:
	for f: Figurante in figurantes + turma:
		f.avancar(dt, jogo.jogador.position)
		var entre := jogo.jogador.position - f.centro()
		var falta := f.raio + Jogador.RAIO - entre.length()
		if not jogo.jogador.pulando and not jogo.jogador.na_pista and not banquinho.ativo() and not parquinho.ativo() and not bar.sentado() and falta > 0.0 and entre.length() > 0.01:
			var onde := jogo.jogador.position + entre.normalized() * falta
			var livre := jogo.horda.afastar(Vector2(onde.x, onde.z), Jogador.RAIO)
			jogo.jogador.position = Vector3(clampf(livre.x, -Mapa.MEIA_ARENA, Mapa.MEIA_ARENA), 0, clampf(livre.y, -Mapa.MEIA_ARENA, Bairro.FIM))


func _unhandled_key_input(evento: InputEvent) -> void:
	if visible and evento.pressed and not evento.echo:
		if evento.physical_keycode == KEY_E and _acao.visible:
			agir()
		elif evento.physical_keycode == KEY_F and _assento.visible:
			usar_banco()
		elif evento.physical_keycode == KEY_T and _passar.visible:
			passar_ou_pedir()
		elif evento.physical_keycode == KEY_M:
			abrir_mapa(not _mapa.visible)
		elif evento.physical_keycode == KEY_Q:
			trocar_skate()
		elif evento.physical_keycode == KEY_R:
			guardar_estilingue()
		elif evento.physical_keycode == KEY_G:
			trocar_oculos()
		elif evento.physical_keycode == KEY_C:
			if celular.visible:
				celular.fechar()
			else:
				abrir_celular()
		elif evento.physical_keycode == KEY_ESCAPE and ocupado():
			largar()


func _com_quem_fala() -> Vizinho:
	if falando >= MORADORES:
		return moradores.values()[falando - MORADORES]
	return vizinhos[falando] if falando >= 0 and falando < TURMA else null


## A posição em `Amigos.GENTE` de quem fala, ou -1 se não tem missões.
func amigo_de(quem: int) -> int:
	if quem >= MORADORES:
		var chave: String = moradores.keys()[quem - MORADORES]
		return Amigos.GENTE.find_custom(func(g: Dictionary) -> bool: return g.chave == chave)
	return quem - AMIGOS if quem >= AMIGOS and quem < TURMA else -1


## O contrário: com quem falar para tratar com este amigo.
func quem_e(amigo: int) -> int:
	return MORADORES + moradores.keys().find(Amigos.GENTE[amigo].chave) if Amigos.GENTE[amigo].has("morador") else AMIGOS + amigo


func _nome_de(quem: int) -> String:
	if quem >= MORADORES:
		return moradores.values()[quem - MORADORES].nome
	return vizinhos[quem].nome if quem < TURMA else Piquenique.NOMES[quem - TURMA]


func _comprar_lanche() -> void:
	if jogo.progresso.comprar_lanche(_lanche):
		jogo.sons.tocar("caixa")
		mostrar_ouro()
		avisar("Você comprou %s!\nTem gente com fome no piquenique." % Piquenique.LANCHES[_lanche].um, Piquenique.LANCHES[_lanche].icone, 4.0)
	else:
		jogo.sons.tocar("desistiu")
		avisar("Falta ouro para o lanche.", preload("res://icones/ouro.svg"), 3.0)


func agir() -> void:
	if banquinho.ativo():
		banquinho.fumar()
	elif parquinho.ativo():
		parquinho.agir()
	elif bar.sentado():
		bar.pedir_cafe()
	elif _perto >= 0:
		falar(_perto)
	elif _lanche != "":
		_comprar_lanche()
	elif _no_lago:
		jogo.controle.soltar()
		jogo.jogador.montar_no_skate(false)
		jogo.sons.tocar("toque")
		pescaria.comecar()
	elif _na_quadra:
		jogo.controle.soltar()
		jogo.jogador.montar_no_skate(false)
		jogo.sons.tocar("toque")
		cesta.comecar()
	elif _brinquedo >= 0:
		parquinho.brincar(_brinquedo)
	else:
		entrar_na_loja()


func usar_banco() -> void:
	if parquinho.ativo():
		parquinho.outro()
	elif banquinho.ativo():
		banquinho.levantar()
	elif bar.sentado():
		bar.levantar()
	elif _no_banco:
		banquinho.sentar()
	else:
		bar.sentar(_mesa_perto)


## O terceiro botão: passa o tempo no banco, pede o pastel na mesa do bar.
func passar_ou_pedir() -> void:
	if bar.sentado():
		bar.pedir_pastel()
	else:
		banquinho.passar_o_tempo()


func entrar_na_loja() -> void:
	jogo.sons.tocar("porta")
	jogo.voltar_do_passeio()


func falar(quem: int) -> void:
	falando = quem
	_na_vez = {}
	var p := jogo.progresso
	# Recado de alguém para esta pessoa: a resposta vem antes do assunto dela.
	for i in Amigos.GENTE.size():
		var m := p.missao(i)
		if m.get("tipo") == "recado" and m.alvo == quem and not p.missao_pronta(i):
			_na_vez = { "fala": m.resposta, "titulo": "Recado de %s" % Amigos.GENTE[i].nome }
	p.anotar("recado", quem)
	if amigo_de(quem) >= 0:
		var s := p.ouvir_segredo(amigo_de(quem), _em_volta())
		if not s.is_empty():
			_na_vez = { "fala": s.fala, "titulo": "Segredo", "premio": Amigos.pagamento(s.premio) }
			mostrar_ouro()
			jogo.sons.tocar("achou")
	_acao.hide()
	jogo.controle.soltar()
	jogo.sons.tocar("toque")
	_mostrar()


func calar() -> void:
	falando = -1
	_painel.hide()


func tem_novidade(quem: int) -> bool:
	var p := jogo.progresso
	if quem >= AMIGOS:
		return amigo_de(quem) >= 0 and p.novidade_do_amigo(amigo_de(quem))
	match quem:
		Quem.CIDA:
			return p.pode_atender()
		Quem.ZE:
			return p.pode_trocar() or p.pode_trocar_peixe()
		Quem.RALADO:
			return p.pode_ganhar_oculos() or Skate.PECAS.any(p.pode_comprar_peca)
	return p.cidade.duelo in ["", "ganhou"]


## Cada conversa: fala, o que se dá e o que se recebe, e o botão do negócio.
func _assunto(quem: int) -> Dictionary:
	if quem >= MORADORES and amigo_de(quem) < 0:
		var chave: String = moradores.keys()[quem - MORADORES]
		return { "fala": Moradores.GENTE.filter(func(g: Dictionary) -> bool: return g.chave == chave)[0].fala }
	if quem >= TURMA and quem < MORADORES:
		return piquenique.assunto(quem - TURMA)
	var p := jogo.progresso
	if quem >= AMIGOS:
		return Amigos.assunto(amigo_de(quem), p)
	match quem:
		Quem.CIDA:
			var pedido: Dictionary = p.cidade.pedido
			if pedido.feito:
				return { "fala": "Obrigada, meu bem! As meninas do bingo vão adorar.\nJogue uma partida que eu volto com outro pedido.", "itens": _itens_da_cida() }
			var ola := "Oi, meu bem! Me falaram que aqui é de confiança." if p.cidade.atendidos == 0 else "Olha quem é! Já virei freguesa: pago %d%% a mais." % roundi(p.agrado() * 100.0)
			return { "fala": "%s\nVocê me arruma %d de %s?" % [ola, pedido.quantas, Progresso.FLORES[pedido.flor].nome],
				"da": [Loja.FLORES[pedido.flor], pedido.quantas], "ganha": [preload("res://icones/ouro.svg"), p.paga_do_pedido()],
				"tem": p.estoque[pedido.flor], "botao": "Vender", "pode": p.pode_atender(), "acao": p.atender, "som": "caixa", "itens": _itens_da_cida() }
		Quem.ZE:
			var troca: Dictionary = p.cidade.troca
			if troca.feita:
				return { "fala": "Negócio fechado, parceiro!\nDepois da próxima partida eu trago mais flor.", "itens": _itens_do_ze() }
			var ola := "Opa! Zé Bota. Meu bigode não mente: planta boa se troca." if p.cidade.trocas == 0 else "Ô, parceiro! Separei as mais bonitas para você."
			if p.cidade.trocas >= Progresso.TROCAS_DE_PARCEIRO:
				ola = "Para parceiro velho eu boto uma flor a mais."
			return { "fala": ola + "\nAs minhas são todas de 2 estrelas.", "itens": _itens_do_ze(),
				"da": [Loja.FLORES[troca.quer], Progresso.FLORES_DA_TROCA], "ganha": [Loja.FLORES[troca.da], p.flores_do_ze()],
				"tem": p.estoque[troca.quer], "botao": "Trocar", "pode": p.pode_trocar(), "acao": p.trocar, "som": "entregue" }
		Quem.RALADO:
			var pecas := p.parceria()
			var fala := "E aí... esse skate aí tá vivo ainda? Hehe.\nDá uma olhada nas peças, sem pressa."
			if pecas >= Skate.PARCERIA[3]:
				fala = "Meu parceiro! Abri a gaveta das boas para você.\nSó não conta para a minha mãe."
			elif pecas >= Skate.PARCERIA[1]:
				fala = "Opa, olha quem veio! Já tá andando bonito.\nChegou peça nova, eu acho. Tá por aí."
			return { "fala": fala, "itens": _itens_do_ralado() }
	var minutos := Tela._tempo(p.alvo_do_duelo())
	match p.cidade.duelo:
		"valendo":
			return { "fala": "Ainda está aqui? Eu disse %s na rua.\nVai lá, eu espero sentado. Na minha poltrona importada." % minutos }
		"ganhou":
			return { "fala": "Impossível. Você aguentou %s?!\nToma. E não conta para os meus investidores." % minutos,
				"ganha": [preload("res://icones/ouro.svg"), p.premio_do_duelo()], "botao": "Receber", "pode": true, "acao": p.receber_duelo, "som": "caixa" }
	var fala := "Ah, o dispensário... rústico. O meu tem lista de espera."
	if p.cidade.duelo == "perdeu":
		fala = "Já voltou? Que pena. Nem deu tempo do meu café esfriar."
	elif p.cidade.vencidos > 0:
		fala = "Sorte de principiante! %d vez%s é coincidência." % [p.cidade.vencidos, "" if p.cidade.vencidos == 1 else "es"]
	return { "fala": fala + "\nDuvido você aguentar %s na próxima partida." % minutos,
		"ganha": [preload("res://icones/ouro.svg"), p.premio_do_duelo()], "botao": "Aceitar", "pode": true, "acao": p.aceitar_duelo, "som": "pedido" }


func _itens_do_ralado() -> Array:
	var p := jogo.progresso
	var itens := []
	for peca in Skate.PECAS:
		var n: int = p.cidade.skate[peca]
		var falta := p.falta_parceria(peca)
		var texto: String = Skate.EFEITOS[peca] if falta == 0 else "Ele libera com mais %d peça%s" % [falta, "" if falta == 1 else "s"]
		itens.append({ "icone": [preload("res://icones/shape.svg"), preload("res://icones/eixos.svg"), preload("res://icones/rodas.svg")][Skate.PECAS.find(peca)],
			"titulo": Skate.NOMES[peca][mini(n + 1, Skate.MAXIMO)], "texto": texto, "preco": Skate.PRECOS[n] if n < Skate.MAXIMO else 0,
			"botao": "No máximo" if n >= Skate.MAXIMO else "Fechado" if falta > 0 else "", "pode": p.pode_comprar_peca(peca), "acao": p.comprar_peca.bind(peca) })
	var todas: bool = p.cidade.pinturas >= Skate.PINTURAS.size()
	itens.append({ "icone": preload("res://icones/pintura.svg"), "titulo": "Outra pintura" if todas else "Pintura nova", "texto": "Só muda a cor do shape",
		"preco": Skate.PRECO_PINTURA, "botao": "Trocar" if todas else "", "pode": p.cidade.skate.shape > 0 and (todas or p.ouro >= Skate.PRECO_PINTURA), "acao": p.pintar_skate })
	if p.cidade.skate.shape == 0:
		itens[-1].texto = "Essa tábua rachada não segura tinta"
	if p.cidade.flagrado or p.cidade.oculos > 0:
		itens.append(_item_dos_oculos())
	return itens


## Só entra na lista depois da primeira blitz de olho vermelho. Os primeiros se ganham; os outros estilos se compram e só mudam a aparência.
func _item_dos_oculos() -> Dictionary:
	var p := jogo.progresso
	var icone := preload("res://icones/oculos.svg")
	if p.cidade.oculos == 0:
		return { "icone": icone, "titulo": Oculos.ESTILOS[0].nome, "texto": "Toma, esconde esse olho aí",
			"preco": 0, "botao": "Pegar", "pode": p.pode_ganhar_oculos(), "acao": p.ganhar_oculos, "som": "achou" }
	var todos: bool = p.cidade.oculos >= Oculos.ESTILOS.size()
	var proximo: int = (p.cidade.estilo + 1) % Oculos.ESTILOS.size() if todos else p.cidade.oculos
	return { "icone": icone, "titulo": Oculos.ESTILOS[proximo].nome, "texto": "Só muda o visual. Para pôr ou tirar, " + ("toque nele no alto" if OS.has_feature("mobile") else "tecla G"),
		"preco": 0 if todos else Oculos.PRECO_ESTILO, "botao": "Trocar" if todos else "", "pode": todos or p.ouro >= Oculos.PRECO_ESTILO, "acao": p.trocar_oculos,
		"ganhou": { "verbo": "Agora é" if todos else "Você comprou", "icone": icone, "texto": Oculos.ESTILOS[proximo].nome } }


func _itens_da_cida() -> Array:
	var p := jogo.progresso
	if not p.falta_peca(Predio.VALVULA):
		return []
	var falta: int = Predio.PEDIDOS_DA_VALVULA - p.cidade.atendidos
	return [{ "icone": preload("res://icones/antena.svg"), "titulo": Predio.PECAS[Predio.VALVULA].nome, "texto": "Era do rádio do meu finado. Leva, meu bem!" if falta <= 0 else "Só dou para freguês antigo: falta atender %d" % falta,
		"preco": 0, "botao": "Pegar" if falta <= 0 else "Ainda não", "pode": falta <= 0, "acao": p.ganhar_valvula, "som": "achou" }]


func _itens_do_ze() -> Array:
	var p := jogo.progresso
	var vara: int = p.cidade.vara
	var ultima := vara >= Pescaria.PRECO_VARA.size()
	var itens := [{ "icone": preload("res://icones/vara.svg"), "titulo": Pescaria.VARAS[mini(vara + 1, 4)], "texto": "Aguenta peixe mais forte",
		"preco": 0 if ultima else Pescaria.PRECO_VARA[vara], "botao": "No máximo" if ultima else "", "pode": not ultima and p.ouro >= Pescaria.PRECO_VARA[mini(vara, 3)], "acao": p.comprar_vara }]
	for i in [1, 2]:
		itens.append({ "icone": Pescaria.ICONES_ISCA[i], "titulo": "%s x%d" % [Pescaria.ISCAS[i], Pescaria.ISCAS_POR_COMPRA], "texto": "%s (tem %d)" % [["", "Traz peixe maior", "Chama os raros"][i], p.cidade.iscas[i]],
			"preco": Pescaria.PRECO_ISCA[i], "botao": "", "pode": p.ouro >= Pescaria.PRECO_ISCA[i], "acao": p.comprar_iscas.bind(i) })
	var peca := p.peca_do_ze()
	var da: String = "%d de ouro" % Progresso.OURO_DO_RARO if peca == "" else Skate.NOMES[peca][p.cidade.skate[peca] + 1]
	itens.append({ "icone": preload("res://icones/peixe_raro.svg"), "titulo": da, "texto": "Por 1 peixe raro (tem %d)" % p.cidade.raros if peca == "" or not p.cidade.peca_trocada else "Outra só depois de uma partida",
		"preco": 0, "botao": "Dar peixe", "pode": p.pode_trocar_peixe(), "acao": p.trocar_peixe, "som": "entregue",
		"ganhou": { "verbo": "Você ganhou", "icone": preload("res://icones/ouro.svg") if peca == "" else [preload("res://icones/shape.svg"), preload("res://icones/eixos.svg"), preload("res://icones/rodas.svg")][Skate.PECAS.find(peca)], "texto": da } })
	if p.falta_peca(Predio.CABO):
		itens.push_front({ "icone": preload("res://icones/antena.svg"), "titulo": Predio.PECAS[Predio.CABO].nome, "texto": "Serve certinho na sua antena velha",
			"preco": Predio.PRECO_DO_CABO, "botao": "", "pode": p.ouro >= Predio.PRECO_DO_CABO, "acao": p.comprar_cabo })
	return itens


func _mostrar_itens(itens: Array) -> void:
	var grade := GridContainer.new()
	grade.columns = 2 if itens.size() > 1 and get_viewport().get_visible_rect().size.x > 1000.0 else 1
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 6)
	_conversa.add_child(grade)
	for i: Dictionary in itens:
		var b := Loja._botao(i.botao if i.botao != "" else str(i.preco), _fechar_negocio.bind({ "acao": i.acao, "som": i.get("som", "caixa"),
			"ganhou": i.get("ganhou", { "verbo": "Você comprou" if i.preco > 0 else "Você ganhou", "icone": i.icone, "texto": i.titulo }) }))
		if i.botao == "":
			Loja._por_moeda(b)
		b.disabled = not i.pode
		if i.pode:
			for estado: String in ["normal", "hover"]:
				b.add_theme_stylebox_override(estado, Tela.caixa(Color("3f9e3b") if estado == "normal" else Color("4fb84a"), Tela.VERDE, 2, 12))
		var linha := jogo.tela.loja._linha(i.icone, i.titulo, i.texto, [b])
		linha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 118
		grade.add_child(linha)


## O que acabou de entrar no bolso, em destaque, até a conversa mudar.
func _mostrar_o_ganho() -> void:
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("4a3a12"), Tela.OURO, 2, 14, 8))
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 12)
	quadro.add_child(linha)
	linha.add_child(Loja._rotulo(_ganho.verbo, 19, Color.WHITE))
	var icone := Tela._imagem(_ganho.icone, 54)
	linha.add_child(icone)
	linha.add_child(Loja._rotulo(_ganho.texto, 24, Tela.OURO))
	_conversa.add_child(quadro)
	icone.pivot_offset = Vector2(27, 27)
	icone.scale = Vector2.ONE * 0.2
	icone.create_tween().tween_property(icone, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_ganho = {}


## O pedido da missão numa caixa, com o prêmio.
func _mostrar_missao(missao: Array) -> void:
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("2d2148"), Color("7a5cb5"), 2, 14, 9))
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	quadro.add_child(coluna)
	coluna.add_child(Loja._rotulo("Missão: " + missao[0], 20, Tela.OURO))
	var resumo := Loja._rotulo(missao[1], 18, Color.WHITE)
	resumo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(resumo)
	coluna.add_child(_linha_do_premio(missao[2]))
	_conversa.add_child(quadro)


func _linha_do_premio(pares: Array) -> Control:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.add_child(Loja._rotulo("Prêmio", 17, Color("cdbff0")))
	for par: Array in pares:
		linha.add_child(Tela._imagem(par[0], 32))
		linha.add_child(Loja._rotulo(par[1], 20, Tela.OURO))
	return linha


## Um botão por assunto: verde o que ainda não se ouviu, roxo claro o segredo.
func _mostrar_papos(papos: Array) -> void:
	var fila := HFlowContainer.new()
	fila.add_theme_constant_override("h_separation", 8)
	fila.add_theme_constant_override("v_separation", 8)
	for papo: Dictionary in papos:
		var b := Loja._botao(papo.titulo, func() -> void:
			jogo.progresso.ler_papo(amigo_de(falando), papo.i)
			jogo.sons.tocar("toque")
			_na_vez = { "fala": papo.fala, "titulo": papo.titulo }
			_mostrar())
		b.custom_minimum_size.y = 46
		if papo.novo or papo.get("segredo", false):
			for estado: String in ["normal", "hover"]:
				b.add_theme_stylebox_override(estado, Tela.caixa(Color("2f5a3a") if papo.novo else Color("5b3f9a"), Tela.VERDE if papo.novo else Color("c9a6ff"), 2, 12, 8))
		fila.add_child(b)
	_conversa.add_child(fila)


func _mostrar() -> void:
	var a := _assunto(falando)
	# Enquanto a fala é outra, o negócio espera; os assuntos continuam à mão.
	if not _na_vez.is_empty():
		a = { "fala": _na_vez.fala, "titulo": _na_vez.titulo, "premio": _na_vez.get("premio", []), "papos": a.get("papos", []), "amizade": a.get("amizade", []), "volta": true }
	_painel.custom_minimum_size.x = minf(1040.0 if a.get("itens", []).size() > 1 else 560.0, get_viewport().get_visible_rect().size.x - 24.0)
	Tela._esvaziar(_conversa)
	var alto := HBoxContainer.new()
	alto.add_child(Tela._imagem(vizinhos[falando].icone if falando < TURMA else Amigos.GENTE[amigo_de(falando)].icone if amigo_de(falando) >= 0 else preload("res://icones/coracao.svg") if falando >= MORADORES else preload("res://icones/baseado.svg"), 40))
	var nome := Loja._rotulo(_nome_de(falando), 27, Tela.OURO)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alto.add_child(nome)
	if not a.get("amizade", []).is_empty():
		for i: int in a.amizade[1]:
			var c := Tela._imagem(preload("res://icones/coracao.svg"), 28)
			if i >= a.amizade[0]:
				c.modulate = Color(0.28, 0.22, 0.42)
			alto.add_child(c)
	_conversa.add_child(alto)
	if a.has("titulo"):
		_conversa.add_child(Loja._rotulo(a.titulo, 18, Color("c9a6ff")))
	if not _ganho.is_empty():
		_mostrar_o_ganho()
	var fala := Loja._rotulo(a.fala, 21, Color.WHITE)
	fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_conversa.add_child(fala)
	if not a.get("premio", []).is_empty():
		_conversa.add_child(_linha_do_premio(a.premio))
	if a.has("missao"):
		_mostrar_missao(a.missao)
	if not a.get("papos", []).is_empty():
		_mostrar_papos(a.papos)
	if a.has("ganha"):
		var conta := HBoxContainer.new()
		conta.alignment = BoxContainer.ALIGNMENT_CENTER
		conta.add_theme_constant_override("separation", 10)
		if a.has("da"):
			conta.add_child(Loja._rotulo("Você dá", 17, Color("cdbff0")))
			conta.add_child(Tela._imagem(a.da[0], 44))
			conta.add_child(Loja._rotulo("%d (tem %d)" % [a.da[1], a.tem], 21, Color.WHITE if a.pode else Tela.PERIGO))
		conta.add_child(Loja._rotulo("Você ganha" if a.has("da") else "Prêmio", 17, Color("cdbff0")))
		conta.add_child(Tela._imagem(a.ganha[0], 44))
		conta.add_child(Loja._rotulo(str(a.ganha[1]), 24, Tela.OURO))
		_conversa.add_child(conta)
	if not a.get("itens", []).is_empty():
		_mostrar_itens(a.itens)
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 10)
	_conversa.add_child(botoes)
	var tchau := Loja._botao("Até mais", calar)
	botoes.add_child(tchau)
	if a.has("volta"):
		var segue := Loja._botao("Continuar", func() -> void:
			_na_vez = {}
			jogo.sons.tocar("toque")
			_mostrar())
		_verde(segue)
		botoes.add_child(segue)
	if a.has("acao"):
		var b := Loja._botao(a.botao if a.pode else a.get("falta", "Falta flor"), _fechar_negocio.bind(a))
		b.disabled = not a.pode
		_verde(b)
		botoes.add_child(b)
	for b: Button in botoes.get_children():
		b.custom_minimum_size.y = 64
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_painel.show()


func _fechar_negocio(a: Dictionary) -> void:
	if not a.acao.call():
		return
	if a.has("ganhou"):
		_ganho = a.ganhou
	elif a.has("ganha") and a.has("da"):
		_ganho = { "verbo": "Você ganhou", "icone": a.ganha[0], "texto": str(a.ganha[1]) }
	jogo.sons.tocar(a.som)
	_ouro.text = jogo.progresso.ouro_na_tela()
	_montar_skate()
	if _com_quem_fala() != null:
		_com_quem_fala().comemorar()
	jogo.festejar(18)
	_mostrar()


## Na beira da tela, para que lado fica o vizinho mais perto que tem alguma coisa
## para o Bud. Um só: o resto está no mapa.
class Setas:
	extends Control

	const ENTRE := 64.0

	var passeio: Passeio
	var _postas: Array[Vector2] = []

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if passeio.falando >= 0:
			return
		_postas.clear()
		var quem := -1
		var perto := INF
		for i in passeio.vizinhos.size():
			var longe := passeio.vizinhos[i].position.distance_to(passeio.jogo.jogador.position)
			if passeio.vizinhos[i].visible and longe < perto and passeio.tem_novidade(i):
				quem = i
				perto = longe
		for i in passeio.moradores.size():
			var v: Vizinho = passeio.moradores.values()[i]
			var longe := v.position.distance_to(passeio.jogo.jogador.position)
			if v.visible and longe < perto and passeio.tem_novidade(Passeio.MORADORES + i):
				quem = Passeio.MORADORES + i
				perto = longe
		if quem >= Passeio.MORADORES:
			_apontar(passeio.moradores.values()[quem - Passeio.MORADORES].position, Amigos.GENTE[passeio.amigo_de(quem)].icone)
		elif quem >= 0:
			_apontar(passeio.vizinhos[quem].position, passeio.vizinhos[quem].icone)

	func _apontar(alvo: Vector3, icone: Texture2D) -> void:
		var camera := passeio.jogo.camera
		var livre := Rect2(44, 120, size.x - 88, size.y - 270)
		var de := camera.unproject_position(passeio.jogo.jogador.position)
		var rumo := alvo - passeio.jogo.jogador.position
		var visivel := Rect2(Vector2.ZERO, size).grow(-20)
		if rumo.length() < 1.0 or not camera.is_position_behind(alvo) and visivel.has_point(camera.unproject_position(alvo)):
			return
		var sentido := (camera.unproject_position(passeio.jogo.jogador.position + rumo.normalized() * 2.0) - de).normalized()
		var ate := INF
		for eixo in 2:
			if absf(sentido[eixo]) > 0.001:
				ate = minf(ate, ((livre.end[eixo] if sentido[eixo] > 0.0 else livre.position[eixo]) - de[eixo]) / sentido[eixo])
		var p := de + sentido * maxf(ate, 0.0)
		# Dois destinos para o mesmo lado: a seta seguinte anda pela beira, rumo ao meio.
		var beira := Vector2.DOWN if minf(absf(p.x - livre.position.x), absf(p.x - livre.end.x)) < 1.0 else Vector2.RIGHT
		if (livre.get_center() - p).dot(beira) < 0.0:
			beira = -beira
		# Nem em cima de outra seta, do minimapa ou dos botões.
		var mini := passeio._mini.get_global_rect().grow(40)
		var botoes := passeio._esquiva.get_global_rect().merge(passeio._botao_guardar.get_global_rect()).grow(50)
		while mini.has_point(p) or botoes.has_point(p) or _postas.any(func(q: Vector2) -> bool: return q.distance_to(p) < ENTRE - 1.0):
			p += beira * 8.0
		_postas.append(p)
		var lado := sentido.orthogonal()
		for camada: Array in [[Tela.ESCURO, 5.0], [Tela.OURO, 0.0]]:
			var f: float = camada[1]
			draw_colored_polygon(PackedVector2Array([p + sentido * (44 + f * 1.6), p + sentido * (22 - f) + lado * (17 + f * 1.3), p + sentido * (22 - f) - lado * (17 + f * 1.3)]), camada[0])
			draw_circle(p, 27 + f, camada[0], true, -1, true)
		draw_circle(p, 22, Color("3a2c55"), true, -1, true)
		draw_texture_rect(icone, Rect2(p - Vector2(17, 17), Vector2(34, 34)), false)
