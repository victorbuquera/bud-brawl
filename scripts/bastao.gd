class_name Bastao
extends Arma
## Um baseado gigante usado como taco. Começa acertando
## só a frente do personagem e termina rodando a volta inteira. Com o isqueiro
## por perto vira tocha: queima quem acerta e espirra labaredas.

const NIVEIS: Array[Dictionary] = [
	{ "alcance": 2.2, "meia_abertura": 0.75, "intervalo": 1.3, "dano": 2.0, "batidas": 1, "recuo": 9.0, "texto": "" },
	{ "alcance": 2.6, "meia_abertura": 0.95, "intervalo": 1.2, "dano": 2.0, "batidas": 1, "recuo": 10.0, "texto": "Bastão maior, golpe mais largo.\nEsse aqui é só para bater." },
	{ "alcance": 2.9, "meia_abertura": 1.15, "intervalo": 1.2, "dano": 2.0, "batidas": 2, "recuo": 10.0, "texto": "Bate na ida e na volta.\nTreinou no taco da rua." },
	{ "alcance": 3.3, "meia_abertura": 1.4, "intervalo": 1.1, "dano": 3.5, "batidas": 2, "recuo": 13.0, "texto": "Bem mais forte e mais largo.\nNacho voando longe." },
	{ "alcance": 3.8, "meia_abertura": PI, "intervalo": 1.0, "dano": 4.0, "batidas": 2, "recuo": 15.0, "texto": "Gira a volta inteira.\nHome run!" },
]
const DURACAO := 0.26
## Parte da batida em que o bastão passa pelo meio do arco e acerta.
const ACERTO := 0.5
const FOLGA := 0.3
## Distância do personagem até o cabo, durante a batida.
const CABO := 0.55
const ALTURA := 0.8
const COMPRIMENTO := 1.6
const LABAREDAS := 3
const COR_BRASA := Color(1.0, 0.5, 0.12, 0.8)
const COR := Color(1.0, 0.97, 0.88, 0.7)

var _espera := 0.4
var _faltam := 0
var _tempo := 0.0
var _acertou := false
var _sentido := 1.0
var _giro := 0.0
var _mostrado := 0.0
var _flutuando := Vector3.ZERO
var _aparelho := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)


func nome() -> String:
	return "Bastão baseado"


func icone() -> Texture2D:
	return preload("res://icones/bastao.svg")


func apresentacao() -> String:
	return "Taco gigante que bate na sua frente."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "A pancada solta uma onda que vai além do bastão."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func malha_item() -> Mesh:
	var m := Malha.new()
	m.transformacao = Transform3D(Basis(Vector3.BACK, -0.5) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.3, -0.45, 0)).scaled_local(Vector3.ONE * 0.72)
	_desenhar(m)
	return m.pronta()


func equipar() -> void:
	var m := Malha.new()
	_desenhar(m)
	_aparelho.mesh = m.pronta()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position
	_flutuando = _aparelho.position


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	_espera = maxf(0.0, _espera - dt)
	if _faltam == 0:
		_giro = jogo.jogador.rotation.y
		if _espera <= 0.0 and _alguem_no_arco(dados):
			_espera = dados.intervalo
			_faltam = dados.batidas
			_comecar()
	else:
		_tempo += dt
		if not _acertou and _tempo >= DURACAO * ACERTO:
			_acertou = true
			_bater(dados)
		if _tempo >= DURACAO:
			_faltam -= 1
			_sentido = -_sentido
			_comecar()
	_animar(dados, dt)


func _comecar() -> void:
	_tempo = 0.0
	_acertou = false
	if _faltam > 0:
		jogo.sons.tocar("bastao")


func em_brasa() -> bool:
	return jogo.tem(Isqueiro) or jogo.tem(FolhaEmChamas)


## Só levanta o bastão se a batida for acertar alguém.
func _alguem_no_arco(dados: Dictionary) -> bool:
	var centro := jogo.jogador.plano()
	if dados.meia_abertura >= PI:
		return jogo.horda.mais_proximo(centro, dados.alcance + FOLGA) != null
	# Procura num círculo à frente: o mais próximo do personagem pode estar
	# atrás dele e esconder quem está no arco.
	return jogo.horda.mais_proximo(centro + _frente() * float(dados.alcance) * 0.6, float(dados.alcance) * 0.55) != null


func _frente() -> Vector2:
	return Vector2(sin(_giro), cos(_giro))


