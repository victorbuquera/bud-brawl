class_name Passeio
extends Node3D
## A cidade sem horda: andar, conversar com os vizinhos e entrar na loja.

enum Quem { CIDA, ZE, CAIO }

const PORTA := Vector3(Mapa.FACHADA * Mapa.QUADRA, 0, -34.6)
const CHEGADA := Vector3(Mapa.FACHADA * Mapa.QUADRA, 0, -31.5)
const PASSADA := 1.35
const LUGARES: Array[Vector3] = [Vector3(7.4, 0, -26.6), Vector3(-10, 0, -9.2), Vector3(10, 0, 11.0)]
const OLHOS := "2b1d1a"

var jogo: Principal
var vizinhos: Array[Vizinho] = []
## Com quem se está falando, ou -1.
var falando := -1
var _perto := -1
var _obstaculos: Array[Rect2] = []
var _camada := CanvasLayer.new()
var _margem := MarginContainer.new()
var _setas := Setas.new()
var _ouro := Label.new()
var _acao: Button
var _painel := PanelContainer.new()
var _conversa := VBoxContainer.new()


func _ready() -> void:
	vizinhos.assign([
		Vizinho.new("Dona Cida", preload("res://icones/pacote.svg"), preload("res://modelos/personagem/freguesa.gltf"),
			{ "Skin": "c98660", "Pants": "7a5cb5", "Shirt": "ffb3c7", "Detail": "e8505b", "Belt": "5b3a29", "Face": OLHOS, "Hair": "e4e0ea" }),
		Vizinho.new("Zé Bota", preload("res://icones/sementes.svg"), preload("res://modelos/personagem/cauboi.gltf"),
			{ "Skin": "e0a27a", "Jacket": "8a5530", "Top": "f0d9a8", "Scarf": "e8505b", "HatBrown": "7a4a2a", "HatLightBrown": "c98a4a", "Pants": "3d5f9a", "Face": OLHOS, "Hair": "b8642e" }),
		Vizinho.new("Caio Gourmet", preload("res://icones/chefe.svg"), preload("res://modelos/personagem/engravatado.gltf"),
			{ "Skin": "f0bf9a", "Black": "4a3f78", "Belt": "ffd23f", "Shirt": "fff4ec", "Details": "ffd23f", "Face": OLHOS, "Hair": "2f2340" }),
	])
	for i in vizinhos.size():
		vizinhos[i].position = LUGARES[i]
		add_child(vizinhos[i])
		_obstaculos.append(Rect2(LUGARES[i].x - 0.35, LUGARES[i].z - 0.35, 0.7, 0.7))
	var m := Malha.new()
	_barraca(m, LUGARES[Quem.ZE], Color("b87440"), Color("e8505b"), Color("f7f3ee"), "TROCA-TROCA DO ZÉ")
	_barraca(m, LUGARES[Quem.CAIO], Color("4a3f78"), Color("2f2340"), Color("ffd23f"), "ERVA GOURMET S.A.")
	var barracas := MeshInstance3D.new()
	barracas.mesh = m.pronta()
	barracas.material_override = Malha.material()
	barracas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(barracas)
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
	var vao := Tela._solta(Control.new())
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(vao)
	var voltar := Loja._botao("Voltar para a loja", entrar_na_loja)
	voltar.custom_minimum_size = Vector2(190, 48)
	topo.add_child(voltar)
	var meio := Tela._solta(Control.new())
	meio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(meio)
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


static func _verde(b: Button) -> void:
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_stylebox_override("normal", Tela.caixa(Color("3f9e3b"), Tela.VERDE, 3, 18))
	b.add_theme_stylebox_override("hover", Tela.caixa(Color("4fb84a"), Tela.VERDE, 3, 18))


func comecar() -> void:
	jogo.progresso.visitar()
	jogo.horda.definir_obstaculos(jogo.mapa.obstaculos + _obstaculos)
	jogo.jogador.position = CHEGADA
	jogo.jogador.rotation.y = 0.0
	jogo.jogador.pressa = PASSADA
	for v in vizinhos:
		v.acordar()
	for lado: String in ["left", "right", "bottom"]:
		_margem.add_theme_constant_override("margin_" + lado, 12)
	_margem.add_theme_constant_override("margin_top", jogo.tela._margem.get_theme_constant("margin_top"))
	_ouro.text = str(jogo.progresso.ouro)
	calar()
	show()
	_camada.show()


func terminar() -> void:
	calar()
	for v in vizinhos:
		v.dormir()
	jogo.horda.definir_obstaculos(jogo.mapa.obstaculos)
	hide()
	_camada.hide()


func avancar(dt: float) -> void:
	var onde := jogo.jogador.position
	_perto = -1
	for i in vizinhos.size():
		vizinhos[i].avancar(dt, onde, tem_novidade(i))
		if onde.distance_to(vizinhos[i].position) < Vizinho.ALCANCE:
			_perto = i
	var na_porta := onde.distance_to(PORTA) < 2.2
	_acao.visible = falando < 0 and (_perto >= 0 or na_porta)
	if _acao.visible:
		var texto := "Falar com %s" % vizinhos[_perto].nome if _perto >= 0 else "Entrar no dispensário"
		_acao.text = texto if OS.has_feature("mobile") else texto + "  [E]"
	_setas.queue_redraw()


