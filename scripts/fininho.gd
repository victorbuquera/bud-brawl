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
	1: "o avanço que atravessa a horda: no PC é o terceiro golpe, no celular um tranco do dedo.",
	2: "Redemoinho, um botão que corta em toda a volta.",
	3: "Queda da Brasa, um botão para pular e fincar a espada no chão.",
}
const CABO := Color8(38, 30, 30)
const PITEIRA := Color8(214, 176, 116)
const VERDE := Color8(54, 143, 79)
const PAPEL := Color8(222, 203, 160)
const EMENDA := Color8(196, 170, 124)
const FIO := Color8(255, 250, 232)
const CINZA := Color8(74, 66, 66)
const PONTA := Color8(245, 91, 23)
const MIOLO := Color8(255, 196, 74)
## O comprimento da espada em cada nível.
const TAMANHOS: Array[float] = [1.0, 1.1, 1.2, 1.35, 1.5]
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
## Cortes que enchem a barra dos Mil Cortes, no nível máximo.
const CORTES_PARA_ENCHER := 60
## No celular, o tempo entre dois avanços pelo tranco.
const RECARGA_DO_AVANCO := 2.5
const CORTES_DO_ZIGUE := 6
## O dano espera a lâmina chegar: a parte do gesto do golpe largo em que ela
## passa pela frente, os segundos do Redemoinho e quanto antes do chão a Queda finca.
const DESCE_EM := 0.3
const GIRA_EM := 0.12
const FINCA_ANTES := 0.09
const CREME := Color(0.99, 0.96, 0.88, 0.8)
const BRASA := Color(1.0, 0.48, 0.18, 0.85)
## Parado este tanto, ele sopra a brasa da ponta; e de novo a cada tantos segundos.
const QUIETO := 4.0
const ENTRE_SOPROS := 9.0
const DURA_SOPRO := 1.5
const DURA_FLOREIO := 0.6
const OURO := Color(1.0, 0.82, 0.25, 0.85)

enum Modo { LIVRE, AVANCO, QUEDA, ZIGUE }

## Segundos que faltam para o Redemoinho e a Queda.
var recargas: Array[float] = [0.0, 0.0]
var _modo := Modo.LIVRE
var _passo := 0
var _espera := 0.0
var _ultimo_corte := Vector2.ZERO
var _cortes_no_zigue := 0
var carga_de_cortes := 0
var _clicava := false
var _recarga_do_avanco := 0.0
var _brasa := 0.0
var _toque_da_brasa := 0.0
var _onde_brasa := Vector2.ZERO
## Quanto tempo ainda fica na mão antes de voltar para as costas.
var _sacado := 0.0
var _riscando := 0.0
var _cortes := Cortes.new()
static var _malha: ArrayMesh
## Cortes seguidos, para o contador, e quanto falta para ele zerar.
var seguidos := 0
var _zera := 0.0
var _rumo_do_golpe := Vector2(0, 1)
var _caem := 0.0
## O golpe armado que ainda não acertou, e o que falta para isso.
var _armado := Callable()
var _acerta_em := 0.0
var _fincando := false
var _quieto := 0.0
## O sopro em curso, e se o bafo dele já saiu.
var _soprando := 0.0
var _bafou := false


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
	return "Os cortes enchem a barra dos Mil Cortes."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func desequipar() -> void:
	_armado = Callable()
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


## Quanto da barra dos Mil Cortes já encheu, de 0 a 1.
func carga() -> float:
	return float(carga_de_cortes) / CORTES_PARA_ENCHER


## Toque novo no botão de ataque, ou clique novo no PC.
func soltar_mil_cortes() -> void:
	if not no_maximo() or carga() < 1.0 or _modo != Modo.LIVRE:
		return
	carga_de_cortes = 0
	_cortes_no_zigue = CORTES_DO_ZIGUE
	_proximo_do_zigue()


