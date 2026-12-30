class_name Salas
extends RefCounted
## O desenho das salas do prédio que aparecem na vitrine da loja: o que é fixo,
## o que muda com o jogo e o objeto que cada melhoria das árvores põe ali.
## Tudo no espaço da própria sala, de frente para +Z.

## Coluna e andar de cada sala, como num prédio cortado ao meio.
const LUGARES := {
	"loja": Vector2(0, 0), "vitrine": Vector2(1, 0), "alcapao": Vector2(2, 0),
	"quente": Vector2(0, 1), "prensa": Vector2(1, 1), "quarto": Vector2(2, 1),
	"fria": Vector2(0, 2), "bancada": Vector2(1, 2), "porta": Vector2(2, 2),
	"sol": Vector2(0, 3), "festa": Vector2(1, 3), "antena": Vector2(2, 3),
}
const LADO := 18.0
const CEU := { "sol": Color("7cc8ee"), "festa": Color("35296b"), "antena": Color("e88a6a") }
const ESCURO := Color("1c142b")
## Onde o Bud espera em cada sala, e para onde olha.
const BUD := {
	"loja": [Vector3(0, 0.25, -0.7), 0.0], "vitrine": [Vector3(-4.2, 0, 1.0), 0.5], "alcapao": [Vector3(-3.3, 0, 1.2), 1.4],
	"quente": [Vector3(-5.0, 0, 0.9), 0.5], "prensa": [Vector3(-2.7, 0, 1.0), 0.6], "quarto": [Vector3(-1.0, 0, -0.72), 0.0],
	"fria": [Vector3(-3.5, 0, 1.7), 0.5], "bancada": [Vector3(-2.3, 0, 1.6), 0.6], "porta": [Vector3(-2.9, 0, 0.8), 0.9],
	"sol": [Vector3(-4.6, 0, 1.0), 0.5], "festa": [Vector3(-3.1, 0, 0.6), 0.9], "antena": [Vector3(-2.9, 0, 0.9), 0.7],
}
## Sala, lugar e giro do objeto de cada melhoria. Vaso novo já é o próprio vaso
## e a prateleira é a vaga que se abre.
const OBJETOS := {
	"troco": ["vitrine", Vector3(3.9, 0, 2.0), -0.15], "guardado": ["alcapao", Vector3(3.5, 0, -0.6), -0.2], "fundo": ["alcapao", Vector3(3.3, 0, 1.9), -0.3],
	"raiz": ["quente", Vector3(3.6, 0, 2.0), 0.0], "calor": ["quente", Vector3(-1.2, 0, 1.7), 0.0], "cha": ["quarto", Vector3(3.0, 0, 0.4), 0.0],
	"prensa": ["prensa", Vector3(0, 0, -0.6), 0.0], "rosin": ["prensa", Vector3(5.6, 1.19, 0.3), -0.3], "chapa": ["prensa", Vector3(4.2, 0, 0.3), -0.2], "ferramenta": ["prensa", Vector3(-4.3, 3.7, -2.75), 0.0],
	"cida": ["bancada", Vector3(-4.4, 0, 0.0), 0.25], "ralado": ["bancada", Vector3(4.4, 0, 0.0), -0.25],
	"seda": ["bancada", Vector3(0, 0, -0.4), 0.0],
	"roxa": ["fria", Vector3(-5.1, 0, -0.3), 0.0], "geada": ["fria", Vector3(5.0, 0, -0.3), 0.0],
	"vento": ["sol", Vector3(0, 1.3, -2.7), 0.0], "convite": ["festa", Vector3(0, 5.1, -1.6), 0.0], "fama": ["festa", Vector3(4.6, 0, -0.9), -0.3],
}
## O que não tem objeto próprio, e onde aparece.
const SEM_OBJETO := { "prateleira": "vitrine", "vaso_frio": "fria", "vaso_sol": "sol" }
## Com a vitrine baixinha, quanto a câmera sobe e recua para caber o que é alto.
const FOLGA := {
	"vitrine": Vector2(0.2, 4), "prensa": Vector2(0.6, 4), "quarto": Vector2(0.55, 4), "bancada": Vector2(0.9, 6),
	"porta": Vector2(0.8, 5), "sol": Vector2(0.3, 2), "festa": Vector2(0.8, 6), "antena": Vector2(1.5, 9),
}
const MADEIRA := Color("9a6238")
const METAL := Color("b9c6d6")
const CHUMBO := Color("4a4260")
const OURO := Color("ffcf33")
const FLORES_DA_VAGA: Array[float] = [-2.7, 0.0, 2.7]
const CORES: Array[Color] = [Color("e8505b"), Color("3fa9e8"), Color("7ed957"), Color("b06fe0"), OURO]


static func origem(sala: String) -> Vector3:
	return Vector3(LUGARES[sala].x * LADO, LUGARES[sala].y * LADO, 0)


static func sala_do(chave: String) -> String:
	return OBJETOS[chave][0] if OBJETOS.has(chave) else SEM_OBJETO[chave]


## O que nunca muda na sala.
static func fixo(m: Malha, sala: String) -> void:
	match sala:
		"vitrine":
			Vitrine._piso(m, 0.0, Color("8a5236"))
			Vitrine._parede(m, 0.0, Color("6b3f78"), Color("4a2c4a"))
			Vitrine._luzinhas(m, 0.0, 7.4)
		"alcapao":
			Vitrine._piso(m, 0.0, Color("a8683c"))
			Vitrine._parede(m, 0.0, Color("2f6b50"), Color("7c4a2c"))
			m.caixa(Vector3(0, 0.6, 3.9), Vector3(9.0, 1.2, 0.9), Color("8a5230"))
		"prensa":
			Vitrine._piso(m, 0.0, Color("6f6a78"))
			Vitrine._parede(m, 0.0, Color("8a4b3c"), Color("4a3038"))
			_painel_de_ferramentas(m)
			_corpo_da_prensa(m)
			m.caixa(Vector3(4.2, 0.55, 0.3), Vector3(2.5, 1.1, 1.3), CHUMBO)
			m.caixa(Vector3(4.2, 1.14, 0.3), Vector3(2.7, 0.1, 1.5), METAL)
		"quarto":
			Vitrine._piso(m, 0.0, Color("b57f4c"))
			Vitrine._parede(m, 0.0, Color("5a4a8a"), Color("3b2f5c"))
			_sofa(m, Vector3(-0.4, 0, -1.1))
			m.transformacao = Transform3D(Basis.IDENTITY, Vector3(-0.2, 0, 2.2))
			m.disco(2.4, 0.03, 20, Color("e8505b"))
			m.disco(1.9, 0.045, 20, Color("fdf0c8"))
			m.disco(1.4, 0.06, 20, Color("3f9e5b"))
			m.transformacao = Transform3D.IDENTITY
			m.vara(Vector3(-4.7, 0, -1.2), Vector3(-4.7, 3.6, -1.2), 0.06, 0.05, 6, CHUMBO)
			m.vara(Vector3(-4.7, 3.4, -1.2), Vector3(-4.7, 4.3, -1.2), 0.75, 0.42, 10, Color("ffe58a"))
			m.vara(Vector3(-4.7, 0, -1.2), Vector3(-4.7, 0.1, -1.2), 0.5, 0.5, 10, CHUMBO)
			_mesinha(m, Vector3(3.0, 0, 0.4))
			_janela(m)
		"fria":
			Vitrine._piso(m, 0.0, Color("8fb4c8"))
			Vitrine._parede(m, 0.0, Color("4f86b8"), Color("35608f"))
			_ar_gelado(m)
			_mesa(m, Color("d6ecf7"), Color("6fa6c8"))
		"bancada":
			Vitrine._piso(m, 0.0, Color("8794a0"))
			Vitrine._parede(m, 0.0, Color("3f8a8a"), Color("2b5f66"))
			_laboratorio(m)
			for x: float in [-4.4, 4.4]:
				_pedestal(m, Vector3(x, 0, 0), 0.75, Color("35528f"))
		"porta":
			Vitrine._piso(m, 0.0, Color("5f5468"))
			Vitrine._parede(m, 0.0, Color("4a3f58"), Color("352b42"))
			_teias(m)
		"sol", "festa", "antena":
			_terraco(m, sala)


