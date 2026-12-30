class_name Marcas
extends Control
## O que a tela desenha preso ao mundo: vida em cima do personagem, números de
## dano e a seta da entrega.

const CORPO := 30
const MAXIMO := 30
const POR_QUADRO := 10
const DURACAO := 0.65
const VIDA := Vector2(104, 15)
const ALTURA_VIDA := 2.6
const ESCURO := Color("21182f")
## O dano de 1 aparece como 10: números maiores dão mais gosto de ver.
const ESCALA_DANO := 10.0
const OURO := Color("ffd23f")
const DURACAO_OURO := 1.3
const PERIGO := Color("ff5a4d")

var fonte: Font
var _onde := PackedVector3Array()
var _textos := PackedStringArray()
var _cores := PackedColorArray()
var _idades := PackedFloat32Array()
var _tamanhos := PackedFloat32Array()
var _larguras := PackedFloat32Array()
var _camera: Camera3D
var _jogador := Vector3.ZERO
var _vida := 1.0
var _vida_atrasada := 1.0
var _alvo: Variant = null
## Os inimigos especiais vivos: { nome, icone, onde }.
var _especiais: Array[Dictionary] = []
var _prazo := 0.0
var _ganho := 0
var _idade_ganho := 1.0
var _pulo_ganho := 0.0


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func limpar() -> void:
	for lista: Variant in [_onde, _textos, _cores, _idades, _tamanhos, _larguras]:
		lista.clear()
	_especiais.clear()
	_vida_atrasada = 1.0
	_ganho = 0
	_idade_ganho = 1.0


## Vale até a próxima chamada; quem desenha é atualizar().
func apontar(quais: Array[Dictionary]) -> void:
	_especiais = quais


func total() -> int:
	return _onde.size()


