class_name Fumante
extends Figurante
## A turma do piquenique: sentada de pernas cruzadas, passa o tempo tragando,
## soltando fumaça e olhando para quem chega, de olho vermelho.

const QUADRIL := 0.2
const DESCANSO := Vector3(-0.42, 0.42, 0.34)

var nuvens: Nevoa
var _ritmo_proprio := 1.0
var _idade := 0.0
var _tragou := false
var _cabeca := -1
var _brasa: MeshInstance3D
var _boca: Node3D
var _olhar := 0.0
var rindo := false
var balanco := 0.0
var _cena: Node3D
var _cigarro: MeshInstance3D
var _violao: MeshInstance3D
var _placa := Label3D.new()


func _init(modelo: PackedScene, cores: Dictionary, atraso: float) -> void:
	raio = 0.4
	_idade = atraso
	_ritmo_proprio = 0.9 + 0.07 * atraso
	_sombra(0.42, 0.4)
	var cena := Vizinho.vestir(modelo, cores)
	add_child(cena)
	_cena = cena
	_esqueleto = cena.find_children("*", "Skeleton3D", true, false)[0]
	_cabeca = _esqueleto.find_bone("Head")
	var cabeca := BoneAttachment3D.new()
	_esqueleto.add_child(cabeca)
	cabeca.bone_name = "Head"
	var m := Malha.new()
	for lado: float in [-1.0, 1.0]:
		# Olho grande, vermelho e meio fechado: tem de se ver da câmera.
		m.bola(Vector3(lado * 0.244, 0.36, 0.4), Vector3(0.15, 0.125, 0.08), 10, 6, Color("ff3b3b"))
		m.bola(Vector3(lado * 0.244, 0.445, 0.4), Vector3(0.165, 0.065, 0.105), 8, 4, Color(cores.Skin).darkened(0.12))
	_peca(m.pronta(), Vector3.ZERO, cabeca)
	_boca = Node3D.new()
	_boca.position = Vector3(0, 0.14, 0.52)
	cabeca.add_child(_boca)
	var mao := BoneAttachment3D.new()
	_esqueleto.add_child(mao)
	mao.bone_name = "Fist.R"
	m = Malha.new()
	m.vara(Vector3(0, 0.26, 0.08), Vector3(0, 0.26, 0.42), 0.032, 0.05, 6, Color("fff4ec"))
	_cigarro = _peca(m.pronta(), Vector3.ZERO, mao)
	m = Malha.new()
	m.bola(Vector3(0, 0.26, 0.44), Vector3(0.058, 0.058, 0.05), 6, 4, Color("ff7a2f"))
	_brasa = _peca(m.pronta(), Vector3.ZERO, mao)
	_violao = _peca(_desenhar_violao(), Vector3(-0.12, 0.52, 0.42))
	_violao.rotation = Vector3(-0.15, 0.0, 0.3)
	_violao.hide()
	_placa.font_size = 60
	_placa.outline_size = 22
	_placa.pixel_size = 0.0065
	_placa.outline_modulate = Tela.ESCURO
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_placa.no_depth_test = true
	_placa.position.y = 1.95
	add_child(_placa)


## De pé seria a frente em +z: o tampo olha para quem ouve, o braço vai para +x.
static func _desenhar_violao() -> ArrayMesh:
	var m := Malha.new()
	var madeira := Color("e0913a")
	m.bola(Vector3(-0.1, 0, 0), Vector3(0.27, 0.27, 0.1), 12, 5, madeira)
	m.bola(Vector3(0.19, 0, 0), Vector3(0.2, 0.2, 0.1), 12, 5, madeira)
	m.vara(Vector3(0.08, 0, 0.085), Vector3(0.08, 0, 0.115), 0.09, 0.09, 10, Tela.ESCURO)
	m.caixa(Vector3(-0.2, 0, 0.11), Vector3(0.05, 0.18, 0.04), Tela.ESCURO)
	m.caixa(Vector3(0.62, 0, 0.06), Vector3(0.62, 0.08, 0.06), Color("7a4a2a"))
	m.caixa(Vector3(0.99, 0, 0.05), Vector3(0.18, 0.14, 0.06), Color("5b3a29"))
	for y: float in [-0.022, 0.0, 0.022]:
		m.vara(Vector3(-0.2, y, 0.135), Vector3(0.95, y, 0.1), 0.006, 0.006, 3, Bairro.BRANCO)
	return m.pronta()


