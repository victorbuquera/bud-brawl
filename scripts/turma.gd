class_name Turma
extends Node3D
## A turma toda no quartinho: cada um no seu canto, ocupado com alguma coisa e
## conversando com os outros. Só aparece quem já se liberou.

enum { BUD, CIDA, RALADO, SEDA }

## Lugar e giro de cada um, na ordem de Predio.TURMA.
const LUGARES: Array[Array] = [[Vector3(-1.0, 0, -0.72), 0.0], [Vector3(-5.9, 0, 0.7), 0.3], [Vector3(5.8, 0, 1.35), -0.4], [Vector3(2.5, 0, 1.6), -0.25]]
const CORES: Array[Color] = [Color("e8505b"), Color("7a5cb5"), Color("e0651a"), Color("2f9f70")]
const PAUSA := 3.0
const ENTRE_FALAS := 0.3
const VOO := 0.75
const MASTIGA := 1.3
## Cada conversa é uma lista de falas: quem, o quê e, às vezes, o que acontece.
## "riso" faz os outros rirem; "biscoito" joga um para quem vem depois.
const CONVERSAS: Array[Array] = [
	[[BUD, "Falando sozinho de novo, Bud?"], [BUD, "Pelo menos eu me escuto."]],
	[[BUD, "Esse sofá já me conhece."]],
	[[BUD, "Cinco minutinhos e eu levanto."], [BUD, "Tá, dez."]],
	[[BUD, "Quartinho grande pra um só..."]],
	[[CIDA, "Bud, você comeu hoje?"], [BUD, "Comi... ontem."], [CIDA, "Então segura esse biscoito!", "biscoito", BUD], [BUD, "Dona Cida, a senhora é um anjo."]],
	[[CIDA, "Tô fazendo um gorro novo."], [BUD, "Mas eu já tenho um gorro."], [CIDA, "Esse aí anda sozinho, meu filho.", "riso"]],
	[[CIDA, "Ontem bati três cartelas seguidas."], [BUD, "E ninguém desconfiou?"], [CIDA, "Desconfiar de mim? Uma senhora?", "riso"]],
	[[BUD, "Que cheiro bom é esse?"], [CIDA, "É bolo. E é de fubá, viu?"], [BUD, "Eu nem perguntei nada!", "riso"]],
	[[RALADO, "Acertei a manobra hoje!"], [BUD, "Com o pé ou com a cara?"], [RALADO, "Começou com o pé...", "riso"]],
	[[RALADO, "Esse rolamento tá chiando."], [BUD, "Achei que era a caixa de som."], [RALADO, "Também tá."]],
	[[BUD, "Quantos tombos hoje, Ralado?"], [RALADO, "Parei de contar no doze."]],
	[[RALADO, "Bud, me empresta o estilingue?"], [BUD, "Me empresta o skate?"], [RALADO, "Deixa quieto.", "riso"]],
	[[CIDA, "Ralado, cadê o capacete?"], [RALADO, "O boné protege, Dona Cida."], [CIDA, "Vou fazer um capacete de crochê!", "riso"]],
	[[RALADO, "Dona Cida, sobrou biscoito?"], [CIDA, "Pra você sempre sobra. Pega!", "biscoito", RALADO], [RALADO, "Manobra perfeita!"]],
	[[CIDA, "Quer aprender crochê, Ralado?"], [RALADO, "Tem manobra?"], [CIDA, "Tem ponto alto, serve?", "riso"]],
	[[CIDA, "Quem deixou o tênis no tapete?"], [RALADO, "Foi o Bud."], [BUD, "Eu uso chinelo!", "riso"]],
	[[BUD, "Quem vai pra rua agora?"], [RALADO, "Eu vou!"], [CIDA, "Vai com calma, menino."]],
	[[RALADO, "Bora fazer um campeonato?"], [CIDA, "De bingo?"], [BUD, "De cochilo. Já tô ganhando.", "riso"]],
	[[CIDA, "Biscoito saindo! Pega, Bud!", "biscoito", BUD], [RALADO, "E eu?"], [CIDA, "Calma que tem pra todos!", "biscoito", RALADO]],
	[[BUD, "Vocês ouviram latido?"], [RALADO, "É a caixa de som."], [CIDA, "Caixa de som não late, meu bem."]],
	[[BUD, "Por que você nunca senta?"], [SEDA, "Quem senta, relaxa."], [BUD, "Essa é a ideia, Seda.", "riso"]],
	[[BUD, "Essa espada corta mesmo?"], [SEDA, "Ontem cortou o silêncio."], [BUD, "Profundo. Ou tô com fome."]],
	[[SEDA, "Ouvi passos lá fora."], [BUD, "É o Caramelo."], [SEDA, "Ele treina em segredo."]],
	[[BUD, "Você dorme de máscara?"], [SEDA, "Eu não durmo."], [BUD, "Você roncou ontem.", "riso"]],
	[[SEDA, "A horda volta hoje."], [BUD, "Dá tempo de um cochilo?"], [SEDA, "Sempre dá."]],
	[[BUD, "Bora trocar de arma um dia?"], [SEDA, "Um estilingue pede paciência."], [BUD, "E eu achando que pedia semente.", "riso"]],
]
const OLAS: Array[Array] = [["Fala!", "Tô de boa aqui.", "Opa, me chamou?"], ["Oi, meu bem!", "Já comeu hoje?", "Cuidado com meu novelo!"], ["Salve!", "Suave?", "Olha essa rodinha!"], ["Fala!", "Salve!", "Opa, me chamou?"]]
const BORA: Array[String] = ["Bora, deixa comigo!", "Vou pegar meu globo!", "Partiu rua!", "Bora, deixa comigo!"]

