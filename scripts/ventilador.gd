class_name Ventilador
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "alcance": 4.0, "forca": 18.0, "dano": 0.4, "meia_abertura": 0.5, "intervalo": 2.6, "texto": "" },
	{ "alcance": 4.8, "forca": 22.0, "dano": 0.6, "meia_abertura": 0.6, "intervalo": 2.6, "texto": "Sopra mais forte e mais longe.\nSaiu do modo soninho." },
	{ "alcance": 5.5, "forca": 26.0, "dano": 1.0, "meia_abertura": 0.8, "intervalo": 2.2, "texto": "Leque maior e mais frequente.\nTiraram o pó da hélice." },
	{ "alcance": 6.2, "forca": 30.0, "dano": 1.6, "meia_abertura": 1.05, "intervalo": 1.9, "texto": "Vento largo, forte e frequente.\nA conta de luz chorou." },
	{ "alcance": 7.0, "forca": 34.0, "dano": 3.0, "meia_abertura": PI, "intervalo": 1.7, "texto": "Sopra para todos os lados.\nFuracão de 110 volts." },
]
const COR := Color(0.75, 0.93, 1.0, 0.5)
const TAMANHO := 0.85
const EIXO := Vector3(0, 0.12, 0.0)

## Sobe a cada rajada. Quem reage ao vento guarda o último número visto, porque
## a ordem em que as armas avançam muda de partida para partida.
var rajada_numero := 0

var _espera := 0.0
var _centro := Vector2.ZERO
var _direcao := Vector2.ZERO
var _alcance := 0.0
var _meia_abertura := 0.0
var _sopro := 0.0
var _giro := 0.0
var _aparelho := Node3D.new()
var _helice := MeshInstance3D.new()


func _init() -> void:
	_aparelho.add_child(_helice)
	add_child(_aparelho)


func nome() -> String:
	return "Ventilador"


func icone() -> Texture2D:
	return preload("res://icones/ventilador.svg")


func apresentacao() -> String:
	return "Empurra a horda com vento\ne machuca um pouco."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Vira furacão: sopra em toda a volta e machuca bem mais."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	var material := Malha.material()
	var corpo := MeshInstance3D.new()
	var m := Malha.new()
	_desenhar_corpo(m)
	corpo.mesh = m.pronta()
	_aparelho.add_child(corpo)
	var h := Malha.new()
	_desenhar_helice(h)
	_helice.mesh = h.pronta()
	_helice.position = EIXO
	for no: MeshInstance3D in [corpo, _helice]:
		no.material_override = material
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position


func avancar(dt: float) -> void:
	_animar(dt)
	_espera = maxf(0.0, _espera - dt)
	if _espera > 0.0:
		return
	var dados := NIVEIS[nivel]
	var origem := jogo.jogador.plano()
	var alvo: Variant = jogo.horda.mais_proximo(origem, dados.alcance)
	if alvo == null:
		return
	_espera = dados.intervalo
	_centro = origem
	_direcao = origem.direction_to(alvo)
	if _direcao == Vector2.ZERO:
		_direcao = Vector2(0, 1)
	_alcance = dados.alcance
	_meia_abertura = dados.meia_abertura
	rajada_numero += 1
	jogo.sons.tocar("vento")
	_sopro = 1.0
	jogo.horda.empurrar(_centro, _direcao, _alcance, _meia_abertura, dados.forca)
	jogo.horda.golpear_cone(_centro, _direcao, _alcance, _meia_abertura, dados.dano, false, 0.0)
	jogo.efeitos.leque(_centro, _direcao, _alcance, _meia_abertura, COR)
	var bico := _centro + _direcao * 0.8
	jogo.fagulhas.jorrar(Vector3(bico.x, 0.7, bico.y), _direcao, _meia_abertura, 10 + nivel * 3, Fagulhas.VENTO, _alcance * 2.4, 0.16, 0.5, 0.0, 0.3)


## Para onde a última rajada sopra o ponto, ou ZERO se ele ficou de fora.
## O vento sai do centro, como o empurrão que a horda recebe.
func rajada_em(ponto: Vector2) -> Vector2:
	if rajada_numero == 0 or ponto.distance_to(_centro) > _alcance:
		return Vector2.ZERO
	var rumo := _centro.direction_to(ponto)
	if rumo == Vector2.ZERO:
		return _direcao
	return rumo if absf(_direcao.angle_to(rumo)) <= _meia_abertura else Vector2.ZERO


func malha_item() -> Mesh:
	var m := Malha.new()
	_desenhar_corpo(m)
	m.transformacao = Transform3D(Basis.IDENTITY, EIXO)
	_desenhar_helice(m)
	return m.pronta()


