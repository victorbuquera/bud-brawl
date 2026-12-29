class_name Aquario
extends Control
## O aquário do dispensário: quem mora nele passeia de um lado para o outro.

const VIDRO := 10.0

var moradores: Array = []
var _idade := 0.0
var _entrou := {}


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	hide()


func atualizar(p: Progresso) -> void:
	for i: int in p.cidade.aquario:
		if i not in moradores:
			_entrou[i] = _idade
	moradores = p.cidade.aquario.duplicate()
	queue_redraw()


func _process(dt: float) -> void:
	if is_visible_in_tree():
		_idade += dt
		queue_redraw()


func _draw() -> void:
	var dentro := Rect2(Vector2.ZERO, size).grow(-VIDRO)
	draw_style_box(Tela.caixa(Color("1f5f8a"), Color("a9dcf0"), 6, 20), Rect2(Vector2.ZERO, size))
	for k in 5:
		draw_rect(Rect2(dentro.position + Vector2(0, dentro.size.y * k / 5.0), Vector2(dentro.size.x, dentro.size.y / 5.0 + 1)), Color("4fb3e0").lerp(Color("1f5f8a"), k / 4.0))
	# Raios de luz que balançam.
	for k in 4:
		var x := dentro.position.x + dentro.size.x * (0.12 + 0.25 * k) + 12.0 * sin(_idade * 0.5 + k)
		draw_colored_polygon(PackedVector2Array([Vector2(x, dentro.position.y), Vector2(x + 34, dentro.position.y), Vector2(x - 10, dentro.end.y), Vector2(x - 80, dentro.end.y)]), Color(1, 1, 1, 0.06))
	var chao := dentro.end.y - 26.0
	draw_rect(Rect2(dentro.position.x, chao, dentro.size.x, 26), Color("e6cf95"))
	for k in 16:
		var x := dentro.position.x + dentro.size.x * fposmod(k * 0.618, 1.0)
		draw_circle(Vector2(x, chao + 4 + (k * 7) % 17), 4.0 + k % 4, Bairro.CORES[k % 6].darkened(0.1), true, -1.0, true)
	for k in 5:
		_alga(Vector2(dentro.position.x + dentro.size.x * [0.08, 0.2, 0.47, 0.78, 0.93][k], chao + 6), dentro.size.y * [0.5, 0.32, 0.26, 0.42, 0.56][k], k)
	var tamanho := clampf(minf(dentro.size.x / 5.0, dentro.size.y / 3.0), 54.0, 130.0)
	for n in moradores.size():
		var i: int = moradores[n]
		var ritmo := 0.16 + 0.05 * fposmod(i * 0.37, 1.0)
		var fase := _idade * ritmo + i * 0.71
		var vai := pingpong(fase, 1.0)
		var lado := 1.0 if fposmod(fase, 2.0) < 1.0 else -1.0
		var x := lerpf(dentro.position.x + tamanho * 0.7, dentro.end.x - tamanho * 0.7, vai)
		var y := lerpf(dentro.position.y + tamanho * 0.45, chao - tamanho * 0.35, fposmod(i * 0.382 + 0.1, 1.0)) + 6.0 * sin(_idade * 1.3 + i)
		# Quem acabou de chegar cai de cima.
		var ha: float = _idade - _entrou.get(i, -9.0)
		y = lerpf(-tamanho, y, smoothstep(0.0, 0.8, ha))
		Peixario.desenhar(self, i, Vector2(x, y), tamanho * (1.55 if i == 12 else 0.8 + 0.09 * Pescaria.PEIXES[i].forca), lado, sin(_idade * 7.0 + i))
	for k in 9:
		var sobe := fposmod(_idade * (0.12 + 0.02 * (k % 4)) + k * 0.31, 1.0)
		draw_arc(Vector2(dentro.position.x + dentro.size.x * [0.3, 0.62, 0.87][k % 3] + 6.0 * sin(_idade * 2.0 + k), lerpf(chao, dentro.position.y, sobe)), 3.0 + k % 3 * 1.5, 0, TAU, 12, Color(1, 1, 1, 0.55), 1.5, true)
	draw_rect(Rect2(dentro.position, Vector2(dentro.size.x, 7)), Color(1, 1, 1, 0.35))
	if moradores.is_empty():
		var fonte := get_theme_default_font()
		draw_string_outline(fonte, Vector2(0, size.y * 0.5), "Aquário vazio: vá pescar!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, 8, Tela.ESCURO)
		draw_string(fonte, Vector2(0, size.y * 0.5), "Aquário vazio: vá pescar!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color.WHITE)


## Folha de cannabis no fundo, balançando: aqui, até alga é da casa.
func _alga(pe: Vector2, alto: float, k: int) -> void:
	var antes := pe
	for i in 6:
		var t := (i + 1) / 6.0
		var aqui := pe + Vector2(sin(_idade * 1.1 + k + t * 2.0) * 9.0 * t, -alto * t)
		draw_line(antes, aqui, Color("2f8f4a"), 5.0 - 3.0 * t, true)
		if i > 0:
			for dedo in 5:
				var a := -PI / 2 + (dedo - 2) * 0.6
				var longo := alto * 0.2 * (1.0 - 0.17 * absf(dedo - 2)) * (1.15 - 0.5 * t)
				var rumo := Vector2.from_angle(a + 0.1 * sin(_idade * 1.4 + k))
				var de_lado := rumo.orthogonal() * longo * 0.13
				draw_colored_polygon(PackedVector2Array([aqui, aqui + rumo * longo * 0.5 + de_lado, aqui + rumo * longo, aqui + rumo * longo * 0.5 - de_lado]), Color("3fa85a") if (i + k) % 2 else Color("58c06a"))
		antes = aqui
