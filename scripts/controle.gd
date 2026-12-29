class_name Controle
extends Node
## Celular: deslizar o dedo anda. PC: WASD ou setas andam, o mouse mira e o
## botão esquerdo atira. Espaço, Shift, o botão da tela ou um segundo dedo
## esquivam. O botão direito imita o dedo, para testar o toque no PC.

const ZONA_MORTA := 6.0
const CURSO := 46.0
const SEM_DEDO := -1
const DEDO_DO_MOUSE := 1000

var direcao := Vector2.ZERO
var mira := Vector2.ZERO
var atirando := false
var esquivar := false
## Onde fica o botão de esquiva na tela.
var area_esquiva := Rect2()
## O botão do skate, só na cidade.
var area_skate := Rect2()
var trocar_skate := false
## E o de guardar o estilingue.
var area_guardar := Rect2()
var guardar := false
var _arrasto := Vector2.ZERO
var _dedo := SEM_DEDO
var _ancora := Vector2.ZERO


func _input(evento: InputEvent) -> void:
	# Soltar o dedo em cima de um botão da tela não chega ao _unhandled_input.
	if evento is InputEventScreenTouch and not evento.pressed:
		_apertar(evento.index, evento.position, false)
	if evento is InputEventMouse and not _veio_do_toque(evento):
		mira = evento.position


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		if evento.pressed and area_skate.has_point(evento.position):
			trocar_skate = true
			return
		if evento.pressed and area_guardar.has_point(evento.position):
			guardar = true
			return
		var outro_dedo: bool = _dedo != SEM_DEDO and evento.index != _dedo
		if evento.pressed and (outro_dedo or area_esquiva.has_point(evento.position)):
			esquivar = true
			return
		_apertar(evento.index, evento.position, evento.pressed)
	elif evento is InputEventScreenDrag:
		# Um dedo que ficou apoiado durante a escolha volta a mandar ao se mexer.
		if _dedo == SEM_DEDO:
			_apertar(evento.index, evento.position, true)
		_mover(evento.index, evento.position)
	elif evento is InputEventMouse and not _veio_do_toque(evento):
		if evento is InputEventMouseButton:
			if evento.button_index == MOUSE_BUTTON_RIGHT:
				_apertar(DEDO_DO_MOUSE, evento.position, evento.pressed)
			elif evento.button_index == MOUSE_BUTTON_LEFT and evento.pressed:
				if area_skate.has_point(evento.position):
					trocar_skate = true
				elif area_guardar.has_point(evento.position):
					guardar = true
				elif area_esquiva.has_point(evento.position):
					esquivar = true
				else:
					atirando = true
		elif evento is InputEventMouseMotion:
			if evento.button_mask & MOUSE_BUTTON_MASK_LEFT:
				atirando = true
			_mover(DEDO_DO_MOUSE, evento.position)


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.pressed and not evento.echo and evento.physical_keycode in [KEY_SPACE, KEY_SHIFT]:
		esquivar = true


func atualizar() -> void:
	# Soltar em cima de um botão da tela não chega ao _unhandled_input.
	atirando = atirando and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if _dedo == DEDO_DO_MOUSE and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_apertar(DEDO_DO_MOUSE, Vector2.ZERO, false)
	var teclas := Vector2(
		_eixo(KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT),
		_eixo(KEY_W, KEY_UP, KEY_S, KEY_DOWN))
	direcao = teclas.normalized() if teclas != Vector2.ZERO else _arrasto


func soltar() -> void:
	_dedo = SEM_DEDO
	_arrasto = Vector2.ZERO
	direcao = Vector2.ZERO
	atirando = false
	esquivar = false
	trocar_skate = false
	guardar = false


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_APPLICATION_FOCUS_OUT or aviso == NOTIFICATION_APPLICATION_PAUSED:
		soltar()


func _apertar(dedo: int, posicao: Vector2, apertado: bool) -> void:
	if apertado and _dedo == SEM_DEDO:
		_dedo = dedo
		_ancora = posicao
		_arrasto = Vector2.ZERO
	elif not apertado and dedo == _dedo:
		_dedo = SEM_DEDO
		_arrasto = Vector2.ZERO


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


static func _veio_do_toque(evento: InputEvent) -> bool:
	return evento.device == InputEvent.DEVICE_ID_EMULATION


static func _eixo(menos: Key, menos_seta: Key, mais: Key, mais_seta: Key) -> float:
	return float(Input.is_physical_key_pressed(mais) or Input.is_physical_key_pressed(mais_seta)) \
		- float(Input.is_physical_key_pressed(menos) or Input.is_physical_key_pressed(menos_seta))
