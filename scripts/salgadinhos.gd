class_name Salgadinhos
extends RefCounted

const SOMBRA := Color(0.2, 0.15, 0.32)
const BOCA := Color(0.35, 0.06, 0.12)
const PULO := Vector2(0, 1)
const MANDIBULA := Vector2(1, 1)


static func malhas() -> Array[ArrayMesh]:
	return [_nacho(), _batata(), _palito()]


## Só o chefe usa.
static func coroa() -> ArrayMesh:
	var m := Malha.new()
	for i in 6:
		var a := Vector3(cos(TAU * i / 6), 0, sin(TAU * i / 6))
		var b := Vector3(cos(TAU * (i + 1) / 6), 0, sin(TAU * (i + 1) / 6))
		var alto := Vector3.UP * 0.26
		var bico := (a + b) * 0.56 + Vector3.UP * 0.62
		for lado: float in [1.0, -1.0]:
			m.quadro(a * 0.5, b * 0.5, b * 0.5 + alto, a * 0.5 + alto, (a + b) * lado, Color("ffb81f"))
			m.triangulo(a * 0.5 + alto, b * 0.5 + alto, bico, (a + b) * lado, Color("ffe27a"))
		m.caixa(bico, Vector3.ONE * 0.13, Color("e8505b"))
	return m.pronta()


static func _nacho() -> ArrayMesh:
	var m := _base()
	m.prisma(PackedVector2Array([Vector2(-0.42, 0), Vector2(0.42, 0), Vector2(0.06, 0.88), Vector2(-0.06, 0.88)]), -0.08, 0.08, Color("ffb02e"), Color("d97a12"), PULO)
	_cara(m, 0.09, 0.44, 0.19, 0.42)
	return m.pronta()


static func _batata() -> ArrayMesh:
	var m := _base()
	var contorno := PackedVector2Array()
	for i in 8:
		var a := TAU * (i + 0.5) / 8
		contorno.append(Vector2(cos(a) * 0.42, 0.42 + sin(a) * 0.4))
	m.prisma(contorno, -0.06, 0.06, Color("ffe27a"), Color("d9a93a"), PULO)
	_cara(m, 0.07, 0.56, 0.24, 0.46)
	return m.pronta()


static func _palito() -> ArrayMesh:
	var m := _base()
	m.prisma(PackedVector2Array([Vector2(-0.24, 0.05), Vector2(-0.12, 0), Vector2(0.18, 0), Vector2(0.27, 0.12), Vector2(0.22, 0.85), Vector2(0.08, 0.98), Vector2(-0.12, 0.95), Vector2(-0.26, 0.8)]), -0.17, 0.17, Color("ff6b2c"), Color("c9400f"), PULO)
	_cara(m, 0.18, 0.62, 0.26, 0.36)
	return m.pronta()


static func _base() -> Malha:
	var m := Malha.new()
	m.disco(0.4, 0.02, 6, SOMBRA)
	# Inclinado para trás para a cara aparecer na câmera de cima.
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0, 0.06, 0.12))
	return m


static func _cara(m: Malha, z: float, olhos_y: float, boca_y: float, largura: float) -> void:
	var meia := largura * 0.5
	for lado: float in [-1.0, 1.0]:
		var x := lado * meia * 0.5
		_retangulo(m, Vector2(x, olhos_y), Vector2(0.14, 0.13), z, Color.WHITE)
		_retangulo(m, Vector2(x - lado * 0.02, olhos_y - 0.02), Vector2(0.06, 0.07), z + 0.01, Color(0.08, 0.04, 0.1))
		var dentro := Vector2(x - lado * 0.08, olhos_y + 0.03)
		var fora := Vector2(x + lado * 0.09, olhos_y + 0.12)
		m.quadro(_p(dentro, z + 0.02), _p(fora, z + 0.02), _p(fora + Vector2(0, 0.05), z + 0.02), _p(dentro + Vector2(0, 0.05), z + 0.02), Vector3.BACK, BOCA, PULO)
	_retangulo(m, Vector2(0, boca_y), Vector2(largura, 0.2), z, BOCA)
	var passo := largura / 4
	for i in 4:
		var x := -meia + passo * i
		var topo := boca_y + 0.1
		var chao := boca_y - 0.1
		m.triangulo(_p(Vector2(x, topo), z + 0.01), _p(Vector2(x + passo, topo), z + 0.01), _p(Vector2(x + passo * 0.5, topo - 0.11), z + 0.01), Vector3.BACK, Color.WHITE, PULO)
		m.triangulo(_p(Vector2(x, chao), z + 0.02), _p(Vector2(x + passo, chao), z + 0.02), _p(Vector2(x + passo * 0.5, chao + 0.1), z + 0.02), Vector3.BACK, Color(0.95, 0.93, 0.85), MANDIBULA)


static func _retangulo(m: Malha, centro: Vector2, tamanho: Vector2, z: float, cor: Color) -> void:
	var t := tamanho * 0.5
	m.quadro(_p(centro - t, z), _p(centro + Vector2(t.x, -t.y), z), _p(centro + t, z), _p(centro + Vector2(-t.x, t.y), z), Vector3.BACK, cor, PULO)


static func _p(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)