var pessoas: Array[Boneco] = []
var _aqui: Array[bool] = [true, false, false, false]
var _quem_vai := 0
var _dormindo := false
var _tempo := 0.0
var _conversa: Array = []
var _fala := -1
var _falta := 1.2
var _falando := -1
var _antes := -1
var _monte: Array[int] = []
var _seta := MeshInstance3D.new()
var _biscoito := MeshInstance3D.new()
var _de := -1
var _para := -1
var _voo := 0.0
var _balao := PanelContainer.new()
var _texto := Label.new()
var _skate := {}
var _material: Material


func montar(material: Material, tela: Control) -> void:
	_material = material
	for quem in LUGARES.size():
		var b := Boneco.new()
		add_child(b)
		b.position = LUGARES[quem][0]
		b.rotation.y = LUGARES[quem][1]
		b.montar(material)
		b.vestir(Predio.TURMA[quem])
		b.fuma = quem == BUD
		b.guardar(true, true)
		# O Seda espera de pé, com o fininho nas costas.
		b.sentar(quem != SEDA, true)
		pessoas.append(b)
	pessoas[BUD].ocupar("fumar", null, material)
	pessoas[CIDA].ocupar("croche", _croche(), material)
	var m := Malha.new()
	m.vara(Vector3(0, 0.55, 0), Vector3.ZERO, 0.3, 0.02, 4, Color("ffd23f"))
	m.vara(Vector3(0, 0.95, 0), Vector3(0, 0.55, 0), 0.12, 0.12, 4, Color("ffd23f"))
	_figura(_seta, m)
	m = Malha.new()
	m.bola(Vector3.ZERO, Vector3(0.2, 0.2, 0.08), 10, 5, Color("d99a4e"))
	for i in 5:
		m.bola(Vector3(cos(i * 2.2) * 0.1, sin(i * 2.2) * 0.1, 0.07), Vector3.ONE * 0.03, 5, 3, Color("5b3a29"))
	_figura(_biscoito, m)
	_biscoito.hide()
	_balao.add_theme_stylebox_override("panel", Tela.caixa(Color("fff9ee"), Color.WHITE, 3, 12, 6))
	_balao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.add_theme_font_size_override("font_size", 17)
	_texto.add_theme_color_override("font_color", Color("2b2136"))
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balao.add_child(_texto)
	_balao.hide()
	tela.add_child(_balao)


