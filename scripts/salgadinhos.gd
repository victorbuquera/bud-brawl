class_name Salgadinhos
extends RefCounted
## Os inimigos: bichinhos com cara, braços e pernas. Os três primeiros são a
## larica; os outros têm desenho próprio, na ordem dos papéis do C++. O shader
## anima tudo pela UV: y = 1 pula junto; x diz que parte do corpo é.

const SOMBRA := Color(0.2, 0.15, 0.32)
const BOCA := Color(0.36, 0.06, 0.14)
const TRACO := Color(0.16, 0.08, 0.16)
const DENTE := Color(1.0, 0.97, 0.88)
const CORPO := Vector2(0, 1)
const MANDIBULA := Vector2(1, 1)
const PERNAS: Array[Vector2] = [Vector2(-1, 1), Vector2(-2, 1)]
const BRACOS: Array[Vector2] = [Vector2(-3, 1), Vector2(-4, 1)]


static func malhas() -> Array[ArrayMesh]:
	return [_nacho(), _batata(), _palito(), _boleto(), _boca_seca(), _preguica(), _paranoia()]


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


## Bravo, com queijo derretido escorrendo e uma rodela de pimenta.
static func _nacho() -> ArrayMesh:
	var m := _base(Color("e08a1a"), Color("e8505b"), 0.33, 0.4)
	m.almofada(PackedVector2Array([
		Vector2(-0.4, 0.24), Vector2(-0.32, 0.17), Vector2(0.32, 0.17), Vector2(0.4, 0.24), Vector2(0.39, 0.33),
		Vector2(0.09, 0.98), Vector2(0, 1.03), Vector2(-0.09, 0.98), Vector2(-0.39, 0.33),
	]), 0.12, 0.16, Color("ffb52e"), Color("dc7f14"), CORPO)
	var queijo := Color("fff07a")
	m.almofada(PackedVector2Array([Vector2(-0.23, 0.76), Vector2(0.23, 0.76), Vector2(0.1, 1.02), Vector2(0, 1.07), Vector2(-0.1, 1.02)]), 0.155, 0.12, queijo, Color("f2cf3a"), CORPO)
	for gota: Vector3 in [Vector3(-0.17, 0.75, 0.13), Vector3(0.02, 0.76, 0.09), Vector3(0.17, 0.75, 0.17)]:
		m.ficha(Vector3(gota.x, gota.y, 0.124), Vector2(0.055, gota.z * 0.75), 6, queijo, CORPO)
	m.ficha(Vector3(0.03, 0.91, 0.165), Vector2(0.07, 0.07), 7, Color("3f9e3b"), CORPO)
	m.ficha(Vector3(0.03, 0.91, 0.17), Vector2(0.035, 0.035), 5, Color("c9f08a"), CORPO)
	_tempero(m, [Vector2(-0.2, 0.4), Vector2(0.1, 0.62), Vector2(0.24, 0.36), Vector2(-0.05, 0.3)], -0.125, Color("b85f0c"))
	_olhos(m, 0.125, 0.59, 0.115, Vector2(0.1, 0.105), 0.14)
	_boca(m, 0.125, 0.345, 0.36, 0.17, 4)
	return m.pronta()


