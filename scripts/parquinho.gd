class_name Parquinho
extends Node3D
## Os brinquedos do Parquinho: escorregador, balanço, gangorra com o Caramelo e
## amarelinha. Aqui ficam as partes que se mexem; o resto é do Bairro. A pista
## de notas é do Ritmo, e quem salta além da gangorra conhece o Mestre.

enum Qual { ESCORREGADOR, BALANCO, GANGORRA, AMARELINHA }
enum Fase { FORA, SUBINDO, BRINCANDO, SAINDO, ENCONTRO }

const QUADRA := Vector3(10, 0, -10)
const CONVITES: Array[String] = ["Escorregar", "Balançar", "Brincar na gangorra", "Pular amarelinha"]
const POUCO := 0.5
const PULA := 0.55
## Do pé do Bud sentado até o assento.
const ASSENTO := 0.45

## Tudo a partir do meio da quadra. O escorregador: alto e fim da rampa.
const RAMPA_DE := Vector3(-2.2, 1.35, -2.35)
const RAMPA_ATE := Vector3(-2.2, 0.12, 0.1)
const DESCIDA := 1.05
## O pé da escada, atrás do brinquedo, e por onde se dá a volta até ela.
const ESCADA := Vector3(-2.2, 0, -3.72)
const VOLTA_POR := 1.2
const CORRIDA := 5.0
const ESCALADA := 0.95
const SENTA_EM := 0.4
const DEGRAUS := 2.5

## Onde a corrente prende e o tamanho dela.
const TRAVE := Vector3(1.8, 3.0, -2.4)
const LADO := 0.7
const CORRENTE := 2.44
## O balanço é um pêndulo: este peso dá o tempo do vaivém.
const PESO := 14.0
const BALANCO_MAXIMO := 1.2
## O que cada impulso soma na velocidade: fora de hora, bom e perfeito.
const IMPULSO: Array[float] = [0.05, 0.25, 0.38]
## Quanto o tempo do impulso é mais folgado que o da música.
const FOLGA_DO_IMPULSO := 1.7
## Queda dos pulinhos e do voo do balanço, que é mais solto.
const QUEDA := 14.0
const QUEDA_DO_VOO := 9.8
const SALTO_MAXIMO := 5.6
## Daqui em diante o salto passou por cima da gangorra.
const ALEM_DA_GANGORRA := 4.75
const CAMERA_LENTA := 0.4
const POUSO := 0.32

const PIVO := Vector3(1.6, 0.62, 1.9)
const PONTA := 1.4
const SOBE := 0.26
const CHAMA_O_CACHORRO := 0.9
## Batidas por segundo sem música.
const A_TOA := 0.95

const CASAS := 6
const PASSO := 0.6
const PRIMEIRA := Vector3(-2.5, 0, 3.7)
const PULINHO := 0.3
## Quanto tempo para escolher o pé: começa folgado e aperta.
const FOLGA := 1.4
const FOLGA_MINIMA := 0.5

