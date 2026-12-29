class_name Cachimbo
extends Arma
## Cachimbo de brinquedo: só faz bolha de sabão.

const NIVEIS: Array[Dictionary] = [
	{ "bolhas": 1, "intervalo": 1.3, "raio": 1.2, "dano": 2.0, "texto": "" },
	{ "bolhas": 2, "intervalo": 1.6, "raio": 1.2, "dano": 2.0, "texto": "Duas bolhas por sopro.\nMais detergente na mistura." },
	{ "bolhas": 2, "intervalo": 1.5, "raio": 1.6, "dano": 3.0, "texto": "Bolhas maiores e mais fortes.\nAgora com cheirinho de lavanda." },
	{ "bolhas": 3, "intervalo": 1.5, "raio": 1.6, "dano": 3.0, "texto": "Três bolhas por sopro.\nVirou festa infantil." },
	{ "bolhas": 4, "intervalo": 1.4, "raio": 2.0, "dano": 4.0, "texto": "Quatro bolhas enormes.\nO lava-rápido ligou, quer contratar." },
]
const MAXIMO := 12
const DURACAO := 4.0
const ALCANCE_MIRA := 8.0
const ABERTURA := 0.6
const RAPIDEZ_SOPRO := 3.2
const RAPIDEZ_FLUTUANDO := 0.7
const RAPIDEZ_VENTO := 7.0
const SOPRO_COM_VENTILADOR := 1.4
const ALTURA := 0.75
## Tamanho da bolha em relação ao raio do estouro.
const TAMANHO := 0.3
const MEIO_INIMIGO := 0.32
## Um ao nascer com o ventilador por perto, outro se uma rajada pegar a bolha.
const FATOR_VENTO := 1.2
const FATOR_FOGO := 1.6
const DANO_FOGO := 2.0
const COR_SABAO := Color(0.72, 0.92, 1.0, 0.75)
const COR_FOGO := Color(1.0, 0.5, 0.12, 0.85)


class Bolha:
	extends RefCounted
	var no := MeshInstance3D.new()
	var lugar := Vector2.ZERO
	var rumo := Vector2.ZERO
	var rapidez := 0.0
	var idade := 0.0
	var raio := 0.0
	var dano := 0.0
	var tamanho := 0.0
	var viva := false
	var soprada := false
	var acesa := false


var _bolhas: Array[Bolha] = []
var _sabao := ShaderMaterial.new()
var _brasa := ShaderMaterial.new()
var _espera := 0.0
var _rajada_vista := 0
var _sopro := 0.0
var _giro := 0.0
var _aparelho := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)


func nome() -> String:
	return "Cachimbo de bolhas"


func icone() -> Texture2D:
	return preload("res://icones/cachimbo.svg")


func apresentacao() -> String:
	return "Bolhas de sabão que estouram na horda."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	var m := Malha.new()
	_desenhar_cachimbo(m)
	_aparelho.mesh = m.pronta()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = 12
	esfera.rings = 6
	_sabao.shader = preload("res://shaders/bolha.gdshader")
	_brasa.shader = _sabao.shader
	_brasa.set_shader_parameter("acesa", 1.0)
	for i in MAXIMO:
		var b := Bolha.new()
		b.no.mesh = esfera
		b.no.material_override = _sabao
		b.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.no.visible = false
		add_child(b.no)
		_bolhas.append(b)


func avancar(dt: float) -> void:
	_animar(dt)
	_reagir_ao_vento()
	var isqueiro := jogo.arma(Isqueiro) as Isqueiro
	# Quem morre no estouro só sai da horda no avanço dela; um estouro por
	# quadro impede que várias bolhas se gastem no mesmo inimigo já derrotado.
	var pode_estourar := true
	for b in _bolhas:
		if not b.viva:
			continue
		_flutuar(b, dt)
		# O fogo alcança a bolha longe da horda: ela guarda a chama até encostar em alguém.
		if not b.acesa and (isqueiro and isqueiro.chama_em(b.lugar, b.tamanho) or jogo.horda.apagar_fogo_em(b.lugar, b.tamanho + 0.25)):
			b.acesa = true
			b.no.material_override = _brasa
		if pode_estourar and (b.idade >= DURACAO or jogo.horda.mais_proximo(b.lugar, b.tamanho + MEIO_INIMIGO) != null):
			_estourar(b)
			pode_estourar = false
	_espera = maxf(0.0, _espera - dt)
	if _espera <= 0.0:
		_soprar()


## Flutua atrás do personagem; enche antes do sopro e esguicha ao soprar.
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
	_aparelho.scale = Vector3(gordo, 2.0 - gordo, gordo) * 0.8


