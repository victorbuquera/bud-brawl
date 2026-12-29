class_name ItemArma
extends Node3D

const RAIO := 1.1

var arma: Arma
var _figura := MeshInstance3D.new()


func _init(nova: Arma) -> void:
	arma = nova
	_figura.mesh = arma.malha_item()
	_figura.material_override = Malha.material()
	_figura.rotation.x = 0.7
	add_child(_figura)
	var base := Malha.new()
	base.disco(0.75, 0.04, 12, Color("ffe27a"))
	base.disco(0.6, 0.05, 12, Color("5c6468"))
	var chao := MeshInstance3D.new()
	chao.mesh = base.pronta()
	chao.material_override = Malha.material()
	add_child(chao)


func _process(dt: float) -> void:
	rotation.y += dt * 1.6
	_figura.position.y = 0.75 + sin(Time.get_ticks_msec() * 0.004) * 0.12


func _notification(aviso: int) -> void:
	# Arma que nunca foi achada não tem dono na cena.
	if aviso == NOTIFICATION_PREDELETE and is_instance_valid(arma) and not arma.is_inside_tree():
		arma.free()