## O jardim da música: o lado do Caramelo, a partir do pé da gangorra; o do Bud é
## o espelho. Atrás e dos lados, onde a pista de notas não tapa.
const CANTEIRO: Array[Vector2] = [Vector2(0.35, -1.0), Vector2(0.95, -1.35), Vector2(1.45, -0.85), Vector2(1.95, -1.3), Vector2(2.1, -0.6), Vector2(2.2, 0.15), Vector2(2.05, 0.85)]
const FOLHAS_SECAS: Array[Color] = [Color("8a6238"), Color("b98a4a")]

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
## Balanço: ângulo e velocidade de cada assento, e o impulso que falta gastar.
var _ang: Array[float] = [0.0, 0.0]
var _vel: Array[float] = [0.0, 0.0]
var _empurra := 0.0
## Tempo desde que passou pelo ponto mais baixo e se esta passagem, ou a
## próxima, já teve o seu impulso.
var _desde := 9.0
var _usou := true
var _usou_a_proxima := false
var _estica := 0.0
var _forca := 0.0
## O voo de quem sai: velocidade para cima, queda, duração e se já pousou.
var _sobe := 0.0
var _cai := QUEDA
var _voo := PULA
var _pousou := false
var _passou := false
var _ao_pousar := Callable()
## Gangorra: o embalo, de 0 a 1, e a batida em que ela está.
var _cao_de := Vector3.ZERO
var _embalo := 0.0
var _batida := 0.0
var _atraso := 0.0
var _rota := PackedVector3Array()
## O mundo responde à música: um lado do jardim para cada pista, quanto cada
## planta já cresceu, quem foi lançado e o tranco de quem errou.
var _jardim: Array[MeshInstance3D] = []
var _verde: Array[float] = [0.0, 0.0]
var _cresceu: Array[float] = []
var _lance: Array[float] = [0.0, 0.0]
var _tranco := 0.0
var _por_nota: Array[float] = [0.0, 0.0]
var ritmo: Ritmo
var mestre: Mestre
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
	for i in CANTEIRO.size() * 2:
		var v := Malha.new()
		Planta.muda(v, [4, 1, 6, 3, 5, 8, 7][i % CANTEIRO.size()])
		var onde := CANTEIRO[i % CANTEIRO.size()] * Vector2(-1.0 if i < CANTEIRO.size() else 1.0, 1.0)
		var planta := _peca(v, QUADRA + PIVO * Vector3(1, 0, 1) + Vector3(onde.x, 0, onde.y))
		planta.rotation.y = i * 2.4
		planta.hide()
		_jardim.append(planta)
		_cresceu.append(0.0)
	var p := Malha.new()
	p.bola(Vector3(0, 0.08, 0), Vector3(0.24, 0.14, 0.2), 7, 4, Bairro.ROXO)
	_pedra = _peca(p, QUADRA)
	_pedra.hide()
	ritmo = Ritmo.new(passeio.jogo.tela._tema, largar)
	passeio._camada.add_child(ritmo)
	ritmo.tocou.connect(_tocar_nota)
	ritmo.tocou_a_toa.connect(_tropecar.bind(0.45))
	ritmo.acabou.connect(_acabar_a_musica)
	mestre = Mestre.new(passeio)
	add_child(mestre)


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
			_tracar_a_volta()
		Qual.BALANCO:
			_lugar = 0 if _de.x < QUADRA.x + TRAVE.x else 1
			_empurra = 0.0
			_usou = true
			_usou_a_proxima = false
			_estica = 0.0
			_forca = 0.0
		Qual.GANGORRA:
			_batida = 0.0
			_atraso = 0.0
			_embalo = 0.2
			_chamar_o_cachorro()
		Qual.AMARELINHA:
			_casa = -1
			_rumo = 1
			_feitas = 0
			_para = _na_casa(-1)
			_jogar_a_pedra()
	j.sentar(qual == Qual.BALANCO or qual == Qual.GANGORRA)
	j._corpo.fuma = false
	passeio.jogo.sons.tocar("esquiva", 1.2, -5.0)


## O texto dos dois botões de quem está brincando; vazio esconde.
func botoes() -> Array[String]:
	if fase == Fase.ENCONTRO:
		return [mestre.botao(), ""]
	if fase != Fase.BRINCANDO:
		return ["", ""]
	match qual:
		Qual.BALANCO:
			return ["Dar impulso", "Saltar"]
		Qual.GANGORRA:
			if not ritmo.tocando:
				return ["Tocar a música", "Descer"]
		Qual.AMARELINHA:
			return ["Um pé", "Dois pés"]
	return ["", ""]


func agir() -> void:
	if fase == Fase.ENCONTRO:
		mestre.continuar()
	if fase != Fase.BRINCANDO:
		return
	match qual:
		Qual.BALANCO:
			_dar_impulso()
		Qual.GANGORRA:
			if not ritmo.tocando:
				passeio.jogo.sons.tocar("escolher")
				ritmo.comecar_musica()
				_limpar_o_jardim()
				# A tábua emenda no compasso da música sem dar tranco.
				_atraso = wrapf(_batida - ritmo.batida, -1.0, 1.0)
				_embalo = 0.2
				passeio.calar_aviso()
		Qual.AMARELINHA:
			_pisar(1)


func outro() -> void:
	if fase != Fase.BRINCANDO:
		return
	match qual:
		Qual.BALANCO:
			_saltar_do_balanco()
		Qual.GANGORRA:
			if not ritmo.tocando:
				_sair(QUADRA + PIVO + Vector3(-PONTA, -PIVO.y, 0.95))
		Qual.AMARELINHA:
			_pisar(2)


## O botão de voltar, ou andar.
func largar() -> void:
	if fase == Fase.ENCONTRO:
		mestre.sumir()
	if fase != Fase.BRINCANDO:
		return
	if ritmo.tocando:
		ritmo.terminar()
		passeio.jogo.sons.tocar("desistiu")
	elif qual == Qual.BALANCO or qual == Qual.GANGORRA:
		outro()
	elif qual == Qual.AMARELINHA:
		_acabar_a_amarelinha("Parou!")


## Sai na hora, para quando o passeio acaba.
func terminar() -> void:
	if ativo():
		passeio.jogo.jogador.position = Vector3(_de.x, 0, _de.z)
		_soltar_o_bud(true)
	fase = Fase.FORA
	_verde.fill(0.0)
	_cresceu.fill(0.0)
	for planta in _jardim:
		planta.hide()
	if mestre != null:
		mestre.guardar()


## A cena do Mestre toma o lugar dos avisos.
func em_cena() -> bool:
	return fase == Fase.ENCONTRO


