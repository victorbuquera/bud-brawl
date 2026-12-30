class_name Parquinho
extends Node3D
## Os brinquedos do Parquinho: escorregador, balanço, gangorra com o Caramelo e
## amarelinha. Aqui ficam as partes que se mexem; o resto é do Bairro.

enum Qual { ESCORREGADOR, BALANCO, GANGORRA, AMARELINHA }
enum Fase { FORA, SUBINDO, BRINCANDO, SAINDO }

const QUADRA := Vector3(10, 0, -10)
const CONVITES: Array[String] = ["Escorregar", "Balançar", "Brincar na gangorra", "Pular amarelinha"]
const POUCO := 0.5
const PULA := 0.55
## Do pé do Bud sentado até o assento.
const ASSENTO := 0.45

## Tudo a partir do meio da quadra. O escorregador: alto e fim da rampa.
const RAMPA_DE := Vector3(-2.2, 1.35, -2.35)
const RAMPA_ATE := Vector3(-2.2, 0.12, 0.1)
const DESCIDA := 0.95

## Onde a corrente prende e o tamanho dela.
const TRAVE := Vector3(1.8, 3.0, -2.4)
const LADO := 0.7
const CORRENTE := 2.44
const VAIVEM := 2.4
const BALANCO_MAXIMO := 1.0
const QUEDA := 14.0
const SALTO_MAXIMO := 3.6

const PIVO := Vector3(1.6, 0.62, 1.9)
const PONTA := 1.4
const SOBE := 0.26
const CHAMA_O_CACHORRO := 0.9

const CASAS := 6
const PASSO := 0.6
const PRIMEIRA := Vector3(-2.5, 0, 3.7)
const PULINHO := 0.3
## Quanto tempo para escolher o pé: começa folgado e aperta.
const FOLGA := 1.4
const FOLGA_MINIMA := 0.5

const CORES: Array[Color] = [Color("ffd23f"), Color("ff5d73"), Color("5fd0ff"), Color("7ed957")]
const ICONE := preload("res://icones/parquinho.svg")

var passeio: Passeio
var fase := Fase.FORA
var qual := Qual.ESCORREGADOR
var _t := 0.0
var _idade := 0.0
var _de := Vector3.ZERO
var _para := Vector3.ZERO
var _sai := Vector3.ZERO
var _alto := 0.5
var _olha := Vector3.ZERO
var _assentos: Array[MeshInstance3D] = []
var _tabua: MeshInstance3D
var _pedra: MeshInstance3D
var _lugar := 0
## Balanço: o tamanho do vaivém e em que ponto dele está.
var _vai := 0.0
var _volta := 0.0
## Gangorra: o embalo, de 0 a 1.
var _embalo := 0.0
var _cao_de := Vector3.ZERO
var _cao_giro := 0.0
var _subia := false
## Amarelinha.
var _casa := -1
var _rumo := 1
var _com_pedra := -1
var _feitas := 0
var _no_ar := false


func _init(de: Passeio) -> void:
	passeio = de


func ativo() -> bool:
	return fase != Fase.FORA


## Só no primeiro passeio, junto com o bairro.
func montar() -> void:
	for lado: float in [-1.0, 1.0]:
		var m := Malha.new()
		for x: float in [-0.32, 0.32]:
			m.vara(Vector3(x, 0, 0), Vector3(x, -CORRENTE, 0), 0.025, 0.025, 4, Bairro.METAL)
		m.caixa(Vector3(0, -CORRENTE, 0), Vector3(0.74, 0.08, 0.4), Bairro.VERMELHO if lado < 0.0 else Bairro.AZUL)
		_assentos.append(_peca(m, QUADRA + TRAVE + Vector3(lado * LADO, 0, 0)))
	var g := Malha.new()
	g.caixa(Vector3.ZERO, Vector3(3.3, 0.1, 0.36), Tela.OURO)
	for x: float in [-PONTA, PONTA]:
		g.caixa(Vector3(x, 0.1, 0), Vector3(0.42, 0.1, 0.42), Bairro.VERMELHO)
	for x: float in [-0.94, 0.94]:
		g.vara(Vector3(x, 0, 0), Vector3(x, 0.5, 0), 0.035, 0.035, 5, Bairro.METAL)
		g.vara(Vector3(x, 0.5, -0.3), Vector3(x, 0.5, 0.3), 0.04, 0.04, 5, Bairro.AZUL)
	_tabua = _peca(g, QUADRA + PIVO)
	_tabua.rotation.z = SOBE
	var p := Malha.new()
	p.bola(Vector3(0, 0.08, 0), Vector3(0.24, 0.14, 0.2), 7, 4, Bairro.ROXO)
	_pedra = _peca(p, QUADRA)
	_pedra.hide()