## Resumo do que muda na sala: se não mudou, não se desenha de novo.
## O quartinho cresce: de que lado mora cada pessoa que se libera, e até onde
## vai a parede antes e depois.
const LADO_DE := { 1: -1.0, 2: 1.0 }
const FECHADO := 5.7
const ABERTO := 8.7


static func estado(sala: String, p: Progresso) -> String:
	var d := p.predio
	match sala:
		"vitrine":
			return str([p.vagas(), d.vitrine, d.escondido, d.vitrine.map(func(f: int) -> bool: return f >= 0 and p.tem(f) > 0)])
		"alcapao":
			return str([d.escondido, d.bilhete, p.estoque])
		"prensa":
			return "mesa" + str(d.extratos)
		"bancada":
			return str(d.pistas[1])
		"porta":
			return str([d.cofre, d.pistas])
		"festa":
			return str([d.festa.get("quem", -1), d.festa.get("feita", false)])
		"antena":
			return str([d.antena, d.pecas])
		"quarto":
			return str([p.pode_escalar(1), p.pode_escalar(2), p.cidade.skate])
	return ""


static func vivo(m: Malha, sala: String, p: Progresso) -> void:
	var d := p.predio
	match sala:
		"quarto":
			for quem: int in LADO_DE:
				_lado_do_quarto(m, LADO_DE[quem], p.pode_escalar(quem))
			# Com a câmera mais longe, o chão precisa vir mais para a frente.
			for i in 12:
				for j in 4:
					m.caixa(Vector3(-8.25 + i * 1.5, -0.05, 12.0 + j * 2.0), Vector3(1.44, 0.1, 1.94), Color("3a2415").darkened(0.08 * ((i * 5 + j * 3) % 3)))
			if p.pode_escalar(1):
				_canto_da_cida(m)
			if p.pode_escalar(2):
				_canto_do_ralado(m, p)
		"vitrine":
			for i in Predio.VAGAS:
				_vaga(m, FLORES_DA_VAGA[i], i < p.vagas(), -1 if d.escondido or d.vitrine[i] < 0 or p.tem(d.vitrine[i]) <= 0 else d.vitrine[i])
		"alcapao":
			_alcapao(m, d.escondido, not d.bilhete, p.estoque)
		"prensa":
			m.transformacao = Transform3D(Basis.IDENTITY, Vector3.ZERO)
			Extracao.mesa(m, p)
		"porta":
			_porta(m, d.cofre, d.pistas)
		"festa":
			_mesa_da_festa(m, d.festa)
		"antena":
			_antena(m, d.antena, d.pecas)


static func _pedestal(m: Malha, onde: Vector3, alto: float, cor: Color) -> void:
	m.vara(onde, onde + Vector3.UP * 0.14, 0.85, 0.8, 14, cor.darkened(0.3))
	m.vara(onde + Vector3.UP * 0.14, onde + Vector3.UP * alto, 0.62, 0.55, 14, cor)
	m.vara(onde + Vector3.UP * alto, onde + Vector3.UP * (alto + 0.12), 0.76, 0.76, 14, OURO)


static func _mesa(m: Malha, tampo: Color, pe: Color) -> void:
	m.caixa(Vector3(0, 0.93, -0.7), Vector3(8.2, 0.14, 1.7), tampo)
	for x: float in [-3.8, 0.0, 3.8]:
		m.caixa(Vector3(x, 0.43, -0.7), Vector3(0.24, 0.86, 1.4), pe)


static func _mesinha(m: Malha, onde: Vector3) -> void:
	m.vara(onde + Vector3.UP * 0.75, onde + Vector3.UP * 0.86, 1.15, 1.15, 16, MADEIRA.lightened(0.2))
	m.vara(onde, onde + Vector3.UP * 0.75, 0.16, 0.12, 8, MADEIRA.darkened(0.25))
	m.vara(onde, onde + Vector3.UP * 0.08, 0.6, 0.5, 12, MADEIRA.darkened(0.25))


static func _sofa(m: Malha, onde: Vector3) -> void:
	var cor := Color("8e5bd6")
	m.caixa(onde + Vector3(0, 0.26, 0.1), Vector3(4.6, 0.4, 1.7), cor.darkened(0.25))
	m.caixa(onde + Vector3(0, 1.15, -0.65), Vector3(4.6, 1.7, 0.45), cor.darkened(0.1))
	for x: float in [-1.0, 1.0]:
		m.bola(onde + Vector3(x, 0.44, 0.2), Vector3(1.05, 0.17, 0.85), 14, 6, cor.lightened(0.14))
		m.caixa(onde + Vector3(x * 2.3, 0.62, 0.05), Vector3(0.5, 1.1, 1.75), cor)
		m.vara(onde + Vector3(x * 2.3, 1.17, -0.82), onde + Vector3(x * 2.3, 1.17, 0.95), 0.3, 0.3, 10, cor.lightened(0.1))
		for z: float in [-0.6, 0.8]:
			m.vara(onde + Vector3(x * 2.0, 0, z), onde + Vector3(x * 2.0, 0.1, z), 0.09, 0.12, 6, MADEIRA)
	m.transformacao = Transform3D(Basis(Vector3.BACK, 0.35), onde + Vector3(1.45, 0.95, -0.2))
	m.bola(Vector3.ZERO, Vector3(0.45, 0.42, 0.2), 8, 6, OURO)
	m.transformacao = Transform3D.IDENTITY


## A parede do lado: perto do sofá enquanto ninguém mora ali, longe depois.
## É grossa e escura na frente, como casa de boneca cortada.
static func _lado_do_quarto(m: Malha, lado: float, aberto: bool) -> void:
	var x := ABERTO if aberto else FECHADO
	m.caixa(Vector3(lado * (x + 6.0), 6.5, 0.6), Vector3(12.0, 14.0, 7.4), Color("241a38"))
	for i in 7:
		m.caixa(Vector3(lado * x, 6.5, -2.5 + i), Vector3(0.12, 14.0, 0.94), Color("5b4a78").darkened(0.06 * (i % 2)))
		m.caixa(Vector3(lado * (x - 0.04), 0.8, -2.5 + i), Vector3(0.16, 1.6, 0.94), Color("4a3658").darkened(0.1 * (i % 2)))