## Batatinha de cebola e salsa, ondulada e boba: um olho maior que o outro e a língua de fora.
static func _batata() -> ArrayMesh:
	var m := _base(Color("8fbf3f"), Color("4aa3e0"), 0.38, 0.42)
	var contorno := PackedVector2Array()
	for i in 10:
		var a := TAU * (i + 0.5) / 10
		contorno.append(Vector2(cos(a) * 0.45, 0.6 + sin(a) * 0.42))
	m.almofada(contorno, 0.1, 0.18, Color("cdf07a"), Color("86b83a"), CORPO)
	for i in 3:
		var x := -0.24 + 0.24 * i
		var meia := 0.34 - 0.1 * absf(i - 1.0)
		m.quadro(Vector3(x - 0.035, 0.6 - meia, -0.106), Vector3(x + 0.035, 0.6 - meia, -0.106), Vector3(x + 0.035, 0.6 + meia, -0.106), Vector3(x - 0.035, 0.6 + meia, -0.106), Vector3.FORWARD, Color("6f9c2e"), CORPO)
	for lado: float in [-1.0, 1.0]:
		m.ficha(Vector3(lado * 0.3, 0.5, 0.106), Vector2(0.07, 0.045), 6, Color("ffb3a0"), CORPO)
	m.ficha(Vector3(0.12, 0.93, 0.106), Vector2(0.05, 0.025), 5, Color("2f7d3a"), CORPO)
	m.ficha(Vector3(-0.2, 0.9, 0.106), Vector2(0.03, 0.045), 5, Color("2f7d3a"), CORPO)
	_olho(m, Vector3(-0.145, 0.7, 0.106), 0.135, Vector2(0.03, -0.015))
	_olho(m, Vector3(0.15, 0.71, 0.106), 0.095, Vector2(-0.02, 0.02))
	m.ficha(Vector3(0, 0.44, 0.106), Vector2(0.19, 0.115), 9, BOCA, CORPO)
	m.quadro(Vector3(-0.09, 0.53, 0.112), Vector3(0.09, 0.53, 0.112), Vector3(0.085, 0.475, 0.112), Vector3(-0.085, 0.475, 0.112), Vector3.BACK, DENTE, CORPO)
	m.ficha(Vector3(0.05, 0.36, 0.116), Vector2(0.075, 0.1), 7, Color("ff7d8f"), MANDIBULA)
	return m.pronta()


## Palito apimentado, gorducho e cheio de bolinhas, metido a ninja.
static func _palito() -> ArrayMesh:
	var m := _base(Color("a8142a"), Color("5b4488"), 0.24, 0.42)
	var cor := Color("e8283c")
	m.vara(Vector3(0.03, 0.15, 0), Vector3(-0.02, 0.36, 0), 0.17, 0.25, 7, Color("bf1a30"), CORPO)
	m.vara(Vector3(-0.02, 0.36, 0), Vector3(-0.02, 0.78, 0), 0.25, 0.245, 7, cor, CORPO)
	m.vara(Vector3(-0.02, 0.78, 0), Vector3(0.05, 1.06, 0), 0.245, 0.13, 7, cor.lightened(0.12), CORPO)
	for b: Vector3 in [Vector3(-0.25, 0.42, -0.06), Vector3(0.23, 0.5, -0.05), Vector3(0.02, 0.5, -0.24), Vector3(-0.1, 0.95, -0.12), Vector3(0.15, 0.96, 0.05)]:
		m.bola(b, Vector3.ONE * 0.075, 5, 2, cor.lightened(0.2), CORPO)
	var faixa := Color("2c2348")
	m.vara(Vector3(-0.02, 0.8, 0), Vector3(-0.01, 0.89, 0), 0.27, 0.25, 7, faixa, CORPO)
	for lado: float in [-1.0, 1.0]:
		var no := Vector3(0.05, 0.84, -0.25)
		m.triangulo(no, no + Vector3(lado * 0.1 + 0.08, 0.08, -0.2), no + Vector3(lado * 0.1 + 0.08, -0.08, -0.22), Vector3.UP, faixa, BRACOS[0])
	_olhos(m, 0.25, 0.68, 0.105, Vector2(0.095, 0.1), 0.17)
	_boca(m, 0.25, 0.43, 0.27, 0.13, 3)
	return m.pronta()


