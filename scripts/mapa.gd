class_name Mapa
extends Node3D
## Bairro em quadras de 10 m: linhas e colunas pares são ruas, o resto é calçada
## ou praça. Os prédios ficam só em volta, porque dentro tapariam o jogo.

const MEIA_ARENA := 35.0
const QUADRA := 10.0
const ESCALA := 5.0
## Peças de chão achatadas: tudo anda em y = 0, sem subir meio-fio.
const ACHATADO := 0.2
const PEDACO := 20.0
const PECAS := "res://modelos/cidade/%s.gltf"
const PREDIOS: Array[String] = ["building_A", "building_C", "building_F", "building_B", "building_G", "building_D", "building_H", "building_E"]
const CARROS: Array[String] = ["car_taxi", "car_hatchback", "car_sedan", "car_police", "car_stationwagon"]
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
}
## Quadra ao norte em que fica o dispensário.
const FACHADA := 1
const GRAMA := Color("5f9e58")
const GRAMA_ESCURA := Color("548f50")

var obstaculos: Array[Rect2] = []

var _pedacos := {}
var _malhas := {}
var _sorteio := RandomNumberGenerator.new()


func _init() -> void:
	_sorteio.seed = 420
	var pintura := Malha.new()
	_montar_chao(pintura)
	_montar_entorno()
	_montar_fachada(pintura)
	_montar_ruas()
	_montar_pracas(pintura)
	_fechar(pintura)


func _montar_chao(pintura: Malha) -> void:
	for i in range(-5, 6):
		for j in range(-5, 6):
			var rua_i := i % 2 == 0 and absi(i) < 4
			var rua_j := j % 2 == 0 and absi(j) < 4
			if rua_i and rua_j:
				_chao("road_junction", i, j, 0.0)
			elif rua_i:
				_chao("road_straight_crossing" if absi(j) < 4 and (i + j) % 4 == 1 else "road_straight", i, j, 0.0)
			elif rua_j:
				_chao("road_straight_crossing" if absi(i) < 4 and (i + j) % 4 == 1 else "road_straight", i, j, PI / 2)
			else:
				_chao("base", i, j, 0.0)
	pintura.quadro(Vector3(-120, -0.1, -120), Vector3(120, -0.1, -120), Vector3(120, -0.1, 120), Vector3(-120, -0.1, 120), Vector3.UP, Color("6f787d"))
	for lado: float in [-1.0, 1.0]:
		pintura.transformacao = Transform3D.IDENTITY
		for canto: float in [-1.0, 1.0]:
			pintura.caixa(Vector3(lado, 0, canto) * (MEIA_ARENA + 0.8) + Vector3(0, 0.3, 0), Vector3(1.0, 0.6, 1.0), Color("a49eb2"))
		for i in range(-3, 4):
			_mureta(pintura, Vector3(i * QUADRA, 0, lado * (MEIA_ARENA + 0.8)), false, i % 2 == 0)
			_mureta(pintura, Vector3(lado * (MEIA_ARENA + 0.8), 0, i * QUADRA), true, i % 2 == 0)


## Mureta baixa nas quadras e cavalete listrado fechando cada rua.
func _mureta(pintura: Malha, onde: Vector3, em_pe: bool, rua: bool) -> void:
	pintura.transformacao = Transform3D(Basis(Vector3.UP, PI / 2 if em_pe else 0.0), onde)
	if not rua:
		pintura.caixa(Vector3(0, 0.22, 0), Vector3(QUADRA, 0.44, 0.4), Color("b9b4c4"))
		return
	for k in 10:
		pintura.caixa(Vector3(k - 4.5, 0.6, 0), Vector3(1, 0.34, 0.16), Color("e8505b") if k % 2 else Color("f7f3ee"))
	for x: float in [-3.5, 0.0, 3.5]:
		pintura.caixa(Vector3(x, 0.3, 0), Vector3(0.14, 0.6, 0.5), Color("4a4458"))


func _montar_entorno() -> void:
	var n := 0
	for k in range(-4, 5):
		# Onde a rua sai da arena, o prédio recua uma quadra e fecha o fundo.
		var fundo := 5 if k % 2 == 0 and absi(k) < 4 else 4
		_predio(PREDIOS[n % PREDIOS.size()], Vector3(k, 0, -fundo), 0.0)
		if absi(k) < 4:
			_predio(PREDIOS[(n + 3) % PREDIOS.size()], Vector3(-fundo, 0, k), PI / 2)
			_predio(PREDIOS[(n + 5) % PREDIOS.size()], Vector3(fundo, 0, k), -PI / 2)
		n += 1


## Fachada da loja no prédio ao norte: toldo, letreiro, tapete e dois pés na porta.
func _montar_fachada(pintura: Malha) -> void:
	var porta := Vector3(FACHADA * QUADRA, 0, -4 * QUADRA + 0.65 * ESCALA)
	for k in 8:
		var x := porta.x - 3.15 + k * 0.9
		var cor := Color("3f9e3b") if k % 2 else Color("f7f3ee")
		pintura.transformacao = Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(x, 3.1, porta.z + 0.5))
		pintura.caixa(Vector3.ZERO, Vector3(0.9, 0.1, 1.3), cor)
		pintura.caixa(Vector3(0, -0.18, 0.62), Vector3(0.9, 0.34, 0.08), cor.darkened(0.12))
	Vitrine.placa(pintura, Transform3D(Basis(Vector3.RIGHT, -0.4), porta + Vector3(0, 4.6, 0.6)), 1.35)
	pintura.caixa(porta + Vector3(0, 0.03, 0.38), Vector3(2.4, 0.06, 0.6), Color("7a4fb0"))
	for lado: float in [-1.0, 1.0]:
		pintura.transformacao = Transform3D(Basis(Vector3.UP, lado), porta + Vector3(lado * 3.1, 0, 0.6))
		Planta.pe(pintura)
	pintura.transformacao = Transform3D.IDENTITY
	var nome := Label3D.new()
	nome.text = "DISPENSÁRIO DO BUD"
	nome.font_size = 96
	nome.outline_size = 28
	nome.pixel_size = 0.0075
	nome.modulate = Tela.OURO
	nome.outline_modulate = Color("1f4a2c")
	nome.transform = Transform3D(Basis(Vector3.RIGHT, -0.7), porta + Vector3(0, 3.35, 1.3))
	add_child(nome)


