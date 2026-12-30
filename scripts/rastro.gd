class_name Rastro
extends Node3D
## Marcas que uma arma deixa no chão: broto, brasa, farelo. Cuida do desenho e
## da duração; o que a marca faz com a horda fica na arma.

class Marca:
	var no := MeshInstance3D.new()
	var lugar := Vector2.ZERO
	var tamanho := 1.0
	var resta := 0.0
	var idade := 0.0
	var toque := 0.0


## Quanto a altura treme, para fogo.
var tremor := 0.0
var _marcas: Array[Marca] = []


func preparar(quantas: int, malha: Mesh) -> void:
	var material := Malha.material()
	for i in quantas:
		var m := Marca.new()
		m.no.mesh = malha
		m.no.material_override = material
		m.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.no.visible = false
		add_child(m.no)
		_marcas.append(m)


## Com todas em uso, a que está mais perto de sumir muda de lugar.
func deixar(onde: Vector2, segundos: float, tamanho := 1.0) -> Marca:
	var m := _marcas[0]
	for outra in _marcas:
		if outra.resta < m.resta:
			m = outra
	m.lugar = onde
	m.tamanho = tamanho
	m.resta = segundos
	m.idade = 0.0
	m.toque = 0.0
	m.no.position = Vector3(onde.x, 0.03, onde.y)
	m.no.rotation.y = randf() * TAU
	m.no.scale = Vector3.ONE * 0.01
	m.no.visible = true
	return m


func vivas() -> Array[Marca]:
	return _marcas.filter(func(m: Marca) -> bool: return m.resta > 0.0)


## Brota com um pulinho e murcha no fim.
func envelhecer(dt: float) -> void:
	for m in _marcas:
		if m.resta <= 0.0:
			continue
		m.resta -= dt
		m.idade += dt
		m.toque -= dt
		m.no.visible = m.resta > 0.0
		var brota := 1.0 - exp(-12.0 * m.idade) * cos(m.idade * 16.0)
		var largo := maxf(0.01, brota * minf(1.0, m.resta / 0.4)) * m.tamanho
		m.no.scale = Vector3(largo, largo * (1.0 + tremor * sin(m.idade * 27.0 + m.lugar.x * 5.0)), largo)


func apagar() -> void:
	for m in _marcas:
		m.resta = 0.0
		m.no.visible = false