func zoom() -> float:
	if fase == Fase.ENCONTRO:
		return 0.52
	return 0.8 if fase == Fase.SAINDO and _passou else Passeio.ZOOM_DA_PESCA


func _sair(ate: Vector3, alto := 0.5) -> void:
	_voar(ate, sqrt(2.0 * QUEDA * alto), QUEDA)


## Solta o Bud no ar com esta velocidade para cima; ele cai em `ate`.
func _voar(ate: Vector3, sobe: float, queda: float) -> void:
	var j := passeio.jogo.jogador
	var livre := passeio.jogo.horda.afastar(Vector2(ate.x, ate.z), Jogador.RAIO)
	_sai = Vector3(livre.x, 0, livre.y)
	_para = j.position
	_sobe = sobe
	_cai = queda
	_voo = (sobe + sqrt(maxf(0.0, sobe * sobe + 2.0 * queda * _para.y))) / queda
	_t = 0.0
	_pousou = false
	_passou = false
	_ao_pousar = Callable()
	fase = Fase.SAINDO
	ritmo.terminar()
	j.sentar(false)
	_limpar_pose()
	j._corpo.brinca.voa = 1.0


func _saindo(j: Jogador, dt: float) -> void:
	if _passou and not _pousou:
		# Em cima da gangorra o tempo quase para.
		var k := _t / _voo
		_t -= dt * (1.0 - lerpf(1.0, CAMERA_LENTA, smoothstep(0.1, 0.35, k) * (1.0 - smoothstep(0.75, 0.95, k))))
	var b := j._corpo.brinca
	j.rotation.x = lerp_angle(j.rotation.x, 0.0, 1.0 - exp(-7.0 * dt))
	if _t < _voo:
		var k := _t / _voo
		j.position = _para.lerp(_sai, k)
		j.position.y = _para.y + _sobe * _t - 0.5 * _cai * _t * _t
		# Recolhe as pernas no alto e estica para achar o chão.
		b.encolhe = sin(k * PI)
		return
	if not _pousou:
		_pousou = true
		j.position = _sai
		b.voa = 0.0
		b.encolhe = 0.0
		b.agacha = clampf((_cai * _voo - _sobe) / 6.0, 0.45, 1.0)
		passeio.jogo.sons.tocar("pisada_areia", 0.8, 3.0)
		_poeira(_sai, 18 if _passou else 12)
		if _ao_pousar.is_valid() and not _passou:
			_ao_pousar.call()
	j.rotation.x = 0.0
	if _t > _voo + POUSO * 0.45:
		b.agacha = 0.0
	if _t < _voo + POUSO:
		return
	if _passou:
		_encontrar_o_mestre()
	else:
		_soltar_o_bud()
		fase = Fase.FORA


func _soltar_o_bud(ja := false) -> void:
	var j := passeio.jogo.jogador
	j.position.y = 0.0
	j.rotation.x = 0.0
	j.levado = 0.0
	if ritmo != null:
		ritmo.terminar()
	j._sombra.transform = Transform3D.IDENTITY
	j.sentar(false, ja)
	j._corpo.fuma = true
	j.guardar(passeio.jogo.progresso.cidade.sem_estilingue)
	_limpar_pose()
	_pedra.hide()
	_cachorro().carona = false


func _limpar_pose() -> void:
	var b := passeio.jogo.jogador._corpo.brinca
	for nome: String in b:
		if b[nome] is float:
			b[nome] = 0.0


func avancar(dt: float) -> void:
	_idade += dt
	_mover_os_balancos(dt)
	if mestre != null:
		mestre.avancar(dt)
	_cuidar_do_jardim(dt)
	if not ativo():
		return
	var j := passeio.jogo.jogador
	# Com o menu aberto a música espera.
	if not (ritmo.tocando and passeio.jogo.menu_som.visible):
		_t += dt
		ritmo.avancar(dt)
	match fase:
		Fase.SUBINDO:
			_subir(j, dt)
		Fase.BRINCANDO:
			match qual:
				Qual.ESCORREGADOR:
					_escorregar(j, dt)
				Qual.BALANCO:
					_balancar(j, dt)
				Qual.GANGORRA:
					_gangorrar(j, dt)
				Qual.AMARELINHA:
					_amarelar(j)
		Fase.SAINDO:
			_saindo(j, dt)
		Fase.ENCONTRO:
			_conversar_com_o_mestre(j, dt)
	if j.position.y > 0.01 and ativo():
		j._sombra.global_transform = Transform3D(Basis(), Vector3(j.position.x, 0.02, j.position.z))


