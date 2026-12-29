class_name Ventania
extends AudioStreamPlayer
## O som do vento: um sopro sem fim que rajadas sorteadas fazem subir e cair.
## Volume, tom e abafado mudam o tempo todo, então nada bate igual duas vezes.

const BUS := "Vento"
const VOLUME := -21.0
## Cada parte da rajada: força de, até; duração de, até.
const PARTES: Array[Array] = [[0.45, 1.0, 0.5, 2.0], [0.4, 1.0, 0.2, 1.3], [0.05, 0.3, 0.9, 2.8], [0.03, 0.25, 0.3, 3.2]]

var sopro := 0.0
var _de := 0.0
var _alvo := 0.0
var _feito := 0.0
var _dura := 0.0
var _parte := 3
var _pedido := 0.0
var _presenca := 0.0
var _idade := 0.0
var _subiu := false
var _tremor := FastNoiseLite.new()
var _filtro := AudioEffectLowPassFilter.new()


func _ready() -> void:
	var som: AudioStreamWAV = load("res://sons/ventania.wav").duplicate()
	som.loop_mode = AudioStreamWAV.LOOP_FORWARD
	som.loop_end = int(som.get_length() * som.mix_rate)
	stream = som
	var efeitos := Sons.canal("Efeitos")
	if AudioServer.get_bus_index(BUS) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, BUS)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, efeitos)
		AudioServer.add_bus_effect(AudioServer.bus_count - 1, _filtro)
	else:
		_filtro = AudioServer.get_bus_effect(AudioServer.get_bus_index(BUS), 0)
	_filtro.resonance = 0.6
	bus = BUS
	_tremor.frequency = 0.9


## Enquanto venta, é preciso pedir a cada quadro; parou de pedir, ele morre aos poucos.
func soprar() -> void:
	_pedido = 0.2


## Verdadeiro uma vez a cada rajada que começa.
func subiu() -> bool:
	var sim := _subiu
	_subiu = false
	return sim


func _process(dt: float) -> void:
	_pedido -= dt
	_presenca = move_toward(_presenca, 1.0 if _pedido > 0.0 else 0.0, dt / 1.2)
	if _presenca <= 0.0:
		if playing:
			stop()
		return
	if not playing:
		_parte = 3
		_dura = 0.0
		sopro = 0.0
		play(randf() * stream.get_length())
	_idade += dt
	_feito += dt
	if _feito >= _dura:
		_proxima()
	sopro = lerpf(_de, _alvo, smoothstep(0.0, 1.0, _feito / _dura))
	var forca := clampf(sopro + 0.16 * _tremor.get_noise_1d(_idade), 0.02, 1.0)
	volume_db = VOLUME + linear_to_db(_presenca * (0.08 + 0.92 * pow(forca, 1.4)))
	pitch_scale = 0.8 + 0.4 * forca + 0.08 * _tremor.get_noise_1d(_idade * 0.4 + 90.0)
	_filtro.cutoff_hz = 320.0 + 2100.0 * forca * forca


func _proxima() -> void:
	_parte = (_parte + 1) % PARTES.size()
	var p: Array = PARTES[_parte]
	_de = sopro
	_alvo = randf_range(p[0], p[1])
	_dura = randf_range(p[2], p[3])
	_feito = 0.0
	_subiu = _subiu or _parte == 0