func _peca(m: Malha, onde: Vector3) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = m.pronta()
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.layers = 1 | Pecas.CAMADA_DO_MAPA
	no.position = onde
	add_child(no)
	return no


## O brinquedo ao alcance do Bud, ou -1.
func perto_de(onde: Vector2) -> int:
	var p := onde - Vector2(QUADRA.x, QUADRA.z)
	if Rect2(-3.3, 0.55, 1.6, 3.6).has_point(p):
		return Qual.AMARELINHA
	if Rect2(-2.75, -3.35, 1.1, 3.5).grow(0.9).has_point(p):
		return Qual.ESCORREGADOR
	if Rect2(0.6, -3.4, 2.4, 2.0).has_point(p):
		return Qual.BALANCO
	if Rect2(0.0, 1.7, 3.2, 0.4).grow(0.9).has_point(p):
		return Qual.GANGORRA
	return -1


func brincar(em_que: int) -> void:
	if ativo() or em_que < 0:
		return
	var j := passeio.jogo.jogador
	qual = em_que as Qual
	passeio.jogo.controle.soltar()
	j.montar_no_skate(false)
	j.guardar(true)
	_de = j.position
	_olha = _de
	_t = 0.0
	_alto = 0.5
	fase = Fase.SUBINDO
	match qual:
		Qual.ESCORREGADOR:
			_para = QUADRA + RAMPA_DE + Vector3(0, -ASSENTO, 0)
			_alto = 1.1
		Qual.BALANCO:
			_lugar = 0 if _de.x < QUADRA.x + TRAVE.x else 1
			_vai = 0.12
			_volta = 0.0
			_para = _no_balanco(0.0).origin
		Qual.GANGORRA:
			_para = _na_gangorra(-1.0).origin
			_embalo = 0.25
			_chamar_o_cachorro()
		Qual.AMARELINHA:
			_casa = -1
			_rumo = 1
			_feitas = 0
			_para = _na_casa(-1)
			_jogar_a_pedra()
	j.sentar(qual != Qual.AMARELINHA)
	j._corpo.fuma = false
	passeio.jogo.sons.tocar("esquiva", 1.2, -5.0)


## O texto dos dois botões de quem está brincando; vazio esconde.
func botoes() -> Array[String]:
	if fase != Fase.BRINCANDO:
		return ["", ""]
	match qual:
		Qual.BALANCO:
			return ["Dar impulso", "Saltar"]
		Qual.GANGORRA:
			return ["Dar impulso", "Descer"]
		Qual.AMARELINHA:
			return ["Um pé", "Dois pés"]
	return ["", ""]


func agir() -> void:
	if fase != Fase.BRINCANDO:
		return
	match qual:
		Qual.BALANCO:
			# Empurrar na hora em que ele vai para a frente rende mais.
			var a_favor := cos(_volta) > 0.0
			_vai = minf(BALANCO_MAXIMO, _vai + (0.17 if a_favor else 0.05))
			passeio.jogo.sons.tocar("esquiva", 0.8 + _vai * 0.5, -5.0 if a_favor else -12.0)
		Qual.GANGORRA:
			_embalo = minf(1.0, _embalo + 0.18)
			passeio.jogo.sons.tocar("esquiva", 0.8 + _embalo * 0.4, -7.0)
		Qual.AMARELINHA:
			_pisar(1)


func outro() -> void:
	if fase != Fase.BRINCANDO:
		return
	match qual:
		Qual.BALANCO:
			_saltar_do_balanco()
		Qual.GANGORRA:
			_sair(QUADRA + PIVO + Vector3(-PONTA, -PIVO.y, 0.95))
		Qual.AMARELINHA:
			_pisar(2)