## Quem olha é a câmera: parada no brinquedo, sem ir e vir com o Bud.
func desvio(dt: float) -> Vector3:
	var alvo := passeio.jogo.jogador.position * Vector3(1, 0, 1)
	if fase != Fase.SAINDO:
		alvo = QUADRA + [Vector3(-2.2, 0, -0.9), Vector3(1.8, 0, 0.2), Vector3(1.6, 0, 1.9), Vector3(-2.3, 0, 2.0)][qual]
	if fase == Fase.ENCONTRO:
		alvo = mestre.position.lerp(alvo_do_bud(), 0.5) + Vector3(0, 0, 1.0)
	elif ritmo.tocando:
		# Sobe a gangorra na tela, para a pista caber embaixo.
		alvo.z += 2.3
	_olha = _olha.lerp(alvo, 1.0 - exp(-5.0 * dt))
	return _olha - passeio.jogo.jogador.position


func alvo_do_bud() -> Vector3:
	return passeio.jogo.jogador.position * Vector3(1, 0, 1)


func _poeira(onde: Vector3, quantas: int) -> void:
	passeio.jogo.fagulhas.estourar(onde + Vector3.UP * 0.1, quantas, Fagulhas.AREIA, 2.4, 0.15, 0.5, 8.0)


func _subir(j: Jogador, dt: float) -> void:
	if qual == Qual.ESCORREGADOR:
		_subir_a_escada(j, dt)
		return
	var k := clampf(_t / PULA, 0.0, 1.0)
	if qual == Qual.BALANCO:
		_para = _no_balanco(_ang[_lugar]).origin
		j.rotation.x = -_ang[_lugar] * k
	elif qual == Qual.GANGORRA:
		_para = _na_gangorra(-1.0).origin
		_trazer_o_cachorro(_t / CHAMA_O_CACHORRO)
	j.position = _de.lerp(_para, k) + Vector3.UP * 4.0 * k * (1.0 - k) * _alto
	var frente := [0.0, 0.0, PI * 0.5, PI][qual] as float
	j.rotation.y = lerp_angle(j.rotation.y, frente, 1.0 - exp(-12.0 * dt))
	_segurar(j, smoothstep(0.3, 1.0, k))
	if _t < (CHAMA_O_CACHORRO if qual == Qual.GANGORRA else PULA):
		return
	j.position = _para
	j.rotation.y = frente
	_t = 0.0
	fase = Fase.BRINCANDO
	passeio.jogo.sons.tocar("pouso", 0.9, -4.0)
	match qual:
		Qual.BALANCO:
			# Sentar já dá um embalinho.
			_vel[_lugar] += 0.45
			ritmo.comecar_solo()
			ritmo.embaixo = 172.0
			if not _ensinou.has(qual):
				_ensinou[qual] = true
				ritmo.explicar("Dê impulso quando a bolinha\nchegar no alvo!")
		Qual.GANGORRA:
			passeio.jogo.sons.tocar("latido")
			_ensinar("Toque a música com o Caramelo:\n" + ("lado esquerdo é você, lado direito é ele." if OS.has_feature("mobile") else "A é você, D é ele. As setas também valem."))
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
		Qual.BALANCO:
			b.maos = quanto
			b.mao = Vector3(0.44, 1.65, 0.1)
			b.pes = quanto
		Qual.GANGORRA:
			b.maos = quanto
			b.mao = Vector3(0.26, 1.28, 0.62)
			b.pes = quanto


# --- Escorregador

## Do lugar onde ele está até a escada, dando a volta por fora do brinquedo.
func _tracar_a_volta() -> void:
	_rota = PackedVector3Array([_de])
	var p := _de - QUADRA
	if p.z > ESCADA.z:
		var lado := RAMPA_DE.x + VOLTA_POR * (1.0 if p.x > RAMPA_DE.x else -1.0)
		if absf(p.x - RAMPA_DE.x) < VOLTA_POR:
			_rota.append(QUADRA + Vector3(lado, 0, p.z))
		_rota.append(QUADRA + Vector3(lado, 0, ESCADA.z + 0.35))
	_rota.append(QUADRA + ESCADA)


func _tamanho_da_rota() -> float:
	var soma := 0.0
	for i in range(1, _rota.size()):
		soma += _rota[i].distance_to(_rota[i - 1])
	return soma


