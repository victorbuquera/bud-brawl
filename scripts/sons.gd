class_name Sons
extends AudioStreamPlayer
## Todos os efeitos saem de um tocador só. Cada som tem um descanso mínimo:
## com centenas de inimigos, tocar um por golpe viraria chiado.

const VOZES := 20
const OPCOES := "user://opcoes.cfg"
## Volume em dB, descanso em milissegundos e quanto o tom varia a cada vez.
const TABELA := {
	"estilingue": [-13.0, 50, 0.08],
	"acerto": [-15.0, 70, 0.15],
	"croc_1": [-11.0, 0, 0.15],
	"croc_2": [-9.0, 0, 0.15],
	"croc_3": [-10.0, 0, 0.15],
	"fogo": [-8.0, 200, 0.06],
	"vento": [-13.0, 200, 0.06],
	"baforada": [-11.0, 150, 0.1],
	"poder": [-10.0, 0, 0.0],
	"raio": [-10.0, 90, 0.1],
	"tesoura": [-10.0, 90, 0.08],
	"vapor": [-13.0, 90, 0.1],
	"brotar": [-12.0, 150, 0.1],
	"agua": [-14.0, 200, 0.08],
	"chuva": [-24.0, 0, 0.05],
	"trovao": [-8.0, 0, 0.0],
	"esquiva": [-11.0, 100, 0.06],
	"fritar": [-13.0, 200, 0.08],
	"explosao": [-8.0, 90, 0.12],
	"plantar": [-9.0, 100, 0.08],
	"cuspe": [-17.0, 80, 0.12],
	"bastao": [-11.0, 80, 0.08],
	"pancada": [-9.0, 80, 0.08],
	"triturar": [-16.0, 150, 0.12],
	"gema": [-19.0, 55, 0.0],
	"ouro": [-17.0, 70, 0.03],
	"nivel": [-10.0, 0, 0.0],
	"escolher": [-11.0, 0, 0.0],
	"achou": [-10.0, 100, 0.0],
	"conquista": [-8.0, 100, 0.0],
	"comida": [-7.0, 100, 0.05],
	"ima": [-15.0, 100, 0.0],
	"mordida": [-7.0, 200, 0.1],
	"fim": [-11.0, 0, 0.0],
	"cerco": [-19.0, 0, 0.0],
	"chefe": [-6.0, 0, 0.0],
	"pedido": [-11.0, 0, 0.0],
	"entregue": [-8.0, 0, 0.0],
	"desistiu": [-11.0, 0, 0.0],
	"toque": [-12.0, 0, 0.0],
	"porta": [-9.0, 0, 0.0],
	"caixa": [-9.0, 0, 0.04],
}
const DESCANSO_DO_CROC := 45
## Escala pentatônica: qualquer sequência de cristais soa afinada.
const ESCALA: Array[int] = [0, 2, 4, 7, 9, 12, 14, 16]
const FIM_DA_SEQUENCIA := 450

var ligado := true
var tocados := {}
var _sons := {}
var _livre_em := {}
var _croc_em := 0
var _gema_em := 0
var _sequencia := 0


func _ready() -> void:
	for nome: String in TABELA:
		_sons[nome] = load("res://sons/%s.wav" % nome)
	var vozes := AudioStreamPolyphonic.new()
	vozes.polyphony = VOZES
	stream = vozes
	play()
	# Segura a soma das vozes quando tudo acontece junto.
	if AudioServer.get_bus_effect_count(0) == 0:
		AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	var opcoes := ConfigFile.new()
	opcoes.load(OPCOES)
	_ligar(opcoes.get_value("som", "ligado", true))


func alternar() -> void:
	_ligar(not ligado)
	var opcoes := ConfigFile.new()
	opcoes.load(OPCOES)
	opcoes.set_value("som", "ligado", ligado)
	opcoes.save(OPCOES)


func _ligar(sim: bool) -> void:
	ligado = sim
	AudioServer.set_bus_mute(0, not sim)


func tocar(nome: String, tom := 1.0) -> void:
	var agora := Time.get_ticks_msec()
	if agora < _livre_em.get(nome, 0):
		return
	var dados: Array = TABELA[nome]
	_livre_em[nome] = agora + int(dados[1])
	tocados[nome] = tocados.get(nome, 0) + 1
	if ligado:
		(get_stream_playback() as AudioStreamPlaybackPolyphonic).play_stream(_sons[nome], 0.0, dados[0], tom * (1.0 + randf_range(-dados[2], dados[2])))


func croc() -> void:
	var agora := Time.get_ticks_msec()
	if agora < _croc_em:
		return
	_croc_em = agora + DESCANSO_DO_CROC
	tocar("croc_%d" % randi_range(1, 3))


## Cristais pegos em seguida sobem a escala.
func gema() -> void:
	var agora := Time.get_ticks_msec()
	if agora < _livre_em.get("gema", 0):
		return
	_sequencia = mini(_sequencia + 1, ESCALA.size() - 1) if agora - _gema_em < FIM_DA_SEQUENCIA else 0
	_gema_em = agora
	tocar("gema", pow(2.0, ESCALA[_sequencia] / 12.0))