## Flutua do outro lado do personagem. Parado, varre de um lado para o outro
## como ventilador de sala; na rajada vira para a horda, avança e acelera.
func _animar(dt: float) -> void:
	_sopro = maxf(0.0, _sopro - dt * 1.7)
	var agora := Time.get_ticks_msec() * 0.001
	var jogador := jogo.jogador
	var frente := Vector3(sin(jogador.rotation.y), 0, cos(jogador.rotation.y))
	var lado := Vector3(-frente.z, 0, frente.x)
	var forca := smoothstep(0.0, 0.6, _sopro)
	var destino := jogador.position + (lado * 1.05 - frente * 0.35) * (1.0 - forca) + Vector3(_direcao.x, 0, _direcao.y) * 0.75 * forca
	destino.y = lerpf(1.0 + sin(agora * 2.3 + 2.0) * 0.12, 0.8, forca)
	var falta := acompanhar(_aparelho, destino, lerpf(5.0, 18.0, forca), dt)
	var rumo := jogador.rotation.y + sin(agora * 1.6) * 0.6
	if _sopro > 0.0:
		rumo = atan2(_direcao.x, _direcao.y)
		if _meia_abertura >= PI:
			rumo += (1.0 - _sopro) * TAU * 2.0
	_giro = lerp_angle(_giro, rumo, 1.0 - exp(-lerpf(6.0, 25.0, forca) * dt))
	var balanco := inclinar(falta, _giro)
	_aparelho.rotation = Vector3(balanco.x - 0.35 - forca * 0.15, _giro, balanco.z + sin(agora * 60.0) * 0.04 * forca)
	_aparelho.scale = Vector3.ONE * (TAMANHO + 0.25 * forca)
	_helice.rotation.z = wrapf(_helice.rotation.z - dt * lerpf(7.0, 34.0, forca), 0.0, TAU)


static func _desenhar_corpo(m: Malha) -> void:
	var claro := Color("eef2f7")
	var azul := Color("35a7c9")
	m.vara(Vector3(0, -0.57, 0), Vector3(0, -0.49, 0), 0.27, 0.2, 10, azul)
	m.vara(Vector3(0, -0.5, 0), Vector3(0, -0.2, -0.08), 0.06, 0.05, 6, claro)
	m.vara(Vector3(0, 0.12, -0.26), Vector3(0, 0.12, -0.06), 0.09, 0.15, 8, azul)
	m.caixa(Vector3(0, -0.46, 0.17), Vector3(0.14, 0.05, 0.06), Color("ffe27a"))
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0))
	for i in 10:
		var a := Vector3(cos(TAU * i / 10), sin(TAU * i / 10), 0)
		var b := Vector3(cos(TAU * (i + 1) / 10), sin(TAU * (i + 1) / 10), 0)
		var fora := a + b
		var frente := Vector3(0, 0, 0.09)
		var fundo := Vector3(0, 0, -0.07)
		m.quadro(a * 0.46 + fundo, b * 0.46 + fundo, b * 0.46 + frente, a * 0.46 + frente, fora, claro)
		m.quadro(a * 0.4 + fundo, b * 0.4 + fundo, b * 0.4 + frente, a * 0.4 + frente, -fora, claro)
		m.quadro(a * 0.4 + frente, b * 0.4 + frente, b * 0.46 + frente, a * 0.46 + frente, Vector3.BACK, azul)
		m.quadro(a * 0.4 + fundo, b * 0.4 + fundo, b * 0.46 + fundo, a * 0.46 + fundo, Vector3.FORWARD, claro)
	for i in 5:
		m.transformacao = Transform3D(Basis(Vector3.BACK, TAU * i / 5), Vector3(0, 0.12, 0))
		m.caixa(Vector3(0, 0.23, 0.1), Vector3(0.018, 0.4, 0.018), claro)
	m.transformacao = Transform3D.IDENTITY


static func _desenhar_helice(m: Malha) -> void:
	var de_pe := m.transformacao
	for i in 3:
		m.transformacao = de_pe * Transform3D(Basis(Vector3.BACK, TAU * i / 3), Vector3.ZERO)
		var raiz := Vector3(0.05, 0.03, 0.02)
		var larga := Vector3(0.24, 0.26, -0.02)
		var ponta := Vector3(-0.06, 0.36, 0.05)
		for lado: Vector3 in [Vector3.BACK, Vector3.FORWARD]:
			m.triangulo(raiz, larga, ponta, lado, Color("ff9a5c"))
			m.triangulo(raiz, ponta, Vector3(-0.06, 0.03, 0.02), lado, Color("f2703d"))
	m.transformacao = de_pe
	m.vara(Vector3(0, 0, -0.03), Vector3(0, 0, 0.09), 0.08, 0.05, 6, Color("ffe27a"))
