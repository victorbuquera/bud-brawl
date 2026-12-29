class_name ControleToque
extends Node

const ZONA_MORTA := 6.0
const CURSO := 46.0

var direcao := Vector2.ZERO
var _dedo := -1
var _ancora := Vector2.ZERO


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		if evento.pressed and _dedo == -1:
			_dedo = evento.index
			_ancora = evento.position
			direcao = Vector2.ZERO
		elif not evento.pressed and evento.index == _dedo:
			soltar()
	elif evento is InputEventScreenDrag and evento.index == _dedo:
		var desvio: Vector2 = evento.position - _ancora
		var distancia := desvio.length()
		if distancia > CURSO:
			# A âncora segue o dedo para que inverter a direção responda na hora.
			_ancora = evento.position - desvio / distancia * CURSO
		if distancia >= ZONA_MORTA:
			direcao = desvio / distancia


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_APPLICATION_FOCUS_OUT or aviso == NOTIFICATION_APPLICATION_PAUSED:
		soltar()


func soltar() -> void:
	_dedo = -1
	direcao = Vector2.ZERO