func _subir_a_escada(j: Jogador, dt: float) -> void:
	var b := j._corpo.brinca
	var chega := _tamanho_da_rota() / CORRIDA
	if _t < chega:
		var falta := _t * CORRIDA
		for i in range(1, _rota.size()):
			var pedaco := _rota[i].distance_to(_rota[i - 1])
			if falta <= pedaco:
				j.position = _rota[i - 1].lerp(_rota[i], falta / maxf(pedaco, 0.001))
				var rumo := _rota[i] - _rota[i - 1]
				j.rotation.y = lerp_angle(j.rotation.y, atan2(rumo.x, rumo.z), 1.0 - exp(-14.0 * dt))
				break
			falta -= pedaco
		j.levado = CORRIDA
		return
	j.levado = 0.0
	j.rotation.y = lerp_angle(j.rotation.y, 0.0, 1.0 - exp(-14.0 * dt))
	var t := _t - chega
	var no_alto := QUADRA + ESCADA + Vector3(0, RAMPA_DE.y - 0.12, 0.05)
	if t < ESCALADA:
		var k := t / ESCALADA
		b.sobe = 1.0
		b.degrau = k * DEGRAUS
		j.position = (QUADRA + ESCADA).lerp(no_alto, smoothstep(0.0, 1.0, k) * 0.35 + k * 0.65)
		if floori(k * DEGRAUS * 2.0) != floori((t - dt) / ESCALADA * DEGRAUS * 2.0):
			passeio.jogo.sons.tocar("pisada_madeira", 1.3, -2.0)
		return
	# Passa pela borda e senta no começo da rampa.
	var k := clampf((t - ESCALADA) / SENTA_EM, 0.0, 1.0)
	b.sobe = 0.0
	if not j._corpo.sentado:
		j.sentar(true)
	j.position = no_alto.lerp(_para, smoothstep(0.0, 1.0, k)) + Vector3.UP * 4.0 * k * (1.0 - k) * 0.22
	_escorregando(j, 0.0, k)
	if k >= 1.0:
		_t = 0.0
		fase = Fase.BRINCANDO
		passeio.jogo.sons.tocar("esquiva", 0.6, 0.0)


## Onde vão mãos, pés e costas: nas bordas ao largar, para cima na descida.
func _escorregando(j: Jogador, k: float, quanto: float) -> void:
	var b := j._corpo.brinca
	var solta := smoothstep(0.12, 0.42, k)
	b.maos = quanto
	b.mao = Vector3(0.62, 1.02, 0.3).lerp(Vector3(0.66 + 0.08 * sin(_t * 17.0), 2.5, 0.15), solta)
	b.pes = quanto
	b.pe = Vector3(0.2, 0.62, 0.9).lerp(Vector3(0.26, 0.86, 0.98), solta)
	# Um empurrão para a frente, e o vento joga as costas para trás.
	b.deita = 0.4 * sin(clampf(k / 0.16, 0.0, 1.0) * PI) - 0.3 * solta * (1.0 - smoothstep(0.85, 1.0, k))


func _escorregar(j: Jogador, _dt: float) -> void:
	var u := clampf(_t / DESCIDA, 0.0, 1.0)
	# Larga devagar e vai ganhando velocidade.
	var k := u * u * 0.88 + u * 0.12
	var giro := atan2(RAMPA_DE.y - RAMPA_ATE.y, RAMPA_ATE.z - RAMPA_DE.z)
	j.rotation.x = giro * 0.75 * smoothstep(0.0, 0.22, k) * (1.0 - 0.6 * smoothstep(0.88, 1.0, k))
	var base := Basis(Vector3.RIGHT, j.rotation.x)
	j.position = QUADRA + RAMPA_DE.lerp(RAMPA_ATE, k) - base.y * ASSENTO
	_escorregando(j, k, 1.0)
	if u >= 1.0:
		passeio.jogo.sons.tocar("pouso", 1.1)
		_poeira(QUADRA + RAMPA_ATE, 16)
		# Sai voando com o embalo da rampa.
		_sair(QUADRA + RAMPA_ATE + Vector3(0, -RAMPA_ATE.y, 1.35), 0.42)


# --- Balanço

func _no_balanco(angulo: float) -> Transform3D:
	var base := Basis(Vector3.RIGHT, -angulo)
	return Transform3D(base, QUADRA + TRAVE + Vector3(LADO * (_lugar * 2 - 1), 0, 0) - base.y * (CORRENTE + ASSENTO - 0.04))


func _montado() -> bool:
	return ativo() and qual == Qual.BALANCO and fase == Fase.BRINCANDO


## Até onde o vaivém chega, em radianos, com a velocidade de agora.
func vaivem(i: int) -> float:
	return acos(clampf(cos(_ang[i]) - _vel[i] * _vel[i] * CORRENTE / (2.0 * PESO), -1.0, 1.0))


## Os dois balanços são pêndulos de verdade, com gente ou sem.
func _mover_os_balancos(dt: float) -> void:
	for i in _assentos.size():
		var meu := _montado() and i == _lugar
		var resta := minf(dt, 0.1)
		while resta > 0.0:
			var h := minf(resta, 1.0 / 120.0)
			resta -= h
			if meu and _empurra > 0.0:
				# O impulso entra aos poucos: é isso que tira o tranco.
				var agora := _empurra * (1.0 - exp(-7.0 * h))
				_empurra -= agora
				_vel[i] += agora * (1.0 if _vel[i] >= 0.0 else -1.0)
			var vento := 0.0 if meu else 0.1 * sin(_idade * 1.3 + i * 2.0)
			_vel[i] += (vento - PESO / CORRENTE * sin(_ang[i]) - _vel[i] * (0.03 if meu else 0.5)) * h
			if meu and absf(_ang[i]) < BALANCO_MAXIMO and vaivem(i) > BALANCO_MAXIMO:
				var cabe := 2.0 * PESO / CORRENTE * maxf(0.0, cos(_ang[i]) - cos(BALANCO_MAXIMO))
				_vel[i] = signf(_vel[i]) * sqrt(cabe)
			var antes := _ang[i]
			_ang[i] += _vel[i] * h
			if meu and absf(_ang[i]) > BALANCO_MAXIMO:
				# Chegou no limite: para um instante e a queda o traz de volta.
				_ang[i] = signf(_ang[i]) * BALANCO_MAXIMO
				_vel[i] = 0.0
			if meu:
				_desde += h
				if antes * _ang[i] <= 0.0 and antes != _ang[i]:
					_desde = 0.0
					_usou = _usou_a_proxima
					_usou_a_proxima = false
		_assentos[i].rotation.x = -_ang[i]


