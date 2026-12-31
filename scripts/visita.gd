class_name Visita
extends Node3D
## O sorteio do banco: enquanto o Bud fuma, às vezes um vizinho chega, pede
## para salvar e, se ganhar, senta, comenta a flor e solta um segredo.

enum Fase { NINGUEM, CHEGANDO, PEDINDO, CONTANDO, INDO }

const CHANCE := 1.0 / 3.0
## Quanto o vizinho leva andando até o lugar dele, e de onde vem.
const PASSOS := 1.8
const DE_ONDE := 3.6
## Onde cada um senta, a partir do meio do banco: o Bud chega pro lado e os
## dois cabem em cima dele.
const AO_LADO := 0.45
const CHEGA_PRA_LA := 0.42
## Quem está de verdade ali perto não vem: seriam dois.
const LONGE := 14.0
const CORACOES := 5
const PERGUNTA := "E aí, vai salvar ou não?"
## `flor` é o que ele diz pela qualidade: uma, duas e três estrelas.
const GENTE: Array[Dictionary] = [
	{ "chave": "tonho", "nome": "Seu Tonho", "chega": "Banco bom é banco sem pressa.",
		"flor": ["Isso aqui é capim de beira de linha, meu filho.", "Boa. Dá pra jogar uma partida inteira.", "Meu filho... até o dominó ficou bonito."],
		"segredo": "O cachorro que pegava meu ônibus pagava. Com gravetos.", "nao": "Miséria, meu filho?" },
	{ "chave": "lila", "nome": "Lila", "chega": "Parem as máquinas: tem gente relaxando!",
		"flor": ["Nota de rodapé: fraquinha.", "Rende uma boa matéria.", "EDIÇÃO EXTRA! Que flor é essa?!"],
		"segredo": "Metade das cartas dos leitores sou eu.", "nao": "Isso vai sair no jornal de amanhã." },
	{ "chave": "jurema", "nome": "Jurema", "chega": "Trouxe um chazinho. Não pergunta de quê.",
		"flor": ["Essa coitada passou sede.", "Foi bem cuidada, dá pra sentir.", "Essa cresceu ouvindo elogio."],
		"segredo": "Meu tomate preferido se chama Roberto.", "nao": "Tudo bem. Planta também não divide sol." },
	{ "chave": "cida", "nome": "Dona Cida", "chega": "Chega pra lá, meu bem.",
		"flor": ["Ai, meu bem, isso é orégano.", "Gostosinha. Combina com bingo.", "Valha-me! Vi três números de uma vez."],
		"segredo": "No bingo, guardo uma bola na manga.", "nao": "Sovina. E eu que te dei biscoito." },
	{ "chave": "ralado", "nome": "Ralado", "chega": "Esse banco tem a melhor borda da cidade.",
		"flor": ["Ih, mano, essa é de rodinha quadrada.", "Suave. Desce redondo.", "Mano! Tô flutuando sem skate!"],
		"segredo": "Meu pior tombo foi aqui. Sentado.", "nao": "Vacilo, mano." },
	{ "chave": "ze", "nome": "Zé Bota", "chega": "Boa tarde pro amigo e pro bigode.",
		"flor": ["Troco essa por qualquer coisa.", "Planta honesta, parceiro.", "Meu bigode arrepiou. Essa é das boas."],
		"segredo": "O bigode é de verdade. O sotaque, não.", "nao": "Meu bigode não vai esquecer." },
	{ "chave": "caio", "nome": "Caio Gourmet", "chega": "Fumando sem harmonizar? Que coragem.",
		"flor": ["Notas de gaveta e arrependimento.", "Correta. Eu cobraria o triplo.", "Divina. Nem na minha caixinha dourada."],
		"segredo": "Em casa como coxinha de posto.", "nao": "Ótimo. A minha é importada mesmo." },
	{ "chave": "nando", "nome": "Nando", "chega": "Hoje é domingo?",
		"flor": ["Essa é de segunda-feira.", "Essa é de sábado.", "Essa é de domingo com feriado."],
		"segredo": "Sei que não é. Domingo é só melhor.", "nao": "Poxa. E hoje que é domingo." },
	{ "chave": "juca", "nome": "Juca", "chega": "Senti o cheiro lá da toalha.",
		"flor": ["Fraca. Vou rir por educação.", "Boa! Já quero violão.", "Esqueci até o acorde que eu sabia."],
		"segredo": "", "nao": "Vou fazer uma música sobre isso." },
	{ "chave": "bia", "nome": "Bia", "chega": "Tem lugar pra mais uma?",
		"flor": ["Essa nem dá larica.", "Deu uma fominha boa.", "Me segura que eu como o banco."],
		"segredo": "", "nao": "Então nem ofereço meu picolé." },
	{ "chave": "caramelo", "nome": "" },
]

