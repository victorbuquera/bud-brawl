class_name BotaoEsquiva
extends Control
## Mostra a recarga da esquiva. O toque quem lê é o Controle: um Button só
## responde ao primeiro dedo, que está ocupado andando.

const LADO := 96.0

var icone: Texture2D = preload("res://icones/esquiva.svg")
var legenda := ""
var lado := LADO:
	set(novo):
		lado = novo
		custom_minimum_size = Vector2(lado, lado)
## Aceso em dourado, para os Mil Cortes prontos.
var aceso := false:
	set(novo):
		if novo != aceso:
			aceso = novo
			queue_redraw()
var parte := 1.0:
	set(nova):
		if nova != parte:
			parte = nova
			queue_redraw()
## Com mais de uma esquiva guardada, uma bolinha para cada.
var cabem := 1
var prontas := 0:
	set(nova):
		if nova != prontas:
			prontas = nova
			queue_redraw()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(LADO, LADO)


func _draw() -> void:
	var meio := size * 0.5
	var pronta := parte >= 1.0 or prontas > 0
	draw_circle(meio, lado * 0.5, Tela.ESCURO, true, -1, true)
	draw_circle(meio, lado * 0.5 - 4, Tela.OURO if aceso else Tela.FUNDO, true, -1, true)
	draw_arc(meio, lado * 0.5 - 7, -PI * 0.5, -PI * 0.5 + TAU * parte, 40, Tela.VERDE if pronta else Color("7a5cb5"), 6, true)
	draw_texture_rect(icone, Rect2(meio - Vector2.ONE * lado * 0.31, Vector2.ONE * lado * 0.62), false, Color(1, 1, 1, 1.0 if pronta or legenda != "" else 0.4))
	for i in cabem if cabem > 1 else 0:
		var onde := meio + Vector2((i - (cabem - 1) * 0.5) * 17.0, 31)
		draw_circle(onde, 7, Tela.ESCURO, true, -1, true)
		draw_circle(onde, 5, Tela.OURO if i < prontas else Color("5b4590"), true, -1, true)
	if legenda != "" and not OS.has_feature("mobile"):
		draw_string_outline(get_theme_default_font(), Vector2(0, lado - 4), legenda, HORIZONTAL_ALIGNMENT_CENTER, lado, 17, 6, Tela.ESCURO)
		draw_string(get_theme_default_font(), Vector2(0, lado - 4), legenda, HORIZONTAL_ALIGNMENT_CENTER, lado, 17, Tela.OURO)
