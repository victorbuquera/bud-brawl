class_name Boneco
extends Node3D

const CENA := preload("res://modelos/personagem/casual.gltf")
const ESCALA := 0.72
## Velocidade do pé no chão na animação de corrida, para ele não patinar.
const PASSO := 4.8 * ESCALA
const BRACOS: Array[String] = ["Torso", "Neck", "Head", "Shoulder.L", "UpperArm.L", "LowerArm.L", "Fist.L", "Shoulder.R", "UpperArm.R", "LowerArm.R", "Fist.R"]
const PELE := Color("e0a27a")
const MOLETOM := Color("35b8a6")
const GORRO := Color("e8505b")
const BARBA := Color("5b3a29")

## Tempo do puxão depois do tiro, em partes do intervalo entre tiros.
const COMECA_A_PUXAR := 0.2
const TERMINA_DE_PUXAR := 0.85
## Até onde a mão esquerda leva o elástico, no espaço do esqueleto. Mais para
## trás, o gorro esconderia a mão da câmera de cima.
const PUXADO := Vector3(-0.16, 1.85, 0.66)
const DURACAO_DO_SALTO := 0.45
## Ponta de cada braço da forquilha, no desenho do estilingue.
const PONTA := Vector2(0.27, 0.46)

static var _malha: ArrayMesh
## Meio do elástico em descanso, visto da mão que segura o estilingue.
static var _descanso := Vector3.ZERO

var _arvore := AnimationTree.new()
var _correndo := 0.0
var _mirando := 0.0
var _desde_o_tiro := 9.0
var _intervalo := 0.3
var _salto := 0.0
var _giro_antes := 0.0
var _curva := 0.0
var _inclinado := 0.0
var _cena: Node3D
var _esqueleto: Skeleton3D
var _ossos := {}


func montar(material: Material) -> void:
	var cena := CENA.instantiate()
	cena.scale = Vector3.ONE * ESCALA
	add_child(cena)
	var tocador: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	var corpo: MeshInstance3D = cena.find_children("*", "MeshInstance3D", true, false)[0]
	var esqueleto: Skeleton3D = corpo.get_parent()
	_cena = cena
	_esqueleto = esqueleto
	for nome: String in ["UpperArm.L", "LowerArm.L", "Fist.L", "Fist.R", "PoleTarget.L", "PoleTarget.R"]:
		_ossos[nome] = esqueleto.find_bone(nome)
	if _malha == null:
		_malha = _pintar(corpo, esqueleto, tocador)
	corpo.mesh = _malha
	corpo.material_override = material
	corpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for nome: String in ["Idle", "Run"]:
		tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_arvore.tree_root = _misturas(cena.get_path_to(esqueleto))
	_arvore.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	cena.add_child(_arvore)
	_arvore.anim_player = _arvore.get_path_to(tocador)
	_arvore.active = true
	# Só a pose do braço esticado interessa; o recuo da animação é de arma de fogo.
	_arvore["parameters/firme/scale"] = 0.0
	levantar()


## `ritmo` é a velocidade para a frente do corpo; negativa quando ele recua mirando.
func avancar(dt: float, ritmo: float, mirando: bool) -> void:
	_correndo = lerpf(_correndo, 1.0 if ritmo != 0.0 else 0.0, 1.0 - exp(-14.0 * dt))
	_mirando = lerpf(_mirando, 1.0 if mirando else 0.0, 1.0 - exp(-22.0 * dt))
	_arvore["parameters/correr/blend_amount"] = _correndo
	_arvore["parameters/ritmo/scale"] = ritmo / PASSO
	_arvore["parameters/mirar/blend_amount"] = _mirando
	_arvore.advance(dt)
	_desde_o_tiro += dt
	_puxar_elastico()
	_balancar(dt, ritmo)


func atirou(intervalo: float) -> void:
	_desde_o_tiro = 0.0
	_intervalo = intervalo


func comemorar() -> void:
	_salto = DURACAO_DO_SALTO


