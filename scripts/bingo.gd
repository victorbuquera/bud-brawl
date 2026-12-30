class_name Bingo
extends Arma
## A arma da Dona Cida: o globo do bingo cospe bolinhas numeradas que quicam de
## um salgadinho para o outro.

const NIVEIS: Array[Dictionary] = [
	{ "bolinhas": 1, "quiques": 3, "intervalo": 0.75, "dano": 1.4, "texto": "" },
	{ "bolinhas": 1, "quiques": 4, "intervalo": 0.6, "dano": 1.6, "texto": "Quica mais e sai mais rápido.\nGlobo engraxado." },
	{ "bolinhas": 2, "quiques": 4, "intervalo": 0.6, "dano": 1.6, "texto": "Duas bolinhas por vez.\nDuas cartelas, por que não?" },
	{ "bolinhas": 2, "quiques": 6, "intervalo": 0.52, "dano": 2.4, "texto": "Quica bem mais e dói mais.\nBolinha de madeira maciça." },
	{ "bolinhas": 3, "quiques": 7, "intervalo": 0.45, "dano": 2.9, "texto": "Três bolinhas por vez.\nAs meninas estão impossíveis." },
]
const MAXIMO := 24
const ALCANCE := 9.0
const PULO := 4.5
const RAPIDEZ := 15.0
const RAIO := 0.55
const RODADAS := 6
const CORES: Array[Color] = [Color("e8505b"), Color("ffd23f"), Color("3fa9e8"), Color("7ed957"), Color("b06fe0")]


class Bolinha:
	var no := MeshInstance3D.new()
	var alvo := Vector2.ZERO
	var de := Vector2.ZERO
	var quiques := 0
	var parte := 0.0
	var viva := false


var _bolinhas: Array[Bolinha] = []
var _espera := 0.0
var _rodadas := 0
var _giro := 0.0
var _aparelho := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)


func nome() -> String:
	return "Globo do Bingo"


func icone() -> Texture2D:
	return preload("res://icones/bingo.svg")


func apresentacao() -> String:
	return "Bolinhas que quicam\nde um em um."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "A cada %d rodadas, BINGO: estoura em volta." % RODADAS


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_aparelho.mesh = malha_item()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position
	for i in MAXIMO:
		var b := Bolinha.new()
		b.no.mesh = _desenhar(CORES[i % CORES.size()])
		b.no.material_override = _aparelho.material_override
		b.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.no.hide()
		add_child(b.no)
		_bolinhas.append(b)


func avancar(dt: float) -> void:
	_espera -= dt
	var falta := boiar(_aparelho, PI * 0.5, 1.15, dt)
	_giro += dt * (4.0 if _espera > 0.0 else 1.5)
	_aparelho.rotation = inclinar(falta, 0.0) + Vector3(_giro, 0, 0)
	if _espera <= 0.0:
		_sortear()
	for b in _bolinhas:
		if b.viva:
			_mover(b, dt)


func _sortear() -> void:
	var dados := NIVEIS[nivel]
	var daqui := Vector2(_aparelho.position.x, _aparelho.position.z)
	var alvo: Variant = jogo.horda.mais_proximo(jogo.jogador.plano(), ALCANCE)
	if alvo == null:
		_espera = 0.1
		return
	_espera = dados.intervalo
	for i: int in dados.bolinhas:
		for b in _bolinhas:
			if not b.viva:
				b.viva = true
				b.de = daqui
				# As outras abrem para os lados e acham o próprio alvo.
				b.alvo = alvo if i == 0 else daqui + daqui.direction_to(alvo).rotated(0.8 * (1 if i % 2 else -1)) * minf(daqui.distance_to(alvo), 4.0)
				b.quiques = dados.quiques
				b.parte = 0.0
				b.no.position = Vector3(daqui.x, 1.0, daqui.y)
				b.no.show()
				break
	jogo.sons.tocar("quique", 1.5)
	_rodadas += 1
	if no_maximo() and _rodadas % RODADAS == 0:
		var centro := jogo.jogador.plano()
		jogo.horda.explodir(centro, 3.6, dados.dano * 2.0, false)
		jogo.efeitos.onda(centro, 3.6, Color(1.0, 0.82, 0.25, 0.85))
		jogo.fagulhas.estourar(Vector3(centro.x, 1.2, centro.y), 26, Fagulhas.FESTA, 6.0, 0.17, 0.8, 6.0)
		jogo.sons.tocar("conquista", 1.3)


