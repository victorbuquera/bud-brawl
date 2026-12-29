class_name Isqueiro
extends Arma


func nome() -> String:
	return "Isqueiro"


static func labareda() -> ArrayMesh:
	var m := Malha.new()
	m.caixa(Vector3.ZERO, Vector3(0.24, 0.24, 0.34), Color("ff8a1f"))
	return m.pronta()
