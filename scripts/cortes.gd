class_name Cortes
extends Node3D
## O que o fininho do Seda deixa no ar: o rastro atrás da lâmina, os riscos em
## quem é cortado e as duas metades de quem cai.

const DURA_RASTRO := 0.13
const RISCOS := 24
const DURA_RISCO := 0.16
const METADES := 24
const DURA_METADE := 0.55

var _rastro := ImmediateMesh.new()
## Onde a lâmina esteve: o pé, a ponta e há quanto tempo.
var _marcas: Array[Array] = []
var _riscos: Array[MeshInstance3D] = []
var _idade_risco := PackedFloat32Array()
var _proximo_risco := 0
var _metades: Array[MeshInstance3D] = []
var _voo: Array[Dictionary] = []
var _proxima_metade := 0
## As duas metades de cada tipo de salgadinho, cortadas uma vez só.
var _cortadas := {}
var cor := Color(0.75, 0.93, 1.0)


func _init() -> void:
	var no := MeshInstance3D.new()
	no.mesh = _rastro
	no.material_override = _luz()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# O rastro é refeito todo quadro: uma caixa fixa evita ele sumir da vista.
	no.custom_aabb = AABB(Vector3(-40, -1, -40), Vector3(80, 6, 80))
	add_child(no)
	var risco := _malha_do_risco()
	for i in RISCOS:
		var r := MeshInstance3D.new()
		r.mesh = risco
		r.material_override = _luz()
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.hide()
		add_child(r)
		_riscos.append(r)
		_idade_risco.append(DURA_RISCO)
	var material := Malha.material(1.0)
	for i in METADES:
		var m := MeshInstance3D.new()
		m.material_override = material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.hide()
		add_child(m)
		_metades.append(m)
		_voo.append({ "idade": DURA_METADE })


static func _luz() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Um fio comprido e fino, mais grosso no meio.
static func _malha_do_risco() -> ArrayMesh:
	var m := Malha.new()
	for lado: float in [-1.0, 1.0]:
		m.triangulo(Vector3(-0.85, 0, 0), Vector3(0.85, 0, 0), Vector3(0, 0, lado * 0.09), Vector3.UP, Color.WHITE)
	return m.pronta()


## Mais uma posição da lâmina; `centro` é em volta de quem ela gira.
func lamina(pe: Vector3, ponta: Vector3) -> void:
	_marcas.append([pe, ponta, 0.0])


## O traço de um corte em cima de quem levou.
func riscar(onde: Vector2) -> void:
	var r := _riscos[_proximo_risco]
	_idade_risco[_proximo_risco] = 0.0
	_proximo_risco = (_proximo_risco + 1) % RISCOS
	r.position = Vector3(onde.x, 0.85, onde.y)
	r.rotation = Vector3(0, randf() * TAU, randf_range(-0.35, 0.35))
	r.show()


## Parte um salgadinho em dois, um para cada lado do golpe.
func fatiar(malha: Mesh, onde: Vector3, rumo: Vector2) -> void:
	if not _cortadas.has(malha):
		_cortadas[malha] = [_metade(malha, -1.0), _metade(malha, 1.0)]
	var lado := Vector3(-rumo.y, 0, rumo.x)
	for i in 2:
		var m := _metades[_proxima_metade]
		var s := i * 2.0 - 1.0
		m.mesh = _cortadas[malha][i]
		m.position = onde
		m.rotation = Vector3(0, atan2(rumo.x, rumo.y), 0)
		m.scale = Vector3.ONE
		m.show()
		_voo[_proxima_metade] = { "idade": 0.0, "indo": lado * s * randf_range(2.2, 3.4) + Vector3(rumo.x, 0, rumo.y) * 1.2 + Vector3.UP * randf_range(3.0, 4.2), "gira": s * randf_range(7.0, 11.0) }
		_proxima_metade = (_proxima_metade + 1) % METADES


