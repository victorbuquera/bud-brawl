class_name Cachorro
extends Figurante
## Vira-lata caramelo: passeia na frente da loja, segue o Bud um pouco quando
## ele passa e senta para descansar. De vez em quando cava e acha uma semente
## rara, e late se a polícia chega perto.

signal achou

## Quem for da polícia entra neste grupo; o latido não precisa de mais nada.
const POLICIA := &"policia"
const FARO := 12.0
const ENTRE_LATIDOS := 1.1
const CAVA_POR := 2.6
## Só cava em terra, grama ou areia: Caixa d'água, Campinho, Zé Bota, Dona Cida,
## Parquinho, Horta e Piquenique.
const CHAO_FOFO: Array[int] = [3, 4, 6, 10, 11, 16, 18]

const CASA := Vector3(10, 0, -28.5)
const PONTOS: Array[Vector3] = [Vector3(10, 0, -28.5), Vector3(12.3, 0, -31.0), Vector3(8.4, 0, -32.6), Vector3(10.6, 0, -25.6), Vector3(8.2, 0, -28.6), Vector3(11.8, 0, -26.8)]
const CARAMELO := Color("d08a45")
const CLARO := Color("f0c48a")
const ESCURO := Color("2b1d1a")
const FAREJA := 4.0
const FICA_A := 1.6
const LICENCA := 0.95
const TERRA: Array[Color] = [Color("7a4e30"), Color("5a3822"), Color("96683f")]

var seguindo := 0.0
var bola: Bola
## Na gangorra quem o leva é o Parquinho.
var carona := false :
	set(sim):
		if carona and not sim:
			position.y = 0.0
			rotation.x = 0.0
			seguindo = 15.0
			get_child(0).show()
			_placa.show()
		carona = sim
var correndo := false
var nome := "" :
	set(novo):
		nome = novo
		_placa.text = novo
var _placa := Label3D.new()
var _cansado := 0.0
var _cava_em := INF
var _cavando := 0.0
var _late_em := 0.0
var _buraco: MeshInstance3D
var _achado := Sprite3D.new()
var _au := Label3D.new()
var _parado := 1.5
var _preso := 0.0
var _destino := CASA
var _idade := 0.0
var _sentado := 0.0
var _material := Malha.material(1.0)
var _corpo := Node3D.new()
var _cabeca: MeshInstance3D
var _rabo: MeshInstance3D


func _init() -> void:
	# Não empurra o Bud: é ele que sai da frente.
	raio = -1.0
	position = CASA
	_sombra(0.3, 0.5)
	add_child(_corpo)
	_placa.font_size = 60
	_placa.outline_size = 22
	_placa.pixel_size = 0.0065
	_placa.modulate = CLARO
	_placa.outline_modulate = Tela.ESCURO
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_placa.no_depth_test = true
	_placa.position.y = 1.65
	add_child(_placa)
	var m := Malha.new()
	m.bola(Vector3(0, 0.5, 0), Vector3(0.21, 0.2, 0.42), 9, 6, CARAMELO)
	m.bola(Vector3(0, 0.45, 0.24), Vector3(0.17, 0.19, 0.2), 8, 5, CLARO)
	m.vara(Vector3(0, 0.58, 0.28), Vector3(0, 0.76, 0.42), 0.13, 0.12, 7, CARAMELO)
	m.vara(Vector3(0, 0.66, 0.33), Vector3(0, 0.71, 0.37), 0.15, 0.15, 8, Bairro.VERMELHO)
	for z: float in [0.27, -0.27]:
		for lado: float in [-1.0, 1.0]:
			# As pernas em X andam juntas; o balanço é do shader das figuras.
			var perna := Vector2(-1 if lado * z > 0.0 else -2, 0)
			m.vara(Vector3(lado * 0.12, 0.42, z), Vector3(lado * 0.12, 0.05, z), 0.07, 0.05, 6, CARAMELO, perna)
			m.bola(Vector3(lado * 0.12, 0.05, z + 0.03), Vector3(0.065, 0.05, 0.09), 6, 4, CLARO, perna)
	var no := _peca(m.pronta(), Vector3.ZERO, _corpo)
	no.material_override = _material
	m = Malha.new()
	m.bola(Vector3.ZERO, Vector3(0.2, 0.18, 0.2), 9, 6, CARAMELO)
	m.bola(Vector3(0, -0.05, 0.2), Vector3(0.11, 0.09, 0.15), 8, 5, CLARO)
	m.bola(Vector3(0, 0.0, 0.34), Vector3(0.05, 0.04, 0.04), 6, 4, ESCURO)
	m.caixa(Vector3(0, -0.14, 0.27), Vector3(0.08, 0.03, 0.14), Color("ff7f96"))
	for lado: float in [-1.0, 1.0]:
		m.bola(Vector3(lado * 0.09, 0.05, 0.17), Vector3(0.035, 0.045, 0.03), 6, 4, ESCURO)
		m.triangulo(Vector3(lado * 0.07, 0.15, 0), Vector3(lado * 0.2, 0.08, 0), Vector3(lado * 0.24, 0.27, 0.05), Vector3(0, 0, 1), CARAMELO.darkened(0.3))
		m.triangulo(Vector3(lado * 0.07, 0.15, 0), Vector3(lado * 0.2, 0.08, 0), Vector3(lado * 0.24, 0.27, 0.05), Vector3(0, 0, -1), CARAMELO.darkened(0.3))
	_cabeca = _peca(m.pronta(), Vector3(0, 0.84, 0.46), _corpo)
	m = Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0.2, -0.12), 0.05, 0.05, 5, CARAMELO)
	m.vara(Vector3(0, 0.2, -0.12), Vector3(0, 0.36, -0.04), 0.05, 0.02, 5, CLARO)
	_rabo = _peca(m.pronta(), Vector3(0, 0.58, -0.38), _corpo)
	m = Malha.new()
	m.disco(0.34, 0.05, 10, Color("3a2418"))
	for i in 7:
		var a := i * TAU / 7
		m.bola(Vector3(sin(a) * 0.36, 0.04, cos(a) * 0.36), Vector3(0.14, 0.09, 0.14), 6, 4, Color("7a4e30"))
	_buraco = _peca(m.pronta())
	_buraco.top_level = true
	_buraco.hide()
	_achado.texture = preload("res://icones/sementes.svg")
	_achado.pixel_size = 1.1 / _achado.texture.get_height()
	_achado.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_achado.no_depth_test = true
	_achado.hide()
	add_child(_achado)
	_au.text = "Au! Au!"
	_au.font_size = 80
	_au.outline_size = 26
	_au.pixel_size = 0.007
	_au.outline_modulate = Tela.ESCURO
	_au.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_au.no_depth_test = true
	_au.position = Vector3(0, 1.7, 0)
	_au.hide()
	add_child(_au)