## O botão de voltar, ou andar.
func largar() -> void:
	if fase != Fase.BRINCANDO:
		return
	if qual == Qual.BALANCO or qual == Qual.GANGORRA:
		outro()
	elif qual == Qual.AMARELINHA:
		_acabar_a_amarelinha("Parou!")


## Sai na hora, para quando o passeio acaba.
func terminar() -> void:
	if ativo():
		passeio.jogo.jogador.position = Vector3(_de.x, 0, _de.z)
		_soltar_o_bud(true)
	fase = Fase.FORA


func _sair(ate: Vector3, alto := 0.5) -> void:
	var livre := passeio.jogo.horda.afastar(Vector2(ate.x, ate.z), Jogador.RAIO)
	_sai = Vector3(livre.x, 0, livre.y)
	_para = passeio.jogo.jogador.position
	_alto = alto
	_t = 0.0
	fase = Fase.SAINDO
	passeio.jogo.jogador.sentar(false)
	_limpar_pose()


func _soltar_o_bud(ja := false) -> void:
	var j := passeio.jogo.jogador
	j.position.y = 0.0
	j.rotation.x = 0.0
	j._sombra.transform = Transform3D.IDENTITY
	j.sentar(false, ja)
	j._corpo.fuma = true
	j.guardar(passeio.jogo.progresso.cidade.sem_estilingue)
	_limpar_pose()
	_pedra.hide()
	_cachorro().carona = false


func _limpar_pose() -> void:
	for nome: String in ["maos", "pes", "um_pe", "abertos"]:
		passeio.jogo.jogador._corpo.brinca[nome] = 0.0


func avancar(dt: float) -> void:
	_idade += dt
	for i in _assentos.size():
		if not (ativo() and qual == Qual.BALANCO and i == _lugar and fase != Fase.SAINDO):
			# Vazio, o vento mexe um pouco; largado, vai parando.
			_assentos[i].rotation.x = lerpf(_assentos[i].rotation.x, 0.05 * sin(_idade * 1.3 + i * 2.0), 1.0 - exp(-1.5 * dt))
	if not ativo():
		return
	_t += dt
	var j := passeio.jogo.jogador
	match fase:
		Fase.SUBINDO:
			_subir(j, dt)
		Fase.BRINCANDO:
			match qual:
				Qual.ESCORREGADOR:
					_escorregar(j)
				Qual.BALANCO:
					_balancar(j, dt)
				Qual.GANGORRA:
					_gangorrar(j, dt)
				Qual.AMARELINHA:
					_amarelar(j)
		Fase.SAINDO:
			var k := clampf(_t / PULA, 0.0, 1.0)
			j.position = _para.lerp(_sai, k) + Vector3.UP * sin(k * PI) * _alto
			j.rotation.x = lerp_angle(j.rotation.x, 0.0, 1.0 - exp(-12.0 * dt))
			if _t >= PULA:
				j.position = _sai
				_soltar_o_bud()
				fase = Fase.FORA
				passeio.jogo.sons.tocar("pisada_areia", 0.8, 3.0)
				_poeira(_sai, 12)
	if j.position.y > 0.01 and ativo():
		j._sombra.global_transform = Transform3D(Basis(), Vector3(j.position.x, 0.02, j.position.z))


## Quem olha é a câmera: parada no brinquedo, sem ir e vir com o Bud.
func desvio(dt: float) -> Vector3:
	var alvo := passeio.jogo.jogador.position * Vector3(1, 0, 1)
	if fase != Fase.SAINDO:
		alvo = QUADRA + [Vector3(-2.2, 0, -0.6), Vector3(1.8, 0, -1.2), Vector3(1.6, 0, 1.9), Vector3(-2.3, 0, 2.0)][qual]
	_olha = _olha.lerp(alvo, 1.0 - exp(-5.0 * dt))
	return _olha - passeio.jogo.jogador.position


func _poeira(onde: Vector3, quantas: int) -> void:
	passeio.jogo.fagulhas.estourar(onde + Vector3.UP * 0.1, quantas, Fagulhas.AREIA, 2.4, 0.15, 0.5, 8.0)


