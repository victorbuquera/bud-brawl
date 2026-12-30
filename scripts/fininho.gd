class_name Fininho
extends Arma
## A arma do Seda: um fininho afiado como espada. Três cortes em sequência,
## avanço, dois especiais de botão e, no máximo, os Mil Cortes.

const NIVEIS: Array[Dictionary] = [
	{ "intervalo": 0.95, "dano": 1.5, "alcance": 2.2, "texto": "" },
	{ "intervalo": 0.85, "dano": 1.8, "alcance": 2.4, "texto": "Passo de Fumaça.\nQuem fica parado é cinzeiro." },
	{ "intervalo": 0.8, "dano": 2.2, "alcance": 2.6, "texto": "Redemoinho.\nRoda a baiana." },
	{ "intervalo": 0.7, "dano": 2.8, "alcance": 2.9, "texto": "Queda da Brasa.\nOlha a cabeça." },
	{ "intervalo": 0.6, "dano": 3.5, "alcance": 3.2, "texto": "Mais comprido e mais afiado.\nBolado com capricho." },
]
const JEITOS := {
	1: "o terceiro golpe vira um avanço que atravessa a horda.",
	2: "botão do Redemoinho, um corte em toda a volta.",
	3: "botão da Queda da Brasa, um salto que finca o fininho no chão.",
}
## Parte do combo que cada um dos três golpes toma.
const PARTES: Array[float] = [0.27, 0.27, 0.46]
const ABERTURA := 1.2
const ABERTURA_LARGA := 1.9
const RECUO := 9.0
const AVANCO := 4.0
const LARGURA_DO_AVANCO := 1.2
## Nível, contado do zero, em que cada especial chega, e a recarga dele.
const NIVEL_DO_ESPECIAL: Array[int] = [2, 3]
const RECARGAS: Array[float] = [6.0, 10.0]
const SALTO := 7.0
const RAIO_DA_QUEDA := 3.2
const DURA_BRASA := 1.5
const ABATES_POR_MIL_CORTES := 40
const CORTES_DO_ZIGUE := 6
const CREME := Color(0.99, 0.96, 0.88, 0.8)
const BRASA := Color(1.0, 0.48, 0.18, 0.85)
const OURO := Color(1.0, 0.82, 0.25, 0.85)

enum Modo { LIVRE, AVANCO, QUEDA, ZIGUE }

## Segundos que faltam para o Redemoinho e a Queda.
var recargas: Array[float] = [0.0, 0.0]
var _modo := Modo.LIVRE
var _passo := 0
var _espera := 0.0
var _ultimo_corte := Vector2.ZERO
var _cortes_no_zigue := 0
var _proximo_zigue := -1
var _brasa := 0.0
var _toque_da_brasa := 0.0
var _onde_brasa := Vector2.ZERO
## Quanto tempo ainda fica na mão antes de voltar para as costas.
var _sacado := 0.0
var _riscando := 0.0
var _cortes := Cortes.new()
## Cortes seguidos, para o contador, e quanto falta para ele zerar.
var seguidos := 0
var _zera := 0.0
var _rumo_do_golpe := Vector2(0, 1)
var _caem := 0.0


func _init() -> void:
	add_child(_cortes)


func nome() -> String:
	return "Fininho"


func icone() -> Texture2D:
	return preload("res://icones/fininho.svg")


func apresentacao() -> String:
	return "Três cortes em sequência."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "A cada %d derrubados, Mil Cortes." % ABATES_POR_MIL_CORTES


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func desequipar() -> void:
	jogo.jogador.sacar_fininho(false)
	jogo.tela.cortes_seguidos(0)


func liberado(qual: int) -> bool:
	return nivel >= NIVEL_DO_ESPECIAL[qual]


## O botão de um especial foi apertado.
func pedir(qual: int) -> void:
	if not liberado(qual) or recargas[qual] > 0.0 or _modo != Modo.LIVRE:
		return
	recargas[qual] = RECARGAS[qual]
	if qual == 0:
		_redemoinho()
	else:
		_saltar()