## Começo de um passeio. `ha_semente`: ainda tem uma para achar nesta visita.
func vir(ha_semente: bool) -> void:
	carona = false
	position = CASA
	seguindo = 0.0
	_cansado = 0.0
	_cavando = 0.0
	_late_em = 0.0
	_cava_em = randf_range(15.0, 35.0) if ha_semente else INF
	_buraco.hide()
	_achado.hide()
	_au.hide()


static func chao_fofo(onde: Vector3) -> bool:
	for n in CHAO_FOFO:
		var d := (onde - Bairro.meio_da_quadra(n)).abs()
		# No meio do jardim da loja passa a calçada de pedra.
		if d.x < 3.6 and d.z < 3.6 and (n != 10 or d.x > 1.3):
			return true
	return false


func _policia_perto() -> Node3D:
	for p: Node in get_tree().get_nodes_in_group(POLICIA):
		if p is Node3D and p.is_visible_in_tree() and position.distance_to(p.global_position) < FARO:
			return p
	return null


func _latir(dt: float) -> Node3D:
	_late_em -= dt
	_au.visible = _late_em > ENTRE_LATIDOS - 0.6
	var quem := _policia_perto()
	if quem != null and _late_em <= 0.0:
		_late_em = ENTRE_LATIDOS
		jogo.sons.tocar("latido")
	return quem


