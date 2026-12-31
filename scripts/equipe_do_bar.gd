class_name EquipeDoBar
extends Node3D
## Quem trabalha no Bar do Arlindo. Beto, o barman, fica atrás do balcão: limpa,
## arruma as garrafas e prepara o que o Bud pede. Rose, a garçonete, anda pelo
## salão: atende quem está na mesa, passa pano e leva o pedido do Bud.
## Fica dentro do `Bar`, com posições a partir do meio da quadra.

## O pedido chegou à mesa: "cafe" ou "pastel".
signal entregou(o_que: String)

## Por onde o barman anda, atrás do balcão.
const FUNDO := -3.1
const DE_UM_LADO := Vector2(-2.9, -0.1)
## O estrado atrás do balcão: sem ele, a câmera só veria o alto da cabeça.
const ESTRADO := 0.4
## Onde a garçonete espera, na ponta do balcão, e o corredor por onde ela passa.
const CASA := Vector3(1.0, 0, -2.4)
const CORREDOR := -1.15
## Onde ela para em cada mesa de `Bar.MESAS`.
const AO_LADO: Array[Vector3] = [Vector3(-2.5, 0, -0.45), Vector3(0.6, 0, -0.75), Vector3(-0.6, 0, 1.95)]
const PASSO := 1.7
const PREPARO := 1.4
## Onde as mãos trabalham, a partir dos pés de cada um: o pano no balcão, as
## garrafas da prateleira de cima e o tampo da mesa (a distância é até o meio da mesa).
const NO_BALCAO := Vector3(0, 0.79, 0.5)
const NA_PRATELEIRA := Vector3(0, 1.36, 0.72)
const TAMPO := 0.84
const DO_MEIO := 0.45
const BRACO := 0.72

var barman: Vizinho
var garconete: Vizinho
var _bandeja := MeshInstance3D.new()
var _lida_do_barman: Lida
var _lida_da_garconete: Lida
## O pano que fica no ombro do Beto: sai de lá quando vai para a mão.
var _no_ombro: MeshInstance3D
var _vai_para := 0.0
var _barman_espera := 1.0
var _de_costas := false
var _rota: Array[Vector3] = []
var _espera := 2.0
## A mesa para onde ela vai, ou -1 quando volta ao balcão.
var _mesa := -1
var _limpando := false
## O pedido do Bud: o quê, para que mesa, e quanto falta para ficar pronto.
var _pedido := ""
var _do_bud := -1
var _pronto_em := 0.0
var _levando := false


func _ready() -> void:
	barman = Vizinho.new("Beto", null, preload("res://modelos/personagem/engravatado.gltf"),
		{ "Skin": "c98660", "Black": "2b2636", "Belt": "1d1a24", "Shirt": "fff4ec", "Details": "c8323e", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" })
	barman.na_cabeca(_bigode())
	add_child(barman)
	# Avental e pano no ombro.
	var m := Malha.new()
	m.caixa(Vector3(0, 0.55, 0.27), Vector3(0.5, 0.5, 0.05), Color("8a5530"))
	barman.add_child(_no(m))
	m = Malha.new()
	m.caixa(Vector3(0.3, 1.2, 0.12), Vector3(0.16, 0.34, 0.24), Color("f7f3ee"))
	m.caixa(Vector3(0.3, 1.14, 0.125), Vector3(0.17, 0.05, 0.245), Color("3d8bd4"))
	_no_ombro = _no(m)
	barman.add_child(_no_ombro)
	garconete = Vizinho.new("Rose", null, preload("res://modelos/personagem/freguesa.gltf"),
		{ "Skin": "e0a27a", "Shirt": "2f7d5a", "Pants": "2b2636", "Detail": "fff4ec", "Belt": "fff4ec", "Face": Vizinho.OLHOS, "Hair": "b0432e" })
	garconete.na_cabeca(_laco())
	add_child(garconete)
	m = Malha.new()
	m.caixa(Vector3(0, 0.62, 0.26), Vector3(0.42, 0.42, 0.04), Color("f7f3ee"))
	garconete.add_child(_no(m))
	m = Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0.04, 0), 0.34, 0.34, 14, Color("c9d6de"))
	m.vara(Vector3(0, 0.04, 0), Vector3(0, 0.22, 0), 0.08, 0.1, 10, Color("f7f3ee"))
	_bandeja = _no(m)
	_bandeja.position = Vector3(0, 1.12, 0.5)
	garconete.add_child(_bandeja)
	for quem: Vizinho in [barman, garconete]:
		quem._placa.text = quem.nome
	_lida_do_barman = Lida.new(barman, Color("f7f3ee"), Color("3d8bd4"))
	_lida_da_garconete = Lida.new(garconete, Color("ffd23f"), Color("f7f3ee"))
	recomecar()