## Poltrona de crochê, o globo do bingo na banqueta e um retrato na parede.
static func _canto_da_cida(m: Malha) -> void:
	var c := Vector3(-5.9, 0, 0.6)
	var rosa := Color("ff9ab8")
	m.caixa(c + Vector3(0, 0.24, 0), Vector3(1.7, 0.36, 1.5), rosa.darkened(0.2))
	m.bola(c + Vector3(0, 0.44, 0.1), Vector3(0.78, 0.17, 0.7), 12, 6, rosa.lightened(0.2))
	m.caixa(c + Vector3(0, 1.35, -0.6), Vector3(1.7, 1.7, 0.35), rosa.darkened(0.08))
	for x: float in [-0.9, 0.9]:
		m.vara(c + Vector3(x, 0.95, -0.7), c + Vector3(x, 0.95, 0.75), 0.22, 0.22, 10, rosa)
	for i in 3:
		for j in 3:
			m.caixa(c + Vector3(-0.5 + i * 0.5, 1.1 + j * 0.42, -0.4), Vector3(0.44, 0.36, 0.06), [Color("fff4ec"), Color("ffd23f"), Color("6fd0c0")][(i + j) % 3])
	# O novelo no chão, com o fio subindo até o colo.
	m.bola(c + Vector3(1.25, 0.24, 0.9), Vector3.ONE * 0.24, 10, 6, Color("e8505b"))
	m.vara(c + Vector3(1.2, 0.42, 0.9), c + Vector3(0.25, 0.9, 0.6), 0.02, 0.02, 4, Color("e8505b"))
	var g := Vector3(-7.5, 0, -1.9)
	m.vara(g, g + Vector3.UP * 1.5, 0.5, 0.45, 10, MADEIRA)
	m.vara(g + Vector3(-0.6, 2.2, 0), g + Vector3(0.6, 2.2, 0), 0.05, 0.05, 6, OURO)
	for x: float in [-0.6, 0.6]:
		m.vara(g + Vector3(x, 1.5, 0), g + Vector3(x, 2.25, 0), 0.06, 0.06, 6, OURO)
	for i in 9:
		m.bola(g + Vector3(cos(i * 0.7) * 0.36, 2.2 + 0.36 * sin(i * 0.7), 0.1 * (i % 3)), Vector3.ONE * 0.2, 8, 5, [Color("e8505b"), Color("ffd23f"), Color("4fb84a"), Color("5aa9ff")][i % 4])
	m.caixa(Vector3(-6.7, 4.3, -2.9), Vector3(1.3, 1.6, 0.12), OURO)
	m.caixa(Vector3(-6.7, 4.3, -2.82), Vector3(1.06, 1.36, 0.06), Color("fff4ec"))
	m.bola(Vector3(-6.7, 4.45, -2.78), Vector3(0.3, 0.34, 0.06), 10, 6, Color("c98660"))
	m.bola(Vector3(-6.7, 4.7, -2.77), Vector3(0.36, 0.2, 0.06), 10, 6, Color("e4e0ea"))


## O skate dele na parede, igual ao que está montado, um pufe e uma caixa de som.
static func _canto_do_ralado(m: Malha, p: Progresso) -> void:
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3.ONE * 1.7), Vector3(7.0, 4.3, -2.95))
	Skate.desenhar(m, p.cidade.skate, Color("ff7a2f"))
	m.transformacao = Transform3D.IDENTITY
	var c := Vector3(5.8, 0, 1.2)
	m.bola(c + Vector3.UP * 0.3, Vector3(1.0, 0.33, 0.95), 14, 7, Color("2f9fb0"))
	m.bola(c + Vector3(0.2, 0.75, -0.6), Vector3(0.85, 0.65, 0.42), 12, 7, Color("45bccb"))
	m.caixa(Vector3(7.5, 0.95, -1.9), Vector3(1.2, 1.9, 0.9), Color("2b2636"))
	for y: float in [0.6, 1.4]:
		m.bola(Vector3(7.5, y, -1.43), Vector3(0.4, 0.4, 0.1), 14, 5, Color("6d6780"))
		m.bola(Vector3(7.5, y, -1.36), Vector3(0.15, 0.15, 0.1), 10, 5, Color("ffd23f"))


## Só a moldura e a cortina: o que se vê pelo vidro é de `janela.gd`.
static func _janela(m: Malha) -> void:
	var c := Janela.MEIO
	m.caixa(c, Vector3(3.4, 3.0, 0.2), Color("fdf6e6"))
	m.caixa(c + Vector3(0, 0, 0.2), Vector3(0.12, 2.6, 0.06), Color("fdf6e6"))
	m.caixa(c + Vector3(0, 0, 0.2), Vector3(3.0, 0.12, 0.06), Color("fdf6e6"))
	for x: float in [-1.0, 1.0]:
		for i in 4:
			m.caixa(c + Vector3(x * (1.45 + i * 0.16), -0.1, 0.32), Vector3(0.17, 3.3, 0.1 + 0.08 * (i % 2)), Color("e8505b").darkened(0.12 * (i % 2)))
	m.vara(c + Vector3(-2.3, 1.65, 0.34), c + Vector3(2.3, 1.65, 0.34), 0.06, 0.06, 6, OURO)


## Sala fria: o aparelho sopra lá de cima e o gelo se junta nos cantos.
static func _ar_gelado(m: Malha) -> void:
	m.caixa(Vector3(0, 6.1, -2.6), Vector3(4.6, 1.2, 0.8), Color("eef8ff"))
	for i in 4:
		m.caixa(Vector3(0, 5.72 + i * 0.16, -2.18), Vector3(4.2, 0.06, 0.06), Color("8fb4c8"))
	m.caixa(Vector3(1.8, 6.4, -2.18), Vector3(0.5, 0.24, 0.05), Color("5fd0ff"))
	for i in 9:
		var x := -2.0 + i * 0.5
		m.vara(Vector3(x, 5.5, -2.3), Vector3(x, 5.5 - 0.35 - 0.3 * (i * 7 % 4) / 3.0, -2.3), 0.11, 0.01, 5, Color("d8f3ff"))
	for lado: float in [-1.0, 1.0]:
		for i in 6:
			var a := i * 1.3
			var base := Vector3(lado * 7.0 + cos(a) * 0.8, 0, -1.6 + sin(a) * 0.8)
			m.vara(base, base + Vector3(cos(a) * 0.3, 1.0 + 0.5 * (i % 3), sin(a) * 0.3), 0.3, 0.02, 5, Color("bdeaff") if i % 2 else Color("8fd0f0"))
	# Lâmpadas roxas: o frio e a cor são o que a roxinha pede.
	for x: float in [-2.4, 2.4]:
		m.caixa(Vector3(x, 5.0, -2.75), Vector3(3.4, 0.14, 0.2), Color("d9a8ff"))


