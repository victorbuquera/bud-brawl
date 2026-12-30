class_name Mestre
extends Node3D
## O Mestre da Brisa, chefe do clã secreto da cidade. Só aparece para quem salta
## do balanço por cima da gangorra: chega correndo de braços para trás, faz
## selos com as mãos, fala difícil e some na fumaça. A hora dele é do Parquinho.

enum Fase { LONGE, CORRENDO, DE_COSTAS, SELOS, FALANDO, SUMINDO }

const ICONE := preload("res://icones/ordem.svg")
const NOME := "Mestre da Brisa"

const CHEGA := 0.75
const DE_COSTAS := 1.0
const SELOS := 1.25
const QUANTOS_SELOS := 4
const SOME := 0.9
## De onde ele vem correndo, a partir do lugar onde para.
const VEM_DE := Vector3(-0.9, 0, 2.5)
## A fumaça abre antes de ele sair de dentro.
const NA_FUMACA := 0.3
const TAMANHO := 1.14
const LETRAS := 42.0
const LARGURA := 480.0

const MANTO := Color("1f5c3a")
const MANTO_ESCURO := Color("143f29")
const FUMACA := Color("dfeee4")
const PELE := Color("c98f62")
const PELO := Color("f4f6f1")
const FAIXA := Color("2b2440")
const PLACA := Color("c3ced6")
const OMBRO := Vector3(0.27, 1.17, 0.0)

const CONVITE: Array[String] = [
	"Cof, cof... Exagerei na entrada.",
	"Bud. Ninguém passa por cima da gangorra sem ser escolhido pela brisa.",
	"Existe um clã. Ele vive escondido nesta cidade, com cara de gente comum. Somos a Ordem da Brisa.",
	"Talvez seja quem vende picolé. Talvez seja quem anda de skate. Talvez seja o cachorro. Não. O cachorro, não.",
	"Você foi escolhido, mas ainda precisa provar o seu valor. Quando a hora chegar, a brisa avisa.",
	"Até lá, guarde este ensinamento: o verdadeiro baseado é a amizade.",
]
const ENSINAMENTOS: Array[String] = [
	"Quem tem pressa come cru. Quem tem larica come do mesmo jeito.",
	"A fumaça sobe porque não deve nada a ninguém.",
	"Se a gangorra desce, alguém subiu. Pense nisso. Eu ainda estou pensando.",
	"O sábio rega a planta. O mais sábio lembra onde deixou o regador.",
	"Já procurei a verdade no mundo inteiro. Estava no outro bolso.",
	"Sua hora vai chegar, Bud. A minha também, mas eu perdi o relógio.",
]

var passeio: Passeio
var _fase := Fase.LONGE
var _t := 0.0
var _idade := 0.0
var _lugar := Vector3.ZERO
var _falas: Array[String] = []
var _qual := 0
var _letras := 0.0
var _ultimo := -1
var _corpo := Node3D.new()
var _cabeca := Node3D.new()
var _bracos: Array[Node3D] = []
var _pes: Array[Node3D] = []
var _maos: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _dedos: Node3D
var _painel := PanelContainer.new()
var _fala := Label.new()


func _init(de: Passeio) -> void:
	passeio = de
	scale = Vector3.ONE * TAMANHO
	hide()
	_montar_o_corpo()
	_montar_a_fala()


## Aparece ao lado do Bud. Na primeira vez faz o convite; depois, um ensinamento.
func surgir(onde: Vector3, primeira_vez: bool) -> void:
	_lugar = onde
	_falas = CONVITE.duplicate()
	if not primeira_vez:
		var i := randi() % ENSINAMENTOS.size()
		_ultimo = (i + 1) % ENSINAMENTOS.size() if i == _ultimo else i
		_falas = [ENSINAMENTOS[_ultimo]]
	_qual = 0
	_letras = 0.0
	position = _lugar + VEM_DE
	_mudar(Fase.CORRENDO)
	_fumacear(position, 9)


func botao() -> String:
	if _fase != Fase.FALANDO:
		return ""
	return "Continuar" if _qual < _falas.size() - 1 else "Falou, mestre!"