## Conta com cara de poucos amigos, faixa azul em cima e código de barras.
static func _boleto() -> ArrayMesh:
	var m := _base(Color("e6d8bb"), Color("3a3148"), 0.36, 0.44)
	m.almofada(PackedVector2Array([Vector2(-0.38, 0.16), Vector2(0.38, 0.16), Vector2(0.4, 1.12), Vector2(-0.4, 1.12)]), 0.06, 0.06, Color("fffaf0"), Color("d8cbb0"), CORPO)
	for i in 5:
		var x := -0.32 + 0.16 * i
		m.triangulo(Vector3(x - 0.08, 0.18, 0.03), Vector3(x + 0.08, 0.18, 0.03), Vector3(x, 0.08, 0.03), Vector3.BACK, Color("e6dcc6"), CORPO)
	var frente := 0.066
	for faixa: Array in [[0.0, 1.03, 0.36, 0.055, Color("3d8fd8")], [-0.2, 1.03, 0.1, 0.03, Color.WHITE]]:
		m.quadro(Vector3(faixa[0] - faixa[2], faixa[1] - faixa[3], frente), Vector3(faixa[0] + faixa[2], faixa[1] - faixa[3], frente), Vector3(faixa[0] + faixa[2], faixa[1] + faixa[3], frente), Vector3(faixa[0] - faixa[2], faixa[1] + faixa[3], frente), Vector3.BACK, faixa[4], CORPO)
		frente += 0.006
	var barra := -0.3
	for larga: float in [0.03, 0.05, 0.02, 0.06, 0.03, 0.02, 0.05, 0.03]:
		m.quadro(Vector3(barra, 0.2, 0.068), Vector3(barra + larga, 0.2, 0.068), Vector3(barra + larga, 0.31, 0.068), Vector3(barra, 0.31, 0.068), Vector3.BACK, TRACO, CORPO)
		barra += larga + 0.042
	# Carimbo vermelho de cobrança.
	m.ficha(Vector3(0.27, 0.42, 0.07), Vector2(0.12, 0.12), 9, Color("e8303f"), CORPO)
	m.ficha(Vector3(0.27, 0.42, 0.076), Vector2(0.075, 0.075), 9, Color("fffaf0"), CORPO)
	m.caixa(Vector3(0.27, 0.42, 0.08), Vector3(0.03, 0.1, 0.01), Color("e8303f"), CORPO)
	_olhos(m, 0.07, 0.78, 0.15, Vector2(0.12, 0.12), 0.12)
	_boca(m, 0.07, 0.5, 0.34, 0.15, 4)
	return m.pronta()


## Uma bocona rachada de sede, com a língua de fora arrastando.
static func _boca_seca() -> ArrayMesh:
	var m := _base(Color("b87a48"), Color("8a5230"), 0.5, 0.42)
	var contorno := PackedVector2Array()
	for i in 12:
		var a := TAU * (i + 0.5) / 12
		contorno.append(Vector2(cos(a) * 0.6, 0.62 + sin(a) * 0.4))
	m.almofada(contorno, 0.13, 0.2, Color("dda56c"), Color("a86c3c"), CORPO)
	var labio := Color("ff5f9e")
	m.ficha(Vector3(0, 0.52, 0.136), Vector2(0.5, 0.27), 12, labio, CORPO)
	m.ficha(Vector3(0, 0.52, 0.142), Vector2(0.41, 0.19), 12, BOCA, CORPO)
	for i in 4:
		var x := -0.24 + 0.16 * i
		m.quadro(Vector3(x - 0.06, 0.685, 0.148), Vector3(x + 0.06, 0.685, 0.148), Vector3(x + 0.05, 0.6, 0.148), Vector3(x - 0.05, 0.6, 0.148), Vector3.BACK, DENTE, CORPO)
	m.almofada(PackedVector2Array([Vector2(-0.16, 0.5), Vector2(-0.17, 0.14), Vector2(-0.08, 0.04), Vector2(0.08, 0.04), Vector2(0.17, 0.14), Vector2(0.16, 0.5)]), 0.2, 0.2, Color("eab0a8"), Color("c98880"), MANDIBULA)
	# Rachaduras no beiço, na testa e na língua.
	for r: Array in [[Vector2(-0.36, 0.7), Vector2(-0.3, 0.62), 0.15], [Vector2(0.38, 0.4), Vector2(0.3, 0.46), 0.15], [Vector2(0.02, 1.0), Vector2(-0.05, 0.86), 0.14], [Vector2(-0.05, 0.86), Vector2(0.03, 0.8), 0.14], [Vector2(0.0, 0.42), Vector2(0.02, 0.14), 0.207]]:
		var de: Vector2 = r[0]
		var ate: Vector2 = r[1]
		var lado := (ate - de).orthogonal().normalized() * 0.016
		m.quadro(_p(de - lado, r[2]), _p(de + lado, r[2]), _p(ate + lado, r[2]), _p(ate - lado, r[2]), Vector3.BACK, Color("6b3a24"), CORPO)
	_olhos(m, 0.13, 0.88, 0.17, Vector2(0.1, 0.1), -0.07)
	return m.pronta()