## Em quantos segundos ele passa embaixo nas próximas duas vezes.
func _passagens() -> Array[float]:
	var a := _ang[_lugar]
	var v := _vel[_lugar]
	var quando: Array[float] = []
	for i in 260:
		v -= PESO / CORRENTE * sin(a) / 60.0
		var antes := a
		a += v / 60.0
		if antes != 0.0 and antes * a <= 0.0:
			quando.append((i + antes / (antes - a)) / 60.0)
			if quando.size() == 2:
				break
	return quando


## Vale na hora em que o balanço passa embaixo, na ida e na volta.
func _dar_impulso() -> void:
	var passa := _passagens()
	var falta: float = passa[0] if not passa.is_empty() else 9.0
	var esta := _desde < falta
	if _usou if esta else _usou_a_proxima:
		return
	if esta:
		_usou = true
	else:
		_usou_a_proxima = true
	var nota := Ritmo.julgar(minf(_desde, falta) / FOLGA_DO_IMPULSO)
	_empurra += IMPULSO[2 if nota >= 1.0 else 1 if nota > 0.0 else 0]
	_forca = maxf(0.3, nota)
	ritmo.dizer(nota)
	passeio.jogo.sons.tocar("esquiva", 0.8 + vaivem(_lugar) * 0.5, -5.0 if nota > 0.0 else -12.0)
	if nota > 0.0:
		passeio.jogo.sons.tocar("gema", pow(2.0, Ritmo.MELODIA[ritmo.seguidas % 12] / 12.0), 4.0)


func _balancar(j: Jogador, dt: float) -> void:
	var a := _ang[_lugar]
	var longe := vaivem(_lugar)
	j.position = _no_balanco(a).origin
	j.rotation.x = -a
	# Na ida deita e estica as pernas; na volta senta e dobra, como quem toma embalo.
	var maior := 2.0 * sin(longe * 0.5) * sqrt(PESO / CORRENTE)
	var rumo := clampf(_vel[_lugar] / maxf(maior, 0.05), -1.0, 1.0) * clampf(longe * 1.6, 0.0, 1.0)
	_forca = maxf(0.0, _forca - dt * 2.2)
	_estica = lerpf(_estica, rumo * (1.0 + 0.35 * _forca), 1.0 - exp(-8.0 * dt))
	var b := j._corpo.brinca
	b.pe = Vector3(0.2, 0.3, 0.52).lerp(Vector3(0.2, 0.88, 1.0) if _estica > 0.0 else Vector3(0.2, 0.24, 0.12), minf(1.0, absf(_estica)))
	b.deita = -0.5 * _estica if _estica > 0.0 else -0.38 * _estica
	ritmo.chegam.clear()
	if not _usou and _desde < Ritmo.QUASE * FOLGA_DO_IMPULSO:
		ritmo.chegam.append(-_desde)
	elif not _usou:
		_usou = true
		ritmo.seguidas = 0
	var passa := _passagens()
	for i in passa.size():
		if i > 0 or not _usou_a_proxima:
			ritmo.chegam.append(passa[i])
	if longe > 1.0 and not _ensinou.has("alto"):
		_ensinou["alto"] = true
		ritmo.explicar("Altura boa! Salte quando\nele for para a frente.")


