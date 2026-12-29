class_name Cuidado
extends TextureRect
## O minigame da estufa: regar, podar e espantar as pragas de uma planta. O
## capricho vira estrelas na colheita. A cena 3D é a da vitrine, vista de perto.

## Zero estrelas: saiu antes de começar, e o cuidado não foi gasto.
signal acabou(estrelas: int)
signal som(qual: String)

enum Fase { REGAR, PODAR, PRAGAS, FIM }

const NOMES: Array[String] = ["Regar", "Podar", "Pragas"]
const ORDENS: Array[String] = ["Toque quando a gota\npassar no verde!", "Corte só as folhas\namareladas!", "Toque nos bichinhos antes\nque comam a planta!"]
const LEITURA := 0.8
## Do botão, ou do espaço, até a gota andar.
const LARGADA := 0.1
## As estrelas entram uma a uma.
const CONTAGEM := 1.5
const REGADAS: Array[float] = [0.26, 0.2, 0.15]
const TEMPO_REGADA := 4.5
const TEMPO_PODA := 7.0
const RITMO := 2.7
const ANDARES := 4
const ENTRE_ANDARES := 0.7
## A folha sai na ponta de um cabinho, para não se amontoar no caule.
const CABO := 0.34
const AMARELAS := 4
const PRAGAS := 7
const ENTRE_PRAGAS := 0.75
const VOO := 2.5
## Nota média, de 0 a 1, para ganhar cada estrela.
const PARA_TRES := 0.8
const PARA_DUAS := 0.45
## Distância do dedo que ainda vale, em pontos da tela.
const DEDO := 62.0
const PREMIOS: Array[String] = ["Crescendo do jeito dela.", "A entrega paga metade a mais!", "Coisa fina: a entrega paga o dobro!"]


class Ramo:
	var no := MeshInstance3D.new()
	var amarela := false
	var cortada := false
	var tamanho := 1.0
	var rumo := Vector3.UP


class Praga:
	var no := MeshInstance3D.new()
	var de := Vector3.ZERO
	var alvo: Ramo
	var idade := 0.0


class Toque:
	var onde := Vector2.ZERO
	var cor := Color.WHITE
	var idade := 0.0


var fase := Fase.REGAR
var notas: Array[float] = [0.0, 0.0, 0.0]
var estrelas := 0
var folga := 0
var _vitrine: Vitrine
var _planta: Node3D
var _material := Malha.material()
var _folhas: Array[Ramo] = []
var _pragas: Array[Praga] = []
var _toques: Array[Toque] = []
var _gotas: Array[MeshInstance3D] = []
var _vaso: MeshInstance3D
var _regador: MeshInstance3D
var _esperando := false
var _leitura := 0.0
var _resta := 0.0
var _idade := 0.0
var _regada := 0
var _alvo := 0.5
var _despejo := 0.0
var _por_vir := 0
var _proxima := 0.0
var _malha_praga := _desenhar_praga()
var _titulo := Label.new()
var _ordem := Label.new()
var _quadro := PanelContainer.new()
var _botao: Button
var _comecar: Button
var _mouse := Vector2.ZERO


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
	_botao = Loja._botao("Parar", desistir)
	add_child(_botao)
	_comecar = Loja._botao("Começar!" if OS.has_feature("mobile") else "Começar!  [Espaço]", iniciar)
	_comecar.add_theme_font_size_override("font_size", 28)
	for estado: String in ["normal", "hover"]:
		_comecar.add_theme_stylebox_override(estado, Tela.caixa(Color("3f9e3b") if estado == "normal" else Color("4fb84a"), Tela.VERDE, 3, 18))
	add_child(_comecar)
	resized.connect(_arrumar)


func comecar(vitrine: Vitrine, flor: int) -> void:
	_vitrine = vitrine
	texture = vitrine.texture
	show()
	_planta = vitrine.aproximar(self)
	notas.assign([0.0, 0.0, 0.0])
	estrelas = 0
	_folhas.clear()
	_pragas.clear()
	_toques.clear()
	_gotas.clear()
	_plantar(flor)
	_regada = 0
	_despejo = 0.0
	_botao.text = "Voltar"
	_esperando = true
	_ir(Fase.REGAR)


## A primeira etapa só anda depois do toque no botão.
func iniciar() -> void:
	_esperando = false
	_leitura = LARGADA
	_botao.text = "Parar"
	som.emit("escolher")
	_arrumar()


