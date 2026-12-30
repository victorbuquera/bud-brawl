class_name Cancao
extends AudioStreamPlayer
## A música do minijogo da gangorra: o reggae do jogo a 90 batidas por minuto,
## em quatro faixas que tocam juntas. No embalo entram a guitarra, o órgão e a
## melodia; no erro, tudo abafa por um instante.

const BUS := "Cancao"
const FAIXAS: Array[String] = ["base", "guitarra", "orgao", "melodia"]
## Embalo em que cada faixa entra.
const ENTRA: Array[float] = [0.0, 0.2, 0.45, 0.7]
const VOLUME := -9.0
const MUDO := -60.0
const ABERTO := 16000.0
const ABAFADO := 700.0
## Quanto a música pode fugir da pista, em batidas, antes de ser puxada.
const FOGE := 0.25

var embalo := 0.0
var _altas: Array[float] = [1.0, 0.0, 0.0, 0.0]
var _abafa := 0.0
var _pedido := 0.0
var _puxa_em := 0.0
var _demora := 0.0
var _filtro := AudioEffectLowPassFilter.new()
var _juntas := AudioStreamSynchronized.new()


func _ready() -> void:
	_juntas.stream_count = FAIXAS.size()
	for i in FAIXAS.size():
		_juntas.set_sync_stream(i, load("res://sons/gangorra_%s.wav" % FAIXAS[i]))
	stream = _juntas
	volume_db = VOLUME
	var musica := Sons.canal("Musica")
	if AudioServer.get_bus_index(BUS) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, BUS)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, musica)
		AudioServer.add_bus_effect(AudioServer.bus_count - 1, _filtro)
	else:
		_filtro = AudioServer.get_bus_effect(AudioServer.get_bus_index(BUS), 0)
	bus = BUS


func comecar() -> void:
	embalo = 0.0
	_abafa = 0.0
	_pedido = 0.2
	_altas = [1.0, 0.0, 0.0, 0.0]
	_puxa_em = 0.5
	_demora = AudioServer.get_output_latency()
	stream_paused = false
	_misturar()
	play()


func parar() -> void:
	stop()


func abafar() -> void:
	_abafa = 1.0


## Quanto a pista tem de andar a mais ou a menos para seguir o que se ouve.
## `batida` conta desde o começo da faixa.
func acertar(batida: float, dt: float) -> float:
	_pedido = 0.2
	_abafa = move_toward(_abafa, 0.0, 0.9 * dt)
	for i in range(1, FAIXAS.size()):
		_altas[i] = move_toward(_altas[i], float(embalo >= ENTRA[i]), 2.5 * dt)
	_misturar()
	if not playing or stream_paused:
		return 0.0
	var ouvida := (get_playback_position() + AudioServer.get_time_since_last_mix() - _demora) * Ritmo.COMPASSO
	var falta := ouvida - batida
	_puxa_em -= dt
	if absf(falta) > FOGE:
		if _puxa_em <= 0.0:
			_puxa_em = 0.5
			seek(maxf(0.0, batida / Ritmo.COMPASSO + _demora))
		return 0.0
	return clampf(falta, -0.1 * dt, 0.1 * dt)


func _misturar() -> void:
	for i in FAIXAS.size():
		_juntas.set_sync_stream_volume(i, linear_to_db(_altas[i]) if _altas[i] > 0.001 else MUDO)
	_filtro.cutoff_hz = lerpf(ABERTO, ABAFADO, sqrt(_abafa))


## Com o jogo parado ninguém chama `acertar`, e a música espera junto.
func _process(dt: float) -> void:
	_pedido -= dt
	if playing or stream_paused:
		stream_paused = _pedido <= 0.0
