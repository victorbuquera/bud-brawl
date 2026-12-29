class_name Socorro
extends Node3D
## Os especiais achados no chão: o avião de baseados cruzados que bombardeia a
## tela inteira e a bomba de fumaça que trava a horda no lugar.

const PRIMEIRO := 60.0
const INTERVALO := 70.0
const RAPIDEZ := 17.0
## De onde o avião entra até onde some, a partir do personagem.
const CAMINHO := 18.0
const ALTURA := 6.5
const ENTRE_BOMBAS := 0.17
const ENTRE_FILEIRAS := 5.0
const RAIO_BOMBA := 3.3
## Em vidas de um inimigo comum: a horda cai, o chefe só sente.
const DANO := 4.0
const RAIO_FUMACA := 15.0
const TRAVA := 5.0
const ENTRE_NUVENS := 0.055
const TAMANHO := 1.7

var jogo: Principal
var voando := false
var _espera := PRIMEIRO
var _centro := Vector2.ZERO
var _rumo := Vector2.RIGHT
var _andou := 0.0
var _bomba := 0.0
var _nevoa := 0.0
var _aviao := MeshInstance3D.new()
var _onde_nevoa := Vector2.ZERO
var _reposicao := 0.0
var nuvens := Nevoa.new()


func _ready() -> void:
	var m := Malha.new()
	desenhar_aviao(m)
	_aviao.mesh = m.pronta()
	_aviao.material_override = Malha.material()
	_aviao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_aviao)
	add_child(nuvens)
	limpar()


func limpar() -> void:
	voando = false
	_aviao.visible = false
	_espera = PRIMEIRO
	_nevoa = 0.0
	nuvens.limpar()


func avancar(dt: float) -> void:
	nuvens.avancar(dt)
	_espera -= dt
	if _espera <= 0.0:
		_espera = INTERVALO
		if not jogo.itens_chao.any(func(i: ItemChao) -> bool: return i.tipo in [ItemChao.Tipo.AVIAO, ItemChao.Tipo.FUMACA]):
			jogo.soltar_item([ItemChao.Tipo.AVIAO, ItemChao.Tipo.FUMACA].pick_random(), jogo.ponto_livre(7.0, 11.0))
			jogo.sons.tocar("pedido")
			jogo.avisar("Especial no mapa! Corre lá.", 2.5, preload("res://icones/aviao.svg"), Tela.OURO)
	if voando:
		_voar(dt)
	if _nevoa > 0.0:
		_nevoa -= dt
		_reposicao -= dt
		if _reposicao <= 0.0:
			_reposicao += ENTRE_NUVENS
			nuvens.repor(_onde_nevoa, RAIO_FUMACA * 0.7)


func chamar_aviao() -> void:
	voando = true
	_centro = jogo.jogador.plano()
	_rumo = Vector2.from_angle(randf_range(-0.5, 0.5) + (PI if randf() < 0.5 else 0.0))
	_andou = 0.0
	_bomba = 0.0
	jogo.sons.tocar("vento", 0.55)
	jogo.sons.tocar("cerco")
	jogo.avisar("Esquadrilha Cross Joint!\nAbaixa a cabeça.", 2.5, preload("res://icones/aviao.svg"), Tela.OURO)


func _voar(dt: float) -> void:
	_andou += RAPIDEZ * dt
	var agora := _centro + _rumo * (_andou - CAMINHO)
	_aviao.visible = true
	_aviao.position = Vector3(agora.x, ALTURA + sin(_andou * 0.5) * 0.25, agora.y)
	_aviao.rotation = Vector3(0, atan2(_rumo.x, _rumo.y), sin(_andou * 0.4) * 0.12)
	_aviao.scale = Vector3.ONE * TAMANHO
	var atras := _aviao.position - Vector3(_rumo.x, 0, _rumo.y) * 1.8
	jogo.fagulhas.soltar(atras, Vector3(-_rumo.x, 0.3, -_rumo.y) * 2.0, Fagulhas.FUMACA.pick_random(), 0.4, 0.9, -0.2)
	jogo.fagulhas.soltar(_aviao.position + Vector3(_rumo.x, 0, _rumo.y) * 1.8, Vector3(-_rumo.x, 0.8, -_rumo.y) * 2.0, Fagulhas.FOGO.pick_random(), 0.2, 0.4, -0.5)
	_bomba -= dt
	if _bomba <= 0.0:
		_bomba += ENTRE_BOMBAS
		_bombardear(agora)
	if _andou >= CAMINHO * 2.0:
		voando = false
		_aviao.visible = false


