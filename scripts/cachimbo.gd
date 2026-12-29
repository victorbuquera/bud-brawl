class_name Cachimbo
extends Arma
## Dá baforadas: nuvens que ficam no chão, machucam aos poucos e deixam a
## horda lerda. O fogo explode a nuvem e o ventilador a espalha.

const NIVEIS: Array[Dictionary] = [
	{ "nuvens": 1, "intervalo": 2.8, "raio": 1.6, "dano": 0.5, "texto": "" },
	{ "nuvens": 1, "intervalo": 2.5, "raio": 2.0, "dano": 0.7, "texto": "Nuvem maior.\nCof, cof." },
	{ "nuvens": 2, "intervalo": 2.5, "raio": 2.0, "dano": 0.8, "texto": "Duas nuvens por baforada.\nO vizinho já reclamou." },
	{ "nuvens": 2, "intervalo": 2.3, "raio": 2.4, "dano": 1.3, "texto": "Maiores e bem mais fortes.\nTem nacho pedindo água." },
	{ "nuvens": 3, "intervalo": 2.1, "raio": 2.8, "dano": 1.6, "texto": "Três nuvens enormes.\nChamaram os bombeiros." },
]
const MAXIMO := 16
const DURACAO := 3.8
const ENTRE_TOSSES := 0.45
const LERDEZA := 0.7
const ALCANCE_MIRA := 8.0
const ABERTURA := 0.75
const RAPIDEZ_SOPRO := 5.5
const RAPIDEZ_PARADA := 0.25
const RAPIDEZ_VENTO := 8.0
const ALTURA := 1.05
## A nuvem recém-soprada não explode na mão do personagem.
const IDADE_PARA_ACENDER := 0.35
const FATOR_VENTO := 1.3
const FATOR_FOGO := 1.35
const DANO_FOGO := 6.0
const COR_FOGO := Color(1.0, 0.5, 0.12, 0.85)


class Nuvem:
	var no := MeshInstance3D.new()
	var material := ShaderMaterial.new()
	var lugar := Vector2.ZERO
	var rumo := Vector2.ZERO
	var rapidez := 0.0
	var resta := 0.0
	var idade := 0.0
	var raio := 0.0
	var tamanho := 0.0
	var dano := 0.0
	var tosse := 0.0
	var soprada := false


var _nuvens: Array[Nuvem] = []
var _espera := 0.4
var _rajada_vista := 0
var _aparelho := MeshInstance3D.new()
var _sopro := 0.0
var _giro := 0.0


func _init() -> void:
	add_child(_aparelho)
	var placa := PlaneMesh.new()
	placa.size = Vector2(2, 2)
	for i in MAXIMO:
		var n := Nuvem.new()
		n.material.shader = preload("res://shaders/fumaca.gdshader")
		n.material.set_shader_parameter("semente", i * 3.7)
		n.no.mesh = placa
		n.no.material_override = n.material
		n.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.no.visible = false
		add_child(n.no)
		_nuvens.append(n)


func nome() -> String:
	return "Cachimbo"


func icone() -> Texture2D:
	return preload("res://icones/cachimbo.svg")


func apresentacao() -> String:
	return "Solta nuvens de fumaça que\ndeixam a larica lerda."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "As nuvens duram 60% mais."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	var m := Malha.new()
	_desenhar_cachimbo(m)
	_aparelho.mesh = m.pronta()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position
	var ventilador := jogo.arma(Ventilador) as Ventilador
	if ventilador:
		_rajada_vista = ventilador.rajada_numero


