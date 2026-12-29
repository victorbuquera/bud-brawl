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

static var _malha: ArrayMesh

var _arvore := AnimationTree.new()
var _correndo := 0.0
var _mirando := 0.0


func montar(material: Material) -> void:
	var cena := CENA.instantiate()
	cena.scale = Vector3.ONE * ESCALA
	add_child(cena)
	var tocador: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	var corpo: MeshInstance3D = cena.find_children("*", "MeshInstance3D", true, false)[0]
	var esqueleto: Skeleton3D = corpo.get_parent()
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
	levantar()


## `ritmo` é a velocidade para a frente do corpo; negativa quando ele recua mirando.
func avancar(dt: float, ritmo: float, mirando: bool) -> void:
	_correndo = lerpf(_correndo, 1.0 if ritmo != 0.0 else 0.0, 1.0 - exp(-14.0 * dt))
	_mirando = lerpf(_mirando, 1.0 if mirando else 0.0, 1.0 - exp(-22.0 * dt))
	_arvore["parameters/correr/blend_amount"] = _correndo
	_arvore["parameters/ritmo/scale"] = ritmo / PASSO
	_arvore["parameters/mirar/blend_amount"] = _mirando
	_arvore.advance(dt)


func atirou() -> void:
	_arvore["parameters/inicio/seek_request"] = 0.0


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
	a.add_node("inicio", AnimationNodeTimeSeek.new())
	a.add_node("correr", AnimationNodeBlend2.new())
	a.add_node("mirar", mirar)
	a.add_node("vivo", vivo)
	a.connect_node("ritmo", 0, "corrida")
	a.connect_node("inicio", 0, "tiro")
	a.connect_node("correr", 0, "parado")
	a.connect_node("correr", 1, "ritmo")
	a.connect_node("mirar", 0, "correr")
	a.connect_node("mirar", 1, "inicio")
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


static func _estilingue(mao: Vector3) -> Malha:
	var m := Malha.new()
	var madeira := Color("9a6236")
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, 0.75), mao + Vector3(0, 0, 0.12))
	m.caixa(Vector3(0, 0.05, 0), Vector3(0.14, 0.5, 0.14), madeira)
	m.caixa(Vector3(0, 0.34, 0), Vector3(0.52, 0.14, 0.14), madeira)
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.23, 0.55, 0), Vector3(0.12, 0.36, 0.14), madeira)
	m.caixa(Vector3(0, 0.68, -0.03), Vector3(0.46, 0.07, 0.05), Color("f2e6d0"))
	return m