func _cavar(dt: float) -> void:
	_cavando -= dt
	_material.set_shader_parameter("animado", 1.0)
	_sentado = 0.0
	_corpo.position.y = 0.0
	_corpo.rotation.x = 0.28 + 0.06 * sin(_idade * 24.0)
	_cabeca.rotation = Vector3(0.5, 0, 0.2 * sin(_idade * 12.0))
	_rabo.rotation.z = sin(_idade * 20.0) * 0.7
	_buraco.scale = Vector3.ONE * clampf(1.0 - _cavando / CAVA_POR, 0.05, 1.0)
	if fmod(_cavando, 0.16) < dt:
		jogo.sons.tocar("cavar")
		jogo.fagulhas.estourar(_buraco.position + Vector3.UP * 0.15, 4, TERRA, 2.6, 0.13, 0.5, 9.0, 0.3)
	if _cavando <= 0.0:
		_corpo.rotation.x = 0.0
		_cava_em = INF
		seguindo = 10.0
		_achado.show()
		_achado.position = Vector3(0, 0.6, 0.5)
		var sobe := create_tween()
		sobe.tween_property(_achado, "position", Vector3(0, 2.1, 0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		sobe.tween_interval(2.0)
		sobe.tween_callback(_achado.hide)
		jogo.fagulhas.estourar(position + Vector3.UP * 1.4, 24, Fagulhas.FESTA, 4.0, 0.13, 0.8, 8.0, 0.5)
		achou.emit()


func subir_na_carona() -> void:
	# O que ele cavava fica para depois.
	_cavando = 0.0
	_corpo.rotation.x = 0.0
	_buraco.hide()
	carona = true
	correndo = true
	get_child(0).hide()


## Na amarelinha ele assiste do chão, sem o nome por cima das casas.
func assistir() -> void:
	subir_na_carona()
	get_child(0).show()
	_placa.hide()


func latir_de_alegria() -> void:
	if _late_em <= 0.0:
		_late_em = ENTRE_LATIDOS
		jogo.sons.tocar("latido", 1.1)


func avancar(dt: float, bud: Vector3) -> void:
	_idade += dt
	if carona:
		_late_em -= dt
		_au.visible = _late_em > ENTRE_LATIDOS - 0.6
		_material.set_shader_parameter("animado", 1.0 if correndo else 0.0)
		_sentado = 0.0 if correndo else 1.0
		_corpo.rotation.x = -0.5 * _sentado
		_corpo.position.y = -0.1 * _sentado
		_cabeca.rotation = Vector3(0.45 * _sentado, 0, 0.12 * sin(_idade * 3.0))
		_rabo.rotation.z = sin(_idade * 20.0) * 0.7
		return
	var ameaca := _latir(dt)
	if _cavando > 0.0:
		_cavar(dt)
		return
	if position.distance_to(bud) < 7.0:
		_cava_em -= dt
		if _cava_em <= 0.0 and ameaca == null and bola.rapidez.length() < 0.5 and chao_fofo(position):
			_cavando = CAVA_POR
			_buraco.position = position + _frente() * 0.55
			_buraco.show()
			return
	_cansado = maxf(0.0, _cansado - dt)
	# Ficou para trás, longe da vista: volta para casa.
	if position.distance_to(bud) > 25.0 and position.distance_to(CASA) > 10.0 and bud.distance_to(CASA) > 18.0:
		position = CASA
		seguindo = 0.0
	var ate := bud - position
	if seguindo > 0.0:
		seguindo -= dt
		if seguindo <= 0.0:
			_largar()
	elif _cansado <= 0.0 and ate.length() < FAREJA:
		seguindo = 30.0
	var rapidez := 0.0
	if _cansado <= 0.0 and not bola.fora() and position.distance_to(bola.position) < 8.0 and bud.distance_to(bola.position) < 12.0:
		# Bola é bola: larga o Bud e corre atrás dela, parando um instante depois de cada toque.
		seguindo = maxf(seguindo, 3.0)
		ate = bola.position - position
		rapidez = 5.2 if bola.rapidez.length() < 7.0 else 0.0
	elif seguindo > 0.0:
		if ate.length() > FICA_A:
			rapidez = clampf((ate.length() - FICA_A) * 3.0, 1.2, 10.0)
	else:
		ate = _destino - position
		if _parado > 0.0:
			_parado -= dt
		elif ate.length() < 0.3:
			_parado = randf_range(2.0, 4.5)
			_destino = PONTOS.pick_random()
		else:
			rapidez = 1.7
	var perto := bud - position
	if perto.length() < LICENCA:
		# Para o lado, e não só para trás, senão ficaria sempre na frente dele.
		ate = -perto + Vector3(perto.z, 0, -perto.x) * 1.2 if perto.length() > 0.01 else Vector3.RIGHT
		rapidez = 6.5
	if rapidez > 0.0:
		var antes := position
		var livre := jogo.horda.afastar(Vector2(position.x, position.z) + Vector2(ate.x, ate.z).normalized() * rapidez * dt, 0.35)
		position = Vector3(clampf(livre.x, -34.5, 34.5), 0, clampf(livre.y, -34.5, Bairro.FIM - 0.5))
		# Encostou em alguma coisa e não sai do lugar: muda de ideia.
		_preso = _preso + dt if antes.distance_to(position) < rapidez * dt * 0.35 else 0.0
		if _preso > 0.8:
			_largar()
	if ameaca != null and rapidez <= 0.0:
		ate = ameaca.global_position - position
	if rapidez > 0.0 or seguindo > 0.0 or ameaca != null:
		rotation.y = lerp_angle(rotation.y, atan2(ate.x, ate.z), 1.0 - exp(-9.0 * dt))
	_material.set_shader_parameter("animado", 1.0 if rapidez > 0.0 else 0.0)
	_sentado = move_toward(_sentado, 0.0 if rapidez > 0.0 or ameaca != null else 1.0, dt * 5.0)
	_corpo.rotation.x = -0.5 * _sentado
	_corpo.position.y = -0.1 * _sentado
	_cabeca.rotation = Vector3(0.45 * _sentado, 0, 0.12 * sin(_idade * 1.3))
	_rabo.rotation.z = sin(_idade * (16.0 if seguindo > 0.0 else 5.0)) * (0.7 if seguindo > 0.0 else 0.25)


func _largar() -> void:
	seguindo = 0.0
	_cansado = 8.0
	_preso = 0.0
	_parado = 1.0
	_destino = PONTOS.pick_random()
