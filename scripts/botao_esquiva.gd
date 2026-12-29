class_name BotaoEsquiva
extends Control
## Mostra a recarga da esquiva. O toque quem lê é o Controle: um Button só
## responde ao primeiro dedo, que está ocupado andando.

const LADO := 96.0

var parte := 1.0:
	set(nova):
		if nova != parte:
			parte = nova
			queue_redraw()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(LADO, LADO)


func _draw() -> void:
	var meio := size * 0.5
	var pronta := parte >= 1.0
	draw_circle(meio, LADO * 0.5, Tela.ESCURO, true, -1, true)
	draw_circle(meio, LADO * 0.5 - 4, Tela.FUNDO, true, -1, true)
	draw_arc(meio, LADO * 0.5 - 7, -PI * 0.5, -PI * 0.5 + TAU * parte, 40, Tela.VERDE if pronta else Color("7a5cb5"), 6, true)
	draw_texture_rect(preload("res://icones/esquiva.svg"), Rect2(meio - Vector2(30, 30), Vector2(60, 60)), false, Color(1, 1, 1, 1.0 if pronta else 0.4))