static func _painel_de_ferramentas(m: Malha) -> void:
	m.caixa(Vector3(-4.3, 3.7, -2.9), Vector3(3.2, 2.5, 0.12), Color("c98a52"))
	for i in 5:
		for j in 4:
			m.ficha(Vector3(-5.5 + i * 0.6, 2.8 + j * 0.6, -2.82), Vector2(0.05, 0.05), 6, Color("7a4a2a"))


static func _corpo_da_prensa(m: Malha) -> void:
	var c := Vector3(0, 0, -0.6)
	m.caixa(c + Vector3(0, 0.3, 0), Vector3(3.2, 0.6, 1.8), CHUMBO)
	m.caixa(c + Vector3(0, 0.62, 0), Vector3(3.4, 0.1, 2.0), OURO)
	for x: float in [-1.25, 1.25]:
		m.vara(c + Vector3(x, 0.6, 0), c + Vector3(x, 4.3, 0), 0.17, 0.17, 10, METAL)
	m.caixa(c + Vector3(0, 4.35, 0), Vector3(3.3, 0.5, 1.1), Color("e8505b"))
	# A chapa de cima se mexe: é de `extracao.gd`.
	m.caixa(c + Vector3(0, 1.45, 0), Vector3(2.0, 0.26, 1.5), Color("d9693c"))
	m.caixa(c + Vector3(0, 1.1, 0), Vector3(1.0, 0.8, 0.9), CHUMBO.lightened(0.1))
	m.vara(c + Vector3(0, 4.36, 0.55), c + Vector3(0, 4.36, 0.64), 0.42, 0.42, 16, Color("fdf6e6"))
	m.caixa(c + Vector3(0.1, 4.44, 0.66), Vector3(0.3, 0.06, 0.03), Color("21182f"))


static func _vaga(m: Malha, x: float, aberta: bool, flor: int) -> void:
	var c := Vector3(x, 0, -0.9)
	m.caixa(c + Vector3(0, 0.75, 0), Vector3(2.0, 1.5, 1.5), Color("5a3a6b"))
	m.caixa(c + Vector3(0, 1.53, 0), Vector3(2.2, 0.12, 1.7), OURO if aberta else CHUMBO)
	if not aberta:
		for i in 3:
			m.transformacao = Transform3D(Basis(Vector3.BACK, [0.5, -0.45, 0.05][i]), c + Vector3(0, 2.6, 0.5 + 0.08 * i))
			m.caixa(Vector3.ZERO, Vector3(2.5, 0.36, 0.08), MADEIRA.darkened(0.12 * i))
		m.transformacao = Transform3D.IDENTITY
	for lado: float in [-1.0, 1.0]:
		for z: float in [-0.7, 0.7]:
			m.caixa(c + Vector3(lado * 0.98, 2.9, z), Vector3(0.07, 2.7, 0.07), METAL)
	m.caixa(c + Vector3(0, 4.3, 0), Vector3(2.2, 0.14, 1.7), METAL)
	if not aberta:
		return
	m.caixa(c + Vector3(0, 4.2, 0), Vector3(1.5, 0.08, 1.0), Color("fff3c4"))
	m.vara(c + Vector3(0, 1.6, 0), c + Vector3(0, 1.78, 0), 0.78, 0.66, 14, Color("e8505b"))
	if Extracao.tipo_de(flor) > 0:
		m.transformacao = Transform3D(Basis(Vector3.RIGHT, 0.3) * Basis(Vector3.UP, 0.35) * Basis.from_scale(Vector3.ONE * 1.25), c + Vector3(0, 1.85, 0.1))
		Extracao.desenhar(m, Extracao.tipo_de(flor), Extracao.flor_de(flor))
		m.transformacao = Transform3D.IDENTITY
	elif flor >= 0:
		Planta.florada(m, flor, c + Vector3(0, 1.95, 0), 1.9)


static func _alcapao(m: Malha, fechado: bool, bilhete: bool, estoque: Array[int]) -> void:
	var moldura := Color("6b3f25")
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 1.75, 0.03, 0.4), Vector3(0.2, 0.14, 2.8), moldura)
		m.caixa(Vector3(0, 0.03, 0.4 + lado * 1.4), Vector3(3.7, 0.14, 0.2), moldura)
	if fechado:
		for i in 6:
			m.caixa(Vector3(-1.4 + i * 0.56, 0.06, 0.4), Vector3(0.53, 0.1, 2.6), Color("b87440").darkened(0.08 * (i % 2)))
		# O tapete por cima é o disfarce; a argola escapa por um canto.
		m.caixa(Vector3(0.25, 0.14, 0.45), Vector3(3.9, 0.06, 2.5), Color("7a4fb0"))
		m.caixa(Vector3(0.25, 0.18, 0.45), Vector3(3.3, 0.03, 1.9), Color("f6c95c"))
		m.caixa(Vector3(0.25, 0.2, 0.45), Vector3(2.9, 0.03, 1.5), Color("7a4fb0"))
		for i in 9:
			for lado: float in [-1.0, 1.0]:
				m.caixa(Vector3(0.25 + lado * 2.05, 0.13, -0.7 + i * 0.29), Vector3(0.24, 0.03, 0.08), Color("fdf0c8"))
		m.vara(Vector3(-1.72, 0.12, -0.85), Vector3(-1.72, 0.2, -0.85), 0.2, 0.2, 10, OURO)
		return
	m.caixa(Vector3(0, 0.0, 0.4), Vector3(3.3, 0.06, 2.6), Color("120c1e"))
	for i in 4:
		m.caixa(Vector3(0, 0.045, -0.55 + i * 0.6), Vector3(1.2, 0.03, 0.2), Color("7a4a2a").darkened(0.15 * i))
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0, 0.1, -1.1))
	for i in 6:
		m.caixa(Vector3(-1.4 + i * 0.56, 1.3, 0), Vector3(0.53, 2.5, 0.1), Color("b87440").darkened(0.08 * (i % 2)))
	for y: float in [0.5, 2.0]:
		m.caixa(Vector3(0, y, 0.09), Vector3(3.2, 0.22, 0.08), moldura)
	m.transformacao = Transform3D.IDENTITY
	if bilhete:
		m.transformacao = Transform3D(Basis(Vector3.UP, 0.35), Vector3(0.9, 0.12, 0.7))
		m.caixa(Vector3.ZERO, Vector3(0.9, 0.03, 0.65), Color("fdf0c8"))
		for i in 3:
			m.caixa(Vector3(-0.04, 0.02, -0.18 + i * 0.15), Vector3(0.6, 0.02, 0.04), Color("8a5530"))
		m.vara(Vector3(0.32, 0.01, 0.2), Vector3(0.32, 0.05, 0.2), 0.09, 0.09, 8, Color("e8505b"))
		m.transformacao = Transform3D.IDENTITY
	var n := 0
	for flor in estoque.size():
		if estoque[flor] > 0 and n < 8:
			Vitrine._pote(m, Vector3(-3.6 + n * 1.0, 1.2, 3.9), Planta.FLORES[flor], 1.1)
			n += 1


