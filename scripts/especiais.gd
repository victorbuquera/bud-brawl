class_name Especiais
extends Node3D
## O que distingue os inimigos que vale derrubar primeiro. O Cozinheiro frita
## mais inimigos sem parar; o Escudeiro protege quem está perto dele.

const COZINHEIRO := 1
const ESCUDEIRO := 2
const PRIMEIRO := 40.0
const INTERVALO := 32.0
const MAXIMO := 3
const FATOR_VIDA := 9.0
## Igual ao RAIO_ESCUDO do C++.
const RAIO_ESCUDO := 4.0

var jogo: Principal
var _proximo := PRIMEIRO
var _vindos := 0
var _idade := 0.0
var _enfeites := {}
var _aneis: Array[MeshInstance3D] = []


func _ready() -> void:
	var material := Malha.material()
	for par: Array in [[COZINHEIRO, _chapeu()], [ESCUDEIRO, _panela()]]:
		_enfeites[par[0]] = []
		for i in MAXIMO:
			_enfeites[par[0]].append(_peca(par[1], material))
	var anel := Malha.new()
	for i in 24:
		var a := Vector3(cos(TAU * i / 24), 0, sin(TAU * i / 24))
		var b := Vector3(cos(TAU * (i + 1) / 24), 0, sin(TAU * (i + 1) / 24))
		anel.quadro(a * RAIO_ESCUDO, b * RAIO_ESCUDO, b * (RAIO_ESCUDO - 0.12), a * (RAIO_ESCUDO - 0.12), Vector3.UP, Color("5fe3ff"))
	var malha := anel.pronta()
	for i in MAXIMO:
		_aneis.append(_peca(malha, material))


func _peca(malha: Mesh, material: Material) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.visible = false
	add_child(no)
	return no


func limpar() -> void:
	_proximo = PRIMEIRO
	_vindos = 0
	mostrar(0.0)


func avancar(dt: float) -> void:
	_proximo -= dt
	if _proximo > 0.0:
		return
	_proximo = INTERVALO
	if jogo.horda.especiais().size() < MAXIMO:
		chamar(COZINHEIRO if _vindos % 2 == 0 else ESCUDEIRO)


func chamar(papel: int) -> void:
	_vindos += 1
	jogo.horda.soltar_especial(jogo.ponto_livre(9.0, 11.0), papel, FATOR_VIDA * Principal.vida_do_inimigo(jogo.nivel))
	jogo.sons.tocar("chefe", 1.5)
	if papel == COZINHEIRO:
		jogo.avisar("Cozinheiro na área!\nDerrube antes que frite mais.", 3.0, preload("res://icones/cozinheiro.svg"), Tela.PERIGO)
	else:
		jogo.avisar("Escudeiro na área!\nEle protege quem está perto.", 3.0, preload("res://icones/escudeiro.svg"), Tela.PERIGO)


func mostrar(dt: float) -> void:
	_idade += dt
	for onde in jogo.horda.tirar_frituras():
		jogo.sons.tocar("fritar")
		jogo.efeitos.onda(onde, 2.2, Color(1.0, 0.6, 0.15, 0.7))
		jogo.fagulhas.estourar(Vector3(onde.x, 1.2, onde.y), 14, Fagulhas.MIGALHAS, 4.5, 0.18, 0.7)
	for onde in jogo.horda.tirar_quedas_especiais():
		jogo.sons.tocar("explosao", 1.2)
		jogo.fagulhas.estourar(Vector3(onde.x, 1.2, onde.y), 24, Fagulhas.FESTA, 6.0, 0.2, 0.8)
	var usados := { COZINHEIRO: 0, ESCUDEIRO: 0 }
	for e in jogo.horda.especiais():
		var papel := int(e.z)
		if usados[papel] >= MAXIMO:
			continue
		var onde := Vector3(e.x, 0, e.y)
		var no: MeshInstance3D = _enfeites[papel][usados[papel]]
		no.visible = true
		# O salgadinho é inclinado para trás, então o topo fica atrás do pé.
		var para := onde.direction_to(jogo.jogador.position)
		no.position = onde - para * 0.75 + Vector3.UP * (1.8 + absf(sin(_idade * 9.0)) * 0.15)
		no.rotation = Vector3(-0.35, atan2(para.x, para.z), sin(_idade * 5.0) * 0.08)
		if papel == ESCUDEIRO:
			_aneis[usados[papel]].visible = true
			_aneis[usados[papel]].position = onde + Vector3.UP * (0.07 + 0.03 * sin(_idade * 4.0))
		usados[papel] += 1
	for papel: int in _enfeites:
		for i in range(usados[papel], MAXIMO):
			_enfeites[papel][i].visible = false
	for i in range(usados[ESCUDEIRO], MAXIMO):
		_aneis[i].visible = false


static func _chapeu() -> ArrayMesh:
	var m := Malha.new()
	var pano := Color("fffaf0")
	m.vara(Vector3.ZERO, Vector3(0, 0.34, 0), 0.34, 0.36, 10, Color("e3dccd"))
	for i in 5:
		var a := TAU * i / 5.0
		m.bola(Vector3(cos(a) * 0.24, 0.48, sin(a) * 0.24), Vector3(0.28, 0.24, 0.28), 6, 4, pano)
	m.bola(Vector3(0, 0.62, 0), Vector3(0.32, 0.24, 0.32), 7, 4, pano)
	return m.pronta()


## Panela de cabeça para baixo servindo de elmo.
static func _panela() -> ArrayMesh:
	var m := Malha.new()
	var metal := Color("8fb3cc")
	m.vara(Vector3.ZERO, Vector3(0, 0.06, 0), 0.5, 0.5, 12, Color("dcebf5"))
	m.vara(Vector3(0, 0.05, 0), Vector3(0, 0.42, 0), 0.44, 0.4, 12, metal)
	m.vara(Vector3(0, 0.42, 0), Vector3(0, 0.48, 0), 0.4, 0.3, 12, metal.lightened(0.25))
	m.vara(Vector3(0.4, 0.2, 0), Vector3(1.0, 0.26, 0), 0.07, 0.09, 6, Color("3a3148"))
	return m.pronta()
