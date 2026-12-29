class_name Especiais
extends Node3D
## O que distingue os inimigos que vale derrubar primeiro. O Cozinheiro frita
## mais inimigos sem parar; o Escudeiro protege quem está perto dele; o Boleto
## leva ouro se vencer; a Boca Seca dá sede e murcha as armas de planta.

const COZINHEIRO := 1
const ESCUDEIRO := 2
const BOLETO := 3
const BOCA_SECA := 4
const ORDEM: Array[int] = [COZINHEIRO, BOLETO, ESCUDEIRO, BOCA_SECA]
const PRIMEIRO := 40.0
const INTERVALO := 26.0
const MAXIMO := 3
const FATOR_VIDA := 9.0
## Igual ao RAIO_ESCUDO do C++.
const RAIO_ESCUDO := 4.0
const RAIO_SEDE := 4.2
const PARA_TER_SEDE := 1.2
const DURA_SEDE := 14.0
const FOLGA_DEPOIS_DE_BEBER := 5.0
const LERDEZA_DA_SEDE := 0.68
const MURCHA := 0.6
## Parte do ouro que cada vencimento leva, e o prêmio por derrubar o boleto.
const JUROS := 0.2
const JUROS_MAXIMO := 40
const PREMIO_BOLETO := 15

var jogo: Principal
var _proximo := PRIMEIRO
var _vindos := 0
var _idade := 0.0
var _enfeites := {}
var _aneis: Array[MeshInstance3D] = []
var _aneis_secos: Array[MeshInstance3D] = []
var _prazos: Array[Label3D] = []
var _cobrado := 0
## Segundos de sede que restam, e quanto tempo já passou perto de uma Boca Seca.
var sede := 0.0
var _secando := 0.0
var _tem_seca := false


func _ready() -> void:
	var material := Malha.material()
	for par: Array in [[COZINHEIRO, _chapeu()], [ESCUDEIRO, _panela()]]:
		_enfeites[par[0]] = []
		for i in MAXIMO:
			_enfeites[par[0]].append(_peca(par[1], material))
	for i in MAXIMO:
		_aneis.append(_peca(_anel(RAIO_ESCUDO, Color("5fe3ff")), material))
		_aneis_secos.append(_peca(_anel(RAIO_SEDE, Color("e0a566")), material))
		var prazo := Label3D.new()
		prazo.font = jogo.tela.marcas.fonte
		prazo.font_size = 72
		prazo.outline_size = 26
		prazo.pixel_size = 0.0085
		prazo.outline_modulate = Tela.ESCURO
		prazo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		prazo.no_depth_test = true
		prazo.visible = false
		add_child(prazo)
		_prazos.append(prazo)


static func _anel(raio: float, cor: Color) -> ArrayMesh:
	var anel := Malha.new()
	for i in 24:
		var a := Vector3(cos(TAU * i / 24), 0, sin(TAU * i / 24))
		var b := Vector3(cos(TAU * (i + 1) / 24), 0, sin(TAU * (i + 1) / 24))
		anel.quadro(a * raio, b * raio, b * (raio - 0.12), a * (raio - 0.12), Vector3.UP, cor)
	return anel.pronta()


func _peca(malha: Mesh, material: Material) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.visible = false
	add_child(no)
	return no


func limpar() -> void:
	_proximo = PRIMEIRO
	_vindos = 0
	_cobrado = 0
	sede = 0.0
	_secando = 0.0
	_tem_seca = false
	jogo.jogador.folego = 1.0
	mostrar(0.0)


func avancar(dt: float) -> void:
	_cuidar_da_sede(dt)
	_proximo -= dt
	if _proximo > 0.0:
		return
	_proximo = INTERVALO
	if jogo.horda.especiais().size() < MAXIMO:
		chamar(ORDEM[_vindos % ORDEM.size()])


