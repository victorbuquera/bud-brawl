class_name Pista
extends RefCounted
## A física do skate na pista: rampas que gastam e devolvem embalo, voo na
## borda com volta, ollie no dash e corrimões para deslizar.
## Na rampa, a parte do `embalo` que aponta para cima dela corre ao longo da
## curva; por isso anda menos no chão do que o número diz.

const MEIO := Vector2(-30, 17)
## Tudo daqui de dentro é da pista; coordenadas sempre a partir do meio.
const AREA := Rect2(-4.9, -6.1, 9.8, 14.0)
const GRAVIDADE := 18.0
const OLLIE := 6.5
const DEGRAU := 0.2

## O bowl em U, aberto para o sul: chão reto até o pé, curva até o lábio.
const PE := Vector2(2.4, -4.0)
const LARGO := 2.0
const BOCA := 0.0
const ALTO := 1.4
const CURVA := (LARGO * LARGO + ALTO * ALTO) / (2.0 * ALTO)
## A pirâmide de topo chato, para voar por cima.
const PIRAMIDE := Rect2(-1.8, 1.7, 4.6, 3.8)
const PIRAMIDE_ALTO := 0.7
const PIRAMIDE_RAMPA := 1.2
## O caixote de concreto, que se desliza na quina.
const CAIXOTE := Rect2(-4.4, 1.0, 0.8, 4.6)
const CAIXOTE_ALTO := 0.42
## A rampinha que joga no corrimão comprido: sobe de leste para oeste.
const LANCADOR := Rect2(2.7, 6.3, 1.4, 1.2)
const LANCADOR_ALTO := 0.55
## Cada corrimão: meio, metade do comprimento, se corre de norte a sul, altura.
const TRILHOS: Array[Array] = [
	[Vector2(-1.2, 6.9), 2.3, false, 0.42],
	[Vector2(-3.62, 3.3), 2.3, true, CAIXOTE_ALTO],
]
enum Manobra { OLLIE, FLIP, HEEL, SHOVE }
const NOMES: Array[String] = ["Ollie", "Kickflip", "Heelflip", "Shove-it"]
## Para que lado da tela vai o tranco do dedo de cada manobra.
const GESTOS := { Vector2.UP: Manobra.OLLIE, Vector2.LEFT: Manobra.FLIP, Vector2.RIGHT: Manobra.HEEL, Vector2.DOWN: Manobra.SHOVE }
const VIRADA := 0.42

var jogo: Principal
var y := 0.0
var no_ar := false
var no_trilho := false
## Para onde o chão empurra, já suavizado: em pé no plano, deitado na rampa.
var normal := Vector3.UP
## Subiu reto pela borda: gira no ar e desce de volta na mesma rampa.
var voltando := false
## Só para a animação: a manobra do ollie e quanto dela já passou (0 a 1).
var manobra := Manobra.OLLIE
var virada := 1.0
var _dura := VIRADA
## Saiu do chão fora da pista, com o gesto: lá o dash é o pulo de obstáculo.
var _na_rua := false
## Este voo é do dash, o único que pode passar por cima do lábio do bowl.
var _no_dash := false
## No corrimão, a prancha vai atravessada em uma descida sim, outra não.
var atravessado := false
## Força da última batida no chão, que o boneco gasta dobrando os joelhos.
var baque := 0.0
var _trilho := TRILHOS[0]
var _sobe := 0.0
var _giro := 0.0
var _no_ar_ha := 0.0
var _voo := 1.0
var _faisca := 0.0


func _init(principal: Principal) -> void:
	jogo = principal


func parar() -> void:
	y = 0.0
	no_ar = false
	no_trilho = false
	voltando = false
	_na_rua = false
	_no_dash = false
	normal = Vector3.UP
	virada = 1.0
	baque = 0.0


## Quanto já entrou na curva do bowl, e para que lado ela sobe.
static func _no_bowl(p: Vector2) -> Vector2:
	if p.y > BOCA:
		return Vector2.ZERO
	return Vector2(maxf(absf(p.x) - PE.x, 0.0) * signf(p.x), minf(p.y - PE.y, 0.0))


static func altura(p: Vector2) -> float:
	var s := _no_bowl(p).length()
	if s > 0.0:
		return CURVA - sqrt(CURVA * CURVA - s * s) if s <= LARGO else 0.0
	if PIRAMIDE.has_point(p):
		return minf(_da_beira(p) / PIRAMIDE_RAMPA, 1.0) * PIRAMIDE_ALTO
	if CAIXOTE.has_point(p):
		return CAIXOTE_ALTO
	if LANCADOR.has_point(p):
		return (LANCADOR.end.x - p.x) / LANCADOR.size.x * LANCADOR_ALTO
	return 0.0