## O tranco do dedo, no celular: o Passo de Fumaça para onde ele foi.
func avancar_no_gesto(rumo: Vector2) -> void:
	if nivel < 1 or _modo != Modo.LIVRE or _recarga_do_avanco > 0.0 or rumo == Vector2.ZERO:
		return
	_recarga_do_avanco = RECARGA_DO_AVANCO
	_rumo_do_golpe = rumo
	jogo.jogador.mirar(rumo)
	_avancar_cortando(rumo)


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
	_recarga_do_avanco = maxf(0.0, _recarga_do_avanco - dt)
	if _armado.is_valid():
		_acerta_em -= dt
		if _acerta_em <= 0.0:
			var acerta := _armado
			_armado = Callable()
			acerta.call()
	var clicando := not jogo.tiro_automatico and jogo.controle.atirando
	if clicando and not _clicava:
		soltar_mil_cortes()
	_clicava = clicando
	_descansar(dt)
	var parado := jogo.jogador.esquivando <= 0.0
	match _modo:
		Modo.AVANCO:
			if parado or jogo.jogador.plano().distance_to(_ultimo_corte) >= 1.8:
				_cortar_aqui()
			if parado:
				_modo = Modo.LIVRE
		Modo.QUEDA:
			if not _fincando and jogo.jogador.esquivando <= FINCA_ANTES:
				_fincando = true
				_gesto(GolpesDeEspada.Tipo.FINCA, 0.35)
			if parado:
				_fincar()
		Modo.ZIGUE:
			if parado:
				_cortar_aqui()
				_proximo_do_zigue()
		_:
			if _espera <= 0.0:
				_golpear()
	_mostrar(dt)


func _em_brasa() -> bool:
	return jogo.tem(Isqueiro) or jogo.tem(FolhaEmChamas)


## Para onde cortar; zero quando não é hora.
func _direcao(alcance: float) -> Vector2:
	var origem := jogo.jogador.plano()
	if jogo.tiro_automatico:
		# No celular só corta com o botão segurado: no mais perto, ou à frente.
		if not jogo.controle.atacando:
			return Vector2.ZERO
		var alvo: Variant = jogo.horda.mais_proximo(origem, alcance)
		if alvo == null or origem.distance_squared_to(alvo) < 0.01:
			return Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y))
		return origem.direction_to(alvo)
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
	if passo == 2 and nivel >= 1 and not jogo.tiro_automatico:
		_avancar_cortando(rumo)
	else:
		var dura := clampf(_espera * 1.15, 0.18, 0.42)
		if passo == 2:
			_gesto(GolpesDeEspada.Tipo.PESADO, dura)
			_armar(_golpe_largo.bind(rumo), dura * DESCE_EM)
			return
		_marcar(centro, rumo, dados.alcance, ABERTURA)
		var quantos := jogo.horda.golpear_cone(centro, rumo, dados.alcance, ABERTURA, dados.dano, _em_brasa(), RECUO * 0.4)
		jogo.efeitos.leque(centro, rumo, dados.alcance, ABERTURA * 0.9, Color(CREME, 0.3))
		_gesto(GolpesDeEspada.Tipo.REVES if passo == 1 else GolpesDeEspada.Tipo.DIREITO, dura)
		jogo.sons.tocar("corte_%d" % (passo + 1))
		_contar(quantos, false)
	if passo == 2 and jogo.tem(Ventilador):
		_onda_de_corte(rumo)


func _armar(golpe: Callable, segundos: float) -> void:
	_armado = golpe
	_acerta_em = segundos


## O terceiro golpe, na hora em que a lâmina desce.
func _golpe_largo(rumo: Vector2) -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	var alcance: float = dados.alcance * 1.2
	_marcar(centro, rumo, alcance, ABERTURA_LARGA)
	var quantos := jogo.horda.golpear_cone(centro, rumo, alcance, ABERTURA_LARGA, dados.dano * 2.0, _em_brasa(), RECUO)
	jogo.efeitos.leque(centro, rumo, alcance, ABERTURA_LARGA * 0.9, Color(BRASA, 0.45))
	jogo.sons.tocar("corte_forte")
	_contar(quantos, true)
	if jogo.tem(Ventilador):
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
	_cortes.tufo(Vector3(_ultimo_corte.x, 0.45, _ultimo_corte.y), 1.1, 0.8)
	jogo.fagulhas.estourar(Vector3(_ultimo_corte.x, 1.0, _ultimo_corte.y), 5, Fagulhas.FOGO, 2.5, 0.1, 0.45)


