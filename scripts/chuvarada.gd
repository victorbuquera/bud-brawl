class_name Chuvarada
extends Node
## O som da chuva em três camadas: o chiado que não para, a pancada grossa que
## só entra quando ela aperta e as gotas soltas pingando perto.

const CHIADO := -27.0
const PANCADA := -21.0
const GOTAS: Array[String] = ["gota_poca", "gota_folha", "gota_lata"]
## Tempo entre uma gota e outra, na garoa e no aperto.
const ENTRE_GOTAS := Vector2(0.42, 0.11)

## De 0, garoa, a 1, pancada.
var aperto := 0.0
var _alvo := 0.0
var _muda_em := 0.0
var _pedido := 0.0
var _presenca := 0.0
var _gota_em := 0.0
var _chiado := AudioStreamPlayer.new()
var _pancada := AudioStreamPlayer.new()
var _sons: Sons


func _ready() -> void:
	for par: Array in [[_chiado, "chuva_chiado"], [_pancada, "chuva_pancada"]]:
		var som: AudioStreamWAV = load("res://sons/%s.wav" % par[1]).duplicate()
		som.loop_mode = AudioStreamWAV.LOOP_FORWARD
		som.loop_end = int(som.get_length() * som.mix_rate)
		par[0].stream = som
		par[0].bus = Sons.canal("Efeitos")
		add_child(par[0])


## Enquanto chove, é preciso pedir a cada quadro.
func chover(sons: Sons) -> void:
	_sons = sons
	_pedido = 0.2


func tocando() -> bool:
	return _chiado.playing


func _process(dt: float) -> void:
	_pedido -= dt
	_presenca = move_toward(_presenca, 1.0 if _pedido > 0.0 else 0.0, dt / 1.5)
	if _presenca <= 0.0:
		if _chiado.playing:
			_chiado.stop()
			_pancada.stop()
		return
	if not _chiado.playing:
		# Toda chuva chega de mansinho.
		aperto = 0.0
		_alvo = 0.15
		_muda_em = randf_range(2.0, 4.0)
		_gota_em = 0.3
		_chiado.play(randf() * _chiado.stream.get_length())
		_pancada.play(randf() * _pancada.stream.get_length())
	_muda_em -= dt
	if _muda_em <= 0.0:
		_alvo = randf_range(0.7, 1.0) if _alvo < 0.5 else randf_range(0.0, 0.3)
		_muda_em = randf_range(6.0, 11.0)
	aperto = move_toward(aperto, _alvo, dt * 0.3)
	_chiado.volume_db = CHIADO + 5.0 * aperto + linear_to_db(_presenca)
	_pancada.volume_db = PANCADA + linear_to_db(maxf(0.0001, _presenca * aperto * aperto))
	_gota_em -= dt
	if _gota_em <= 0.0 and _pedido > 0.0:
		_gota_em = lerpf(ENTRE_GOTAS.x, ENTRE_GOTAS.y, aperto) * randf_range(0.4, 1.7)
		_sons.tocar(GOTAS[[0, 0, 0, 1, 1, 2].pick_random()], randf_range(0.8, 1.25), randf_range(-9.0, 0.0))
