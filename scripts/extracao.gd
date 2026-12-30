class_name Extracao
extends Node3D
## O que sai da prensa para vender: haxixe e rosin. Guarda a tabela, o desenho
## dos produtos e a prensa se mexendo. O estoque fica no Progresso.

signal barulho(som: String)

enum Tipo { FLOR, HAXIXE, ROSIN }

## `vezes`: quanto vale em flores da mesma planta; `demora`: quanto mais que a
## flor leva para vender na vitrine.
const TIPOS: Array[Dictionary] = [
	{ "nome": "", "flores": 0, "vezes": 1.0, "demora": 1.0 },
	{ "nome": "Haxixe", "flores": 3, "vezes": 2.4, "demora": 1.5, "icone": preload("res://icones/haxixe.svg") },
	{ "nome": "Rosin", "flores": 5, "vezes": 5.0, "demora": 2.0, "icone": preload("res://icones/rosin.svg") },
]
## Na vitrine, um número só diz o tipo e a planta; o da flor é ela mesma.
const POR_TIPO := 20

const ALTA := 2.75
const BAIXA := 1.82
const CHAPA := 1.6
const PULO := 0.48
const ENTRE := 0.12
## Quando o produto pronto, depois de se mostrar, vai para a mesa.
const VOA := 2.6
## Onde o produto pronto vai parar: a mesinha de `mesa()`.
const MESA := Vector3(2.75, 1.05, 1.9)

enum Etapa { PARADA, CHEIA, SAI }

## Quem joga manda nestes três: a força da chapa, a resina e a fumaça.
var forca := 0.0
var pingando := false
var queimando := false
var _etapa := Etapa.PARADA
var _tipo := 0
var _t := 0.0
var _y := ALTA
var _bufada := 9.0
var _po := 9.0
var _unidades := 0
var _cabeca: MeshInstance3D
var _volante: MeshInstance3D
var _peneira: MeshInstance3D
var _produtos: Array[MeshInstance3D] = []
var _flores: Array[MeshInstance3D] = []
var _gotas: Array[MeshInstance3D] = []
var _nuvens: Array[MeshInstance3D] = []
var _graos: Array[MeshInstance3D] = []


static func codigo(tipo: int, flor: int) -> int:
	return tipo * POR_TIPO + flor


static func tipo_de(cod: int) -> int:
	return cod / POR_TIPO


static func flor_de(cod: int) -> int:
	return cod % POR_TIPO


static func valido(cod: int) -> bool:
	return cod >= 0 and tipo_de(cod) < TIPOS.size() and flor_de(cod) < Progresso.FLORES.size()


static func nome(cod: int) -> String:
	var planta: String = Progresso.FLORES[flor_de(cod)].nome
	return planta if tipo_de(cod) == Tipo.FLOR else "%s de %s" % [TIPOS[tipo_de(cod)].nome, planta]


## Desenha em volta de `m.transformacao`, com a base no zero.
static func desenhar(m: Malha, tipo: int, flor: int) -> void:
	var cor := Planta.FLORES[flor]
	if tipo == Tipo.HAXIXE:
		var marrom := Color("8a5529")
		m.caixa(Vector3(0, 0.17, 0), Vector3(1.2, 0.26, 0.8), marrom)
		m.caixa(Vector3(0, 0.17, 0), Vector3(1.1, 0.34, 0.7), marrom.lightened(0.14))
		m.caixa(Vector3(0, 0.17, 0), Vector3(0.34, 0.37, 0.84), cor)
		m.vara(Vector3(0, 0.35, 0), Vector3(0, 0.39, 0), 0.23, 0.23, 14, Color("fff4ec"))
		for i in 5:
			var a := PI * (0.1 + 0.2 * i)
			m.vara(Vector3(0, 0.4, 0.08), Vector3(cos(a) * 0.17, 0.4, 0.08 - sin(a) * 0.2), 0.045, 0.01, 4, Color("2f9147"))
		return
	var ouro := Color("ffb52e")
	m.vara(Vector3.ZERO, Vector3(0, 0.12, 0), 0.5, 0.56, 16, Color("e6fff8"))
	m.vara(Vector3(0, 0.12, 0), Vector3(0, 0.44, 0), 0.55, 0.55, 16, ouro)
	m.vara(Vector3(0, 0.44, 0), Vector3(0, 0.54, 0), 0.6, 0.6, 16, Color("e6fff8"))
	m.bola(Vector3(0, 0.54, 0), Vector3(0.5, 0.26, 0.5), 14, 6, ouro.lightened(0.15))
	m.bola(Vector3(0.06, 0.76, 0), Vector3(0.24, 0.16, 0.24), 10, 5, ouro.lightened(0.3))
	m.bola(Vector3(-0.2, 0.72, 0.2), Vector3(0.09, 0.05, 0.07), 8, 4, Color("fffbe0"))
	m.caixa(Vector3(0, 0.28, 0.54), Vector3(0.44, 0.22, 0.06), cor)