func _redemoinho() -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	var raio: float = dados.alcance * 1.5
	_rumo_do_golpe = Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y))
	jogo.efeitos.onda(centro, raio, Color(BRASA, 0.6))
	jogo.efeitos.onda(centro, raio * 0.65, CREME)
	for i in 11:
		var lado := Vector2.from_angle(TAU * i / 11.0 + randf_range(-0.15, 0.15))
		var vai := lado.rotated(0.8) * randf_range(3.0, 4.5)
		_cortes.tufo(Vector3(centro.x + lado.x * 1.4, 0.45, centro.y + lado.y * 1.4), randf_range(0.8, 1.3), randf_range(0.5, 0.75), Vector3(vai.x, 0, vai.y))
	jogo.fagulhas.estourar(Vector3(centro.x, 1.0, centro.y), 16, Fagulhas.FOGO, 6.0, 0.13, 0.6)
	jogo.sons.tocar("giro_de_lamina")
	_gesto(GolpesDeEspada.Tipo.GIRO, 0.45)
	_armar(_cortar_em_volta, GIRA_EM)
	_espera = 0.3


## O dano do Redemoinho, com a lâmina já girando.
func _cortar_em_volta() -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	var raio: float = dados.alcance * 1.5
	_marcar(centro, Vector2.DOWN, raio, PI)
	_contar(jogo.horda.golpear_cone(centro, Vector2.DOWN, raio, PI, dados.dano * 2.5, _em_brasa(), RECUO * 1.4), true)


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
	_fincando = false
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
		# Quem segue atacando corta por cima do floreio, sem esperar.
		_gesto(GolpesDeEspada.Tipo.FLOREIO, DURA_FLOREIO)
		_sacado = DURA_FLOREIO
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
	# Um golpe novo desmancha o que ainda estava no alto.
	_armado = Callable()
	_soprando = 0.0
	_sacado = maxf(0.9, dura + 0.4)
	_riscando = dura * 0.85
	jogo.jogador.sacar_fininho(true)
	jogo.jogador.golpear(tipo, dura)


## Parado e sem atacar, ele cuida da brasa. Andar ou atacar interrompe na hora.
func _descansar(dt: float) -> void:
	var ocupado := jogo.jogador.direcao != Vector2.ZERO or _modo != Modo.LIVRE or _armado.is_valid() or jogo.controle.atacando or jogo.controle.atirando
	if ocupado:
		if _soprando > 0.0:
			_soprando = 0.0
			_sacado = 0.0
			jogo.jogador.golpear(GolpesDeEspada.Tipo.GUARDA, 0.2)
		_quieto = 0.0
		return
	_quieto += dt
	if _soprando > 0.0:
		_soprando -= dt
		if not _bafou and _soprando <= DURA_SOPRO * 0.52:
			_bafou = true
			var fio := jogo.jogador.fio()
			if not fio.is_empty():
				_cortes.tufo(fio[1], 0.4, 0.9)
				jogo.fagulhas.estourar(fio[1], 7, Fagulhas.FOGO, 1.6, 0.09, 0.6, 2.0)
	elif _quieto >= QUIETO:
		_quieto = QUIETO - ENTRE_SOPROS
		_gesto(GolpesDeEspada.Tipo.SOPRA, DURA_SOPRO)
		_riscando = 0.0
		_sacado = DURA_SOPRO
		_soprando = DURA_SOPRO
		_bafou = false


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
	if no_maximo() and _modo != Modo.ZIGUE:
		carga_de_cortes = mini(carga_de_cortes + quantos, CORTES_PARA_ENCHER)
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
	jogo.jogador.crescer_espada(TAMANHOS[nivel])
	jogo.jogador.sacar_fininho(_sacado > 0.0)
	_cortes.acesa = _em_brasa()
	if _riscando > 0.0:
		var fio := jogo.jogador.fio()
		if not fio.is_empty():
			_cortes.lamina(fio[0], fio[1])
	_cortes.avancar(dt, jogo.jogador.global_position)


