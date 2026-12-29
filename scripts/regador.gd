class_name Regador
extends Arma
## Rega a horda: empurra de leve, apaga o fogo e deixa todo mundo molhado, que
## é como a Gambiarra gosta. No fim do jato fica uma poça de adubo que
## machuca quem pisa. As plantas agradecem.

const NIVEIS: Array[Dictionary] = [
	{ "alcance": 3.4, "meia_abertura": 0.42, "intervalo": 2.3, "dano": 0.4, "texto": "" },
	{ "alcance": 4.0, "meia_abertura": 0.5, "intervalo": 2.1, "dano": 0.5, "texto": "Jato mais longo.\nTrocaram o chuveirinho." },
	{ "alcance": 4.6, "meia_abertura": 0.62, "intervalo": 1.9, "dano": 0.7, "texto": "Jato mais largo e frequente.\nAs samambaias aplaudem." },
	{ "alcance": 5.2, "meia_abertura": 0.75, "intervalo": 1.7, "dano": 1.0, "texto": "Bem mais forte.\nLigaram na mangueira." },
	{ "alcance": 6.0, "meia_abertura": 0.95, "intervalo": 1.4, "dano": 1.3, "texto": "Jato de bombeiro.\nBatata murcha em segundos." },
]
const DURACAO := 0.7
const ENTRE_GOLPES := 0.14
const RECUO := 5.0
const POCAS := 5
const DURACAO_POCA := 4.5
const ENTRE_BOLHAS := 0.5
const AGUA: Array[Color] = [Color("8fdcff"), Color("4fb4f0"), Color("d8f5ff")]
const COR := Color(0.4, 0.75, 1.0, 0.4)

class Poca:
	var no := MeshInstance3D.new()
	var lugar := Vector2.ZERO
	var resta := 0.0
	var idade := 0.0
	var raio := 0.0
	var dano := 0.0
	var bolha := 0.0


var _pocas: Array[Poca] = []
var _espera := 0.5
var _resta := 0.0
var _golpe := 0.0
var _mostrado := 0.0
var _giro := 0.0
var _frente := Vector2(0, 1)
var _aparelho := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)


func nome() -> String:
	return "Regador de adubo"


func icone() -> Texture2D:
	return preload("res://icones/regador.svg")


func apresentacao() -> String:
	return "Molha, empurra e deixa\npoças de adubo que ferem."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "O jato termina com um banho em toda a volta."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_aparelho.mesh = malha_item()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position
	var malha := _desenhar_poca()
	for i in POCAS:
		var p := Poca.new()
		p.no.mesh = malha
		p.no.material_override = _aparelho.material_override
		p.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.no.visible = false
		add_child(p.no)
		_pocas.append(p)


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	for p in _pocas:
		if p.resta > 0.0:
			_ferver(p, dt)
	if _resta > 0.0:
		_resta = maxf(0.0, _resta - dt)
		if _resta <= 0.0:
			if no_maximo():
				jogo.horda.molhar(centro, _frente, dados.alcance * 0.75, PI, dados.dano * 3.0, RECUO)
				jogo.efeitos.onda(centro, dados.alcance * 0.75, COR)
			_empocar(centro + _frente * float(dados.alcance) * 0.65, dados)
		_golpe -= dt
		if _golpe <= 0.0:
			_golpe += ENTRE_GOLPES
			jogo.horda.molhar(centro, _frente, dados.alcance, dados.meia_abertura, dados.dano, RECUO)
	else:
		_espera = maxf(0.0, _espera - dt)
		var alvo: Variant = jogo.horda.mais_proximo(centro, dados.alcance) if _espera <= 0.0 else null
		if alvo != null:
			_espera = dados.intervalo
			_resta = DURACAO
			_golpe = 0.1
			_frente = centro.direction_to(alvo) if centro.distance_squared_to(alvo) > 0.0001 else _frente
			jogo.sons.tocar("agua")
			jogo.efeitos.leque(centro, _frente, dados.alcance, dados.meia_abertura, COR)
	_animar(dt, dados)


func _empocar(onde: Vector2, dados: Dictionary) -> void:
	for p in _pocas:
		if p.resta > 0.0:
			continue
		p.lugar = onde
		p.resta = DURACAO_POCA
		p.idade = 0.0
		p.raio = float(dados.alcance) * 0.36
		p.dano = float(dados.dano) * 1.2
		p.bolha = 0.2
		p.no.position = Vector3(onde.x, 0.045, onde.y)
		p.no.rotation.y = randf() * TAU
		p.no.visible = true
		_ferver(p, 0.0)
		return


