class_name Controle
extends Node
## Celular: deslizar o dedo anda. PC: WASD ou setas andam, o mouse mira e o
## botão esquerdo atira. Espaço, Shift, o botão da tela ou um segundo dedo
## esquivam. O botão direito imita o dedo, para testar o toque no PC.
## Em cima do skate, um tranco do dedo ou do mouse apertado vira manobra.

const ZONA_MORTA := 6.0
const CURSO := 46.0
const SEM_DEDO := -1
const DEDO_DO_MOUSE := 1000
## O botão esquerdo só puxa manobra; não guia.
const DEDO_ESQUERDO := 1001
## O tranco: andar esta parte do lado menor da tela dentro deste tempo.
const TRANCO := 0.15
const TRANCO_TEMPO := 0.15
## O gesto espera isto por uma chance, como o fim de outra manobra.
const GESTO_VALE := 0.35
## Depois do tranco o rumo fica preso até o dedo sossegar, ou no máximo isto.
const RUMO_PRESO := 0.35
## Quadro mais longo que isto é engasgo do jogo, e não tempo do dedo.
const QUADRO_LONGO := 0.04

var direcao := Vector2.ZERO
var mira := Vector2.ZERO
var atirando := false
var esquivar := false
## Onde fica o botão de esquiva na tela.
var area_esquiva := Rect2()
## Os botões dos especiais do Seda; `com_golpes` diz que ele tem algum, e aí o
## botão direito e a tecla E passam a ser deles.
var area_golpes: Array[Rect2] = [Rect2(), Rect2()]
var golpes: Array[bool] = [false, false]
var com_golpes := false
## O botão de ataque do Seda, só no celular: segurar corta.
var area_ataque := Rect2()
var com_ataque := false
var atacando := false
## Ligado no toque novo; quem lê apaga.
var atacou := false
var _dedo_ataque := SEM_DEDO
## Para onde o último tranco foi, sem arredondar para um dos quatro lados.
var gesto_rumo := Vector2.ZERO
## O botão do skate, só na cidade.
var area_skate := Rect2()
var trocar_skate := false
## E o de guardar o estilingue.
var area_guardar := Rect2()
var guardar := false
## Quem liga é o jogo, só em cima do skate. Desligado, nada muda no toque.
var gestos := false
## Um dos quatro lados da tela, ou zero; quem faz a manobra apaga.
var gesto := Vector2.ZERO
var _gesto_ate := 0.0
## Os dedos que encostaram fora dos botões da tela.
var _livres := {}
var _puxando := SEM_DEDO
var _onde := Vector2.ZERO
## Por onde o dedo passou há pouco: quando, onde e para que lado guiava.
var _rastro: Array[Dictionary] = []
var _armado := true
var _rumo_antes := Vector2.ZERO
var _preso_ate := 0.0
var _correndo_desde := -1.0
## O relógio do gesto, que não conta os engasgos.
var _relogio := 0.0
var _ultimo_quadro := 0.0
var _arrasto := Vector2.ZERO
var _dedo := SEM_DEDO
var _ancora := Vector2.ZERO


