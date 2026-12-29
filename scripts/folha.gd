class_name Folha
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "pontas": 3, "tamanho": 0.85, "orbita": 1.7, "dano": 1.0, "texto": "" },
	{ "pontas": 3, "tamanho": 1.15, "orbita": 1.9, "dano": 1.0, "texto": "Folha maior.
A larica contra-atacou." },
	{ "pontas": 5, "tamanho": 1.45, "orbita": 2.2, "dano": 1.0, "texto": "5 pontas e maior.
O salgadinho vai sentir." },
	{ "pontas": 5, "tamanho": 1.8, "orbita": 2.5, "dano": 2.0, "texto": "Maior e com o dobro do dano.
O pacote abre sozinho." },
	{ "pontas": 7, "tamanho": 2.3, "orbita": 2.9, "dano": 2.0, "texto": "7 pontas, no tamanho máximo.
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
const VELOCIDADE_ORBITA := 2.6
const VELOCIDADE_GIRO := 6.0

var _orbita := 0.0
var _em_chamas := false
var _figura := MeshInstance3D.new()


func _init() -> void:
	_figura.material_override = Malha.material()
	_figura.material_override.set_shader_parameter("cor_pisca", Color("ff6a10"))
	add_child(_figura)


func nome() -> String:
	return "Folha"


func apresentacao() -> String:
	return "Gira em volta de você e corta."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func malha_item() -> Mesh:
	return _desenhar(0)


func equipar() -> void:
	definir_nivel(nivel)


func desequipar() -> void:
	jogo.horda.definir_folha(PackedVector2Array(), Vector2.ZERO, 0.0, 0.0, false)


func evoluir() -> void:
	if nivel + 1 < NIVEIS.size():
		definir_nivel(nivel + 1)


static func pontas(n: int) -> PackedVector2Array:
	var saida := PackedVector2Array()
	var dados := NIVEIS[n]
	for a: float in ANGULOS[dados.pontas]:
		saida.append(Vector2(sin(a), cos(a)) * float(dados.tamanho) * (1.0 - 0.27 * absf(a) / 1.95 * 1.6) + base(n))
	return saida


## Onde as pontas se juntam. O giro acontece no meio da folha inteira, com
## talo, e não aqui; por isso a base fica recuada.
static func base(n: int) -> Vector2:
	return Vector2(0, -float(NIVEIS[n].tamanho) * (1.0 - TALO) * 0.5)


static func meia_largura(n: int) -> float:
	return NIVEIS[n].tamanho * 0.13


func definir_nivel(n: int) -> void:
	nivel = n
	_figura.mesh = _desenhar(n)
	var golpes := pontas(n)
	# O talo também corta; termina antes porque a ponta do golpe é arredondada.
	golpes.append(base(n) + Vector2(0, meia_largura(n) - NIVEIS[n].tamanho * TALO))
	jogo.horda.definir_folha(golpes, base(n), meia_largura(n), NIVEIS[n].dano, _em_chamas)


func avancar(dt: float) -> void:
	if jogo.tem(Isqueiro) != _em_chamas:
		_em_chamas = not _em_chamas
		_figura.material_override.set_shader_parameter("pisca", 0.0)
		definir_nivel(nivel)
	if _em_chamas:
		_figura.material_override.set_shader_parameter("pisca", 0.76 + 0.1 * sin(_orbita * 8.0))
	var jogador := jogo.jogador.position
	_orbita = wrapf(_orbita + VELOCIDADE_ORBITA * dt, 0.0, TAU)
	rotation.y = wrapf(rotation.y + VELOCIDADE_GIRO * dt, 0.0, TAU)
	var raio: float = NIVEIS[nivel].orbita
	position = Vector3(jogador.x + sin(_orbita) * raio, ALTURA, jogador.z + cos(_orbita) * raio)


static func _desenhar(n: int) -> ArrayMesh:
	var m := Malha.new()
	var largura := meia_largura(n)
	var meio := base(n)
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(meio.x, 0, meio.y))
	var i := 0
	for ponta_girando in pontas(n):
		var ponta := ponta_girando - meio
		var fim := Vector3(ponta.x, 0, ponta.y)
		var lado := Vector3(ponta.y, 0, -ponta.x).normalized() * largura
		var altura := Vector3.UP * (0.08 + 0.01 * i)
		var barriga := fim * 0.45
		for s: float in [-1.0, 1.0]:
			var cor := Color("4fc24a") if s > 0 else Color("2f9440")
			var borda := barriga + lado * s
			m.triangulo(Vector3.ZERO, borda, barriga + altura, Vector3.UP, cor)
			m.triangulo(borda, fim, barriga + altura, Vector3.UP, cor)
			for d in 2:
				var base := fim * (0.5 + 0.2 * d) + lado * s * (0.85 - 0.35 * d)
				m.triangulo(base, base + fim * 0.13 + lado * s * 0.45, base + fim * 0.17 - lado * s * 0.2, Vector3.UP, cor)
		i += 1
	var t: float = NIVEIS[n].tamanho
	m.caixa(Vector3(0, 0, -t * TALO * 0.5), Vector3(t * 0.05, 0.05, t * TALO), Color("2f7a35"))
	return m.pronta()
