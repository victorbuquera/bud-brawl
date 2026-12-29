class_name Piquenique
extends Node3D
## A turma do piquenique: pede lanche e paga com dica da polícia, troca semente,
## e de vez em quando alguma coisa acontece por lá.

enum Evento { NADA, VIOLAO, RISADA, FORMIGAS }
enum Gente { JUCA, BIA, NANDO }

const NOMES: Array[String] = ["Juca", "Bia", "Nando"]
const LUGARES: Array[Vector3] = [Vector3(-0.35, 0, -0.45), Vector3(0.95, 0, 0.6), Vector3(-1.75, 0, 0.95)]
const LANCHES := {
	"pastel": { "um": "um pastel", "onde": "na barraca de pastel", "icone": preload("res://icones/pastel.svg") },
	"picole": { "um": "um picolé", "onde": "com o sorveteiro", "icone": preload("res://icones/picole.svg") },
}
const DURA := { Evento.VIOLAO: 50.0, Evento.RISADA: 16.0, Evento.FORMIGAS: 75.0 }
const PRIMEIRO := Vector2(6, 16)
const ENTRE := Vector2(25, 50)
const PERTO := 4.6
const ALCANCE := 2.4
## Segundos parado ouvindo o violão para ganhar o bônus.
const OUVIR := 8.0
const PIADAS: Array[String] = [
	"O que o tomate foi fazer no banco?\nTirar extrato!",
	"O que o pato disse para a pata?\nVem quá!",
	"Qual é o cúmulo da larica?\nPedir desculpa à geladeira por acordar ela!",
	"O que a planta falou para o regador?\nSem você eu murcho!",
	"Por que o skate foi ao psicólogo?\nPorque vivia sendo pisado!",
]
## Até onde cada fila de formigas chega; vem da beira do gramado.
const FILAS: Array[Vector3] = [Vector3(-2.7, 0, -0.8), Vector3(2.0, 0, -0.9), Vector3(2.1, 0, 1.7), Vector3(-0.4, 0, 2.5), Vector3(-2.9, 0, 2.2)]
const PISADA := 0.75

var passeio: Passeio
var gente: Array[Figurante] = []
var evento := Evento.NADA
var resta := 0.0
var ouviu := 0.0
var formigas: Array[MeshInstance3D] = []
var _ultimo := Evento.NADA
var _espera := 0.0
var _avisou := false
var _contou := false
var _idade := 0.0
var _notas: Array[MeshInstance3D] = []
var _violao := AudioStreamPlayer.new()


func _init(dono: Passeio) -> void:
	passeio = dono


func _ready() -> void:
	position = Bairro.meio_da_quadra(18)
	var som: AudioStreamWAV = load("res://sons/violao.wav").duplicate()
	som.loop_mode = AudioStreamWAV.LOOP_FORWARD
	som.loop_end = int(som.get_length() * som.mix_rate)
	_violao.stream = som
	_violao.bus = Sons.canal("Efeitos")
	add_child(_violao)
	var m := Malha.new()
	m.bola(Vector3.ZERO, Vector3(0.13, 0.1, 0.08), 8, 5, Tela.OURO)
	m.vara(Vector3(0.11, 0, 0), Vector3(0.11, 0.42, 0), 0.03, 0.03, 5, Tela.OURO)
	m.vara(Vector3(0.11, 0.42, 0), Vector3(0.28, 0.28, 0), 0.035, 0.02, 5, Tela.OURO)
	var nota := m.pronta()
	for i in 5:
		_notas.append(_solta(nota))
	m = Malha.new()
	for i in 7:
		var onde := Vector3(0.16 * sin(i * 2.3), 0.06, -0.55 + i * 0.18)
		for k in 3:
			m.bola(onde + Vector3(0, 0.01, (k - 1) * 0.055), Vector3(0.035, 0.035, 0.035), 5, 3, Color("4a1f1a"))
		# Cada uma já leva seu farelo.
		if i % 2 == 0:
			m.bola(onde + Vector3(0, 0.08, 0), Vector3(0.055, 0.04, 0.05), 5, 3, Color("ffd98c"))
	var fila := m.pronta()
	for i in FILAS.size():
		formigas.append(_solta(fila))


