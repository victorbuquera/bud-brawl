class_name Mapa
extends Node3D

const MEIA_ARENA := 35.0


func _ready() -> void:
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * (MEIA_ARENA + 0.6) * 2.0
	chao.mesh = plano
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/chao.gdshader")
	chao.material_override = material
	add_child(chao)

	var m := Malha.new()
	var borda := MEIA_ARENA + 0.9
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * borda, 0.4, 0), Vector3(0.6, 0.8, borda * 2 + 0.6), Color("e9d8a6"))
		m.caixa(Vector3(0, 0.4, lado * borda), Vector3(borda * 2 + 0.6, 0.8, 0.6), Color("e9d8a6"))
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 420
	for i in 46:
		var p := Vector3(sorteio.randf_range(-33, 33), 0, sorteio.randf_range(-33, 33))
		m.transformacao = Transform3D(Basis(Vector3.UP, sorteio.randf() * TAU), p)
		match i % 3:
			0:
				m.caixa(Vector3(0, 0.03, 0), Vector3(1.6, 0.06, 1.6), Color("c79a63"))
				m.disco(0.65, 0.07, 10, Color("a8794a"))
			1:
				m.caixa(Vector3(0, 0.02, 0), Vector3(0.8, 0.04, 0.8), Color("efe9f5"))
			2:
				m.disco(0.5, 0.025, 8, Color("55467d"))
	var enfeites := MeshInstance3D.new()
	enfeites.mesh = m.pronta()
	enfeites.material_override = Malha.material()
	add_child(enfeites)
