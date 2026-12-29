class_name ItemChao
extends Node3D

enum Tipo { COMIDA, IMA, BAU }

const RAIO := 1.1

var tipo: Tipo


func _init(novo: Tipo) -> void:
	tipo = novo


static func gema() -> ArrayMesh:
	var m := Malha.new()
	m.caixa(Vector3.ZERO, Vector3(0.2, 0.2, 0.2), Color("5fd0ff"))
	return m.pronta()