## Quem para no meio fica com o que já fez.
func desistir() -> void:
	if fase != Fase.FIM and not _esperando:
		_ir(Fase.FIM)
	hide()
	_vitrine.afastar()
	acabou.emit(estrelas)


static func contar_estrelas(media: float) -> int:
	return 3 if media >= PARA_TRES else 2 if media >= PARA_DUAS else 1


func _process(dt: float) -> void:
	if visible:
		avancar(dt)


func avancar(dt: float) -> void:
	_idade += dt
	for i in range(_toques.size() - 1, -1, -1):
		_toques[i].idade += dt
		if _toques[i].idade > 0.45:
			_toques.remove_at(i)
	for i in _folhas.size():
		if not _folhas[i].cortada:
			_folhas[i].no.rotation.z = sin(_idade * 1.7 + i) * 0.045
	_mostrar_agua(dt)
	if _esperando:
		pass
	elif _leitura > 0.0:
		_leitura -= dt
	else:
		match fase:
			Fase.REGAR:
				if _despejo <= 0.0:
					_resta -= dt
					if _resta <= 0.0:
						_regar(0.0)
			Fase.PODAR:
				_resta -= dt
				if _resta <= 0.0:
					_ir(Fase.PRAGAS)
			Fase.PRAGAS:
				_voar(dt)
	queue_redraw()


func _ir(nova: Fase) -> void:
	fase = nova
	_leitura = CONTAGEM if nova == Fase.FIM else LEITURA
	_regador.visible = nova == Fase.REGAR
	if nova == Fase.FIM:
		for p in _pragas:
			p.no.queue_free()
		_pragas.clear()
		estrelas = contar_estrelas((notas[0] + notas[1] + notas[2]) / 3.0)
		_titulo.text = ["Tá viva!", "Bem cuidada!", "Planta de exposição!"][estrelas - 1]
		_ordem.text = PREMIOS[estrelas - 1]
		_botao.text = "Pronto"
		_vitrine.festejar()
		som.emit("conquista" if estrelas == 3 else "achou")
	else:
		_titulo.text = "%d de 3  ·  %s" % [nova + 1, NOMES[nova]]
		_ordem.text = ORDENS[nova]
	match nova:
		Fase.REGAR:
			_mirar()
		Fase.PODAR:
			_resta = TEMPO_PODA
		Fase.PRAGAS:
			_por_vir = PRAGAS
			_proxima = 0.0
	_arrumar()


## No PC, o espaço vale como o clique: começa e, depois, toca onde o mouse está.
## Vem antes dos botões, para não apertar de novo o último em que se clicou.
func _input(evento: InputEvent) -> void:
	if evento is InputEventMouse:
		_mouse = (make_input_local(evento) as InputEventMouse).position
	if not visible or not evento is InputEventKey or evento.physical_keycode != KEY_SPACE:
		return
	get_viewport().set_input_as_handled()
	if not evento.pressed or evento.echo:
		return
	if _esperando:
		iniciar()
	else:
		tocar(_mouse)


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tocar(evento.position)


func tocar(onde: Vector2) -> void:
	if _esperando or _leitura > 0.0:
		return
	match fase:
		Fase.REGAR:
			if _despejo <= 0.0:
				var erro := absf(marcador() - _alvo)
				var meia := REGADAS[_regada] * 0.5
				_regar(1.0 if erro <= meia else 0.5 if erro <= meia * 2.2 else 0.0)
		Fase.PODAR:
			_podar(onde)
		Fase.PRAGAS:
			_espantar(onde)


## Onde está a gota na barra, de 0 a 1.
func marcador() -> float:
	return 0.5 - 0.5 * cos(_resta * RITMO)


func _mirar() -> void:
	_resta = TEMPO_REGADA
	_alvo = randf_range(0.25, 0.75)


func _regar(nota: float) -> void:
	notas[0] += nota / REGADAS.size()
	_despejo = 1.0
	som.emit("agua" if nota > 0.0 else "desistiu")
	_marcar(Vector2(size.x * 0.5, _barra().position.y - 26.0), Tela.VERDE if nota == 1.0 else Tela.OURO if nota > 0.0 else Tela.PERIGO)
	for i in _gotas.size() if nota > 0.0 else 0:
		_gotas[i].visible = true


