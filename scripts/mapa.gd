class_name Mapa
extends Node3D
## Bairro em quadras de 10 m: linhas e colunas pares são ruas, o resto é calçada
## ou praça. Os prédios ficam só em volta, porque dentro tapariam o jogo.

const MEIA_ARENA := 35.0
const QUADRA := 10.0
const PREDIOS: Array[String] = ["building_A", "building_C", "building_F", "building_B", "building_G", "building_D", "building_H", "building_E"]
const CARROS: Array[String] = ["car_taxi", "car_hatchback", "car_sedan", "car_police", "car_stationwagon"]
## Quadra ao norte em que fica o dispensário.
const FACHADA := 1
const GRAMA := Color("5f9e58")
const GRAMA_ESCURA := Color("548f50")

## O nome da loja na fachada; quem joga pode trocar.
var letreiro := Label3D.new()
var obstaculos: Array[Rect2] = []

## O que só existe na partida: praças, carros e a beira sul. No passeio, o
## Bairro entra no lugar.
var partida := Pecas.new()

var _fixas := Pecas.new()
var _sorteio := RandomNumberGenerator.new()


func _init() -> void:
	_sorteio.seed = 420
	add_child(_fixas)
	add_child(partida)
	_montar_chao()
	_montar_entorno()
	_montar_fachada(_fixas.pintura)
	_montar_ruas()
	_montar_pracas(partida.pintura)
	_fixas.fechar()
	partida.fechar()
	obstaculos = partida.obstaculos


func _montar_chao() -> void:
	for i in range(-5, 6):
		for j in range(-5, 6):
			calcar(partida if j > 3 else _fixas, i, j, 3)
	_fixas.pintura.quadro(Vector3(-120, -0.1, -120), Vector3(120, -0.1, -120), Vector3(120, -0.1, 120), Vector3(-120, -0.1, 120), Vector3.UP, Color("6f787d"))
	for lado: float in [-1.0, 1.0]:
		beirar(partida.pintura if lado > 0.0 else _fixas.pintura, lado * (MEIA_ARENA + 0.8))
		for i in range(-3, 4):
			mureta(_fixas.pintura, Vector3(lado * (MEIA_ARENA + 0.8), 0, i * QUADRA), true, i % 2 == 0)


## Fecha o mapa de um lado ao outro, na altura `z`.
static func beirar(pintura: Malha, z: float) -> void:
	for canto: float in [-1.0, 1.0]:
		pintura.transformacao = Transform3D.IDENTITY
		pintura.caixa(Vector3(canto * (MEIA_ARENA + 0.8), 0.3, z), Vector3(1.0, 0.6, 1.0), Color("a49eb2"))
	for i in range(-3, 4):
		mureta(pintura, Vector3(i * QUADRA, 0, z), false, i % 2 == 0)


## Rua, cruzamento ou calçada, conforme a quadra. `sul` é a última com faixa e rua atravessada.
static func calcar(pecas: Pecas, i: int, j: int, sul: int) -> void:
	var dentro := j > -4 and j <= sul
	var rua_i := i % 2 == 0 and absi(i) < 4
	var rua_j := j % 2 == 0 and dentro
	if rua_i and rua_j:
		pecas.chao("road_junction", i, j, 0.0)
	elif rua_i:
		pecas.chao("road_straight_crossing" if dentro and tem_faixa(i, j) else "road_straight", i, j, 0.0)
	elif rua_j:
		pecas.chao("road_straight_crossing" if absi(i) < 4 and tem_faixa(i, j) else "road_straight", i, j, PI / 2)
	else:
		pecas.chao("base", i, j, 0.0)


static func tem_faixa(i: int, j: int) -> bool:
	return (i + j) % 4 == 1


## Mureta baixa nas quadras e cavalete listrado fechando cada rua.
static func mureta(pintura: Malha, onde: Vector3, em_pe: bool, rua: bool) -> void:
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
		_fixas.predio(PREDIOS[n % PREDIOS.size()], Vector3(k, 0, -fundo), 0.0)
		if absi(k) < 4:
			_fixas.predio(PREDIOS[(n + 3) % PREDIOS.size()], Vector3(-fundo, 0, k), PI / 2)
			_fixas.predio(PREDIOS[(n + 5) % PREDIOS.size()], Vector3(fundo, 0, k), -PI / 2)
		n += 1


