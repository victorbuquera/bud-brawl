class_name Folha
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "pontas": 3, "tamanho": 0.85, "orbita": 1.7, "dano": 1.0, "abates": 0 },
	{ "pontas": 3, "tamanho": 1.15, "orbita": 1.9, "dano": 1.0, "abates": 15 },
	{ "pontas": 5, "tamanho": 1.45, "orbita": 2.2, "dano": 1.0, "abates": 50 },
	{ "pontas": 5, "tamanho": 1.8, "orbita": 2.5, "dano": 2.0, "abates": 120 },
	{ "pontas": 7, "tamanho": 2.3, "orbita": 2.9, "dano": 2.0, "abates": 250 },
]
const ANGULOS := {
	3: [0.0, 0.95, -0.95],
	5: [0.0, 0.72, -0.72, 1.45, -1.45],
	7: [0.0, 0.6, -0.6, 1.2, -1.2, 1.95, -1.95],
}
const FRASES: Array[String] = [
	"A larica contra-atacou.",
	"Cinco pontas. O salgadinho sentiu.",
	"O pacote está abrindo sozinho.",
	"Sete pontas. Corre, nacho!",
]
const ALTURA := 0.45
const VELOCIDADE_ORBITA := 2.6
const VELOCIDADE_GIRO := 6.0

var nivel := -1
var _orbita := 0.0
var _abates_ao_achar := 0
var _figura := MeshInstance3D.new()


func _init() -> void:
	_figura.material_override = Malha.material()
	add_child(_figura)


func descricao() -> String:
	return "Folha nível %d" % (nivel + 1)


func malha_item() -> Mesh:
	return _desenhar(0)


func equipar() -> void:
	_abates_ao_achar = jogo.abates()
	definir_nivel(0)


func desequipar() -> void:
	jogo.horda.definir_folha(PackedVector2Array(), 0.0, 0.0)


func evoluir() -> bool:
	if nivel + 1 >= NIVEIS.size():
		return false
	definir_nivel(nivel + 1)
	return true


static func pontas(n: int) -> PackedVector2Array:
	var saida := PackedVector2Array()
	var dados := NIVEIS[n]
	for a: float in ANGULOS[dados.pontas]:
		saida.append(Vector2(sin(a), cos(a)) * float(dados.tamanho) * (1.0 - 0.27 * absf(a) / 1.95 * 1.6))
	return saida


static func meia_largura(n: int) -> float:
	return NIVEIS[n].tamanho * 0.13


static func nivel_para(abates: int) -> int:
	var n := 0
	for i in NIVEIS.size():
		if abates >= NIVEIS[i].abates:
			n = i
	return n


func definir_nivel(n: int) -> void:
	nivel = n
	_figura.mesh = _desenhar(n)
	jogo.horda.definir_folha(pontas(n), meia_largura(n), NIVEIS[n].dano)


func avancar(dt: float) -> void:
	if not jogo.modo_teste:
		var n := nivel_para(jogo.abates() - _abates_ao_achar)
		if n > nivel:
			definir_nivel(n)
			jogo.avisar(FRASES[n - 1], 2.5)
	var jogador := jogo.jogador.position
	_orbita = wrapf(_orbita + VELOCIDADE_ORBITA * dt, 0.0, TAU)
	rotation.y = wrapf(rotation.y + VELOCIDADE_GIRO * dt, 0.0, TAU)
	var raio: float = NIVEIS[nivel].orbita
	position = Vector3(jogador.x + sin(_orbita) * raio, ALTURA, jogador.z + cos(_orbita) * raio)


static func _desenhar(n: int) -> ArrayMesh:
	var m := Malha.new()
	var largura := meia_largura(n)
	var i := 0
	for ponta in pontas(n):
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
	m.caixa(Vector3(0, 0, -t * 0.2), Vector3(t * 0.05, 0.05, t * 0.42), Color("2f7a35"))
	return m.pronta()