## A mão esquerda pega o elástico, puxa até o queixo e solta na hora do tiro.
## Dois ossos do modelo que não movem nada carregam o elástico e a semente.
func _puxar_elastico() -> void:
	var garfo := _esqueleto.get_bone_global_pose(_ossos["Fist.R"])
	var solto := garfo * _descanso
	var parte := smoothstep(COMECA_A_PUXAR, TERMINA_DE_PUXAR, _desde_o_tiro / _intervalo) * _mirando
	var puxado := solto.lerp(PUXADO, parte)
	# Depois de solto, o elástico passa do ponto e vibra.
	puxado += (solto - PUXADO).normalized() * 0.4 * exp(-_desde_o_tiro * 22.0) * cos(_desde_o_tiro * 75.0) * _mirando
	_esqueleto.set_bone_global_pose(_ossos["PoleTarget.R"], Transform3D(Basis.IDENTITY, puxado))
	var semente := Basis.IDENTITY.scaled(Vector3.ONE * clampf(parte * 6.0, 0.001, 1.0))
	_esqueleto.set_bone_global_pose(_ossos["PoleTarget.L"], Transform3D(semente, puxado))
	if _mirando > 0.01:
		var mao := _esqueleto.get_bone_global_pose(_ossos["Fist.L"]).origin
		_levar_mao(mao.lerp(puxado, _mirando), _mirando)


## Dobra ombro e cotovelo esquerdos para a mão chegar ao ponto.
func _levar_mao(ate: Vector3, peso: float) -> void:
	var braco := _esqueleto.get_bone_global_pose(_ossos["UpperArm.L"])
	var antebraco := _esqueleto.get_bone_global_pose(_ossos["LowerArm.L"])
	var mao := _esqueleto.get_bone_global_pose(_ossos["Fist.L"]).origin
	var a := braco.origin.distance_to(antebraco.origin)
	var b := antebraco.origin.distance_to(mao)
	var eixo := ate - braco.origin
	var longe := clampf(eixo.length(), absf(a - b) + 0.01, a + b - 0.01)
	eixo = eixo.normalized()
	var ao_longo := (a * a - b * b + longe * longe) / (2.0 * longe)
	# O cotovelo abre para fora, que é o que a câmera de cima mostra.
	var fora := (antebraco.origin - braco.origin).slide(eixo).normalized().lerp(Vector3(1, -0.25, -0.35).slide(eixo).normalized(), peso).normalized()
	var cotovelo := braco.origin + eixo * ao_longo + fora * sqrt(maxf(a * a - ao_longo * ao_longo, 0.0))
	braco.basis = Basis(Quaternion((antebraco.origin - braco.origin).normalized(), (cotovelo - braco.origin).normalized())) * braco.basis
	_girar(_ossos["UpperArm.L"], braco.basis)
	antebraco = _esqueleto.get_bone_global_pose(_ossos["LowerArm.L"])
	mao = _esqueleto.get_bone_global_pose(_ossos["Fist.L"]).origin
	antebraco.basis = Basis(Quaternion((mao - antebraco.origin).normalized(), (braco.origin + eixo * longe - antebraco.origin).normalized())) * antebraco.basis
	_girar(_ossos["LowerArm.L"], antebraco.basis)


## Só a rotação: a animação não repõe a escala dos ossos, e gravá-la a cada
## quadro acumula erro até deformar o braço em partidas longas.
func _girar(osso: int, no_esqueleto: Basis) -> void:
	var pai := _esqueleto.get_bone_global_pose(_esqueleto.get_bone_parent(osso)).basis.orthonormalized()
	_esqueleto.set_bone_pose_rotation(osso, (pai.inverse() * no_esqueleto).get_rotation_quaternion())