static func _laboratorio(m: Malha) -> void:
	m.caixa(Vector3(0, 0.55, -0.7), Vector3(6.2, 1.1, 1.5), Color("d9e4f0"))
	m.caixa(Vector3(0, 1.14, -0.7), Vector3(6.5, 0.12, 1.7), Color("35528f"))
	for i in 4:
		m.caixa(Vector3(-2.2 + i * 1.46, 0.6, 0.07), Vector3(1.2, 0.7, 0.05), Color("b9c6d6"))
		m.caixa(Vector3(-2.2 + i * 1.46, 0.8, 0.12), Vector3(0.4, 0.08, 0.06), CHUMBO)
	# Dois frascos pingam num terceiro: é ali que duas plantas viram uma.
	for par: Array in [[-1.5, Color("b06fe0")], [1.5, Color("c8f04a")]]:
		var x: float = par[0]
		m.vara(Vector3(x, 1.2, -0.7), Vector3(x, 1.9, -0.7), 0.5, 0.2, 12, par[1])
		m.vara(Vector3(x, 1.9, -0.7), Vector3(x, 2.5, -0.7), 0.13, 0.13, 8, Color("e6f8ff"))
		m.vara(Vector3(x, 2.45, -0.7), Vector3(0, 2.95, -0.7), 0.07, 0.07, 6, Color("e6f8ff"))
	m.vara(Vector3(0, 2.95, -0.7), Vector3(0, 2.3, -0.7), 0.09, 0.09, 6, Color("e6f8ff"))
	m.bola(Vector3(0, 1.72, -0.7), Vector3(0.52, 0.5, 0.52), 12, 8, Color("7ed957"))
	m.vara(Vector3(0, 2.1, -0.7), Vector3(0, 2.4, -0.7), 0.15, 0.2, 8, Color("e6f8ff"))
	m.caixa(Vector3(0, 4.9, -2.9), Vector3(4.4, 1.9, 0.14), Color("21403a"))
	m.caixa(Vector3(0, 3.92, -2.8), Vector3(4.6, 0.12, 0.24), MADEIRA)
	for x: float in [-1.4, 0.0]:
		m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI / 2).scaled(Vector3.ONE), Vector3(x, 4.55, -2.7))
		Planta.folha(m, 0.7, Color("fdf6e6"), Color("d6cfc0"))
	m.transformacao = Transform3D.IDENTITY
	for eixo: Vector3 in [Vector3(0.4, 0.08, 0.04), Vector3(0.08, 0.4, 0.04)]:
		m.caixa(Vector3(-0.7, 4.85, -2.8), eixo, OURO)
	for y: float in [4.75, 4.95]:
		m.caixa(Vector3(0.75, y, -2.8), Vector3(0.4, 0.07, 0.04), OURO)
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(1.55, 4.4, -2.7))
	Planta.folha(m, 0.95, Color("8cf07a"), Color("56c94c"))
	m.transformacao = Transform3D.IDENTITY


static func _teias(m: Malha) -> void:
	for lado: float in [-1.0, 1.0]:
		var canto := Vector3(lado * 4.9, 7.2, -2.8)
		for i in 4:
			var a := PI * 0.5 * i / 3.0
			var ponta := canto + Vector3(-lado * cos(a), -sin(a), 0) * 2.2
			m.vara(canto, ponta, 0.02, 0.02, 3, Color("b9b3c8"))
			for r: float in [0.4, 0.7, 1.0]:
				var b := PI * 0.5 * minf(i + 1, 3) / 3.0
				m.vara(canto.lerp(ponta, r), canto + Vector3(-lado * cos(b), -sin(b), 0) * 2.2 * r, 0.015, 0.015, 3, Color("b9b3c8"))
	for p: Array in [[Vector3(4.2, 0.5, -1.0), 1.0], [Vector3(4.4, 1.3, -1.1), 0.7], [Vector3(-4.9, 0.4, -1.4), 0.8]]:
		m.caixa(p[0], Vector3.ONE * p[1], MADEIRA.darkened(0.2))
		m.caixa(p[0], Vector3(1.04, 0.16, 1.04) * p[1], MADEIRA.darkened(0.45))


static func _porta(m: Malha, aberta: bool, pistas: Array) -> void:
	var ferro := Color("5a5470")
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 1.75, 2.7, -2.6), Vector3(0.4, 5.4, 0.6), ferro.darkened(0.25))
	m.caixa(Vector3(0, 5.5, -2.6), Vector3(3.9, 0.4, 0.6), ferro.darkened(0.25))
	if aberta:
		m.caixa(Vector3(0, 2.7, -2.85), Vector3(3.1, 5.2, 0.1), Color("ffdf7a"))
		for i in 8:
			var a := PI * i / 7.0
			m.triangulo(Vector3(0, 2.6, -2.78), Vector3(cos(a - 0.1) * 1.5, 2.6 + sin(a - 0.1) * 2.5, -2.78), Vector3(cos(a + 0.1) * 1.5, 2.6 + sin(a + 0.1) * 2.5, -2.78), Vector3.BACK, Color("fff4b0"))
		_pedestal(m, Vector3(0, 0, -1.9), 0.9, Color("6b3f78"))
		m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3(0, 1.0, -1.9))
		Planta.especie(m, Progresso.Flor.HERANCA, 1.0)
		# A folha da porta, escancarada para o lado.
		m.transformacao = Transform3D(Basis(Vector3.UP, -1.9), Vector3(1.6, 2.7, -2.4))
	else:
		m.transformacao = Transform3D(Basis.IDENTITY, Vector3(1.55, 2.7, -2.5))
	m.caixa(Vector3(-1.55, 0, 0), Vector3(3.1, 5.2, 0.2), Color("7a5a48"))
	for y: float in [-1.8, 0.0, 1.8]:
		m.caixa(Vector3(-1.55, y, 0.05), Vector3(3.1, 0.35, 0.24), ferro)
		for i in 5:
			m.bola(Vector3(-2.85 + i * 0.65, y, 0.2), Vector3.ONE * 0.08, 6, 4, METAL)
	m.transformacao = Transform3D.IDENTITY
	if aberta:
		return
	# Corrente, cadeado e três rodinhas: a pista achada acende a sua.
	for i in 13:
		m.bola(Vector3(-1.5 + i * 0.25, 2.75 - 0.3 * sin(PI * i / 12.0), -2.15), Vector3(0.16, 0.1, 0.08) if i % 2 else Vector3(0.12, 0.13, 0.08), 6, 4, METAL)
	for k in 9:
		var a := PI * k / 8.0
		m.bola(Vector3(cos(a) * 0.42, 2.45 + sin(a) * 0.5, -2.0), Vector3.ONE * 0.1, 6, 4, METAL)
	m.caixa(Vector3(0, 1.95, -2.0), Vector3(1.5, 1.05, 0.4), OURO)
	for i in 3:
		m.caixa(Vector3((i - 1) * 0.44, 1.95, -1.77), Vector3(0.36, 0.6, 0.1), Color("8cf07a") if pistas[i] else Color("21182f"))