static func _da_beira(p: Vector2) -> float:
	var d := (p - PIRAMIDE.get_center()).abs()
	return minf(PIRAMIDE.size.x * 0.5 - d.x, PIRAMIDE.size.y * 0.5 - d.y)


## Para onde o chão sobe, com o tamanho igual ao quanto ele sobe por metro.
static func subida(p: Vector2) -> Vector2:
	var b := _no_bowl(p)
	var s := b.length()
	if s > 0.0:
		return b / s * (s / sqrt(CURVA * CURVA - s * s)) if s <= LARGO else Vector2.ZERO
	if PIRAMIDE.has_point(p):
		if _da_beira(p) >= PIRAMIDE_RAMPA:
			return Vector2.ZERO
		var d := p - PIRAMIDE.get_center()
		var de_lado := PIRAMIDE.size.x * 0.5 - absf(d.x) < PIRAMIDE.size.y * 0.5 - absf(d.y)
		return (Vector2(-signf(d.x), 0) if de_lado else Vector2(0, -signf(d.y))) * PIRAMIDE_ALTO / PIRAMIDE_RAMPA
	if LANCADOR.has_point(p):
		return Vector2(-LANCADOR_ALTO / LANCADOR.size.x, 0)
	return Vector2.ZERO


## Altura do chão da pista neste ponto do mundo, para a sombra.
static func chao_em(p: Vector2) -> float:
	return altura(p - MEIO)


func _aqui() -> Vector2:
	return jogo.jogador.plano() - MEIO


## O que as rodas estão tocando: rampa, cano ou, vazio, o chão de sempre.
func chao() -> String:
	return "metal" if no_trilho else "rampa" if altura(_aqui()) > 0.0 else ""


## A pista só manda no skate; a pé, rampa é parede.
func cuida() -> bool:
	var j := jogo.jogador
	return j.skate.visible and not j.pulando and (no_ar or no_trilho or AREA.has_point(_aqui()))


func avancar(dt: float, direcao: Vector2) -> void:
	if not no_ar and not no_trilho:
		y = altura(_aqui())
	var passos := maxi(1, ceili(dt * 120.0))
	for i in passos:
		_passo(dt / passos, direcao)
	var g := Vector2.ZERO if no_trilho or (no_ar and not voltando) else subida(_aqui())
	normal = normal.lerp(Vector3(-g.x, 1.0, -g.y).normalized(), 1.0 - exp(-16.0 * dt)).normalized()
	virada = minf(1.0, virada + dt / _dura)
	baque = maxf(0.0, baque - dt * 4.0)
	if voltando:
		jogo.jogador.rotation.y = _giro + PI * smoothstep(0.0, 1.0, _no_ar_ha / _voo)


## O dash na pista: do chão, da rampa, do corrimão ou no meio do voo.
func ollie() -> bool:
	var j := jogo.jogador
	if _na_rua and not AREA.has_point(_aqui()):
		j.aterrar(y)
		parar()
	if not cuida():
		return false
	j.esquivando = 0.0
	if no_ar:
		_sobe = maxf(_sobe, 3.5)
		j.embalo = j.embalo.limit_length(6.0)
		voltando = false
	else:
		_estalar()
	_no_dash = true
	_virar((manobra + 1) % Manobra.size() as Manobra, VIRADA)
	return true


## O gesto do dedo, na pista ou em qualquer rua. No ar ele não ganha altura: só
## vira se der tempo antes do chão. Falso se ainda não dá.
func manobrar(rumo: Vector2) -> bool:
	var j := jogo.jogador
	if not j.skate.visible or j.pulando or j.esquivando > 0.0 or (no_ar and virada < 1.0):
		return false
	var dura := VIRADA
	if no_ar:
		var falta := (_sobe + sqrt(maxf(0.0, _sobe * _sobe + 2.0 * GRAVIDADE * (y - altura(_aqui()))))) / GRAVIDADE
		if falta < 0.3:
			return false
		dura = minf(VIRADA, falta * 0.9)
	else:
		_na_rua = not no_trilho and not AREA.has_point(_aqui())
		_estalar()
	_virar(GESTOS[rumo], dura)
	return true


## Bate o rabo da prancha e sai do chão, sem mexer no rumo nem no embalo.
func _estalar() -> void:
	var g := Vector2.ZERO if no_trilho else subida(_aqui())
	y = maxf(altura(_aqui()), y) + 0.05
	_sobe = OLLIE + maxf(0.0, jogo.jogador.embalo.dot(g.normalized()) * sin(atan(g.length())))
	_achatar(g)
	no_ar = true
	no_trilho = false
	voltando = false
	_no_dash = false


