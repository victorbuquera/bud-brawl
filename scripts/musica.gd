class_name Musica
extends AudioStreamPlayer
## Duas faixas do mesmo tamanho tocando juntas: o reggae calmo sempre, e a
## bateria pesada que só aparece na hora do aperto, com o andamento subindo.

const VOLUME := -13.0
const NOS_CARTOES := -21.0
const MUDO := -60.0
const PRESSA := 1.14

var tensa := false
var baixinho := false
## Enquanto toca a música da gangorra.
var calada := false
var _tensao := 0.0
var _faixas := AudioStreamSynchronized.new()


func _ready() -> void:
	_faixas.stream_count = 2
	var nomes: Array[String] = ["calma", "tensa"]
	for i in 2:
		var faixa: AudioStreamWAV = load("res://sons/musica_%s.wav" % nomes[i])
		faixa.loop_mode = AudioStreamWAV.LOOP_FORWARD
		faixa.loop_end = roundi(faixa.get_length() * faixa.mix_rate)
		_faixas.set_sync_stream(i, faixa)
	_faixas.set_sync_stream_volume(1, MUDO)
	stream = _faixas
	bus = Sons.canal("Musica")
	volume_db = VOLUME
	play()


func _process(dt: float) -> void:
	_tensao = move_toward(_tensao, 1.0 if tensa else 0.0, dt * (0.9 if tensa else 0.35))
	_faixas.set_sync_stream_volume(1, linear_to_db(maxf(_tensao, 0.001)))
	pitch_scale = lerpf(1.0, PRESSA, _tensao)
	volume_db = move_toward(volume_db, MUDO if calada else NOS_CARTOES if baixinho else VOLUME, dt * (45.0 if calada or volume_db < NOS_CARTOES else 25.0))
