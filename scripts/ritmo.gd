class_name Ritmo
extends Control
## A pista de notas do Parquinho, no estilo dos jogos de guitarra: a bolinha
## desce e se toca quando ela chega ao alvo. Na gangorra é uma música de duas
## pistas; no balanço, uma pista só, que quem enche é o Parquinho.

## `nota` vai de 0 (errou) a 1 (na mosca).
signal tocou(pista: int, nota: float, tom: float)
signal acabou

enum Lado { BUD, CARAMELO }

## Erro em segundos: até aqui é perfeito e até aqui ainda vale.
const NO_PONTO := 0.075
const QUASE := 0.15
## Batidas por segundo: 90 por minuto, o andamento da Cancao.
const COMPASSO := 1.5
## A colcheia atrasa um pouco, no suingue do reggae da faixa.
const SUINGUE := 0.6
## Batidas de contagem antes da primeira nota.
const CONTAGEM := 4
## Quantos segundos antes a nota aparece lá no fundo.
const ANTES := 1.7
const PARA_TRES := 85
const PARA_DUAS := 60

## Cada compasso tem quatro batidas em oito pedaços: B é a pista do Bud, C a do
## Caramelo e 2 as duas juntas. O Bud bate no chão no primeiro tempo e o
## Caramelo no terceiro, junto com a gangorra; as do meio dão impulso.
const MUSICA: Array[String] = [
	"B...C...", "B...C...", "B.B.C...", "B.B.C.C.",
	"B.B.C.C.", "B.BBC.C.", "B.B.C.CC", "B.BBC.C.",
	"B.BBC.CC", "B.CBC.BC", "B.BBC.CC", "2.B.2.C.",
]
## O acorde de cada compasso, em semitons a partir da nota do som "gema" (mi), igual
## ao de `sons/musica.py`: o que se toca entra na harmonia.
const AM: Array[int] = [-7, 0, -4, 3]
const DM: Array[int] = [-2, 5, 1, 8]
const FA: Array[int] = [-4, 5, 1, 8]
const SOL: Array[int] = [-5, -2, 1, 3]
const MI: Array[int] = [-8, -5, 0, 4]
const ACORDES: Array[Array] = [AM, AM, DM, DM, FA, SOL, AM, MI, FA, SOL, AM, AM]
## Os tons do balanço, em semitons, um atrás do outro.
const MELODIA: Array[int] = [0, 4, 7, 4, 9, 7, 4, 2, 0, 4, 7, 12]
const CORES: Array[Color] = [Color("35d6c0"), Color("ff9d3c")]
const TECLAS: Array[Array] = [[KEY_A, KEY_LEFT], [KEY_D, KEY_RIGHT]]

## Uma pista só mostra as horas de `chegam`; duas tocam a música.
var pistas := 2
## Em quantos segundos chegam as próximas notas da pista única.
var chegam: Array[float] = []
var tocando := false
var cancao := Cancao.new()
## A batida de agora; negativa é a contagem.
var batida := 0.0
var seguidas := 0
var maior := 0
## Espaço que os botões de baixo ocupam.
var embaixo := 0.0
## { batida, pista, tom, nota }; `nota` negativa ainda não passou.
var _notas: Array[Dictionary] = []
var _fim := 0.0
var _marcas: Array[Dictionary] = []
var _brilho: Array[float] = [0.0, 0.0]
var _dito := ""
var _dito_cor := Color.WHITE
var _dito_ha := 9.0
## Uma explicação curta por cima da pista.
var _legenda := ""
var _legenda_falta := 0.0
var _fonte: Font
var _sair: Button


func _init(tema: Theme, ao_sair: Callable) -> void:
	theme = tema
	_fonte = tema.default_font
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	add_child(cancao)
	_sair = Loja._botao("Parar", ao_sair)
	_sair.size = Vector2(118, 52)
	add_child(_sair)


