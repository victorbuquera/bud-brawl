class_name Folha
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "folhas": 1, "pontas": 3, "tamanho": 0.85, "orbita": 1.7, "dano": 1.0, "texto": "" },
	{ "folhas": 1, "pontas": 3, "tamanho": 1.15, "orbita": 1.9, "dano": 1.0, "texto": "Folha maior.
A larica contra-atacou." },
	{ "folhas": 2, "pontas": 5, "tamanho": 1.35, "orbita": 2.2, "dano": 1.0, "texto": "Duas folhas, de 5 pontas.
O salgadinho vai sentir." },
	{ "folhas": 2, "pontas": 5, "tamanho": 1.6, "orbita": 2.5, "dano": 2.0, "texto": "Maiores e com o dobro do dano.
O pacote abre sozinho." },
	{ "folhas": 3, "pontas": 7, "tamanho": 1.9, "orbita": 2.9, "dano": 2.0, "texto": "Três folhas, de 7 pontas.
Corre, nacho!" },
]
const ANGULOS := {
	3: [0.0, 0.95, -0.95],
	5: [0.0, 0.72, -0.72, 1.45, -1.45],
	7: [0.0, 0.6, -0.6, 1.2, -1.2, 1.95, -1.95],
}
## Comprimento do talo em relação ao tamanho da folha.
const TALO := 0.41
const ALTURA := 0.45
const MAXIMO_DE_FOLHAS := 3
const ENTRE_LASCAS := 0.07
const VELOCIDADE_ORBITA := 2.6
const VELOCIDADE_GIRO := 6.0

var _orbita := 0.0
var _lasca := 0.0
var _material := Malha.material()
var _figuras: Array[MeshInstance3D] = []


## A posição e o giro deste nó são os da primeira folha; as outras são cópias
## espalhadas na volta, por isso cada figura se coloca no mundo por conta própria.
func _init() -> void:
	_material.set_shader_parameter("cor_pisca", Color("fff3a8"))
	for i in MAXIMO_DE_FOLHAS:
		var figura := MeshInstance3D.new()
		figura.material_override = _material
		figura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		figura.top_level = true
		figura.visible = false
		add_child(figura)
		_figuras.append(figura)


func nome() -> String:
	return "Folha"


func icone() -> Texture2D:
	return preload("res://icones/folha.svg")


func apresentacao() -> String:
	return "Gira em volta de você e corta."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func malha_item() -> Mesh:
	return _desenhar(NIVEIS[0], _cores())


func equipar() -> void:
	definir_nivel(nivel)


func desequipar() -> void:
	jogo.horda.definir_folha(PackedVector2Array(), Vector2.ZERO, 0.0, 0.0, false, 1)


func evoluir() -> void:
	if nivel + 1 < NIVEIS.size():
		definir_nivel(nivel + 1)


func _dados() -> Dictionary:
	return NIVEIS[nivel]


func _queima() -> bool:
	return false


## Metade clara, metade escura e talo.
func _cores() -> Array[Color]:
	return [Color("4fc24a"), Color("2f9440"), Color("2f7a35")]


static func pontas(dados: Dictionary) -> PackedVector2Array:
	var saida := PackedVector2Array()
	for a: float in ANGULOS[dados.pontas]:
		saida.append(Vector2(sin(a), cos(a)) * float(dados.tamanho) * (1.0 - 0.27 * absf(a) / 1.95 * 1.6) + base(dados))
	return saida


## Onde as pontas se juntam. O giro acontece no meio da folha inteira, com
## talo, e não aqui; por isso a base fica recuada.
static func base(dados: Dictionary) -> Vector2:
	return Vector2(0, -float(dados.tamanho) * (1.0 - TALO) * 0.5)


static func meia_largura(dados: Dictionary) -> float:
	return dados.tamanho * 0.13


func definir_nivel(n: int) -> void:
	nivel = n
	var dados := _dados()
	var malha := _desenhar(dados, _cores())
	for i in _figuras.size():
		_figuras[i].mesh = malha
		_figuras[i].visible = i < dados.folhas
	var golpes := pontas(dados)
	# O talo também corta; termina antes porque a ponta do golpe é arredondada.
	golpes.append(base(dados) + Vector2(0, meia_largura(dados) - dados.tamanho * TALO))
	jogo.horda.definir_folha(golpes, base(dados), meia_largura(dados), dados.dano, _queima(), dados.folhas)


func avancar(dt: float) -> void:
	var jogador := jogo.jogador.position
	_orbita = wrapf(_orbita + VELOCIDADE_ORBITA * dt, 0.0, TAU)
	rotation.y = wrapf(rotation.y + VELOCIDADE_GIRO * dt, 0.0, TAU)
	var raio: float = _dados().orbita
	position = Vector3(jogador.x + sin(_orbita) * raio, ALTURA, jogador.z + cos(_orbita) * raio)
	for i in quantas():
		var onde := lugar(i)
		_figuras[i].position = Vector3(onde.x, ALTURA, onde.y)
		_figuras[i].rotation.y = rotation.y
	_lasca -= dt
	if _lasca <= 0.0:
		_lasca = ENTRE_LASCAS
		_soltar_lasca()


func quantas() -> int:
	return _dados().folhas


## Onde está a folha de número `i`; o C++ faz a mesma conta para o corte.
func lugar(i: int) -> Vector2:
	var centro := jogo.jogador.plano()
	return centro + (Vector2(position.x, position.z) - centro).rotated(-TAU * i / quantas())


func distancia_ate(ponto: Vector2) -> float:
	var menor := INF
	for i in quantas():
		menor = minf(menor, ponto.distance_to(lugar(i)))
	return menor


func _soltar_lasca() -> void:
	var ponta: Vector2 = Array(pontas(_dados())).pick_random().rotated(-rotation.y)
	var onde := lugar(randi() % quantas()) + ponta * 0.9
	var embora := ponta.orthogonal().normalized() * 1.2
	jogo.fagulhas.soltar(Vector3(onde.x, ALTURA, onde.y), Vector3(embora.x, 0.8, embora.y), (Fagulhas.FOGO if _queima() else Fagulhas.VERDES).pick_random(), 0.13, 0.5, 3.0, 0.45)


static func _desenhar(dados: Dictionary, cores: Array[Color]) -> ArrayMesh:
	var m := Malha.new()
	var largura := meia_largura(dados)
	var meio := base(dados)
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(meio.x, 0, meio.y))
	var i := 0
	for ponta_girando in pontas(dados):
		var ponta := ponta_girando - meio
		var fim := Vector3(ponta.x, 0, ponta.y)
		var lado := Vector3(ponta.y, 0, -ponta.x).normalized() * largura
		var altura := Vector3.UP * (0.08 + 0.01 * i)
		var barriga := fim * 0.45
		for s: float in [-1.0, 1.0]:
			var cor := cores[0] if s > 0 else cores[1]
			var borda := barriga + lado * s
			m.triangulo(Vector3.ZERO, borda, barriga + altura, Vector3.UP, cor)
			m.triangulo(borda, fim, barriga + altura, Vector3.UP, cor)
			for d in 2:
				var base := fim * (0.5 + 0.2 * d) + lado * s * (0.85 - 0.35 * d)
				m.triangulo(base, base + fim * 0.13 + lado * s * 0.45, base + fim * 0.17 - lado * s * 0.2, Vector3.UP, cor)
		i += 1
	var t: float = dados.tamanho
	m.caixa(Vector3(0, 0, -t * TALO * 0.5), Vector3(t * 0.05, 0.05, t * TALO), cores[2])
	return m.pronta()
