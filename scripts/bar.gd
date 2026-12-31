class_name Bar
extends Node3D
## O Bar do Arlindo por dentro: o telhado que some quando o Bud chega perto, as
## mesas onde ele senta para ouvir a conversa e pedir café ou pastel, e o que
## acontece no temporal (os moradores se abrigam ali; no vento as peças do
## xadrez caem, na chuva o telhado pinga e o Arlindo precisa de baldes).

## Do meio da quadra.
const MEIO := Vector3(-10, 0, -30)
const MESAS: Array[Vector3] = [Vector3(-2.5, 0, 0.6), Vector3(1.4, 0, 0.2), Vector3(-0.6, 0, 3.1)]
## Para que lado ficam as cadeiras de cada mesa; a primeira é a do Bud.
const CADEIRAS: Array[Vector3] = [Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)]
const CADEIRA := 1.1
const ALTURA := 3.3
const ESTEIOS: Array[Vector3] = [Vector3(-4.0, 0, -3.8), Vector3(4.0, 0, -3.8), Vector3(-4.0, 0, 4.0), Vector3(4.0, 0, 4.0)]
## O chão coberto, do meio do bar.
const COBERTO := Rect2(-4.3, -4.1, 8.6, 8.3)
const PERTO := 0.9
const ENTRE_FALAS := 4.5
## Onde fica a poltrona do Seu Arlindo, do meio do bar, e onde ele compra o jornal.
const POLTRONA := Vector3(2.8, 0, -2.6)
## A poltrona fica de três quartos para o salão.
const VIRADO := -0.55
const NA_BANCA := Vector3(29.4, 0, -29.6)
## Até esta hora da manhã ele ainda está na banca.
const CEDO := 15.0
## Onde cada um se abriga, do meio do bar. Os três primeiros são dos `vizinhos`.
const ABRIGO := {
	"tonho": Vector3(2.3, 0, -0.6), "ze": Vector3(-3.6, 0, 2.2), "cida": Vector3(0.5, 0, 1.7), "jurema": Vector3(2.4, 0, 3.6),
	"arlindo": POLTRONA, "tiao": Vector3(-3.8, 0, -0.8), "osvaldo": Vector3(3.1, 0, 1.6),
}
## Quem corre até aqui; de mais longe, só aparece já abrigado.
const CORRE_DE := 16.0
const PASSO := 5.0
const PECAS: Array[Vector3] = [Vector3(0.2, 0, -0.6), Vector3(2.7, 0, -1.2), Vector3(3.2, 0, 1.2), Vector3(1.5, 0, 1.9), Vector3(-0.4, 0, 1.3), Vector3(1.9, 0, 3.4)]
const GOTEIRAS: Array[Vector3] = [Vector3(-1.2, 0, 1.9), Vector3(2.8, 0, 1.1), Vector3(0.4, 0, -0.9)]
## Conversas de mesa: só entra quando todos os que falam estão no bar.
const CONVERSAS: Array[Array] = [
	[["tonho", "Sua vez, professor. Ou vai esperar a peça brotar?"], ["osvaldo", "Jogada boa é igual muda, Antônio: não se apressa."], ["tonho", "Então a sua já deu flor e secou."]],
	[["tonho", "A Cida disse que gostou do meu chapéu."], ["osvaldo", "Você não usa chapéu."], ["tonho", "Mas vou passar a usar."]],
	[["tiao", "Ontem pesquei um dourado deste tamanho."], ["arlindo", "Deste tamanho é a sua mentira, Tião."], ["tiao", "Inveja de quem só pesca garrafa no balcão."]],
	[["ze", "Arlindo, troco duas flores por um café."], ["arlindo", "Aqui café se paga em ouro, Zé."], ["ze", "Meu bigode anota e acerta depois."]],
	[["arlindo", "Essa cadeira era a preferida da minha senhora."], ["arlindo", "Pode ficar. Ela gostava de ver mesa cheia."]],
	[["arlindo", "De dia é esse sossego. De noite isto aqui enche."], ["arlindo", "Todo mundo vem contar o que jurou não contar."]],
]
const NO_TEMPORAL: Array[Array] = [
	[["arlindo", "Entra, entra! Debaixo do meu telhado cabe o bairro."]],
	[["tonho", "Em trinta anos de ônibus nunca vi um tempo desses."]],
	[["tiao", "Peixe adora esse tempo. Eu é que não."]],
]
const NOMES := { "beto": "Beto", "rose": "Rose", "tonho": "Seu Tonho", "ze": "Zé Bota", "arlindo": "Seu Arlindo", "tiao": "Tião", "osvaldo": "Professor Osvaldo" }