## Um sofá largo e fofo, de touca de dormir, com os olhos caindo de sono.
static func _preguica() -> ArrayMesh:
	var m := _base(Color("4b3f8f"), Color("ff9ec4"), 0.66, 0.34)
	var pano := Color("8f7fe0")
	var escuro := Color("6353b5")
	m.almofada(PackedVector2Array([
		Vector2(-0.6, 0.2), Vector2(0.6, 0.2), Vector2(0.64, 0.92), Vector2(0.5, 1.06), Vector2(0.08, 1.02),
		Vector2(-0.08, 1.02), Vector2(-0.5, 1.06), Vector2(-0.64, 0.92),
	]), 0.12, 0.14, pano, escuro, CORPO)
	m.caixa(Vector3(0, 0.27, 0.2), Vector3(1.0, 0.2, 0.36), Color("b3a6f5"), CORPO)
	m.caixa(Vector3(0, 0.27, 0.383), Vector3(0.03, 0.18, 0.01), escuro, CORPO)
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(lado * 0.62, 0.44, -0.08), Vector3(lado * 0.62, 0.44, 0.42), 0.15, 0.15, 9, escuro.lightened(0.12), CORPO)
		m.caixa(Vector3(lado * 0.62, 0.27, 0.17), Vector3(0.24, 0.3, 0.48), escuro, CORPO)
		m.ficha(Vector3(lado * 0.62, 0.44, 0.425), Vector2(0.11, 0.11), 9, Color("cfc6ff"), CORPO)
		# A pálpebra cobre metade do olho.
		_olho(m, Vector3(lado * 0.23, 0.76, 0.13), 0.15, Vector2(0, -0.06))
		_chapa(m, PackedVector2Array([Vector2(lado * 0.23 - 0.19, 0.75), Vector2(lado * 0.23 + 0.19, 0.75), Vector2(lado * 0.23 + 0.15, 0.91), Vector2(lado * 0.23, 0.95), Vector2(lado * 0.23 - 0.15, 0.91)]), 0.17, escuro)
	# Bocejo.
	m.ficha(Vector3(0, 0.52, 0.13), Vector2(0.12, 0.11), 9, BOCA, CORPO)
	m.ficha(Vector3(0, 0.46, 0.136), Vector2(0.07, 0.045), 7, Color("ff7d8f"), CORPO)
	var touca := Color("ff7fb0")
	m.vara(Vector3(-0.3, 1.0, 0), Vector3(-0.28, 1.08, 0), 0.24, 0.24, 9, Color("fff4ec"), CORPO)
	m.vara(Vector3(-0.28, 1.08, 0), Vector3(-0.4, 1.36, 0), 0.21, 0.12, 9, touca, CORPO)
	m.vara(Vector3(-0.4, 1.36, 0), Vector3(-0.68, 1.3, 0.04), 0.12, 0.04, 7, touca.darkened(0.1), CORPO)
	m.bola(Vector3(-0.73, 1.25, 0.05), Vector3.ONE * 0.09, 6, 4, Color("fff4ec"), CORPO)
	return m.pronta()