## Com a frase pela metade, mostra o resto; com ela inteira, passa adiante.
func continuar() -> void:
	if _fase != Fase.FALANDO:
		return
	if _letras < _falas[_qual].length():
		_letras = _falas[_qual].length()
		return
	passeio.jogo.sons.tocar("toque")
	_qual += 1
	_letras = 0.0
	if _qual >= _falas.size():
		sumir()


func sumir() -> void:
	if _fase == Fase.LONGE or _fase == Fase.SUMINDO:
		return
	_painel.hide()
	_mudar(Fase.SUMINDO)


## Some sem cena, para quando o passeio acaba.
func guardar() -> void:
	_fase = Fase.LONGE
	_painel.hide()
	hide()


func foi_embora() -> bool:
	return _fase == Fase.LONGE


func _mudar(para: Fase) -> void:
	_fase = para
	_t = 0.0


func _fumacear(onde: Vector3, quantas: int) -> void:
	passeio._nuvens.sopro(onde + Vector3.UP * 0.7, quantas)
	passeio.jogo.sons.tocar("baforada", 0.7, 5.0)


func avancar(dt: float) -> void:
	if _fase == Fase.LONGE:
		return
	_t += dt
	_idade += dt
	var maos := _em_repouso()
	var inclina := 0.0
	var olha := 0.0
	var passo := 0.0
	_dedos.visible = false
	_painel.visible = _fase == Fase.FALANDO and not passeio.jogo.menu_som.visible
	match _fase:
		Fase.CORRENDO:
			visible = _t > NA_FUMACA
			var k := clampf((_t - NA_FUMACA) / CHEGA, 0.0, 1.0)
			position = (_lugar + VEM_DE).lerp(_lugar, k)
			rotation.y = atan2(-VEM_DE.x, -VEM_DE.z)
			# O tronco vai na frente e os braços ficam para trás.
			inclina = 0.62
			passo = 1.0
			maos = [Vector3(0.36, 1.12, -0.66), Vector3(-0.36, 1.12, -0.66)]
			if k >= 1.0:
				_mudar(Fase.DE_COSTAS)
				passeio.jogo.sons.tocar("pisada_areia", 0.8, 3.0)
				passeio.jogo.fagulhas.estourar(position + Vector3.UP * 0.1, 14, Fagulhas.AREIA, 2.6, 0.15, 0.5, 8.0)
		Fase.DE_COSTAS:
			# Primeiro mostra o símbolo; depois vira de uma vez.
			var vira := smoothstep(0.62, 0.92, _t / DE_COSTAS)
			rotation.y = lerp_angle(rotation.y, lerpf(PI, TAU + _para_o_bud(), vira), 1.0 - exp(-16.0 * dt))
			if _t >= DE_COSTAS:
				_mudar(Fase.SELOS)
		Fase.SELOS:
			maos = _selar(_t / SELOS)
			if _t >= SELOS:
				_mudar(Fase.FALANDO)
				_fumacear(position, 4)
		Fase.FALANDO:
			var antes := floori(_letras / 3.0)
			_letras = minf(_letras + LETRAS * dt, _falas[_qual].length())
			_fala.text = _falas[_qual]
			_fala.visible_characters = floori(_letras)
			var falando := _letras < _falas[_qual].length()
			if falando and floori(_letras / 3.0) != antes:
				passeio.jogo.sons.tocar("toque", 0.55 + 0.1 * (antes % 3), -14.0)
			olha = 0.07 * sin(_idade * 9.0) if falando else 0.0
			# Uma mão alisa a barba, a outra ensina.
			var ensina := Vector3(0.42, 1.42 + 0.06 * sin(_idade * 6.0), 0.4) if falando else Vector3(0.38, 1.1, 0.38)
			maos = [ensina, Vector3(-0.08, 1.02 + 0.09 * sin(_idade * 2.1), 0.44)]
		Fase.SUMINDO:
			maos = _selar(0.99)
			if visible and _t > 0.4:
				hide()
				_fumacear(position, 12)
				passeio.jogo.fagulhas.estourar(position + Vector3.UP, 10, [Planta.CLARO, FUMACA] as Array[Color], 2.6, 0.14, 0.8, 4.0)
			if _t > SOME:
				guardar()
	if _fase != Fase.CORRENDO and _fase != Fase.DE_COSTAS:
		rotation.y = lerp_angle(rotation.y, _para_o_bud(), 1.0 - exp(-10.0 * dt))
	_posar(maos, inclina, olha, passo, dt)