var passeio: Passeio
var _telhado := MeshInstance3D.new()
var _tinta := StandardMaterial3D.new()
var _lampadas := MeshInstance3D.new()
var _brilho := StandardMaterial3D.new()
var _xicara := MeshInstance3D.new()
## Em cima da beirada da frente; some junto com o telhado.
var _letreiro := Label3D.new()
var _xicara_falta := 0.0
var _pastel := MeshInstance3D.new()
var equipe := EquipeDoBar.new()
## O Seu Arlindo sentado, com o mesmo corpo que senta nos bancos, e o jornal
## aberto nas mãos dele.
var _leitor := Boneco.new()
var _jornal := MeshInstance3D.new()
var _na_banca := false
var _sentou := false
## A mesa em que o Bud está sentado, ou -1.
var _mesa := -1
var _de := Vector3.ZERO
var _fala_em := 0.0
var _conversa: Array = []
var _temporal := false
var _pecas: Array[MeshInstance3D] = []
var _baldes: Array[MeshInstance3D] = []
var _voando: Array[MeshInstance3D] = []
## Quem está a caminho: { quem, para }.
var _correndo: Array[Dictionary] = []
## Onde cada um estava antes do último `abrigar()`.
var _estava := {}
var _idade := 0.0


func _init(dono: Passeio) -> void:
	passeio = dono
	position = MEIO
	_tinta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tinta.vertex_color_use_as_albedo = true
	_tinta.vertex_color_is_srgb = true
	_tinta.cull_mode = BaseMaterial3D.CULL_DISABLED
	_telhado.mesh = _desenhar_telhado()
	_telhado.material_override = _tinta
	_telhado.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_telhado)
	_letreiro.text = "BAR DO ARLINDO"
	_letreiro.font_size = 72
	_letreiro.outline_size = 24
	_letreiro.pixel_size = 0.0062
	_letreiro.modulate = Tela.OURO
	_letreiro.outline_modulate = Tela.ESCURO
	_letreiro.position = Vector3(0, ALTURA - 0.55, COBERTO.end.y + 0.08)
	add_child(_letreiro)
	_brilho.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_brilho.vertex_color_use_as_albedo = true
	_brilho.vertex_color_is_srgb = true
	var m := Malha.new()
	for p in MESAS:
		m.vara(p + Vector3(0, 2.5, 0), p + Vector3(0, ALTURA - 0.1, 0), 0.015, 0.015, 4, Color("2b2636"))
		m.vara(p + Vector3(0, 2.32, 0), p + Vector3(0, 2.52, 0), 0.24, 0.07, 10, Color("3f7d4a"))
		m.bola(p + Vector3(0, 2.3, 0), Vector3.ONE * 0.11, 8, 5, Color("ffe9a0"))
	_lampadas.mesh = m.pronta()
	_lampadas.material_override = _brilho
	_lampadas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_lampadas)
	m = Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0.02, 0), 0.17, 0.17, 12, Color("f7f3ee"))
	m.vara(Vector3(0, 0.02, 0), Vector3(0, 0.2, 0), 0.08, 0.11, 10, Color("f7f3ee"))
	m.vara(Vector3(0, 0.19, 0), Vector3(0, 0.205, 0), 0.09, 0.09, 10, Color("5a3424"))
	_xicara = _solto(m, Vector3.ZERO)
	m = Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0.02, 0), 0.2, 0.2, 12, Color("f7f3ee"))
	m.caixa(Vector3(0, 0.06, 0), Vector3(0.24, 0.07, 0.14), Color("e8a83a"))
	_pastel = _solto(m, Vector3.ZERO)
	add_child(equipe)
	equipe.entregou.connect(_servir)
	_jornal = _solto(_desenhar_jornal(), POLTRONA + Vector3(0, 1.04, 0.6).rotated(Vector3.UP, VIRADO))
	# O lado das letras olha para ele, com o título na beirada mais longe.
	_jornal.basis = (Basis(Vector3.UP, VIRADO) * Basis(Vector3.RIGHT, 1.12) * Basis(Vector3.UP, PI)).scaled(Vector3.ONE * 1.55)
	_sentar_o_leitor()
	for i in PECAS.size():
		m = Malha.new()
		var cor := Color("fff4ec") if i % 2 == 0 else Color("2b2636")
		m.vara(Vector3.ZERO, Vector3(0, 0.09, 0), 0.19, 0.17, 10, cor)
		m.vara(Vector3(0, 0.09, 0), Vector3(0, 0.38, 0), 0.13, 0.06, 10, cor)
		m.bola(Vector3(0, 0.46, 0), Vector3.ONE * 0.11, 8, 6, cor)
		_pecas.append(_solto(m, PECAS[i]))
	for i in GOTEIRAS.size():
		m = Malha.new()
		m.vara(Vector3.ZERO, Vector3(0, 0.45, 0), 0.22, 0.3, 12, Color("9aa4b8"))
		m.vara(Vector3(0, 0.43, 0), Vector3(0, 0.46, 0), 0.27, 0.27, 12, Color("5fd0ff"))
		_baldes.append(_solto(m, GOTEIRAS[i]))
	# O que o vento leva: dois guarda-sóis e um copo.
	for i in 3:
		m = Malha.new()
		if i < 2:
			m.vara(Vector3(0, -0.8, 0), Vector3(0, 0.5, 0), 0.04, 0.04, 6, Color("c9d6de"))
			m.vara(Vector3(0, 0.3, 0), Vector3(0, 0.75, 0), 0.95, 0.06, 10, Color("e8505b") if i == 0 else Color("3d8bd4"))
		else:
			m.vara(Vector3(0, -0.14, 0), Vector3(0, 0.14, 0), 0.09, 0.13, 8, Color("ffd23f"))
		_voando.append(_solto(m, Vector3.ZERO))


