class_name Isqueiro
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "bolas": 3, "intervalo": 1.5, "dano": 1.0, "texto": "" },
	{ "bolas": 4, "intervalo": 1.5, "dano": 1.0, "texto": "4 bolas de fogo.\nAchou o do amigo no bolso." },
	{ "bolas": 5, "intervalo": 1.25, "dano": 1.0, "texto": "5 bolas e mais rápido.\nAcendeu de primeira!" },
	{ "bolas": 6, "intervalo": 1.25, "dano": 2.0, "texto": "6 bolas e o dobro do dano.\nNacho bem passado." },
	{ "bolas": 7, "intervalo": 1.0, "dano": 2.0, "texto": "7 bolas e mais rápido.\nEsse ninguém devolve." },
]
const ABERTURA := 0.2
const RAPIDEZ := 10.0
const ALCANCE := 8.0
const DURACAO := ALCANCE / RAPIDEZ
const SAIDA := 0.55

var _espera := 0.0
var _lado := 1.0


func nome() -> String:
	return "Isqueiro"


func apresentacao() -> String:
	return "Solta um leque de fogo."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func avancar(dt: float) -> void:
	_espera = maxf(0.0, _espera - dt)
	if _espera > 0.0:
		return
	var origem := jogo.jogador.plano()
	var alvo: Variant = jogo.horda.mais_proximo(origem, ALCANCE)
	if alvo == null:
		return
	var direcao := origem.direction_to(alvo)
	if direcao == Vector2.ZERO:
		direcao = Vector2(0, 1)
	var dados := NIVEIS[nivel]
	_espera = dados.intervalo
	# A primeira bola vai sempre no alvo; as outras abrem o leque dos dois lados.
	_lado = -_lado
	for i: int in dados.bolas:
		@warning_ignore("integer_division")
		var abertura := (i + 1) / 2 * ABERTURA * (_lado if i % 2 else -_lado)
		var rumo := direcao.rotated(abertura)
		jogo.horda.atirar(origem + rumo * SAIDA, rumo, RAPIDEZ, dados.dano, DURACAO, Principal.FOGO)


func malha_item() -> Mesh:
	var m := Malha.new()
	var corpo := PackedVector2Array([
		Vector2(-0.2, -0.5), Vector2(0.2, -0.5), Vector2(0.24, -0.44),
		Vector2(0.24, 0.14), Vector2(-0.24, 0.14), Vector2(-0.24, -0.44),
	])
	m.prisma(corpo, -0.11, 0.11, Color("e8505b"), Color("b93546"))
	m.caixa(Vector3(0, -0.16, 0.115), Vector3(0.3, 0.12, 0.02), Color("ffe27a"))
	m.caixa(Vector3(-0.04, 0.22, 0), Vector3(0.36, 0.16, 0.2), Color("cfd3de"))
	m.caixa(Vector3(0.18, 0.19, 0), Vector3(0.12, 0.08, 0.16), Color("55467d"))
	m.caixa(Vector3(0.1, 0.32, 0), Vector3(0.14, 0.12, 0.08), Color("6d7080"))
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.08, 0.42, 0))
	_gota(m, 0.13, -0.12, 0.4, Color("ff8a1f"), Color("ffd23f"))
	return m.pronta()


## Voa para +Z: a frente é redonda e as línguas ficam para trás.
static func labareda() -> ArrayMesh:
	var m := Malha.new()
	_gota(m, 0.19, 0.24, -0.5, Color("ff9a24"), Color("f0431c"))
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0.06))
	_gota(m, 0.11, 0.13, -0.28, Color("fff3a8"), Color("ffd23f"))
	m.transformacao = Transform3D.IDENTITY
	for lado: float in [-1.0, 1.0]:
		m.triangulo(Vector3(lado * 0.08, 0.03, 0.05), Vector3(lado * 0.2, 0.03, -0.02), Vector3(lado * 0.25, 0.05, -0.36), Vector3.UP, Color("ff6a1c"))
	return m.pronta()


static func _gota(m: Malha, raio: float, ponta: float, cauda: float, cor_ponta: Color, cor_cauda: Color) -> void:
	for i in 4:
		var a := Vector3(cos(TAU * i / 4), sin(TAU * i / 4), 0) * raio
		var b := Vector3(cos(TAU * (i + 1) / 4), sin(TAU * (i + 1) / 4), 0) * raio
		m.triangulo(a, b, Vector3(0, 0, ponta), a + b, cor_ponta)
		m.triangulo(a, b, Vector3(0, 0, cauda), a + b, cor_cauda)
