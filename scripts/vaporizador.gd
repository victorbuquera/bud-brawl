class_name Vaporizador
extends Arma
## Jatos curtos de vapor em leque. Com o isqueiro, vira lança-chamas.

const NIVEIS: Array[Dictionary] = [
	{ "alcance": 2.8, "meia_abertura": 0.6, "intervalo": 1.7, "dano": 0.7, "jatos": 2, "texto": "" },
	{ "alcance": 3.2, "meia_abertura": 0.65, "intervalo": 1.6, "dano": 0.8, "jatos": 3, "texto": "Três jatos por vez.\nBateria nova." },
	{ "alcance": 3.6, "meia_abertura": 0.75, "intervalo": 1.5, "dano": 1.0, "jatos": 3, "texto": "Leque maior e mais forte.\nSabor nacho." },
	{ "alcance": 4.0, "meia_abertura": 0.85, "intervalo": 1.4, "dano": 1.3, "jatos": 4, "texto": "Quatro jatos.\nParece show de rock." },
	{ "alcance": 4.6, "meia_abertura": 1.0, "intervalo": 1.2, "dano": 1.6, "jatos": 5, "texto": "Cinco jatos bem largos.\nO alarme de incêndio desistiu." },
]
const ENTRE_JATOS := 0.17
const VAPOR := Color(0.85, 0.97, 0.95, 0.45)
const CHAMA := Color(1.0, 0.5, 0.12, 0.6)
const FATOR_CHAMA := 1.35
const DANO_CHAMA := 1.8

var _espera := 0.4
var _faltam := 0
var _proximo := 0.0
var _coice := 0.0
var _giro := 0.0
var _frente := Vector2(0, 1)
var _aparelho := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)


func nome() -> String:
	return "Vaporizador"


func icone() -> Texture2D:
	return preload("res://icones/vaporizador.svg")


func apresentacao() -> String:
	return "Jatos curtos de vapor\nem leque."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "O último jato sopra em toda a volta."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_aparelho.mesh = malha_item()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	_espera = maxf(0.0, _espera - dt)
	_proximo -= dt
	if _faltam > 0 and _proximo <= 0.0:
		_soprar(centro, dados)
	elif _faltam == 0 and _espera <= 0.0 and jogo.horda.mais_proximo(centro, dados.alcance) != null:
		_espera = dados.intervalo
		_faltam = dados.jatos
		_proximo = 0.0
	_coice = maxf(0.0, _coice - dt * 5.0)
	var agindo := _faltam > 0 or _coice > 0.0
	if agindo:
		acompanhar(_aparelho, jogo.jogador.position + Vector3(_frente.x, 0, _frente.y) * (0.65 - 0.2 * _coice) + Vector3.UP * 0.95, 22.0, dt)
	else:
		boiar(_aparelho, -2.2, 1.6, dt)
	_giro = lerp_angle(_giro, atan2(_frente.x, _frente.y) if agindo else jogo.jogador.rotation.y, 1.0 - exp(-(24.0 if agindo else 5.0) * dt))
	_aparelho.rotation = Vector3(1.3 - 0.3 * _coice if agindo else -0.3, _giro, 0)
	_aparelho.scale = Vector3.ONE * 0.8


func _soprar(centro: Vector2, dados: Dictionary) -> void:
	_faltam -= 1
	_proximo = ENTRE_JATOS
	_coice = 1.0
	var alvo: Variant = jogo.horda.mais_proximo(centro, dados.alcance)
	if alvo != null and centro.distance_squared_to(alvo) > 0.0001:
		_frente = centro.direction_to(alvo)
	var aceso := jogo.tem(Isqueiro) or jogo.tem(FolhaEmChamas)
	var alcance: float = dados.alcance * (FATOR_CHAMA if aceso else 1.0)
	var abertura: float = PI if no_maximo() and _faltam == 0 else dados.meia_abertura
	jogo.horda.golpear_cone(centro, _frente, alcance, abertura, dados.dano * (DANO_CHAMA if aceso else 1.0), aceso, 3.5)
	jogo.efeitos.leque(centro, _frente, alcance, abertura, CHAMA if aceso else VAPOR)
	jogo.sons.tocar("fogo" if aceso else "vapor")
	var bico := centro + _frente * 0.9
	jogo.fagulhas.jorrar(Vector3(bico.x, 0.9, bico.y), _frente, abertura, 12, Fagulhas.FOGO if aceso else Fagulhas.FUMACA, alcance * 2.2, 0.2, 0.5, -1.0)


## Em pé, com o bico para cima.
func malha_item() -> Mesh:
	var m := Malha.new()
	var preto := Color("4a4260")
	m.vara(Vector3(0, -0.5, 0), Vector3(0, 0.18, 0), 0.17, 0.17, 8, preto)
	m.vara(Vector3(0, 0.18, 0), Vector3(0, 0.26, 0), 0.19, 0.19, 8, Color("5fe3c0"))
	m.vara(Vector3(0, 0.26, 0), Vector3(0, 0.42, 0), 0.14, 0.09, 8, Color("cfd8e4"))
	m.vara(Vector3(0, 0.42, 0), Vector3(0, 0.6, 0), 0.07, 0.09, 8, preto)
	m.caixa(Vector3(0, -0.02, 0.16), Vector3(0.12, 0.12, 0.05), Color("5fe3c0"))
	for i in 3:
		m.caixa(Vector3(0, -0.2 - 0.08 * i, 0.165), Vector3(0.1, 0.035, 0.03), Color("7dfc7a"))
	return m.pronta()