func _soprar() -> void:
	_sopro = 1.0
	jogo.sons.tocar("sopro")
	jogo.fagulhas.estourar(_aparelho.position + Vector3.UP * 0.3, 5, Fagulhas.VENTO, 1.6, 0.1, 0.5, 1.0)
	var dados := NIVEIS[nivel]
	_espera = dados.intervalo
	var origem := jogo.jogador.plano()
	var frente := Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y))
	var alvo: Variant = jogo.horda.mais_proximo(origem, ALCANCE_MIRA)
	if alvo != null and origem.distance_squared_to(alvo) > 0.0001:
		frente = origem.direction_to(alvo)
	var com_vento := jogo.tem(Ventilador)
	var faltam: int = dados.bolhas
	for b in _bolhas:
		if faltam == 0:
			return
		if b.viva:
			continue
		faltam -= 1
		b.rumo = frente.rotated((faltam - (dados.bolhas - 1) * 0.5) * ABERTURA + randf_range(-0.2, 0.2))
		b.lugar = origem + b.rumo * 0.5
		b.rapidez = RAPIDEZ_SOPRO * randf_range(0.8, 1.2) * (SOPRO_COM_VENTILADOR if com_vento else 1.0)
		b.idade = 0.0
		b.raio = dados.raio * (FATOR_VENTO if com_vento else 1.0)
		b.dano = dados.dano
		b.soprada = false
		b.acesa = false
		b.no.material_override = _sabao
		b.viva = true
		b.tamanho = 0.0
		_flutuar(b, 0.0)
		b.no.visible = true


func _flutuar(b: Bolha, dt: float) -> void:
	b.idade += dt
	b.rapidez = lerpf(b.rapidez, RAPIDEZ_FLUTUANDO, 1.0 - exp(-1.8 * dt))
	b.lugar += b.rumo * b.rapidez * dt
	b.tamanho = lerpf(maxf(b.tamanho, 0.08), b.raio * TAMANHO, 1.0 - exp(-7.0 * dt))
	b.no.position = Vector3(b.lugar.x, ALTURA + sin(b.idade * 2.4) * 0.12, b.lugar.y)
	b.no.scale = Vector3.ONE * b.tamanho


func _reagir_ao_vento() -> void:
	var ventilador := jogo.arma(Ventilador) as Ventilador
	if ventilador == null or ventilador.rajada_numero == _rajada_vista:
		return
	_rajada_vista = ventilador.rajada_numero
	for b in _bolhas:
		if not b.viva:
			continue
		var sopro := ventilador.rajada_em(b.lugar)
		if sopro == Vector2.ZERO:
			continue
		b.rumo = sopro
		b.rapidez = RAPIDEZ_VENTO
		if not b.soprada:
			b.soprada = true
			b.raio *= FATOR_VENTO


func _estourar(b: Bolha) -> void:
	b.viva = false
	b.no.visible = false
	jogo.sons.tocar("explosao" if b.acesa else "bolha")
	var raio := b.raio * (FATOR_FOGO if b.acesa else 1.0)
	jogo.horda.explodir(b.lugar, raio, b.dano * (DANO_FOGO if b.acesa else 1.0), b.acesa)
	jogo.efeitos.onda(b.lugar, raio, COR_FOGO if b.acesa else COR_SABAO)
	jogo.fagulhas.estourar(Vector3(b.lugar.x, ALTURA, b.lugar.y), 14 if b.acesa else 9, Fagulhas.FOGO if b.acesa else Fagulhas.VENTO, raio * 2.6, 0.13, 0.5, 5.0)


func malha_item() -> Mesh:
	var m := Malha.new()
	_desenhar_cachimbo(m)
	for bolha: Array in [[Vector3(-0.27, 0.3, 0), 0.17], [Vector3(0.02, 0.5, 0.04), 0.12], [Vector3(-0.2, 0.66, 0), 0.08]]:
		_desenhar_bolinha(m, bolha[0], bolha[1])
	return m.pronta()


static func _desenhar_cachimbo(m: Malha) -> void:
	var amarelo := Color("ffd23f")
	var vermelho := Color("f2545b")
	m.caixa(Vector3(0.2, -0.27, 0), Vector3(0.62, 0.12, 0.12), vermelho)
	m.caixa(Vector3(0.54, -0.2, 0), Vector3(0.12, 0.26, 0.16), Color("35b8a6"))
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(-0.25, -0.36, 0))
	m.prisma(_roda(0.2), 0.0, 0.34, amarelo, amarelo)
	m.prisma(_roda(0.26), 0.34, 0.44, Color("bfeaff"), vermelho)
	m.transformacao = Transform3D.IDENTITY


static func _roda(raio: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in 8:
		pontos.append(Vector2.from_angle(TAU * i / 8.0) * raio)
	return pontos


## O item no chão usa um material opaco só, então a bolha dele é um cristal claro.
static func _desenhar_bolinha(m: Malha, centro: Vector3, raio: float) -> void:
	m.transformacao = Transform3D(Basis.IDENTITY, centro)
	for i in 6:
		var a := Vector3(cos(TAU * i / 6), 0, sin(TAU * i / 6)) * raio
		var b := Vector3(cos(TAU * (i + 1) / 6), 0, sin(TAU * (i + 1) / 6)) * raio
		for y: float in [-1.0, 1.0]:
			var polo := Vector3.UP * raio * y
			m.triangulo(a, b, polo, a + b + polo, Color("a8e6ff") if i % 2 else Color("e3f7ff"))
