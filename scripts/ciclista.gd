class_name Ciclista
extends Figurante
## Dá voltas pelas ruas do meio e buzina quando o Bud para na frente.

const RODA := 0.36
const EIXO := 0.55
const SELIM := 0.92
const GUIDAO := Vector3(0.27, 1.06, 0.36)
const PEDAL := Vector3(0.13, 0.36, 0.02)
const MANIVELA := 0.16
const CANTOS: Array[Vector3] = [Vector3(1.3, 0, -18.7), Vector3(18.7, 0, -18.7), Vector3(18.7, 0, 18.7), Vector3(1.3, 0, 18.7)]

var _rodas: Array[MeshInstance3D] = []
var _manivela: MeshInstance3D
var _giro := 0.0
var _parou := false


func _init() -> void:
	raio = 0.6
	volta = dar_a_volta(CANTOS, 2.2)
	_sombra(0.35, 0.95)
	var m := Malha.new()
	desenhar_quadro(m, Bairro.VERMELHO)
	_peca(m.pronta())
	m = Malha.new()
	desenhar_roda(m)
	var roda := m.pronta()
	for z: float in [EIXO, -EIXO]:
		_rodas.append(_peca(roda, Vector3(0, RODA, z)))
	m = Malha.new()
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(lado * 0.07, 0, 0), Vector3(lado * 0.07, lado * MANIVELA, 0), 0.025, 0.025, 4, Bairro.METAL)
		m.caixa(Vector3(lado * PEDAL.x, lado * MANIVELA, 0), Vector3(0.12, 0.04, 0.1), Tela.ESCURO)
	_manivela = _peca(m.pronta(), Vector3(0, PEDAL.y, PEDAL.z))
	var cena := Vizinho.vestir(preload("res://modelos/personagem/ciclista.gltf"),
		{ "Skin": "8a5a3c", "Shirt": "ffd23f", "Pants": "2f7fb8", "Belt": "2b1d1a", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" })
	add_child(cena)
	_esqueleto = cena.find_children("*", "Skeleton3D", true, false)[0]
	var quadril := _esqueleto.get_bone_global_rest(_esqueleto.find_bone("UpperLeg.L")).origin
	cena.position = Vector3(0, SELIM - quadril.y * Vizinho.ESCALA, -0.2)
	var capacete := BoneAttachment3D.new()
	_esqueleto.add_child(capacete)
	capacete.bone_name = "Head"
	m = Malha.new()
	m.bola(Vector3(0, 0.62, 0), Vector3(0.7, 0.55, 0.76), 10, 6, Bairro.VERMELHO)
	for x: float in [-0.25, 0.0, 0.25]:
		m.caixa(Vector3(x, 1.05, 0), Vector3(0.09, 0.24, 0.85), Bairro.BRANCO)
	_peca(m.pronta(), Vector3.ZERO, capacete)
	_sentar()


func avancar(dt: float, bud: Vector3) -> void:
	var barrado := _seguir(dt, 4.4, bud)
	if barrado and not _parou:
		jogo.sons.tocar("toque", 1.7)
	_parou = barrado
	_giro += _ritmo * dt / RODA
	for r in _rodas:
		r.rotation.x = _giro
	_manivela.rotation.x = _giro * 0.45
	_pedalar()


static func desenhar_quadro(m: Malha, cor: Color) -> void:
	var tras := Vector3(0, RODA, -EIXO)
	var frente := Vector3(0, RODA, EIXO)
	var pedal := Vector3(0, PEDAL.y, PEDAL.z)
	var selim := Vector3(0, SELIM - 0.14, -0.22)
	var mesa := Vector3(0, 0.9, 0.38)
	for par: Array in [[tras, pedal], [tras, selim], [pedal, selim], [pedal, mesa], [selim.lerp(pedal, 0.15), mesa], [mesa, frente]]:
		m.vara(par[0], par[1], 0.035, 0.035, 5, cor)
	m.vara(mesa, Vector3(0, GUIDAO.y, GUIDAO.z), 0.03, 0.03, 5, Bairro.METAL)
	m.vara(Vector3(-GUIDAO.x - 0.06, GUIDAO.y, GUIDAO.z), Vector3(GUIDAO.x + 0.06, GUIDAO.y, GUIDAO.z), 0.03, 0.03, 5, Tela.ESCURO)
	m.caixa(selim + Vector3(0, 0.05, -0.02), Vector3(0.2, 0.07, 0.32), Tela.ESCURO)
	m.caixa(Vector3(0, 0.98, 0.62), Vector3(0.42, 0.28, 0.3), Bairro.MADEIRA)


static func desenhar_roda(m: Malha) -> void:
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		m.vara(Vector3(0, cos(a), sin(a)) * (RODA - 0.04), Vector3(0, cos(b), sin(b)) * (RODA - 0.04), 0.04, 0.04, 4, Tela.ESCURO)
	for i in 3:
		var raio_da_roda := Vector3(0, cos(PI * i / 3.0), sin(PI * i / 3.0)) * (RODA - 0.05)
		m.vara(-raio_da_roda, raio_da_roda, 0.012, 0.012, 3, Color("cfd3de"))


## O pacote não tem ninguém pedalando: braços e pernas são dobrados à mão.
func _sentar() -> void:
	_esqueleto.reset_bone_poses()
	var barriga := _esqueleto.find_bone("Abdomen")
	var pose := _esqueleto.get_bone_global_rest(barriga)
	_esqueleto.set_bone_global_pose(barriga, Transform3D(Basis(Vector3.RIGHT, 0.4) * pose.basis, pose.origin))
	for lado: Array in [["L", 1.0], ["R", -1.0]]:
		_dobrar("UpperArm." + lado[0], "LowerArm." + lado[0], "Fist." + lado[0], GUIDAO * Vector3(lado[1], 1, 1), Vector3(lado[1], -0.6, -0.2))
	_pedalar()


func _pedalar() -> void:
	for lado: Array in [["L", 1.0], ["R", -1.0]]:
		var volta_do_pe: Vector3 = Vector3(0, cos(_manivela.rotation.x), sin(_manivela.rotation.x)) * MANIVELA * lado[1]
		_dobrar("UpperLeg." + lado[0], "LowerLeg." + lado[0], "Foot." + lado[0], PEDAL * Vector3(lado[1], 1, 1) + volta_do_pe + Vector3(0, 0.08, -0.05), Vector3(0, 0.4, 1))