static func compor() -> Array[Dictionary]:
	var notas: Array[Dictionary] = []
	for c in MUSICA.size():
		var neste := 0
		for i in 8:
			var o_que := MUSICA[c][i]
			for lado in 2:
				if o_que == "2" or o_que == "BC"[lado]:
					notas.append({ "batida": c * 4 + i / 2 + (SUINGUE if i % 2 else 0.0), "pista": lado, "tom": pow(2.0, ACORDES[c][neste % 4] / 12.0), "nota": -1.0 })
					neste += 1
	return notas


func comecar_musica() -> void:
	pistas = 2
	_notas = compor()
	_fim = MUSICA.size() * 4.0 + 3.0
	batida = -float(CONTAGEM)
	tocando = true
	cancao.comecar()
	_zerar()
	_sair.show()
	show()


## A pista única do balanço.
func comecar_solo() -> void:
	pistas = 1
	tocando = false
	_notas.clear()
	chegam.clear()
	_zerar()
	_sair.hide()
	show()


func _zerar() -> void:
	seguidas = 0
	maior = 0
	_marcas.clear()
	_brilho.fill(0.0)
	_dito_ha = 9.0
	_legenda_falta = 0.0


func explicar(texto: String, segundos := 5.0) -> void:
	_legenda = texto
	_legenda_falta = segundos


func terminar() -> void:
	tocando = false
	cancao.parar()
	hide()


## De 0 a 100.
func acerto() -> int:
	if _notas.is_empty():
		return 0
	var soma := 0.0
	for n in _notas:
		soma += maxf(0.0, n.nota)
	return roundi(soma * 100.0 / _notas.size())


static func estrelas(quanto: int) -> int:
	return 3 if quanto >= PARA_TRES else 2 if quanto >= PARA_DUAS else 1


static func julgar(erro: float) -> float:
	return 1.0 if absf(erro) <= NO_PONTO else 0.6 if absf(erro) <= QUASE else 0.0


func avancar(dt: float) -> void:
	if not visible:
		return
	_dito_ha += dt
	_legenda_falta -= dt
	for i in 2:
		_brilho[i] = maxf(0.0, _brilho[i] - dt * 5.0)
	for i in range(_marcas.size() - 1, -1, -1):
		_marcas[i].idade += dt
		if _marcas[i].idade > 0.4:
			_marcas.remove_at(i)
	if tocando:
		batida += COMPASSO * dt
		batida += cancao.acertar(batida + CONTAGEM, dt)
		for n in _notas:
			if n.nota < 0.0 and (batida - n.batida) / COMPASSO > QUASE:
				n.nota = 0.0
				dizer(0.0, n.pista)
				tocou.emit(n.pista, 0.0, n.tom)
		if batida >= _fim:
			tocando = false
			acabou.emit()
	_sair.position = Vector2(size.x - _sair.size.x - 12.0, 72.0)
	queue_redraw()


## Toca a pista: vale a nota mais perto que ainda não passou.
func tocar(pista: int) -> void:
	if not tocando:
		return
	_brilho[pista] = 1.0
	var qual := {}
	var erro := QUASE
	for n in _notas:
		var e: float = absf(n.batida - batida) / COMPASSO
		if n.pista == pista and n.nota < 0.0 and e <= erro:
			qual = n
			erro = e
	if qual.is_empty():
		# Toque à toa só perde a sequência.
		if batida > -0.5:
			seguidas = 0
			if _dito_ha > 0.25:
				_dito = "Fora do ritmo!"
				_dito_cor = Tela.PERIGO
				_dito_ha = 0.0
		return
	qual.nota = julgar(erro)
	dizer(qual.nota, pista)
	tocou.emit(pista, qual.nota, qual.tom)


## Mostra o resultado de um toque e conta a sequência.
func dizer(nota: float, pista := 0) -> void:
	seguidas = seguidas + 1 if nota > 0.0 else 0
	maior = maxi(maior, seguidas)
	_dito = "Perfeito!" if nota >= 1.0 else "Boa!" if nota > 0.0 else "Ih!"
	_dito_cor = Tela.VERDE if nota >= 1.0 else Tela.OURO if nota > 0.0 else Tela.PERIGO
	_dito_ha = 0.0
	_brilho[pista] = 1.0 if nota > 0.0 else 0.0
	_marcas.append({ "pista": pista, "cor": _dito_cor, "idade": 0.0 })