var passeio: Passeio
var fase := Fase.NINGUEM
var quem := {}
var _boneco: Boneco
var _placa := Label3D.new()
var _lugar := Vector3.ZERO
var _inicio := Vector3.ZERO
var _frente := 0.0
var _lado := Vector3.RIGHT
var _t := 0.0
## Quem ainda não veio nesta volta: ninguém repete antes de todos.
var _saco: Array = []


## Os testes zeram, para ninguém aparecer no meio.
var chance := CHANCE


func _init(de: Passeio) -> void:
	passeio = de
	_placa.font_size = 60
	_placa.outline_size = 22
	_placa.pixel_size = 0.0065
	_placa.outline_modulate = Tela.ESCURO
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_placa.no_depth_test = true
	_placa.hide()
	add_child(_placa)


## Com a fala aberta, os botões do banco dão lugar a ela.
func falando() -> bool:
	return fase == Fase.PEDINDO or fase == Fase.CONTANDO


## A cada fumada acesa. `banco` é o meio do banco em que o Bud está.
func sortear(banco: Vector3, de_lado: bool, frente: float) -> void:
	if fase == Fase.NINGUEM and randf() < chance:
		chamar(_tirar(banco), banco, de_lado, frente)


func _tirar(banco: Vector3) -> Dictionary:
	if _saco.is_empty():
		_saco = range(GENTE.size())
		_saco.shuffle()
	for i in _saco.size():
		var g: Dictionary = GENTE[_saco[i]]
		var real := _o_de_verdade(g.chave)
		if real == null or real.position.distance_to(banco) > LONGE:
			_saco.remove_at(i)
			return g
	return {}


## O morador que já anda pela cidade com este nome.
func _o_de_verdade(chave: String) -> Node3D:
	if chave == "caramelo":
		return null
	var nome: String = _dados(chave).nome
	for v in passeio.vizinhos:
		if v.nome == nome:
			return v
	return passeio.turma[Piquenique.NOMES.find(nome)]


static func _dados(chave: String) -> Dictionary:
	for g in GENTE:
		if g.chave == chave:
			return g
	return {}


func chamar(g: Dictionary, banco: Vector3, de_lado: bool, frente: float) -> void:
	if g.is_empty():
		return
	terminar()
	quem = g
	_frente = frente
	# Ao lado, no comprido do banco, chegando de fora.
	# No banco atravessado ele senta atrás, para não tampar o Bud.
	_lado = Vector3.FORWARD if de_lado else Vector3.RIGHT
	_lugar = banco + _lado * AO_LADO + Vector3(sin(frente), 0, cos(frente)) * Banquinho.AVANCA
	_inicio = _lugar + _lado * DE_ONDE
	_t = 0.0
	fase = Fase.CHEGANDO
	if quem.chave == "caramelo":
		var cao: Cachorro = passeio.figurantes[0]
		cao.subir_na_carona()
		cao.correndo = true
		return
	_boneco = Boneco.new()
	add_child(_boneco)
	var material := Malha.material()
	_boneco.montar(material)
	var disco := Malha.new()
	disco.disco(0.5, 0.03, 10, Color(0.2, 0.15, 0.32))
	var sombra := MeshInstance3D.new()
	sombra.mesh = disco.pronta()
	sombra.material_override = material
	_boneco.add_child(sombra)
	_boneco.vestir(_pessoa(quem.chave))
	_boneco.fuma = false
	_boneco.guardar(true, true)
	_boneco.position = _inicio
	_placa.text = quem.nome
	_placa.show()