func _ferver(p: Poca, dt: float) -> void:
	p.idade += dt
	p.resta -= dt
	p.no.visible = p.resta > 0.0
	var tamanho := p.raio * clampf(minf(p.idade / 0.25, p.resta / 0.5), 0.01, 1.0)
	p.no.scale = Vector3(tamanho, 1.0, tamanho)
	p.bolha -= dt
	if p.bolha <= 0.0:
		p.bolha += ENTRE_BOLHAS
		jogo.horda.enfumacar(p.lugar, p.raio, p.dano, 0.0)
		var lado := Vector2.from_angle(randf() * TAU) * p.raio * 0.6
		jogo.fagulhas.estourar(Vector3(p.lugar.x + lado.x, 0.15, p.lugar.y + lado.y), 2, Fagulhas.VERDES, 1.6, 0.13, 0.4)


func _animar(dt: float, dados: Dictionary) -> void:
	var regando := _resta > 0.0
	_mostrado = move_toward(_mostrado, 1.0 if regando else 0.0, dt * 8.0)
	var t := smoothstep(0.0, 1.0, _mostrado)
	var agora := Time.get_ticks_msec() * 0.001
	var giro := jogo.jogador.rotation.y
	var solto := jogo.jogador.position - Vector3(cos(giro), 0, -sin(giro)) * 0.75 - Vector3(sin(giro), 0, cos(giro)) * 0.85
	solto.y = 1.35 + sin(agora * 2.0 + 3.0) * 0.13
	var regar := jogo.jogador.position + Vector3(_frente.x, 0, _frente.y) * 0.6 + Vector3.UP * 1.15
	var falta := acompanhar(_aparelho, solto.lerp(regar, t), lerpf(4.5, 20.0, t), dt)
	_giro = lerp_angle(_giro, atan2(_frente.x, _frente.y) if regando else giro, 1.0 - exp(-lerpf(5.0, 24.0, t) * dt))
	_aparelho.rotation = inclinar(falta, _giro) * (1.0 - t) + Vector3(0.75 * t, _giro, 0)
	_aparelho.scale = Vector3.ONE * (0.75 + 0.2 * t)
	if regando:
		var bico := jogo.jogador.plano() + _frente * 1.1
		for i in ceili(dt * 160.0):
			jogo.fagulhas.jorrar(Vector3(bico.x, 1.2, bico.y), _frente, dados.meia_abertura, 1, AGUA, float(dados.alcance) * 2.3, 0.13, 0.5, 6.0, 0.6)


static func _desenhar_poca() -> ArrayMesh:
	var m := Malha.new()
	for camada: Array in [[1.0, 0.0, Color("5b4023")], [0.8, 0.012, Color("7a5a2c")]]:
		for i in 14:
			var p: Array[Vector3] = []
			for k: int in [i, i + 1]:
				var a := TAU * (k % 14) / 14.0
				p.append(Vector3(cos(a), 0, sin(a)) * float(camada[0]) * (1.0 - 0.14 * ((k % 14) % 3)))
			var alto := Vector3.UP * float(camada[1])
			m.triangulo(alto, p[0] + alto, p[1] + alto, Vector3.UP, camada[2])
	for b: Vector3 in [Vector3(0.3, 0.02, 0.2), Vector3(-0.35, 0.02, -0.1), Vector3(0.05, 0.02, -0.45)]:
		m.transformacao = Transform3D(Basis.IDENTITY, b)
		m.disco(0.13, 0.01, 7, Color("8fc24a"))
	return m.pronta()


## O bico aponta para +Z.
func malha_item() -> Mesh:
	var m := Malha.new()
	var verde := Color("3fb98a")
	var claro := Color("7fe0b8")
	m.vara(Vector3(0, -0.28, -0.1), Vector3(0, 0.2, -0.1), 0.3, 0.25, 10, verde)
	m.vara(Vector3(0, 0.18, -0.1), Vector3(0, 0.24, -0.1), 0.27, 0.27, 10, claro)
	m.vara(Vector3(0, -0.12, 0.12), Vector3(0, 0.3, 0.56), 0.08, 0.06, 6, verde)
	m.vara(Vector3(0, 0.27, 0.53), Vector3(0, 0.36, 0.63), 0.08, 0.16, 8, Color("ffd23f"))
	var antes := Vector3(0, 0.2, 0.05)
	for p: Vector3 in [Vector3(0, 0.45, -0.05), Vector3(0, 0.45, -0.35), Vector3(0, 0.1, -0.5), Vector3(0, -0.1, -0.36)]:
		m.vara(antes, p, 0.045, 0.045, 5, claro)
		antes = p
	return m.pronta()