static func _terraco(m: Malha, sala: String) -> void:
	var noite := sala == "festa"
	Vitrine._piso(m, 0.0, Color("6a5a88") if noite else Color("c9825a") if sala == "antena" else Color("d9b48a"))
	var muro := Color("7a6a9a") if noite else Color("e8b48a") if sala == "antena" else Color("f4e6c4")
	for i in 9:
		m.caixa(Vector3(-8.0 + i * 2.0, 0.6, -2.9), Vector3(1.96, 1.2, 0.3), muro.darkened(0.06 * (i % 2)))
	m.caixa(Vector3(0, 1.26, -2.9), Vector3(18, 0.14, 0.5), muro.lightened(0.2))
	# A cidade lá embaixo, em recorte.
	for i in 13:
		var alto := 1.6 + 0.75 * (i * 7 % 5)
		var cor := Color("241c4f") if noite else Color("a85a6a") if sala == "antena" else Color("8fb8c8")
		var x := -9.0 + i * 1.5
		m.caixa(Vector3(x, alto * 0.5 + 0.6, -6.0), Vector3(1.4, alto + 1.0, 0.4), cor.lightened(0.05 * (i % 3)))
		for j in 3:
			m.caixa(Vector3(x - 0.3 + 0.6 * (j % 2), alto + 0.6 - j * 0.45, -5.78), Vector3(0.24, 0.2, 0.02), Color("ffe58a") if noite or (i + j) % 3 == 0 else cor.darkened(0.15))
	match sala:
		"sol":
			m.bola(Vector3(4.0, 7.0, -7.0), Vector3(1.1, 1.1, 0.2), 20, 10, Color("fff0a0"))
			for nuvem: Vector3 in [Vector3(-3.6, 6.7, -6.8), Vector3(0.6, 5.7, -6.9)]:
				for i in 4:
					m.bola(nuvem + Vector3((i - 1.5) * 0.7, 0.2 * (i % 2), 0), Vector3(0.65, 0.42, 0.2), 10, 6, Color.WHITE)
			_mesa(m, Color("c98a52"), Color("8a5530"))
		"festa":
			m.bola(Vector3(-4.0, 6.9, -7.0), Vector3(0.8, 0.8, 0.2), 18, 9, Color("fff4d0"))
			for i in 16:
				m.bola(Vector3(-6.5 + i * 0.87, 5.2 + 0.7 * (i * 5 % 4), -7.0), Vector3.ONE * 0.05, 4, 3, Color.WHITE)
		"antena":
			m.bola(Vector3(3.8, 4.4, -7.0), Vector3(1.4, 1.4, 0.2), 20, 10, Color("ffd76a"))


static func _mesa_da_festa(m: Malha, festa: Dictionary) -> void:
	m.caixa(Vector3(0.2, 0.92, 0.2), Vector3(3.6, 0.12, 1.4), Color("fdf6e6"))
	for i in 9:
		m.caixa(Vector3(-1.4 + i * 0.4, 0.7, 0.9), Vector3(0.38, 0.4, 0.05), Color("e8505b") if i % 2 else Color("ffd23f"))
	for x: float in [-1.4, 1.8]:
		m.caixa(Vector3(x, 0.43, 0.2), Vector3(0.14, 0.86, 1.0), MADEIRA)
	for i in 3:
		m.vara(Vector3(-1.1 + i * 0.4, 0.98, 0.5), Vector3(-1.1 + i * 0.4, 1.3, 0.5), 0.1, 0.13, 8, CORES[i])
	m.vara(Vector3(1.4, 0.98, 0.2), Vector3(1.4, 1.05, 0.2), 0.5, 0.5, 14, METAL)
	for i in 6:
		m.bola(Vector3(1.4 + cos(i * 1.05) * 0.28, 1.15, 0.2 + sin(i * 1.05) * 0.28), Vector3(0.14, 0.12, 0.14), 6, 4, Color("e0a04a"))
	if festa.get("feita", false):
		Planta.florada(m, festa.flor, Vector3(0.3, 1.1, 0.2), 1.1)


static func _antena(m: Malha, pronta: bool, pecas: Array) -> void:
	var cor := METAL if pronta else Color("8a7a70")
	m.caixa(Vector3(0, 0.2, -0.9), Vector3(1.9, 0.4, 1.6), Color("8a7f96"))
	m.caixa(Vector3(1.55, 0.7, -0.5), Vector3(0.9, 1.4, 0.8), Color("3f7d55") if pronta else Color("6b5f58"))
	for i in 3:
		m.vara(Vector3(1.3 + i * 0.25, 1.05, -0.09), Vector3(1.3 + i * 0.25, 1.05, -0.04), 0.08, 0.08, 8, (Color("8cf07a") if pronta else Color("3a2f3a")))
	# Quebrada, a torre pende para o lado; consertada, fica em pé.
	m.transformacao = Transform3D(Basis(Vector3.BACK, 0.0 if pronta else 0.2), Vector3(0, 0.4, -0.9))
	var alto := 5.0 if pecas[0] else 2.7
	for canto: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(0, 1)]:
		m.vara(Vector3(canto.x * 0.6, 0, canto.y * 0.5), Vector3(canto.x * 0.1, alto, canto.y * 0.08), 0.06, 0.05, 5, cor)
	var y := 0.5
	while y < alto - 0.3:
		var r := lerpf(0.6, 0.1, y / alto)
		m.vara(Vector3(-r, y, -r * 0.8), Vector3(r, y + 0.35, -r * 0.8), 0.03, 0.03, 4, cor.darkened(0.2))
		m.vara(Vector3(r, y, -r * 0.8), Vector3(0, y + 0.35, r * 0.8), 0.03, 0.03, 4, cor.darkened(0.2))
		y += 0.6
	if pecas[0]:
		for i in 4:
			m.vara(Vector3(-1.0 + i * 0.16, alto - i * 0.42, 0), Vector3(1.0 - i * 0.16, alto - i * 0.42, 0), 0.045, 0.045, 5, cor)
	if pecas[1]:
		for i in 5:
			m.vara(Vector3(0, 1.4 + i * 0.13, 0), Vector3(0, 1.49 + i * 0.13, 0), 0.5, 0.5, 12, Color("e08a3c").darkened(0.12 * (i % 2)))
	if pronta:
		m.bola(Vector3(0, alto + 0.2, 0), Vector3.ONE * 0.2, 8, 6, Color("ff4d4d"))
		for lado: float in [-1.0, 1.0]:
			for r: float in [0.9, 1.35, 1.8]:
				var antes := Vector3(lado * cos(-0.6) * r, alto + 0.2 + sin(-0.6) * r, 0)
				for k in range(1, 6):
					var a := -0.6 + 1.2 * k / 5.0
					var p := Vector3(lado * cos(a) * r, alto + 0.2 + sin(a) * r, 0)
					m.vara(antes, p, 0.045, 0.045, 4, Color("8cf07a"))
					antes = p
	m.transformacao = Transform3D.IDENTITY
	if pecas[2]:
		var antes := Vector3(0.5, 0.5, -0.4)
		for k in range(1, 9):
			var p := Vector3(0.5 + k * 0.09, 0.5 + 0.35 * sin(k * 0.8), -0.4 + 0.05 * k)
			m.vara(antes, p, 0.06, 0.06, 5, Color("e8505b"))
			antes = p
	if pecas[3]:
		m.vara(Vector3(1.55, 1.4, -0.5), Vector3(1.55, 1.55, -0.5), 0.2, 0.2, 8, CHUMBO)
		m.bola(Vector3(1.55, 1.8, -0.5), Vector3(0.19, 0.3, 0.19), 8, 6, Color("ffb52e") if pronta else Color("d5eee6"))