## golpes: x, z, dano e se foi fogo, em sequência.
func golpear(golpes: PackedFloat32Array) -> void:
	for i in mini(golpes.size() / 4, POR_QUADRO):
		if _onde.size() >= MAXIMO:
			_tirar(0)
		var dano := golpes[i * 4 + 2]
		_onde.append(Vector3(golpes[i * 4] + randf_range(-0.25, 0.25), 1.1, golpes[i * 4 + 1]))
		_textos.append(str(maxi(1, roundi(dano * ESCALA_DANO))))
		_cores.append(Color("ffa63d") if golpes[i * 4 + 3] > 0.0 else (Color("ffe27a") if dano >= 2.0 else Color.WHITE))
		_tamanhos.append(clampf(0.72 + dano * 0.16, 0.75, 1.3))
		_larguras.append(fonte.get_string_size(_textos[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO).x)
		_idades.append(0.0)


## Moedas pegas em seguida somam num número só, em vez de uma pilha de "+1".
func ganhar_ouro(quanto: int) -> void:
	_ganho = quanto + (_ganho if _idade_ganho < 0.7 else 0)
	_idade_ganho = 0.0
	_pulo_ganho = 1.0


func atualizar(dt: float, camera: Camera3D, jogador: Vector3, vida: float, alvo: Variant, prazo: float) -> void:
	_camera = camera
	_jogador = jogador
	_vida = vida
	_vida_atrasada = maxf(vida, _vida_atrasada - dt * 0.35)
	_alvo = alvo
	_prazo = prazo
	_idade_ganho = minf(1.0, _idade_ganho + dt / DURACAO_OURO)
	_pulo_ganho = maxf(0.0, _pulo_ganho - dt * 6.0)
	for i in range(_idades.size() - 1, -1, -1):
		_idades[i] += dt / DURACAO
		if _idades[i] >= 1.0:
			_tirar(i)
	queue_redraw()


func _tirar(i: int) -> void:
	_onde.remove_at(i)
	_textos.remove_at(i)
	_cores.remove_at(i)
	_idades.remove_at(i)
	_tamanhos.remove_at(i)
	_larguras.remove_at(i)


func _draw() -> void:
	if _camera == null:
		return
	for e in _especiais:
		_desenhar_especial(e)
	_desenhar_numeros()
	_desenhar_vida()
	if _idade_ganho < 1.0:
		_desenhar_ganho()
	if _alvo != null:
		_desenhar_seta(_alvo)


func _desenhar_numeros() -> void:
	# Todos os contornos antes de todos os miolos: alternar os dois trocaria de
	# textura a cada número e custaria dois desenhos por número.
	for contorno: bool in [true, false]:
		for i in _onde.size():
			_desenhar_numero(i, contorno)
	draw_set_transform(Vector2.ZERO)


func _desenhar_numero(i: int, contorno: bool) -> void:
	var t := _idades[i]
	var p := _camera.unproject_position(_onde[i])
	p.y -= 46.0 * (1.0 - (1.0 - t) * (1.0 - t))
	var escala := _tamanhos[i] * (1.0 + 0.6 * maxf(0.0, 1.0 - t * 6.0))
	var sumindo := clampf((1.0 - t) * 2.5, 0.0, 1.0)
	var lugar := Vector2(-_larguras[i] * 0.5, 0)
	draw_set_transform(p, 0.0, Vector2.ONE * escala)
	if contorno:
		draw_string_outline(fonte, lugar, _textos[i], HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO, 10, Color(ESCURO, sumindo))
	else:
		draw_string(fonte, lugar, _textos[i], HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO, Color(_cores[i], sumindo))


func _desenhar_vida() -> void:
	var canto := (_camera.unproject_position(_jogador + Vector3.UP * ALTURA_VIDA) - VIDA * Vector2(0.5, 1.0)).round()
	var cor := Color("5fe04f") if _vida > 0.5 else (Color("ffc42e") if _vida > 0.25 else Color("ff4545"))
	draw_rect(Rect2(canto, VIDA).grow(5), Color(1, 1, 1, 0.9))
	draw_rect(Rect2(canto, VIDA).grow(3), ESCURO)
	draw_rect(Rect2(canto, VIDA * Vector2(_vida_atrasada, 1)), Color("fff3d0"))
	draw_rect(Rect2(canto, VIDA * Vector2(_vida, 1)), cor)
	draw_rect(Rect2(canto, VIDA * Vector2(_vida, 0.35)), Color(1, 1, 1, 0.35))


func _desenhar_ganho() -> void:
	var texto := "+%d" % _ganho
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO).x
	var some := clampf((1.0 - _idade_ganho) * 3.0, 0.0, 1.0)
	var escala := minf(1.6, 1.0 + _ganho * 0.012) + 0.35 * _pulo_ganho
	var p := _camera.unproject_position(_jogador + Vector3.UP * ALTURA_VIDA) - Vector2(0, 34 + 26 * maxf(0.0, _idade_ganho - 0.6))
	draw_set_transform(p, 0.0, Vector2.ONE * escala)
	var lugar := Vector2(18 - largura * 0.5, 0)
	draw_texture_rect(preload("res://icones/ouro.svg"), Rect2(lugar + Vector2(-38, -27), Vector2(34, 34)), false, Color(1, 1, 1, some))
	draw_string_outline(fonte, lugar, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO, 11, Color(ESCURO, some))
	draw_string(fonte, lugar, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO, Color(OURO, some))
	draw_set_transform(Vector2.ZERO)


