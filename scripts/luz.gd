class_name Luz
## A cor da luz do mundo: sol, sombra e poste. Não há luz em tempo real: os
## shaders `figura` e `cidade` fazem a conta com o que este script manda.

## Cor no lado do sol, cor no escuro, de onde vem o sol e quanto a sombra do chão escurece.
const MANHA := [Vector3(1.07, 1.02, 0.93), Vector3(0.55, 0.61, 0.77), Vector3(-0.5, 0.8, 0.32), 0.36]
const TARDE := [Vector3(1.2, 0.94, 0.66), Vector3(0.54, 0.48, 0.68), Vector3(0.7, 0.7, 0.3), 0.42]
const NOITE := [Vector3(0.58, 0.65, 0.88), Vector3(0.35, 0.38, 0.58), Vector3(-0.35, 0.85, 0.25), 0.3]
const CHUVA := [Vector3(0.9, 0.95, 1.0), Vector3(0.6, 0.66, 0.75), Vector3(-0.3, 0.9, 0.25), 0.14]
const SOLZAO := [Vector3(1.22, 1.1, 0.88), Vector3(0.56, 0.58, 0.76), Vector3(-0.5, 0.8, 0.32), 0.46]
## O escuro da sombra puxa para o azul.
const TOM_DA_SOMBRA := Vector3(0.12, 0.16, 0.4)
## A altura de onde a lâmpada clareia quem passa, e até onde ela conta.
const LAMPADA := Vector3(0, 3.0, 0)
const LONGE := 22.0
const POSTES := ["luz_poste_a", "luz_poste_b", "luz_poste_c", "luz_poste_d"]

## Na cidade o sol anda com a hora: nasce à esquerda, passa por cima e se põe à
## direita; de noite a lua faz o mesmo. Metros de sombra por metro de altura no
## começo e no fim do dia e da noite, e o quanto ela pende sempre para o fundo.
const PENDE_O_SOL := 1.3
const PENDE_A_LUA := 0.8
const PARA_O_FUNDO := 0.38
## Segundos em que a sombra some e volta quando o sol troca com a lua.
const TROCA := 4.0

static var _sombra: ShaderMaterial
static var _agora := []
static var _relevo: ImageTexture


## `hora` é a da cidade; negativa, a luz não anda, como na partida.
static func pintar(dourado: float, escuro: float, chuva: float, solzao: float, hora := -1.0) -> void:
	var luz := _entre(MANHA, SOLZAO, solzao)
	luz = _entre(luz, TARDE, dourado)
	luz = _entre(luz, CHUVA, chuva * 0.85)
	luz = _entre(luz, NOITE, escuro)
	luz.append(luz[2])
	if hora >= 0.0:
		_andar_com_a_hora(luz, hora)
	if luz == _agora:
		return
	_agora = luz
	RenderingServer.global_shader_parameter_set("luz_sol", luz[0])
	RenderingServer.global_shader_parameter_set("luz_sombra", luz[1])
	RenderingServer.global_shader_parameter_set("luz_rumo", luz[2].normalized())
	RenderingServer.global_shader_parameter_set("luz_rumo_da_sombra", luz[4].normalized())
	RenderingServer.global_shader_parameter_set("luz_chao", Vector3.ONE.lerp(TOM_DA_SOMBRA, luz[3]))


static func _andar_com_a_hora(luz: Array, hora: float) -> void:
	var de_noite := hora >= Clima.DIA
	var dura := Clima.NOITE if de_noite else Clima.DIA
	var parte := clampf((hora - Clima.DIA if de_noite else hora) / dura, 0.0, 1.0)
	var lado := lerpf(-1.0, 1.0, parte) * (PENDE_A_LUA if de_noite else PENDE_O_SOL)
	# Na troca a sombra some, para não pular de um lado para o outro.
	var firme := smoothstep(0.0, TROCA, minf(parte, 1.0 - parte) * dura)
	luz[2] = Vector3(lado * firme, 1.0, PARA_O_FUNDO)
	luz[3] *= firme
	luz[4] = Vector3(lado, 1.0, PARA_O_FUNDO)


## Acende os quatro postes mais perto do Bud.
static func acender(pes: Array[Vector3], bud: Vector3, quanto: float) -> void:
	var perto: Array[Vector3] = []
	if quanto > 0.0:
		perto = pes.duplicate()
		perto.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(bud) < b.distance_squared_to(bud))
	for i in POSTES.size():
		var luz := Vector4.ZERO
		if i < perto.size():
			var p := perto[i] + LAMPADA
			luz = Vector4(p.x, p.y, p.z, quanto * smoothstep(LONGE, LONGE * 0.7, perto[i].distance_to(bud)))
		RenderingServer.global_shader_parameter_set(POSTES[i], luz)


## O material que desenha a sombra no chão; o mesmo para tudo que não sai dele.
static func sombra() -> ShaderMaterial:
	if not _sombra:
		_sombra = sombra_propria()
	return _sombra


## Para quem sobe em rampa e precisa mudar o `piso`.
static func sombra_propria() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/sombra_no_chao.gdshader")
	# Antes das poças de luz, da fumaça e dos avisos no chão.
	m.render_priority = -20
	return m


## Faz a sombra de `material` acompanhar as rampas da pista de skate.
static func seguir_a_pista(material: ShaderMaterial) -> void:
	const PASSO := 0.1
	var canto := Pista.MEIO + Pista.AREA.position
	if _relevo == null:
		var lados := Vector2i((Pista.AREA.size / PASSO).round())
		var foto := Image.create_empty(lados.x, lados.y, false, Image.FORMAT_RH)
		for z in lados.y:
			for x in lados.x:
				foto.set_pixel(x, z, Color(Pista.chao_em(canto + (Vector2(x, z) + Vector2(0.5, 0.5)) * PASSO), 0, 0))
		_relevo = ImageTexture.create_from_image(foto)
	material.set_shader_parameter("relevo", _relevo)
	material.set_shader_parameter("onde_relevo", Vector4(canto.x, canto.y, Pista.AREA.size.x, Pista.AREA.size.y))


## Volta ao chão plano, na altura do `piso`.
static func esquecer_a_pista(material: ShaderMaterial) -> void:
	material.set_shader_parameter("onde_relevo", Vector4.ZERO)


## Liga a sombra de tudo que há dentro de `no`, menos do que é só tinta no chão.
static func projetar(no: Node, material := sombra()) -> void:
	for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		m.material_overlay = material


## A malha do cenário sem o que é chão, só com o que faz sombra. Nula se não sobrar nada.
static func recortar(malha: Mesh) -> ArrayMesh:
	var sobra := PackedVector3Array()
	for s in malha.get_surface_count():
		var dados := malha.surface_get_arrays(s)
		var p: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var ordem: PackedInt32Array = dados[Mesh.ARRAY_INDEX] if dados[Mesh.ARRAY_INDEX] else PackedInt32Array(range(p.size()))
		for i in range(0, ordem.size(), 3):
			var a := p[ordem[i]]
			var b := p[ordem[i + 1]]
			var c := p[ordem[i + 2]]
			if maxf(a.y, maxf(b.y, c.y)) > 0.15:
				sobra.append(a)
				sobra.append(b)
				sobra.append(c)
	if sobra.is_empty():
		return null
	var pronta := ArrayMesh.new()
	var partes := []
	partes.resize(Mesh.ARRAY_MAX)
	partes[Mesh.ARRAY_VERTEX] = sobra
	pronta.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, partes)
	return pronta


static func _entre(a: Array, b: Array, quanto: float) -> Array:
	return range(4).map(func(i: int) -> Variant: return lerp(a[i], b[i], quanto))