func avancar(dt: float) -> void:
	for i in recargas.size():
		recargas[i] = maxf(0.0, recargas[i] - dt)
	_espera = maxf(0.0, _espera - dt)
	_queimar(dt)
	_fatiar_quem_caiu(dt)
	_zera -= dt
	if _zera <= 0.0 and seguidos > 0:
		seguidos = 0
		jogo.tela.cortes_seguidos(0)
	if not no_maximo() or _proximo_zigue < 0:
		_proximo_zigue = jogo.abates() + ABATES_POR_MIL_CORTES
	var parado := jogo.jogador.esquivando <= 0.0
	match _modo:
		Modo.AVANCO:
			if parado or jogo.jogador.plano().distance_to(_ultimo_corte) >= 1.8:
				_cortar_aqui()
			if parado:
				_modo = Modo.LIVRE
		Modo.QUEDA:
			if parado:
				_fincar()
		Modo.ZIGUE:
			if parado:
				_cortar_aqui()
				_proximo_do_zigue()
		_:
			# No PC, carregado, espera o clique; no celular vai sozinho.
			if no_maximo() and jogo.abates() >= _proximo_zigue and (jogo.tiro_automatico or jogo.controle.atirando):
				_proximo_zigue = jogo.abates() + ABATES_POR_MIL_CORTES
				_cortes_no_zigue = CORTES_DO_ZIGUE
				_proximo_do_zigue()
			elif _espera <= 0.0:
				_golpear()
	_mostrar(dt)


func _em_brasa() -> bool:
	return jogo.tem(Isqueiro) or jogo.tem(FolhaEmChamas)


## Para onde cortar; zero quando não é hora.
func _direcao(alcance: float) -> Vector2:
	var origem := jogo.jogador.plano()
	if jogo.tiro_automatico:
		var alvo: Variant = jogo.horda.mais_proximo(origem, alcance)
		return Vector2.ZERO if alvo == null else origem.direction_to(alvo)
	if not jogo.controle.atirando:
		return Vector2.ZERO
	return origem.direction_to(jogo.ponto_no_chao(jogo.controle.mira))


func _golpear() -> void:
	var dados := NIVEIS[nivel]
	var rumo := _direcao(dados.alcance + 1.0)
	if rumo == Vector2.ZERO:
		# Parou de atacar: o combo recomeça do primeiro corte.
		if _sacado <= 0.0:
			_passo = 0
		return
	var passo := _passo
	_passo = (_passo + 1) % PARTES.size()
	_espera = dados.intervalo * PARTES[passo]
	jogo.jogador.mirar(rumo)
	_rumo_do_golpe = rumo
	var centro := jogo.jogador.plano()
	if passo == 2 and nivel >= 1:
		_avancar_cortando(rumo)
	else:
		var largo := passo == 2
		var abertura := ABERTURA_LARGA if largo else ABERTURA
		var alcance: float = dados.alcance * (1.2 if largo else 1.0)
		_marcar(centro, rumo, alcance, abertura)
		var quantos := jogo.horda.golpear_cone(centro, rumo, alcance, abertura, dados.dano * (2.0 if largo else 1.0), _em_brasa(), RECUO if largo else RECUO * 0.4)
		jogo.efeitos.leque(centro, rumo, alcance, abertura * 0.9, Color(BRASA, 0.45) if largo else Color(CREME, 0.3))
		var gesto: GolpesDeEspada.Tipo = GolpesDeEspada.Tipo.PESADO if largo else GolpesDeEspada.Tipo.REVES if passo == 1 else GolpesDeEspada.Tipo.DIREITO
		_gesto(gesto, clampf(_espera * 1.15, 0.18, 0.42))
		jogo.sons.tocar("corte_forte" if largo else "corte_%d" % (passo + 1))
		_contar(quantos, largo)
	if passo == 2 and jogo.tem(Ventilador):
		_onda_de_corte(rumo)


## Combo com o Ventilador: o golpe largo manda o corte adiante.
func _onda_de_corte(rumo: Vector2) -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	jogo.horda.golpear_cone(centro, rumo, dados.alcance * 2.4, 0.35, dados.dano, _em_brasa(), RECUO)
	jogo.efeitos.leque(centro, rumo, dados.alcance * 2.4, 0.35, Color(0.8, 0.95, 1.0, 0.75))


func _avancar_cortando(rumo: Vector2) -> void:
	_modo = Modo.AVANCO
	jogo.jogador.arrancar(rumo, AVANCO)
	_gesto(GolpesDeEspada.Tipo.AVANCO, 0.3)
	jogo.sons.tocar("corte_forte", 1.25)
	_cortar_aqui()


## Um corte onde ele está agora, no meio de um avanço.
func _cortar_aqui() -> void:
	var dados := NIVEIS[nivel]
	_ultimo_corte = jogo.jogador.plano()
	_marcar(_ultimo_corte, Vector2.DOWN, LARGURA_DO_AVANCO, PI)
	_contar(jogo.horda.golpear_cone(_ultimo_corte, Vector2.DOWN, LARGURA_DO_AVANCO, PI, dados.dano * 1.6, _em_brasa(), RECUO * 0.5), false)
	jogo.fagulhas.estourar(Vector3(_ultimo_corte.x, 0.8, _ultimo_corte.y), 6, Fagulhas.POEIRA, 2.5, 0.2, 0.5)