static func _no(m: Malha) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = m.pronta()
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return no


static func _bigode() -> ArrayMesh:
	var m := Malha.new()
	for lado: float in [-1.0, 1.0]:
		m.bola(Vector3(lado * 0.2, 0.24, 0.66), Vector3(0.24, 0.09, 0.1), 8, 5, Color("2b1d1a"))
		m.bola(Vector3(lado * 0.43, 0.3, 0.6), Vector3(0.08, 0.08, 0.07), 8, 5, Color("2b1d1a"))
	m.bola(Vector3(0, 0.0, 0.56), Vector3(0.16, 0.14, 0.12), 8, 5, Color("2b1d1a"))
	# Topete penteado.
	m.bola(Vector3(0.08, 0.98, 0.3), Vector3(0.46, 0.24, 0.42), 10, 6, Color("2b1d1a"))
	return m.pronta()


static func _laco() -> ArrayMesh:
	var m := Malha.new()
	for lado: float in [-1.0, 1.0]:
		m.bola(Vector3(lado * 0.24, 0.98, 0.1), Vector3(0.24, 0.18, 0.12), 8, 5, Color("ffd23f"))
	m.bola(Vector3(0, 0.98, 0.12), Vector3(0.1, 0.11, 0.11), 8, 5, Color("e8505b"))
	return m.pronta()


func recomecar() -> void:
	barman.position = Vector3(-1.9, ESTRADO, FUNDO)
	barman.rotation.y = 0.0
	garconete.position = CASA
	garconete.rotation.y = 0.0
	_vai_para = barman.position.x
	_lida_do_barman.fazer(Lida.NADA)
	_lida_da_garconete.fazer(Lida.NADA)
	_rota.clear()
	_mesa = -1
	_espera = 2.0
	_limpando = false
	_bandeja.hide()
	cancelar()


## Esquece o pedido: o Bud levantou antes de chegar.
func cancelar() -> void:
	_pedido = ""
	_levando = false
	_bandeja.hide()


func pedir(o_que: String, mesa: int) -> void:
	_pedido = o_que
	_do_bud = mesa
	_pronto_em = PREPARO
	_levando = false


## `ocupadas` são as mesas com gente por perto.
func avancar(dt: float, ocupadas: Array) -> void:
	_cuidar_do_barman(dt)
	_cuidar_da_garconete(dt, ocupadas)
	_lida_do_barman.avancar(dt)
	_lida_da_garconete.avancar(dt)
	_no_ombro.visible = not _lida_do_barman.pano.visible


func _cuidar_do_barman(dt: float) -> void:
	_pronto_em -= dt
	if _pedido != "" and not _levando:
		# Prepara de frente para o salão, na ponta do balcão perto dela.
		_vai_para = DE_UM_LADO.y
		_de_costas = false
	if absf(barman.position.x - _vai_para) > 0.02:
		_lida_do_barman.fazer(Lida.NADA)
		_tocar(barman, "Walk")
		_virar(barman, PI * 0.5 * signf(_vai_para - barman.position.x), dt)
		barman.position.x = move_toward(barman.position.x, _vai_para, PASSO * dt)
		return
	# Chegou: para de dar passos.
	if barman._tocador.current_animation == "Walk":
		_tocar(barman, "Idle")
	_virar(barman, PI if _de_costas else 0.0, dt)
	_barman_espera -= dt
	if _barman_espera > 0.0:
		return
	_barman_espera = randf_range(2.5, 4.5)
	if _lida_do_barman.fazendo != Lida.NADA or randf() < 0.4:
		_vai_para = randf_range(DE_UM_LADO.x, DE_UM_LADO.y)
		_de_costas = randf() < 0.5
		_lida_do_barman.fazer(Lida.NADA)
	else:
		# De frente, passa pano no balcão; de costas, arruma as garrafas.
		if _de_costas:
			_lida_do_barman.fazer(Lida.GARRAFAS, NA_PRATELEIRA)
		else:
			_lida_do_barman.fazer(Lida.PANO, NO_BALCAO)