## A mesinha do lado da prensa, com um pouco de tudo o que já foi feito.
static func mesa(m: Malha, p: Progresso) -> void:
	m.caixa(MESA + Vector3(0, -0.07, 0), Vector3(2.7, 0.14, 1.5), Salas.MADEIRA.lightened(0.2))
	for x: float in [-1.15, 1.15]:
		for z: float in [-0.55, 0.55]:
			m.vara(MESA + Vector3(x, -1.05, z), MESA + Vector3(x, -0.1, z), 0.08, 0.1, 6, Salas.MADEIRA.darkened(0.2))
	var n := 0
	for tipo: int in [Tipo.ROSIN, Tipo.HAXIXE]:
		for flor in Progresso.FLORES.size():
			for i in mini(2, p.tem(codigo(tipo, flor))):
				if n < 6:
					m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 0.62), MESA + Vector3(-0.85 + 0.85 * (n % 3), 0, 0.35 - 0.7 * (n / 3)))
					desenhar(m, tipo, flor)
					n += 1
	m.transformacao = Transform3D.IDENTITY


func montar(material: Material) -> void:
	var m := Malha.new()
	m.caixa(Vector3.ZERO, Vector3(2.0, 0.26, 1.5), Color("d9693c"))
	m.caixa(Vector3(0, 0.22, 0), Vector3(1.4, 0.2, 1.1), Salas.CHUMBO)
	m.vara(Vector3(0, 0.3, 0), Vector3(0, 2.9, 0), 0.24, 0.24, 10, Salas.METAL.lightened(0.2))
	_cabeca = _peca(m, material, self)
	m = Malha.new()
	m.bola(Vector3.ZERO, Vector3(0.36, 0.22, 0.36), 10, 6, Salas.CHUMBO)
	m.vara(Vector3(-1.05, 0.02, 0), Vector3(1.05, 0.02, 0), 0.08, 0.08, 8, Salas.METAL)
	for x: float in [-1.05, 1.05]:
		m.bola(Vector3(x, 0.02, 0), Vector3.ONE * 0.22, 10, 6, Color("e8505b"))
	_volante = _peca(m, material, _cabeca)
	_volante.position.y = 2.95
	m = Malha.new()
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 1.0, 0, 0), Vector3(0.12, 0.34, 1.5), Color("e0a566"))
		m.caixa(Vector3(0, 0, lado * 0.72), Vector3(2.0, 0.34, 0.12), Color("e0a566"))
	for i in 9:
		m.caixa(Vector3(-0.88 + 0.22 * i, -0.1, 0), Vector3(0.03, 0.03, 1.4), Salas.METAL)
	for i in 6:
		m.caixa(Vector3(0, -0.1, -0.6 + 0.24 * i), Vector3(1.9, 0.03, 0.03), Salas.METAL)
	_peneira = _peca(m, material, self)
	for i in 3:
		_produtos.append(_peca(null, material, self))
	m = Malha.new()
	m.bola(Vector3.ZERO, Vector3.ONE * 0.06, 6, 4, Color("d9b25a"))
	for i in 18:
		_graos.append(_peca(m, material, self))
	for i in 5:
		_flores.append(_peca(null, material, self))
	m = Malha.new()
	m.bola(Vector3.ZERO, Vector3(0.1, 0.14, 0.1), 8, 5, Color("ffb52e"))
	for i in 6:
		_gotas.append(_peca(m, material, self))
	for i in 8:
		m = Malha.new()
		m.bola(Vector3.ZERO, Vector3.ONE * 0.3, 8, 5, Color("fff4ec").darkened(0.06 * (i % 3)))
		_nuvens.append(_peca(m, material, self))
	parar()