func _virar(qual: Manobra, dura: float) -> void:
	manobra = qual
	virada = 0.0
	_dura = dura
	jogo.passeio.mostrar_manobra(NOMES[qual])
	jogo.sons.tocar("pouso", 1.5)


## Saindo do chão, o embalo deixa de correr pela rampa e vira só o andar.
func _achatar(g: Vector2) -> void:
	var n := g.normalized()
	var j := jogo.jogador
	j.embalo -= n * j.embalo.dot(n) * (1.0 - cos(atan(g.length())))


func _passo(dt: float, direcao: Vector2) -> void:
	var j := jogo.jogador
	var p := _aqui()
	if no_trilho:
		p = _deslizar(p, dt)
	elif no_ar:
		p = _voar(p, dt, direcao)
	else:
		p = _rolar(p, dt, direcao)
	var onde := p + MEIO
	# Dentro da pista quem manda é o relevo; fora, o resto da cidade continua duro.
	if not AREA.has_point(p):
		var livre := jogo.horda.afastar(onde, Jogador.RAIO)
		if livre.distance_to(onde) > 0.0005:
			var parede := (livre - onde).normalized()
			j.embalo -= parede * minf(0.0, j.embalo.dot(parede))
		onde = livre
	j.position = Vector3(clampf(onde.x, -j.limite, j.limite), 0, clampf(onde.y, -j.limite, j.limite_sul))


func _rolar(p: Vector2, dt: float, direcao: Vector2) -> Vector2:
	var j := jogo.jogador
	var g := subida(p)
	var a := atan(g.length())
	var n := g.normalized()
	# Na subida não dá para remar com o pé: vale o embalo que trouxe.
	var forca := (j.skate.arranque() if direcao != Vector2.ZERO else Skate.ROLAR) * (0.15 if a != 0.0 else 1.0)
	j.embalo = j.embalo.move_toward(direcao * j.skate.rapidez(), forca * dt)
	j.embalo -= n * GRAVIDADE * sin(a) * dt
	var ponta: Variant = _pega_o_trilho(p)
	if ponta != null:
		return _agarrar(ponta)
	var ao_longo := j.embalo.dot(n)
	var quer := p + (j.embalo - n * ao_longo * (1.0 - cos(a))) * dt
	var fora := _no_bowl(quer)
	if y > ALTO * 0.7 and fora.length() >= LARGO and ao_longo > 0.0:
		_sobe = ao_longo
		_voo = maxf(0.2, 2.0 * _sobe / GRAVIDADE)
		_no_ar_ha = 0.0
		_giro = j.rotation.y
		j.embalo -= n * ao_longo
		no_ar = true
		voltando = true
		virada = 1.0
		y = ALTO
		return _para_dentro(quer)
	p = _para_dentro(quer) if _passa_do_labio(p, quer) else _barrar(p, quer)
	var nova := altura(p)
	var depois := subida(p)
	var sobe := ao_longo * sin(a)
	# A ladeira acabou de repente e ele vinha rápido: decola.
	var crista := sobe > 1.8 and sobe - j.embalo.dot(depois.normalized()) * sin(atan(depois.length())) > 1.5
	if nova < y - 0.15 or crista:
		no_ar = true
		voltando = false
		_no_ar_ha = 0.0
		_sobe = maxf(0.0, sobe)
		_achatar(g)
	else:
		y = nova
	return p


## Estava no bowl e sairia por cima do lábio, o que só o dash pode. Pela boca,
## ao sul, sai à vontade.
static func _passa_do_labio(p: Vector2, quer: Vector2) -> bool:
	return p.y <= BOCA and _no_bowl(p).length() <= LARGO and _no_bowl(quer).length() > LARGO


## Puxa o ponto para um dedo antes do lábio do bowl.
func _para_dentro(p: Vector2) -> Vector2:
	var fora := _no_bowl(p)
	return p - fora + fora.limit_length(LARGO - 0.03)


