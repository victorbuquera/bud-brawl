class_name Banquinho
extends Node
## O Bud senta num banco da cidade e fuma um. Fumar não mexe na hora: já
## sentado, quem joga escolhe à parte passar o tempo até o próximo pedaço do
## dia. Fica sentado até mandarem levantar.

enum Fase { FORA, SENTANDO, FUMANDO, SENTADO, PASSANDO, LEVANTANDO }

## Quanto à frente do meio do banco ele senta, para os joelhos passarem da beirada.
const AVANCA := 0.2
const PERTO := 0.95
const TROCA := 0.5
const FUMADA := 6.0
## Antes de acender ele bola um, rapidinho.
const BOLA := 1.5
## As opções aparecem logo que ele senta, sem esperar a fumada acabar.
const ACENDE := 0.4
## Quanto demora para a hora correr até o próximo pedaço do dia.
const PASSAGEM := 2.8
## Dentro da fumada, já bolado: quando ele traga e quando solta a fumaça.
const TRAGA := Vector2(0.0, 3.0)
const SOLTA := 3.7
## O isqueiro sobe, a chama fica acesa neste intervalo e a brasa pega no meio.
const CHAMA := Vector2(0.8, 1.75)
const PEGA := 1.25
const ANDAR: Array[Key] = [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_LEFT, KEY_DOWN, KEY_RIGHT]
const ATE: Array[String] = ["amanhecer", "a tarde", "a noite"]

var passeio: Passeio
var visita: Visita
var disco: DiscoVoador
## Quantos fumou desde que sentou.
var _seguidos := 0
## Quanto o Bud está fora do meio, para caber o vizinho.
var _aperto := Vector3.ZERO
var fase := Fase.FORA
var _t := 0.0
var _de := Vector3.ZERO
var _banco := Vector3.ZERO
var _frente := 0.0
var _hora := 0.0
var _falta := 0.0
var _soltou := false
var _acendeu := false
## Pediu mais um antes de acabar este: emenda no fim.
var _mais := false


func _init(de: Passeio) -> void:
	passeio = de
	visita = Visita.new(de)
	add_child(visita)
	disco = DiscoVoador.new(de)
	add_child(disco)


func ativo() -> bool:
	return fase != Fase.FORA


func fumando() -> bool:
	return fase == Fase.FUMANDO


func esperando() -> bool:
	return fase == Fase.SENTADO or (fase == Fase.FUMANDO and _t >= ACENDE)


## O banco ao alcance do Bud: o meio e se está de comprido.
## Sem nenhum perto, devolve um dicionário vazio.
func perto_de(onde: Vector2) -> Dictionary:
	for r in passeio.bairro.bancos:
		if r.grow(PERTO).has_point(onde):
			return { "meio": r.get_center(), "de_lado": r.size.y > r.size.x }
	return {}


func sentar() -> void:
	var j := passeio.jogo.jogador
	var banco := perto_de(j.plano())
	if ativo() or banco.is_empty():
		return
	passeio.jogo.controle.soltar()
	j.montar_no_skate(false)
	# Sentado as mãos ficam livres; a escolha gravada não muda.
	j.guardar(true)
	_de = j.position
	_banco = Vector3(banco.meio.x, 0, banco.meio.y)
	# O banco não tem encosto: no atravessado ele olha para a câmera.
	_frente = signf(_de.x - _banco.x + 0.001) * PI * 0.5 if banco.de_lado else 0.0
	j.sentar(true, false, true)
	_seguidos = 0
	_aperto = Vector3.ZERO
	# Ainda não há nada pronto na mão: vai bolar.
	j.tragar(0.0, { "enrolado": 0.0, "acesa": 0.0, "queimou": 0.0, "chama": 0.0 })
	_ir_para(Fase.SENTANDO)
	passeio.jogo.sons.tocar("pouso", 0.8, -4.0)


func fumar() -> void:
	if fase == Fase.FUMANDO:
		_mais = true
		passeio.jogo.sons.tocar("toque")
		return
	if fase != Fase.SENTADO and fase != Fase.SENTANDO:
		return
	_soltou = false
	_acendeu = false
	_mais = false
	_ir_para(Fase.FUMANDO)


func passar_o_tempo() -> void:
	if not esperando():
		return
	passeio.jogo.jogador.tragar(0.0)
	_hora = passeio.jogo.clima.hora
	_falta = passeio.jogo.clima.ate_o_proximo()
	_ir_para(Fase.PASSANDO)
	passeio.jogo.sons.tocar("toque")


func levantar() -> void:
	if esperando():
		passeio.jogo.jogador.tragar(0.0)
		passeio.jogo.jogador.sentar(false)
		visita.despedir()
		disco.terminar()
		_ir_para(Fase.LEVANTANDO)