## Vem antes de todo mundo: aqui A e D são notas, não passos.
func _input(evento: InputEvent) -> void:
	if not visible or not tocando or pistas != 2 or not is_visible_in_tree():
		return
	if evento is InputEventKey:
		for lado in 2:
			if evento.physical_keycode in TECLAS[lado]:
				get_viewport().set_input_as_handled()
				if evento.pressed and not evento.echo:
					tocar(lado)
	elif evento is InputEventScreenTouch and evento.pressed:
		_dedo(evento.position)
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT and not Controle._veio_do_toque(evento):
		_dedo(evento.position)


## A metade de baixo da tela é dos polegares: um de cada lado.
func _dedo(onde: Vector2) -> void:
	if onde.y < size.y * 0.5 or _sair.get_global_rect().grow(8).has_point(onde):
		return
	get_viewport().set_input_as_handled()
	tocar(0 if onde.x < size.x * 0.5 else 1)


# --- Desenho

func _alto() -> float:
	return size.y * (0.4 if pistas == 2 else 0.22)


func _raio() -> float:
	return clampf(size.y * 0.05, 34.0, 46.0) * (1.0 if pistas == 2 else 0.8)


func _vao() -> float:
	return _raio() * 1.35 if pistas == 2 else 0.0


## Onde a nota está quando faltam `falta` segundos: x, y e tamanho. No fundo
## ela anda pouco e perto do alvo dispara, como numa estrada.
func _ponto(pista: int, falta: float) -> Vector3:
	var longe := 1.0 / (1.0 + 1.9)
	var s := 1.0 / maxf(0.35, 1.0 + 1.9 * falta / ANTES)
	var alvo := size.y - embaixo - _raio() * 1.5
	var y := lerpf(alvo - _alto(), alvo, (s - longe) / (1.0 - longe))
	return Vector3(size.x * 0.5 + (pista * 2 - 1) * _vao() * s, y, s)


func _canto(lado: float, falta: float) -> Vector2:
	var p := _ponto(0, falta)
	return Vector2(size.x * 0.5 + lado * (_vao() + _raio() * 1.35) * p.z, p.y)


func _escrever(texto: String, onde: Vector2, tamanho: int, cor: Color) -> void:
	var largo := _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var p := onde + Vector2(-largo * 0.5, tamanho * 0.35)
	draw_string_outline(_fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, maxi(6, tamanho / 4), Color(Tela.ESCURO, cor.a))
	draw_string(_fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)


