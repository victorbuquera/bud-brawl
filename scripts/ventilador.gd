class_name Ventilador
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "alcance": 4.0, "forca": 18.0, "meia_abertura": 0.5, "intervalo": 2.6, "texto": "" },
	{ "alcance": 4.8, "forca": 22.0, "meia_abertura": 0.6, "intervalo": 2.6, "texto": "Sopra mais forte e mais longe.\nSaiu do modo soninho." },
	{ "alcance": 5.5, "forca": 26.0, "meia_abertura": 0.8, "intervalo": 2.2, "texto": "Leque maior e mais frequente.\nTiraram o pó da hélice." },
	{ "alcance": 6.2, "forca": 30.0, "meia_abertura": 1.05, "intervalo": 1.9, "texto": "Vento largo, forte e frequente.\nA conta de luz chorou." },
	{ "alcance": 7.0, "forca": 34.0, "meia_abertura": PI, "intervalo": 1.7, "texto": "Sopra para todos os lados.\nFuracão de 110 volts." },
]
const COR := Color(0.75, 0.93, 1.0, 0.5)

## Sobe a cada rajada. Quem reage ao vento guarda o último número visto, porque
## a ordem em que as armas avançam muda de partida para partida.
var rajada_numero := 0

var _espera := 0.0
var _centro := Vector2.ZERO
var _direcao := Vector2.ZERO
var _alcance := 0.0
var _meia_abertura := 0.0


func nome() -> String:
	return "Ventilador"


func icone() -> Texture2D:
	return preload("res://icones/ventilador.svg")


func apresentacao() -> String:
	return "Empurra a horda com vento."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func avancar(dt: float) -> void:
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
	jogo.horda.empurrar(_centro, _direcao, _alcance, _meia_abertura, dados.forca)
	jogo.efeitos.leque(_centro, _direcao, _alcance, _meia_abertura, COR)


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
	var claro := Color("eef2f7")
	var azul := Color("35a7c9")
	m.caixa(Vector3(0, -0.52, 0), Vector3(0.5, 0.08, 0.36), azul)
	m.caixa(Vector3(0, -0.36, -0.06), Vector3(0.1, 0.28, 0.1), claro)
	m.caixa(Vector3(0, 0.12, -0.16), Vector3(0.22, 0.22, 0.16), azul)
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0))
	for i in 8:
		var a := Vector3(cos(TAU * i / 8), sin(TAU * i / 8), 0)
		var b := Vector3(cos(TAU * (i + 1) / 8), sin(TAU * (i + 1) / 8), 0)
		var fora := a + b
		var frente := Vector3(0, 0, 0.09)
		var fundo := Vector3(0, 0, -0.07)
		m.quadro(a * 0.46 + fundo, b * 0.46 + fundo, b * 0.46 + frente, a * 0.46 + frente, fora, claro)
		m.quadro(a * 0.39 + fundo, b * 0.39 + fundo, b * 0.39 + frente, a * 0.39 + frente, -fora, claro)
		m.quadro(a * 0.39 + frente, b * 0.39 + frente, b * 0.46 + frente, a * 0.46 + frente, Vector3.BACK, claro)
		m.quadro(a * 0.39 + fundo, b * 0.39 + fundo, b * 0.46 + fundo, a * 0.46 + fundo, Vector3.FORWARD, claro)
	for i in 3:
		var giro := Basis(Vector3.BACK, TAU * i / 3)
		var raiz := giro * Vector3(0.05, 0.03, 0.02)
		var larga := giro * Vector3(0.24, 0.28, -0.02)
		var ponta := giro * Vector3(-0.06, 0.36, 0.05)
		for lado: Vector3 in [Vector3.BACK, Vector3.FORWARD]:
			m.triangulo(raiz, larga, ponta, lado, azul)
			m.triangulo(raiz, ponta, giro * Vector3(-0.06, 0.03, 0.02), lado, Color("2787a6"))
	m.caixa(Vector3(0, 0, 0.03), Vector3(0.13, 0.13, 0.12), Color("ffe27a"))
	return m.pronta()