func _sentar_o_leitor() -> void:
	var material := Malha.material()
	_leitor.montar(material)
	var g: Dictionary = Moradores.GENTE.filter(func(q: Dictionary) -> bool: return q.chave == "arlindo")[0]
	_leitor.vestir({ "chave": "arlindo_no_bar", "modelo": g.modelo, "cores": g.cores })
	var bigode := BoneAttachment3D.new()
	_leitor._esqueleto.add_child(bigode)
	bigode.bone_name = "Head"
	var no := MeshInstance3D.new()
	no.mesh = Moradores.enfeite("arlindo")
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bigode.add_child(no)
	_leitor.fuma = false
	_leitor.guardar(true, true)
	_leitor.sentar(true, true)
	# As duas mãos nas bordas do jornal.
	_leitor.brinca.maos = 1.0
	_leitor.brinca.mao = Vector3(0.62, 1.4, 0.68)
	# Recostado, para o rosto aparecer para a câmera de cima.
	_leitor.brinca.deita = -0.45
	_leitor.position = POLTRONA
	_leitor.rotation.y = VIRADO
	_leitor.hide()
	add_child(_leitor)


## Duas folhas abertas em V, com o título, uma foto e as colunas de letras.
## Lê-se de +z, com o título em +y.
static func _desenhar_jornal() -> Malha:
	var m := Malha.new()
	var tinta := Color("2b2636")
	for lado: float in [-1.0, 1.0]:
		m.transformacao = Transform3D(Basis(Vector3.UP, -lado * 0.3), Vector3(lado * 0.15, 0, 0))
		m.caixa(Vector3.ZERO, Vector3(0.31, 0.44, 0.015), Color("f4efe2"))
		m.caixa(Vector3(0, 0.16, 0.012), Vector3(0.27, 0.06, 0.008), tinta)
		if lado < 0.0:
			m.caixa(Vector3(0, 0.02, 0.012), Vector3(0.25, 0.15, 0.008), Color("8fa3b8"))
		for i in 6:
			var y := 0.09 - i * 0.05
			if lado > 0.0 or y < -0.07:
				for x: float in [-0.068, 0.068]:
					m.caixa(Vector3(x, y, 0.012), Vector3(0.115, 0.018, 0.008), Color("8d8894"))
	m.transformacao = Transform3D.IDENTITY
	return m