func avancar(dt: float) -> void:
	_animar(dt)
	_reagir_ao_vento()
	var isqueiro := jogo.arma(Isqueiro) as Isqueiro
	for n in _nuvens:
		if n.resta <= 0.0:
			continue
		_flutuar(n, dt)
		if n.idade > IDADE_PARA_ACENDER and (isqueiro and isqueiro.chama_em(n.lugar, n.tamanho * 0.7) or jogo.horda.apagar_fogo_em(n.lugar, n.tamanho * 0.8)):
			_explodir(n)
			continue
		n.tosse -= dt
		if n.tosse <= 0.0:
			n.tosse += ENTRE_TOSSES
			jogo.horda.enfumacar(n.lugar, n.tamanho * 0.9, n.dano, LERDEZA)
	_espera = maxf(0.0, _espera - dt)
	if _espera <= 0.0 and jogo.horda.mais_proximo(jogo.jogador.plano(), ALCANCE_MIRA) != null:
		_soprar()


func nuvens_vivas() -> Array[Nuvem]:
	return _nuvens.filter(func(n: Nuvem) -> bool: return n.resta > 0.0)


## Flutua atrás do personagem; enche antes da baforada e murcha ao soprar.
func _animar(dt: float) -> void:
	_sopro = maxf(0.0, _sopro - dt * 3.5)
	var agora := Time.get_ticks_msec() * 0.001
	var giro := jogo.jogador.rotation.y
	var destino := jogo.jogador.position - Vector3(sin(giro), 0, cos(giro)) * 1.1
	destino.y = 1.25 + sin(agora * 2.1 + 4.0) * 0.13
	var falta := acompanhar(_aparelho, destino, 4.0, dt)
	_giro = lerp_angle(_giro, giro, 1.0 - exp(-4.0 * dt))
	_aparelho.rotation = inclinar(falta, _giro) + Vector3(-0.3, _giro, sin(agora * 1.7) * 0.12)
	var enchendo := 1.0 - clampf(_espera / 0.35, 0.0, 1.0)
	var gordo := 1.0 + enchendo * 0.18 - sin(_sopro * PI) * 0.2
	_aparelho.scale = Vector3(gordo, 2.0 - gordo, gordo) * 0.85
	if randf() < dt * 5.0:
		jogo.fagulhas.soltar(_aparelho.position + Vector3.UP * 0.3, Vector3(randf_range(-0.2, 0.2), 0.8, 0), Fagulhas.FUMACA.pick_random(), 0.13, 0.8, -0.3)


func _soprar() -> void:
	_sopro = 1.0
	jogo.sons.tocar("baforada")
	var dados := NIVEIS[nivel]
	_espera = dados.intervalo
	var origem := jogo.jogador.plano()
	var frente := Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y))
	var alvo: Variant = jogo.horda.mais_proximo(origem, ALCANCE_MIRA)
	if alvo != null and origem.distance_squared_to(alvo) > 0.0001:
		frente = origem.direction_to(alvo)
	jogo.fagulhas.jorrar(_aparelho.position + Vector3.UP * 0.3, frente, 0.5, 6, Fagulhas.FUMACA, 4.0, 0.2, 0.6, -0.5)
	for i: int in dados.nuvens:
		var lado: float = i - (dados.nuvens - 1) * 0.5
		_nova(origem, frente.rotated(lado * ABERTURA), RAPIDEZ_SOPRO, dados.raio, dados.dano)


func _nova(onde: Vector2, rumo: Vector2, rapidez: float, raio: float, dano: float) -> Nuvem:
	for n in _nuvens:
		if n.resta > 0.0:
			continue
		n.lugar = onde
		n.rumo = rumo
		n.rapidez = rapidez
		n.raio = raio
		n.dano = dano
		n.resta = DURACAO * (1.6 if no_maximo() else 1.0)
		n.idade = 0.0
		n.tamanho = 0.3
		n.tosse = 0.2
		n.soprada = false
		n.no.visible = true
		_flutuar(n, 0.0)
		return n
	return null