## De pé, com o cabo na origem, no tamanho da mão do boneco.
func malha_item() -> Mesh:
	return malha()


## A espada, de pé, com o cabo na origem e o fio para -x: lâmina de papel
## bolado, achatada e com gume, e a brasa comendo a ponta em diagonal.
static func malha() -> ArrayMesh:
	if _malha != null:
		return _malha
	var m := Malha.new()
	# Cabo de piteira, com a fita trançada, e a guarda.
	m.vara(Vector3(0, -0.42, 0), Vector3(0, 0.05, 0), 0.055, 0.06, 8, CABO)
	for i in 5:
		m.vara(Vector3(0, -0.36 + 0.085 * i, 0), Vector3(0, -0.325 + 0.085 * i, 0), 0.068, 0.068, 8, VERDE)
	m.vara(Vector3(0, -0.47, 0), Vector3(0, -0.41, 0), 0.075, 0.075, 8, PITEIRA)
	m.caixa(Vector3(0, 0.07, 0), Vector3(0.36, 0.05, 0.16), VERDE)
	m.caixa(Vector3(0, 0.12, 0), Vector3(0.27, 0.06, 0.11), CABO)
	const PASSOS := 14
	for i in PASSOS:
		var a := _fatia(i / float(PASSOS))
		var b := _fatia((i + 1) / float(PASSOS))
		var meio := (i + 0.5) / PASSOS
		var papel := PAPEL if i % 4 != 2 else EMENDA
		var gume := FIO
		if meio > 0.86:
			papel = PONTA
			gume = MIOLO
		elif meio > 0.78:
			papel = CINZA
			gume = PONTA
		for z: float in [1.0, -1.0]:
			var v := func(f: Array, n: int) -> Vector3: return Vector3(f[n].x, f[n].y, f[n].z * z)
			# Gume, chanfro e dorso; as emendas do papel sobem em diagonal.
			m.quadro(v.call(a, 0), v.call(a, 1), v.call(b, 1), v.call(b, 0), Vector3(-0.3, 0, z), gume)
			m.quadro(v.call(a, 1), v.call(a, 2), v.call(b, 2), v.call(b, 1), Vector3(-0.1, 0, z), papel.lightened(0.12))
			m.quadro(v.call(a, 2), v.call(a, 3), v.call(b, 3), v.call(b, 2), Vector3(0.1, 0, z), papel.darkened(0.12))
		m.quadro(a[3], b[3], Vector3(b[3].x, b[3].y, -b[3].z), Vector3(a[3].x, a[3].y, -a[3].z), Vector3.RIGHT, papel.darkened(0.3))
	_malha = m.pronta()
	return _malha


## Um corte da lâmina em `t`, de 0 na guarda a 1 na ponta: gume, chanfro, meio e dorso.
static func _fatia(t: float) -> Array[Vector3]:
	var y := lerpf(0.14, 1.78, t)
	var curva := 0.2 * t * t
	# Na ponta, o gume sobe em diagonal até encontrar o dorso.
	var fecha := smoothstep(0.8, 1.0, t)
	var dorso := 0.09 + curva
	var gume := lerpf(-0.17 + curva * 0.8, dorso - 0.005, fecha)
	var grossa := 0.05 * (1.0 - 0.9 * fecha)
	return [Vector3(gume, y - 0.02, 0.0), Vector3(lerpf(gume, dorso, 0.3), y, grossa * 0.55), Vector3(lerpf(gume, dorso, 0.62), y + 0.03 * (1.0 - fecha), grossa), Vector3(dorso, y + 0.05 * (1.0 - fecha), grossa * 0.6)]