func _solta(malha: ArrayMesh) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.hide()
	add_child(no)
	return no


func comecar() -> void:
	_acabar()
	_ultimo = Evento.NADA
	_espera = randf_range(PRIMEIRO.x, PRIMEIRO.y)


func terminar() -> void:
	_acabar()


func acontecer(qual: Evento) -> void:
	_acabar()
	evento = qual
	_ultimo = qual
	resta = DURA.get(qual, 0.0)
	ouviu = 0.0
	_avisou = false
	_contou = false
	match qual:
		Evento.VIOLAO:
			(gente[Gente.JUCA] as Fumante).pegar_violao(true)
			_violao.volume_db = -60.0
			_violao.play()
		Evento.RISADA:
			for f: Fumante in gente:
				f.rindo = true
		Evento.FORMIGAS:
			for i in formigas.size():
				formigas[i].show()
				formigas[i].position = FILAS[i] * 1.5
				formigas[i].rotation.y = atan2(-FILAS[i].x, -FILAS[i].z)


func _acabar() -> void:
	evento = Evento.NADA
	_violao.stop()
	for f: Fumante in gente:
		f.pegar_violao(false)
		f.rindo = false
		f.balanco = 0.0
	for no: MeshInstance3D in _notas + formigas:
		no.hide()


## A música do jogo baixa enquanto o Bud está na rodinha.
func ouvindo() -> bool:
	return evento == Evento.VIOLAO and _longe() < 9.0


func _longe() -> float:
	return passeio.jogo.jogador.position.distance_to(position)


func perto_de() -> int:
	var melhor := -1
	var longe := ALCANCE
	for i in gente.size():
		var d := passeio.jogo.jogador.position.distance_to(gente[i].position)
		if d < longe:
			longe = d
			melhor = i
	return melhor


func avancar(dt: float) -> void:
	_idade += dt
	for i in gente.size():
		(gente[i] as Fumante).chamar(NOMES[i], tem_novidade(i), _longe() < 9.0)
	if evento == Evento.NADA:
		_espera -= dt
		if _espera <= 0.0:
			var quais := [Evento.VIOLAO, Evento.RISADA, Evento.FORMIGAS]
			quais.erase(_ultimo)
			acontecer(quais.pick_random())
		return
	resta -= dt
	if resta <= 0.0:
		_acabar()
		_espera = randf_range(ENTRE.x, ENTRE.y)
		return
	match evento:
		Evento.VIOLAO:
			_tocar_violao(dt)
		Evento.RISADA:
			if not _contou and _longe() < PERTO and not passeio.ocupado():
				_contou = true
				passeio.avisar(PIADAS.pick_random(), preload("res://icones/baseado.svg"), 6.0)
		Evento.FORMIGAS:
			_marchar(dt)


func _tocar_violao(dt: float) -> void:
	var longe := _longe()
	var perto := clampf(1.0 - (longe - 3.0) / 14.0, 0.0, 1.0) * clampf(resta / 1.5, 0.0, 1.0)
	_violao.volume_db = linear_to_db(maxf(0.0005, perto * perto)) - 5.0
	for i in gente.size():
		(gente[i] as Fumante).balanco = 0.0 if i == Gente.JUCA else 0.09
	for i in _notas.size():
		var t := fmod(_idade * 0.4 + i / float(_notas.size()), 1.0)
		_notas[i].show()
		_notas[i].position = LUGARES[Gente.JUCA] + Vector3(0.2 + 0.55 * sin(i * 2.4 + t * 3.0), 1.5 + 1.7 * t, 0.2)
		_notas[i].scale = Vector3.ONE * sin(t * PI) * 1.15
	if longe < 11.0 and not _avisou and not passeio.ocupado():
		_avisou = true
		passeio.avisar("Rodinha de violão no piquenique!\nPare perto para ouvir.", preload("res://icones/violao.svg"))
	var j := passeio.jogo.jogador
	if longe < PERTO and j.direcao == Vector2.ZERO and (not j.skate.visible or j.embalo.length() < 0.5):
		var antes := ouviu
		ouviu += dt
		if antes < OUVIR and ouviu >= OUVIR and passeio.jogo.progresso.ouvir_violao():
			passeio.jogo.sons.tocar("achou")
			passeio.jogo.festejar(18)
			passeio.avisar("Que astral!\n+%d de vida na próxima partida." % Progresso.VIDA_DO_ASTRAL, preload("res://icones/violao.svg"), 6.0)