func _redemoinho() -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	var raio: float = dados.alcance * 1.5
	_rumo_do_golpe = Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y))
	_marcar(centro, Vector2.DOWN, raio, PI)
	_contar(jogo.horda.golpear_cone(centro, Vector2.DOWN, raio, PI, dados.dano * 2.5, _em_brasa(), RECUO * 1.4), true)
	jogo.efeitos.onda(centro, raio, OURO)
	jogo.efeitos.onda(centro, raio * 0.65, CREME)
	jogo.fagulhas.estourar(Vector3(centro.x, 1.0, centro.y), 22, Fagulhas.BRILHO, 6.0, 0.15, 0.6)
	jogo.sons.tocar("giro_de_lamina")
	_gesto(GolpesDeEspada.Tipo.GIRO, 0.45)
	_espera = 0.3


func _saltar() -> void:
	var centro := jogo.jogador.plano()
	var alvo: Variant = jogo.horda.mais_proximo(centro, SALTO)
	# Clicando no próprio botão, o mouse não está apontando para lugar nenhum.
	if not jogo.tiro_automatico and not jogo.controle.area_golpes[1].has_point(jogo.controle.mira):
		alvo = jogo.ponto_no_chao(jogo.controle.mira)
	var onde: Vector2 = alvo if alvo != null else centro + Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y)) * 3.0
	var rumo := centro.direction_to(onde)
	if rumo == Vector2.ZERO:
		rumo = Vector2.DOWN
	_modo = Modo.QUEDA
	jogo.jogador.arrancar(rumo, clampf(centro.distance_to(onde), 0.5, SALTO), 2.0)
	_rumo_do_golpe = rumo
	_gesto(GolpesDeEspada.Tipo.ERGUE, 0.4)
	jogo.sons.tocar("corte_1", 0.6)


func _fincar() -> void:
	_modo = Modo.LIVRE
	var dados := NIVEIS[nivel]
	_onde_brasa = jogo.jogador.plano()
	_brasa = DURA_BRASA
	_toque_da_brasa = 0.3
	_marcar(_onde_brasa, Vector2.DOWN, RAIO_DA_QUEDA, PI)
	jogo.horda.explodir(_onde_brasa, RAIO_DA_QUEDA, dados.dano * 4.0, true)
	_gesto(GolpesDeEspada.Tipo.FINCA, 0.35)
	jogo.sons.tocar("corte_forte", 0.7)
	jogo.congelar(0.08)
	jogo.sacudir(1.0)
	jogo.efeitos.onda(_onde_brasa, RAIO_DA_QUEDA, BRASA)
	jogo.fagulhas.estourar(Vector3(_onde_brasa.x, 0.3, _onde_brasa.y), 30, Fagulhas.FOGO, 6.0, 0.2, 0.8)
	jogo.sons.tocar("pancada")
	_espera = 0.25


func _queimar(dt: float) -> void:
	if _brasa <= 0.0:
		return
	_brasa -= dt
	_toque_da_brasa -= dt
	if _toque_da_brasa > 0.0:
		return
	_toque_da_brasa += 0.3
	jogo.horda.explodir(_onde_brasa, 1.6, NIVEIS[nivel].dano * 0.4, true)
	jogo.fagulhas.estourar(Vector3(_onde_brasa.x, 0.2, _onde_brasa.y), 8, Fagulhas.FOGO, 2.0, 0.14, 0.5)


## Mil Cortes: um avanço atrás do outro, sempre no inimigo mais perto.
func _proximo_do_zigue() -> void:
	var centro := jogo.jogador.plano()
	var perto: Variant = jogo.horda.mais_proximo(centro + Vector2.from_angle(randf() * TAU) * 3.0, 6.0)
	if _cortes_no_zigue <= 0 or perto == null or centro.distance_squared_to(perto) < 0.01:
		_modo = Modo.LIVRE
		return
	_cortes_no_zigue -= 1
	_modo = Modo.ZIGUE
	var rumo := centro.direction_to(perto)
	jogo.jogador.arrancar(rumo, clampf(centro.distance_to(perto) + 0.5, 1.5, 6.0))
	_rumo_do_golpe = rumo
	jogo.efeitos.leque(centro, rumo, centro.distance_to(perto) + 0.5, 0.12, OURO)
	jogo.sons.tocar("corte_2", 1.2 + 0.08 * (CORTES_DO_ZIGUE - _cortes_no_zigue))
	_gesto(GolpesDeEspada.Tipo.REVES if _cortes_no_zigue % 2 else GolpesDeEspada.Tipo.DIREITO, 0.16)


