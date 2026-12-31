class_name Casa
extends Control
## Quadradinho com o ícone da arma e uma bolinha por nível.

var icone: Texture2D
var nivel := 0
var maximo := 0
## Mostra a próxima bolinha em destaque, como prévia da evolução.
var previa := false
## Só o ícone e as bolinhas, para quem já tem um fundo próprio.
var sem_caixa := false
## Borda e seta azuis: o clima está ajudando esta arma.
var em_alta := false
## Está no plano do Bolador e ainda não veio: só a silhueta, tracejada.
var falta := false


func _init(novo_icone: Texture2D, novo_nivel: int, novo_maximo: int, lado: float, com_previa := false) -> void:
	icone = novo_icone
	nivel = novo_nivel
	maximo = novo_maximo
	previa = com_previa
	custom_minimum_size = Vector2(lado, lado)
	size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _draw() -> void:
	var lado := custom_minimum_size.x
	if falta:
		draw_style_box(Tela.caixa(Color("2a1d42", 0.55), Color.TRANSPARENT, 0, int(lado * 0.2)), Rect2(0, 0, lado, lado))
		for canto: Array in [[Vector2(3, 3), Vector2(lado - 3, 3)], [Vector2(lado - 3, 3), Vector2(lado - 3, lado - 3)], [Vector2(lado - 3, lado - 3), Vector2(3, lado - 3)], [Vector2(3, lado - 3), Vector2(3, 3)]]:
			draw_dashed_line(canto[0], canto[1], Color(Tela.OURO, 0.8), 2.5, lado * 0.13)
		draw_texture_rect(icone, Rect2(lado * 0.17, lado * 0.17, lado * 0.66, lado * 0.66), false, Color(1, 1, 1, 0.42))
		return
	var cheia := nivel >= maximo and not previa
	if not sem_caixa:
		draw_style_box(Tela.caixa(Color("1f3f5e" if em_alta else "2a1d42", 0.92), Tela.AZUL if em_alta else Tela.OURO if cheia else Color("7a5cb5"), 3, int(lado * 0.2)), Rect2(0, 0, lado, lado))
	var bolinhas := maximo > 0
	var margem := lado * 0.1
	var desenho := lado - margem * 2.0 - (lado * 0.1 if bolinhas else 0.0)
	draw_texture_rect(icone, Rect2((lado - desenho) * 0.5, margem, desenho, desenho), false)
	if em_alta:
		var p := Vector2(lado * 0.8, lado * 0.2)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -0.17) * lado, p + Vector2(0.17, 0.08) * lado, p + Vector2(-0.17, 0.08) * lado]), Tela.AZUL)
	if not bolinhas:
		return
	var passo := minf(lado * 0.155, lado * 0.86 / (maximo + 1))
	for i in maximo + 1:
		var centro := Vector2(lado * 0.5 + (i - maximo * 0.5) * passo, lado * 0.88)
		var cor := Color("5b4488")
		if i <= nivel:
			cor = Tela.OURO if cheia else Tela.VERDE
		elif previa and i == nivel + 1:
			cor = Tela.OURO
		# Uma textura só para todas: cada draw_circle seria um desenho a mais na placa.
		draw_texture_rect(preload("res://icones/bolinha.svg"), Rect2(centro - Vector2.ONE * passo * 0.46, Vector2.ONE * passo * 0.92), false, cor)