func _marchar(dt: float) -> void:
	if not _avisou and _longe() < 11.0 and not passeio.ocupado():
		_avisou = true
		passeio.avisar("Formigas atacando a cesta!\nPise nas filas para espantar.", preload("res://icones/pastel.svg"))
	var j := passeio.jogo.jogador
	var sobrou := false
	for i in formigas.size():
		if not formigas[i].visible:
			continue
		formigas[i].position = formigas[i].position.move_toward(FILAS[i], 0.09 * dt)
		formigas[i].position.y = 0.015 * absf(sin(_idade * 14.0 + i))
		if not j.pulando and j.position.distance_to(formigas[i].global_position) < PISADA:
			formigas[i].hide()
			passeio.jogo.sons.tocar("pisada_areia", 1.3)
			passeio.jogo.fagulhas.estourar(formigas[i].global_position + Vector3.UP * 0.1, 10, [Color("4a1f1a"), Color("ffd98c")] as Array[Color], 2.6, 0.08, 0.5, 8.0, 0.3)
		else:
			sobrou = true
	if not sobrou:
		var ganho := passeio.jogo.progresso.espantar_formigas()
		passeio.mostrar_ouro()
		passeio.jogo.sons.tocar("achou")
		passeio.avisar("Salvou o lanche!\n" + ("A turma juntou %d de ouro." % ganho if ganho > 0 else "A turma agradece."), preload("res://icones/ouro.svg"), 5.0)
		resta = 0.0


func tem_novidade(quem: int) -> bool:
	var p := passeio.jogo.progresso
	return p.pode_dar_lanche(quem) if quem != Gente.NANDO else p.pode_trocar_semente()


func assunto(quem: int) -> Dictionary:
	var p := passeio.jogo.progresso
	if quem == Gente.NANDO:
		if p.cidade.trocou_semente:
			return { "fala": "Cuida bem dela, hein? Conversa com ela à noite.\nDepois da próxima partida eu arrumo outra." }
		return { "fala": "Rapaz, achei uma semente rara no bolso da bermuda.\nNem lembro de quem é. Troco por %s!" % Progresso.FLORES[p.cidade.nando_quer].nome,
			"da": [Loja.FLORES[p.cidade.nando_quer], Progresso.FLORES_DA_SEMENTE], "ganha": [preload("res://icones/sementes.svg"), "1 rara"],
			"tem": p.estoque[p.cidade.nando_quer], "botao": "Trocar", "pode": p.pode_trocar_semente(), "acao": p.trocar_semente, "som": "entregue" }
	var qual: String = p.cidade.larica[quem]
	if p.cidade.dicas[quem]:
		if quem == Gente.JUCA:
			return { "fala": "Que delícia, meu consagrado!\nHoje a polícia passa pela %s. Marquei no seu mapa." % passeio.viatura.nome_da_rua() }
		return { "fala": "Hmmm, salvou meu dia!\nA polícia %s Olha o relógio em cima do mapinha." % ("está passando agora!" if passeio.viatura.visible else "passa daqui a %s." % Tela._tempo(ceili(passeio.viatura.falta))) }
	var fala := "Ô, meu consagrado! Bateu uma vontade de comer %s...\nMe traz um? Eu te conto em que rua a polícia passa hoje."
	if quem == Gente.BIA:
		fala = "Oi, sumido! Eu daria tudo por %s agora.\nTraz um para mim? Eu sei a que horas a polícia passa."
	fala = fala % LANCHES[qual].um
	if p.cidade[qual] == 0:
		fala += "\nVende %s." % LANCHES[qual].onde
	return { "fala": fala, "da": [LANCHES[qual].icone, 1], "tem": p.cidade[qual], "ganha": [preload("res://icones/viatura.svg"), "Rua" if quem == Gente.JUCA else "Hora"],
		"botao": "Dar o lanche", "falta": "Falta o lanche", "pode": p.pode_dar_lanche(quem), "acao": p.dar_lanche.bind(quem), "som": "comida" }