## A peça solta, para achar na rua: haste, bobina, cabo e válvula.
static func peca_da_antena(i: int) -> ArrayMesh:
	var m := Malha.new()
	# Um aro dourado em volta: no chão da rua, ferro velho some.
	for k in 14:
		var a := TAU * k / 14.0
		var b := TAU * (k + 1) / 14.0
		m.vara(Vector3(cos(a), -0.05, sin(a)) * 0.75, Vector3(cos(b), -0.05, sin(b)) * 0.75, 0.06, 0.06, 5, OURO)
	match i:
		0:
			m.bola(Vector3(0.12, 0.75, 0), Vector3.ONE * 0.14, 8, 6, Color("ff4d4d"))
			m.vara(Vector3(0, -0.4, 0), Vector3(0.12, 0.7, 0), 0.05, 0.04, 6, METAL)
			for k in 3:
				m.vara(Vector3(-0.42 + k * 0.08, 0.1 + k * 0.25, 0), Vector3(0.5 - k * 0.08, 0.16 + k * 0.25, 0), 0.045, 0.045, 5, METAL.lightened(0.2))
		1:
			m.vara(Vector3(0, -0.35, 0), Vector3(0, 0.45, 0), 0.12, 0.12, 8, CHUMBO)
			for k in 5:
				m.vara(Vector3(0, -0.25 + k * 0.12, 0), Vector3(0, -0.16 + k * 0.12, 0), 0.34, 0.34, 12, Color("e08a3c").lightened(0.15 * (k % 2)))
	return m.pronta()


## O que cada melhoria das árvores põe na sala; todo nível acrescenta algo.
static func objeto(chave: String, nivel: int) -> ArrayMesh:
	var m := Malha.new()
	match chave:
		"troco":
			m.caixa(Vector3(0, 0.45, 0), Vector3(2.6, 0.9, 0.8), Color("5a3a6b"))
			for i in nivel:
				for k in 2 + i:
					m.vara(Vector3(-1.0 + i * 0.5, 0.91 + k * 0.11, 0), Vector3(-1.0 + i * 0.5, 1.0 + k * 0.11, 0), 0.22, 0.22, 12, OURO.darkened(0.12 * (k % 2)))
		"guardado":
			for i in nivel:
				var onde := Vector3(-0.55 + 1.1 * (i % 2), 0.5 + 0.98 * (i >> 1), 0.0)
				m.caixa(onde, Vector3(1.0, 0.94, 1.0), MADEIRA.lightened(0.12 * (i % 3)))
				for y: float in [-0.32, 0.32]:
					m.caixa(onde + Vector3(0, y, 0), Vector3(1.05, 0.12, 1.05), MADEIRA.darkened(0.35))
				m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI / 2), onde + Vector3(0, -0.3, 0.54))
				Planta.folha(m, 0.5, Color("8cf07a"), Color("4fc24a"))
				m.transformacao = Transform3D.IDENTITY
		"fundo":
			m.caixa(Vector3(0, 0.4, 0), Vector3(1.5, 0.8, 0.95), Color("8a5230"))
			m.vara(Vector3(-0.76, 0.8, 0), Vector3(0.76, 0.8, 0), 0.47, 0.47, 12, Color("a8683c"))
			for x: float in [-0.5, 0.5]:
				m.caixa(Vector3(x, 0.45, 0), Vector3(0.14, 0.92, 1.0), OURO)
			m.caixa(Vector3(0, 0.75, 0.5), Vector3(0.3, 0.36, 0.1), OURO)
		"raiz":
			_pe_de_coracao(m, nivel)
		"calor":
			for i in nivel:
				var x := (i - 1) * 1.35
				m.caixa(Vector3(x, 0.4, 0), Vector3(1.0, 0.7, 0.3), Color("4a4260"))
				for k in 4:
					m.caixa(Vector3(x - 0.33 + k * 0.22, 0.42, 0.16), Vector3(0.11, 0.52, 0.06), Color("ff7a2f") if k % 2 else Color("ffd23f"))
				for lado: float in [-0.35, 0.35]:
					m.caixa(Vector3(x + lado, 0.03, 0), Vector3(0.12, 0.06, 0.5), CHUMBO)
		"cha":
			m.bola(Vector3(0, 1.2, 0), Vector3(0.42, 0.34, 0.42), 12, 8, Color("3f9e5b"))
			m.bola(Vector3(0, 1.56, 0), Vector3.ONE * 0.09, 6, 4, OURO)
			m.vara(Vector3(0.32, 1.15, 0), Vector3(0.72, 1.42, 0), 0.1, 0.06, 7, Color("3f9e5b"))
			for k in 5:
				var a := PI * 0.5 + PI * k / 4.0
				m.bola(Vector3(-0.38 + cos(a) * 0.22, 1.2 + sin(a) * 0.22, 0), Vector3.ONE * 0.06, 5, 4, Color("3f9e5b"))
			for i in nivel:
				Moveis._caneca(m, Vector3([-0.7, 0.05, 0.75][i], 0.86, 0.6 - 0.2 * absf(i - 1)), 0.17, [Color("fdf6e6"), Color("ffb3c7"), OURO][i])
		"prensa":
			for i in nivel:
				var lado := -1.0 if i % 2 else 1.0
				var x := lado * (1.85 + 0.2 * (i >> 1))
				m.vara(Vector3(x - 0.08, 4.35, 0), Vector3(x + 0.08, 4.35, 0), 0.75 - 0.08 * (i >> 1), 0.75 - 0.08 * (i >> 1), 16, OURO if nivel == 8 and i >= 6 else CORES[(i >> 1) % 4])
			m.vara(Vector3(-2.7, 4.35, 0), Vector3(2.7, 4.35, 0), 0.09, 0.09, 8, METAL)
		"rosin":
			Extracao.desenhar(m, Extracao.Tipo.ROSIN, Progresso.Flor.CASA)
		"chapa":
			for i in nivel:
				m.caixa(Vector3((i - 1) * 0.82, 1.28, 0), Vector3(0.74, 0.18, 1.1), Color("ff6a2f"))
				m.caixa(Vector3((i - 1) * 0.82, 1.39, 0), Vector3(0.6, 0.05, 0.95), Color("ffd23f"))
				for k in 2:
					m.vara(Vector3((i - 1) * 0.82 - 0.15 + 0.3 * k, 1.5, 0), Vector3((i - 1) * 0.82 - 0.08 + 0.3 * k, 1.95, 0), 0.05, 0.01, 4, Color("ffc48a"))
		"ferramenta":
			m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(-0.9, -0.1, 0.1))
			m.juntar(Boneco._estilingue_solto(), Transform3D.IDENTITY)
			m.transformacao = Transform3D(Basis(Vector3.BACK, 0.5), Vector3(0.7, 0.0, 0.1))
			m.caixa(Vector3(0, -0.4, 0), Vector3(0.16, 1.1, 0.12), MADEIRA.darkened(0.2))
			m.caixa(Vector3(0, 0.25, 0), Vector3(0.75, 0.32, 0.24), METAL)
			m.transformacao = Transform3D.IDENTITY
		"cida":
			_emprestar(m, Bingo.new(), Transform3D(Basis.from_scale(Vector3.ONE * 1.9), Vector3(0, 1.75, 0)))
			_retrato(m, Vector3(0, 4.5, -2.7), Color("e4e0ea"), Color("ffb3c7"))
		"ralado":
			_emprestar(m, Shape.new(), Transform3D(Basis(Vector3.RIGHT, 1.2).scaled(Vector3.ONE * 1.35), Vector3(0, 1.8, 0)))
			_retrato(m, Vector3(0, 4.5, -2.7), Color("8e5bd6"), Color("ff7a2f"))
		"seda":
			_emprestar(m, Fininho.new(), Transform3D(Basis(Vector3.BACK, 0.35).scaled(Vector3.ONE * 1.6), Vector3(0.4, 0.6, 0)))
			_retrato(m, Vector3(0, 4.5, -2.7), Color("2b2636"), Color("2f6f6a"))
		"roxa", "geada":
			_pedestal(m, Vector3.ZERO, 0.9, Color("35608f"))
			m.transformacao = Transform3D(Basis.from_scale(Vector3.ONE * 0.95), Vector3(0, 1.02, 0))
			Planta.especie(m, Progresso.Flor.ROXA if chave == "roxa" else Progresso.Flor.GEADA, 1.0)
			m.transformacao = Transform3D.IDENTITY
		"vento":
			for i in nivel:
				var c := Vector3((i - 2) * 2.3, 0, 0)
				m.vara(c, c + Vector3.UP * 1.9, 0.05, 0.05, 5, Color("fdf6e6"))
				for k in 4:
					var a := TAU * k / 4.0 + i * 0.3
					var u := Vector3(cos(a), sin(a), 0)
					var v := Vector3(-sin(a), cos(a), 0)
					var meio := c + Vector3(0, 1.9, 0.08)
					m.triangulo(meio, meio + u * 0.75, meio + u * 0.45 + v * 0.42, Vector3.BACK, CORES[(i + k) % CORES.size()])
				m.bola(c + Vector3(0, 1.9, 0.12), Vector3.ONE * 0.09, 6, 4, OURO)
		"convite":
			for i in nivel:
				var antes := Vector3(-6.2, 0.9 - i * 0.55, 0)
				for k in range(1, 21):
					var p := Vector3(-6.2 + k * 0.62, 0.9 - i * 0.55 - 0.5 * sin(fmod(k / 10.0, 1.0) * PI), 0)
					m.vara(antes, p, 0.025, 0.025, 3, Color("21182f"))
					if i % 2:
						m.triangulo(p, p + Vector3(0.36, 0, 0), p + Vector3(0.18, -0.42, 0), Vector3.BACK, CORES[k % CORES.size()])
					else:
						m.bola(p + Vector3.DOWN * 0.14, Vector3(0.12, 0.15, 0.12), 6, 4, CORES[k % CORES.size()].lightened(0.25))
					antes = p
		"fama":
			for i in nivel:
				var c := Vector3(0, 0.65 + i * 1.28, 0)
				m.caixa(c, Vector3(1.5, 1.24, 1.0), Color("2c2440"))
				for par: Array in [[-0.12, 0.42], [0.42, 0.16]]:
					m.vara(c + Vector3(0, par[0], 0.48), c + Vector3(0, par[0], 0.56), par[1], par[1], 14, CORES[i])
					m.vara(c + Vector3(0, par[0], 0.55), c + Vector3(0, par[0], 0.58), par[1] * 0.5, par[1] * 0.5, 10, Color("120c1e"))
	return m.pronta()