## Um olhão arregalado boiando, sem pernas, cercado de olhinhos que espiam.
static func _paranoia() -> ArrayMesh:
	var m := Malha.new()
	m.disco(0.36, 0.02, 8, SOMBRA)
	m.altura_sombra = 0.7
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.42), Vector3(0, 0.3, 0.1))
	var meio := Vector3(0, 0.72, 0)
	var roxo := Color("3b1d5e")
	m.bola(meio, Vector3(0.52, 0.52, 0.42), 11, 7, Color("fff1f4"), CORPO)
	# Pálpebras abertas demais, em cima e embaixo.
	m.bola(meio + Vector3(0, 0.14, -0.1), Vector3(0.57, 0.5, 0.42), 11, 6, roxo, CORPO)
	m.bola(meio + Vector3(0, -0.3, -0.08), Vector3(0.46, 0.27, 0.4), 11, 5, roxo.lightened(0.08), CORPO)
	m.ficha(meio + Vector3(0, -0.02, 0.425), Vector2(0.25, 0.25), 12, Color("c81e4a"), CORPO)
	m.ficha(meio + Vector3(0, -0.02, 0.432), Vector2(0.2, 0.2), 12, Color("ff3d6e"), CORPO)
	m.ficha(meio + Vector3(0, -0.02, 0.439), Vector2(0.075, 0.15), 8, TRACO, CORPO)
	m.ficha(meio + Vector3(0.08, 0.07, 0.446), Vector2(0.045, 0.045), 6, Color.WHITE, CORPO)
	# Hastes com olhinhos: balançam como braços.
	var k := 0
	for a: float in [-1.25, -0.72, -0.24, 0.24, 0.72, 1.25]:
		var rumo := Vector3(sin(a), cos(a), -0.1)
		var ponta := meio + rumo * (0.86 + 0.08 * (k % 2))
		m.vara(meio + rumo * 0.45, ponta, 0.055, 0.035, 5, Color("6b3aa0"), BRACOS[k % 2])
		m.bola(ponta, Vector3.ONE * 0.12, 7, 4, Color("6b3aa0"), BRACOS[k % 2])
		m.ficha(ponta + Vector3(0, 0, 0.122), Vector2.ONE * 0.09, 7, Color("fff2a8"), BRACOS[k % 2])
		m.ficha(ponta + Vector3(0.02 * signf(-a), -0.02, 0.128), Vector2.ONE * 0.042, 5, TRACO, BRACOS[k % 2])
		k += 1
	for i in 3:
		var x := -0.2 + 0.2 * i
		m.vara(Vector3(x, 0.3, 0), Vector3(x * 1.3, 0.02 + 0.06 * (i % 2), -0.05), 0.08, 0.02, 5, roxo.lightened(0.15), PERNAS[i % 2])
	return m.pronta()


## O olhar que a Paranoia dispara, virado para +Z.
static func olhar() -> ArrayMesh:
	var m := Malha.new()
	m.bola(Vector3.ZERO, Vector3.ONE * 0.24, 8, 5, Color("ff3d6e"))
	m.vara(Vector3(0, 0, -0.1), Vector3(0, 0, -0.85), 0.19, 0.01, 7, Color("ff9ab8"))
	# De cima é que se vê: a pupila fica no topo.
	m.disco(0.15, 0.245, 8, Color("fff1f4"))
	m.disco(0.07, 0.255, 6, TRACO)
	return m.pronta()


## Sombra, pernas com tênis e braços erguidos. Depois disso o desenho fica
## inclinado para trás, para a cara aparecer na câmera de cima.
static func _base(pele: Color, tenis: Color, largura: float, ombro: float) -> Malha:
	var m := Malha.new()
	m.disco(0.36, 0.02, 8, SOMBRA)
	m.altura_sombra = 0.7
	for k in 2:
		var lado := -1.0 if k == 0 else 1.0
		m.caixa(Vector3(lado * 0.14, 0.13, 0.02), Vector3(0.09, 0.2, 0.09), pele.darkened(0.15), PERNAS[k])
		m.caixa(Vector3(lado * 0.14, 0.055, 0.07), Vector3(0.15, 0.09, 0.25), tenis, PERNAS[k])
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.42), Vector3(0, 0.06, 0.1))
	for k in 2:
		var lado := -1.0 if k == 0 else 1.0
		var mao := Vector3(lado * (largura + 0.13), ombro + 0.2, 0.26)
		m.vara(Vector3(lado * (largura - 0.04), ombro, 0.02), mao, 0.045, 0.04, 4, pele, BRACOS[k])
		m.bola(mao, Vector3.ONE * 0.085, 5, 3, Color("fff4ec"), BRACOS[k])
	return m