func chamar(papel: int) -> void:
	_vindos += 1
	jogo.horda.soltar_especial(jogo.ponto_livre(9.0, 11.0), papel, FATOR_VIDA * Principal.vida_do_inimigo(jogo.nivel))
	jogo.sons.tocar("chefe", 1.5)
	match papel:
		COZINHEIRO:
			jogo.avisar("Cozinheiro na área!\nDerrube antes que frite mais.", 3.0, preload("res://icones/cozinheiro.svg"), Tela.PERIGO)
		ESCUDEIRO:
			jogo.avisar("Escudeiro na área!\nEle protege quem está perto.", 3.0, preload("res://icones/escudeiro.svg"), Tela.PERIGO)
		BOLETO:
			jogo.avisar("Chegou boleto!\nAcabe com ele antes de vencer.", 3.0, preload("res://icones/boleto.svg"), Tela.PERIGO)
		BOCA_SECA:
			jogo.avisar("Boca Seca na área!\nPerto dela dá sede e planta murcha.", 3.5, preload("res://icones/boca_seca.svg"), Tela.PERIGO)


## Quanto rende o tempo de cada arma: com a Boca Seca viva, planta murcha.
func rega(arma: Arma) -> float:
	return MURCHA if _tem_seca and (arma is Sementes or arma is Vaso or arma is Trepadeira or arma is Regador or arma is Polen) else 1.0


func beber() -> void:
	sede = 0.0
	_secando = -FOLGA_DEPOIS_DE_BEBER
	jogo.jogador.folego = 1.0


func _cuidar_da_sede(dt: float) -> void:
	var perto := false
	_tem_seca = false
	for e in jogo.horda.especiais():
		if int(e.z) == BOCA_SECA:
			_tem_seca = true
			perto = perto or jogo.jogador.plano().distance_to(Vector2(e.x, e.y)) < RAIO_SEDE
	if jogo.clima.tipo == Clima.Tipo.CHUVA:
		beber()
		return
	_secando = move_toward(_secando, PARA_TER_SEDE if perto or _secando < 0.0 else 0.0, dt)
	if perto and _secando >= PARA_TER_SEDE and sede <= 0.0:
		_dar_sede()
	sede = maxf(0.0, sede - dt)
	jogo.jogador.folego = LERDEZA_DA_SEDE if sede > 0.0 else 1.0


func _dar_sede() -> void:
	sede = DURA_SEDE
	jogo.sons.tocar("desistiu")
	jogo.avisar("Que sede! Ache água\npara voltar a correr.", 3.0, preload("res://icones/agua.svg"), Tela.AZUL)
	if not jogo.itens_chao.any(func(i: ItemChao) -> bool: return i.tipo == ItemChao.Tipo.AGUA):
		jogo.soltar_item(ItemChao.Tipo.AGUA, jogo.ponto_livre(4.0, 5.5))


## Só cobra o ouro que ainda não foi para a loja.
func _cobrar(onde: Vector2) -> void:
	var tem := jogo.ouro_na_mao()
	var juros := mini(JUROS_MAXIMO, maxi(mini(5, tem), int(tem * JUROS)))
	jogo.horda.gastar_ouro(juros)
	_cobrado += juros
	jogo.sons.tocar("desistiu")
	jogo.efeitos.onda(onde, 3.0, Color(1.0, 0.2, 0.25, 0.8))
	jogo.fagulhas.estourar(jogo.jogador.position + Vector3.UP, mini(16, juros), Fagulhas.OURO, 5.0, 0.18, 0.7)
	jogo.avisar("O boleto venceu! %sDerrube para reaver." % ("-%d de ouro.\n" % juros if juros > 0 else "\n"), 3.0, preload("res://icones/boleto.svg"), Tela.PERIGO)


func _pagar(onde: Vector2) -> void:
	var valor := _cobrado + PREMIO_BOLETO
	_cobrado = 0
	for i in 5:
		jogo.horda.soltar_ouro(onde + Vector2.from_angle(TAU * i / 5) * 1.2, valor / 5 + int(i < valor % 5))
	jogo.sons.tocar("caixa")
	jogo.avisar("Boleto rasgado! +%d de ouro" % valor, 2.5, preload("res://icones/ouro.svg"), Tela.OURO)