func _peca(m: Malha, material: Material, pai: Node3D) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = null if m == null else m.pronta()
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(no)
	return no


func parar() -> void:
	_etapa = Etapa.PARADA
	forca = 0.0
	pingando = false
	queimando = false
	_y = ALTA
	_bufada = 9.0
	_po = 9.0
	_cabeca.position = Vector3(0, ALTA, 0)
	_cabeca.scale = Vector3.ONE
	_volante.rotation.y = 0.0
	for no: Node3D in _flores + _gotas + _nuvens + _graos + _produtos + [_peneira]:
		no.hide()


## As flores pulam para a chapa.
func encher(tipo: int, flor: int) -> void:
	parar()
	_tipo = tipo
	_t = 0.0
	_etapa = Etapa.CHEIA
	var m := Malha.new()
	Planta.florada(m, flor, Vector3(0, 0.12, 0), 1.0)
	var malha := m.pronta()
	for no in _flores:
		no.mesh = malha
	m = Malha.new()
	desenhar(m, tipo, flor)
	malha = m.pronta()
	for no in _produtos:
		no.mesh = malha


func cheia() -> bool:
	return _etapa == Etapa.CHEIA and _t > ENTRE * TIPOS[_tipo].flores + PULO + 0.2


func peneira(sim: bool) -> void:
	_peneira.visible = sim


func sacudir(x: float) -> void:
	_peneira.position.x = x


func cair_po() -> void:
	_po = 0.0


func bufar() -> void:
	_bufada = 0.0


## A chapa sobe e saltam as unidades, uma por estrela.
func soltar_produto(unidades: int) -> void:
	_etapa = Etapa.SAI
	_t = 0.0
	_unidades = unidades
	forca = 0.0
	bufar()


func avancar(dt: float) -> void:
	if _etapa == Etapa.PARADA:
		return
	var antes := _t
	_t += dt
	_bufada += dt
	_po += dt
	for i in _flores.size():
		_pular_para_dentro(i, TIPOS[_tipo].flores)
		if _etapa == Etapa.CHEIA and i < TIPOS[_tipo].flores and antes < ENTRE * i + PULO and _t >= ENTRE * i + PULO:
			barulho.emit("brotar")
	_mover_a_cabeca(dt)
	_soltar()
	for i in _produtos.size():
		_mostrar_o_produto(i)


## Uma atrás da outra, da mão do Bud até a chapa, girando no ar.
func _pular_para_dentro(i: int, quantas: int) -> void:
	var no := _flores[i]
	var k := clampf((_t - ENTRE * i) / PULO, 0.0, 1.0)
	no.visible = _etapa == Etapa.CHEIA and i < quantas and k > 0.0
	if not no.visible:
		return
	var a := TAU * i / quantas
	var fim := Vector3(cos(a) * 0.55 + (_peneira.position.x if _peneira.visible else 0.0), CHAPA + (0.55 if _peneira.visible else 0.0), sin(a) * 0.35)
	no.position = Vector3(-2.3, 1.5, 1.5).lerp(fim, k) + Vector3.UP * 1.5 * sin(k * PI)
	no.rotation = Vector3(0, k * TAU + i, (1.0 - k) * 3.0)
	# Quica ao cair e amassa com a chapa.
	var achata := smoothstep(ALTA - 0.5, BAIXA, _y)
	var quica := 0.18 * sin(clampf((_t - ENTRE * i - PULO) / 0.25, 0.0, 1.0) * PI)
	no.scale = Vector3(1.0 + 0.5 * achata + quica, maxf(0.12, 1.0 - 0.88 * achata - quica), 1.0 + 0.4 * achata + quica) * 0.75


