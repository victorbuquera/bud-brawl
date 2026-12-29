class_name Sementes
extends Arma
## Pacote de sementes: joga no meio da horda e cada uma vira uma mudinha de
## maconha que atira. Com o regador ou na chuva, crescem depressa e atiram em dobro.

const NIVEIS: Array[Dictionary] = [
	{ "mudas": 2, "intervalo": 5.0, "cadencia": 0.8, "dano": 0.8, "texto": "" },
	{ "mudas": 3, "intervalo": 5.0, "cadencia": 0.75, "dano": 0.9, "texto": "Três sementes por vez.\nVeio uma de brinde." },
	{ "mudas": 3, "intervalo": 4.2, "cadencia": 0.6, "dano": 1.1, "texto": "Atiram mais rápido.\nSementes selecionadas." },
	{ "mudas": 4, "intervalo": 4.0, "cadencia": 0.55, "dano": 1.6, "texto": "Quatro mudas mais fortes.\nJá virou horta." },
	{ "mudas": 6, "intervalo": 3.6, "cadencia": 0.45, "dano": 1.9, "texto": "Seis de uma vez.\nLatifúndio relâmpago." },
]
const MAXIMO := 12
const DURACAO := 7.0
const VOO := 0.45
const CRESCER := 1.0
const ALCANCE := 5.5
const RAPIDEZ := 15.0
const PERTO := 1.6
const LONGE := 4.0


class Muda:
	var no := MeshInstance3D.new()
	var de := Vector3.ZERO
	var ate := Vector3.ZERO
	var idade := 0.0
	var resta := 0.0
	var espera := 0.0


var _mudas: Array[Muda] = []
var _espera := 0.5


func nome() -> String:
	return "Pacote de sementes"


func icone() -> Texture2D:
	return preload("res://icones/sementes.svg")


func apresentacao() -> String:
	return "Joga sementes que viram\nmudinhas e atiram."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Ao murchar, a mudinha explode."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	var m := Malha.new()
	Planta.muda(m)
	var malha := m.pronta()
	var material := Malha.material()
	for i in MAXIMO:
		var muda := Muda.new()
		muda.no.mesh = malha
		muda.no.material_override = material
		muda.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		muda.no.visible = false
		add_child(muda.no)
		_mudas.append(muda)


func avancar(dt: float) -> void:
	var adubada := jogo.regando()
	for m in _mudas:
		if m.resta > 0.0:
			_cuidar(m, adubada, dt)
	_espera = maxf(0.0, _espera - dt)
	if _espera <= 0.0 and jogo.horda.mais_proximo(jogo.jogador.plano(), ALCANCE + LONGE) != null:
		_jogar()


func _jogar() -> void:
	var dados := NIVEIS[nivel]
	_espera = dados.intervalo
	jogo.sons.tocar("plantar", 1.2)
	var inicio := randf() * TAU
	var faltam: int = dados.mudas
	for m in _mudas:
		if faltam == 0:
			return
		if m.resta > 0.0:
			continue
		faltam -= 1
		var onde := jogo.jogador.plano() + Vector2.from_angle(inicio + TAU * faltam / float(dados.mudas)) * randf_range(PERTO, LONGE)
		onde = jogo.horda.afastar(onde.clampf(-Mapa.MEIA_ARENA + 1.0, Mapa.MEIA_ARENA - 1.0), 0.4)
		m.de = jogo.jogador.position + Vector3.UP
		m.ate = Vector3(onde.x, 0, onde.y)
		m.idade = 0.0
		m.resta = DURACAO
		m.espera = 0.0
		m.no.visible = true


func _cuidar(m: Muda, adubada: bool, dt: float) -> void:
	var antes := m.idade
	m.idade += dt
	if m.idade < VOO:
		var t := m.idade / VOO
		m.no.position = m.de.lerp(m.ate, t) + Vector3.UP * sin(t * PI) * 1.6
		m.no.scale = Vector3.ONE * 0.25
		m.no.rotation = Vector3(t * TAU, 0, 0)
		return
	if antes < VOO:
		m.no.position = m.ate
		m.no.rotation = Vector3.ZERO
		jogo.fagulhas.estourar(m.ate + Vector3.UP * 0.2, 6, Fagulhas.POEIRA, 2.2, 0.13, 0.4)
	m.resta -= dt
	if m.resta <= 0.0:
		m.no.visible = false
		if no_maximo():
			var onde := Vector2(m.ate.x, m.ate.z)
			jogo.horda.explodir(onde, 1.8, NIVEIS[nivel].dano * 2.0, false)
			jogo.efeitos.onda(onde, 1.8, Color(0.55, 0.9, 0.4, 0.7))
		return
	var crescida := minf(1.0, (m.idade - VOO) / (CRESCER * (0.35 if adubada else 1.0)))
	m.no.scale = Vector3.ONE * clampf(minf(0.25 + 0.85 * crescida, m.resta / 0.3), 0.01, 1.1) * (1.2 if adubada else 1.0)
	m.no.rotation.z = sin(m.idade * 4.0) * 0.08
	m.espera -= dt
	if crescida < 1.0 or m.espera > 0.0:
		return
	var origem := Vector2(m.ate.x, m.ate.z)
	var alvo: Variant = jogo.horda.mais_proximo(origem, ALCANCE)
	if alvo == null:
		m.espera = 0.15
		return
	var dados := NIVEIS[nivel]
	m.espera = dados.cadencia
	var rumo := origem.direction_to(alvo) if origem.distance_squared_to(alvo) > 0.0001 else Vector2.DOWN
	jogo.sons.tocar("cuspe", 1.2)
	for desvio: float in ([-0.12, 0.12] if adubada else [0.0]):
		jogo.horda.atirar(origem + rumo * 0.3, rumo.rotated(desvio), RAPIDEZ, dados.dano, ALCANCE * 1.1 / RAPIDEZ, Principal.SEMENTE)


## Saquinho de papel com a folha desenhada.
func malha_item() -> Mesh:
	var m := Malha.new()
	m.caixa(Vector3(0, 0, 0), Vector3(0.6, 0.8, 0.16), Color("f2dca8"))
	m.caixa(Vector3(0, 0.42, 0), Vector3(0.62, 0.1, 0.18), Color("c98f4a"))
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, -0.12, 0.1))
	Planta.folha(m, 0.4)
	return m.pronta()