static func _tempero(m: Malha, pontos: Array, z: float, cor: Color) -> void:
	for p: Vector2 in pontos:
		m.quadro(Vector3(p.x - 0.03, p.y - 0.03, z), Vector3(p.x + 0.03, p.y - 0.02, z), Vector3(p.x + 0.03, p.y + 0.03, z), Vector3(p.x - 0.03, p.y + 0.02, z), Vector3.FORWARD, cor, CORPO)


## Par de olhos grandes com sobrancelha de bravo.
static func _olhos(m: Malha, z: float, y: float, x: float, raio: Vector2, bravura: float) -> void:
	for lado: float in [-1.0, 1.0]:
		_olho(m, Vector3(lado * x, y, z), raio.y, Vector2(-lado * 0.02, -0.02))
		var dentro := Vector2(lado * 0.015, y + raio.y * 0.55)
		var fora := Vector2(lado * (x + raio.x + 0.02), y + raio.y * 0.55 + bravura)
		var alto := Vector2(0, 0.065)
		m.quadro(_p(dentro, z + 0.05), _p(fora, z + 0.05), _p(fora + alto, z + 0.05), _p(dentro + alto, z + 0.05), Vector3.BACK, TRACO, CORPO)


static func _olho(m: Malha, centro: Vector3, raio: float, olhar: Vector2) -> void:
	m.ficha(centro, Vector2.ONE * raio * 1.2, 8, TRACO, CORPO)
	m.ficha(centro + Vector3(0, 0, 0.008), Vector2.ONE * raio, 8, Color.WHITE, CORPO)
	m.ficha(centro + Vector3(olhar.x, olhar.y, 0.016), Vector2.ONE * raio * 0.55, 6, TRACO, CORPO)
	m.ficha(centro + Vector3(olhar.x + raio * 0.2, olhar.y + raio * 0.22, 0.022), Vector2.ONE * raio * 0.2, 4, Color.WHITE, CORPO)


## Boca larga com dentes pontudos em cima e a mandíbula mastigando embaixo.
static func _boca(m: Malha, z: float, y: float, largura: float, altura: float, dentes: int) -> void:
	var meia := largura * 0.5
	_chapa(m, PackedVector2Array([Vector2(-meia, y + altura * 0.5), Vector2(-meia * 0.8, y - altura * 0.35), Vector2(-meia * 0.4, y - altura * 0.6), Vector2(meia * 0.4, y - altura * 0.6), Vector2(meia * 0.8, y - altura * 0.35), Vector2(meia, y + altura * 0.5)]), z + 0.004, BOCA)
	m.ficha(Vector3(0, y - altura * 0.32, z + 0.01), Vector2(meia * 0.5, altura * 0.22), 6, Color("ff7d8f"), MANDIBULA)
	var passo := largura / dentes
	for i in dentes:
		var x := -meia + passo * i
		m.triangulo(_p(Vector2(x, y + altura * 0.5), z + 0.014), _p(Vector2(x + passo, y + altura * 0.5), z + 0.014), _p(Vector2(x + passo * 0.5, y + altura * 0.02), z + 0.014), Vector3.BACK, DENTE, CORPO)


static func _chapa(m: Malha, contorno: PackedVector2Array, z: float, cor: Color) -> void:
	for i in range(1, contorno.size() - 1):
		m.triangulo(_p(contorno[0], z), _p(contorno[i], z), _p(contorno[i + 1], z), Vector3.BACK, cor, CORPO)


static func _p(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)
