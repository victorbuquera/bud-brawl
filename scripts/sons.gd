class_name Sons
extends AudioStreamPlayer
## Todos os efeitos saem de um tocador só. Cada som tem um descanso mínimo:
## com centenas de inimigos, tocar um por golpe viraria chiado.

const VOZES := 20
const OPCOES := "user://opcoes.cfg"
## Volume em dB, descanso em milissegundos e quanto o tom varia a cada vez.
const TABELA := {
	"corte_1": [-9.0, 60, 0.07],
	"corte_2": [-9.0, 60, 0.07],
	"corte_forte": [-7.0, 100, 0.05],
	"giro_de_lamina": [-8.0, 200, 0.04],
	"fatiar": [-11.0, 55, 0.18],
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
	"gota_poca": [-20.0, 40, 0.08],
	"gota_folha": [-22.0, 40, 0.1],
	"gota_lata": [-26.0, 40, 0.08],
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
	"cavar": [-12.0, 120, 0.1],
	"molinete": [-20.0, 60, 0.06],
	"fisgada": [-9.0, 100, 0.06],
	"arrebentou": [-10.0, 100, 0.05],
	"chute": [-7.0, 60, 0.05],
	"gol": [-8.0, 500, 0.02],
	"quique": [-11.0, 60, 0.05],
	"aro": [-12.0, 80, 0.05],
	"cesta": [-9.0, 100, 0.04],
	"pouso": [-12.0, 80, 0.06],
	"pisada_areia": [-15.0, 120, 0.12],
	"pisada_asfalto": [-17.0, 120, 0.1],
	"pisada_calcada": [-17.0, 120, 0.1],
	"pisada_pedra": [-17.0, 120, 0.1],
	"pisada_madeira": [-14.0, 120, 0.09],
	"pisada_grama": [-17.0, 120, 0.12],
	"pisada_terra": [-16.0, 120, 0.12],
	"pisada_quadra": [-18.0, 120, 0.1],
	"pisada_tapete": [-15.0, 120, 0.08],
	"sirene": [-17.0, 900, 0.0],
	"latido": [-8.0, 250, 0.08],
	"cel_brisa": [-10.0, 0, 0.0],
	"cel_vibra": [-13.0, 0, 0.0],
	"cel_gotinha": [-10.0, 0, 0.0],
	"cel_reggae": [-10.0, 0, 0.0],
	"cel_flauta": [-10.0, 0, 0.0],
}
const DESCANSO_DO_CROC := 45
## Escala pentatônica: qualquer sequência de cristais soa afinada.
const ESCALA: Array[int] = [0, 2, 4, 7, 9, 12, 14, 16]
const FIM_DA_SEQUENCIA := 450

## Cada um com seu volume, guardado nas opções. No valor de fábrica, tudo soa
## como foi gravado; dali para cima ainda há folga.
const CANAIS: Array[String] = ["Musica", "Efeitos", "Passos"]
const DE_FABRICA := 0.8
const PASSOS := "pisada_"

var ligado := true
var volumes := {}
## Os passos têm tocador próprio, por causa do volume separado.
var _passos := AudioStreamPlayer.new()
var tocados := {}
var _sons := {}
var _livre_em := {}
var _croc_em := 0
var _gema_em := 0
var _sequencia := 0


func _ready() -> void:
	for nome: String in TABELA:
		_sons[nome] = load("res://sons/%s.wav" % nome)
	add_child(_passos)
	for par: Array in [[self, VOZES, "Efeitos"], [_passos, 4, "Passos"]]:
		var vozes := AudioStreamPolyphonic.new()
		vozes.polyphony = par[1]
		par[0].stream = vozes
		par[0].bus = canal(par[2])
		par[0].play()
	# Segura a soma das vozes quando tudo acontece junto.
	if AudioServer.get_bus_effect_count(0) == 0:
		AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	var opcoes := Arquivo.ler(OPCOES)
	_ligar(Arquivo.valor(opcoes, "som", "ligado", true))
	for nome in CANAIS:
		definir_volume(nome, Arquivo.valor(opcoes, "volume", nome, DE_FABRICA))


## O canal de mistura com esse nome, criado na primeira vez.
static func canal(nome: String) -> StringName:
	if AudioServer.get_bus_index(nome) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)
	return nome


func definir_volume(nome: String, valor: float) -> void:
	volumes[nome] = clampf(valor, 0.0, 1.0)
	var i := AudioServer.get_bus_index(canal(nome))
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, pow(volumes[nome] / DE_FABRICA, 2.0))))
	AudioServer.set_bus_mute(i, volumes[nome] <= 0.0)


func alternar() -> void:
	_ligar(not ligado)
	guardar_opcoes()


func guardar_opcoes() -> void:
	var opcoes := Arquivo.ler(OPCOES)
	opcoes.set_value("som", "ligado", ligado)
	for nome: String in volumes:
		opcoes.set_value("volume", nome, volumes[nome])
	Arquivo.gravar(opcoes, OPCOES)


func _ligar(sim: bool) -> void:
	ligado = sim
	AudioServer.set_bus_mute(0, not sim)


## `ganho` em dB, para golpe fraco soar fraco.
func tocar(nome: String, tom := 1.0, ganho := 0.0) -> void:
	var agora := Time.get_ticks_msec()
	if agora < _livre_em.get(nome, 0):
		return
	var dados: Array = TABELA[nome]
	_livre_em[nome] = agora + int(dados[1])
	tocados[nome] = tocados.get(nome, 0) + 1
	if ligado:
		((_passos if nome.begins_with(PASSOS) else self).get_stream_playback() as AudioStreamPlaybackPolyphonic).play_stream(_sons[nome], 0.0, dados[0] + ganho, tom * (1.0 + randf_range(-dados[2], dados[2])))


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
