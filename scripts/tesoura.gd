class_name Tesoura
extends Arma
## Tesoura de poda: avança e fecha as lâminas na frente. Cortar um galho da
## trepadeira espalha folhas afiadas para todo lado.

const NIVEIS: Array[Dictionary] = [
	{ "alcance": 2.6, "meia_abertura": 0.6, "intervalo": 1.2, "dano": 2.5, "cortes": 1, "texto": "" },
	{ "alcance": 3.0, "meia_abertura": 0.66, "intervalo": 1.05, "dano": 3.0, "cortes": 1, "texto": "Maior e mais rápida.\nPassou no amolador." },
	{ "alcance": 3.3, "meia_abertura": 0.72, "intervalo": 1.05, "dano": 3.2, "cortes": 2, "texto": "Dois cortes seguidos.\nTchic, tchic." },
	{ "alcance": 3.8, "meia_abertura": 0.8, "intervalo": 0.95, "dano": 4.5, "cortes": 2, "texto": "Corta bem mais fundo.\nPoda radical." },
	{ "alcance": 4.4, "meia_abertura": 0.9, "intervalo": 0.85, "dano": 5.5, "cortes": 3, "texto": "Três cortes enormes.\nEdward ficou com inveja." },
]
const DURACAO := 0.36
const COR := Color(0.9, 0.97, 1.0, 0.6)
const LAMINAS := 10
const DANO_LAMINA := 2.0

var _espera := 0.5
var _faltam := 0
var _corte := 0.0
var _cortou := true
var _frente := Vector2(0, 1)
var _giro := 0.0
var _aparelho := Node3D.new()
var _metades: Array[MeshInstance3D] = []


func _init() -> void:
	add_child(_aparelho)


func nome() -> String:
	return "Tesoura de poda"


func icone() -> Texture2D:
	return preload("res://icones/tesoura.svg")


func apresentacao() -> String:
	return "Abre, fecha e corta\nquem está na frente."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Cada corte lança três lâminas."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	var material := Malha.material()
	for lado: float in [-1.0, 1.0]:
		var no := MeshInstance3D.new()
		var m := Malha.new()
		_desenhar_metade(m, lado)
		no.mesh = m.pronta()
		no.material_override = material
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_aparelho.add_child(no)
		_metades.append(no)
	_aparelho.position = jogo.jogador.position


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	if _corte > 0.0:
		_corte = maxf(0.0, _corte - dt)
		if not _cortou and _corte < DURACAO * 0.5:
			_cortar(centro, dados)
	else:
		_espera = maxf(0.0, _espera - dt)
		if _faltam > 0:
			_faltam -= 1
			_abrir(centro, dados)
		elif _espera <= 0.0 and jogo.horda.mais_proximo(centro, dados.alcance) != null:
			_espera = dados.intervalo
			_faltam = dados.cortes - 1
			_abrir(centro, dados)
	_animar(dt, dados)


func _abrir(centro: Vector2, dados: Dictionary) -> void:
	_corte = DURACAO
	_cortou = false
	var alvo: Variant = jogo.horda.mais_proximo(centro, dados.alcance)
	if alvo != null and centro.distance_squared_to(alvo) > 0.0001:
		_frente = centro.direction_to(alvo)