func mostrar(dt: float) -> void:
	_idade += dt
	for onde in jogo.horda.tirar_frituras():
		jogo.sons.tocar("fritar")
		jogo.efeitos.onda(onde, 2.2, Color(1.0, 0.6, 0.15, 0.7))
		jogo.fagulhas.estourar(Vector3(onde.x, 1.2, onde.y), 14, Fagulhas.MIGALHAS, 4.5, 0.18, 0.7)
	for onde in jogo.horda.tirar_vencidos():
		_cobrar(onde)
	for queda in jogo.horda.tirar_quedas_especiais():
		var onde := Vector2(queda.x, queda.y)
		if int(queda.z) == BOLETO:
			_pagar(onde)
		elif int(queda.z) == BOCA_SECA:
			jogo.soltar_item(ItemChao.Tipo.AGUA, onde)
		jogo.sons.tocar("explosao", 1.2)
		jogo.fagulhas.estourar(Vector3(onde.x, 1.2, onde.y), 24, Fagulhas.FESTA, 6.0, 0.2, 0.8)
	var usados := { COZINHEIRO: 0, ESCUDEIRO: 0, BOLETO: 0, BOCA_SECA: 0 }
	var relogios := jogo.horda.relogios_especiais()
	var vez := -1
	for e in jogo.horda.especiais():
		vez += 1
		var papel := int(e.z)
		if usados[papel] >= MAXIMO:
			continue
		var onde := Vector3(e.x, 0, e.y)
		if papel == BOLETO:
			_mostrar_prazo(_prazos[usados[papel]], onde, relogios[vez])
		elif papel == BOCA_SECA:
			_aneis_secos[usados[papel]].visible = true
			_aneis_secos[usados[papel]].position = onde + Vector3.UP * (0.07 + 0.03 * sin(_idade * 3.0))
		if papel >= BOLETO:
			usados[papel] += 1
			continue
		var no: MeshInstance3D = _enfeites[papel][usados[papel]]
		no.visible = true
		# O salgadinho é inclinado para trás, então o topo fica atrás do pé.
		var para := onde.direction_to(jogo.jogador.position)
		no.position = onde - para * 0.75 + Vector3.UP * (1.8 + absf(sin(_idade * 9.0)) * 0.15)
		no.rotation = Vector3(-0.35, atan2(para.x, para.z), sin(_idade * 5.0) * 0.08)
		if papel == ESCUDEIRO:
			_aneis[usados[papel]].visible = true
			_aneis[usados[papel]].position = onde + Vector3.UP * (0.07 + 0.03 * sin(_idade * 4.0))
		usados[papel] += 1
	for papel: int in _enfeites:
		for i in range(usados[papel], MAXIMO):
			_enfeites[papel][i].visible = false
	for i in range(usados[ESCUDEIRO], MAXIMO):
		_aneis[i].visible = false
	for i in range(usados[BOCA_SECA], MAXIMO):
		_aneis_secos[i].visible = false
	for i in range(usados[BOLETO], MAXIMO):
		_prazos[i].visible = false


func _mostrar_prazo(prazo: Label3D, onde: Vector3, resta: float) -> void:
	prazo.visible = true
	prazo.position = onde + Vector3(0, 2.9, -0.8)
	prazo.text = "VENCIDO!" if resta <= 0.0 else "vence em %d" % ceili(resta)
	prazo.modulate = Tela.PERIGO if resta < 5.0 else Color.WHITE
	prazo.scale = Vector3.ONE * (1.0 + 0.12 * absf(sin(_idade * 7.0)) if resta < 5.0 else 1.0)


static func _chapeu() -> ArrayMesh:
	var m := Malha.new()
	var pano := Color("fffaf0")
	m.vara(Vector3.ZERO, Vector3(0, 0.34, 0), 0.34, 0.36, 10, Color("e3dccd"))
	for i in 5:
		var a := TAU * i / 5.0
		m.bola(Vector3(cos(a) * 0.24, 0.48, sin(a) * 0.24), Vector3(0.28, 0.24, 0.28), 6, 4, pano)
	m.bola(Vector3(0, 0.62, 0), Vector3(0.32, 0.24, 0.32), 7, 4, pano)
	return m.pronta()


## Panela de cabeça para baixo servindo de elmo.
static func _panela() -> ArrayMesh:
	var m := Malha.new()
	var metal := Color("8fb3cc")
	m.vara(Vector3.ZERO, Vector3(0, 0.06, 0), 0.5, 0.5, 12, Color("dcebf5"))
	m.vara(Vector3(0, 0.05, 0), Vector3(0, 0.42, 0), 0.44, 0.4, 12, metal)
	m.vara(Vector3(0, 0.42, 0), Vector3(0, 0.48, 0), 0.4, 0.3, 12, metal.lightened(0.25))
	m.vara(Vector3(0.4, 0.2, 0), Vector3(1.0, 0.26, 0), 0.07, 0.09, 6, Color("3a3148"))
	return m.pronta()
