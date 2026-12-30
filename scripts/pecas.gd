class_name Pecas
extends Node3D
## Cenário parado: junta as peças do pacote de cidade e os desenhos feitos por
## código em poucas malhas, e guarda o que bloqueia a passagem.

const ESCALA := 5.0
## Peças de chão achatadas: tudo anda em y = 0, sem subir meio-fio.
const ACHATADO := 0.2
const PEDACO := 20.0
## Além da camada normal, o cenário fica nesta, a única que a foto do mapa vê.
const CAMADA_DO_MAPA := 2
const PECAS := "res://modelos/cidade/%s.gltf"
## Meio tamanho, no modelo original, do que bloqueia a passagem.
const BLOQUEIO := {
	"car": Vector2(0.21, 0.46),
	"car_hatchback": Vector2(0.21, 0.41),
	"dumpster": Vector2(0.28, 0.18),
	"bench": Vector2(0.2, 0.08),
	"box": Vector2(0.09, 0.09),
	"firehydrant": Vector2(0.06, 0.06),
	"streetlight": Vector2(0.03, 0.03),
	"trafficlight": Vector2(0.03, 0.03),
	"watertower": Vector2(0.25, 0.25),
}

var obstaculos: Array[Rect2] = []
var pintura := Malha.new()

var _pedacos := {}
var _malhas := {}


func chao(peca: String, i: int, j: int, giro: float) -> void:
	var base := Basis(Vector3.UP, giro) * Basis.from_scale(Vector3(ESCALA, ACHATADO, ESCALA))
	_juntar(peca, Transform3D(base, Vector3(i * Mapa.QUADRA, -0.1 * ACHATADO, j * Mapa.QUADRA)))


func predio(peca: String, quadra: Vector3, giro: float) -> void:
	enfeite(peca + "_withoutBase", quadra * Mapa.QUADRA - Vector3(0, 0.1 * ESCALA, 0), giro)


func enfeite(peca: String, onde: Vector3, giro: float) -> void:
	_juntar(peca, Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * ESCALA), onde))


## Só giros de 90 graus: o bloqueio é um retângulo alinhado aos eixos.
func objeto(peca: String, onde: Vector3, giro: float) -> void:
	enfeite(peca, onde, giro)
	var meio: Vector2 = BLOQUEIO.get(peca, BLOQUEIO.get(peca.get_slice("_", 0))) * ESCALA
	if absf(sin(giro)) > 0.5:
		meio = Vector2(meio.y, meio.x)
	obstaculos.append(Rect2(Vector2(onde.x, onde.z) - meio, meio * 2.0))


## Tudo que é fixo vira poucas malhas grandes, uma por pedaço do mapa.
func _juntar(peca: String, onde: Transform3D) -> void:
	if not _malhas.has(peca):
		var partes := []
		var cena: Node = load(PECAS % peca).instantiate()
		coletar(cena, Transform3D.IDENTITY, partes)
		cena.free()
		_malhas[peca] = partes
	var chave := Vector2i((Vector2(onde.origin.x, onde.origin.z) / PEDACO).round())
	if not _pedacos.has(chave):
		_pedacos[chave] = SurfaceTool.new()
	for parte: Array in _malhas[peca]:
		_pedacos[chave].append_from(parte[0], 0, onde * parte[1])


static func coletar(no: Node, acima: Transform3D, partes: Array) -> void:
	var aqui := acima * (no as Node3D).transform if no is Node3D else acima
	if no is MeshInstance3D:
		partes.append([no.mesh, aqui])
	for filho in no.get_children():
		coletar(filho, aqui, partes)


## Entrega o que já foi pintado e começa outra malha: um pedaço por vez, para
## a câmera só desenhar os que aparecem.
func fechar_pintura() -> void:
	_mostrar(pintura.pronta(), Malha.material())
	pintura = Malha.new()


static func tinta() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/cidade.gdshader")
	material.set_shader_parameter("textura", preload("res://modelos/cidade/citybits_texture.png"))
	return material


func fechar() -> void:
	var material := tinta()
	for chave: Vector2i in _pedacos:
		_mostrar(_pedacos[chave].commit(), material)
	fechar_pintura()
	_pedacos.clear()
	_malhas.clear()


func _mostrar(malha: Mesh, material: Material) -> void:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = material
	no.layers = 1 | CAMADA_DO_MAPA
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)
	var recorte := Luz.recortar(malha)
	if recorte:
		var sombra := MeshInstance3D.new()
		sombra.mesh = recorte
		sombra.material_override = Luz.sombra()
		sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# A sombra passa do pedaço dela.
		sombra.extra_cull_margin = 4.0
		add_child(sombra)