func _subir(j: Jogador, dt: float) -> void:
	var k := clampf(_t / PULA, 0.0, 1.0)
	j.position = _de.lerp(_para, k) + Vector3.UP * sin(k * PI) * _alto
	var frente := [0.0, 0.0, PI * 0.5, PI][qual] as float
	j.rotation.y = lerp_angle(j.rotation.y, frente, 1.0 - exp(-12.0 * dt))
	_segurar(j, k)
	if qual == Qual.GANGORRA:
		_trazer_o_cachorro(_t / CHAMA_O_CACHORRO)
	if _t < (CHAMA_O_CACHORRO if qual == Qual.GANGORRA else PULA):
		return
	j.position = _para
	j.rotation.y = frente
	_t = 0.0
	fase = Fase.BRINCANDO
	passeio.jogo.sons.tocar("pouso", 0.9, -4.0)
	match qual:
		Qual.ESCORREGADOR:
			passeio.jogo.sons.tocar("esquiva", 0.6, 0.0)
		Qual.BALANCO:
			_ensinar("Dê impulso quando ele for para a frente.\nQuanto mais alto, mais longe o salto!")
		Qual.GANGORRA:
			_volta = PI * 0.5
			passeio.jogo.sons.tocar("latido")
		Qual.AMARELINHA:
			_ensinar("Casa sozinha: um pé. Casa dupla: dois pés.\nPule por cima da pedra!")


var _ensinou := {}

func _ensinar(texto: String) -> void:
	if not _ensinou.has(qual):
		_ensinou[qual] = true
		passeio.avisar(texto, ICONE, 5.0)


## Onde vão mãos e pés em cada brinquedo, no espaço do esqueleto.
func _segurar(j: Jogador, quanto: float) -> void:
	var b := j._corpo.brinca
	match qual:
		Qual.ESCORREGADOR:
			b.maos = quanto
			b.mao = Vector3(0.62, 1.05, 0.25)
			b.pes = quanto
			b.pe = Vector3(0.2, 0.72, 0.95)
		Qual.BALANCO:
			b.maos = quanto
			b.mao = Vector3(0.44, 1.65, 0.1)
			b.pes = quanto
		Qual.GANGORRA:
			b.maos = quanto
			b.mao = Vector3(0.26, 1.28, 0.62)
			b.pes = quanto


# --- Escorregador

func _escorregar(j: Jogador) -> void:
	var k := clampf(_t / DESCIDA, 0.0, 1.0)
	k = k * k * 0.75 + k * 0.25
	var giro := atan2(RAMPA_DE.y - RAMPA_ATE.y, RAMPA_ATE.z - RAMPA_DE.z)
	j.rotation.x = giro * 0.75 * smoothstep(0.0, 0.2, k)
	var base := Basis(Vector3.RIGHT, j.rotation.x)
	j.position = QUADRA + RAMPA_DE.lerp(RAMPA_ATE, k) - base.y * ASSENTO
	# No alto da pose os braços vão para cima: é a graça.
	j._corpo.brinca.mao = Vector3(0.62, 1.05, 0.25).lerp(Vector3(0.6, 2.5, 0.2), smoothstep(0.1, 0.35, k))
	if _t >= DESCIDA:
		passeio.jogo.sons.tocar("pouso", 1.1)
		_poeira(QUADRA + RAMPA_ATE, 14)
		_sair(QUADRA + RAMPA_ATE + Vector3(0, -RAMPA_ATE.y, 1.0), 0.35)


# --- Balanço

func _no_balanco(angulo: float) -> Transform3D:
	var base := Basis(Vector3.RIGHT, -angulo)
	return Transform3D(base, QUADRA + TRAVE + Vector3(LADO * (_lugar * 2 - 1), 0, 0) - base.y * (CORRENTE + ASSENTO - 0.04))


func _balancar(j: Jogador, dt: float) -> void:
	_volta = fmod(_volta + VAIVEM * dt, TAU)
	_vai = move_toward(_vai, 0.1, 0.035 * dt)
	var angulo := _vai * sin(_volta)
	_assentos[_lugar].rotation.x = -angulo
	j.position = _no_balanco(angulo).origin
	j.rotation.x = -angulo
	# As pernas esticam na ida e dobram na volta, como quem toma embalo.
	var estica := (0.5 + 0.5 * cos(_volta)) * clampf(_vai * 1.8, 0.0, 1.0)
	j._corpo.brinca.pe = Vector3(0.2, 0.12, 0.4).lerp(Vector3(0.2, 0.75, 0.95), estica)