## Vaso com um pé que dá corações: um por nível.
static func _pe_de_coracao(m: Malha, nivel: int) -> void:
	m.vara(Vector3.ZERO, Vector3(0, 0.45, 0), 0.32, 0.45, 10, Color("7a4fb0"))
	m.vara(Vector3(0, 0.42, 0), Vector3(0, 0.55, 0), 0.5, 0.52, 10, OURO if nivel >= 8 else Color("9a6fd0"))
	var alto := 0.7 + 0.13 * nivel
	m.vara(Vector3(0, 0.5, 0), Vector3(0, 0.5 + alto, 0), 0.09, 0.05, 6, Color("6b8f3a"))
	for i in nivel:
		var a := i * 2.4
		var de := Vector3(0, 0.75 + 0.13 * i, 0)
		var p := de + Vector3(cos(a) * 0.5, 0.12, sin(a) * 0.3 + 0.1)
		m.vara(de, p, 0.035, 0.03, 4, Color("6b8f3a"))
		for lado: float in [-1.0, 1.0]:
			m.bola(p + Vector3(lado * 0.075, 0.05, 0), Vector3(0.11, 0.11, 0.08), 7, 5, Color("ff4d6a"))
		m.vara(p + Vector3(0, 0.03, 0), p + Vector3(0, -0.19, 0), 0.14, 0.01, 7, Color("ff4d6a"))


static func _retrato(m: Malha, onde: Vector3, cabelo: Color, roupa: Color) -> void:
	m.caixa(onde, Vector3(1.9, 2.3, 0.14), OURO)
	m.caixa(onde + Vector3(0, 0, 0.04), Vector3(1.6, 2.0, 0.14), Color("8fd3c4"))
	m.caixa(onde + Vector3(0, -0.7, 0.13), Vector3(1.2, 0.6, 0.08), roupa)
	m.ficha(onde + Vector3(0, 0.2, 0.17), Vector2(0.6, 0.62), 16, cabelo)
	m.ficha(onde + Vector3(0, 0.02, 0.19), Vector2(0.46, 0.5), 16, Color("c98660"))
	for lado: float in [-1.0, 1.0]:
		m.ficha(onde + Vector3(lado * 0.17, 0.08, 0.21), Vector2(0.06, 0.08), 8, Color("2b1d1a"))
	m.caixa(onde + Vector3(0, -0.2, 0.21), Vector3(0.24, 0.05, 0.02), Color("8a3a3a"))


## O mesmo aparelho que a pessoa leva para a rua.
static func _emprestar(m: Malha, arma: Arma, onde: Transform3D) -> void:
	m.juntar(arma.malha_item(), onde)
	arma.free()