## Peso do corpo: deita para onde corre, inclina na curva, recua no tiro e salta.
func _balancar(dt: float, ritmo: float) -> void:
	var giro := global_rotation.y
	var virada := wrapf(giro - _giro_antes, -PI, PI) / maxf(dt, 0.001)
	_giro_antes = giro
	_curva = lerpf(_curva, clampf(virada * 0.04, -0.3, 0.3) * _correndo, 1.0 - exp(-10.0 * dt))
	_inclinado = lerpf(_inclinado, 0.14 * signf(ritmo), 1.0 - exp(-10.0 * dt))
	_cena.rotation = Vector3(_inclinado, 0, -_curva)
	_cena.position.z = -0.12 * exp(-_desde_o_tiro * 16.0) * _mirando
	_salto = maxf(0.0, _salto - dt)
	var t := 1.0 - _salto / DURACAO_DO_SALTO
	var alto := sin(t * PI) if _salto > 0.0 else 0.0
	_cena.position.y = alto * 0.7
	_cena.scale = Vector3(1.0 - alto * 0.12, 1.0 + alto * 0.18, 1.0 - alto * 0.12) * ESCALA


func cair() -> void:
	_arvore["parameters/vivo/transition_request"] = "caido"


func levantar() -> void:
	_arvore["parameters/vivo/transition_request"] = "de_pe"
	_correndo = 0.0
	_mirando = 0.0
	avancar(0.0, 0.0, false)


static func _misturas(esqueleto: NodePath) -> AnimationNodeBlendTree:
	var a := AnimationNodeBlendTree.new()
	for par: Array in [["parado", "Idle"], ["corrida", "Run"], ["tiro", "Shoot_OneHanded"], ["queda", "Death"]]:
		var n := AnimationNodeAnimation.new()
		n.animation = par[1]
		a.add_node(par[0], n)
	var mirar := AnimationNodeBlend2.new()
	mirar.filter_enabled = true
	for osso in BRACOS:
		mirar.set_filter_path(NodePath("%s:%s" % [esqueleto, osso]), true)
	var vivo := AnimationNodeTransition.new()
	vivo.xfade_time = 0.12
	vivo.add_input("de_pe")
	vivo.add_input("caido")
	a.add_node("ritmo", AnimationNodeTimeScale.new())
	a.add_node("firme", AnimationNodeTimeScale.new())
	a.add_node("correr", AnimationNodeBlend2.new())
	a.add_node("mirar", mirar)
	a.add_node("vivo", vivo)
	a.connect_node("ritmo", 0, "corrida")
	a.connect_node("firme", 0, "tiro")
	a.connect_node("correr", 0, "parado")
	a.connect_node("correr", 1, "ritmo")
	a.connect_node("mirar", 0, "correr")
	a.connect_node("mirar", 1, "firme")
	a.connect_node("vivo", 0, "mirar")
	a.connect_node("vivo", 1, "queda")
	a.connect_node("output", 0, "vivo")
	return a


