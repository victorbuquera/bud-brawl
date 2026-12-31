class_name Mapinha
extends Control
## O bairro visto de cima, a partir de uma foto tirada da própria cidade. Serve
## de minimapa, com o Bud no meio, e de mapa inteiro, com os nomes.

const MUNDO := Rect2(-41, -41, 82, 100)
const PONTOS_POR_METRO := 8
## Metros que aparecem no minimapa.
const JANELA := 46.0
const LADO := 132.0
## O pé do minimapa é do relógio: marcas e letreiro ficam acima dele.
const RELOGIO := 18.0
const NOME_A := 7.0

var passeio: Passeio
var foto: Texture2D
var inteiro := false


## Só o cenário entra na foto: ele também mora na camada 2.
static func fotografar(onde: Node) -> SubViewport:
	var sala := SubViewport.new()
	sala.size = Vector2i(MUNDO.size * PONTOS_POR_METRO)
	sala.msaa_3d = Viewport.MSAA_4X
	sala.render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = MUNDO.size.y
	camera.cull_mask = Pecas.CAMADA_DO_MAPA
	camera.position = Vector3(MUNDO.get_center().x, 60, MUNDO.get_center().y)
	camera.rotation.x = -PI / 2
	camera.far = 100.0
	sala.add_child(camera)
	onde.add_child(sala)
	camera.make_current()
	return sala


func _area() -> Rect2:
	if not inteiro:
		return Rect2(Vector2.ZERO, size)
	var escala := minf(size.x / MUNDO.size.x, size.y / MUNDO.size.y)
	return Rect2((size - MUNDO.size * escala) * 0.5, MUNDO.size * escala)


func _pedaco() -> Rect2:
	if inteiro:
		return MUNDO
	var meio := Vector2(passeio.jogo.jogador.position.x, passeio.jogo.jogador.position.z)
	var p := (meio - Vector2.ONE * JANELA * 0.5).clamp(MUNDO.position, MUNDO.end - Vector2.ONE * JANELA)
	return Rect2(p, Vector2.ONE * JANELA)


func na_tela(ponto: Vector3) -> Vector2:
	var pedaco := _pedaco()
	var area := _area()
	return area.position + (Vector2(ponto.x, ponto.z) - pedaco.position) / pedaco.size * area.size


func _draw() -> void:
	var area := _area()
	var pedaco := _pedaco()
	draw_rect(area.grow(4), Tela.ESCURO)
	draw_texture_rect_region(foto, area, Rect2((pedaco.position - MUNDO.position) * PONTOS_POR_METRO, pedaco.size * PONTOS_POR_METRO))
	var fonte := get_theme_default_font()
	for i in passeio.vizinhos.size():
		if not passeio.vizinhos[i].visible:
			continue
		_marcar(area, passeio.vizinhos[i].position, passeio.vizinhos[i].icone, passeio.tem_novidade(i))
	for i in passeio.moradores.size():
		var quem := Passeio.MORADORES + i
		if passeio.moradores.values()[i].visible and passeio.amigo_de(quem) >= 0:
			_marcar(area, passeio.moradores.values()[i].position, Amigos.GENTE[passeio.amigo_de(quem)].icone, passeio.tem_novidade(quem))
	_marcar(area, Passeio.LAGO, preload("res://icones/peixe.svg"), false)
	_marcar(area, Bairro.meio_da_quadra(18), preload("res://icones/violao.svg"), passeio.piquenique.evento != Piquenique.Evento.NADA or range(3).any(passeio.piquenique.tem_novidade))
	_marcar_ronda(area)
	_marcar(area, Passeio.PORTA, preload("res://icones/flor.svg"), false)
	if inteiro:
		for n in Bairro.NOMES.size():
			_escrever(fonte, na_tela(Bairro.meio_da_quadra(n) + Vector3(0, 0, NOME_A)), Bairro.NOMES[n], 14, Color.WHITE)
		_escrever(fonte, na_tela(Passeio.PORTA) - Vector2(0, 18), passeio.jogo.progresso.predio.nome_loja, 15, Tela.OURO)
	var eu := na_tela(passeio.jogo.jogador.position)
	var giro := passeio.jogo.jogador.rotation.y
	var frente := Vector2(sin(giro), cos(giro))
	var t := 13.0 if inteiro else 10.0
	for par: Array in [[1.5, Tela.ESCURO], [1.0, Color.WHITE], [0.62, Tela.PERIGO]]:
		var k: float = t * par[0]
		draw_colored_polygon(PackedVector2Array([eu + frente * k, eu - frente * k * 0.7 + frente.orthogonal() * k * 0.75, eu - frente * k * 0.7 - frente.orthogonal() * k * 0.75]), par[1])
	_escrever_ronda(area, fonte)
	draw_rect(area.grow(2), Color("7a5cb5"), false, 4.0)