## De frente para o Bud, mas com o rosto aberto para a câmera.
func _para_o_bud() -> float:
	return PI * 0.15


func _em_repouso() -> Array[Vector3]:
	return [Vector3(0.36, 0.78, 0.16), Vector3(-0.36, 0.78, 0.16)]


## Um selo por batida: as mãos se juntam, trocam de lugar e soltam faísca.
func _selar(k: float) -> Array[Vector3]:
	var n := mini(floori(k * QUANTOS_SELOS), QUANTOS_SELOS - 1)
	var dentro := k * QUANTOS_SELOS - n
	var abre := 0.2 * (1.0 - smoothstep(0.0, 0.35, dentro))
	var meio := Vector3([0.0, 0.09, -0.09, 0.0][n], [1.06, 1.2, 0.98, 1.26][n], 0.52)
	_dedos.visible = abre < 0.05
	_dedos.position = meio
	_dedos.rotation = Vector3(-0.35, 0, [0.0, 0.8, -0.8, 0.0][n])
	if _fase == Fase.SELOS and n != _qual_selo:
		_qual_selo = n
		passeio.jogo.sons.tocar("escolher", 1.0 + 0.18 * n, -4.0)
		passeio.jogo.fagulhas.estourar(to_global(meio), 5, [Color("b8ffcf"), Color.WHITE] as Array[Color], 1.8, 0.1, 0.35)
	return [meio + Vector3(0.05 + abre, 0, 0), meio - Vector3(0.05 + abre, 0, 0)]


var _qual_selo := -1

func _posar(maos: Array[Vector3], inclina: float, olha: float, passo: float, dt: float) -> void:
	if _fase != Fase.SELOS:
		_qual_selo = -1
	var logo := 1.0 - exp(-22.0 * dt)
	_corpo.rotation.x = lerpf(_corpo.rotation.x, inclina, 1.0 - exp(-14.0 * dt))
	_corpo.position.y = 0.05 * absf(sin(_t * 17.0)) * passo + 0.012 * sin(_idade * 2.4)
	# A cabeça levanta para a câmera, que olha de cima.
	_cabeca.rotation = Vector3(-0.42 - _corpo.rotation.x * 0.7 + olha, 0, 0.05 * sin(_idade * 1.3))
	for i in 2:
		_maos[i] = _maos[i].lerp(maos[i], logo)
		var ombro := OMBRO * Vector3(1.0 - 2.0 * i, 1, 1)
		var vai := _maos[i] - ombro
		var frente := vai.normalized()
		var lado := Vector3.UP.cross(frente)
		lado = lado.normalized() if lado.length() > 0.05 else Vector3.RIGHT
		_bracos[i].transform = Transform3D(Basis(lado, frente.cross(lado), frente * vai.length()), ombro)
		var ciclo := _t * 17.0 + PI * i
		_pes[i].position = Vector3(0.13 * (1.0 - 2.0 * i), 0.05 + 0.2 * maxf(0.0, sin(ciclo)) * passo, 0.1 + 0.34 * cos(ciclo) * passo)


# --- O desenho