func _bater(dados: Dictionary) -> void:
	var centro := jogo.jogador.plano()
	var brasa := em_brasa()
	var quantos: int = jogo.horda.golpear_cone(centro, _frente(), dados.alcance, dados.meia_abertura, dados.dano, brasa, dados.recuo)
	jogo.efeitos.leque(centro, _frente(), dados.alcance, dados.meia_abertura, COR_BRASA if brasa else COR)
	if no_maximo():
		var longe: float = dados.alcance * 1.5
		jogo.horda.golpear_cone(centro, _frente(), longe, PI, dados.dano * 0.5, false, dados.recuo)
		jogo.efeitos.onda(centro, longe, Color(1.0, 0.93, 0.7, 0.6))
	if brasa:
		for i in LABAREDAS:
			var rumo := _frente().rotated(dados.meia_abertura * (2.0 * (i + 0.5) / LABAREDAS - 1.0))
			jogo.horda.atirar(centro + rumo * float(dados.alcance) * 0.6, rumo, 6.0, 1.0, 0.5, Principal.FOGO)
	if quantos > 0:
		jogo.sons.tocar("pancada")
		var ponta := centro + _frente() * float(dados.alcance) * 0.75
		jogo.fagulhas.estourar(Vector3(ponta.x, ALTURA, ponta.y), 7, Fagulhas.PAPEL, 4.0, 0.14, 0.45, 6.0, 0.6)


## Solto, flutua em pé atrás do ombro. Na batida deita, com o cabo no
## personagem, e varre o arco; o tamanho segue o alcance de verdade.
func _animar(dados: Dictionary, dt: float) -> void:
	var batendo := _faltam > 0
	_mostrado = move_toward(_mostrado, 1.0 if batendo else 0.0, dt * (16.0 if batendo else 5.0))
	var t := smoothstep(0.0, 1.0, _mostrado)
	var agora := Time.get_ticks_msec() * 0.001
	var frente := Vector3(sin(_giro), 0, cos(_giro))
	var lado := Vector3(frente.z, 0, -frente.x)
	var eu := jogo.jogador.position

	var destino := eu - frente * 0.95 + lado * 0.8 + Vector3.UP * (0.55 + sin(agora * 2.4 + 1.0) * 0.12)
	var falta := destino - _flutuando
	_flutuando = destino if falta.length() > 6.0 else _flutuando + falta * (1.0 - exp(-5.0 * dt))
	var em_pe := Basis.from_euler(inclinar(destino - _flutuando, _giro) + Vector3(-PI * 0.5 + 0.25, _giro, sin(agora * 1.8) * 0.15))

	var parte := smoothstep(0.0, 1.0, _tempo / DURACAO) * 2.0 - 1.0 if batendo else 1.0
	var angulo: float = _giro + _sentido * parte * minf(dados.meia_abertura, PI)
	var raio := Vector3(sin(angulo), 0, cos(angulo))
	var deitado := Basis(Vector3.UP, angulo)

	var tamanho := lerpf(0.62, (float(dados.alcance) - CABO) / COMPRIMENTO, t)
	_aparelho.position = _flutuando.lerp(eu + raio * CABO + Vector3.UP * ALTURA, t)
	if em_brasa():
		var ponta := _aparelho.transform * Vector3(0.04, 0.02, COMPRIMENTO)
		for i in (3 if batendo else int(randf() < dt * 25.0)):
			jogo.fagulhas.soltar(ponta, Vector3(randf_range(-0.6, 0.6), randf_range(0.6, 1.6), randf_range(-0.6, 0.6)), Fagulhas.FOGO.pick_random(), 0.2 if batendo else 0.11, 0.45, -1.5)
	_aparelho.basis = Basis(em_pe.get_rotation_quaternion().slerp(deitado.get_rotation_quaternion(), t)).scaled(Vector3.ONE * tamanho)


## Cresce para +Z: piteira no cabo, papel abrindo e a ponta torcida.
static func _desenhar(m: Malha) -> void:
	var papel := Color("fdf6e6")
	var dobra := Color("e6d8bb")
	var kraft := Color("d9a566")
	m.vara(Vector3(0, 0, 0), Vector3(0, 0, 0.36), 0.1, 0.11, 8, kraft)
	m.vara(Vector3(0, 0, 0.1), Vector3(0, 0, 0.16), 0.115, 0.115, 8, Color("e8505b"))
	m.vara(Vector3(0, 0, 0.34), Vector3(0, 0, 0.85), 0.125, 0.185, 8, papel)
	m.vara(Vector3(0, 0, 0.83), Vector3(0, 0, 0.9), 0.195, 0.2, 8, dobra)
	m.vara(Vector3(0, 0, 0.88), Vector3(0, 0, 1.32), 0.19, 0.235, 8, papel)
	m.vara(Vector3(0, 0, 1.32), Vector3(0, 0, 1.44), 0.235, 0.07, 8, dobra)
	m.vara(Vector3(0, 0, 1.42), Vector3(0.04, 0.02, COMPRIMENTO), 0.05, 0.09, 5, papel)
