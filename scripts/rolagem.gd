class_name Rolagem
extends Node
## O skate rolando: cada chão tem o seu som contínuo, que acompanha a velocidade.
## Trocou de chão, um some enquanto o outro entra.

const VOLUME := { "asfalto": -13.0, "calcada": -14.0, "pedra": -13.0, "madeira": -12.0, "grama": -17.0, "areia": -15.0, "quadra": -17.0, "rampa": -13.0, "metal": -15.0 }
const TROCA := 0.12

var chao := ""
var _pedido := 0.0
var _rapidez := 0.0
var _vozes := {}
var _presenca := {}


func _ready() -> void:
	for nome: String in VOLUME:
		var voz := AudioStreamPlayer.new()
		var som: AudioStreamWAV = load("res://sons/rolar_%s.wav" % nome).duplicate()
		som.loop_mode = AudioStreamWAV.LOOP_FORWARD
		som.loop_end = int(som.get_length() * som.mix_rate)
		voz.stream = som
		voz.bus = Sons.canal("Efeitos")
		add_child(voz)
		_vozes[nome] = voz
		_presenca[nome] = 0.0


## Pedido a cada quadro em que as rodas estão no chão; sem pedido, silêncio.
func rolar(nome: String, rapidez: float) -> void:
	chao = nome
	_rapidez = rapidez
	_pedido = 0.1


func tocando() -> Array:
	return _vozes.keys().filter(func(n: String) -> bool: return _vozes[n].playing)


func _process(dt: float) -> void:
	_pedido -= dt
	var forca := clampf((_rapidez - 0.3) / 9.0, 0.0, 1.0) if _pedido > 0.0 else 0.0
	for nome: String in _vozes:
		var voz: AudioStreamPlayer = _vozes[nome]
		var quer := 1.0 if nome == chao and forca > 0.0 else 0.0
		_presenca[nome] = move_toward(_presenca[nome], quer, dt / TROCA)
		if _presenca[nome] <= 0.0:
			if voz.playing:
				voz.stop()
			continue
		if not voz.playing:
			voz.play(randf() * voz.stream.get_length())
		if quer > 0.0:
			voz.pitch_scale = 0.6 + 0.65 * forca
			voz.volume_db = VOLUME[nome] + linear_to_db(_presenca[nome] * (0.15 + 0.85 * forca))
		else:
			voz.volume_db = VOLUME[nome] + linear_to_db(_presenca[nome] * 0.5)