func _cuidar_da_garconete(dt: float, ocupadas: Array) -> void:
	if _pedido != "" and not _levando and _pronto_em <= 0.0 and _rota.is_empty() and garconete.position.distance_to(CASA) < 0.05:
		_levando = true
		_bandeja.show()
		_ir(_do_bud)
	elif _pedido != "" and not _levando and _rota.is_empty() and garconete.position.distance_to(CASA) >= 0.05:
		_ir(-1)
	if not _rota.is_empty():
		var alvo := _rota[0]
		var ate := alvo - garconete.position
		if ate.length() > 0.02:
			garconete.rotation.y = atan2(ate.x, ate.z)
		garconete.position = garconete.position.move_toward(alvo, PASSO * dt)
		_lida_da_garconete.fazer(Lida.NADA)
		_tocar(garconete, "Walk_Carry" if _levando else "Walk")
		if garconete.position == alvo:
			_rota.pop_front()
			if _rota.is_empty():
				_chegar()
		return
	if _mesa >= 0:
		var para_a_mesa := Bar.MESAS[_mesa] - garconete.position
		garconete.rotation.y = atan2(para_a_mesa.x, para_a_mesa.z)
	else:
		garconete.rotation.y = 0.0
	_espera -= dt
	if _espera > 0.0 or _pedido != "":
		return
	_espera = randf_range(3.0, 5.0)
	if _mesa >= 0 and randf() < 0.5:
		_ir(-1)
		return
	# Metade das vezes atende quem está sentado; senão, limpa uma mesa vazia.
	var vazias := range(Bar.MESAS.size()).filter(func(i: int) -> bool: return i not in ocupadas)
	var atende := not ocupadas.is_empty() and (vazias.is_empty() or randf() < 0.5)
	_limpando = not atende
	_ir((ocupadas if atende else vazias).pick_random())


## Vai pelo corredor, para não atravessar balcão nem mesa.
func _ir(mesa: int) -> void:
	_mesa = mesa
	var destino := CASA if mesa < 0 else AO_LADO[mesa]
	_rota.assign([Vector3(garconete.position.x, 0, CORREDOR), Vector3(destino.x, 0, CORREDOR), destino])


func _chegar() -> void:
	if _levando:
		_levando = false
		_bandeja.hide()
		var o_que := _pedido
		_pedido = ""
		_tocar(garconete, "Idle")
		_lida_da_garconete.fazer(Lida.SERVE, _no_tampo())
		entregou.emit(o_que)
		_espera = 2.0
		return
	_tocar(garconete, "Idle")
	if _mesa >= 0 and _limpando:
		_lida_da_garconete.fazer(Lida.PANO, _no_tampo())


## O pedaço do tampo ao alcance da mão dela, que está de frente para a mesa.
func _no_tampo() -> Vector3:
	return Vector3(0, TAMPO, minf(garconete.position.distance_to(Bar.MESAS[_mesa]) - DO_MEIO, BRACO))


## Quem está limpando a mesa, para as faíscas do pano.
func limpando_em() -> Vector3:
	return Bar.MESAS[_mesa] if _limpando and _mesa >= 0 and _rota.is_empty() and _pedido == "" else Vector3.INF


## Vira aos poucos, sem pular de um lado para o outro.
static func _virar(quem: Vizinho, rumo: float, dt: float) -> void:
	quem.rotation.y = lerp_angle(quem.rotation.y, rumo, 1.0 - exp(-12.0 * dt))


static func _tocar(quem: Vizinho, qual: String) -> void:
	var tocador := quem._tocador
	if tocador.current_animation == qual:
		return
	tocador.get_animation(qual).loop_mode = Animation.LOOP_NONE if qual == "SitDown" else Animation.LOOP_LINEAR
	tocador.play(qual, 0.2)