func _montar_o_corpo() -> void:
	add_child(_corpo)
	_peca(_desenhar_o_manto(), _corpo)
	_peca(_desenhar_a_cabeca(), _cabeca)
	_cabeca.position = Vector3(0, 1.42, 0.02)
	_corpo.add_child(_cabeca)
	for i in 2:
		var braco := Node3D.new()
		_corpo.add_child(braco)
		var m := Malha.new()
		# De um metro: quem estica até a mão é a pose.
		m.vara(Vector3.ZERO, Vector3(0, 0, 0.86), 0.12, 0.19, 9, MANTO)
		m.vara(Vector3(0, 0, 0.8), Vector3(0, 0, 0.88), 0.196, 0.2, 9, FUMACA)
		m.bola(Vector3(0, 0, 0.97), Vector3(0.09, 0.09, 0.13), 7, 5, PELE)
		_peca(m.pronta(), braco)
		_bracos.append(braco)
		var pe := Node3D.new()
		add_child(pe)
		m = Malha.new()
		m.caixa(Vector3(0, -0.02, 0.04), Vector3(0.16, 0.05, 0.3), Color("6b4a35"))
		m.bola(Vector3(0, 0.03, 0.04), Vector3(0.075, 0.06, 0.13), 6, 4, PELE)
		_peca(m.pronta(), pe)
		_pes.append(pe)
	_dedos = Node3D.new()
	_corpo.add_child(_dedos)
	var d := Malha.new()
	for x: float in [-0.03, 0.03]:
		d.vara(Vector3(x, 0.04, 0), Vector3(x, 0.3, 0), 0.034, 0.028, 5, PELE)
	d.bola(Vector3.ZERO, Vector3(0.13, 0.1, 0.11), 7, 5, PELE)
	_peca(d.pronta(), _dedos)
	var s := Malha.new()
	s.disco(0.5, 0.03, 14, Color(0.2, 0.15, 0.32))
	_peca(s.pronta(), self)


func _peca(malha: ArrayMesh, pai: Node3D) -> void:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(no)


## Largura do manto em cada altura, do chão ao pescoço.
const PERFIL: Array[Vector2] = [Vector2(0.52, 0.07), Vector2(0.5, 0.13), Vector2(0.4, 0.55), Vector2(0.33, 0.95), Vector2(0.31, 1.18), Vector2(0.16, 1.34)]
const GOMOS := 18

func _desenhar_o_manto() -> ArrayMesh:
	var m := Malha.new()
	for j in PERFIL.size() - 1:
		for i in GOMOS:
			var p: Array[Vector3] = []
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				p.append(_no_manto(TAU * c.x / GOMOS, PERFIL[c.y], c.x))
			var fora := p[0] + p[1] + p[2] + p[3]
			fora.y = 0.0
			m.quadro(p[0], p[1], p[2], p[3], fora + Vector3.UP * 0.2, FUMACA if j == 0 else MANTO if i % 2 else MANTO.lerp(MANTO_ESCURO, 0.45))
	# As folhas, como estampa: três na barra da frente, nos lados e nos ombros.
	for f: Vector3 in [Vector3(0.12, 0.33, 0.27), Vector3(0.36, 0.62, 0.2), Vector3(0.62, 0.3, 0.27), Vector3(0.88, 0.33, 0.27), Vector3(0.64, 0.86, 0.17), Vector3(0.38, 0.26, 0.24)]:
		_estampar(m, TAU * f.x, f.y, f.z)
	# Nas costas, só o símbolo.
	m.transformacao = _na_pele(-PI * 0.5, 0.66, 0.05)
	simbolo(m, 0.34, FUMACA)
	m.transformacao = Transform3D.IDENTITY
	return m.pronta()


func _no_manto(a: float, corte: Vector2, i: int) -> Vector3:
	var r := corte.x * (1.0 + (0.05 if i % 2 else -0.03) * smoothstep(0.9, 0.1, corte.y))
	return Vector3(cos(a) * r, corte.y, sin(a) * r * 0.9)


## Um lugar encostado no pano: x para o lado, y para cima e z para fora.
func _na_pele(a: float, alto: float, folga: float) -> Transform3D:
	var r := 0.0
	var cai := 0.0
	for j in range(1, PERFIL.size()):
		if alto <= PERFIL[j].y:
			r = remap(alto, PERFIL[j - 1].y, PERFIL[j].y, PERFIL[j - 1].x, PERFIL[j].x)
			cai = (PERFIL[j - 1].x - PERFIL[j].x) / (PERFIL[j].y - PERFIL[j - 1].y)
			break
	var fora := Vector3(cos(a), cai, sin(a)).normalized()
	var lado := Vector3.UP.cross(fora).normalized()
	return Transform3D(Basis(lado, fora.cross(lado), fora), Vector3(cos(a) * r, alto, sin(a) * r * 0.9) + fora * folga)