## O que a turma ou a antena contou: por que rua a polícia passa e daqui a quanto tempo.
func _marcar_ronda(area: Rect2) -> void:
	var v := passeio.viatura
	if passeio.jogo.progresso.sabe_da_ronda(0):
		var dentro := area.grow(-3).grow_individual(0, 0, 0, 0 if inteiro else -RELOGIO)
		var por: Array = Viatura.RUAS[v.rua].por
		for i in por.size() - 1:
			var de := na_tela(por[i])
			var ate := na_tela(por[i + 1])
			var p := de.clamp(dentro.position, dentro.end)
			var q := ate.clamp(dentro.position, dentro.end)
			# Rua fora do pedaço que aparece no minimapa não se desenha na beira.
			if (is_equal_approx(p.x, de.x) and is_equal_approx(q.x, ate.x)) or (is_equal_approx(p.y, de.y) and is_equal_approx(q.y, ate.y)):
				draw_line(p, q, Tela.ESCURO, 8.0)
				draw_dashed_line(p, q, Color("ff5d6c"), 4.0, 9.0)
		if v.visible and area.has_point(na_tela(v.position)):
			_marcar(area, v.position, preload("res://icones/viatura.svg"), true)
		elif inteiro:
			_marcar(area, (por[0] + por[1]) * 0.5, preload("res://icones/viatura.svg"), false)


func _escrever_ronda(area: Rect2, fonte: Font) -> void:
	var v := passeio.viatura
	if passeio.jogo.progresso.sabe_da_ronda(1):
		var alto := 26.0 if inteiro else 20.0
		draw_rect(Rect2(area.position, Vector2(area.size.x, alto)), Color(Tela.ESCURO, 0.85))
		_escrever(fonte, Vector2(area.get_center().x, area.position.y + alto - 6), "Polícia passando!" if v.visible else "Polícia em " + Tela._tempo(ceili(v.falta)), 18 if inteiro else 13, Color("ff9aa4"))


## No minimapa, quem está fora do pedaço só aparece, na beira, se tiver novidade.
func _marcar(area: Rect2, ponto: Vector3, icone: Texture2D, novidade: bool) -> void:
	var r := 13.0 if inteiro else 10.0
	var dentro := area.grow(-r - 2).grow_individual(0, 0, 0, 0 if inteiro else -RELOGIO)
	var p := na_tela(ponto)
	if not inteiro and not novidade and not area.has_point(p):
		return
	p = p.clamp(dentro.position, dentro.end)
	draw_circle(p, r + 2, Tela.OURO if novidade else Tela.ESCURO, true, -1, true)
	draw_circle(p, r, Color("3a2c55"), true, -1, true)
	draw_texture_rect(icone, Rect2(p - Vector2.ONE * r * 0.8, Vector2.ONE * r * 1.6), false)


func _escrever(fonte: Font, meio: Vector2, texto: String, tamanho: int, cor: Color) -> void:
	var p := meio - Vector2(fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x * 0.5, 0)
	draw_string_outline(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 6, Tela.ESCURO)
	draw_string(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
