class_name Malha
extends RefCounted

const SHADER := preload("res://shaders/figura.gdshader")

var transformacao := Transform3D.IDENTITY
## Escurece a cor de quem está perto do chão, até esta altura; dá volume de graça.
var altura_sombra := 0.0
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
		_st.set_color(cor if altura_sombra <= 0.0 else cor.darkened(0.38 * clampf(1.0 - p.y / altura_sombra, 0.0, 1.0)))
		_st.set_uv(uv)
		_st.add_vertex(transformacao * p)


## Copia uma malha já pronta, a partir da transformação atual.
func juntar(malha: ArrayMesh, onde: Transform3D) -> void:
	_st.append_from(malha, 0, transformacao * onde)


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


## Contorno convexo em XY com as bordas arredondadas, como um biscoito.
func almofada(contorno: PackedVector2Array, espessura: float, borda: float, cor: Color, lado: Color, uv := Vector2.ZERO) -> void:
	var meio := Vector2.ZERO
	for p in contorno:
		meio += p
	meio /= contorno.size()
	var n := contorno.size()
	for i in n:
		var a := contorno[i]
		var b := contorno[(i + 1) % n]
		var a2 := a.lerp(meio, borda)
		var b2 := b.lerp(meio, borda)
		var fora := Vector3((a + b).x * 0.5 - meio.x, (a + b).y * 0.5 - meio.y, 0)
		for z: float in [1.0, -1.0]:
			triangulo(_v(meio, z * espessura), _v(a2, z * espessura), _v(b2, z * espessura), Vector3(0, 0, z), cor if z > 0.0 else lado, uv)
			quadro(_v(a, z * espessura * 0.35), _v(b, z * espessura * 0.35), _v(b2, z * espessura), _v(a2, z * espessura), fora + Vector3(0, 0, z * 0.3), cor.lightened(0.18) if z > 0.0 else lado, uv)
		quadro(_v(a, -espessura * 0.35), _v(b, -espessura * 0.35), _v(b, espessura * 0.35), _v(a, espessura * 0.35), fora, lado, uv)


## Tubo reto entre dois pontos, mais grosso ou mais fino em cada ponta.
func vara(de: Vector3, ate: Vector3, raio_de: float, raio_ate: float, lados: int, cor: Color, uv := Vector2.ZERO) -> void:
	var eixo := (ate - de).normalized()
	var u := eixo.cross(Vector3.RIGHT if absf(eixo.x) < 0.9 else Vector3.UP).normalized()
	var v := eixo.cross(u)
	for i in lados:
		var a := u * cos(TAU * i / lados) + v * sin(TAU * i / lados)
		var b := u * cos(TAU * (i + 1) / lados) + v * sin(TAU * (i + 1) / lados)
		quadro(de + a * raio_de, de + b * raio_de, ate + b * raio_ate, ate + a * raio_ate, a + b, cor, uv)
		triangulo(de, de + a * raio_de, de + b * raio_de, -eixo, cor, uv)
		triangulo(ate, ate + a * raio_ate, ate + b * raio_ate, eixo, cor, uv)


func bola(centro: Vector3, raio: Vector3, lados: int, andares: int, cor: Color, uv := Vector2.ZERO) -> void:
	for j in andares:
		var y0 := -PI * 0.5 + PI * j / andares
		var y1 := -PI * 0.5 + PI * (j + 1) / andares
		for i in lados:
			var p: Array[Vector3] = []
			for c: Vector2 in [Vector2(i, y0), Vector2(i + 1, y0), Vector2(i + 1, y1), Vector2(i, y1)]:
				p.append(Vector3(cos(TAU * c.x / lados) * cos(c.y), sin(c.y), sin(TAU * c.x / lados) * cos(c.y)))
			var fora := p[0] + p[1] + p[2] + p[3]
			# Nos polos dois cantos coincidem e um dos triângulos some.
			if j < andares - 1:
				triangulo(centro + p[0] * raio, centro + p[2] * raio, centro + p[3] * raio, fora, cor, uv)
			if j > 0:
				triangulo(centro + p[0] * raio, centro + p[1] * raio, centro + p[2] * raio, fora, cor, uv)


## Bolinha chapada virada para a frente: olhos, sardas, temperos.
func ficha(centro: Vector3, raio: Vector2, lados: int, cor: Color, uv := Vector2.ZERO) -> void:
	for i in lados - 2:
		var p: Array[Vector3] = []
		for k: int in [0, i + 1, i + 2]:
			var a := TAU * (k + 0.5) / lados
			p.append(centro + Vector3(cos(a) * raio.x, sin(a) * raio.y, 0))
		triangulo(p[0], p[1], p[2], Vector3.BACK, cor, uv)


func disco(raio: float, altura: float, lados: int, cor: Color, uv := Vector2.ZERO) -> void:
	for i in lados:
		var a := TAU * i / lados
		var b := TAU * (i + 1) / lados
		triangulo(Vector3(0, altura, 0), Vector3(cos(a) * raio, altura, sin(a) * raio), Vector3(cos(b) * raio, altura, sin(b) * raio), Vector3.UP, cor, uv)


func pronta() -> ArrayMesh:
	return _st.commit()


static func _v(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)