func _solto(m: Malha, onde: Vector3) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = m.pronta()
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.position = onde
	no.hide()
	add_child(no)
	return no


## Fiadas de telha num plano só, com a beirada de madeira rente em volta e a
## placa pendurada na frente.
static func _desenhar_telhado() -> ArrayMesh:
	var m := Malha.new()
	var meio := COBERTO.get_center()
	var fundo := COBERTO.size.y / 10.0
	for i in 10:
		var barro := Color("c4633f") if i % 2 == 0 else Color("ab5233")
		m.caixa(Vector3(meio.x, ALTURA + 0.08, COBERTO.position.y + (i + 0.5) * fundo), Vector3(COBERTO.size.x, 0.08, fundo), barro)
	var madeira := Color("5a3424")
	for x: float in [COBERTO.position.x, COBERTO.end.x]:
		m.caixa(Vector3(x, ALTURA + 0.07, meio.y), Vector3(0.18, 0.2, COBERTO.size.y + 0.18), madeira)
	for z: float in [COBERTO.position.y, COBERTO.end.y]:
		m.caixa(Vector3(meio.x, ALTURA + 0.07, z), Vector3(COBERTO.size.x + 0.18, 0.2, 0.18), madeira)
	for x: float in [-1.4, 1.4]:
		m.caixa(Vector3(x, ALTURA - 0.15, COBERTO.end.y), Vector3(0.06, 0.3, 0.06), madeira)
	m.caixa(Vector3(0, ALTURA - 0.55, COBERTO.end.y), Vector3(3.8, 0.66, 0.1), madeira)
	return m.pronta()


func sentado() -> bool:
	return _mesa >= 0


## A mesa cuja cadeira livre está ao alcance, ou -1.
func mesa_perto(onde: Vector2) -> int:
	for i in MESAS.size():
		var p := MEIO + MESAS[i] + CADEIRAS[0] * CADEIRA
		if onde.distance_to(Vector2(p.x, p.z)) < PERTO:
			return i
	return -1


func sentar(mesa: int) -> void:
	if sentado() or mesa < 0:
		return
	var j := passeio.jogo.jogador
	passeio.jogo.controle.soltar()
	j.montar_no_skate(false)
	j.guardar(true)
	_mesa = mesa
	_de = j.position
	j.position = MEIO + MESAS[mesa] + CADEIRAS[0] * (CADEIRA - 0.15)
	j.rotation.y = PI * 0.5
	j.sentar(true, false, true)
	_conversa = []
	_fala_em = 0.8
	passeio.jogo.sons.tocar("pouso", 0.8, -4.0)


func levantar() -> void:
	if not sentado():
		return
	var j := passeio.jogo.jogador
	_mesa = -1
	_xicara.hide()
	_pastel.hide()
	equipe.cancelar()
	j.position = _de
	j.sentar(false, true)
	j.guardar(passeio.jogo.progresso.cidade.sem_estilingue)
	passeio.calar_aviso()


func pedir_cafe() -> void:
	if not passeio.jogo.progresso.pedir_cafe():
		_sem_ouro()
		return
	passeio.mostrar_ouro()
	passeio.jogo.sons.tocar("caixa")
	equipe.pedir("cafe", _mesa)
	_dizer("beto", "Café sai na hora. Fofoca demora um pouco mais.")


func pedir_pastel() -> void:
	if passeio.jogo.progresso.cidade.pastel > 0:
		return
	if not passeio.jogo.progresso.comprar_lanche("pastel"):
		_sem_ouro()
		return
	passeio.mostrar_ouro()
	passeio.jogo.sons.tocar("caixa")
	equipe.pedir("pastel", _mesa)
	_dizer("rose", "Já vou! Uma mesa de cada vez.")