## Uma fileira de bombas de lado a lado, embaixo do avião.
func _bombardear(agora: Vector2) -> void:
	var dano := Principal.vida_do_inimigo(jogo.nivel) * DANO
	var tremida := randf_range(-0.8, 0.8)
	for i in range(-3, 4):
		var onde := agora + _rumo.orthogonal() * (i * ENTRE_FILEIRAS + tremida)
		jogo.horda.explodir(onde, RAIO_BOMBA, dano, false)
		# As de fora da tela só machucam: o desenho delas não apareceria.
		if absi(i) <= 2:
			jogo.efeitos.onda(onde, RAIO_BOMBA, Color(1.0, 0.6, 0.18, 0.85))
			jogo.fagulhas.estourar(Vector3(onde.x, 0.5, onde.y), 5, Fagulhas.FOGO, 5.0, 0.24, 0.55, 4.0)
	jogo.sons.tocar("explosao")


func soltar_fumaca() -> void:
	_onde_nevoa = jogo.jogador.plano()
	_nevoa = TRAVA - 1.2
	_reposicao = 0.5
	nuvens.estourar(_onde_nevoa)
	jogo.horda.enredar(jogo.jogador.plano(), RAIO_FUMACA, 0.0, TRAVA)
	jogo.efeitos.onda(jogo.jogador.plano(), RAIO_FUMACA, Color(0.85, 0.95, 0.85, 0.8))
	jogo.sons.tocar("baforada", 0.7)
	jogo.sons.tocar("poder")
	jogo.avisar("Bomba de fumaça!\nTodo mundo travou.", 2.5, preload("res://icones/fumaca.svg"), Tela.OURO)


## Um baseado é o corpo e outro, atravessado, as asas. Voa para +Z, de ponta acesa.
static func desenhar_aviao(m: Malha) -> void:
	var de_pe := m.transformacao
	m.transformacao = de_pe * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.85))
	Bastao._desenhar(m)
	for lado: float in [-1.0, 1.0]:
		m.transformacao = de_pe * Transform3D(Basis(Vector3.UP, lado * PI * 0.5).scaled(Vector3.ONE * 0.85), Vector3(0, 0.08, 0.12))
		m.vara(Vector3(0, 0, 0), Vector3(0, 0, 0.9), 0.2, 0.17, 8, Color("fdf6e6"))
		m.vara(Vector3(0, 0, 0.55), Vector3(0, 0, 0.65), 0.2, 0.2, 8, Color("e8505b"))
		m.vara(Vector3(0, 0, 0.9), Vector3(0, 0, 1.35), 0.17, 0.11, 8, Color("fdf6e6") if lado > 0.0 else Color("d9a566"))
	m.transformacao = de_pe
	m.bola(Vector3(0.03, 0.02, 0.86), Vector3(0.17, 0.17, 0.17), 7, 5, Color("ff7a1f"))
	m.bola(Vector3(0, 0.22, 0.32), Vector3(0.14, 0.12, 0.22), 7, 4, Color("7fd0ff"))
	# Cauda de folhas.
	for giro: float in [-0.9, 0.0, 0.9]:
		m.transformacao = de_pe * Transform3D(Basis(Vector3.BACK, giro) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.05, -0.8))
		Planta.folha(m, 0.42)
	m.transformacao = de_pe