## Junta corpo repintado, roupa e estilingue numa superfície só: um desenho em vez de nove.
static func _pintar(corpo: MeshInstance3D, esqueleto: Skeleton3D, tocador: AnimationPlayer) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in corpo.mesh.get_surface_count():
		var parte := corpo.mesh.surface_get_material(s).resource_name
		if parte == "Hair":
			continue
		var dados := corpo.mesh.surface_get_arrays(s)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var normais: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
		var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
		var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
		for t in range(0, indices.size(), 3):
			var meio: Vector3 = (pontos[indices[t]] + pontos[indices[t + 1]] + pontos[indices[t + 2]]) / 3.0
			if parte == "Face" and meio.y < 2.66:
				continue
			st.set_color(_cor(parte, meio))
			for k in 3:
				var i := indices[t + k]
				st.set_normal(normais[i])
				st.set_bones(ossos.slice(i * 4, i * 4 + 4))
				st.set_weights(pesos.slice(i * 4, i * 4 + 4))
				st.add_vertex(pontos[i])
	_vestir(st, _roupa_da_cabeca(), corpo.skin, "Head")
	for lado: float in [-1.0, 1.0]:
		_vestir(st, _chinelo(lado), corpo.skin, "Foot.L" if lado > 0.0 else "Foot.R")
	# O estilingue é desenhado na pose de tiro e trazido de volta para a pose de repouso da mão.
	tocador.play("Shoot_OneHanded")
	tocador.seek(0.0, true)
	var pose := esqueleto.get_bone_global_pose(esqueleto.find_bone("Fist.R"))
	tocador.stop()
	var repouso := corpo.skin.get_bind_pose(_vinculo(corpo.skin, "Fist.R")).affine_inverse()
	_vestir(st, _estilingue(pose.origin), corpo.skin, "Fist.R", repouso * pose.affine_inverse())
	var forquilha := _forquilha(pose.origin)
	_descanso = pose.affine_inverse() * (forquilha * Vector3(0, PONTA.y, -0.1))
	var bolsa := corpo.skin.get_bind_pose(_vinculo(corpo.skin, "PoleTarget.R")).affine_inverse()
	for lado: float in [-1.0, 1.0]:
		_elastico(st, corpo.skin, repouso * pose.affine_inverse() * (forquilha * Vector3(lado * PONTA.x, PONTA.y, 0)), bolsa * Vector3(lado * 0.07, 0, 0))
	var couro := Malha.new()
	couro.caixa(Vector3(0, 0, -0.03), Vector3(0.2, 0.15, 0.08), Color("7a4a2a"))
	_vestir(st, couro, corpo.skin, "PoleTarget.R", bolsa)
	var semente := Malha.new()
	semente.bola(Vector3(0, 0, 0.08), Vector3(0.1, 0.1, 0.13), 6, 4, Color("e8cf94"))
	_vestir(st, semente, corpo.skin, "PoleTarget.L", corpo.skin.get_bind_pose(_vinculo(corpo.skin, "PoleTarget.L")).affine_inverse())
	st.index()
	return st.commit()


static func _cor(parte: String, p: Vector3) -> Color:
	match parte:
		"Shirt":
			return MOLETOM
		"Pants":
			return Color("3d4f8a")
		"Belt":
			return Color("2a9485")
		"Face":
			return BARBA
	if p.y < 0.42:
		return Color("f4efe2")
	if absf(p.x) > 0.5 and absf(p.x) < 1.2 and p.y > 1.5 and p.y < 2.1:
		return MOLETOM
	return PELE


static func _vinculo(pele: Skin, osso: String) -> int:
	for i in pele.get_bind_count():
		if pele.get_bind_name(i) == osso:
			return i
	push_error("Osso sem vínculo: " + osso)
	return 0


static func _vestir(st: SurfaceTool, peca: Malha, pele: Skin, osso: String, para := Transform3D.IDENTITY) -> void:
	var dados := peca.pronta().surface_get_arrays(0)
	var ossos := PackedInt32Array([_vinculo(pele, osso), 0, 0, 0])
	var base := para.basis.orthonormalized()
	for i in dados[Mesh.ARRAY_VERTEX].size():
		st.set_color(dados[Mesh.ARRAY_COLOR][i])
		st.set_normal(base * dados[Mesh.ARRAY_NORMAL][i])
		st.set_bones(ossos)
		st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
		st.add_vertex(para * dados[Mesh.ARRAY_VERTEX][i])


static func _anel(m: Malha, centro: Vector3, y0: float, r0: Vector2, y1: float, r1: Vector2, cor: Color, lados := 10) -> void:
	for i in lados:
		var a := TAU * i / lados
		var b := TAU * (i + 1) / lados
		var fora := Vector3(cos((a + b) * 0.5), 0.3 if r1.x < r0.x else 0.0, sin((a + b) * 0.5))
		m.quadro(
			centro + Vector3(cos(a) * r0.x, y0, sin(a) * r0.y), centro + Vector3(cos(b) * r0.x, y0, sin(b) * r0.y),
			centro + Vector3(cos(b) * r1.x, y1, sin(b) * r1.y), centro + Vector3(cos(a) * r1.x, y1, sin(a) * r1.y), fora, cor)


