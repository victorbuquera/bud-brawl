class_name Figurante
extends Node3D
## Quem só dá vida à cidade: anda sozinho, não fala e não atropela o Bud.

const FREIO := 2.4

## Espaço que ocupa, para o Bud não passar por dentro.
var raio := 0.5
var jogo: Principal
var volta: Curve3D
var _esqueleto: Skeleton3D
var _feito := 0.0
var _ritmo := 0.0


func avancar(_dt: float, _bud: Vector3) -> void:
	pass


## Meio do espaço ocupado.
func centro() -> Vector3:
	return position


func _frente() -> Vector3:
	return Vector3(sin(rotation.y), 0, cos(rotation.y))


## Percorre a volta e freia se o Bud estiver na frente. Diz se está barrado.
func _seguir(dt: float, rapidez: float, bud: Vector3) -> bool:
	var ate := bud - centro()
	var barrado := ate.length() < FREIO and ate.normalized().dot(_frente()) > 0.2
	_ritmo = move_toward(_ritmo, 0.0 if barrado else rapidez, (14.0 if barrado else 3.5) * dt)
	_feito = fposmod(_feito + _ritmo * dt, volta.get_baked_length())
	position = volta.sample_baked(_feito)
	var rumo := volta.sample_baked(fposmod(_feito + 0.25, volta.get_baked_length())) - position
	rotation.y = lerp_angle(rotation.y, atan2(rumo.x, rumo.z), 1.0 - exp(-12.0 * dt))
	return barrado


## Caminho fechado com os cantos arredondados.
static func dar_a_volta(cantos: Array[Vector3], curva: float) -> Curve3D:
	var c := Curve3D.new()
	c.bake_interval = 0.1
	for i in cantos.size():
		var aqui := cantos[i]
		var de := aqui.direction_to(cantos[i - 1]) * curva
		var para := aqui.direction_to(cantos[(i + 1) % cantos.size()]) * curva
		c.add_point(aqui + de, Vector3.ZERO, -de * 0.55)
		c.add_point(aqui + para, -para * 0.55, Vector3.ZERO)
	c.add_point(c.get_point_position(0))
	return c


func _peca(malha: ArrayMesh, onde := Vector3.ZERO, pai: Node3D = self) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.position = onde
	pai.add_child(no)
	return no


func _sombra(largo: float, fundo: float) -> void:
	var m := Malha.new()
	m.transformacao = Transform3D(Basis.from_scale(Vector3(largo, 1, fundo)), Vector3.ZERO)
	m.disco(1.0, 0.045, 12, Color(0.2, 0.15, 0.32))
	_peca(m.pronta())


## Leva a ponta do membro até `alvo`, no espaço do figurante, com a dobra para o lado de `dobra`.
func _dobrar(cima: String, baixo: String, ponta: String, alvo: Vector3, dobra: Vector3) -> void:
	var para := Transform3D.IDENTITY
	var no: Node3D = _esqueleto
	while no != self:
		para = no.transform * para
		no = no.get_parent()
	var ate := para.affine_inverse() * alvo
	var ossos: Array[int] = [_esqueleto.find_bone(cima), _esqueleto.find_bone(baixo), _esqueleto.find_bone(ponta)]
	var descanso: Array[Transform3D] = []
	for o in ossos:
		descanso.append(_esqueleto.get_bone_global_rest(o))
	var de := _esqueleto.get_bone_global_pose(ossos[0]).origin
	var a := descanso[0].origin.distance_to(descanso[1].origin)
	var b := descanso[1].origin.distance_to(descanso[2].origin)
	var reta := ate - de
	var longe := clampf(reta.length(), absf(a - b) + 0.01, a + b - 0.01)
	reta = reta.normalized()
	ate = de + reta * longe
	var ao_longo := (a * a - b * b + longe * longe) / (2.0 * longe)
	var fora := (dobra - reta * dobra.dot(reta)).normalized()
	var junta := de + reta * ao_longo + fora * sqrt(maxf(a * a - ao_longo * ao_longo, 0.0))
	_apontar(ossos[0], descanso[0], descanso[1].origin, de, junta)
	_apontar(ossos[1], descanso[1], descanso[2].origin, junta, ate)
	var giro := Quaternion((descanso[2].origin - descanso[1].origin).normalized(), (ate - junta).normalized())
	_esqueleto.set_bone_global_pose(ossos[2], Transform3D(descanso[2].basis if ponta.begins_with("Foot") else Basis(giro) * descanso[2].basis, ate))


func _apontar(osso: int, descanso: Transform3D, fim: Vector3, de: Vector3, ate: Vector3) -> void:
	var giro := Quaternion((fim - descanso.origin).normalized(), (ate - de).normalized())
	_esqueleto.set_bone_global_pose(osso, Transform3D(Basis(giro) * descanso.basis, de))