func _figura(no: MeshInstance3D, m: Malha) -> void:
	no.mesh = m.pronta()
	no.material_override = _material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)


## A manta de quadradinhos crescendo entre duas agulhas.
static func _croche() -> Mesh:
	var m := Malha.new()
	for i in 4:
		for j in 3:
			m.caixa(Vector3(-0.24 + 0.16 * i, -0.08 - 0.15 * j, 0.03 * j), Vector3(0.15, 0.14, 0.05), [Color("ffd23f"), Color("6fd0c0"), Color("fff4ec"), Color("e8505b")][(i + j) % 4])
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(lado * 0.42, 0.16, 0.05), Vector3(-lado * 0.12, 0.02, 0.08), 0.025, 0.012, 5, Color("e4ecf2"))
	return m.pronta()


func atualizar(p: Progresso) -> void:
	for quem in pessoas.size():
		_aqui[quem] = p.pode_escalar(quem)
		pessoas[quem].visible = _aqui[quem]
	_quem_vai = p.predio.quem
	pessoas[BUD].por_oculos(p.oculos_no_rosto())
	if _skate != p.cidade.skate:
		_skate = p.cidade.skate.duplicate()
		var m := Malha.new()
		# De rodinhas para cima, atravessado no colo.
		m.transformacao = Transform3D(Basis(Vector3.BACK, PI) * Basis(Vector3.UP, PI / 2) * Basis.from_scale(Vector3.ONE * 1.15), Vector3(0, 0.16, 0))
		Skate.desenhar(m, _skate, Color("ff7a2f"))
		pessoas[RALADO].ocupar("skate", m.pronta(), _material)
	if _conversa.any(func(f: Array) -> bool: return not _aqui[f[0]]):
		calar()


func dormir(sim: bool) -> void:
	if sim:
		calar()
	_dormindo = sim
	for b in pessoas:
		b.dormindo = sim


## Quem está de verdade no quarto.
func presentes() -> Array:
	return range(pessoas.size()).filter(func(quem: int) -> bool: return _aqui[quem])


func calar() -> void:
	_conversa = []
	_fala = -1
	_falando = -1
	_falta = PAUSA
	_para = -1
	_biscoito.hide()
	_balao.hide()
	for b in pessoas:
		b.pega = 0


## Para a conversa e diz só isto: resposta ao toque.
func dizer(quem: int, texto: String) -> void:
	calar()
	_conversa = [[quem, texto]]
	_falta = 0.0


func cumprimentar(quem: int, vai: bool) -> void:
	dizer(quem, BORA[quem] if vai else OLAS[quem].pick_random())


func cabeca(quem: int) -> Vector3:
	return pessoas[quem].position + Vector3(0, 2.15, 0)


## Quem está mais perto do toque; `na_tela` leva um ponto do quarto à tela.
func em(onde: Vector2, na_tela: Callable) -> int:
	return presentes().reduce(func(a: int, b: int) -> int:
		return a if _longe(a, onde, na_tela) <= _longe(b, onde, na_tela) else b)


func _longe(quem: int, onde: Vector2, na_tela: Callable) -> float:
	return na_tela.call(to_global(pessoas[quem].position + Vector3(0, 1.1, 0))).distance_to(onde)


func avancar(dt: float, na_tela: Callable, tela: Control) -> void:
	_tempo += dt
	if not _dormindo:
		_conversar(dt)
	_jogar(dt)
	for quem in pessoas.size():
		if not _aqui[quem]:
			continue
		var b := pessoas[quem]
		b.falando = quem == _falando
		var olha := _falando if quem != _falando else _para if _para >= 0 else _antes
		b.olha = 0.0 if _dormindo or b.tragada > 0.0 or olha < 0 or olha == quem else _rumo(quem, olha)
		# Entre uma fala e outra o Bud puxa e solta.
		var puxa := fposmod(_tempo, 8.0)
		b.tragada = move_toward(b.tragada, 1.0 if quem == BUD and puxa < 1.7 and not b.falando and b.pega == 0 and not _dormindo else 0.0, dt * 1.6)
		b.avancar(dt, 0.0, false)
	_seta.visible = presentes().size() > 1 and not _dormindo
	_seta.position = cabeca(_quem_vai) + Vector3(0, 0.35 + 0.12 * sin(_tempo * 4.0), 0)
	_seta.rotation.y = _tempo * 1.8
	_por_o_balao(na_tela, tela)