func _mostrar_agua(dt: float) -> void:
	if fase != Fase.REGAR:
		for g in _gotas:
			g.visible = false
		return
	var tomba := sin(clampf(_despejo, 0.0, 1.0) * PI)
	_regador.position = Vector3(1.15, 3.2 + 0.06 * sin(_idade * 2.0), 0.9)
	_regador.rotation = Vector3(0, -PI / 2, 0.0) + Vector3(0, 0, 0.75 * tomba)
	if _despejo <= 0.0:
		return
	_despejo -= dt * 1.1
	for i in _gotas.size():
		var queda := fposmod(_idade * 1.6 + i * 0.37, 1.0)
		_gotas[i].position = Vector3(0.35 - 0.3 * queda + 0.12 * sin(i * 2.4), 3.05 - 2.4 * queda * queda, 0.75 - 0.3 * queda)
	if _despejo <= 0.0:
		for g in _gotas:
			g.visible = false
		_vaso.mesh = Vitrine._vaso(-1, 0.0, true)
		_regada += 1
		if _regada >= REGADAS.size():
			_ir(Fase.PODAR)
		else:
			_mirar()


func _podar(onde: Vector2) -> void:
	var perto: Ramo = null
	var melhor := DEDO
	for f in _folhas:
		if f.cortada:
			continue
		var longe := _na_tela(_meio(f)).distance_to(onde)
		if longe < melhor:
			melhor = longe
			perto = f
	if perto == null:
		return
	perto.cortada = true
	notas[1] = clampf(notas[1] + (1.0 / AMARELAS if perto.amarela else -0.2), 0.0, 1.0)
	som.emit("tesoura" if perto.amarela else "desistiu")
	_marcar(onde, Tela.VERDE if perto.amarela else Tela.PERIGO)
	var cai := create_tween().set_parallel()
	cai.tween_property(perto.no, "position:y", -0.6, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	cai.tween_property(perto.no, "scale", Vector3.ONE * 0.01, 0.7).set_ease(Tween.EASE_IN)
	if not _folhas.any(func(f: Ramo) -> bool: return f.amarela and not f.cortada):
		_ir(Fase.PRAGAS)


func _voar(dt: float) -> void:
	_proxima -= dt
	if _por_vir > 0 and _proxima <= 0.0:
		_por_vir -= 1
		_proxima = ENTRE_PRAGAS
		_chamar_praga()
	for i in range(_pragas.size() - 1, -1, -1):
		var p := _pragas[i]
		p.idade += dt
		var t := p.idade / VOO
		var ate := p.alvo.no.position + p.alvo.rumo * 0.7 + Vector3(0, 0.1, 0.35)
		p.no.position = p.de.lerp(ate, t) + Vector3(0, 0.22 * sin(p.idade * 5.0), 0)
		p.no.rotation.z = 0.25 * sin(p.idade * 9.0)
		if t >= 1.0:
			som.emit("croc_1")
			_marcar(_na_tela(p.no.global_position), Tela.PERIGO)
			p.alvo.no.scale *= 0.7
			_tirar_praga(i)
	if _por_vir == 0 and _pragas.is_empty():
		_ir(Fase.FIM)


func _chamar_praga() -> void:
	var p := Praga.new()
	var sobra := _folhas.filter(func(f: Ramo) -> bool: return not f.cortada)
	p.alvo = (sobra if not sobra.is_empty() else _folhas).pick_random()
	p.de = Vector3(2.5 if _por_vir % 2 else -2.5, randf_range(0.6, 4.2), 1.0)
	p.no.mesh = _malha_praga
	p.no.material_override = _material
	p.no.position = p.de
	_planta.add_child(p.no)
	_pragas.append(p)


func _espantar(onde: Vector2) -> void:
	var qual := -1
	var melhor := DEDO
	for i in _pragas.size():
		var longe := _na_tela(_pragas[i].no.global_position).distance_to(onde)
		if longe < melhor:
			melhor = longe
			qual = i
	if qual < 0:
		return
	notas[2] += 1.0 / PRAGAS
	som.emit("pancada")
	_marcar(onde, Tela.VERDE)
	_tirar_praga(qual)


func _tirar_praga(i: int) -> void:
	_pragas[i].no.queue_free()
	_pragas.remove_at(i)


func _marcar(onde: Vector2, cor: Color) -> void:
	var t := Toque.new()
	t.onde = onde
	t.cor = cor
	_toques.append(t)


func _na_tela(ponto: Vector3) -> Vector2:
	return _vitrine.na_tela(ponto) * size


func _meio(f: Ramo) -> Vector3:
	return f.no.to_global(f.rumo * (CABO + 0.5 * f.tamanho))


func _plantar(flor: int) -> void:
	_vaso = _peca(Vitrine._vaso(-1, 0.0, false), Vector3.ZERO)
	var m := Malha.new()
	m.vara(Vector3(0, 0.6, 0), Vector3(0, 3.6, 0), Planta.JEITOS[flor].grosso * 1.25, 0.05, 6, Planta.JEITOS[flor].escuro)
	Planta.florada(m, flor, Vector3(0, 3.5, 0), 1.45)
	_peca(m.pronta(), Vector3.ZERO)
	var secas := range(ANDARES * 2)
	secas.shuffle()
	secas.resize(AMARELAS)
	for i in ANDARES * 2:
		var f := Ramo.new()
		var andar := i >> 1
		var lado := 1.0 if i % 2 else -1.0
		f.amarela = i in secas
		f.tamanho = 1.15 - 0.12 * andar
		f.no.mesh = _folha(f.tamanho, -lado * (1.4 - 0.13 * andar), f.amarela, flor)
		f.rumo = Vector3.UP.rotated(Vector3.BACK, -lado * (1.4 - 0.13 * andar))
		f.no.material_override = _material
		f.no.position = Vector3(0, 0.85 + ENTRE_ANDARES * andar + 0.3 * (i % 2), 0.12)
		_planta.add_child(f.no)
		_folhas.append(f)
	var lata := Regador.new()
	_regador = _peca(lata.malha_item(), Vector3.ZERO)
	lata.free()
	_regador.scale = Vector3.ONE * 1.15
	var pingo := Malha.new()
	pingo.bola(Vector3.ZERO, Vector3(0.06, 0.1, 0.06), 6, 4, Color("8ad8ff"))
	var malha := pingo.pronta()
	for i in 14:
		var g := _peca(malha, Vector3.ZERO)
		g.visible = false
		_gotas.append(g)


func _peca(malha: Mesh, onde: Vector3) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = _material
	no.position = onde
	_planta.add_child(no)
	return no


## De frente para a câmera, com o meio da folha gravado na malha já girada.
static func _folha(tamanho: float, giro: float, amarela: bool, flor: int) -> ArrayMesh:
	var m := Malha.new()
	var ponta := Vector3.UP.rotated(Vector3.BACK, giro) * CABO
	m.vara(Vector3.ZERO, ponta, 0.04, 0.03, 5, Color("b98a2e") if amarela else Planta.JEITOS[flor].escuro)
	m.transformacao = Transform3D(Basis(Vector3.BACK, giro) * Basis(Vector3.RIGHT, -PI / 2 + 0.3), ponta)
	if amarela:
		Planta.folha(m, tamanho, Color("ffd84a"), Color("d9962e"), Planta.JEITOS[flor].largo, Planta.JEITOS[flor].dedos)
	else:
		Planta.folha_de(m, tamanho, flor)
	return m.pronta()


static func _desenhar_praga() -> ArrayMesh:
	var m := Malha.new()
	m.bola(Vector3.ZERO, Vector3(0.27, 0.23, 0.22), 9, 6, Color("e8455a"))
	m.bola(Vector3(0, 0.05, 0.16), Vector3(0.17, 0.15, 0.13), 8, 5, Color("5a2038"))
	for lado: float in [-1.0, 1.0]:
		m.bola(Vector3(lado * 0.08, 0.09, 0.27), Vector3(0.07, 0.08, 0.04), 7, 4, Color.WHITE)
		m.bola(Vector3(lado * 0.07, 0.08, 0.31), Vector3(0.032, 0.04, 0.02), 6, 3, Color("21182f"))
		m.vara(Vector3(lado * 0.06, 0.18, 0.16), Vector3(lado * 0.15, 0.37, 0.18), 0.018, 0.018, 4, Color("5a2038"))
		m.bola(Vector3(lado * 0.15, 0.38, 0.18), Vector3.ONE * 0.04, 5, 3, Color("ffd23f"))
		m.bola(Vector3(lado * 0.3, 0.16, -0.05), Vector3(0.22, 0.1, 0.05), 7, 4, Color("e8faff"))
		for i in 3:
			m.vara(Vector3(lado * 0.16, -0.12, 0.1 - i * 0.1), Vector3(lado * 0.3, -0.28, 0.14 - i * 0.12), 0.022, 0.018, 4, Color("5a2038"))
	return m.pronta()


func _arrumar() -> void:
	if not visible:
		return
	_quadro.reset_size()
	_quadro.position = Vector2((size.x - _quadro.size.x) * 0.5, folga + 12.0)
	_botao.size = Vector2(minf(size.x - 40.0, 420.0), 68) if fase == Fase.FIM else Vector2(110, 52)
	_comecar.visible = _esperando
	_comecar.size = Vector2(minf(size.x - 152.0, 420.0), 68)
	_comecar.position = Vector2(maxf(138.0, (size.x - _comecar.size.x) * 0.5), size.y - 84.0)
	_botao.position = Vector2((size.x - _botao.size.x) * 0.5 if fase == Fase.FIM else 14.0, size.y - _botao.size.y - 16.0)


func _barra() -> Rect2:
	var largura := minf(size.x - 60.0, 520.0)
	return Rect2((size.x - largura) * 0.5, size.y - 150.0, largura, 40.0)


func _draw() -> void:
	var fonte := get_theme_default_font()
	match fase:
		Fase.REGAR:
			_desenhar_barra()
		Fase.PODAR:
			var b := _barra()
			draw_style_box(Tela.caixa(Tela.ESCURO, Color("7a5cb5"), 3, 12), Rect2(b.position, Vector2(b.size.x, 24)))
			draw_style_box(Tela.caixa(Tela.OURO, Tela.ESCURO, 3, 12), Rect2(b.position, Vector2(maxf(24.0, b.size.x * _resta / TEMPO_PODA), 24)))
		Fase.PRAGAS:
			var texto := "Faltam %d" % (_por_vir + _pragas.size())
			var onde := Vector2(0, _barra().position.y + 30.0)
			draw_string_outline(fonte, onde, texto, HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, 9, Tela.ESCURO)
			draw_string(fonte, onde, texto, HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Color.WHITE)
		Fase.FIM:
			for i in 3:
				var ganhou := i < estrelas
				var pulo := clampf((CONTAGEM - _leitura - i * 0.25) / 0.3, 0.0, 1.0) if ganhou else 1.0
				var lado := 104.0 * (pulo + 0.35 * sin(pulo * PI))
				var centro := Vector2(size.x * 0.5 + (i - 1) * 112.0, size.y - 170.0 - (18.0 if i == 1 else 0.0))
				draw_texture_rect(preload("res://icones/estrela.svg"), Rect2(centro - Vector2.ONE * lado * 0.5, Vector2.ONE * lado), false, Color.WHITE if ganhou else Color(0.25, 0.2, 0.35, 0.9))
	for t in _toques:
		var k := t.idade / 0.45
		draw_arc(t.onde, 20.0 + 46.0 * k, 0.0, TAU, 28, Color(t.cor, 1.0 - k), 8.0 * (1.0 - k) + 2.0, true)


func _desenhar_barra() -> void:
	var b := _barra()
	draw_style_box(Tela.caixa(Tela.ESCURO, Color("7a5cb5"), 3, 14), b.grow(5))
	draw_style_box(Tela.caixa(Color("b5533c"), Color("b5533c"), 0, 12), b)
	for par: Array in [[2.2, Tela.OURO], [1.0, Tela.VERDE]]:
		var largura: float = b.size.x * REGADAS[mini(_regada, REGADAS.size() - 1)] * par[0]
		draw_rect(Rect2(b.position.x + b.size.x * _alvo - largura * 0.5, b.position.y, largura, b.size.y).intersection(b), par[1])
	var x := b.position.x + b.size.x * marcador()
	draw_rect(Rect2(x - 3, b.position.y - 8, 6, b.size.y + 16), Color.WHITE)
	draw_texture_rect(preload("res://icones/gota.svg"), Rect2(x - 26, b.position.y - 56, 52, 52), false)
	for i in 0 if _esperando else REGADAS.size():
		draw_circle(Vector2(size.x * 0.5 + (i - 1) * 30.0, b.end.y + 26.0), 9.0, Tela.AZUL if i < _regada else Color(Tela.ESCURO, 0.8), true, -1.0, true)
