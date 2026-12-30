class_name Janela
extends RefCounted
## A hora do dia no quartinho: o céu na janela e a luz que entra por ela.
## O instante vai de 0 (manhã) a 1 (tarde), 2 (noite) e 3 (manhã de novo), e
## pode parar em qualquer ponto do caminho.

const MEIO := Vector3(2.9, 3.95, -2.9)
const VIDRO := Vector2(3.0, 2.6)
## Instante, céu em cima, céu embaixo, prédios e a cor que a sala pega.
const HORAS: Array[Array] = [
	[0.0, Color("5fbdf0"), Color("bfe9fa"), Color("4f8a78"), Color(1.0, 0.98, 0.94)],
	[1.0, Color("f08a4b"), Color("ffc96b"), Color("8a4a5c"), Color(1.0, 0.82, 0.66)],
	[1.5, Color("5a3a86"), Color("e8607a"), Color("4a2850"), Color(0.76, 0.62, 0.78)],
	[2.0, Color("1c1642"), Color("3a2f74"), Color("120d2b"), Color(0.52, 0.52, 0.8)],
	[2.55, Color("4a4490"), Color("f59a86"), Color("3a2f5c"), Color(0.8, 0.68, 0.82)],
	[3.0, Color("5fbdf0"), Color("bfe9fa"), Color("4f8a78"), Color(1.0, 0.98, 0.94)],
]

var sala := ShaderMaterial.new()
var vidro := ShaderMaterial.new()


func _init(origem: Vector3) -> void:
	sala.shader = preload("res://shaders/quarto.gdshader")
	sala.set_shader_parameter("origem", origem)
	vidro.shader = preload("res://shaders/ceu.gdshader")
	pintar(0.0)


func pintar(instante: float) -> void:
	var t := fposmod(instante, 3.0)
	var i := 0
	while HORAS[i + 1][0] < t:
		i += 1
	var k := inverse_lerp(HORAS[i][0], HORAS[i + 1][0], t)
	var cores: Array[Vector3] = []
	for c in range(1, 5):
		var cor: Color = HORAS[i][c].lerp(HORAS[i + 1][c], k)
		cores.append(Vector3(cor.r, cor.g, cor.b))
	vidro.set_shader_parameter("alto", cores[0])
	vidro.set_shader_parameter("baixo", cores[1])
	vidro.set_shader_parameter("predios", cores[2])
	sala.set_shader_parameter("ambiente", cores[3])
	# De dia o sol cruza a janela e desce; de madrugada nasce do outro lado.
	var dia := t if t < 2.0 else t - 3.0
	var sol := Vector2(0.75 - 1.4 * dia, 0.6 - 0.75 * dia * dia) if dia >= 0.0 else Vector2(0.75, 0.6 - 9.0 * dia * dia)
	var lua := Vector2(0.55 + (2.0 - t) * 0.6, 0.55 - 7.0 * (t - 2.0) * (t - 2.0))
	vidro.set_shader_parameter("sol", sol)
	vidro.set_shader_parameter("lua", lua)
	vidro.set_shader_parameter("noite", smoothstep(1.45, 1.9, t) * (1.0 - smoothstep(2.2, 2.6, t)))
	vidro.set_shader_parameter("passou", t)
	sala.set_shader_parameter("abajur", smoothstep(1.3, 1.8, t) * (1.0 - smoothstep(2.4, 2.8, t)))
	# O chão claro fica do lado contrário ao do sol.
	var claro := smoothstep(-0.9, 0.0, sol.y)
	var astro := sol if claro > 0.0 else lua
	sala.set_shader_parameter("rumo", Vector3(-0.35 - astro.x * 0.75, -0.75 - astro.y * 0.45, 0.95))
	sala.set_shader_parameter("feixe", Vector3(0.62, 0.5, 0.28) * claro if claro > 0.0 else Vector3(0.14, 0.2, 0.42) * smoothstep(-0.6, 0.4, lua.y))
