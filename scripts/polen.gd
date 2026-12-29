class_name Polen
extends Arma
## Uma flor sopra nuvens de pólen dourado que deixam a horda tonta: rodando
## sem rumo, ninguém morde.

const NIVEIS: Array[Dictionary] = [
	{ "nuvens": 1, "intervalo": 3.4, "raio": 1.5, "dano": 0.35, "tontura": 1.2, "texto": "" },
	{ "nuvens": 1, "intervalo": 3.0, "raio": 1.8, "dano": 0.45, "tontura": 1.5, "texto": "Nuvem maior e mais zonza.\nAtchim." },
	{ "nuvens": 2, "intervalo": 3.0, "raio": 1.9, "dano": 0.55, "tontura": 1.7, "texto": "Duas nuvens por sopro.\nPrimavera chegou." },
	{ "nuvens": 2, "intervalo": 2.6, "raio": 2.2, "dano": 0.8, "tontura": 2.0, "texto": "Mais forte e mais tempo.\nAntialérgico em falta." },
	{ "nuvens": 3, "intervalo": 2.4, "raio": 2.5, "dano": 1.0, "tontura": 2.5, "texto": "Três nuvens enormes.\nAté a abelha desistiu." },
]
const MAXIMO := 10
const DURACAO := 3.6
const ENTRE_BATIDAS := 0.5
const ALCANCE := 9.0
const RAPIDEZ := 7.0
const FATOR_VENTO := 1.35
## Debaixo da Quantum Board o pólen brilha e queima.
const FATOR_LUZ := 2.2
const GRAOS := 7
const COR := Color("ffd84a")
const COR_ACESA := Color("ff9af0")

var _nuvens: Array[Cachimbo.Nuvem] = []
var _espera := 0.6
var _sopro := 0.0
var _giro := 0.0
var _aparelho := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)
	var placa := PlaneMesh.new()
	placa.size = Vector2(2, 2)
	for i in MAXIMO:
		var n := Cachimbo.Nuvem.new()
		n.material.shader = preload("res://shaders/fumaca.gdshader")
		n.material.set_shader_parameter("semente", i * 5.3 + 1.0)
		n.no.mesh = placa
		n.no.material_override = n.material
		n.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.no.visible = false
		add_child(n.no)
		_nuvens.append(n)


func nome() -> String:
	return "Pólen"


func icone() -> Texture2D:
	return preload("res://icones/polen.svg")


func apresentacao() -> String:
	return "Nuvem dourada que deixa\na larica tonta."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Ao sumir, a nuvem estoura em sementes."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_aparelho.mesh = malha_item()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position


func aceso() -> bool:
	return jogo.tem(QuantumBoard)


func avancar(dt: float) -> void:
	_sopro = maxf(0.0, _sopro - dt * 3.0)
	var falta := boiar(_aparelho, -1.4, 1.5, dt)
	_giro = lerp_angle(_giro, jogo.jogador.rotation.y, 1.0 - exp(-4.0 * dt))
	_aparelho.rotation = inclinar(falta, _giro) + Vector3(0.25, _giro, 0)
	_aparelho.scale = Vector3.ONE * (0.8 + 0.3 * sin(_sopro * PI))
	for n in _nuvens:
		if n.resta > 0.0:
			_cuidar(n, dt)
	_espera = maxf(0.0, _espera - dt)
	if _espera <= 0.0:
		_soprar()


func _soprar() -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	var perto: Variant = jogo.horda.mais_proximo(centro, ALCANCE)
	if perto == null:
		return
	_espera = dados.intervalo
	_sopro = 1.0
	jogo.sons.tocar("baforada", 1.4)
	var alvos: Array[Vector2] = [perto]
	var outros: Array = Array(jogo.horda.posicoes()).filter(func(p: Vector2) -> bool: return p.distance_to(centro) < ALCANCE and p.distance_to(perto) > dados.raio)
	outros.shuffle()
	for i: int in dados.nuvens - 1:
		alvos.append(outros[i] if i < outros.size() else perto + Vector2.from_angle(randf() * TAU) * dados.raio)
	for alvo in alvos:
		_nova(Vector2(_aparelho.position.x, _aparelho.position.z), alvo, dados)


func _nova(de: Vector2, alvo: Vector2, dados: Dictionary) -> void:
	for n in _nuvens:
		if n.resta > 0.0:
			continue
		n.lugar = de
		n.rumo = alvo
		n.raio = dados.raio * (FATOR_VENTO if jogo.tem(Ventilador) else 1.0)
		n.dano = dados.dano
		n.resta = DURACAO
		n.idade = 0.0
		n.tamanho = 0.3
		n.tosse = 0.25
		n.material.set_shader_parameter("cor", COR_ACESA if aceso() else COR)
		n.material.set_shader_parameter("sombra", Color("c94fd0") if aceso() else Color("d9922a"))
		n.no.visible = true
		return


func _cuidar(n: Cachimbo.Nuvem, dt: float) -> void:
	n.idade += dt
	n.resta -= dt
	n.lugar = n.lugar.move_toward(n.rumo, RAPIDEZ * dt)
	n.tamanho = lerpf(n.tamanho, n.raio, 1.0 - exp(-4.0 * dt))
	n.no.visible = n.resta > 0.0
	n.no.position = Vector3(n.lugar.x, 0.95, n.lugar.y)
	n.no.scale = Vector3.ONE * n.tamanho * 1.15
	n.material.set_shader_parameter("forca", minf(1.0, n.resta / 0.7))
	n.tosse -= dt
	if n.tosse <= 0.0:
		n.tosse += ENTRE_BATIDAS
		jogo.horda.entontecer(n.lugar, n.tamanho * 0.9, n.dano * (FATOR_LUZ if aceso() else 1.0), NIVEIS[nivel].tontura)
		jogo.fagulhas.estourar(Vector3(n.lugar.x, 0.9, n.lugar.y), 3, Fagulhas.LED if aceso() else Fagulhas.OURO, n.tamanho * 1.5, 0.12, 0.7, -0.4)
	if n.resta <= 0.0 and no_maximo():
		estourar(n.lugar, GRAOS, n.dano * 2.0, Principal.SEMENTE)


## Flor de cultivo com os estames carregados de pólen.
func malha_item() -> Mesh:
	var m := Malha.new()
	m.vara(Vector3(0, -0.45, 0), Vector3(0, 0, 0), 0.05, 0.06, 5, Planta.ESCURO)
	Planta.saia(m, -0.1, 0.5, 5, -0.2)
	for i in 6:
		var a := TAU * i / 6.0
		m.bola(Vector3(cos(a) * 0.2, 0.12, sin(a) * 0.2), Vector3(0.15, 0.2, 0.15), 6, 4, Color("d8e86a"))
		m.vara(Vector3(cos(a) * 0.12, 0.2, sin(a) * 0.12), Vector3(cos(a) * 0.32, 0.5, sin(a) * 0.32), 0.02, 0.02, 3, Color("fff0a0"))
		m.bola(Vector3(cos(a) * 0.32, 0.52, sin(a) * 0.32), Vector3.ONE * 0.075, 5, 3, Color("ffc42e"))
	m.bola(Vector3(0, 0.3, 0), Vector3(0.2, 0.24, 0.2), 7, 4, Color("ffd84a"))
	return m.pronta()
