class_name Trepadeira
extends Arma
## Galhos de maconha brotam embaixo da horda, prendem e machucam. A fumaça do
## cachimbo faz o emaranhado durar mais; a tesoura o corta em folhas afiadas.

const NIVEIS: Array[Dictionary] = [
	{ "galhos": 1, "intervalo": 3.6, "raio": 1.5, "dano": 0.6, "texto": "" },
	{ "galhos": 1, "intervalo": 3.2, "raio": 1.8, "dano": 0.8, "texto": "Emaranhado maior.\nCresceu até no escuro." },
	{ "galhos": 2, "intervalo": 3.2, "raio": 1.8, "dano": 0.9, "texto": "Dois por vez.\nO síndico quer conversar." },
	{ "galhos": 2, "intervalo": 2.8, "raio": 2.1, "dano": 1.4, "texto": "Maiores e bem mais fortes.\nEngoliu um poste." },
	{ "galhos": 3, "intervalo": 2.5, "raio": 2.4, "dano": 1.8, "texto": "Três emaranhados gigantes.\nVirou reserva ambiental." },
]
const MAXIMO := 6
const DURACAO := 2.8
const ENTRE_APERTOS := 0.4
const PRENDE := 0.6
const ALCANCE := 7.5
const RAIO_DESENHO := 1.4
const DANO_NA_FUMACA := 1.6


class Galho:
	var no := MeshInstance3D.new()
	var lugar := Vector2.ZERO
	var resta := 0.0
	var idade := 0.0
	var raio := 0.0
	var dano := 0.0
	var aperto := 0.0


var _galhos: Array[Galho] = []
var _espera := 0.6


func nome() -> String:
	return "Trepadeira"


func icone() -> Texture2D:
	return preload("res://icones/trepadeira.svg")


func apresentacao() -> String:
	return "Galhos de maconha brotam\ne prendem a horda."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Ao murchar, estoura em espinhos."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	var malha := Malha.new()
	Planta.galhos(malha, RAIO_DESENHO)
	var pronta := malha.pronta()
	var material := Malha.material()
	for i in MAXIMO:
		var g := Galho.new()
		g.no.mesh = pronta
		g.no.material_override = material
		g.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.no.visible = false
		add_child(g.no)
		_galhos.append(g)


func avancar(dt: float) -> void:
	var cachimbo := jogo.arma(Cachimbo) as Cachimbo
	for g in _galhos:
		if g.resta > 0.0:
			_apertar(g, cachimbo, dt)
	_espera = maxf(0.0, _espera - dt)
	if _espera <= 0.0:
		_brotar()


func _brotar() -> void:
	var dados := NIVEIS[nivel]
	var perto := Array(jogo.horda.posicoes()).filter(func(p: Vector2) -> bool: return p.distance_to(jogo.jogador.plano()) < ALCANCE)
	if perto.is_empty():
		return
	_espera = dados.intervalo
	jogo.sons.tocar("brotar")
	for i: int in dados.galhos:
		for g in _galhos:
			if g.resta > 0.0:
				continue
			g.lugar = perto.pick_random()
			g.raio = dados.raio
			g.dano = dados.dano
			g.resta = DURACAO
			g.idade = 0.0
			g.aperto = 0.0
			g.no.position = Vector3(g.lugar.x, 0, g.lugar.y)
			g.no.rotation.y = randf() * TAU
			g.no.scale = Vector3.ONE * 0.01
			g.no.visible = true
			jogo.fagulhas.estourar(Vector3(g.lugar.x, 0.2, g.lugar.y), 8, Fagulhas.POEIRA, 3.0, 0.18, 0.5)
			break


func _apertar(g: Galho, cachimbo: Cachimbo, dt: float) -> void:
	var na_fumaca := cachimbo != null and cachimbo.nuvens_vivas().any(func(n: Cachimbo.Nuvem) -> bool: return n.lugar.distance_to(g.lugar) < n.tamanho + g.raio)
	g.idade += dt
	g.resta -= dt * (0.45 if na_fumaca else 1.0)
	if g.resta <= 0.0:
		g.no.visible = false
		if no_maximo():
			estourar(g.lugar, 8, g.dano * 1.5, Principal.LAMINA)
		return
	var brota := 1.0 - exp(-10.0 * g.idade) * cos(g.idade * 14.0)
	var largo := g.raio / RAIO_DESENHO
	var alto := clampf(minf(brota, g.resta / 0.3), 0.01, 1.3)
	g.no.scale = Vector3(largo * (1.0 + 0.04 * sin(g.idade * 9.0)), alto, largo * (1.0 + 0.04 * sin(g.idade * 9.0)))
	g.aperto -= dt
	if g.aperto <= 0.0:
		g.aperto += ENTRE_APERTOS
		jogo.horda.enredar(g.lugar, g.raio, g.dano * (DANO_NA_FUMACA if na_fumaca else 1.0), PRENDE)


## Corta os galhos dentro do cone e devolve onde estavam.
func podar(centro: Vector2, frente: Vector2, alcance: float, meia_abertura: float) -> PackedVector2Array:
	var cortados := PackedVector2Array()
	for g in _galhos:
		var ate := g.lugar - centro
		if g.resta <= 0.0 or ate.length() > alcance + g.raio:
			continue
		if ate.length() > g.raio and absf(frente.angle_to(ate)) > meia_abertura + asin(minf(1.0, g.raio / ate.length())):
			continue
		g.resta = 0.0
		g.no.visible = false
		cortados.append(g.lugar)
	return cortados


func malha_item() -> Mesh:
	var m := Malha.new()
	m.transformacao = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.5), Vector3(0, -0.3, 0))
	Planta.galhos(m, 0.8)
	return m.pronta()