## O nome embaixo de quem está à vista; fora da tela, a carinha dele na borda.
func _desenhar_especial(e: Dictionary) -> void:
	var tela := get_viewport_rect().size
	var livre := Rect2(30, 190, tela.x - 60, tela.y - 230)
	var borda := _na_borda(e.onde, livre)
	if borda.is_empty():
		var largura := fonte.get_string_size(e.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var p := _camera.unproject_position(e.onde + Vector3(0, 0, 1.0))
		p.x = clampf(p.x, largura * 0.5 + 34, tela.x - largura * 0.5 - 18)
		var placa := Rect2(p.x - largura * 0.5 - 28, p.y, largura + 40, 28)
		draw_style_box(Tela.caixa(Color(ESCURO, 0.92), PERIGO, 2, 14), placa)
		draw_texture_rect(e.icone, Rect2(placa.position + Vector2(5, 3), Vector2(22, 22)), false)
		draw_string(fonte, placa.position + Vector2(31, 20), e.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)
		return
	var p: Vector2 = borda[0]
	var sentido: Vector2 = borda[1]
	var lado := sentido.orthogonal()
	for camada: Array in [[ESCURO, 4.0], [PERIGO, 0.0]]:
		var f: float = camada[1]
		draw_colored_polygon(PackedVector2Array([p + sentido * (32 + f * 1.6), p + sentido * (16 - f) + lado * (14 + f * 1.3), p + sentido * (16 - f) - lado * (14 + f * 1.3)]), camada[0])
		draw_circle(p, 21 + f, camada[0], true, -1, true)
	draw_circle(p, 18, Color("3a2c55"), true, -1, true)
	draw_texture_rect(e.icone, Rect2(p - Vector2(14, 14), Vector2(28, 28)), false)


func _desenhar_seta(alvo: Vector3) -> void:
	var tela := get_viewport_rect().size
	var distancia := (alvo - _jogador).length()
	var borda := _na_borda(alvo, Rect2(48, 210, tela.x - 96, tela.y - 330))
	if borda.is_empty():
		return
	var p: Vector2 = borda[0]
	var sentido: Vector2 = borda[1]
	var lado := sentido.orthogonal()
	var urgente := _prazo > 0.0 and _prazo < 10.0
	var cor := PERIGO if urgente else Color("ffd23f")
	for camada: Array in [[ESCURO, 5.0], [cor, 0.0]]:
		var f: float = camada[1]
		draw_colored_polygon(PackedVector2Array([p + sentido * (44 + f * 1.6), p + sentido * (22 - f) + lado * (17 + f * 1.3), p + sentido * (22 - f) - lado * (17 + f * 1.3)]), camada[0])
		draw_circle(p, 27 + f, camada[0], true, -1, true)
	draw_circle(p, 22, Color("3a2c55"), true, -1, true)
	draw_texture_rect(preload("res://icones/pacote.svg"), Rect2(p - Vector2(17, 18), Vector2(34, 34)), false)
	var texto := "%d m" % roundi(distancia) if _prazo <= 0.0 else "%d m  %d s" % [roundi(distancia), ceili(_prazo)]
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var lugar := Vector2(clampf(p.x - largura * 0.5, 8, tela.x - largura - 8), p.y + (52 if sentido.y < 0.5 else -38))
	draw_string_outline(fonte, lugar, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 7, ESCURO)
	draw_string(fonte, lugar, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, cor)


## Onde a reta até o alvo cruza a borda, e para que lado; vazio com o alvo à vista.
func _na_borda(alvo: Vector3, livre: Rect2) -> Array:
	var de := _camera.unproject_position(_jogador)
	var rumo := alvo - _jogador
	var distancia := rumo.length()
	if distancia < 0.1 or not _camera.is_position_behind(alvo) and livre.has_point(_camera.unproject_position(alvo)):
		return []
	# Projetar um passo curto vale também para alvos atrás da câmera.
	var sentido := (_camera.unproject_position(_jogador + rumo / distancia * 2.0) - de).normalized()
	var ate := INF
	for eixo in 2:
		if absf(sentido[eixo]) > 0.001:
			var borda := livre.end[eixo] if sentido[eixo] > 0.0 else livre.position[eixo]
			ate = minf(ate, (borda - de[eixo]) / sentido[eixo])
	return [de + sentido * maxf(ate, 0.0), sentido]