func _montar_ruas() -> void:
	for i in range(-3, 4):
		for j in range(-3, 4):
			if (i % 2 == 0) == (j % 2 == 0) or _sorteio.randf() > 0.5:
				continue
			var ao_longo_de_z := i % 2 == 0
			var lado := -1.0 if _sorteio.randf() < 0.5 else 1.0
			var desvio := _sorteio.randf_range(-1.2, 1.2)
			# No modelo dos carros a origem fica no eixo, não no chão.
			var lugar := Vector3(i * QUADRA, 0.061 * ESCALA, j * QUADRA) + (Vector3(lado * 2.0, 0, desvio) if ao_longo_de_z else Vector3(desvio, 0, lado * 2.0))
			var giro := (0.0 if ao_longo_de_z else PI / 2) + (PI if _sorteio.randf() < 0.5 else 0.0)
			_objeto(CARROS[_sorteio.randi() % CARROS.size()], lugar, giro)


func _montar_pracas(pintura: Malha) -> void:
	var n := 0
	for i in [-3, -1, 1, 3]:
		for j in [-3, -1, 1, 3]:
			var centro := Vector3(i * QUADRA, 0, j * QUADRA)
			var giro := PI / 2 * (_sorteio.randi() % 4)
			var base := Transform3D(Basis(Vector3.UP, giro), centro)
			_objeto("streetlight", base * Vector3(-4.3, 0, -4.3), giro)
			match n % 4:
				0, 2:
					pintura.transformacao = base
					pintura.caixa(Vector3(0, 0, 0), Vector3(7.6, 0.03, 7.6), GRAMA)
					pintura.disco(2.4, 0.025, 12, GRAMA_ESCURA)
					_objeto("bench", base * Vector3(0, 0, -2.9), giro)
					_pe(pintura, base * Vector3(-2.8, 0, 2.6))
					_pe(pintura, base * Vector3(2.8, 0, 2.6))
				1:
					_objeto("dumpster", base * Vector3(1.6, 0, -3.2), giro)
					_objeto("box_A", base * Vector3(-1.4, 0, -3.3), giro)
					_objeto("firehydrant", base * Vector3(4.0, 0, 3.8), 0.0)
					_enfeite("trash_A", base * Vector3(0.2, 0, -2.0), giro)
					_enfeite("trash_B", base * Vector3(2.4, 0, -1.6), giro)
					_caixa_de_pizza(pintura, base * Vector3(-1.6, 0, 1.8))
				3:
					_objeto("trafficlight_B", base * Vector3(4.3, 0, 4.3), giro)
					_objeto("bench", base * Vector3(-1.5, 0, 3.0), giro)
					_objeto("box_B", base * Vector3(3.0, 0, -2.6), giro)
					_caixa_de_pizza(pintura, base * Vector3(0.8, 0, -1.4))
			n += 1


func _pe(pintura: Malha, onde: Vector3) -> void:
	pintura.transformacao = Transform3D(Basis(Vector3.UP, onde.x * 1.7 + onde.z), onde)
	Planta.pe(pintura)
	obstaculos.append(Rect2(Vector2(onde.x, onde.z) - Vector2.ONE * 0.4, Vector2.ONE * 0.8))


func _caixa_de_pizza(pintura: Malha, onde: Vector3) -> void:
	pintura.transformacao = Transform3D(Basis(Vector3.UP, _sorteio.randf() * TAU), onde)
	pintura.caixa(Vector3(0, 0.03, 0), Vector3(1.3, 0.06, 1.3), Color("c79a63"))
	pintura.disco(0.52, 0.07, 10, Color("a8794a"))


func _chao(peca: String, i: int, j: int, giro: float) -> void:
	var base := Basis(Vector3.UP, giro) * Basis.from_scale(Vector3(ESCALA, ACHATADO, ESCALA))
	_juntar(peca, Transform3D(base, Vector3(i * QUADRA, -0.1 * ACHATADO, j * QUADRA)))


func _predio(peca: String, quadra: Vector3, giro: float) -> void:
	_enfeite(peca + "_withoutBase", quadra * QUADRA - Vector3(0, 0.1 * ESCALA, 0), giro)


func _enfeite(peca: String, onde: Vector3, giro: float) -> void:
	_juntar(peca, Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * ESCALA), onde))


## Só giros de 90 graus: o bloqueio é um retângulo alinhado aos eixos.
func _objeto(peca: String, onde: Vector3, giro: float) -> void:
	_enfeite(peca, onde, giro)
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


func _fechar(pintura: Malha) -> void:
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/cidade.gdshader")
	material.set_shader_parameter("textura", preload("res://modelos/cidade/citybits_texture.png"))
	for chave: Vector2i in _pedacos:
		_mostrar(_pedacos[chave].commit(), material)
	_mostrar(pintura.pronta(), Malha.material())
	_pedacos.clear()
	_malhas.clear()


func _mostrar(malha: Mesh, material: Material) -> void:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)
