class_name Sorveteiro
extends Figurante
## Empurra o carrinho de picolé em volta do chafariz e para de vez em quando.

const MEIO := Vector3(-10, 0, 10)
const RODEIO := 3.0
const ENTRE_PARADAS := 7.0
const PARADA := 4.0
const CARRINHO := 1.15

var _relogio := 0.0
var _tocador: AnimationPlayer
var _rodas: Array[MeshInstance3D] = []


func _init() -> void:
	raio = 0.75
	var cantos: Array[Vector3] = []
	for i in 8:
		cantos.append(MEIO + Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0)) * RODEIO)
	volta = dar_a_volta(cantos, 0.9)
	_sombra(0.5, 0.45)
	var cena := Vizinho.vestir(preload("res://modelos/personagem/sorveteiro.gltf"),
		{ "Skin": "b0754e", "Pants": "3d5f9a", "Shirt": "fff4ec", "Detail": "ff9ecb", "Belt": "5b3a29", "Face": Vizinho.OLHOS, "Hair": "8d8798" })
	add_child(cena)
	_tocador = cena.find_children("*", "AnimationPlayer", true, false)[0]
	for nome: String in ["Walk_Carry", "Idle"]:
		_tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	var cabeca := BoneAttachment3D.new()
	cena.find_children("*", "Skeleton3D", true, false)[0].add_child(cabeca)
	cabeca.bone_name = "Head"
	var bone := Malha.new()
	bone.bola(Vector3(0, 0.62, -0.02), Vector3(0.7, 0.56, 0.76), 10, 6, Bairro.AZUL)
	bone.caixa(Vector3(0, 0.62, 0.84), Vector3(0.7, 0.07, 0.5), Bairro.BRANCO)
	_peca(bone.pronta(), Vector3.ZERO, cabeca)
	var m := Malha.new()
	var azul := Bairro.AZUL
	m.caixa(Vector3(0, 0.68, 0), Vector3(0.85, 0.62, 1.05), Bairro.BRANCO)
	m.caixa(Vector3(0, 0.55, 0), Vector3(0.88, 0.16, 1.08), azul)
	m.caixa(Vector3(0, 1.02, 0), Vector3(0.92, 0.08, 1.12), azul)
	m.vara(Vector3(-0.4, 1.02, -0.72), Vector3(0.4, 1.02, -0.72), 0.035, 0.035, 5, Bairro.METAL)
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(lado * 0.36, 0.85, -0.5), Vector3(lado * 0.36, 1.02, -0.72), 0.03, 0.03, 4, Bairro.METAL)
	# Um picolé gigante em cada lado e três na tampa: de cima, é o que se vê.
	for lado: float in [-1.0, 1.0]:
		_picole(m, Transform3D(Basis(Vector3.UP, PI / 2) * Basis.from_scale(Vector3.ONE * 0.8), Vector3(lado * 0.46, 0.5, 0)), Color("ff7fa8"))
	for i in 3:
		_picole(m, Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3((i - 1) * 0.3, 1.02, 0.32)), [Bairro.VERMELHO, Color("7ed957"), Color("7a4a2a")][i])
	m.transformacao = Transform3D.IDENTITY
	m.vara(Vector3(0, 1.0, -0.2), Vector3(0, 2.3, -0.05), 0.035, 0.035, 5, Bairro.BRANCO)
	for i in 8:
		var de := Vector3(cos(TAU * i / 8.0) * 0.75, 2.0, sin(TAU * i / 8.0) * 0.75 - 0.05)
		var ate := Vector3(cos(TAU * (i + 1) / 8.0) * 0.75, 2.0, sin(TAU * (i + 1) / 8.0) * 0.75 - 0.05)
		m.triangulo(Vector3(0, 2.35, -0.05), de, ate, Vector3.UP, Bairro.CORES[i % 4])
	_peca(m.pronta(), Vector3(0, 0, CARRINHO))
	m = Malha.new()
	Ciclista.desenhar_roda(m)
	var roda := m.pronta()
	for lado: float in [-1.0, 1.0]:
		_rodas.append(_peca(roda, Vector3(lado * 0.48, Ciclista.RODA, CARRINHO)))


static func _picole(m: Malha, onde: Transform3D, cor: Color) -> void:
	m.transformacao = onde
	m.caixa(Vector3(0, 0.08, 0), Vector3(0.06, 0.2, 0.04), Color("e8c48a"))
	m.almofada(PackedVector2Array([Vector2(-0.13, 0.16), Vector2(0.13, 0.16), Vector2(0.13, 0.46), Vector2(0.07, 0.55), Vector2(-0.07, 0.55), Vector2(-0.13, 0.46)]), 0.06, 0.25, cor, cor.darkened(0.15))


func centro() -> Vector3:
	return position + _frente() * CARRINHO * 0.6


func avancar(dt: float, bud: Vector3) -> void:
	_relogio += dt
	if _relogio > ENTRE_PARADAS + PARADA:
		_relogio = 0.0
	var vendendo := _relogio > ENTRE_PARADAS
	if vendendo and _relogio - dt <= ENTRE_PARADAS and bud.distance_to(position) < 9.0:
		jogo.sons.tocar("toque", 1.4)
	_seguir(dt, 0.0 if vendendo else 1.2, bud)
	for r in _rodas:
		r.rotation.x += _ritmo * dt / Ciclista.RODA
	_tocador.play("Walk_Carry", 0.25)
	_tocador.speed_scale = _ritmo / 1.2