static func _metade(malha: Mesh, lado: float) -> ArrayMesh:
	var m := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dados := malha.surface_get_arrays(0)
	var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var normais: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
	var cores: PackedColorArray = dados[Mesh.ARRAY_COLOR]
	var indices := PackedInt32Array(range(pontos.size()))
	if dados[Mesh.ARRAY_INDEX] != null and not (dados[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
		indices = dados[Mesh.ARRAY_INDEX]
	for t in range(0, indices.size(), 3):
		var meio: float = (pontos[indices[t]].x + pontos[indices[t + 1]].x + pontos[indices[t + 2]].x) / 3.0
		if meio * lado < 0.0:
			continue
		for k in 3:
			var i := indices[t + k]
			st.set_normal(normais[i])
			if not cores.is_empty():
				st.set_color(cores[i])
			# A beirada cortada encosta no plano do corte.
			st.add_vertex(Vector3(maxf(pontos[i].x * lado, 0.0) * lado, pontos[i].y, pontos[i].z))
	st.commit(m)
	return m


func avancar(dt: float, centro: Vector3) -> void:
	for marca in _marcas:
		marca[2] += dt
	while not _marcas.is_empty() and _marcas[0][2] > DURA_RASTRO:
		_marcas.pop_front()
	_desenhar(centro)
	for i in RISCOS:
		if not _riscos[i].visible:
			continue
		_idade_risco[i] += dt
		var k := _idade_risco[i] / DURA_RISCO
		_riscos[i].scale = Vector3(0.4 + 1.2 * minf(k * 3.0, 1.0), 1, 1.0 - k)
		(_riscos[i].material_override as StandardMaterial3D).albedo_color = Color(1, 1, 1, 1.0 - k)
		_riscos[i].visible = k < 1.0
	for i in METADES:
		if not _metades[i].visible:
			continue
		var v := _voo[i]
		v.idade += dt
		v.indo.y -= 14.0 * dt
		var m := _metades[i]
		m.position += v.indo * dt
		m.position.y = maxf(0.05, m.position.y)
		m.rotate_object_local(Vector3.BACK, v.gira * dt)
		m.scale = Vector3.ONE * (1.0 - smoothstep(0.65, 1.0, v.idade / DURA_METADE))
		m.visible = v.idade < DURA_METADE


## Liga as posições guardadas. Entre duas, anda em arco em volta do corpo, para
## o giro rápido não virar um polígono.
func _desenhar(centro: Vector3) -> void:
	_rastro.clear_surfaces()
	if _marcas.size() < 2:
		return
	_rastro.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in _marcas.size() - 1:
		var a := _marcas[i]
		var b := _marcas[i + 1]
		var antes := [a[0], a[1], a[2]]
		for k in range(1, 5):
			var t := k / 4.0
			var agora := [_arco(a[0], b[0], centro, t), _arco(a[1], b[1], centro, t), lerpf(a[2], b[2], t)]
			var f0: float = 1.0 - antes[2] / DURA_RASTRO
			var f1: float = 1.0 - agora[2] / DURA_RASTRO
			var pe0 := Color(cor, 0.0)
			for par: Array in [[antes[0], pe0], [antes[1], Color(cor, f0)], [agora[1], Color(cor, f1)], [antes[0], pe0], [agora[1], Color(cor, f1)], [agora[0], pe0]]:
				_rastro.surface_set_color(par[1])
				_rastro.surface_add_vertex(par[0])
			antes = agora
	_rastro.surface_end()


static func _arco(de: Vector3, ate: Vector3, centro: Vector3, t: float) -> Vector3:
	var u := de - centro
	var v := ate - centro
	var giro := lerp_angle(atan2(u.x, u.z), atan2(v.x, v.z), t)
	var raio := lerpf(Vector2(u.x, u.z).length(), Vector2(v.x, v.z).length(), t)
	return centro + Vector3(sin(giro) * raio, lerpf(u.y, v.y, t), cos(giro) * raio)