## A garçonete chegou com o pedido.
func _servir(o_que: String) -> void:
	if not sentado():
		return
	var no := _xicara if o_que == "cafe" else _pastel
	no.position = MESAS[_mesa] + Vector3(-0.4, 0.84, 0 if o_que == "cafe" else 0.25)
	no.show()
	_xicara_falta = 20.0
	passeio.jogo.sons.tocar("pouso", 1.4, -6.0)


func _sem_ouro() -> void:
	passeio.jogo.sons.tocar("desistiu")
	passeio.avisar("Falta ouro.", preload("res://icones/ouro.svg"), 2.5)


func _dizer(quem: String, fala: String) -> void:
	passeio.avisar("%s:\n%s" % [NOMES[quem], _quebrar(fala)], preload("res://icones/mensagem.svg"), ENTRE_FALAS)
	_fala_em = ENTRE_FALAS


## O aviso não quebra linha sozinho.
static func _quebrar(fala: String, largo := 30) -> String:
	var texto := ""
	var linha := 0
	for palavra in fala.split(" "):
		if linha > 0 and linha + palavra.length() > largo:
			texto += "\n"
			linha = 0
		elif linha > 0:
			texto += " "
		texto += palavra
		linha += palavra.length() + 1
	return texto


func _pessoa(chave: String) -> Vizinho:
	match chave:
		"tonho":
			return passeio.vizinhos[Passeio.AMIGOS]
		"ze":
			return passeio.vizinhos[Passeio.Quem.ZE]
		"cida":
			return passeio.vizinhos[Passeio.Quem.CIDA]
		"jurema":
			return passeio.vizinhos[Passeio.AMIGOS + 2]
	return passeio.moradores[chave]


func _obstaculo(chave: String) -> int:
	match chave:
		"tonho":
			return Passeio.AMIGOS
		"ze":
			return Passeio.Quem.ZE
		"cida":
			return Passeio.Quem.CIDA
		"jurema":
			return Passeio.AMIGOS + 2
	return passeio._obstaculo_dos_moradores + passeio.moradores.keys().find(chave)


## Se o lugar de `v` é debaixo do telhado.
func coberto(v: Vizinho) -> bool:
	var onde := v.position - MEIO
	return v.visible and COBERTO.grow(0.6).has_point(Vector2(onde.x, onde.z))


func _no_bar(chave: String) -> bool:
	var v := _pessoa(chave)
	var onde := v.position - MEIO
	return v.visible and COBERTO.grow(0.6).has_point(Vector2(onde.x, onde.z))


## Chamado depois da rotina: no temporal, quem está na rua vem para baixo do
## telhado. Quem está em casa continua em casa.
func abrigar() -> void:
	_correndo.clear()
	_sentou = false
	for chave: String in ABRIGO:
		var v := _pessoa(chave)
		var vinha: Vector3 = _estava.get(chave, v.position)
		if passeio.jogo.clima.temporal and v.visible:
			passeio._por(v, MEIO + ABRIGO[chave], _obstaculo(chave))
		# Sai correndo de onde estava, se não for do outro lado da cidade.
		if passeio.jogo.clima.temporal and v.visible and vinha != Moradores.FORA and vinha != v.position and vinha.distance_to(v.position) < CORRE_DE:
			_correndo.append({ "quem": v, "para": v.position })
			v.position = vinha
			v.correr(true)
		else:
			v.correr(false)
	_estava.clear()


func _mudar_o_tempo() -> void:
	_temporal = passeio.jogo.clima.temporal
	for chave: String in ABRIGO:
		var v := _pessoa(chave)
		_estava[chave] = v.position if v.visible else Moradores.FORA
	passeio._seguir_rotina(true)
	var vento := passeio.jogo.clima.tipo == Clima.Tipo.VENTANIA
	for no in _pecas:
		no.visible = _temporal and vento and not passeio.jogo.progresso.cidade.pecas_catadas
	for no in _baldes:
		no.hide()
	for no in _voando:
		no.visible = _temporal and vento
	if not _temporal:
		return
	if vento:
		passeio.avisar("Vendaval!\nTodo mundo para o bar do Arlindo.", passeio.jogo.clima.icone(), 6.0)
	else:
		passeio.avisar("Temporal!\nTodo mundo para o bar do Arlindo.", passeio.jogo.clima.icone(), 6.0)