## Fachada da loja no prédio ao norte: toldo, letreiro, tapete e dois pés na porta.
func _montar_fachada(pintura: Malha) -> void:
	var porta := Vector3(FACHADA * QUADRA, 0, -4 * QUADRA + 0.65 * Pecas.ESCALA)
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
	var nome := letreiro
	nome.text = Predio.NOME_DA_LOJA.to_upper()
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
			var lugar := Vector3(i * QUADRA, 0.061 * Pecas.ESCALA, j * QUADRA) + (Vector3(lado * 2.0, 0, desvio) if ao_longo_de_z else Vector3(desvio, 0, lado * 2.0))
			var giro := (0.0 if ao_longo_de_z else PI / 2) + (PI if _sorteio.randf() < 0.5 else 0.0)
			partida.objeto(CARROS[_sorteio.randi() % CARROS.size()], lugar, giro)


func _montar_pracas(pintura: Malha) -> void:
	var n := 0
	for i in [-3, -1, 1, 3]:
		for j in [-3, -1, 1, 3]:
			var centro := Vector3(i * QUADRA, 0, j * QUADRA)
			var giro := PI / 2 * (_sorteio.randi() % 4)
			var base := Transform3D(Basis(Vector3.UP, giro), centro)
			partida.objeto("streetlight", base * Vector3(-4.3, 0, -4.3), giro)
			match n % 4:
				0, 2:
					pintura.transformacao = base
					pintura.caixa(Vector3(0, 0, 0), Vector3(7.6, 0.03, 7.6), GRAMA)
					pintura.disco(2.4, 0.025, 12, GRAMA_ESCURA)
					partida.objeto("bench", base * Vector3(0, 0, -2.9), giro)
					_pe(pintura, base * Vector3(-2.8, 0, 2.6))
					_pe(pintura, base * Vector3(2.8, 0, 2.6))
				1:
					partida.objeto("dumpster", base * Vector3(1.6, 0, -3.2), giro)
					partida.objeto("box_A", base * Vector3(-1.4, 0, -3.3), giro)
					partida.objeto("firehydrant", base * Vector3(4.0, 0, 3.8), 0.0)
					partida.enfeite("trash_A", base * Vector3(0.2, 0, -2.0), giro)
					partida.enfeite("trash_B", base * Vector3(2.4, 0, -1.6), giro)
					_caixa_de_pizza(pintura, base * Vector3(-1.6, 0, 1.8))
				3:
					partida.objeto("trafficlight_B", base * Vector3(4.3, 0, 4.3), giro)
					partida.objeto("bench", base * Vector3(-1.5, 0, 3.0), giro)
					partida.objeto("box_B", base * Vector3(3.0, 0, -2.6), giro)
					_caixa_de_pizza(pintura, base * Vector3(0.8, 0, -1.4))
			n += 1


## O piso da partida debaixo deste ponto: rua, calçada ou a grama das praças.
static func passo_em(p: Vector3) -> String:
	var i := roundi(p.x / QUADRA)
	var j := roundi(p.z / QUADRA)
	if i % 2 == 0 or j % 2 == 0:
		return "asfalto"
	# As praças se alternam na ordem em que são montadas.
	var verde := posmod((j + 3) / 2, 2) == 0
	return "grama" if verde and maxf(absf(p.x - i * QUADRA), absf(p.z - j * QUADRA)) < 3.8 else "calcada"


## Não bloqueia: parece com as mudas do jogador, que também são atravessáveis.
func _pe(pintura: Malha, onde: Vector3) -> void:
	pintura.transformacao = Transform3D(Basis(Vector3.UP, onde.x * 1.7 + onde.z), onde)
	Planta.pe(pintura, absi(roundi(onde.x * 3.0 + onde.z * 5.0)) % Progresso.COMUNS)


func _caixa_de_pizza(pintura: Malha, onde: Vector3) -> void:
	pintura.transformacao = Transform3D(Basis(Vector3.UP, _sorteio.randf() * TAU), onde)
	pintura.caixa(Vector3(0, 0.03, 0), Vector3(1.3, 0.06, 1.3), Color("c79a63"))
	pintura.disco(0.52, 0.07, 10, Color("a8794a"))