func _mover(b: Bolinha, dt: float) -> void:
	var longe := maxf(b.de.distance_to(b.alvo), 0.6)
	b.parte += dt * RAPIDEZ / longe
	var onde := b.de.lerp(b.alvo, minf(b.parte, 1.0))
	b.no.position = Vector3(onde.x, 0.3 + sin(minf(b.parte, 1.0) * PI) * minf(1.1, longe * 0.35), onde.y)
	b.no.rotation.x += dt * 14.0
	if b.parte < 1.0:
		return
	var dano: float = NIVEIS[nivel].dano
	jogo.horda.explodir(onde, RAIO, dano, false)
	if jogo.tem(Gambiarra):
		jogo.horda.raio(onde, 2.6, 2, dano * 0.4)
		jogo.fagulhas.estourar(Vector3(onde.x, 0.6, onde.y), 3, Fagulhas.BRILHO, 3.0, 0.1, 0.25)
	b.quiques -= 1
	var proximo: Variant = _outro(onde) if b.quiques > 0 else null
	if proximo == null:
		b.viva = false
		b.no.hide()
		return
	b.de = onde
	b.alvo = proximo
	b.parte = 0.0


## Um alvo perto daqui que não seja o que acabou de levar.
func _outro(onde: Vector2) -> Variant:
	var giro := randf() * TAU
	for i in 3:
		var perto: Variant = jogo.horda.mais_proximo(onde + Vector2.from_angle(giro + TAU * i / 3.0) * 1.9, PULO - 1.9)
		if perto != null and onde.distance_to(perto) > RAIO:
			return perto
	return null


static func _desenhar(cor: Color) -> ArrayMesh:
	var m := Malha.new()
	m.bola(Vector3.ZERO, Vector3.ONE * 0.2, 9, 6, cor)
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(0, 0, lado * 0.17), Vector3(0.2, 0.2, 0.08), Color("fdf6e6"))
		m.caixa(Vector3(0, 0, lado * 0.215), Vector3(0.05, 0.13, 0.02), Color("21182f"))
	return m.pronta()


## Gaiola de arame cheia de bolinhas, com a manivela do lado.
func malha_item() -> Mesh:
	var m := Malha.new()
	for i in 8:
		var a := TAU * i / 8.0
		var antes := Vector3(-0.34, 0, 0)
		for k in range(1, 7):
			var t := PI * k / 6.0
			var p := Vector3(-0.34 * cos(t), 0.38 * sin(t) * cos(a), 0.38 * sin(t) * sin(a))
			m.vara(antes, p, 0.016, 0.016, 4, Color("ffd23f"))
			antes = p
	for i in 7:
		m.bola(Vector3(0.13 * cos(i * 2.4), -0.12 + 0.05 * (i % 3), 0.15 * sin(i * 2.4)), Vector3.ONE * 0.095, 7, 5, CORES[i % CORES.size()])
	m.vara(Vector3(-0.48, 0, 0), Vector3(0.52, 0, 0), 0.03, 0.03, 5, Color("b9c6d6"))
	m.vara(Vector3(0.52, 0, 0), Vector3(0.52, 0.2, 0), 0.03, 0.03, 5, Color("b9c6d6"))
	m.bola(Vector3(0.58, 0.2, 0), Vector3(0.09, 0.055, 0.055), 6, 4, Color("e8505b"))
	return m.pronta()