func _flutuar(n: Nuvem, dt: float) -> void:
	n.idade += dt
	n.resta -= dt
	n.rapidez = lerpf(n.rapidez, RAPIDEZ_PARADA, 1.0 - exp(-2.4 * dt))
	n.lugar += n.rumo * n.rapidez * dt
	n.tamanho = lerpf(n.tamanho, n.raio, 1.0 - exp(-4.0 * dt))
	n.no.visible = n.resta > 0.0
	n.no.position = Vector3(n.lugar.x, ALTURA, n.lugar.y)
	# A placa é maior que a fumaça desenhada, que não chega até a borda.
	n.no.scale = Vector3.ONE * n.tamanho * 1.15
	n.material.set_shader_parameter("forca", minf(1.0, n.resta / 0.7))


## Cada nuvem pega pela rajada cresce, corre com o vento e se divide em três.
func _reagir_ao_vento() -> void:
	var ventilador := jogo.arma(Ventilador) as Ventilador
	if ventilador == null or ventilador.rajada_numero == _rajada_vista:
		return
	_rajada_vista = ventilador.rajada_numero
	for n: Nuvem in _nuvens.filter(func(q: Nuvem) -> bool: return q.resta > 0.0 and not q.soprada):
		var sopro := ventilador.rajada_em(n.lugar)
		if sopro == Vector2.ZERO:
			continue
		n.soprada = true
		n.rumo = sopro
		n.rapidez = RAPIDEZ_VENTO
		n.raio *= FATOR_VENTO
		n.resta = DURACAO
		for lado: float in [-0.8, 0.8]:
			var filha := _nova(n.lugar, sopro.rotated(lado), RAPIDEZ_VENTO, n.raio * 0.8, n.dano)
			if filha:
				filha.soprada = true


func _explodir(n: Nuvem) -> void:
	n.resta = 0.0
	n.no.visible = false
	var raio := n.tamanho * FATOR_FOGO
	jogo.sons.tocar("explosao")
	jogo.horda.explodir(n.lugar, raio, n.dano * DANO_FOGO, true)
	jogo.efeitos.onda(n.lugar, raio, COR_FOGO)
	jogo.fagulhas.estourar(Vector3(n.lugar.x, 0.8, n.lugar.y), 22, Fagulhas.FOGO, raio * 2.6, 0.2, 0.6, 4.0)


func malha_item() -> Mesh:
	var m := Malha.new()
	_desenhar_cachimbo(m)
	for tufo: Array in [[Vector3(-0.25, 0.34, 0), 0.17], [Vector3(-0.08, 0.52, 0.03), 0.14], [Vector3(-0.26, 0.68, 0), 0.1]]:
		m.bola(tufo[0], Vector3.ONE * tufo[1], 6, 4, Color("eef2ea"))
	return m.pronta()


## Cachimbo de madeira de detetive: fornilho, anel dourado e haste curva.
static func _desenhar_cachimbo(m: Malha) -> void:
	var madeira := Color("9a5230")
	var escura := Color("5e2f1c")
	m.bola(Vector3(-0.25, -0.26, 0), Vector3(0.22, 0.16, 0.22), 9, 5, madeira)
	m.vara(Vector3(-0.25, -0.26, 0), Vector3(-0.25, 0.08, 0), 0.22, 0.25, 9, madeira)
	m.vara(Vector3(-0.25, 0.06, 0), Vector3(-0.25, 0.14, 0), 0.28, 0.27, 9, Color("c9793f"))
	m.vara(Vector3(-0.25, 0.13, 0), Vector3(-0.25, 0.15, 0), 0.2, 0.2, 9, Color("3a2320"))
	m.vara(Vector3(-0.1, -0.27, 0), Vector3(0.22, -0.2, 0), 0.09, 0.075, 7, madeira)
	m.vara(Vector3(0.2, -0.205, 0), Vector3(0.28, -0.185, 0), 0.095, 0.095, 7, Color("ffd23f"))
	m.vara(Vector3(0.27, -0.19, 0), Vector3(0.52, -0.02, 0), 0.07, 0.055, 7, escura)
	m.vara(Vector3(0.51, -0.03, 0), Vector3(0.66, 0.03, 0), 0.055, 0.075, 7, escura)