## Sai na hora, para quando o passeio acaba.
func terminar() -> void:
	if ativo():
		passeio.jogo.jogador.position = _de
	visita.terminar()
	disco.terminar()
	fase = Fase.FORA
	passeio.jogo.jogador.sentar(false, true)


func _ir_para(nova: Fase) -> void:
	fase = nova
	_t = 0.0


func avancar(dt: float) -> void:
	visita.avancar(dt)
	_avancar_banco(dt)
	if fase in [Fase.FUMANDO, Fase.SENTADO, Fase.PASSANDO]:
		_aperto = _aperto.move_toward(visita.aperto(), dt * 1.2)
		passeio.jogo.jogador.position = _assento()
	disco.avancar(dt)


func _avancar_banco(dt: float) -> void:
	if not ativo():
		return
	_t += dt
	var j := passeio.jogo.jogador
	var clima := passeio.jogo.clima
	match fase:
		Fase.SENTANDO:
			var k := smoothstep(0.0, TROCA, _t)
			j.position = _de.lerp(_assento(), k)
			j.rotation.y = lerp_angle(j.rotation.y, _frente, 1.0 - exp(-14.0 * dt))
			# Espera o estilingue chegar às costas para pegar o isqueiro.
			if _t >= TROCA and not j.guardando():
				j.position = _assento()
				j.rotation.y = _frente
				fumar()
		Fase.FUMANDO:
			if _t < BOLA:
				j.tragar(0.0, {
					"bolando": smoothstep(0.0, 0.2, _t),
					"enrolado": smoothstep(0.2, BOLA - 0.3, _t),
					"isqueiro": 0.0, "chama": 0.0, "acesa": 0.0, "queimou": 0.0, "sopra": 0.0,
				})
				return
			var t := _t - BOLA
			j.tragar(smoothstep(TRAGA.x, 0.6, t) * (1.0 - smoothstep(TRAGA.y, 3.6, t)), {
				# As mãos vão direto da bolada para a boca, sem passar pelo joelho.
				"bolando": 1.0 - smoothstep(0.0, 0.45, t),
				"isqueiro": smoothstep(0.15, 0.75, t) * (1.0 - smoothstep(1.8, 2.3, t)),
				"chama": smoothstep(CHAMA.x, CHAMA.x + 0.08, t) * (1.0 - smoothstep(CHAMA.y - 0.08, CHAMA.y, t)),
				"acesa": smoothstep(PEGA, PEGA + 0.3, t),
				"queimou": smoothstep(PEGA, FUMADA, t) * 0.8,
				"sopra": smoothstep(3.3, SOLTA, t) * (1.0 - smoothstep(4.5, 5.2, t)),
			})
			if t > PEGA:
				passeio.jogo.progresso.avermelhar(dt / (FUMADA - PEGA))
			if t > CHAMA.x and not _acendeu:
				_acendeu = true
				passeio.jogo.sons.tocar("fogo", 1.7, -8.0)
				var banco := perto_de(Vector2(_banco.x, _banco.z))
				# Na vez do disco voador não chega ninguém.
				if _seguidos != DiscoVoador.SEGUIDOS - 1:
					visita.sortear(_banco, banco.get("de_lado", false), _frente)
			if t > SOLTA and not _soltou:
				_soltou = true
				passeio.jogo.sons.tocar("baforada", 1.2, -4.0)
				passeio._nuvens.baforar(j.boca(), j.global_basis.z.normalized())
			if t >= FUMADA:
				j.tragar(0.0)
				_ir_para(Fase.SENTADO)
				_seguidos += 1
				if _seguidos == DiscoVoador.SEGUIDOS:
					disco.comecar()
				if _mais:
					fumar()
		Fase.PASSANDO:
			clima.acertar(_hora + _falta * smoothstep(0.0, PASSAGEM, _t))
			if _t >= PASSAGEM:
				clima.acertar(_hora + _falta)
				_ir_para(Fase.SENTADO)
		Fase.LEVANTANDO:
			j.position = _assento().lerp(_de, smoothstep(0.0, TROCA, _t))
			if _t >= TROCA:
				j.position = _de
				j.guardar(passeio.jogo.progresso.cidade.sem_estilingue)
				fase = Fase.FORA


## Onde o Bud senta: um pouco à frente do meio, e de lado se veio visita.
func _assento() -> Vector3:
	return _banco + _aperto + Vector3(sin(_frente), 0, cos(_frente)) * AVANCA


func _unhandled_key_input(evento: InputEvent) -> void:
	if esperando() and evento.pressed and not evento.echo and evento.physical_keycode in ANDAR:
		levantar()