func pegar_violao(sim: bool) -> void:
	_violao.visible = sim
	_cigarro.visible = not sim
	_brasa.visible = not sim
	if not sim:
		_dobrar("UpperArm.L", "LowerArm.L", "Fist.L", DESCANSO * Vector3(-1, 1, 1), Vector3(1, -0.4, -0.3))


## Nome em cima da cabeça, dourado quando dá para fazer negócio.
func chamar(nome: String, novidade: bool, perto: bool) -> void:
	_placa.visible = perto or rindo
	_placa.text = "HAHAHA!" if rindo else nome + " !" if novidade else nome
	_placa.modulate = Tela.OURO if novidade or rindo else Color.WHITE
	_placa.rotation.z = 0.0
	_placa.position.y = 1.95 + (0.1 * absf(sin(_idade * 9.0)) if rindo else 0.0)


func sentar() -> void:
	_esqueleto.reset_bone_poses()
	var quadril := _esqueleto.get_bone_global_rest(_esqueleto.find_bone("UpperLeg.L")).origin.y * Vizinho.ESCALA
	get_child(1).position.y = QUADRIL - quadril
	for lado: Array in [["L", 1.0], ["R", -1.0]]:
		_dobrar("UpperLeg." + lado[0], "LowerLeg." + lado[0], "Foot." + lado[0], Vector3(-lado[1] * 0.12, 0.1, 0.42), Vector3(lado[1], 0.15, 0.4))
	_dobrar("UpperArm.L", "LowerArm.L", "Fist.L", DESCANSO * Vector3(-1, 1, 1), Vector3(1, -0.4, -0.3))
	avancar(0.0, position + Vector3(0, 0, 5))


func avancar(dt: float, bud: Vector3) -> void:
	_idade += dt * _ritmo_proprio
	var ate := bud - position
	var quer := clampf(angle_difference(rotation.y, atan2(ate.x, ate.z)), -0.9, 0.9) if ate.length() < 6.0 else 0.3 * sin(_idade * 0.5)
	_olhar = lerpf(_olhar, quer, 1.0 - exp(-4.0 * dt))
	var pose := _esqueleto.get_bone_global_rest(_cabeca)
	_esqueleto.set_bone_global_pose(_cabeca, Transform3D(Basis(Vector3.UP, _olhar) * Basis(Vector3.BACK, 0.09 * sin(_idade * 0.9)) * Basis(Vector3.RIGHT, -0.12) * pose.basis, pose.origin))
	_cena.rotation = Vector3(0.1 * sin(_idade * 16.0) if rindo else 0.0, 0, balanco * sin(_idade * 2.6))
	if _violao.visible:
		var bate := 0.11 * sin(_idade * 9.0)
		_dobrar("UpperArm.R", "LowerArm.R", "Fist.R", Vector3(-0.16, 0.5 + bate, 0.58), Vector3(-1, 0.1, -0.2))
		_dobrar("UpperArm.L", "LowerArm.L", "Fist.L", Vector3(0.42 + 0.07 * signf(sin(_idade * 1.3)), 0.68, 0.5), Vector3(1, -0.6, -0.1))
		return
	# Ciclo de 6 s: leva à boca, traga, baixa e solta a fumaça.
	var t := fmod(_idade, 6.0)
	var sobe := smoothstep(0.0, 0.8, t) * (1.0 - smoothstep(2.0, 2.8, t))
	var na_boca := transform.affine_inverse() * (_boca.global_position if is_inside_tree() else Vector3.ZERO) + Vector3(-0.16, -0.2, 0.05)
	_dobrar("UpperArm.R", "LowerArm.R", "Fist.R", DESCANSO.lerp(na_boca, sobe), Vector3(-1, -0.5, -0.2))
	_brasa.scale = Vector3.ONE * (1.0 + (0.5 if t > 0.9 and t < 2.0 else 0.0))
	if t < 1.0:
		_tragou = false
	elif t > 3.0 and not _tragou and nuvens != null:
		_tragou = true
		nuvens.baforar(_boca.global_position, _boca.global_basis.z.normalized())