func _estampar(m: Malha, a: float, alto: float, tamanho: float) -> void:
	m.transformacao = _na_pele(a, alto - tamanho * 0.35, 0.03) * Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.UP), Vector3.ZERO)
	Planta.folha(m, tamanho, FUMACA, FUMACA.darkened(0.14), 0.15)
	m.transformacao = Transform3D.IDENTITY


## A marca da Ordem, de frente para +z: uma folha de cinco dedos dentro de um
## fio de fumaça que nasce no cabo, dá a volta e termina enrolado.
static func simbolo(m: Malha, tamanho: float, cor: Color) -> void:
	for dedo in 5:
		var a := (dedo - 2) * 0.62
		var alto := tamanho * [0.36, 0.52, 0.66, 0.52, 0.36][dedo] as float
		var vai := Vector3(sin(a), cos(a), 0)
		var lado := Vector3(vai.y, -vai.x, 0) * alto * 0.17
		var pe := Vector3(0, -tamanho * 0.22, 0)
		m.quadro(pe, pe + vai * alto * 0.5 + lado, pe + vai * alto, pe + vai * alto * 0.5 - lado, Vector3.BACK, cor)
	var pontos := volta_de_fumaca()
	for i in pontos.size() - 1:
		var a := pontos[i] * tamanho
		var b := pontos[i + 1] * tamanho
		var na := Vector2(b.y - a.y, a.x - b.x).normalized()
		var nb := na
		if i < pontos.size() - 2:
			var c := pontos[i + 2] * tamanho
			nb = (na + Vector2(c.y - b.y, b.x - c.x).normalized()).normalized()
		if i > 0:
			var z := pontos[i - 1] * tamanho
			na = (na + Vector2(a.y - z.y, z.x - a.x).normalized()).normalized()
		na *= tamanho * grossura(float(i) / (pontos.size() - 1))
		nb *= tamanho * grossura(float(i + 1) / (pontos.size() - 1))
		m.quadro(Vector3(a.x + na.x, a.y + na.y, 0), Vector3(b.x + nb.x, b.y + nb.y, 0), Vector3(b.x - nb.x, b.y - nb.y, 0), Vector3(a.x - na.x, a.y - na.y, 0), Vector3.BACK, cor)


static func volta_de_fumaca() -> Array[Vector2]:
	var pontos: Array[Vector2] = []
	# Do cabo da folha, uma volta quase inteira por fora.
	for i in 25:
		var k := i / 24.0
		var a := -PI * 0.5 + k * TAU * 0.93
		pontos.append(Vector2(cos(a), sin(a)) * lerpf(0.24, 0.92, 1.0 - pow(1.0 - k, 3.0)))
	# E a ponta enrola para fora.
	var fim := pontos[-1]
	var meio := fim + Vector2(0.24, 0.0)
	for i in range(1, 13):
		var k := i / 12.0
		var a := PI + k * TAU * 0.85
		pontos.append(meio + Vector2(cos(a), sin(a)) * lerpf(0.24, 0.07, k))
	return pontos


static func grossura(k: float) -> float:
	return lerpf(0.03, 0.095, sin(k * PI * 0.9))