func _rumo(de: int, para: int) -> float:
	var d := pessoas[para].position - pessoas[de].position
	return clampf(wrapf(atan2(d.x, d.z) - pessoas[de].rotation.y, -PI, PI), -1.0, 1.0)


func _conversar(dt: float) -> void:
	_falta -= dt
	if _falta > 0.0:
		return
	if _falando >= 0:
		_antes = _falando
		_falando = -1
		_balao.hide()
		_falta = ENTRE_FALAS
		if _fala >= _conversa.size() - 1:
			_conversa = []
			_falta = PAUSA
		return
	if _conversa.is_empty():
		_conversa = _sortear()
		_fala = -1
	elif _fala >= _conversa.size() - 1:
		_fala = -1
	_fala += 1
	var f: Array = _conversa[_fala]
	_falando = f[0]
	_falta = 1.5 + 0.05 * f[1].length()
	_texto.text = f[1]
	_balao.add_theme_stylebox_override("panel", Tela.caixa(Color("fff9ee"), CORES[_falando], 3, 12, 6))
	_balao.reset_size()
	_balao.show()
	if f.size() > 2 and f[2] == "riso":
		for quem in pessoas.size():
			if quem != _falando:
				pessoas[quem].rir()
	elif f.size() > 2:
		_de = _falando
		_para = f[3]
		_voo = -0.6
		_falta = maxf(_falta, 0.6 + VOO + MASTIGA)


## Cada conversa sai uma vez antes de repetir. Sozinho, o Bud fala consigo;
## acompanhado, só valem as que têm mais alguém.
func _sortear() -> Array:
	var serve := func(i: int) -> bool:
		var dentro: Array = CONVERSAS[i].map(func(f: Array) -> int: return f[0])
		var so_ele := dentro.all(func(q: int) -> bool: return q == BUD)
		return so_ele == (presentes().size() == 1) and dentro.all(func(q: int) -> bool: return _aqui[q])
	if not _monte.any(serve):
		_monte.assign(range(CONVERSAS.size()))
		_monte.shuffle()
	var qual: int = _monte.filter(serve)[0]
	_monte.erase(qual)
	return CONVERSAS[qual]


## O biscoito sai da mão, faz um arco, é pego no ar e comido.
func _jogar(dt: float) -> void:
	if _para < 0:
		return
	_voo += dt
	var quem_pega := pessoas[_para]
	pessoas[_de].pega = 1 if _voo < 0.05 else 0
	quem_pega.pega = 1 if _voo < VOO + 0.2 else 2
	_biscoito.show()
	var sai := to_local(pessoas[_de].mao())
	var chega := to_local(quem_pega.mao())
	var k := clampf(_voo / VOO, 0.0, 1.0)
	_biscoito.position = sai.lerp(chega, k) + Vector3.UP * 1.3 * sin(k * PI)
	_biscoito.rotation = Vector3(0, 0, k * TAU * 1.5)
	# Some em três mordidas.
	_biscoito.scale = Vector3.ONE * (1.0 - floorf(clampf((_voo - VOO - 0.45) / 0.25, 0.0, 2.0)) * 0.3)
	if _voo >= VOO + MASTIGA:
		quem_pega.pega = 0
		_para = -1
		_biscoito.hide()


func _por_o_balao(na_tela: Callable, tela: Control) -> void:
	if not _balao.visible:
		return
	var onde: Vector2 = na_tela.call(to_global(cabeca(_falando) + Vector3(0, 1.3 if _falando == _quem_vai and _seta.visible else 0.35, 0)))
	var meio := onde - Vector2(_balao.size.x * 0.5, _balao.size.y)
	_balao.position = Vector2(clampf(meio.x, 6.0, maxf(6.0, tela.size.x - _balao.size.x - 6.0)), maxf(38.0, meio.y))