static func _roupa_da_cabeca() -> Malha:
	var m := Malha.new()
	var c := Vector3(0, 2.78, 0)
	_anel(m, c, 0.0, Vector2(0.60, 0.60), 0.2, Vector2(0.60, 0.60), Color("f6c95c"))
	_anel(m, c, 0.2, Vector2(0.60, 0.60), 0.21, Vector2(0.55, 0.55), Color("f6c95c"))
	_anel(m, c, 0.2, Vector2(0.55, 0.55), 0.42, Vector2(0.44, 0.44), GORRO)
	_anel(m, c, 0.42, Vector2(0.44, 0.44), 0.56, Vector2(0.2, 0.2), GORRO)
	m.caixa(c + Vector3(0, 0.62, 0), Vector3(0.24, 0.2, 0.24), Color("fff4ec"))
	m.caixa(Vector3(0, 2.3, 0.2), Vector3(0.92, 0.26, 0.66), BARBA)
	m.caixa(Vector3(0, 2.14, 0.24), Vector3(0.6, 0.2, 0.5), BARBA)
	m.caixa(Vector3(0, 2.35, 0.54), Vector3(0.24, 0.06, 0.04), Color("d9766a"))
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.2, 2.57, 0.47), Vector3(0.24, 0.15, 0.06), Color("fff4ec"))
		m.caixa(Vector3(lado * 0.2, 2.545, 0.5), Vector3(0.1, 0.1, 0.05), Color("2b1d1a"))
		m.caixa(Vector3(lado * 0.2, 2.65, 0.48), Vector3(0.26, 0.07, 0.1), Color("c98660"))
	return m


static func _chinelo(lado: float) -> Malha:
	var m := Malha.new()
	m.caixa(Vector3(lado * 0.264, 0.0, 0.03), Vector3(0.3, 0.07, 0.56), Color("f6c95c"))
	m.caixa(Vector3(lado * 0.264, 0.13, 0.12), Vector3(0.3, 0.06, 0.1), GORRO)
	return m


static func _forquilha(mao: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, 0.4).scaled(Vector3.ONE * 1.35), mao + Vector3(0, 0, 0.1))


static func _estilingue(mao: Vector3) -> Malha:
	var m := Malha.new()
	var madeira := Color("b87440")
	var casca := Color("8a5530")
	m.transformacao = _forquilha(mao)
	m.vara(Vector3(0, -0.3, 0), Vector3(0, 0.08, 0), 0.075, 0.085, 6, madeira)
	m.vara(Vector3(0, -0.16, 0), Vector3(0, 0.02, 0), 0.095, 0.095, 6, Color("e8505b"))
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(0, 0.05, 0), Vector3(lado * 0.23, 0.22, 0), 0.085, 0.07, 6, madeira)
		m.vara(Vector3(lado * 0.23, 0.2, 0), Vector3(lado * PONTA.x, PONTA.y + 0.05, 0), 0.07, 0.06, 6, madeira)
		m.vara(Vector3(lado * PONTA.x, PONTA.y - 0.05, 0), Vector3(lado * PONTA.x, PONTA.y + 0.03, 0), 0.085, 0.085, 6, casca)
	return m


## Tira entre a forquilha e a bolsa: cada ponta segue um osso, então ela estica.
static func _elastico(st: SurfaceTool, pele: Skin, na_ponta: Vector3, na_bolsa: Vector3) -> void:
	var ponta := _vinculo(pele, "Fist.R")
	var bolsa := _vinculo(pele, "PoleTarget.R")
	const MEIA := 0.045
	for eixo: Vector3 in [Vector3.UP, Vector3.RIGHT]:
		for frente: bool in [true, false]:
			for k: int in ([0, 1, 2, 1, 3, 2] if frente else [0, 2, 1, 1, 2, 3]):
				var desvio := eixo * (MEIA if k % 2 else -MEIA)
				st.set_color(Color("ffd9a0"))
				st.set_normal(Vector3.UP)
				st.set_bones(PackedInt32Array([ponta if k < 2 else bolsa, 0, 0, 0]))
				st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
				st.add_vertex((na_ponta if k < 2 else na_bolsa) + desvio)
