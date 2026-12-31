class_name Folha
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "folhas": 1, "pontas": 3, "tamanho": 0.85, "orbita": 1.7, "dano": 1.0, "texto": "" },
	{ "folhas": 1, "pontas": 3, "tamanho": 1.05, "orbita": 1.85, "dano": 1.0, "texto": "Folha com resina.
A larica contra-atacou." },
	{ "folhas": 2, "pontas": 5, "tamanho": 1.35, "orbita": 2.2, "dano": 1.0, "texto": "Duas folhas, de 5 pontas.
O salgadinho vai sentir." },
	{ "folhas": 2, "pontas": 5, "tamanho": 1.5, "orbita": 2.4, "dano": 1.6, "texto": "A roda abre e fecha.
O pacote abre sozinho." },
	{ "folhas": 3, "pontas": 7, "tamanho": 1.9, "orbita": 2.9, "dano": 2.0, "texto": "Três folhas, de 7 pontas.
Corre, nacho!" },
]
const JEITOS := {
	1: "resina: quem é cortado fica grudento e lento.",
	3: "a roda abre e fecha: corta longe e perto.",
}
## Segundos que a resina segura.
const GRUDE := 1.3
## Quanto a roda abre e fecha, e em que ritmo.
const FOLEGO := 0.32
const RITMO_DO_FOLEGO := 1.5
## Deitada para fora na curva, como quem faz uma volta rápida.
const TOMBO := 0.22
const ANGULOS := {
	3: [0.0, 0.95, -0.95],
	5: [0.0, 0.72, -0.72, 1.45, -1.45],
	7: [0.0, 0.6, -0.6, 1.2, -1.2, 1.95, -1.95],
}
## Comprimento do talo em relação ao tamanho da folha.
const TALO := 0.41
const ALTURA := 0.45
const MAXIMO_DE_FOLHAS := 3
## Dentes da serra em cada lado de uma ponta.
const DENTES := 5
const ENTRE_LASCAS := 0.07
const ENTRE_LAMINAS := 0.35
const VELOCIDADE_ORBITA := 2.6
const VELOCIDADE_GIRO := 6.0

var _orbita := 0.0
var _folego := 0.0
var _lasca := 0.0
var _lamina := 0.0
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


func bonus_maximo() -> String:
	return "As folhas soltam lâminas pelas pontas."


func evoluir() -> void:
	if nivel + 1 < NIVEIS.size():
		definir_nivel(nivel + 1)


func _dados() -> Dictionary:
	return NIVEIS[nivel]


func _rapidez_orbita() -> float:
	return VELOCIDADE_ORBITA


func _rapidez_giro() -> float:
	return VELOCIDADE_GIRO


func _queima() -> bool:
	return false


## Metade clara, metade escura e talo; com resina, também a cor do fio.
func _cores() -> Array[Color]:
	var cores: Array[Color] = [Color("4fc24a"), Color("2f9440"), Color("2f7a35")]
	if tem_jeito(1):
		cores.append(Color("ffb52e"))
	return cores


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
	jogo.horda.definir_folha(golpes, base(dados), meia_largura(dados), dados.dano, _queima(), dados.folhas, GRUDE if tem_jeito(1) else 0.0)


func avancar(dt: float) -> void:
	var jogador := jogo.jogador.position
	_orbita = wrapf(_orbita + _rapidez_orbita() * dt, 0.0, TAU)
	rotation.y = wrapf(rotation.y + _rapidez_giro() * dt, 0.0, TAU)
	_folego = wrapf(_folego + RITMO_DO_FOLEGO * dt, 0.0, TAU)
	var raio: float = _dados().orbita * (1.0 + FOLEGO * sin(_folego) if tem_jeito(3) else 1.0)
	position = Vector3(jogador.x + sin(_orbita) * raio, ALTURA, jogador.z + cos(_orbita) * raio)
	for i in quantas():
		var onde := lugar(i)
		var fora := jogo.jogador.plano().direction_to(onde)
		_figuras[i].position = Vector3(onde.x, ALTURA + 0.07 * sin(_orbita * 3.0 + i * 2.1), onde.y)
		_figuras[i].basis = Basis(Vector3(fora.y, 0, -fora.x), -TOMBO) * Basis(Vector3.UP, rotation.y)
	_lasca -= dt
	if _lasca <= 0.0:
		_lasca = ENTRE_LASCAS
		_soltar_lasca()
	_lamina -= dt
	if no_maximo() and _lamina <= 0.0:
		_lamina = ENTRE_LAMINAS
		for i in quantas():
			var ponta := pontas(_dados())[0].rotated(-rotation.y)
			jogo.horda.atirar(lugar(i) + ponta, ponta.normalized(), 12.0, _dados().dano, 0.4, Principal.LAMINA)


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
	if tem_jeito(1) and not _queima() and randf() < 0.5:
		jogo.fagulhas.soltar(Vector3(onde.x, ALTURA, onde.y), Vector3(0, 0.3, 0), Fagulhas.RESINA.pick_random(), 0.12, 0.45, 7.0)


## Cada ponta é uma lâmina: serra dos dois lados, fio claro na borda e o bico
## curvado para trás, de modo que o lado da frente do giro parece cortar.
static func _desenhar(dados: Dictionary, cores: Array[Color]) -> ArrayMesh:
	var m := Malha.new()
	var largura := meia_largura(dados)
	var meio := base(dados)
	var i := 0
	for ponta_girando in pontas(dados):
		var ponta := ponta_girando - meio
		var fim := Vector3(ponta.x, 0, ponta.y)
		var lado := Vector3(ponta.y, 0, -ponta.x).normalized() * largura
		# Alturas diferentes para as pontas não brigarem onde se cruzam.
		m.transformacao = Transform3D(Basis.IDENTITY, Vector3(meio.x, 0.01 * i, meio.y))
		var bico := _espinha(fim, lado, 1.0)
		for s: float in [-1.0, 1.0]:
			var cor := cores[0] if s > 0.0 else cores[1]
			var fio := cores[0].lightened(0.75 if s > 0.0 else 0.4) if cores.size() < 4 else cores[3].lightened(0.35 if s > 0.0 else 0.0)
			for d in DENTES:
				var u0 := lerpf(0.04, 0.8, float(d) / DENTES)
				var u1 := lerpf(0.04, 0.8, float(d + 1) / DENTES)
				var a := _espinha(fim, lado, u0) + Vector3.UP * 0.09 * _gordura(u0)
				var b := _espinha(fim, lado, u1) + Vector3.UP * 0.09 * _gordura(u1)
				var borda_a := _espinha(fim, lado, u0) + lado * s * _gordura(u0) * 0.68
				var borda_b := _espinha(fim, lado, u1) + lado * s * _gordura(u1) * 0.68
				var dente := _espinha(fim, lado, u1 + 0.05) + lado * s * (_gordura(u1) * 0.8 + 0.42)
				m.quadro(a, b, borda_b, borda_a, Vector3.UP, cor)
				m.triangulo(borda_a, dente, borda_b, Vector3.UP, fio)
				if d == DENTES - 1:
					m.triangulo(b, bico, borda_b, Vector3.UP, fio)
		i += 1
	var t: float = dados.tamanho
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(meio.x, 0, meio.y))
	m.vara(Vector3(0, 0, t * 0.05), Vector3(0, 0, -t * TALO), t * 0.04, 0.004, 4, cores[2])
	return m.pronta()


static func _espinha(fim: Vector3, lado: Vector3, u: float) -> Vector3:
	return fim * u - lado * 0.75 * u * u * u


## Largura da lâmina ao longo dela, em meias larguras: fina, cheia e fina.
static func _gordura(u: float) -> float:
	return 0.12 + 0.95 * pow(sin(PI * pow(u, 0.85)), 0.9)