func _saltar_do_balanco() -> void:
	var j := passeio.jogo.jogador
	var angulo := _vai * sin(_volta)
	var v := _vai * VAIVEM * CORRENTE * cos(_volta)
	var sobe := v * sin(angulo)
	var alto := maxf(0.0, j.position.y)
	var tempo := (sobe + sqrt(sobe * sobe + 2.0 * QUEDA * alto)) / QUEDA
	var longe := clampf(sin(angulo) * CORRENTE + v * cos(angulo) * tempo, 0.7, SALTO_MAXIMO)
	var p := passeio.jogo.progresso
	# Em decímetros: número inteiro volta igual do arquivo.
	var marca := roundi(longe * 10.0)
	var recorde: bool = marca > p.cidade.recorde_balanco
	if recorde:
		p.cidade.recorde_balanco = marca
		p.gravar()
	_sair(QUADRA + TRAVE * Vector3(1, 0, 1) + Vector3(LADO * (_lugar * 2 - 1), 0, longe), 0.4 + 0.5 * _vai)
	passeio.jogo.sons.tocar("esquiva", 1.3, 0.0)
	_contar("Salto de %s m!" % _metros(marca), "Seu recorde é %s m." % _metros(p.cidade.recorde_balanco), recorde)


func _metros(marca: int) -> String:
	return ("%.1f" % (marca / 10.0)).replace(".", ",")


func _contar(feito: String, resto: String, recorde: bool) -> void:
	passeio.avisar(feito + ("\nRecorde novo!" if recorde else "\n" + resto), ICONE, 3.5)
	if recorde:
		passeio.jogo.sons.tocar("conquista")
		passeio.jogo.fagulhas.estourar(passeio.jogo.jogador.position + Vector3.UP * 1.6, 24, Fagulhas.FESTA, 4.0, 0.13, 0.8, 8.0, 0.5)


# --- Gangorra

func _cachorro() -> Cachorro:
	return passeio.figurantes[0] as Cachorro


## A ponta da tábua e a inclinação: -1 é a do Bud, 1 a do Caramelo.
func _na_gangorra(lado: float) -> Transform3D:
	var base := Basis(Vector3.BACK, _tabua.rotation.z)
	return Transform3D(base, QUADRA + PIVO + base * Vector3(lado * PONTA, 0.15, 0) - Vector3.UP * (ASSENTO if lado < 0.0 else 0.0))


## Se estiver longe, ele aparece correndo pela beira da quadra.
func _chamar_o_cachorro() -> void:
	var c := _cachorro()
	c.subir_na_carona()
	if c.position.distance_to(QUADRA + PIVO) > 8.0:
		c.position = QUADRA + Vector3(7.5, 0, 2.2)
	_cao_de = c.position


func _trazer_o_cachorro(k: float) -> void:
	var c := _cachorro()
	k = clampf(k, 0.0, 1.0)
	var ate := _na_gangorra(1.0).origin
	c.position = _cao_de.lerp(ate, k)
	c.position.y = lerpf(0.0, ate.y, smoothstep(0.7, 1.0, k)) + 0.5 * sin(smoothstep(0.65, 1.0, k) * PI)
	var rumo := ate - _cao_de
	c.rotation.y = lerp_angle(atan2(rumo.x, rumo.z), -PI * 0.5, smoothstep(0.7, 1.0, k))
	c.correndo = k < 1.0


func _gangorrar(j: Jogador, dt: float) -> void:
	_embalo = move_toward(_embalo, 0.2, 0.05 * dt)
	_volta = fmod(_volta + lerpf(1.8, 4.6, _embalo) * dt, TAU)
	var inclina := SOBE * clampf(sin(_volta) * 1.25, -1.0, 1.0)
	_tabua.rotation.z = inclina
	j.position = _na_gangorra(-1.0).origin
	j.rotation.x = -inclina
	# Embaixo o joelho dobra, em cima a perna fica pendurada.
	j._corpo.brinca.pe = Vector3(0.36, 0.07 + maxf(0.0, -j.position.y) / Boneco.ESCALA, 0.5)
	var c := _cachorro()
	c.position = _na_gangorra(1.0).origin
	# Com muito embalo o Caramelo descola do assento lá em cima.
	c.position.y += 0.55 * smoothstep(0.55, 1.0, _embalo) * maxf(0.0, sin(_volta))
	c.rotation = Vector3(inclina, -PI * 0.5, 0)
	var subindo := cos(_volta) > 0.0
	if subindo != _subia:
		_subia = subindo
		passeio.jogo.sons.tocar("pouso", 0.8 if subindo else 0.95, -7.0)
		if subindo:
			_poeira(QUADRA + PIVO * Vector3(1, 0, 1) + Vector3(PONTA, 0, 0), 4)
		elif _embalo > 0.6:
			c.latir_de_alegria()


