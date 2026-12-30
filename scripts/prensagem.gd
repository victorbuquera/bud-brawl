class_name Prensagem
extends TextureRect
## O minigame da prensa. Haxixe: bater a peneira no ritmo. Rosin: segurar e
## soltar para manter o ponteiro na faixa dourada. O capricho rende mais.

## Zero estrelas: saiu antes de começar, e nenhuma flor foi gasta.
signal acabou(estrelas: int)
signal som(qual: String)

enum Fase { ESPERA, ENCHE, JOGA, APERTA, FIM }

const BATIDAS := 8
## Segundos entre uma batida e outra: a peneira vai acelerando.
const DEVAGAR := 0.78
const DEPRESSA := 0.52
const NO_PONTO := 0.09
const QUASE := 0.18
const TEMPO_ROSIN := 8.0
## Meia largura da faixa dourada, de 0 a 1.
const FAIXA := 0.13
const PARA_TRES := 0.7
const PARA_DUAS := 0.38
const CONTAGEM := 1.5

var fase := Fase.ESPERA
var estrelas := 0
var folga := 0
var segurando := false
## Onde está o ponteiro do rosin e quanto ele corre.
var calor := 0.2
var _corre := 0.0
var _tipo := 0
var _flor := 0
var _vitrine: Vitrine
var _t := 0.0
## Uma nota por batida; negativa é a que ainda não foi tocada.
var _notas: Array[float] = []
var _batida := 0
var _sacode := 0.0
var _na_faixa := 0.0
var _soou := 0.0
var _marcas: Array[Dictionary] = []
var _titulo := Label.new()
var _ordem := Label.new()
var _quadro := PanelContainer.new()
var _botao: Button
var _comecar: Button


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()
	_quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("24183a", 0.92), Color("7a5cb5"), 3, 18, 10))
	_quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_quadro)
	var coluna := VBoxContainer.new()
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_theme_constant_override("separation", 0)
	_quadro.add_child(coluna)
	for par: Array in [[_titulo, 28, Tela.OURO], [_ordem, 21, Color.WHITE]]:
		Tela._texto(par[0], par[1])
		par[0].add_theme_color_override("font_color", par[2])
		par[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coluna.add_child(par[0])
	_botao = Loja._botao("Voltar", desistir)
	add_child(_botao)
	_comecar = Loja._botao("Começar!" if OS.has_feature("mobile") else "Começar!  [Espaço]", iniciar)
	_comecar.add_theme_font_size_override("font_size", 28)
	for estado: String in ["normal", "hover"]:
		_comecar.add_theme_stylebox_override(estado, Tela.caixa(Color("3f9e3b") if estado == "normal" else Color("4fb84a"), Tela.VERDE, 3, 18))
	add_child(_comecar)
	resized.connect(_arrumar)


func comecar(vitrine: Vitrine, tipo: int, flor: int) -> void:
	_vitrine = vitrine
	_tipo = tipo
	_flor = flor
	texture = vitrine.texture
	show()
	vitrine.aproximar_da_prensa(self)
	if not vitrine.prensa.barulho.is_connected(som.emit):
		vitrine.prensa.barulho.connect(som.emit)
	estrelas = 0
	_notas.clear()
	for i in BATIDAS:
		_notas.append(-1.0)
	_batida = 0
	_na_faixa = 0.0
	calor = 0.2
	_corre = 0.0
	_sacode = 0.0
	segurando = false
	_marcas.clear()
	_botao.text = "Voltar"
	_titulo.text = Extracao.nome(Extracao.codigo(tipo, flor))
	_ordem.text = "Toque quando a bolinha\npassar no meio!" if tipo == Extracao.Tipo.HAXIXE else "Segure para apertar, solte para aliviar.\nFique na faixa dourada!"
	_ir(Fase.ESPERA)


func iniciar() -> void:
	if fase != Fase.ESPERA:
		return
	_botao.text = "Parar"
	som.emit("escolher")
	_vitrine.prensa.encher(_tipo, _flor)
	_ir(Fase.ENCHE)


## Quem para no meio fica com o que já fez.
func desistir() -> void:
	if fase != Fase.ESPERA and fase != Fase.FIM:
		estrelas = _contar()
	segurando = false
	hide()
	_vitrine.prensa.parar()
	_vitrine.afastar()
	acabou.emit(estrelas)


func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_APPLICATION_FOCUS_OUT:
		segurando = false


func _process(dt: float) -> void:
	if visible:
		avancar(dt)


func avancar(dt: float) -> void:
	_t += dt
	for i in range(_marcas.size() - 1, -1, -1):
		_marcas[i].idade += dt
		if _marcas[i].idade > 0.45:
			_marcas.remove_at(i)
	var prensa := _vitrine.prensa
	match fase:
		Fase.ENCHE:
			if prensa.cheia():
				_ir(Fase.JOGA)
		Fase.JOGA:
			if _tipo == Extracao.Tipo.HAXIXE:
				_peneirar(dt)
			else:
				_espremer(dt)
		Fase.APERTA:
			prensa.forca = minf(1.0, prensa.forca + dt * 5.0)
			if _t > 0.75:
				_ir(Fase.FIM)
	queue_redraw()


func _ir(nova: Fase) -> void:
	fase = nova
	_t = 0.0
	match nova:
		Fase.APERTA:
			_vitrine.prensa.peneira(false)
			_vitrine.prensa.bufar()
			som.emit("triturar")
		Fase.FIM:
			estrelas = _contar()
			_vitrine.prensa.soltar_produto(estrelas)
			_vitrine.festejar()
			_titulo.text = ["Saiu!", "Boa prensada!", "Obra-prima!"][estrelas - 1]
			_ordem.text = "%d %s" % [estrelas, Extracao.nome(Extracao.codigo(_tipo, _flor))]
			_botao.text = "Pronto"
			som.emit("conquista" if estrelas == 3 else "achou")
		Fase.JOGA:
			_vitrine.prensa.peneira(_tipo == Extracao.Tipo.HAXIXE)
	_arrumar()


## A nota de 0 a 1 vira de uma a três estrelas, e cada estrela é uma unidade.
func nota() -> float:
	if _tipo == Extracao.Tipo.ROSIN:
		return clampf(_na_faixa / TEMPO_ROSIN, 0.0, 1.0)
	return _notas.reduce(func(soma: float, n: float) -> float: return soma + maxf(0.0, n), 0.0) / BATIDAS


func _contar() -> int:
	return 3 if nota() >= PARA_TRES else 2 if nota() >= PARA_DUAS else 1


## Quando cai cada batida, contando do começo do jogo.
static func hora_da_batida(i: int) -> float:
	var soma := 1.0
	for k in i:
		soma += lerpf(DEVAGAR, DEPRESSA, k / float(BATIDAS - 1))
	return soma


## A bolinha vai de um lado ao outro e cruza o meio exatamente na batida.
func ponteiro() -> float:
	if _tipo == Extracao.Tipo.ROSIN:
		return calor
	for i in BATIDAS:
		var cai := hora_da_batida(i)
		var depois := hora_da_batida(i + 1)
		if _t < cai and i == 0:
			return 0.5 - 0.5 * sin(clampf((cai - _t) / DEVAGAR, 0.0, 0.5) * PI)
		if _t < depois:
			return 0.5 + 0.5 * sin((_t - cai) / (depois - cai) * PI) * (1.0 if i % 2 == 0 else -1.0)
	return 0.5


func _peneirar(dt: float) -> void:
	_sacode = maxf(0.0, _sacode - dt * 3.0)
	_vitrine.prensa.sacudir((ponteiro() - 0.5) * 0.5 + 0.12 * sin(_t * 60.0) * _sacode)
	if _batida < BATIDAS and _t > hora_da_batida(_batida) + QUASE:
		if _notas[_batida] < 0.0:
			_notas[_batida] = 0.0
			_marcar(Tela.PERIGO)
		_batida += 1
	if _batida >= BATIDAS:
		_ir(Fase.APERTA)


func meio_da_faixa() -> float:
	return 0.55 + 0.22 * sin(_t * 1.1) + 0.06 * sin(_t * 2.7)


func _espremer(dt: float) -> void:
	_corre = lerpf(_corre, 0.75 if segurando else -0.6, 1.0 - exp(-7.0 * dt))
	calor = clampf(calor + _corre * dt, 0.0, 1.0)
	if calor in [0.0, 1.0]:
		_corre = 0.0
	var erro := calor - meio_da_faixa()
	var bom := absf(erro) <= FAIXA
	_na_faixa += dt * (1.0 if bom else 0.4 if absf(erro) <= FAIXA * 1.7 else 0.0)
	var prensa := _vitrine.prensa
	prensa.forca = 0.55 + 0.45 * calor
	prensa.pingando = bom
	prensa.queimando = erro > FAIXA
	_soou -= dt
	if _soou <= 0.0 and (bom or erro > FAIXA):
		_soou = 0.55
		som.emit("gota_poca" if bom else "fritar")
	if _t >= TEMPO_ROSIN:
		prensa.pingando = false
		prensa.queimando = false
		_ir(Fase.APERTA)


func tocar() -> void:
	if fase != Fase.JOGA or _tipo != Extracao.Tipo.HAXIXE or _batida >= BATIDAS or _notas[_batida] >= 0.0:
		return
	var erro := absf(_t - hora_da_batida(_batida))
	# Toque longe da batida conta como erro: apertar sem parar não adianta.
	_notas[_batida] = 1.0 if erro <= NO_PONTO else 0.5 if erro <= QUASE else 0.0
	_sacode = 1.0
	if _notas[_batida] > 0.0:
		_vitrine.prensa.cair_po()
	som.emit("pisada_areia" if _notas[_batida] > 0.0 else "desistiu")
	_marcar(Tela.VERDE if _notas[_batida] == 1.0 else Tela.OURO if _notas[_batida] > 0.0 else Tela.PERIGO)


func _marcar(cor: Color) -> void:
	var b := _barra()
	_marcas.append({ "onde": Vector2(b.position.x + b.size.x * ponteiro(), b.get_center().y), "cor": cor, "idade": 0.0 })


func _apertar(sim: bool) -> void:
	segurando = sim and fase == Fase.JOGA
	if sim:
		tocar()


## Vem antes dos botões, para o espaço não apertar de novo o último clicado.
func _input(evento: InputEvent) -> void:
	if not visible:
		return
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT and not evento.pressed:
		_apertar(false)
	if not evento is InputEventKey or evento.physical_keycode != KEY_SPACE:
		return
	get_viewport().set_input_as_handled()
	if evento.echo:
		return
	if fase == Fase.ESPERA and evento.pressed:
		iniciar()
	else:
		_apertar(evento.pressed)


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_apertar(true)


func _arrumar() -> void:
	if not visible:
		return
	_quadro.reset_size()
	_quadro.position = Vector2((size.x - _quadro.size.x) * 0.5, folga + 12.0)
	var fim := fase == Fase.FIM
	_botao.size = Vector2(minf(size.x - 40.0, 420.0), 68) if fim else Vector2(110, 52)
	_botao.position = Vector2((size.x - _botao.size.x) * 0.5 if fim else 14.0, size.y - _botao.size.y - 16.0)
	_comecar.visible = fase == Fase.ESPERA
	_comecar.size = Vector2(minf(size.x - 152.0, 420.0), 68)
	_comecar.position = Vector2(maxf(138.0, (size.x - _comecar.size.x) * 0.5), size.y - 84.0)


func _barra() -> Rect2:
	var largura := minf(size.x - 60.0, 520.0)
	return Rect2((size.x - largura) * 0.5, size.y - 160.0, largura, 40.0)


func _draw() -> void:
	if fase == Fase.FIM:
		for i in 3:
			var ganhou := i < estrelas
			var pulo := clampf((_t - 0.5 - i * 0.25) / 0.3, 0.0, 1.0) if ganhou else 1.0
			var lado := 104.0 * (pulo + 0.35 * sin(pulo * PI))
			var centro := Vector2(size.x * 0.5 + (i - 1) * 112.0, size.y - 170.0 - (18.0 if i == 1 else 0.0))
			draw_texture_rect(preload("res://icones/estrela.svg"), Rect2(centro - Vector2.ONE * lado * 0.5, Vector2.ONE * lado), false, Color.WHITE if ganhou else Color(0.25, 0.2, 0.35, 0.9))
	elif fase != Fase.APERTA:
		_desenhar_barra()
	for t in _marcas:
		var k: float = t.idade / 0.45
		draw_arc(t.onde, 24.0 + 50.0 * k, 0.0, TAU, 28, Color(t.cor, 1.0 - k), 8.0 * (1.0 - k) + 2.0, true)


func _desenhar_barra() -> void:
	var b := _barra()
	var rosin := _tipo == Extracao.Tipo.ROSIN
	draw_style_box(Tela.caixa(Tela.ESCURO, Color("7a5cb5"), 3, 14), b.grow(5))
	draw_style_box(Tela.caixa(Color("4a3a6b"), Color("4a3a6b"), 0, 12), b)
	if rosin:
		# Do frio ao queimado.
		for i in 24:
			draw_rect(Rect2(b.position.x + b.size.x * i / 24.0, b.position.y + 4, b.size.x / 24.0 + 1, b.size.y - 8), Color("4f86b8").lerp(Color("c93a2e"), i / 23.0))
	var meio := meio_da_faixa() if rosin else 0.5
	var meia := FAIXA if rosin else 0.1
	draw_rect(Rect2(b.position.x + b.size.x * (meio - meia), b.position.y, b.size.x * meia * 2.0, b.size.y), Tela.OURO)
	if not rosin:
		draw_rect(Rect2(b.get_center().x - 4, b.position.y, 8, b.size.y), Tela.VERDE)
	var x := b.position.x + b.size.x * (ponteiro() if fase == Fase.JOGA else 0.0 if not rosin else calor)
	draw_circle(Vector2(x, b.get_center().y), 25.0, Tela.ESCURO, true, -1.0, true)
	draw_circle(Vector2(x, b.get_center().y), 20.0, Planta.FLORES[_flor] if not segurando else Color.WHITE, true, -1.0, true)
	if fase != Fase.JOGA:
		return
	if rosin:
		# O potinho enche com o que saiu direito.
		var pote := Rect2(size.x * 0.5 - 34.0, b.position.y - 96.0, 68.0, 68.0)
		draw_texture_rect(preload("res://icones/rosin.svg"), pote, false, Color(0.3, 0.25, 0.4, 0.9))
		var cheio := clampf(nota() / PARA_TRES, 0.0, 1.0)
		draw_texture_rect_region(preload("res://icones/rosin.svg"), Rect2(pote.position + Vector2(0, 68.0 * (1.0 - cheio)), Vector2(68, 68.0 * cheio)), Rect2(0, 128.0 * (1.0 - cheio), 128, 128.0 * cheio))
		draw_rect(Rect2(b.position.x, b.position.y - 16.0, b.size.x * (1.0 - _t / TEMPO_ROSIN), 6), Color.WHITE)
		return
	for i in BATIDAS:
		var cor := Color(Tela.ESCURO, 0.8) if _notas[i] < 0.0 else Tela.VERDE if _notas[i] == 1.0 else Tela.OURO if _notas[i] > 0.0 else Tela.PERIGO
		draw_circle(Vector2(size.x * 0.5 + (i - (BATIDAS - 1) * 0.5) * 30.0, b.position.y - 30.0), 10.0, cor, true, -1.0, true)