func _saltar_do_balanco() -> void:
	var j := passeio.jogo.jogador
	var a := _ang[_lugar]
	var v := _vel[_lugar] * CORRENTE
	var sobe := v * sin(a)
	var alto := maxf(0.0, j.position.y)
	var tempo := (sobe + sqrt(sobe * sobe + 2.0 * QUEDA_DO_VOO * alto)) / QUEDA_DO_VOO
	var de_onde := j.position.z - QUADRA.z - TRAVE.z
	var longe := clampf(de_onde + v * cos(a) * tempo, 0.7, SALTO_MAXIMO)
	var p := passeio.jogo.progresso
	# Em decímetros: número inteiro volta igual do arquivo.
	var marca := roundi(longe * 10.0)
	var recorde: bool = marca > p.cidade.recorde_balanco
	if recorde:
		p.cidade.recorde_balanco = marca
		p.gravar()
	# Nem parado ele cai em pé do nada: sempre dá um pulinho.
	_voar(QUADRA + TRAVE * Vector3(1, 0, 1) + Vector3(LADO * (_lugar * 2 - 1), 0, longe), maxf(sobe, 1.6), QUEDA_DO_VOO)
	_passou = longe >= ALEM_DA_GANGORRA
	_ao_pousar = _contar.bind("Salto de %s m!" % _metros(marca), "Seu recorde é %s m." % _metros(p.cidade.recorde_balanco), recorde)
	passeio.jogo.sons.tocar("esquiva", 1.3, 0.0)
	if _passou:
		passeio.jogo.sons.tocar("vento", 0.8)


# --- O segredo

## Quem passa por cima da gangorra é escolhido pela Ordem da Brisa.
func _encontrar_o_mestre() -> void:
	var p := passeio.jogo.progresso
	fase = Fase.ENCONTRO
	_t = 0.0
	mestre.surgir(alvo_do_bud() + Vector3(-2.1, 0, -0.35), p.cidade.ordem == 0)


func _conversar_com_o_mestre(j: Jogador, dt: float) -> void:
	# De lado para o Mestre, com o rosto virado para a câmera.
	j.rotation.y = lerp_angle(j.rotation.y, -PI * 0.32, 1.0 - exp(-8.0 * dt))
	if not mestre.foi_embora():
		return
	var p := passeio.jogo.progresso
	_soltar_o_bud()
	fase = Fase.FORA
	if p.cidade.ordem == 0:
		p.cidade.ordem = 1
		p.gravar()
		passeio.jogo.sons.tocar("conquista")
		passeio.jogo.fagulhas.estourar(j.position + Vector3.UP * 1.6, 24, Fagulhas.FESTA, 4.0, 0.13, 0.8, 8.0, 0.5)
		passeio.avisar("Segredo: a Ordem da Brisa!\nVocê foi escolhido.", Mestre.ICONE, 6.0)
	elif _ao_pousar.is_valid():
		_ao_pousar.call()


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


## A tábua, do lado do Bud no chão (batida par) ao do Caramelo (ímpar).
static func inclina(batida: float) -> float:
	return SOBE * sin(cos(batida * PI) * PI * 0.5)


## Quem está no alto descola do assento: 0 sentado, 1 no topo do pulo.
static func descola(batida: float, topo: float) -> float:
	var d := wrapf(batida - topo - 0.1, -1.0, 1.0) / 0.44
	return maxf(0.0, 1.0 - d * d)


func _gangorrar(j: Jogador, dt: float) -> void:
	var antes := _batida
	if ritmo.tocando:
		_atraso = lerpf(_atraso, 0.0, 1.0 - exp(-3.0 * dt))
		_batida = ritmo.batida + _atraso
	else:
		_batida += A_TOA * dt
		_embalo = move_toward(_embalo, 0.25, 0.25 * dt)
	for i in 2:
		_lance[i] = move_toward(_lance[i], 0.0, 1.3 * dt)
	_tranco = move_toward(_tranco, 0.0, 2.2 * dt)
	_tabua.rotation.z = inclina(_batida) + 0.09 * _tranco * sin(_idade * 42.0)
	var forca := _embalo * _embalo
	var no_ar := descola(_batida, 1.0)
	j.position = _na_gangorra(-1.0).origin + Vector3.UP * (0.42 * forca + 0.5 * _lance[0]) * no_ar
	j.rotation.x = -_tabua.rotation.z
	var b := j._corpo.brinca
	# Embaixo ele se encolhe para empurrar; no alto joga as costas para trás.
	b.deita = (0.1 + 0.3 * _embalo) * cos(_batida * PI) + 0.45 * _tranco * sin(_idade * 30.0)
	b.pe = Vector3(0.36, 0.09 + maxf(0.0, -j.position.y) / Boneco.ESCALA, 0.5 - 0.22 * _embalo * sin(_batida * PI))
	var pega := j._corpo.daqui(QUADRA + PIVO + Basis(Vector3.BACK, _tabua.rotation.z) * Vector3(-0.94, 0.52, 0.2))
	pega.x = absf(pega.x)
	# Com a música quente ele solta as mãos lá em cima.
	b.mao = pega.lerp(Vector3(0.7, 2.6, 0.1), smoothstep(0.7, 0.9, _embalo) * smoothstep(0.15, 0.7, no_ar))
	var c := _cachorro()
	var dele := descola(_batida, 0.0)
	c.position = _na_gangorra(1.0).origin + Vector3.UP * (0.8 * forca + 0.7 * _lance[1]) * dele
	c.rotation = Vector3(_tabua.rotation.z + 0.35 * forca * dele, -PI * 0.5, 0.4 * _tranco * sin(_idade * 34.0))
	if floori(_batida) != floori(antes):
		var do_bud := posmod(floori(_batida), 2) == 0
		passeio.jogo.sons.tocar("pouso", 0.8 if do_bud else 1.0, -7.0 if ritmo.tocando else -11.0)
		_poeira(QUADRA + PIVO * Vector3(1, 0, 1) + Vector3(-PONTA if do_bud else PONTA, 0, 0), 2 + int(5.0 * _embalo))