func avancar(dt: float) -> void:
	_idade += dt
	if passeio.jogo.clima.temporal != _temporal:
		_mudar_o_tempo()
	passeio.jogo.clima.cobrir(Rect2(Vector2(MEIO.x, MEIO.z) + COBERTO.position, COBERTO.size))
	_cuidar_do_telhado(dt)
	for c: Dictionary in _correndo.duplicate():
		var v: Vizinho = c.quem
		v.position = v.position.move_toward(c.para, PASSO * dt)
		if v.position == c.para:
			v.correr(false)
			_correndo.erase(c)
	equipe.avancar(dt, _mesas_com_gente())
	var pano := equipe.limpando_em()
	if pano != Vector3.INF and randf() < dt * 5.0:
		passeio.jogo.fagulhas.soltar(MEIO + pano + Vector3(randf_range(-0.4, 0.4), 0.9, randf_range(-0.4, 0.4)), Vector3(0, 0.5, 0), Color(1, 1, 1, 0.8), 0.08, 0.5, 0.0, 0.25)
	_cuidar_do_arlindo()
	_leitor.avancar(dt, 0.0, false)
	_xicara_falta -= dt
	if _xicara_falta <= 0.0:
		_xicara.hide()
		_pastel.hide()
	elif _xicara.visible and randf() < dt * 4.0:
		passeio.jogo.fagulhas.soltar(MEIO + _xicara.position + Vector3.UP * 0.25, Vector3(0, 0.6, 0), Color(1, 1, 1, 0.7), 0.09, 0.8, 0.0, 0.25)
	if sentado():
		passeio.jogo.jogador.position = MEIO + MESAS[_mesa] + CADEIRAS[0] * (CADEIRA - 0.15)
		_conversar(dt)
	if _temporal and passeio.jogo.clima.tipo == Clima.Tipo.VENTANIA:
		_cuidar_do_vento()
	elif _temporal:
		_cuidar_da_chuva(dt)


func _mesas_com_gente() -> Array:
	var tem := []
	for i in MESAS.size():
		if i == _mesa or ABRIGO.keys().any(func(chave: String) -> bool:
			return chave != "arlindo" and _pessoa(chave).visible and _pessoa(chave).position.distance_to(MEIO + MESAS[i]) < 1.8):
			tem.append(i)
	return tem


## De volta ao corpo de pé, para quando o passeio acaba.
func _pessoa_parada() -> void:
	if passeio.moradores.has("arlindo"):
		passeio.moradores["arlindo"].esconder_corpo(false)


## De manhã cedo ele busca o jornal na banca; no resto do tempo lê na poltrona.
func _cuidar_do_arlindo() -> void:
	var v := _pessoa("arlindo")
	var clima := passeio.jogo.clima
	var cedo := not _temporal and clima.parte() == Clima.Parte.MANHA and clima.hora < CEDO
	var onde := NA_BANCA if cedo else MEIO + POLTRONA
	if cedo != _na_banca or v.position.distance_to(onde) > 0.01 and not _correndo.any(func(c: Dictionary) -> bool: return c.quem == v):
		_na_banca = cedo
		_sentou = false
		passeio._por(v, onde, _obstaculo("arlindo"))
		passeio.jogo.horda.definir_obstaculos(passeio._paredes())
	var lendo := not cedo and v.position.distance_to(MEIO + POLTRONA) < 0.01
	v.parado = lendo
	if not _sentou:
		_sentou = true
		EquipeDoBar._tocar(v, "Idle")
	v.esconder_corpo(lendo)
	_leitor.visible = lendo
	_jornal.visible = lendo


## Perto do bar o telhado fica quase transparente. No temporal de chuva a luz pisca.
func _cuidar_do_telhado(dt: float) -> void:
	var onde := passeio.jogo.jogador.position - MEIO
	var perto := COBERTO.grow(3.0).has_point(Vector2(onde.x, onde.z))
	_tinta.albedo_color.a = move_toward(_tinta.albedo_color.a, 0.08 if perto else 1.0, dt * 2.5)
	_letreiro.visible = _tinta.albedo_color.a > 0.5
	_tinta.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED if _tinta.albedo_color.a >= 1.0 else BaseMaterial3D.TRANSPARENCY_ALPHA
	var pisca := _temporal and passeio.jogo.clima.tipo == Clima.Tipo.CHUVA and fmod(_idade, 3.7) < 0.5 and fmod(_idade, 0.17) < 0.08
	_brilho.albedo_color = Color(0.25, 0.25, 0.3) if pisca else Color.WHITE


