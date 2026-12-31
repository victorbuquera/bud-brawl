class_name Lida
extends RefCounted
## O trabalho de quem está de pé no bar: passar o pano, mexer nas garrafas e pôr o
## pedido na mesa. As pernas seguem a animação de parado; o tronco inclina um
## pouco e as mãos vão até o lugar certo.

enum { NADA, PANO, GARRAFAS, SERVE }

## Quanto o tronco inclina, em radianos: pouco, para a cabeça ficar longe da mesa.
const INCLINA := { NADA: 0.0, PANO: 0.2, GARRAFAS: 0.06, SERVE: 0.16 }
## Quanto dura pôr o pedido na mesa.
const SERVIR := 1.0
## Do pulso à palma, no tamanho do modelo.
const PALMA := 0.16
const OSSOS: Array[String] = ["Abdomen", "Head", "UpperArm.L", "LowerArm.L", "Fist.L", "UpperArm.R", "LowerArm.R", "Fist.R"]

var fazendo := NADA
## O pano na mão. Só aparece enquanto limpa.
var pano := MeshInstance3D.new()
var _quem: Vizinho
var _esqueleto: Skeleton3D
var _ossos := {}
var _antes := {}
var _alvo := Vector3.ZERO
var _peso := 0.0
var _tempo := 0.0
var _mostra := NADA


func _init(quem: Vizinho, cor: Color, barra: Color) -> void:
	_quem = quem
	_esqueleto = quem.find_children("*", "Skeleton3D", true, false)[0]
	for nome in OSSOS:
		_ossos[nome] = _esqueleto.find_bone(nome)
	# As mãos entram depois da animação: quem avança a animação é a lida.
	quem._tocador.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var m := Malha.new()
	m.caixa(Vector3(0, 0.02, 0), Vector3(0.34, 0.04, 0.26), cor)
	m.caixa(Vector3(0, 0.022, 0.1), Vector3(0.345, 0.042, 0.04), barra)
	pano.mesh = m.pronta()
	pano.material_override = Malha.material()
	pano.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pano.hide()
	quem.add_child(pano)


## `alvo` é o meio do lugar onde a mão trabalha, a partir dos pés da pessoa.
func fazer(o_que: int, alvo := Vector3.ZERO) -> void:
	if o_que != fazendo:
		_tempo = 0.0
	fazendo = o_que
	if o_que != NADA:
		_mostra = o_que
		_alvo = alvo


func avancar(dt: float) -> void:
	for osso: int in _antes:
		_esqueleto.set_bone_pose_rotation(osso, _antes[osso])
	_quem._tocador.advance(dt)
	_tempo += dt
	if fazendo == SERVE and _tempo > SERVIR:
		fazendo = NADA
	_peso = move_toward(_peso, 0.0 if fazendo == NADA else 1.0, dt * 4.0)
	pano.visible = _mostra == PANO and _peso > 0.5
	for osso: int in _ossos.values():
		_antes[osso] = _esqueleto.get_bone_pose_rotation(osso)
	if _peso <= 0.0:
		return
	var k := smoothstep(0.0, 1.0, _peso)
	_inclinar("Abdomen", INCLINA[_mostra] * k)
	_inclinar("Head", 0.12 * k)
	match _mostra:
		PANO:
			# Vai e vem de lado, abrindo um arco como quem esfrega.
			var onde := _alvo + Vector3(sin(_tempo * 5.0) * 0.24 - 0.06, 0, cos(_tempo * 10.0) * 0.05)
			_levar("R", onde, k)
			_levar("L", _alvo + Vector3(0.36, 0, -0.14), k)
			pano.position = onde
			pano.rotation.y = sin(_tempo * 5.0 + 0.6) * -0.25
		GARRAFAS:
			# Uma mão de cada vez vai à garrafa; a outra espera na frente do corpo.
			for lado: String in ["L", "R"]:
				var vai := smoothstep(-0.3, 0.5, sin(_tempo * 2.4) * (1.0 if lado == "L" else -1.0))
				var x := 0.2 if lado == "L" else -0.2
				_levar(lado, Vector3(x * 0.9, _alvo.y - 0.25, _alvo.z * 0.6).lerp(_alvo + Vector3(x, 0, 0), vai), k)
		SERVE:
			_levar("R", _alvo, k)


func _inclinar(nome: String, quanto: float) -> void:
	var osso: int = _ossos[nome]
	_girar(osso, Basis(Vector3.RIGHT, quanto) * _esqueleto.get_bone_global_pose(osso).basis.orthonormalized())


## Leva a palma até `ate`, dobrando o cotovelo para fora, e deixa a mão deitada.
func _levar(lado: String, ate: Vector3, peso: float) -> void:
	var braco := _esqueleto.get_bone_global_pose(_ossos["UpperArm." + lado])
	var antebraco := _esqueleto.get_bone_global_pose(_ossos["LowerArm." + lado])
	var pulso := _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
	var a := braco.origin.distance_to(antebraco.origin)
	var b := antebraco.origin.distance_to(pulso)
	var meta := pulso.lerp(_esqueleto.global_transform.affine_inverse() * _quem.to_global(ate) + Vector3(0, PALMA, -PALMA), peso)
	var eixo := meta - braco.origin
	var longe := clampf(eixo.length(), absf(a - b) + 0.01, a + b - 0.01)
	eixo = eixo.normalized()
	var ao_longo := (a * a - b * b + longe * longe) / (2.0 * longe)
	var fora := (antebraco.origin - braco.origin).slide(eixo).normalized()
	fora = fora.lerp(Vector3(0.7 if lado == "L" else -0.7, -0.5, -0.4).slide(eixo).normalized(), peso).normalized()
	var cotovelo := braco.origin + eixo * ao_longo + fora * sqrt(maxf(a * a - ao_longo * ao_longo, 0.0))
	_apontar("UpperArm." + lado, antebraco.origin - braco.origin, cotovelo - braco.origin, 1.0)
	antebraco = _esqueleto.get_bone_global_pose(_ossos["LowerArm." + lado])
	pulso = _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
	_apontar("LowerArm." + lado, pulso - antebraco.origin, braco.origin + eixo * longe - antebraco.origin, 1.0)
	_apontar("Fist." + lado, _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).basis.y, Vector3(0, -0.45, 1), peso)


func _apontar(nome: String, de: Vector3, para: Vector3, peso: float) -> void:
	var osso: int = _ossos[nome]
	var giro := Quaternion.IDENTITY.slerp(Quaternion(de.normalized(), para.normalized()), peso)
	_girar(osso, Basis(giro) * _esqueleto.get_bone_global_pose(osso).basis.orthonormalized())


func _girar(osso: int, no_esqueleto: Basis) -> void:
	var pai := _esqueleto.get_bone_global_pose(_esqueleto.get_bone_parent(osso)).basis.orthonormalized()
	_esqueleto.set_bone_pose_rotation(osso, (pai.inverse() * no_esqueleto).get_rotation_quaternion())