func _tocar_nota(pista: int, nota: float, tom: float) -> void:
	if nota <= 0.0:
		_embalo = maxf(0.15, _embalo - 0.22)
		_verde[pista] = maxf(0.0, ceilf(_verde[pista]) - 1.0)
		_tropecar(pista, 1.0)
		return
	_embalo = minf(1.0, _embalo + 0.07 * nota)
	# Quem bate no chão lança o outro, e o jardim do lado dele cresce.
	_lance[1 - pista] = nota
	_verde[pista] = minf(CANTEIRO.size(), _verde[pista] + nota * _por_nota[pista])
	passeio.jogo.sons.tocar("gema", tom, 7.0 if nota >= 1.0 else 3.0)
	var onde := _na_gangorra(-1.0 if pista == Ritmo.Lado.BUD else 1.0).origin + Vector3.UP * 1.2
	passeio.jogo.fagulhas.estourar(onde, 7 if nota >= 1.0 else 3, [Ritmo.CORES[pista], Color.WHITE] as Array[Color], 2.6, 0.12, 0.45)
	if ritmo.seguidas % 8 == 0:
		_cachorro().latir_de_alegria()


func _tropecar(pista: int, quanto: float) -> void:
	_tranco = maxf(_tranco, quanto)
	_lance.fill(0.0)
	passeio.jogo.sons.tocar("quique", 0.6, -6.0 + 6.0 * quanto)
	_poeira(QUADRA + PIVO * Vector3(1, 0, 1) + Vector3(PONTA * (pista * 2 - 1), 0, 0), int(8 * quanto))


## O jardim começa do zero a cada música e fica até o passeio acabar.
func _limpar_o_jardim() -> void:
	_verde.fill(0.0)
	_lance.fill(0.0)
	_tranco = 0.0
	# Com nove em cada dez notas o lado floresce inteiro.
	for lado in 2:
		_por_nota[lado] = CANTEIRO.size() / (0.9 * ritmo.quantas(lado))


func _cuidar_do_jardim(dt: float) -> void:
	for i in _jardim.size():
		var lado := i / CANTEIRO.size()
		var ate := clampf(_verde[lado] - i % CANTEIRO.size(), 0.0, 1.0)
		var antes := _cresceu[i]
		if antes == ate:
			continue
		var planta := _jardim[i]
		_cresceu[i] = move_toward(antes, ate, (4.0 if ate > antes else 2.5) * dt)
		var k := _cresceu[i]
		planta.visible = k > 0.0
		planta.scale = Vector3.ONE * maxf(0.01, 1.35 * k)
		# Murchando, ela tomba.
		planta.rotation.z = 1.2 * (1.0 - k) if ate < antes else 0.0
		if antes == 0.0:
			passeio.jogo.sons.tocar("brotar", 1.3, -6.0)
			passeio.jogo.fagulhas.estourar(planta.position + Vector3.UP * 0.3, 6, [Planta.CLARO, Ritmo.CORES[lado]] as Array[Color], 2.2, 0.11, 0.5)
		elif k < antes and antes == 1.0:
			passeio.jogo.fagulhas.estourar(planta.position + Vector3.UP * 0.6, 9, FOLHAS_SECAS, 2.2, 0.14, 0.8, 5.0)


func _acabar_a_musica() -> void:
	var quanto := ritmo.acerto()
	var maior := ritmo.maior
	ritmo.terminar()
	var p := passeio.jogo.progresso
	var recorde: bool = quanto > p.cidade.recorde_gangorra
	if recorde:
		p.cidade.recorde_gangorra = quanto
		p.gravar()
	var n := Ritmo.estrelas(quanto)
	_contar("%s %d%% das notas, %d seguidas." % [["Valeu a tentativa!", "Boa música!", "Show da dupla!"][n - 1], quanto, maior], "Seu recorde é %d%%." % p.cidade.recorde_gangorra, recorde)
	if n == 3:
		_cachorro().latir_de_alegria()
		for planta in _jardim:
			if planta.visible:
				passeio.jogo.fagulhas.estourar(planta.position + Vector3.UP * 0.8, 5, Fagulhas.FESTA, 3.0, 0.12, 0.8, 6.0)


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
	if fase == Fase.BRINCANDO and qual != Qual.AMARELINHA and not ritmo.tocando and evento.pressed and not evento.echo and evento.physical_keycode in Banquinho.ANDAR:
		largar()