func _mover_a_cabeca(dt: float) -> void:
	var antes := _y
	_y = lerpf(_y, lerpf(ALTA, BAIXA, forca), 1.0 - exp(-14.0 * dt))
	var treme := 0.02 * sin(_t * 55.0) * smoothstep(0.75, 1.0, forca)
	_cabeca.position = Vector3(0, _y + treme, 0)
	var bate := maxf(0.0, 1.0 - _bufada / 0.25)
	_cabeca.scale = Vector3(1.0 + 0.1 * bate, 1.0 - 0.08 * bate, 1.0 + 0.1 * bate)
	_volante.rotation.y += (antes - _y) * 9.0
	_peneira.position.y = CHAPA + 0.5
	_peneira.rotation.z = -_peneira.position.x * 0.35


func _soltar() -> void:
	# Bufada branca da batida; fumaça escura quando passa do ponto.
	for i in _nuvens.size():
		var no := _nuvens[i]
		var lado := -1.0 if i % 2 else 1.0
		var k := (_bufada - 0.05 * i) / 0.8
		if queimando and (k <= 0.0 or k >= 1.0):
			k = fposmod(_t * 1.3 + i * 0.37, 1.0)
		no.visible = k > 0.0 and k < 1.0
		if no.visible:
			no.position = Vector3(lado * (1.0 + 1.1 * k), CHAPA + 0.2 + (0.5 + 0.12 * i) * k, 0.6 - 0.25 * (i % 4))
			no.scale = Vector3.ONE * sin(k * PI) * (0.7 + 0.1 * (i % 4))
	for i in _gotas.size():
		var k := fposmod(_t * 1.1 + i * 0.41, 1.0)
		var no := _gotas[i]
		no.visible = pingando
		no.position = Vector3(-0.8 + 0.32 * i, CHAPA - 0.65 * k * k, 0.8)
		no.scale = Vector3(1.0, 0.6 + 1.2 * k, 1.0) * minf(1.0, k * 5.0)
	for i in _graos.size():
		var k := (_po - 0.012 * i) / 0.4
		var no := _graos[i]
		no.visible = k > 0.0 and k < 1.0
		no.position = Vector3(_peneira.position.x + 0.75 * sin(i * 2.4), CHAPA + 0.35 - 0.32 * k * k, 0.65 * cos(i * 1.7))


## Salta para perto da câmera, gira se mostrando e vai para a mesa.
func _mostrar_o_produto(i: int) -> void:
	var no := _produtos[i]
	var t := _t - 0.2 - 0.16 * i
	no.visible = _etapa == Etapa.SAI and i < _unidades and t > 0.0
	if not no.visible:
		return
	var sai := clampf(t / 0.45, 0.0, 1.0)
	var voa := clampf((t - VOA) / 0.45, 0.0, 1.0)
	var perto := Vector3((i - (_unidades - 1) * 0.5) * 1.45, 2.1, 2.0)
	var cresce := 1.0 + 2.7 * pow(sai - 1.0, 3.0) + 1.7 * pow(sai - 1.0, 2.0)
	var onde := Vector3(0, CHAPA, 0.3).lerp(perto, sai) + Vector3.UP * (0.9 * sin(sai * PI) + 0.08 * sin(t * 6.0) * sai)
	no.position = onde.lerp(MESA + Vector3(-0.85 + 0.85 * i, 0, 0.35), voa) + Vector3.UP * 0.9 * sin(voa * PI)
	# Inclinado para a câmera por fora do giro, para mostrar sempre o lado de cima.
	var giro := Basis(Vector3.RIGHT, 0.75 * (1.0 - voa)) * Basis(Vector3.UP, 0.5 * sin(t * 2.2) * (1.0 - voa) + TAU * smoothstep(0.0, 0.7, t))
	no.basis = giro.scaled(Vector3.ONE * lerpf(0.2 + 0.75 * cresce, 0.62, voa))