func _desenhar_a_cabeca() -> ArrayMesh:
	var m := Malha.new()
	m.bola(Vector3(0, 0.14, 0), Vector3(0.27, 0.29, 0.26), 14, 9, PELE)
	m.bola(Vector3(0, 0.1, 0.27), Vector3(0.05, 0.06, 0.06), 6, 4, PELE.darkened(0.12))
	for s: float in [-1.0, 1.0]:
		m.bola(Vector3(s * 0.27, 0.12, 0), Vector3(0.05, 0.08, 0.06), 6, 4, PELE)
		# Olho vermelho e meio fechado, sobrancelha caída.
		m.bola(Vector3(s * 0.1, 0.17, 0.225), Vector3(0.062, 0.05, 0.04), 8, 5, Color("ff5a5a"))
		m.bola(Vector3(s * 0.1, 0.162, 0.255), Vector3(0.024, 0.024, 0.02), 6, 4, Tela.ESCURO)
		m.bola(Vector3(s * 0.1, 0.205, 0.228), Vector3(0.07, 0.032, 0.048), 8, 4, PELE.darkened(0.14))
		m.vara(Vector3(s * 0.04, 0.245, 0.27), Vector3(s * 0.24, 0.2, 0.25), 0.035, 0.012, 5, PELO)
		# Bigode comprido.
		m.vara(Vector3(s * 0.02, 0.05, 0.28), Vector3(s * 0.19, -0.12, 0.27), 0.04, 0.012, 5, PELO)
		m.bola(Vector3(s * 0.2, 0.1, -0.08), Vector3(0.12, 0.17, 0.18), 7, 5, PELO)
	m.bola(Vector3(0, 0.2, -0.09), Vector3(0.28, 0.26, 0.24), 10, 6, PELO)
	m.bola(Vector3(0, 0.5, -0.08), Vector3(0.11, 0.11, 0.11), 8, 5, PELO)
	m.vara(Vector3(0, 0.4, -0.08), Vector3(0, 0.44, -0.08), 0.07, 0.07, 7, FAIXA)
	# A barba desce até o peito.
	m.vara(Vector3(0, 0.04, 0.16), Vector3(0, -0.42, 0.34), 0.19, 0.03, 9, PELO)
	m.bola(Vector3(0, 0.02, 0.17), Vector3(0.2, 0.11, 0.1), 9, 5, PELO)
	# A faixa de ninja, com a placa e as pontas soltas atrás.
	for i in 16:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		var de := Vector3(cos(a) * 0.295, 0, sin(a) * 0.285)
		var ate := Vector3(cos(b) * 0.295, 0, sin(b) * 0.285)
		m.quadro(de + Vector3(0, 0.265, 0), ate + Vector3(0, 0.265, 0), ate * 0.94 + Vector3(0, 0.375, 0), de * 0.94 + Vector3(0, 0.375, 0), de + ate, FAIXA)
	for s: float in [-1.0, 1.0]:
		m.quadro(Vector3(0, 0.34, -0.29), Vector3(s * 0.05, 0.28, -0.3), Vector3(s * 0.2, 0.14, -0.42), Vector3(s * 0.12, 0.13, -0.42), Vector3(0, 0.3, -1), FAIXA)
		m.quadro(Vector3(0, 0.34, -0.29), Vector3(s * 0.05, 0.28, -0.3), Vector3(s * 0.2, 0.14, -0.42), Vector3(s * 0.12, 0.13, -0.42), Vector3(0, -0.3, 1), FAIXA)
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0.325, 0.292))
	m.caixa(Vector3.ZERO, Vector3(0.3, 0.14, 0.03), PLACA)
	m.transformacao = m.transformacao * Transform3D(Basis(), Vector3(-0.015, 0, 0.02))
	simbolo(m, 0.062, Tela.ESCURO)
	m.transformacao = Transform3D.IDENTITY
	return m.pronta()


# --- A fala

func _montar_a_fala() -> void:
	_painel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_painel.add_theme_stylebox_override("panel", Tela.caixa(Color(Tela.FUNDO, 0.97), Color("7fd39a"), 3, 20, 16))
	Tela._solta(_painel)
	var coluna := Tela._solta(VBoxContainer.new())
	coluna.add_theme_constant_override("separation", 8)
	_painel.add_child(coluna)
	var linha := Tela._solta(HBoxContainer.new())
	linha.add_theme_constant_override("separation", 10)
	coluna.add_child(linha)
	linha.add_child(Tela._imagem(ICONE, 44))
	var nome := Label.new()
	Tela._texto(nome, 20)
	nome.text = NOME
	nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nome.add_theme_color_override("font_color", Color("a8f0be"))
	linha.add_child(nome)
	Tela._texto(_fala, 21)
	_fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fala.custom_minimum_size = Vector2(LARGURA, 96)
	coluna.add_child(_fala)
	_painel.hide()
	var botao_de_baixo := passeio._acao
	var onde := botao_de_baixo.get_parent()
	onde.add_child(_painel)
	onde.move_child(_painel, passeio._assento.get_index())