func _unhandled_key_input(evento: InputEvent) -> void:
	if visible and evento.pressed and not evento.echo:
		if evento.physical_keycode == KEY_E and _acao.visible:
			agir()
		elif evento.physical_keycode == KEY_ESCAPE and falando >= 0:
			calar()


func agir() -> void:
	if _perto >= 0:
		falar(_perto)
	else:
		entrar_na_loja()


func entrar_na_loja() -> void:
	jogo.sons.tocar("porta")
	jogo.voltar_do_passeio()


func falar(quem: int) -> void:
	falando = quem
	_acao.hide()
	jogo.controle.soltar()
	jogo.sons.tocar("toque")
	_mostrar()


func calar() -> void:
	falando = -1
	_painel.hide()


func tem_novidade(quem: int) -> bool:
	var p := jogo.progresso
	match quem:
		Quem.CIDA:
			return p.pode_atender()
		Quem.ZE:
			return p.pode_trocar()
	return p.cidade.duelo in ["", "ganhou"]


## Cada conversa: fala, o que se dá e o que se recebe, e o botão do negócio.
func _assunto(quem: int) -> Dictionary:
	var p := jogo.progresso
	match quem:
		Quem.CIDA:
			var pedido: Dictionary = p.cidade.pedido
			if pedido.feito:
				return { "fala": "Obrigada, meu bem! As meninas do bingo vão adorar.\nJogue uma partida que eu volto com outro pedido." }
			var ola := "Oi, meu bem! Me falaram que aqui é de confiança." if p.cidade.atendidos == 0 else "Olha quem é! Já virei freguesa: pago %d%% a mais." % roundi(p.agrado() * 100.0)
			return { "fala": "%s\nVocê me arruma %d de %s?" % [ola, pedido.quantas, Progresso.FLORES[pedido.flor].nome],
				"da": [Loja.FLORES[pedido.flor], pedido.quantas], "ganha": [preload("res://icones/ouro.svg"), p.paga_do_pedido()],
				"tem": p.estoque[pedido.flor], "botao": "Vender", "pode": p.pode_atender(), "acao": p.atender, "som": "caixa" }
		Quem.ZE:
			var troca: Dictionary = p.cidade.troca
			if troca.feita:
				return { "fala": "Negócio fechado, parceiro!\nDepois da próxima partida eu trago coisa nova." }
			var ola := "Opa! Zé Bota. Meu bigode não mente: planta boa se troca." if p.cidade.trocas == 0 else "Ô, parceiro! Separei as mais bonitas para você."
			if p.cidade.trocas >= Progresso.TROCAS_DE_PARCEIRO:
				ola = "Para parceiro velho eu boto uma flor a mais."
			return { "fala": ola + "\nAs minhas são todas de 2 estrelas.",
				"da": [Loja.FLORES[troca.quer], Progresso.FLORES_DA_TROCA], "ganha": [Loja.FLORES[troca.da], p.flores_do_ze()],
				"tem": p.estoque[troca.quer], "botao": "Trocar", "pode": p.pode_trocar(), "acao": p.trocar, "som": "entregue" }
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


func _mostrar() -> void:
	var a := _assunto(falando)
	_painel.custom_minimum_size.x = minf(560.0, get_viewport().get_visible_rect().size.x - 24.0)
	Tela._esvaziar(_conversa)
	var alto := HBoxContainer.new()
	alto.add_child(Tela._imagem(vizinhos[falando].icone, 40))
	alto.add_child(Loja._rotulo(vizinhos[falando].nome, 27, Tela.OURO))
	_conversa.add_child(alto)
	var fala := Loja._rotulo(a.fala, 21, Color.WHITE)
	fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_conversa.add_child(fala)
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
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 10)
	_conversa.add_child(botoes)
	var tchau := Loja._botao("Até mais", calar)
	botoes.add_child(tchau)
	if a.has("acao"):
		var b := Loja._botao(a.botao if a.pode else "Falta flor", _fechar_negocio.bind(a))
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
	jogo.sons.tocar(a.som)
	_ouro.text = str(jogo.progresso.ouro)
	vizinhos[falando].comemorar()
	jogo.festejar(18)
	_mostrar()


## Na beira da tela, para que lado fica cada vizinho e a loja.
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
		for v in passeio.vizinhos:
			_apontar(v.position, v.icone)
		_apontar(PORTA, preload("res://icones/flor.svg"))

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
		while _postas.any(func(q: Vector2) -> bool: return q.distance_to(p) < ENTRE - 1.0):
			p += beira * 8.0
		_postas.append(p)
		var lado := sentido.orthogonal()
		for camada: Array in [[Tela.ESCURO, 5.0], [Tela.OURO, 0.0]]:
			var f: float = camada[1]
			draw_colored_polygon(PackedVector2Array([p + sentido * (44 + f * 1.6), p + sentido * (22 - f) + lado * (17 + f * 1.3), p + sentido * (22 - f) - lado * (17 + f * 1.3)]), camada[0])
			draw_circle(p, 27 + f, camada[0], true, -1, true)
		draw_circle(p, 22, Color("3a2c55"), true, -1, true)
		draw_texture_rect(icone, Rect2(p - Vector2(17, 17), Vector2(34, 34)), false)