# --- Amarelinha

## -1 é o chão antes da primeira casa.
func _na_casa(i: int) -> Vector3:
	return QUADRA + PRIMEIRA + Vector3(0, 0, -i * PASSO)


func _pes_da_casa(i: int) -> int:
	return 1 if i % 2 == 0 else 2


## A próxima casa no rumo de agora, pulando a da pedra; fora da linha é o fim da ida ou da volta.
func _proxima() -> int:
	var i := _casa + _rumo
	return i + _rumo if i == _com_pedra else i


func _jogar_a_pedra() -> void:
	# Indo, o corpo do Bud esconde as casas logo à frente: a pedra cai mais longe.
	_com_pedra = randi_range(2, CASAS - 2) if _rumo > 0 else randi_range(1, CASAS - 3)
	_pedra.show()
	_pedra.position = _na_casa(_com_pedra) + Vector3(0.36 if _pes_da_casa(_com_pedra) == 2 else 0.0, 0.03, 0)


func folga() -> float:
	return maxf(FOLGA_MINIMA, FOLGA - 0.03 * _feitas)


func _pisar(pes: int) -> void:
	if _no_ar:
		return
	var i := _proxima()
	if _pes_da_casa(i) != pes:
		_acabar_a_amarelinha("Pé errado!")
		return
	var j := passeio.jogo.jogador
	_de = j.position
	_para = _na_casa(i)
	_casa = i
	_no_ar = true
	_t = 0.0
	j._corpo.brinca.um_pe = float(pes == 1)
	j._corpo.brinca.abertos = float(pes == 2)
	passeio.jogo.sons.tocar("esquiva", 1.5, -10.0)


func _amarelar(j: Jogador) -> void:
	j.rotation.y = lerp_angle(j.rotation.y, PI if _rumo > 0 else 0.0, 0.2)
	if not _no_ar:
		if _t > folga() and _feitas > 0:
			_acabar_a_amarelinha("Demorou!")
		return
	var k := clampf(_t / PULINHO, 0.0, 1.0)
	j.position = _de.lerp(_para, k) + Vector3.UP * sin(k * PI) * 0.45
	if k < 1.0:
		return
	j.position = _para
	_no_ar = false
	_t = 0.0
	_feitas += 1
	passeio.jogo.sons.tocar("gema", 0.8 + 0.06 * (_feitas % 12), 4.0)
	passeio.jogo.fagulhas.estourar(_para + Vector3.UP * 0.1, 5, [CORES[_feitas % CORES.size()]] as Array[Color], 2.0, 0.12, 0.4)
	if _casa == (CASAS - 1 if _rumo > 0 else 0):
		_rumo = -_rumo
		_jogar_a_pedra()


func _acabar_a_amarelinha(por_que: String) -> void:
	var p := passeio.jogo.progresso
	var recorde: bool = _feitas > p.cidade.recorde_amarelinha
	if recorde:
		p.cidade.recorde_amarelinha = _feitas
		p.gravar()
	else:
		passeio.jogo.sons.tocar("desistiu")
	_no_ar = false
	_sair(passeio.jogo.jogador.position * Vector3(1, 0, 1) + Vector3(0.9, 0, 0), 0.3)
	_contar("%s %d %s." % [por_que, _feitas, "casa" if _feitas == 1 else "casas"], "Seu recorde é %d." % p.cidade.recorde_amarelinha, recorde)


func _unhandled_key_input(evento: InputEvent) -> void:
	if fase == Fase.BRINCANDO and qual != Qual.AMARELINHA and evento.pressed and not evento.echo and evento.physical_keycode in Banquinho.ANDAR:
		largar()