func _input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		_livres.erase(evento.index)
	if evento is InputEventScreenTouch or evento is InputEventScreenDrag:
		if evento.index == _puxando:
			_anotar(evento.position)
	# Soltar o dedo em cima de um botão da tela não chega ao _unhandled_input.
	if evento is InputEventScreenTouch and not evento.pressed:
		if evento.index == _dedo_ataque:
			_dedo_ataque = SEM_DEDO
			atacando = false
		_apertar(evento.index, evento.position, false)
	if evento is InputEventMouse and not _veio_do_toque(evento):
		mira = evento.position
		if _puxando in [DEDO_DO_MOUSE, DEDO_ESQUERDO]:
			_anotar(mira)


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		if evento.pressed and area_skate.has_point(evento.position):
			trocar_skate = true
			return
		if evento.pressed and area_guardar.has_point(evento.position):
			guardar = true
			return
		if evento.pressed and _botao_de_golpe(evento.position):
			return
		if evento.pressed and com_ataque and area_ataque.has_point(evento.position):
			_dedo_ataque = evento.index
			atacando = true
			atacou = true
			return
		if evento.pressed and not area_esquiva.has_point(evento.position):
			_livres[evento.index] = true
		var outro_dedo: bool = _dedo != SEM_DEDO and evento.index != _dedo
		# Com o Seda, um segundo dedo solto não esquiva: só o botão.
		if evento.pressed and ((outro_dedo and not com_ataque) or area_esquiva.has_point(evento.position)):
			esquivar = true
			return
		_apertar(evento.index, evento.position, evento.pressed)
	elif evento is InputEventScreenDrag:
		# Um dedo que ficou apoiado durante a escolha volta a mandar ao se mexer.
		# O do botão de ataque, não: ele continua cortando.
		if _dedo == SEM_DEDO and evento.index != _dedo_ataque:
			_apertar(evento.index, evento.position, true)
		_mover(evento.index, evento.position)
	elif evento is InputEventMouse and not _veio_do_toque(evento):
		if evento is InputEventMouseButton:
			if evento.button_index == MOUSE_BUTTON_RIGHT and com_golpes:
				golpes[0] = golpes[0] or evento.pressed
			elif evento.button_index == MOUSE_BUTTON_RIGHT:
				_livres[DEDO_DO_MOUSE] = true
				_apertar(DEDO_DO_MOUSE, evento.position, evento.pressed)
			elif evento.button_index == MOUSE_BUTTON_LEFT and evento.pressed:
				if area_skate.has_point(evento.position):
					trocar_skate = true
				elif area_guardar.has_point(evento.position):
					guardar = true
				elif area_esquiva.has_point(evento.position):
					esquivar = true
				elif _botao_de_golpe(evento.position):
					pass
				else:
					atirando = true
					_puxar(DEDO_ESQUERDO, evento.position)
		elif evento is InputEventMouseMotion:
			if evento.button_mask & MOUSE_BUTTON_MASK_LEFT:
				atirando = true
			_mover(DEDO_DO_MOUSE, evento.position)


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.pressed and not evento.echo and evento.physical_keycode in [KEY_SPACE, KEY_SHIFT]:
		esquivar = true
	if evento.pressed and not evento.echo and evento.physical_keycode == KEY_E and com_golpes:
		golpes[1] = true


func _botao_de_golpe(onde: Vector2) -> bool:
	for i in area_golpes.size():
		if area_golpes[i].has_point(onde):
			golpes[i] = true
			return true
	return false


func _agora() -> float:
	return _relogio + minf(Time.get_ticks_usec() / 1000000.0 - _ultimo_quadro, QUADRO_LONGO)


func atualizar() -> void:
	_relogio = _agora()
	_ultimo_quadro = Time.get_ticks_usec() / 1000000.0
	# Soltar em cima de um botão da tela não chega ao _unhandled_input.
	atirando = atirando and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	# O dedo que atravessou uma carta ou a pausa no botão volta a cortar.
	if _dedo_ataque != SEM_DEDO:
		atacando = com_ataque
	if _dedo == DEDO_DO_MOUSE and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_apertar(DEDO_DO_MOUSE, Vector2.ZERO, false)
	if _puxando == DEDO_ESQUERDO and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_puxando = SEM_DEDO
	if not gestos:
		gesto = Vector2.ZERO
	var guia := _guiar() if gestos else _arrasto
	var teclas := Vector2(
		_eixo(KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT),
		_eixo(KEY_W, KEY_UP, KEY_S, KEY_DOWN))
	direcao = teclas.normalized() if teclas != Vector2.ZERO else guia


func soltar() -> void:
	_dedo = SEM_DEDO
	_arrasto = Vector2.ZERO
	direcao = Vector2.ZERO
	atirando = false
	atacando = false
	atacou = false
	esquivar = false
	golpes = [false, false]
	trocar_skate = false
	guardar = false
	gestos = false
	gesto = Vector2.ZERO
	_puxando = SEM_DEDO


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_APPLICATION_FOCUS_OUT or aviso == NOTIFICATION_APPLICATION_PAUSED:
		soltar()
		# Fora do jogo, o aviso de que o dedo saiu pode não chegar.
		_dedo_ataque = SEM_DEDO


func _apertar(dedo: int, posicao: Vector2, apertado: bool) -> void:
	if apertado and _dedo == SEM_DEDO:
		_dedo = dedo
		_ancora = posicao
		_arrasto = Vector2.ZERO
		if _livres.has(dedo):
			_puxar(dedo, posicao)
	elif not apertado and dedo == _dedo:
		_dedo = SEM_DEDO
		_arrasto = Vector2.ZERO
		if dedo == _puxando:
			_puxando = SEM_DEDO