func _cortar(centro: Vector2, dados: Dictionary) -> void:
	_cortou = true
	jogo.sons.tocar("tesoura")
	var quantos: int = jogo.horda.golpear_cone(centro, _frente, dados.alcance, dados.meia_abertura, dados.dano, false, 4.0)
	var meio := centro + _frente * float(dados.alcance) * 0.6
	# Um risco branco para cada lado do fio, no instante em que as lâminas fecham.
	for lado: float in [-1.0, 1.0]:
		jogo.fagulhas.jorrar(Vector3(meio.x, 0.9, meio.y), _frente.rotated(lado * PI * 0.5), 0.25, 5, Fagulhas.VENTO, 9.0, 0.16, 0.3, 0.0)
	if quantos > 0:
		jogo.sons.tocar("pancada", 1.5)
		jogo.fagulhas.estourar(Vector3(meio.x, 0.7, meio.y), 8, Fagulhas.MIGALHAS, 5.0, 0.18, 0.5, 6.0, 0.6)
	jogo.efeitos.leque(centro, _frente, dados.alcance, dados.meia_abertura, COR)
	if no_maximo():
		for desvio: float in [-0.3, 0.0, 0.3]:
			jogo.horda.atirar(centro + _frente, _frente.rotated(desvio), 13.0, dados.dano * 0.6, 0.6, Principal.LAMINA)
	var trepadeira := jogo.arma(Trepadeira) as Trepadeira
	if trepadeira == null:
		return
	for onde in trepadeira.podar(centro, _frente, dados.alcance, dados.meia_abertura):
		for i in LAMINAS:
			var rumo := Vector2.from_angle(TAU * i / LAMINAS)
			jogo.horda.atirar(onde + rumo * 0.3, rumo, 11.0, DANO_LAMINA, 0.6, Principal.LAMINA)
		jogo.fagulhas.estourar(Vector3(onde.x, 0.8, onde.y), 14, Fagulhas.VERDES, 5.0, 0.16, 0.6, 6.0, 0.5)


func _animar(dt: float, dados: Dictionary) -> void:
	var t := _corte / DURACAO
	var agindo := _corte > 0.0
	var giro := jogo.jogador.rotation.y
	if agindo:
		var onde := jogo.jogador.position + Vector3(_frente.x, 0, _frente.y) * 0.55
		acompanhar(_aparelho, onde + Vector3.UP * 1.7, 30.0, dt)
		giro = atan2(_frente.x, _frente.y)
	else:
		boiar(_aparelho, 2.2, 1.6, dt)
	_giro = lerp_angle(_giro, giro, 1.0 - exp(-(30.0 if agindo else 5.0) * dt))
	_aparelho.rotation = Vector3(0.0 if agindo else -0.7, _giro, 0)
	_aparelho.scale = Vector3.ONE * lerpf(_aparelho.scale.x, float(dados.alcance) * 0.68 if agindo else 0.6, 1.0 - exp(-30.0 * dt))
	# Abre até as bordas do golpe, fecha de uma vez no corte e segura fechada.
	var aberta := 0.04 + float(dados.meia_abertura) * smoothstep(1.0, 0.8, t) * smoothstep(0.48, 0.62, t) if agindo else 0.12 + 0.08 * sin(Time.get_ticks_msec() * 0.003)
	for i in 2:
		_metades[i].rotation.y = aberta * (1.0 if i else -1.0)


func malha_item() -> Mesh:
	var m := Malha.new()
	for lado: float in [-1.0, 1.0]:
		m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.9) * Basis(Vector3.UP, lado * 0.3).scaled(Vector3.ONE * 0.6), Vector3(0, 0.1, 0))
		_desenhar_metade(m, lado)
	return m.pronta()


## Lâmina para +Z e cabo para trás, do lado oposto, cruzando no parafuso.
static func _desenhar_metade(m: Malha, lado: float) -> void:
	var de_pe := m.transformacao
	m.transformacao = de_pe * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.03 * lado, 0))
	m.prisma(PackedVector2Array([Vector2(-0.09, -0.1), Vector2(0.09, -0.1), Vector2(0.02 + 0.14 * lado, 0.55), Vector2(-0.03 * lado, 1.15), Vector2(-0.06 * lado, 0.5)]), -0.03, 0.03, Color("ffffff"), Color("dfeaf7"))
	m.transformacao = de_pe
	m.vara(Vector3(0, 0, -0.05), Vector3(-0.22 * lado, 0, -0.45), 0.07, 0.07, 6, Color("ff7a3d"))
	m.vara(Vector3(-0.22 * lado, 0, -0.45), Vector3(-0.16 * lado, 0, -0.85), 0.075, 0.06, 6, Color("e85a1f"))
	m.vara(Vector3(0, -0.07, 0), Vector3(0, 0.08, 0), 0.07, 0.06, 6, Color("ffd23f"))