func _voar(p: Vector2, dt: float, direcao: Vector2) -> Vector2:
	var j := jogo.jogador
	_no_ar_ha += dt
	_sobe -= GRAVIDADE * dt
	y += _sobe * dt
	if not voltando:
		j.embalo += direcao * 3.0 * dt
	var quer := p + j.embalo * dt
	if not voltando and not _no_dash and _passa_do_labio(p, quer):
		_voltar_do_labio(_no_bowl(quer).normalized())
	p = _barrar(p, quer)
	if voltando:
		p = _para_dentro(p)
	if _sobe <= 0.0:
		for t in TRILHOS:
			var d := _no_trilho_de(t, p)
			var v := _no_trilho_de(t, t[0] + j.embalo)
			if y > t[3] - 0.22 and y < t[3] + 0.3 and absf(d.x) < t[1] and absf(d.y) < 0.55 and absf(v.x) > maxf(1.5, absf(v.y)):
				_trilho = t
				return _agarrar(_do_trilho(t, d.x))
	var chao := altura(p)
	if y <= chao and _sobe <= 0.0:
		var g := subida(p)
		var a := atan(g.length())
		var n := g.normalized()
		var antes := j.embalo.dot(n)
		j.embalo = (j.embalo + n * (antes * cos(a) + _sobe * sin(a) - antes)) * 0.96
		# Na rampa em pé ele encaixa na curva; no plano, bate.
		baque = clampf(-_sobe * cos(a) / 9.0, 0.15, 1.0)
		jogo.sons.tocar("pouso", 1.0, clampf(-12.0 - _sobe * 1.4, -12.0, 0.0))
		jogo.fagulhas.estourar(j.position + Vector3.UP * (chao + 0.1), 5, Fagulhas.POEIRA, 1.8, 0.12, 0.35)
		y = chao
		no_ar = false
		voltando = false
		_na_rua = false
		_no_dash = false
	return p


## Manobra por gesto que ia passar do lábio: perde o rumo para fora, sobe reto e gira
## para descer de volta, como no voo da borda.
func _voltar_do_labio(fora: Vector2) -> void:
	var j := jogo.jogador
	j.embalo -= fora * maxf(0.0, j.embalo.dot(fora))
	voltando = true
	_giro = j.rotation.y
	_no_ar_ha = 0.0
	_voo = maxf(0.2, (_sobe + sqrt(maxf(0.0, _sobe * _sobe + 2.0 * GRAVIDADE * (y - ALTO)))) / GRAVIDADE)


## O ponto visto do corrimão: x ao longo dele, y o quanto está de lado.
static func _no_trilho_de(t: Array, p: Vector2) -> Vector2:
	var d: Vector2 = p - t[0]
	return Vector2(d.y, d.x) if t[2] else d


static func _do_trilho(t: Array, ao_longo: float) -> Vector2:
	return t[0] + (Vector2(0, ao_longo) if t[2] else Vector2(ao_longo, 0))


## Rolando no chão rumo à ponta de um corrimão, sobe nele. Nulo se não há.
func _pega_o_trilho(p: Vector2) -> Variant:
	for t in TRILHOS:
		var e := _no_trilho_de(t, t[0] + jogo.jogador.embalo)
		var d := _no_trilho_de(t, p)
		var antes: float = -d.x * signf(e.x) - t[1]
		if y < 0.1 and absf(e.x) > 3.0 and absf(e.x) > absf(e.y) * 1.5 and absf(d.y) < 0.4 and antes > -0.1 and antes < 0.8:
			_trilho = t
			return _do_trilho(t, -signf(e.x) * t[1])
	return null


func _agarrar(p: Vector2) -> Vector2:
	no_trilho = true
	no_ar = false
	voltando = false
	virada = 1.0
	atravessado = not atravessado
	baque = 0.5
	y = _trilho[3]
	var e := jogo.jogador.embalo
	jogo.jogador.embalo = Vector2(0, e.y) if _trilho[2] else Vector2(e.x, 0)
	jogo.sons.tocar("pouso", 1.7, -4.0)
	return p


func _deslizar(p: Vector2, dt: float) -> Vector2:
	var j := jogo.jogador
	j.embalo = j.embalo.move_toward(Vector2.ZERO, 1.5 * dt)
	p += j.embalo * dt
	_faisca -= dt
	if _faisca <= 0.0:
		_faisca = 0.05
		jogo.fagulhas.estourar(j.position + Vector3.UP * y, 2, Fagulhas.OURO, 2.4, 0.09, 0.3)
	var d := _no_trilho_de(_trilho, p)
	var v := _no_trilho_de(_trilho, _trilho[0] + j.embalo)
	var acabou: bool = absf(d.x) > _trilho[1] and d.x * v.x > 0.0
	if acabou or absf(v.x) < 0.4:
		no_trilho = false
		no_ar = true
		_no_ar_ha = 0.0
		_sobe = 2.2
		if not acabou:
			j.embalo += Vector2(2, 0) if _trilho[2] else Vector2(0, 2)
	return p


## Degrau mais alto que o skate é parede: raspa por um dos eixos ou para.
func _barrar(p: Vector2, quer: Vector2) -> Vector2:
	var teto := y + DEGRAU
	if altura(quer) <= teto:
		return quer
	var j := jogo.jogador
	if altura(Vector2(p.x, quer.y)) <= teto:
		j.embalo.x = 0.0
		return Vector2(p.x, quer.y)
	if altura(Vector2(quer.x, p.y)) <= teto:
		j.embalo.y = 0.0
		return Vector2(quer.x, p.y)
	j.embalo = Vector2.ZERO
	return p