func _mover(dedo: int, posicao: Vector2) -> void:
	if dedo != _dedo:
		return
	var desvio := posicao - _ancora
	var distancia := desvio.length()
	if distancia > CURSO:
		# A âncora segue o dedo para que inverter a direção responda na hora.
		_ancora = posicao - desvio / distancia * CURSO
	if distancia >= ZONA_MORTA:
		_arrasto = desvio / distancia


func _puxar(dedo: int, posicao: Vector2) -> void:
	if _puxando != SEM_DEDO:
		return
	_puxando = dedo
	_rastro.clear()
	_armado = true
	_correndo_desde = -1.0
	_anotar(posicao)


## Quanto o dedo precisa andar de uma vez: o mesmo tanto da mão em pé e deitado.
func _tranco() -> float:
	var tela := get_viewport().get_visible_rect().size
	return TRANCO * minf(tela.x, tela.y)


func _anotar(posicao: Vector2) -> void:
	_onde = posicao
	if not gestos:
		_rastro.clear()
		return
	var agora := _agora()
	while not _rastro.is_empty() and agora - _rastro[0].quando > TRANCO_TEMPO:
		_rastro.pop_front()
	_rastro.append({ "quando": agora, "onde": posicao, "guiava": _arrasto })
	var andou: Vector2 = posicao - _rastro[0].onde
	if not _armado or andou.length() < _tranco():
		return
	gesto = Vector2(signf(andou.x), 0) if absf(andou.x) > absf(andou.y) else Vector2(0, signf(andou.y))
	gesto_rumo = andou.normalized()
	_gesto_ate = agora + GESTO_VALE
	_armado = false
	_rumo_antes = _rastro[0].guiava
	_preso_ate = agora + RUMO_PRESO


## Tudo o que o dedo percorreu nos últimos segundos, indo e voltando.
func _percorreu(segundos: float) -> float:
	var desde: float = _rastro[-1].quando - segundos
	var soma := 0.0
	for i in range(1, _rastro.size()):
		if _rastro[i].quando >= desde:
			soma += _rastro[i].onde.distance_to(_rastro[i - 1].onde)
	return soma


## O mesmo dedo guia e dá o tranco: enquanto ele corre, vale o rumo de antes.
func _guiar() -> Vector2:
	var agora := _agora()
	if gesto != Vector2.ZERO and agora > _gesto_ate:
		gesto = Vector2.ZERO
	if _puxando == SEM_DEDO:
		return _arrasto
	# Dedo parado não manda evento, mas também conta tempo.
	_anotar(_onde)
	if com_ataque:
		# Na partida o tranco só pede o avanço: o rumo é sempre o do dedo, para
		# dar para fugir de repente.
		if not _armado and _percorreu(0.1) < _tranco() * 0.15:
			_armado = true
			_rastro.clear()
			_anotar(_onde)
		return _arrasto
	if not _armado:
		var sossegou := _percorreu(0.1) < _tranco() * 0.15
		if not sossegou and agora < _preso_ate:
			return _rumo_antes
		if _preso_ate > 0.0 and _puxando == _dedo:
			# Daqui em diante, onde o dedo parou é o rumo que ele já tinha.
			_arrasto = _rumo_antes
			_ancora = _onde - _rumo_antes * CURSO
		_preso_ate = 0.0
		if sossegou:
			_armado = true
			_rastro.clear()
			_anotar(_onde)
		return _arrasto
	# Rápido demais para ser guia: espera um instante para ver se vira tranco.
	if _percorreu(0.08) < _tranco() * 0.35:
		_correndo_desde = -1.0
		return _arrasto
	if _correndo_desde < 0.0:
		_correndo_desde = agora
		_rumo_antes = _rastro[0].guiava
	return _rumo_antes if agora - _correndo_desde < TRANCO_TEMPO else _arrasto


static func _veio_do_toque(evento: InputEvent) -> bool:
	return evento.device == InputEvent.DEVICE_ID_EMULATION


static func _eixo(menos: Key, menos_seta: Key, mais: Key, mais_seta: Key) -> float:
	return float(Input.is_physical_key_pressed(mais) or Input.is_physical_key_pressed(mais_seta)) \
		- float(Input.is_physical_key_pressed(menos) or Input.is_physical_key_pressed(menos_seta))
