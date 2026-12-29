class_name Malha
extends RefCounted

const SHADER := preload("res://shaders/figura.gdshader")

var transformacao := Transform3D.IDENTITY
var _st := SurfaceTool.new()


func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


static func material(animado := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("animado", animado)
	return m


## uv.x = quanto o vértice acompanha a mandíbula; uv.y = quanto acompanha o pulo.
func triangulo(a: Vector3, b: Vector3, c: Vector3, fora: Vector3, cor: Color, uv := Vector2.ZERO) -> void:
	var normal := (b - a).cross(c - a).normalized()
	# O Godot desenha a face cujos vértices estão em sentido horário.
	if normal.dot(fora) > 0.0:
		var troca := b
		b = c
		c = troca
	else:
		normal = -normal
	normal = (transformacao.basis * normal).normalized()
	for p: Vector3 in [a, b, c]:
		_st.set_normal(normal)
		_st.set_color(cor)
		_st.set_uv(uv)
		_st.add_vertex(transformacao * p)


func quadro(a: Vector3, b: Vector3, c: Vector3, d: Vector3, fora: Vector3, cor: Color, uv := Vector2.ZERO) -> void:
	triangulo(a, b, c, fora, cor, uv)
	triangulo(a, c, d, fora, cor, uv)


func caixa(centro: Vector3, tamanho: Vector3, cor: Color, uv := Vector2.ZERO) -> void:
	var m := tamanho * 0.5
	for eixo in 3:
		for lado: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[eixo] = lado
			var u := Vector3.ZERO
			u[(eixo + 1) % 3] = m[(eixo + 1) % 3]
			var v := Vector3.ZERO
			v[(eixo + 2) % 3] = m[(eixo + 2) % 3]
			var p := centro + n * m
			quadro(p - u - v, p + u - v, p + u + v, p - u + v, n, cor, uv)


## Contorno convexo no plano XY, com espessura em Z.
func prisma(contorno: PackedVector2Array, z0: float, z1: float, frente: Color, lado: Color, uv := Vector2.ZERO) -> void:
	var meio := Vector2.ZERO
	for p in contorno:
		meio += p
	meio /= contorno.size()
	for i in contorno.size():
		var a := contorno[i]
		var b := contorno[(i + 1) % contorno.size()]
		if i > 0 and i < contorno.size() - 1:
			triangulo(_v(contorno[0], z1), _v(a, z1), _v(b, z1), Vector3.BACK, frente, uv)
			triangulo(_v(contorno[0], z0), _v(a, z0), _v(b, z0), Vector3.FORWARD, lado, uv)
		var fora := (a + b) * 0.5 - meio
		quadro(_v(a, z0), _v(b, z0), _v(b, z1), _v(a, z1), Vector3(fora.x, fora.y, 0), lado, uv)


func disco(raio: float, altura: float, lados: int, cor: Color, uv := Vector2.ZERO) -> void:
	for i in lados:
		var a := TAU * i / lados
		var b := TAU * (i + 1) / lados
		triangulo(Vector3(0, altura, 0), Vector3(cos(a) * raio, altura, sin(a) * raio), Vector3(cos(b) * raio, altura, sin(b) * raio), Vector3.UP, cor, uv)


func pronta() -> ArrayMesh:
	return _st.commit()


static func _v(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)