func _draw() -> void:
	# No balanço ela para antes dos botões.
	var passou := -0.22 if pistas == 2 else -0.09
	var some := Color(Tela.FUNDO, 0.0)
	var chao := Color(Tela.FUNDO, 0.88)
	for i in 8:
		# O fundo da estrada some aos poucos.
		var a := lerpf(ANTES, passou, i / 8.0)
		var b := lerpf(ANTES, passou, (i + 1) / 8.0)
		var ca := some.lerp(chao, clampf(i / 3.0, 0.0, 1.0))
		var cb := some.lerp(chao, clampf((i + 1) / 3.0, 0.0, 1.0))
		draw_polygon(PackedVector2Array([_canto(-1, a), _canto(1, a), _canto(1, b), _canto(-1, b)]), PackedColorArray([ca, ca, cb, cb]))
		for lado: float in [-1.0, 1.0]:
			draw_line(_canto(lado, a), _canto(lado, b), Color(Tela.OURO, cb.a), 4.0, true)
	if tocando:
		for k in range(ceili(batida), ceili(batida) + 6):
			var falta := (k - batida) / COMPASSO
			if falta < ANTES:
				draw_line(_canto(-1, falta), _canto(1, falta), Color(1, 1, 1, 0.3 * (1.0 - falta / ANTES)), 3.0 if k % 4 == 0 else 1.5, true)
	for i in pistas:
		var p := _ponto(i if pistas == 2 else 0, 0.0)
		var onde := Vector2(p.x if pistas == 2 else size.x * 0.5, p.y)
		var cor := CORES[i] if pistas == 2 else Tela.OURO
		draw_line(onde, Vector2(_ponto(i, ANTES).x, _ponto(i, ANTES).y), Color(cor, 0.22), 5.0, true)
		draw_circle(onde, _raio() + 5.0, Tela.ESCURO, true, -1.0, true)
		draw_circle(onde, _raio(), cor.darkened(0.62).lerp(cor, _brilho[i] * 0.8), true, -1.0, true)
		draw_arc(onde, _raio() - 3.0, 0.0, TAU, 40, cor, 6.0, true)
		if pistas == 2 and not OS.has_feature("mobile"):
			_escrever("AD"[i], onde, 26, Color(1, 1, 1, 0.75))
	if pistas == 2:
		for k in range(_notas.size() - 1, -1, -1):
			var n := _notas[k]
			if n.nota <= 0.0:
				_bolinha(n.pista, (n.batida - batida) / COMPASSO, CORES[n.pista], n.nota == 0.0)
	else:
		for falta in chegam:
			_bolinha(0, falta, Tela.OURO, false)
	for m in _marcas:
		var k: float = m.idade / 0.4
		var p := _ponto(m.pista, 0.0)
		draw_arc(Vector2(p.x if pistas == 2 else size.x * 0.5, p.y), _raio() * (1.0 + 0.9 * k), 0.0, TAU, 36, Color(m.cor, 1.0 - k), 9.0 * (1.0 - k) + 2.0, true)
	var topo := _ponto(0, ANTES).y
	if tocando and batida < 0.0:
		var falta := ceili(-batida)
		var bate := 1.0 - fposmod(-batida, 1.0)
		_escrever(str(falta) if falta > 0 else "Já!", Vector2(size.x * 0.5, topo + _alto() * 0.42), int(92 - 34 * bate), Color(Tela.OURO, 1.0 - 0.4 * bate))
	elif _dito_ha < 0.6:
		var pula := sin(clampf(_dito_ha / 0.18, 0.0, 1.0) * PI) * 8.0
		_escrever(_dito, Vector2(size.x * 0.5, topo - 8.0 - pula), 32, Color(_dito_cor, clampf((0.6 - _dito_ha) * 5.0, 0.0, 1.0)))
	if seguidas >= 4:
		_escrever("%d seguidas" % seguidas, Vector2(size.x * 0.5, topo - 44.0), 22, Color.WHITE)
	if _legenda_falta > 0.0:
		var linhas := _legenda.split("\n")
		for i in linhas.size():
			_escrever(linhas[i], Vector2(size.x * 0.5, topo - 78.0 - 30.0 * (linhas.size() - 1 - i)), 23, Color(1, 1, 1, minf(1.0, _legenda_falta * 2.0)))


func _bolinha(pista: int, falta: float, cor: Color, perdida: bool) -> void:
	if falta > ANTES or falta < -0.22:
		return
	var p := _ponto(pista, falta)
	var onde := Vector2(p.x if pistas == 2 else size.x * 0.5, p.y)
	var clara := clampf((ANTES - falta) * 4.0, 0.0, 1.0) * (0.35 if perdida else 1.0)
	var r := _raio() * 0.78 * p.z
	draw_circle(onde + Vector2(0, r * 0.22), r * 1.12, Color(Tela.ESCURO, clara), true, -1.0, true)
	draw_circle(onde, r, Color(cor if not perdida else Tela.PERIGO, clara), true, -1.0, true)
	draw_circle(onde - Vector2(0, r * 0.12), r * 0.55, Color(cor.lightened(0.55), clara), true, -1.0, true)