## Quanto o Bud sai do meio do banco para caber mais um.
func aperto() -> Vector3:
	if fase == Fase.NINGUEM or fase == Fase.INDO:
		return Vector3.ZERO
	return -_lado * CHEGA_PRA_LA


## Modelo e cores de cada um, como `Boneco.vestir()` pede.
func _pessoa(chave: String) -> Dictionary:
	match chave:
		"cida":
			return Predio.TURMA[1]
		"ralado":
			return Predio.TURMA[2]
	var de := {
		"ze": ["cauboi", { "Skin": "e0a27a", "Jacket": "8a5530", "Top": "f0d9a8", "Scarf": "e8505b", "HatBrown": "7a4a2a", "HatLightBrown": "c98a4a", "Pants": "3d5f9a", "Face": Vizinho.OLHOS, "Hair": "b8642e" }],
		"caio": ["engravatado", { "Skin": "f0bf9a", "Black": "4a3f78", "Belt": "ffd23f", "Shirt": "fff4ec", "Details": "ffd23f", "Face": Vizinho.OLHOS, "Hair": "2f2340" }],
		"juca": ["ciclista", { "Skin": "7a4e34", "Shirt": "f7f3ee", "Pants": "3f7d4a", "Belt": "2b1d1a", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" }],
		"bia": ["freguesa", { "Skin": "e0a27a", "Shirt": "ffd23f", "Pants": "e8505b", "Detail": "ff7a2f", "Belt": "5b3a29", "Face": Vizinho.OLHOS, "Hair": "b0432e" }],
		"nando": ["casual", { "Skin": "c98660", "Shirt": "8e5bd6", "Pants": "3d5f9a", "Belt": "2b1d1a", "Face": Vizinho.OLHOS, "Hair": "e4c46a" }],
	}
	if de.has(chave):
		return { "chave": "visita_" + chave, "modelo": load("res://modelos/personagem/%s.gltf" % de[chave][0]), "cores": de[chave][1] }
	for g in Amigos.GENTE:
		if g.chave == chave:
			return { "chave": "visita_" + chave, "modelo": g.modelo, "cores": g.cores, "enfeite": chave }
	return {}


## A melhor flor guardada dá a qualidade do que se fuma; sem nenhuma, a simples.
func qualidade() -> int:
	var p := passeio.jogo.progresso
	for estrelas: int in [3, 2]:
		for flor in p.estoque.size():
			if p.quantas(flor, estrelas) > 0:
				return estrelas
	return 1


func salvar() -> void:
	if fase != Fase.PEDINDO:
		return
	passeio.jogo.sons.tocar("toque")
	passeio.jogo.progresso.salvar_vizinho(quem.chave)
	_boneco.fuma = true
	fase = Fase.CONTANDO
	var segredo: String = quem.segredo
	if segredo == "":
		# Juca e Bia pagam com piada.
		segredo = Piquenique.PIADAS.pick_random()
	else:
		segredo = "Vou te contar uma coisa... " + segredo
	_mostrar("%s\n\n%s" % [quem.flor[qualidade() - 1], segredo], [["Valeu", despedir]])


func negar() -> void:
	if fase != Fase.PEDINDO:
		return
	passeio.jogo.sons.tocar("desistiu")
	passeio.avisar("%s: %s" % [quem.nome, quem.nao], preload("res://icones/baseado.svg"), 4.0)
	despedir()


## Fecha a fala e o vizinho vai embora.
func despedir() -> void:
	if fase == Fase.NINGUEM or fase == Fase.INDO:
		return
	if falando():
		passeio.calar()
	_t = 0.0
	fase = Fase.INDO
	if quem.chave == "caramelo":
		terminar()
		return
	_inicio = _boneco.position
	_boneco.fuma = false
	_boneco.sentar(false)


## Some na hora, para quando o passeio acaba.
func terminar() -> void:
	if fase == Fase.NINGUEM:
		return
	if falando():
		passeio.calar()
	if quem.chave == "caramelo":
		var cao: Cachorro = passeio.figurantes[0]
		cao.position = Vector3(_lugar.x, 0, _lugar.z) + Vector3(0, 0, 0.9)
		cao.carona = false
	if _boneco != null:
		_boneco.queue_free()
		_boneco = null
	_placa.hide()
	fase = Fase.NINGUEM


func avancar(dt: float) -> void:
	if fase == Fase.NINGUEM:
		return
	_t += dt
	if quem.chave == "caramelo":
		_avancar_cao()
		return
	var k := clampf(_t / PASSOS, 0.0, 1.0)
	var ritmo := 0.0
	match fase:
		Fase.CHEGANDO:
			_boneco.position = _inicio.lerp(_lugar, k)
			var rumo := _lugar - _inicio
			_boneco.rotation.y = atan2(rumo.x, rumo.z) if k < 0.9 else lerp_angle(_boneco.rotation.y, _frente, 1.0 - exp(-14.0 * dt))
			ritmo = DE_ONDE / PASSOS if k < 1.0 else 0.0
			if k >= 1.0:
				_boneco.rotation.y = _frente
				_boneco.sentar(true, false, true)
				fase = Fase.PEDINDO
				passeio.jogo.sons.tocar("pouso", 0.9, -6.0)
				_mostrar("%s\n\n%s" % [quem.chega, PERGUNTA], [["Salvar", salvar], ["Hoje não", negar]])
		Fase.INDO:
			var ate := _lugar + (_lugar - Vector3(passeio.jogo.jogador.position.x, 0, passeio.jogo.jogador.position.z)).normalized() * DE_ONDE
			_boneco.position = _inicio.lerp(ate, k)
			_boneco.rotation.y = atan2(ate.x - _inicio.x, ate.z - _inicio.z)
			ritmo = DE_ONDE / PASSOS
			if k >= 1.0:
				terminar()
				return
	if fase == Fase.CONTANDO:
		# Traga de tempos em tempos.
		var t := fmod(_t, 4.0)
		_boneco.tragada = smoothstep(0.3, 1.0, t) * (1.0 - smoothstep(2.0, 2.7, t))
	_boneco.avancar(dt, ritmo, false)
	_placa.position = _boneco.position + Vector3.UP * 2.75


## Ele chega correndo, sobe no banco e dorme até o Bud levantar.
func _avancar_cao() -> void:
	var cao: Cachorro = passeio.figurantes[0]
	var k := clampf(_t / PASSOS, 0.0, 1.0)
	cao.position = _inicio.lerp(_lugar, k) + Vector3.UP * 0.55 * smoothstep(0.8, 1.0, k)
	var rumo := _lugar - _inicio
	cao.rotation.y = atan2(rumo.x, rumo.z) if k < 1.0 else _frente
	cao.correndo = k < 1.0
	if k >= 1.0:
		fase = Fase.CONTANDO if falando() else Fase.CHEGANDO


func _mostrar(fala: String, botoes: Array) -> void:
	var caixa := passeio._conversa
	passeio._painel.custom_minimum_size.x = minf(560.0, get_viewport().get_visible_rect().size.x - 24.0)
	Tela._esvaziar(caixa)
	var alto := HBoxContainer.new()
	alto.add_child(Tela._imagem(preload("res://icones/baseado.svg"), 40))
	var nome := Loja._rotulo(quem.nome, 27, Tela.OURO)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alto.add_child(nome)
	var amizade := mini(passeio.jogo.progresso.salvos(quem.chave), CORACOES)
	for i in CORACOES:
		var c := Tela._imagem(preload("res://icones/coracao.svg"), 28)
		if i >= amizade:
			c.modulate = Color(0.28, 0.22, 0.42)
		alto.add_child(c)
	caixa.add_child(alto)
	var texto := Loja._rotulo(fala, 21, Color.WHITE)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caixa.add_child(texto)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	for par: Array in botoes:
		var b := Loja._botao(par[0], par[1])
		b.custom_minimum_size.y = 64
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if fila.get_child_count() == 0:
			passeio._verde(b)
		fila.add_child(b)
	caixa.add_child(fila)
	passeio._painel.show()