func _conversar(dt: float) -> void:
	_fala_em -= dt
	if _fala_em > 0.0:
		return
	if _conversa.is_empty():
		var podem := (NO_TEMPORAL if _temporal else CONVERSAS).filter(func(c: Array) -> bool:
			return c.all(func(f: Array) -> bool: return _no_bar(f[0])))
		if podem.is_empty():
			return
		_conversa = podem.pick_random().duplicate()
	var fala: Array = _conversa.pop_front()
	_dizer(fala[0], fala[1])
	if _conversa.is_empty():
		_fala_em += 3.0


func _cuidar_do_vento() -> void:
	for i in _voando.size():
		var t := fmod(_idade * (0.35 + 0.08 * i) + i * 0.37, 1.0)
		_voando[i].position = Vector3(lerpf(-11.0, 11.0, t), 1.2 + sin(t * 9.0 + i) * 0.7 + i * 0.3, 4.6 + i * 0.9 - t * 3.0)
		_voando[i].rotation = Vector3(t * 14.0, t * 6.0, t * 9.0)
	var faltam := 0
	for i in _pecas.size():
		var no := _pecas[i]
		if not no.visible:
			continue
		no.rotation.y = _idade * 2.0 + i
		no.position.y = 0.12 + 0.1 * sin(_idade * 3.0 + i)
		if _alcancou(no):
			no.hide()
			passeio.jogo.sons.tocar("achou")
		else:
			faltam += 1
	if faltam == 0 and _pecas.any(func(no: MeshInstance3D) -> bool: return not no.visible):
		_pagar("pecas_catadas", "tonho", "Todas as peças! Você salvou a partida, meu filho.")


func _cuidar_da_chuva(dt: float) -> void:
	var feito: bool = passeio.jogo.progresso.cidade.baldes_postos
	var faltam := 0
	for i in GOTEIRAS.size():
		if randf() < dt * 14.0:
			passeio.jogo.fagulhas.soltar(MEIO + GOTEIRAS[i] + Vector3(0, ALTURA - 0.2, 0), Vector3(0, -5.0, 0), Color("8fd8ff"), 0.13, 0.55, 0.0, 0.25)
		var balde := _baldes[i]
		if not balde.visible and _alcancou(balde):
			balde.show()
			passeio.jogo.sons.tocar("pouso", 1.3)
			passeio.avisar("Balde na goteira!", preload("res://icones/chuva.svg"), 2.0)
		faltam += int(not balde.visible)
	if faltam == 0 and not feito:
		_pagar("baldes_postos", "arlindo", "Salvou meu piso! Toma, pelo serviço.")


func _alcancou(no: Node3D) -> bool:
	var onde := MEIO + no.position
	return not sentado() and passeio.jogo.jogador.plano().distance_to(Vector2(onde.x, onde.z)) < 0.7


func _pagar(qual: String, quem: String, fala: String) -> void:
	if passeio.jogo.progresso.ajudar_no_temporal(qual):
		passeio.mostrar_ouro()
		passeio.jogo.sons.tocar("caixa")
		_dizer(quem, fala + " +%d de ouro" % Progresso.PAGA_DO_TEMPORAL)


func terminar() -> void:
	levantar()
	_temporal = false
	_sentou = false
	equipe.recomecar()
	_jornal.hide()
	_leitor.hide()
	_pessoa_parada()
	_conversa = []
	_correndo.clear()
	_estava.clear()
	for chave: String in ABRIGO:
		if passeio.moradores.has(chave):
			passeio.moradores[chave].correr(false)
	for no in _pecas + _baldes + _voando:
		no.hide()


func _unhandled_key_input(evento: InputEvent) -> void:
	if sentado() and evento.pressed and not evento.echo and evento.physical_keycode in Banquinho.ANDAR:
		levantar()