func _gesto(tipo: int, dura: float) -> void:
	_sacado = maxf(0.9, dura + 0.4)
	_riscando = dura * 0.85
	jogo.jogador.sacar_fininho(true)
	jogo.jogador.golpear(tipo, dura)


## Risca quem está no alcance, antes de a horda levar o golpe.
func _marcar(centro: Vector2, rumo: Vector2, alcance: float, abertura: float) -> void:
	var feitos := 0
	for p: Vector2 in jogo.horda.posicoes():
		var d := p - centro
		if d.length_squared() > alcance * alcance or (abertura < PI and absf(rumo.angle_to(d)) > abertura):
			continue
		_cortes.riscar(p)
		feitos += 1
		if feitos >= 8:
			break


## Conta os cortes seguidos; o golpe forte que pega segura o tempo e sacode.
func _contar(quantos: int, forte: bool) -> void:
	_caem = 0.25
	if quantos <= 0:
		return
	seguidos += quantos
	_zera = 2.0
	jogo.tela.cortes_seguidos(seguidos)
	if forte:
		jogo.congelar(0.06)
		jogo.sacudir(0.6)


## Quem cai logo depois de um corte sai em duas metades.
func _fatiar_quem_caiu(dt: float) -> void:
	_caem -= dt
	if _caem <= 0.0 or jogo.quedas.is_empty():
		return
	var centro := jogo.jogador.plano()
	var feitos := 0
	for onde: Vector2 in jogo.quedas:
		if onde.distance_to(centro) > 8.0:
			continue
		var malha := jogo.salgadinho_em(onde)
		if malha == null:
			continue
		var rumo := centro.direction_to(onde)
		_cortes.fatiar(malha, Vector3(onde.x, 0.0, onde.y), rumo if rumo != Vector2.ZERO else _rumo_do_golpe)
		jogo.sons.tocar("fatiar")
		feitos += 1
		if feitos >= 6:
			break


## A lâmina vai na mão dele; aqui só se guarda o rastro e a hora de embainhar.
func _mostrar(dt: float) -> void:
	_sacado = maxf(0.0, _sacado - dt)
	_riscando = maxf(0.0, _riscando - dt)
	jogo.jogador.sacar_fininho(_sacado > 0.0)
	_cortes.cor = Color(1.0, 0.55, 0.2) if _em_brasa() else Color(0.7, 0.92, 1.0)
	if _riscando > 0.0:
		var fio := jogo.jogador.fio()
		_cortes.lamina(fio[0], fio[1])
	_cortes.avancar(dt, jogo.jogador.global_position)


## De pé, com o cabo na origem: uma folha chata de seda, com o fio de aço de um
## lado, a ponta em bisel e a brasa nela. A piteira segue lá, junto da guarda.
func malha_item() -> Mesh:
	return malha()


static func malha() -> ArrayMesh:
	var m := Malha.new()
	m.vara(Vector3(0, -0.24, 0), Vector3(0, 0.05, 0), 0.055, 0.055, 8, Color("3a2415"))
	for y: float in [-0.17, -0.08]:
		m.vara(Vector3(0, y, 0), Vector3(0, y + 0.035, 0), 0.062, 0.062, 8, Color("46c48a"))
	m.caixa(Vector3(0, 0.07, 0), Vector3(0.36, 0.06, 0.12), Color("46c48a"))
	m.vara(Vector3(0, 0.1, 0), Vector3(0, 0.34, 0), 0.06, 0.068, 8, Color("d9a860"))
	var corpo := PackedVector2Array([Vector2(-0.07, 0.34), Vector2(0.07, 0.34), Vector2(0.115, 1.42), Vector2(-0.12, 1.66)])
	m.prisma(corpo, -0.028, 0.028, Color("fbf6e6"), Color("cfc4a4"))
	# O fio: uma tira de aço claro que passa do papel e fecha em ponta.
	var fio := PackedVector2Array([Vector2(0.065, 0.36), Vector2(0.125, 0.4), Vector2(0.185, 1.5), Vector2(0.17, 1.94), Vector2(-0.12, 1.66), Vector2(0.11, 1.41)])
	m.prisma(fio, -0.012, 0.012, Color("e8fbff"), Color("8fb8cc"))
	m.vara(Vector3(-0.03, 0.4, 0.032), Vector3(0.05, 1.4, 0.032), 0.01, 0.012, 4, Color("d6c091"))
	m.bola(Vector3(0.155, 1.86, 0), Vector3(0.05, 0.08, 0.04), 8, 4, Color("ff7a2f"))
	m.bola(Vector3(0.158, 1.89, 0), Vector3(0.028, 0.04, 0.045), 6, 4, Color("ffd23f"))
	return m.pronta()
