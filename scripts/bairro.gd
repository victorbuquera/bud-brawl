class_name Bairro
extends Pecas
## O bairro do passeio, no lugar das praças da partida: cada quadra é um lugar,
## e ao sul há uma rua e uma fileira de quadras a mais.

## Última quadra e fim do mapa para o sul; na partida são 3 e 35.
const SUL := 5
const FIM := 55.0
## O pedaço de rua sem saída que a pista de skate ocupou.
const PISTA_NA_RUA := Vector2i(-3, 2)
const MADEIRA := Color("a8713f")
const PEDRA := Color("b9b4c4")
const TERRA := Color("5a3a28")
const METAL := Color("6a7686")
const BRANCO := Color("f7f3ee")
const VERMELHO := Color("e8505b")
const AZUL := Color("3fa9e8")
const ROXO := Color("7a5cb5")
const FOLHA := Color("3f9e3b")
const CORES: Array[Color] = [VERMELHO, Tela.OURO, AZUL, Color("7ed957"), Color("ff9ecb"), Color("b06fe0")]
const CARROS_PARADOS: Array[String] = ["car_taxi", "car_hatchback", "car_sedan", "car_stationwagon"]

const ESCURO_DA_LOJA := Color("2b2636")
## Nomes no mapa, na ordem em que as quadras são montadas.
const NOMES: Array[String] = [
	"Dominó", "Reciclagem", "Skate", "Caixa d'água", "Campinho",
	"Bar", "Zé Bota", "Chafariz", "Feira", "Palco",
	"Dona Cida", "Parquinho", "Caio Gourmet", "Ônibus", "Lago",
	"Banca", "Horta", "Pastel", "Piquenique", "Basquete",
]

## De que é o chão de cada quadra, na mesma ordem dos nomes.
const CHAOS: Array[String] = [
	"pedra", "calcada", "quadra", "grama", "grama",
	"madeira", "areia", "pedra", "pedra", "grama",
	"grama", "areia", "quadra", "calcada", "grama",
	"pedra", "grama", "pedra", "grama", "quadra",
]

var _c := Vector3.ZERO
## Um pé de cada espécie; cada canteiro é de uma só.
var _pes: Array[ArrayMesh] = []
var _qual := 0
## O chão embaixo da lâmpada de cada poste.
var _postes: Array[Vector3] = []
## Do pé do poste até embaixo da lâmpada: o braço dele aponta para a rua.
const BRACO := Vector3(-0.95, 0, 0)
var _luzes := MeshInstance3D.new()
var _luz := StandardMaterial3D.new()
var _mudas: Array[ArrayMesh] = []
var _patos: Array[MeshInstance3D] = []
var _jato := MeshInstance3D.new()
var _idade := 0.0
var placar: Label3D
## O chão que cada banco ocupa, para o Bud sentar.
var bancos: Array[Rect2] = []


func _init() -> void:
	for i in Progresso.COMUNS:
		var um := Malha.new()
		Planta.pe(um, i)
		_pes.append(um.pronta())
		um = Malha.new()
		Planta.muda(um, i)
		_mudas.append(um.pronta())
	for i in range(-5, 6):
		for j in range(4, 8):
			Mapa.calcar(self, i, j, SUL)
	_beiras()
	fechar_pintura()
	_ruas()
	fechar_pintura()
	var lugares: Array[Callable] = [
		_praca_do_domino, _reciclagem, _pista_de_skate, _caixa_dagua, _campinho,
		_bar, _do_ze, _chafariz, _feira, _palco,
		_jardim_da_loja, _parquinho, _do_caio, _ponto_de_onibus, _lago,
		_banca, _horta, _pastel, _piquenique, _basquete,
	]
	for n in lugares.size():
		_c = meio_da_quadra(n)
		# Na esquina do Caio já há um semáforo com luz.
		if lugares[n] != _do_caio:
			_poste(Vector3(-4.4, 0, -4.4), 0.0)
		lugares[n].call()
		fechar_pintura()
	fechar()
	_montar_luzes()


static func meio_da_quadra(n: int) -> Vector3:
	return Vector3((n / 5) * 2 - 3, 0, (n % 5) * 2 - 3) * Mapa.QUADRA


## O chão debaixo deste ponto, para o som das rodas e dos passos.
static func chao_em(p: Vector3) -> String:
	if Pista.AREA.has_point(Vector2(p.x, p.z) - Pista.MEIO):
		return "quadra"
	var i := roundi(p.x / Mapa.QUADRA)
	var j := roundi(p.z / Mapa.QUADRA)
	if i % 2 == 0 or j % 2 == 0:
		return "asfalto"
	var n := (i + 3) / 2 * 5 + (j + 3) / 2
	if absi(i) > 3 or j < -3 or j > SUL:
		return "calcada"
	var d := p - meio_da_quadra(n)
	if maxf(absf(d.x), absf(d.z)) > 4.25:
		return "calcada"
	# O caminho de pedra do jardim e a praia do lago.
	if NOMES[n] == "Dona Cida" and absf(d.x) < 1.1:
		return "pedra"
	if NOMES[n] == "Lago" and d.length() < 3.4:
		return "areia"
	return CHAOS[n]


## Para o pé há dois pisos a mais: o tapete do Caio e a terra em volta do campo.
static func passo_em(p: Vector3) -> String:
	var d := p - meio_da_quadra(NOMES.find("Caio Gourmet"))
	if absf(d.x) < 1.2 and d.z > -0.6 and d.z < 4.4:
		return "tapete"
	d = p - meio_da_quadra(NOMES.find("Campinho"))
	if maxf(absf(d.x), absf(d.z)) < 4.95 and (absf(d.x) > 4.4 or absf(d.z) > 3.7):
		return "terra"
	return chao_em(p)


func avancar(dt: float) -> void:
	_idade += dt
	_jato.scale = Vector3(1, 1.0 + 0.12 * sin(_idade * 9.0), 1)
	for i in _patos.size():
		var a := _idade * 0.22 + i * 2.1
		var raio := 1.3 + 0.45 * i
		_patos[i].position = Vector3(10, 0.1 + 0.02 * sin(_idade * 3.0 + i), 50) + Vector3(cos(a), 0, sin(a)) * raio
		_patos[i].rotation.y = -a


## Poças de luz embaixo dos postes, que só aparecem de noite.
func _montar_luzes() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in _postes:
		for par: Array in [[p + Vector3(0, 0.09, 0), 3.2, Color(1.0, 0.56, 0.12, 0.7)], [p + Vector3(0, 0.1, 0), 1.3, Color(1.0, 0.68, 0.22, 0.6)]]:
			for k in 20:
				for v: Array in [[Vector3.ZERO, par[2]], [Vector3(cos(TAU * k / 20.0), 0, sin(TAU * k / 20.0)), Color(par[2], 0.0)], [Vector3(cos(TAU * (k + 1) / 20.0), 0, sin(TAU * (k + 1) / 20.0)), Color(par[2], 0.0)]]:
					st.set_color(v[1])
					st.add_vertex(par[0] + v[0] * par[1])
	_luz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_luz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_luz.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_luz.cull_mode = BaseMaterial3D.CULL_DISABLED
	_luz.vertex_color_use_as_albedo = true
	_luzes.mesh = st.commit()
	_luzes.material_override = _luz
	_luzes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_luzes.hide()
	add_child(_luzes)


func acender(quanto: float) -> void:
	_luzes.visible = quanto > 0.0
	_luz.albedo_color = Color(1, 1, 1, quanto)


## Cada planta da rua puxa a próxima espécie da fila.
func _proximo_pe() -> ArrayMesh:
	_qual = (_qual + 1) % _pes.size()
	return _pes[_qual]


# Ferramentas: `p` é sempre a partir do meio da quadra.

func _em(p: Vector3, giro := 0.0) -> Malha:
	pintura.transformacao = Transform3D(Basis(Vector3.UP, giro), _c + p)
	return pintura


func _bloquear(p: Vector3, meio_x: float, meio_z: float) -> void:
	obstaculos.append(Rect2(_c.x + p.x - meio_x, _c.z + p.z - meio_z, meio_x * 2.0, meio_z * 2.0))


func _carimbar(malha: ArrayMesh, p: Vector3, escala: float) -> void:
	_em(p, p.x * 1.7 + p.z)
	pintura.juntar(malha, Transform3D(Basis.from_scale(Vector3.ONE * escala), Vector3.ZERO))


func _piso(cor: Color, meio := 4.2) -> void:
	_em(Vector3.ZERO).caixa(Vector3.ZERO, Vector3(meio * 2.0, 0.03, meio * 2.0), cor)


func _xadrez(a: Color, b: Color, casas := 7, casa := 1.2) -> void:
	var m := _em(Vector3.ZERO)
	var inicio := (1 - casas) * casa * 0.5
	for i in casas:
		for k in casas:
			var o := Vector3(inicio + i * casa, 0.015, inicio + k * casa)
			var h := casa * 0.5
			m.quadro(o + Vector3(-h, 0, -h), o + Vector3(h, 0, -h), o + Vector3(h, 0, h), o + Vector3(-h, 0, h), Vector3.UP, a if (i + k) % 2 else b)


## Tinta no chão: `p.y` só diz quem fica por cima. Tudo cabe abaixo da sombra
## e do pé de quem passa.
func _faixa(p: Vector3, largo: float, fundo: float, cor := BRANCO) -> void:
	_em(Vector3(p.x, 0.003 + p.y * 0.6, p.z)).caixa(Vector3.ZERO, Vector3(largo, 0.03, fundo), cor)


func _poste(p: Vector3, giro: float) -> void:
	objeto("streetlight", _c + p, giro)
	_postes.append(_c + p + BRACO.rotated(Vector3.UP, giro))


func _banco(p: Vector3, giro := 0.0) -> void:
	objeto("bench", _c + p, giro)
	bancos.append(obstaculos[-1])


func _arvore(p: Vector3, escala := 1.7) -> void:
	var m := _em(p)
	m.caixa(Vector3(0, 0.16, 0), Vector3(1.3, 0.32, 1.3), PEDRA)
	m.caixa(Vector3(0, 0.3, 0), Vector3(1.06, 0.1, 1.06), TERRA)
	_carimbar(_proximo_pe(), p + Vector3(0, 0.3, 0), escala)
	_bloquear(p, 0.65, 0.65)


func _vaso(p: Vector3, cor := Color("c4633f")) -> void:
	var m := _em(p)
	m.vara(Vector3.ZERO, Vector3(0, 0.5, 0), 0.24, 0.36, 8, cor)
	m.vara(Vector3(0, 0.44, 0), Vector3(0, 0.56, 0), 0.41, 0.41, 8, cor.lightened(0.15))
	_carimbar(_proximo_pe(), p + Vector3(0, 0.5, 0), 0.6)
	_bloquear(p, 0.34, 0.34)


func _canteiro(p: Vector3, largo: float, fundo: float, borda := MADEIRA, passo := 0.85) -> void:
	var m := _em(p)
	m.caixa(Vector3(0, 0.16, 0), Vector3(largo, 0.32, fundo), borda)
	m.caixa(Vector3(0, 0.3, 0), Vector3(largo - 0.2, 0.1, fundo - 0.2), TERRA)
	_proximo_pe()
	var nx := maxi(1, int((largo - 0.2) / passo))
	var nz := maxi(1, int((fundo - 0.2) / passo))
	for i in nx:
		for k in nz:
			_carimbar(_mudas[_qual], p + Vector3((i - (nx - 1) * 0.5) * passo, 0.33, (k - (nz - 1) * 0.5) * passo), 0.85)
	_bloquear(p, largo * 0.5, fundo * 0.5)


func _lixeira(p: Vector3, cor := FOLHA) -> void:
	var m := _em(p)
	m.vara(Vector3.ZERO, Vector3(0, 0.75, 0), 0.24, 0.3, 9, cor)
	m.vara(Vector3(0, 0.72, 0), Vector3(0, 0.84, 0), 0.34, 0.34, 9, cor.darkened(0.3))
	m.vara(Vector3(0, 0.84, 0), Vector3(0, 0.95, 0), 0.32, 0.12, 9, cor.lightened(0.15))
	_bloquear(p, 0.3, 0.3)


## Banco e lixeira juntos, para nenhum dos dois ficar perdido.
func _descanso(p: Vector3) -> void:
	_banco(p)
	_lixeira(p + Vector3(1.45, 0, 0))


## Caixas arrumadas em cima de um estrado.
func _palete(p: Vector3, cheia := true) -> void:
	var m := _em(p)
	for k in 5:
		m.caixa(Vector3(0, 0.14, (k - 2) * 0.25), Vector3(2.3, 0.06, 0.19), MADEIRA)
	for x: float in [-1.0, 0.0, 1.0]:
		m.caixa(Vector3(x, 0.06, 0), Vector3(0.16, 0.12, 1.2), MADEIRA.darkened(0.3))
	for x: float in [-0.56, 0.56]:
		enfeite("box_A", _c + p + Vector3(x, 0.17, 0), 0.0)
	if cheia:
		enfeite("box_B", _c + p + Vector3(-0.1, 1.05, 0), 0.0)
	_bloquear(p, 1.15, 0.62)


func _guarda_sol(p: Vector3, altura: float, raio: float, a: Color, b: Color) -> void:
	var m := _em(p)
	m.vara(Vector3.ZERO, Vector3(0, altura, 0), 0.05, 0.05, 5, BRANCO)
	for i in 8:
		var de := Vector3(cos(TAU * i / 8.0) * raio, altura - 0.45, sin(TAU * i / 8.0) * raio)
		var ate := Vector3(cos(TAU * (i + 1) / 8.0) * raio, altura - 0.45, sin(TAU * (i + 1) / 8.0) * raio)
		m.triangulo(Vector3(0, altura, 0), de, ate, Vector3.UP, a if i % 2 else b)


func _mesa(p: Vector3, cor: Color, sol := true) -> void:
	var m := _em(p)
	m.vara(Vector3.ZERO, Vector3(0, 0.75, 0), 0.08, 0.08, 6, METAL)
	m.vara(Vector3(0, 0.72, 0), Vector3(0, 0.8, 0), 0.6, 0.6, 10, BRANCO)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var o := Vector3(cos(a), 0, sin(a)) * 1.08
		m.vara(o, o + Vector3(0, 0.45, 0), 0.2, 0.24, 7, cor)
	if sol:
		_guarda_sol(p, 2.3, 1.0, cor, BRANCO)
	_bloquear(p, 0.85, 0.85)


## Cerca baixa em linha reta, de oeste a leste ou de norte a sul.
func _cerca(de: Vector3, ate: Vector3, cor := MADEIRA) -> void:
	var m := _em(Vector3.ZERO)
	var n := maxi(1, roundi(de.distance_to(ate) / 1.1))
	for i in n + 1:
		m.caixa(de.lerp(ate, float(i) / n) + Vector3(0, 0.42, 0), Vector3(0.14, 0.84, 0.14), cor.darkened(0.2))
	var meio := (de + ate) * 0.5
	var tamanho := (ate - de).abs() + Vector3(0.08, 0.13, 0.08)
	for y: float in [0.35, 0.68]:
		m.caixa(meio + Vector3(0, y, 0), tamanho, cor)
	_bloquear(meio, tamanho.x * 0.5, tamanho.z * 0.5)


func _toldo(p: Vector3, giro: float, listras: int, a: Color, b: Color, queda := 0.4) -> void:
	var antes := Transform3D(Basis(Vector3.UP, giro), _c + p)
	for k in listras:
		pintura.transformacao = antes * Transform3D(Basis(Vector3.RIGHT, queda), Vector3((k - (listras - 1) * 0.5) * 0.55, 0, 0))
		pintura.caixa(Vector3.ZERO, Vector3(0.55, 0.1, 1.2), a if k % 2 else b)


## Barraca de feira; os potes coloridos em cima dizem que ali se vende.
func _barraca(p: Vector3, cor: Color) -> void:
	var m := _em(p)
	m.caixa(Vector3(0, 0.42, 0), Vector3(2.5, 0.84, 0.95), MADEIRA)
	m.caixa(Vector3(0, 0.88, 0), Vector3(2.7, 0.1, 1.15), MADEIRA.lightened(0.25))
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 1.28, 1.15, -0.5), Vector3(0.1, 2.3, 0.1), MADEIRA.darkened(0.2))
	for i in 5:
		var o := Vector3((i - 2) * 0.48, 0.93, 0.28)
		m.vara(o, o + Vector3(0, 0.3, 0), 0.17, 0.17, 7, CORES[(i + int(absf(p.x))) % CORES.size()])
		m.vara(o + Vector3(0, 0.3, 0), o + Vector3(0, 0.38, 0), 0.19, 0.19, 7, BRANCO)
	_toldo(p + Vector3(0, 2.3, -0.4), 0.0, 5, cor, BRANCO)
	_bloquear(p, 1.35, 0.6)


func _letreiro(texto: String, p: Vector3, tamanho := 0.0065) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 72
	l.outline_size = 24
	l.pixel_size = tamanho
	l.modulate = BRANCO
	l.outline_modulate = Tela.ESCURO
	l.transform = Transform3D(Basis(Vector3.RIGHT, -0.8), _c + p)
	add_child(l)
	return l


## Bandeirinhas de festa entre dois postes finos.
func _bandeirinhas(de: Vector3, ate: Vector3, altura: float) -> void:
	var m := _em(Vector3.ZERO)
	for p: Vector3 in [de, ate]:
		m.vara(p, p + Vector3(0, altura + 0.1, 0), 0.07, 0.05, 6, MADEIRA.darkened(0.2))
		_bloquear(p, 0.08, 0.08)
	var n := int(de.distance_to(ate) / 0.7)
	var antes := de + Vector3(0, altura, 0)
	for i in n:
		var t := (i + 1.0) / n
		var aqui := de.lerp(ate, t) + Vector3(0, altura - 0.7 * sin(t * PI), 0)
		m.vara(antes, aqui, 0.02, 0.02, 3, BRANCO)
		var a := antes.lerp(aqui, 0.15)
		var b := antes.lerp(aqui, 0.85)
		var ponta := (a + b) * 0.5 + Vector3(0, -0.55, 0.12)
		m.triangulo(a, b, ponta, Vector3.BACK, CORES[i % CORES.size()])
		m.triangulo(a, b, ponta, Vector3.FORWARD, CORES[i % CORES.size()].darkened(0.15))
		antes = aqui


func _solto(malha: ArrayMesh, onde: Vector3) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.position = onde
	add_child(no)
	return no


# Em volta e nas ruas.

func _beiras() -> void:
	_c = Vector3.ZERO
	var fora := Mapa.MEIA_ARENA + 0.8
	Mapa.beirar(pintura, FIM + 0.8)
	for j in [4, 5]:
		for lado: float in [-1.0, 1.0]:
			Mapa.mureta(pintura, Vector3(lado * fora, 0, j * Mapa.QUADRA), true, j == 4)
	for lado: float in [-1.0, 1.0]:
		for j in [4, 5, 6]:
			predio(Mapa.PREDIOS[(j * 3 + int(lado)) % Mapa.PREDIOS.size()], Vector3(lado * (5 if j == 4 else 4), 0, j), -lado * PI / 2)
		var n := 0
		for j in [-3, -1, 1, 3, 5]:
			var z: float = j * Mapa.QUADRA
			_toldo(Vector3(lado * 36.3, 2.9, z), -lado * PI / 2, 11, CORES[n], BRANCO)
			for k: float in [-3.6, 0.0, 3.6]:
				_vasinho(Vector3(lado * fora, 0.44, z + k))
			n += 1
	for i in [-3, -1, 3]:
		_toldo(Vector3(i * Mapa.QUADRA, 2.9, -36.3), 0.0, 11, CORES[i + 3 if i < 0 else 2], BRANCO)
	for i in [-3, -1, 1, 3]:
		for k: float in [-3.6, 0.0, 3.6]:
			_vasinho(Vector3(i * Mapa.QUADRA + k, 0.44, FIM + 0.8))


func _vasinho(p: Vector3) -> void:
	_em(p).caixa(Vector3(0, 0.14, 0), Vector3(0.9, 0.28, 0.36), Color("c4633f"))
	_carimbar(_mudas[_qual], p + Vector3(0, 0.26, 0), 0.8)


## Carros encostados no meio-fio, sinais nas esquinas do meio e bandeirinhas onde há faixa.
func _ruas() -> void:
	_c = Vector3.ZERO
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 42
	for i in range(-3, 4):
		for j in range(-3, SUL + 1):
			var onde := Vector3(i, 0, j) * Mapa.QUADRA
			var em_pe := i % 2 == 0
			if em_pe and j % 2 == 0:
				_em(onde).vara(Vector3.ZERO, Vector3(0, 0.018, 0), 0.55, 0.55, 10, Color("8b8798"))
				_em(onde).disco(0.42, 0.022, 10, Color("6d687c"))
				continue
			if em_pe == (j % 2 == 0):
				continue
			if Mapa.tem_faixa(i, j):
				if em_pe:
					_bandeirinhas(onde + Vector3(-4.7, 0, -2.2), onde + Vector3(4.7, 0, -2.2), 3.7)
				continue
			for lado: float in [-1.0, 1.0]:
				if sorteio.randf() > 0.55:
					continue
				var desvio := sorteio.randf_range(-1.6, 1.6)
				var vaga := Vector3(lado * 3.6, 0.061 * ESCALA, desvio) if em_pe else Vector3(desvio, 0.061 * ESCALA, lado * 3.6)
				# Mão da direita: cada lado da rua aponta para um rumo.
				var giro := (PI if lado > 0.0 else 0.0) if em_pe else (PI / 2 if lado > 0.0 else -PI / 2)
				var carro := CARROS_PARADOS[sorteio.randi() % CARROS_PARADOS.size()]
				if Vector2i(i, j) != PISTA_NA_RUA:
					objeto(carro, onde + vaga, giro)
	for i in [-1, 1]:
		for j in [-1, 1]:
			objeto("trafficlight_B", Vector3(i * 5.5, 0, j * 5.5), 0.0 if i > 0 else PI)
			objeto("firehydrant", Vector3(i * 25.6, 0, 5.4 if i < 0 and j > 0 else j * 14.4), 0.0)
	_mandala(Vector3.ZERO, [Color("e9b949"), Color("4f9e8a"), Color("d9695f")])
	_mandala(Vector3(20, 0, 0), [Color("5b8fc7"), Color("e6dccb"), Color("8a6bb8")])
	_mandala(Vector3(0, 0, 40), [Color("4f9e58"), Color("e9b949"), Color("4a78b8")])
	_mandala(Vector3(-20, 0, -20), [Color("d9695f"), Color("e6dccb"), Color("4f9e8a")])
	_obra(Vector3(-20, 0, 20))
	_obra(Vector3(20, 0, 40))


## Pintura de festa de rua no asfalto do cruzamento.
func _mandala(p: Vector3, cores: Array[Color]) -> void:
	var m := _em(p)
	for i in 12:
		var a := TAU * i / 12.0
		var rumo := Vector3(cos(a), 0, sin(a))
		var lado := Vector3(-rumo.z, 0, rumo.x)
		m.quadro(rumo * 1.5 + Vector3(0, 0.016, 0), rumo * 2.4 + lado * 0.5 + Vector3(0, 0.016, 0), rumo * 3.4 + Vector3(0, 0.016, 0), rumo * 2.4 - lado * 0.5 + Vector3(0, 0.016, 0), Vector3.UP, cores[i % 2])
	m.disco(1.5, 0.019, 18, cores[2])
	m.disco(1.15, 0.022, 18, cores[0])
	_em(p + Vector3(0, 0.025, 0))
	for i in 6:
		_em(p + Vector3(0, 0.025, 0), TAU * i / 6.0)
		m.quadro(Vector3.ZERO, Vector3(0.25, 0, 0.5), Vector3(0, 0, 1.0), Vector3(-0.25, 0, 0.5), Vector3.UP, cores[1])


## Buraco cercado de cones e cavaletes, com o monte de terra ao lado.
func _obra(p: Vector3) -> void:
	var m := _em(p)
	m.disco(1.3, 0.03, 9, Color("3a3148"))
	m.disco(0.95, 0.04, 9, TERRA.darkened(0.3))
	m.bola(Vector3(1.9, 0.05, -0.3), Vector3(0.8, 0.65, 0.7), 8, 5, TERRA.lightened(0.15))
	m.vara(Vector3(1.8, 0.4, 0.0), Vector3(2.2, 1.7, 0.3), 0.04, 0.04, 5, MADEIRA)
	for z: float in [-1.7, 1.7]:
		for k in 5:
			m.caixa(Vector3((k - 2) * 0.5, 0.75, z), Vector3(0.5, 0.3, 0.08), Color("ff9a3d") if k % 2 else BRANCO)
		for x: float in [-1.0, 1.0]:
			m.caixa(Vector3(x, 0.38, z), Vector3(0.1, 0.76, 0.4), METAL)
	for o: Vector3 in [Vector3(-2.1, 0, -1.7), Vector3(-2.3, 0, 0), Vector3(-2.1, 0, 1.7), Vector3(2.3, 0, 1.6), Vector3(2.4, 0, -1.7)]:
		m.caixa(o + Vector3(0, 0.03, 0), Vector3(0.5, 0.06, 0.5), Color("ff7a2f"))
		m.vara(o, o + Vector3(0, 0.38, 0), 0.2, 0.12, 8, Color("ff7a2f"))
		m.vara(o + Vector3(0, 0.38, 0), o + Vector3(0, 0.54, 0), 0.12, 0.08, 8, BRANCO)
		m.vara(o + Vector3(0, 0.54, 0), o + Vector3(0, 0.7, 0), 0.08, 0.04, 8, Color("ff7a2f"))
	_bloquear(p, 2.5, 1.9)


# As quadras, de oeste para leste.

func _praca_do_domino() -> void:
	_xadrez(Color("c9bfae"), Color("b3a48e"))
	_mesa(Vector3(-1.6, 0, 0.6), VERMELHO)
	_mesa(Vector3(1.8, 0, -0.6), AZUL)
	for x: float in [-3.4, 3.4]:
		_arvore(Vector3(x, 0, 3.4), 1.5)
	_arvore(Vector3(3.4, 0, -3.4))
	_descanso(Vector3(-0.6, 0, -3.5))


func _reciclagem() -> void:
	_piso(Color("8f8a9e"))
	_cerca(Vector3(-4.0, 0, -4.0), Vector3(4.0, 0, -4.0), FOLHA)
	_cerca(Vector3(-4.0, 0, -4.0), Vector3(-4.0, 0, 2.2), FOLHA)
	_cerca(Vector3(4.0, 0, -4.0), Vector3(4.0, 0, 2.2), FOLHA)
	objeto("dumpster", _c + Vector3(-2.2, 0, -2.7), 0.0)
	objeto("dumpster", _c + Vector3(0.9, 0, -2.7), 0.0)
	var m := _em(Vector3(3.0, 0, -2.9))
	for o: Vector3 in [Vector3(-0.35, 0.3, 0.1), Vector3(0.35, 0.3, 0), Vector3(0, 0.75, 0)]:
		m.bola(o, Vector3(0.4, 0.34, 0.38), 7, 5, Color("2c2838"))
		m.vara(o + Vector3(0, 0.3, 0), o + Vector3(0, 0.45, 0), 0.05, 0.1, 5, Color("4a4458"))
	_bloquear(Vector3(3.0, 0, -2.9), 0.75, 0.45)
	# Papel, plástico, metal e vidro.
	for i in 4:
		var p := Vector3(3.2, 0, -1.5 + i * 0.95)
		_faixa(p, 1.0, 0.8, BRANCO)
		_lixeira(p, [AZUL, VERMELHO, Tela.OURO, FOLHA][i])
	_palete(Vector3(-2.6, 0, -0.2))
	_palete(Vector3(-2.6, 0, 1.5), false)
	_vaso(Vector3(-3.7, 0, 3.7))
	_vaso(Vector3(3.7, 0, 3.7))
	_letreiro("RECICLAGEM", Vector3(-0.6, 1.9, -4.0))


## As medidas são as da física, em Pista.
func _pista_de_skate() -> void:
	_piso(Color("a7a3b5"))
	_skate_shop()
	fechar_pintura()
	var quadra := _c
	_c = Vector3(Pista.MEIO.x, 0, Pista.MEIO.y)
	# A rua sem saída ao lado da quadra virou pista também.
	var a := Pista.AREA
	var meio := a.get_center()
	_em(Vector3(meio.x, 0.002, meio.y)).caixa(Vector3.ZERO, Vector3(a.size.x, 0.03, a.size.y), Color("a7a3b5"))
	for i in 3:
		_faixa(Vector3(0, 0.006 + 0.004 * i, -2.9 + i * 0.95), 3.6, 0.32, CORES[i])
	for i in 4:
		_em(Vector3(3.9, 0, 1.6 + i * 1.1), 0.5 * i).disco(0.42 - 0.05 * i, 0.022, 9, CORES[i])
	_bowl()
	_piramide()
	_caixote()
	_lancador()
	_corrimao()
	_c = quadra


## O U de rampas curvas, com os cantos redondos e o cano dourado no lábio.
func _bowl() -> void:
	const PARTES := 7
	const CANTO := 7
	var pe := Pista.PE
	# O contorno do pé, com a direção em que a rampa sobe em cada ponto.
	var pontos: Array[Array] = [[Vector2(-pe.x, Pista.BOCA), Vector2.LEFT]]
	for i in CANTO + 1:
		pontos.append([Vector2(-pe.x, pe.y), Vector2.from_angle(PI + PI * 0.5 * i / CANTO)])
	for i in CANTO + 1:
		pontos.append([Vector2(pe.x, pe.y), Vector2.from_angle(-PI * 0.5 + PI * 0.5 * i / CANTO)])
	pontos.append([Vector2(pe.x, Pista.BOCA), Vector2.RIGHT])
	var m := _em(Vector3.ZERO)
	var no := func(ponto: Array, s: float) -> Vector3:
		var p: Vector2 = ponto[0] + ponto[1] * s
		return Vector3(p.x, maxf(0.02, Pista.CURVA - sqrt(Pista.CURVA * Pista.CURVA - s * s)), p.y)
	for k in pontos.size() - 1:
		var fora := Vector3(pontos[k][1].x + pontos[k + 1][1].x, 0, pontos[k][1].y + pontos[k + 1][1].y)
		for i in PARTES:
			var de := Pista.LARGO * i / PARTES
			var ate := Pista.LARGO * (i + 1.0) / PARTES
			var cor := Color("d9d4e6") if i % 2 else Color("cdc6de")
			if i == 4:
				cor = CORES[k % CORES.size()].lerp(cor, 0.35)
			m.quadro(no.call(pontos[k], de), no.call(pontos[k + 1], de), no.call(pontos[k + 1], ate), no.call(pontos[k], ate), Vector3.UP * 2.0 - fora, cor)
		var a: Vector3 = no.call(pontos[k], Pista.LARGO)
		var b: Vector3 = no.call(pontos[k + 1], Pista.LARGO)
		m.quadro(Vector3(a.x, 0, a.z), Vector3(b.x, 0, b.z), b, a, fora, ROXO.darkened(0.2))
		m.vara(a, b, 0.07, 0.07, 7, Tela.OURO)
	# As duas pontas da boca, fechadas de lado.
	for ponta: Array in [pontos[0], pontos[-1]]:
		for i in PARTES:
			var a: Vector3 = no.call(ponta, Pista.LARGO * i / PARTES)
			var b: Vector3 = no.call(ponta, Pista.LARGO * (i + 1.0) / PARTES)
			m.quadro(Vector3(a.x, 0, a.z), Vector3(b.x, 0, b.z), b, a, Vector3.BACK, ROXO)
	var norte := pe.y - Pista.LARGO
	for lado: float in [-1.0, 1.0]:
		_bloquear(Vector3(lado * (pe.x + Pista.LARGO * 0.5), 0, (norte + Pista.BOCA) * 0.5), Pista.LARGO * 0.5, (Pista.BOCA - norte) * 0.5)
	_bloquear(Vector3(0, 0, pe.y - Pista.LARGO * 0.5), pe.x, Pista.LARGO * 0.5)


func _piramide() -> void:
	var r := Pista.PIRAMIDE
	var c := r.get_center()
	var topo := r.grow(-Pista.PIRAMIDE_RAMPA)
	var m := _em(Vector3.ZERO)
	var canto := func(q: Rect2, i: int, y: float) -> Vector3:
		return Vector3(q.position.x if i in [0, 3] else q.end.x, y, q.position.y if i < 2 else q.end.y)
	for i in 4:
		var a: Vector3 = canto.call(r, i, 0.015)
		var b: Vector3 = canto.call(r, (i + 1) % 4, 0.015)
		var fora := (a + b) * 0.5 - Vector3(c.x, 0, c.y)
		m.quadro(a, b, canto.call(topo, (i + 1) % 4, Pista.PIRAMIDE_ALTO), canto.call(topo, i, Pista.PIRAMIDE_ALTO), fora + Vector3.UP * 2.0, Color("d9d4e6") if i % 2 else Color("c3bbd8"))
		# A quina pintada mostra de longe onde a ladeira vira.
		m.vara(a, canto.call(topo, i, Pista.PIRAMIDE_ALTO), 0.05, 0.05, 5, ROXO)
	var t: Array[Vector3] = []
	for i in 4:
		t.append(canto.call(topo, i, Pista.PIRAMIDE_ALTO))
	m.quadro(t[0], t[1], t[2], t[3], Vector3.UP, Tela.OURO)
	_em(Vector3(c.x, 0, c.y)).disco(0.5, Pista.PIRAMIDE_ALTO + 0.012, 5, ROXO)
	_bloquear(Vector3(c.x, 0, c.y), r.size.x * 0.5, r.size.y * 0.5)


func _caixote() -> void:
	var r := Pista.CAIXOTE
	var c := r.get_center()
	var alto := Pista.CAIXOTE_ALTO
	var m := _em(Vector3(c.x, 0, c.y))
	m.caixa(Vector3(0, alto * 0.5, 0), Vector3(r.size.x, alto, r.size.y), Color("cdc6de"))
	for i in 4:
		m.caixa(Vector3(0.02, alto * 0.45, -1.72 + i * 1.15), Vector3(r.size.x, alto * 0.5, 0.8), CORES[i + 1])
	for x: float in [-0.5, 0.5]:
		m.caixa(Vector3(x * r.size.x, alto - 0.03, 0), Vector3(0.08, 0.1, r.size.y + 0.04), METAL)
	_bloquear(Vector3(c.x, 0, c.y), r.size.x * 0.5, r.size.y * 0.5)


func _lancador() -> void:
	var r := Pista.LANCADOR
	var alto := Pista.LANCADOR_ALTO
	var m := _em(Vector3.ZERO)
	var a := Vector3(r.end.x, 0.015, r.position.y)
	var b := Vector3(r.end.x, 0.015, r.end.y)
	var c := Vector3(r.position.x, alto, r.end.y)
	var d := Vector3(r.position.x, alto, r.position.y)
	m.quadro(a, b, c, d, Vector3.UP, MADEIRA.lightened(0.2))
	m.quadro(c, d, Vector3(d.x, 0, d.z), Vector3(c.x, 0, c.z), Vector3.LEFT, MADEIRA.darkened(0.25))
	for par: Array in [[a, d, Vector3.FORWARD], [b, c, Vector3.BACK]]:
		m.triangulo(par[0], par[1], Vector3(par[1].x, 0, par[1].z), par[2], MADEIRA)
	m.vara(c, d, 0.04, 0.04, 5, METAL)
	for i in 3:
		_seta(m, Vector3(r.end.x - 0.25 - i * 0.38, (0.25 + i * 0.38) / r.size.x * alto + 0.03, r.get_center().y), alto / r.size.x)
	_bloquear(Vector3(r.get_center().x, 0, r.get_center().y), r.size.x * 0.5, r.size.y * 0.5)


## Flechinha pintada na rampa, apontando para oeste, ladeira acima.
func _seta(m: Malha, p: Vector3, sobe: float) -> void:
	m.triangulo(p + Vector3(-0.2, 0.2 * sobe, 0), p + Vector3(0.05, -0.05 * sobe, -0.25), p + Vector3(0.05, -0.05 * sobe, 0.25), Vector3.UP, VERMELHO)


func _corrimao() -> void:
	var t: Array = Pista.TRILHOS[0]
	var m := _em(Vector3(t[0].x, 0, t[0].y))
	m.vara(Vector3(-t[1], t[3], 0), Vector3(t[1], t[3], 0), 0.06, 0.06, 6, Tela.OURO)
	for x: float in [-0.88, 0.0, 0.88]:
		m.vara(Vector3(x * t[1], 0, 0), Vector3(x * t[1], t[3], 0), 0.05, 0.05, 5, METAL)
		m.caixa(Vector3(x * t[1], 0.02, 0), Vector3(0.24, 0.03, 0.24), METAL)
	_bloquear(Vector3(t[0].x, 0, t[0].y), t[1], 0.08)


## Um contêiner grafitado do lado da pista, com os shapes pendurados na frente.
func _skate_shop() -> void:
	var m := _em(Vector3(0, 0, -3.45))
	m.caixa(Vector3(0, 1.05, 0), Vector3(6.6, 2.1, 1.4), Color("2f8f8a"))
	m.caixa(Vector3(0, 2.12, 0), Vector3(6.75, 0.12, 1.55), Color("1f5f60"))
	m.caixa(Vector3(0, 1.15, 0.7), Vector3(2.3, 1.5, 0.06), ESCURO_DA_LOJA)
	m.caixa(Vector3(0, 0.45, 0.8), Vector3(2.6, 0.9, 0.3), MADEIRA)
	m.caixa(Vector3(0, 0.93, 0.82), Vector3(2.8, 0.08, 0.4), MADEIRA.lightened(0.25))
	for i in 6:
		var x: float = [-2.95, -2.35, -1.75, 1.75, 2.35, 2.95][i]
		m.caixa(Vector3(x, 1.15, 0.75), Vector3(0.34, 1.2, 0.06), CORES[i % 4])
		m.vara(Vector3(x, 1.7, 0.75), Vector3(x, 1.8, 0.75), 0.17, 0.12, 8, CORES[i % 4])
		m.caixa(Vector3(x, 1.15, 0.79), Vector3(0.1, 0.8, 0.02), BRANCO)
	# Manchas de spray no teto, que é o que a câmera vê.
	for i in 5:
		m.vara(Vector3(-2.6 + i * 1.3, 2.18, 0.1 * (i % 3) - 0.1), Vector3(-2.6 + i * 1.3, 2.2, 0.1 * (i % 3) - 0.1), 0.5, 0.5, 9, CORES[(i + 1) % 4])
	_bloquear(Vector3(0, 0, -3.4), 3.3, 0.85)
	_letreiro("SKATE SHOP", Vector3(0, 3.0, -3.5), 0.009)


func _caixa_dagua() -> void:
	_piso(Mapa.GRAMA)
	objeto("watertower", _c + Vector3(-1.9, 0, -2.0), 0.0)
	_cerca(Vector3(-4.0, 0, -4.0), Vector3(4.0, 0, -4.0), BRANCO)
	_cerca(Vector3(-4.0, 0, -4.0), Vector3(-4.0, 0, 4.0), BRANCO)
	_faixa(Vector3(2.0, 0, -1.9), 3.6, 3.4, Color("9a95a8"))
	_palete(Vector3(2.0, 0, -2.8))
	_palete(Vector3(2.0, 0, -1.0))
	_canteiro(Vector3(-1.8, 0, 2.6), 3.4, 1.1, PEDRA)
	_arvore(Vector3(3.2, 0, 2.9))


func _campinho() -> void:
	_piso(Color("b5764a"), 4.95)
	for i in 8:
		_faixa(Vector3(-3.85 + i * 1.1, 0.003, 0), 1.1, 7.4, Mapa.GRAMA if i % 2 else Mapa.GRAMA.lerp(Mapa.GRAMA_ESCURA, 0.6))
	for z: float in [-3.4, 3.4]:
		_faixa(Vector3(0, 0.015, z), 8.5, 0.1)
	for x: float in [-4.2, 0.0, 4.2]:
		_faixa(Vector3(x, 0.015, 0), 0.1, 6.8)
	_arco(Vector3.ZERO, 1.15, 0.0, TAU, 24)
	_em(Vector3.ZERO).disco(0.14, 0.029, 10, BRANCO)
	for lado: float in [-1.0, 1.0]:
		# Grande área, marca do pênalti, meia-lua e escanteios.
		_faixa(Vector3(lado * 2.75, 0.015, 0), 0.1, 3.9)
		for z: float in [-1.9, 1.9]:
			_faixa(Vector3(lado * 3.47, 0.015, z), 1.5, 0.1)
			_arco(Vector3(lado * 4.2, 0, z * 3.4 / 1.9), 0.4, PI * 0.5 if lado > 0.0 else -PI * 0.5, PI, 8, z)
			var bandeira := _em(Vector3(lado * 4.2, 0, z * 3.4 / 1.9))
			bandeira.vara(Vector3.ZERO, Vector3(0, 0.95, 0), 0.03, 0.03, 5, BRANCO)
			for vira: Vector3 in [Vector3.BACK, Vector3.FORWARD]:
				bandeira.triangulo(Vector3(0, 0.95, 0), Vector3(-lado * 0.42, 0.8, 0), Vector3(0, 0.62, 0), vira, VERMELHO if lado < 0.0 else AZUL)
		_em(Vector3(lado * 3.2, 0, 0)).disco(0.08, 0.029, 8, BRANCO)
		_arco(Vector3(lado * 2.75, 0, 0), 0.6, PI * 0.5 if lado > 0.0 else -PI * 0.5, PI, 9)
		_gol(lado)
	_arquibancada()
	# Placas de propaganda na lateral de baixo.
	for i in 5:
		if i == 2:
			continue
		var placa := _em(Vector3((i - 2) * 1.75, 0, 4.35))
		placa.caixa(Vector3(0, 0.26, 0), Vector3(1.6, 0.44, 0.1), CORES[i])
		placa.caixa(Vector3(0, 0.5, 0), Vector3(1.66, 0.06, 0.16), BRANCO)
		_bloquear(Vector3((i - 2) * 1.75, 0, 4.35), 0.82, 0.08)


## Pedaço de círculo pintado no chão; `corta` guarda só o lado de dentro do campo.
func _arco(p: Vector3, raio: float, de: float, quanto: float, partes: int, corta := 0.0) -> void:
	for i in partes:
		var a := de + quanto * i / partes
		var b := de + quanto * (i + 1) / partes
		var u := Vector3(cos(a), 0, sin(a))
		var v := Vector3(cos(b), 0, sin(b))
		if corta != 0.0 and (u.z + v.z) * corta > 0.0:
			continue
		_em(p + Vector3(0, 0.029, 0)).quadro(u * (raio - 0.05), v * (raio - 0.05), v * (raio + 0.05), u * (raio + 0.05), Vector3.UP, BRANCO)


## Trave grossa com rede em xadrez, nos lados, atrás e em cima.
func _gol(lado: float) -> void:
	var m := _em(Vector3(lado * 4.2, 0, 0))
	var fio := Color("e4e8f0")
	const ALTURA := 1.35
	for z: float in [-1.2, 1.2]:
		m.vara(Vector3(0, 0, z), Vector3(0, ALTURA, z), 0.085, 0.085, 8, BRANCO)
		m.vara(Vector3(lado * 0.3, ALTURA, z), Vector3(lado * 0.62, 0, z), 0.035, 0.035, 5, METAL)
		m.vara(Vector3(0, ALTURA, z), Vector3(lado * 0.3, ALTURA, z), 0.035, 0.035, 5, METAL)
		for k in 4:
			var y := 0.27 * (k + 1)
			m.vara(Vector3(0, y, z), Vector3(lado * lerpf(0.62, 0.3, y / ALTURA), y, z), 0.013, 0.013, 3, fio)
		_bloquear(Vector3(lado * 4.5, 0, z), 0.36, 0.08)
	m.vara(Vector3(0, ALTURA, -1.28), Vector3(0, ALTURA, 1.28), 0.085, 0.085, 8, BRANCO)
	m.vara(Vector3(lado * 0.3, ALTURA, -1.2), Vector3(lado * 0.3, ALTURA, 1.2), 0.03, 0.03, 5, METAL)
	m.vara(Vector3(lado * 0.62, 0.03, -1.2), Vector3(lado * 0.62, 0.03, 1.2), 0.035, 0.035, 5, METAL)
	for k in 9:
		var z := -1.2 + 2.4 * k / 8.0
		m.vara(Vector3(0, ALTURA, z), Vector3(lado * 0.3, ALTURA, z), 0.013, 0.013, 3, fio)
		m.vara(Vector3(lado * 0.3, ALTURA, z), Vector3(lado * 0.62, 0, z), 0.013, 0.013, 3, fio)
	for k in 5:
		var y := 0.22 * (k + 1)
		var x := lado * lerpf(0.62, 0.3, y / ALTURA)
		m.vara(Vector3(x, y, -1.2), Vector3(x, y, 1.2), 0.013, 0.013, 3, fio)
	_bloquear(Vector3(lado * 4.82, 0, 0), 0.05, 1.2)


## Três degraus de madeira e o placar, que conta os gols do passeio.
func _arquibancada() -> void:
	var m := _em(Vector3(0.6, 0, -4.35))
	for k in 2:
		m.caixa(Vector3(0, 0.2 + k * 0.28, 0.1 - k * 0.42), Vector3(4.6, 0.4 + k * 0.56, 0.42), MADEIRA.darkened(0.15 * k))
		m.caixa(Vector3(0, 0.42 + k * 0.56, 0.1 - k * 0.42), Vector3(4.7, 0.07, 0.46), CORES[k * 2])
	_bloquear(Vector3(0.6, 0, -4.46), 2.35, 0.45)
	m = _em(Vector3(-3.0, 0, -4.4))
	for x: float in [-0.6, 0.6]:
		m.vara(Vector3(x, 0, 0), Vector3(x, 1.5, 0), 0.05, 0.05, 6, METAL)
	m.caixa(Vector3(0, 1.75, 0), Vector3(1.9, 1.0, 0.14), Tela.ESCURO)
	m.caixa(Vector3(0, 2.29, 0), Vector3(2.0, 0.1, 0.22), FOLHA)
	_bloquear(Vector3(-3.0, 0, -4.4), 0.7, 0.1)
	placar = _letreiro("GOLS 0", Vector3(-3.0, 1.95, -3.95), 0.0062)
	placar.modulate = Tela.OURO


## A poltrona do Seu Arlindo, virada para o salão. O assento é curto na
## frente para as pernas dele aparecerem.
func _poltrona(p: Vector3) -> void:
	var m := _em(p, Bar.VIRADO)
	var couro := Color("b8434c")
	var pe := MADEIRA.darkened(0.35)
	for x: float in [-0.46, 0.46]:
		for z: float in [-0.5, 0.12]:
			m.vara(Vector3(x, 0, z), Vector3(x, 0.2, z), 0.04, 0.06, 6, pe)
	m.caixa(Vector3(0, 0.31, -0.19), Vector3(1.04, 0.24, 0.76), couro.darkened(0.15))
	m.caixa(Vector3(0, 0.45, -0.17), Vector3(0.78, 0.08, 0.68), couro.lightened(0.1))
	# Encosto alto, arredondado em cima, com botões.
	m.caixa(Vector3(0, 0.98, -0.5), Vector3(0.98, 1.1, 0.18), couro)
	m.vara(Vector3(-0.49, 1.53, -0.5), Vector3(0.49, 1.53, -0.5), 0.13, 0.13, 10, couro.lightened(0.12))
	for x: float in [-0.22, 0.22]:
		for y: float in [0.85, 1.2]:
			m.bola(Vector3(x, y, -0.4), Vector3.ONE * 0.04, 6, 4, Tela.OURO)
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.55, 0.55, -0.19), Vector3(0.18, 0.36, 0.72), couro)
		m.vara(Vector3(lado * 0.55, 0.75, -0.55), Vector3(lado * 0.55, 0.75, 0.19), 0.12, 0.12, 10, couro.lightened(0.12))
	_bloquear(p, 0.65, 0.55)


## Mesa de toalha, com três cadeiras de encosto. A do oeste é a do Bud.
func _mesa_de_bar(p: Vector3, toalha: Color) -> void:
	var m := _em(p)
	m.vara(Vector3.ZERO, Vector3(0, 0.74, 0), 0.1, 0.1, 8, MADEIRA.darkened(0.3))
	m.vara(Vector3(0, 0.72, 0), Vector3(0, 0.82, 0), 0.74, 0.74, 14, MADEIRA.lightened(0.2))
	m.vara(Vector3(0, 0.815, 0), Vector3(0, 0.835, 0), 0.54, 0.54, 14, toalha)
	for lado: Vector3 in Bar.CADEIRAS:
		var o := lado * Bar.CADEIRA
		var atravessado := Vector3(lado.z, 0, lado.x).abs()
		m.caixa(o + Vector3(0, 0.41, 0), Vector3(0.52, 0.08, 0.52), MADEIRA)
		for x: float in [-0.2, 0.2]:
			for z: float in [-0.2, 0.2]:
				m.caixa(o + Vector3(x, 0.19, z), Vector3(0.07, 0.38, 0.07), MADEIRA.darkened(0.25))
		var costas := o + lado * 0.25
		for x: float in [-0.21, 0.21]:
			m.caixa(costas + atravessado * x + Vector3(0, 0.72, 0), Vector3(0.07, 0.56, 0.07), MADEIRA.darkened(0.25))
		m.caixa(costas + Vector3(0, 0.95, 0), lado.abs() * 0.07 + atravessado * 0.52 + Vector3(0, 0.2, 0), MADEIRA)
	_bloquear(p, 0.8, 0.8)


## O bar do Seu Arlindo: balcão de madeira, prateleira de garrafas e mesinhas.
func _bar() -> void:
	for i in 14:
		_faixa(Vector3(-3.9 + i * 0.6, 0, 0), 0.56, 8.4, MADEIRA.darkened(0.05 if i % 2 else 0.15))
	var escura := Color("5a3424")
	var m := _em(Vector3(-1.5, 0, -3.95))
	# A prateleira de garrafas, no fundo.
	for x: float in [-1.9, 1.9]:
		m.caixa(Vector3(x, 1.1, 0), Vector3(0.14, 2.2, 0.4), escura)
	for y: float in [0.9, 1.55, 2.2]:
		m.caixa(Vector3(0, y, 0), Vector3(3.9, 0.08, 0.45), MADEIRA)
		for i in 11 if y < 2.0 else 0:
			var o := Vector3(-1.65 + i * 0.33, y + 0.04, 0)
			var vidro: Color = [FOLHA, Color("8a5530"), AZUL, Tela.OURO][(i + int(y)) % 4]
			m.vara(o, o + Vector3(0, 0.3, 0), 0.09, 0.09, 7, vidro)
			m.vara(o + Vector3(0, 0.3, 0), o + Vector3(0, 0.46, 0), 0.04, 0.04, 6, vidro)
	m = _em(Vector3(-1.5, 0, -2.2))
	m.caixa(Vector3(0, 0.55, 0), Vector3(4.0, 1.1, 1.2), escura)
	m.caixa(Vector3(0, 1.13, 0), Vector3(4.2, 0.1, 1.4), MADEIRA.lightened(0.2))
	# Garrafas em cima do balcão e a torneira de chope.
	for i in 6:
		var o := Vector3(-1.6 + i * 0.34, 1.18, -0.15)
		var vidro: Color = [FOLHA, Color("8a5530"), AZUL][i % 3]
		m.vara(o, o + Vector3(0, 0.36, 0), 0.1, 0.1, 7, vidro)
		m.vara(o + Vector3(0, 0.36, 0), o + Vector3(0, 0.56, 0), 0.045, 0.045, 6, vidro)
	m.vara(Vector3(1.1, 1.18, 0), Vector3(1.1, 1.62, 0), 0.07, 0.07, 6, METAL)
	m.vara(Vector3(1.1, 1.58, 0), Vector3(1.1, 1.58, 0.3), 0.05, 0.05, 6, Tela.OURO)
	for x: float in [0.4, 1.6]:
		m.vara(Vector3(x, 1.18, 0.35), Vector3(x, 1.42, 0.35), 0.1, 0.12, 7, Tela.OURO)
		m.vara(Vector3(x, 1.42, 0.35), Vector3(x, 1.5, 0.35), 0.13, 0.13, 7, BRANCO)
	_bloquear(Vector3(-1.5, 0, -2.2), 2.1, 0.7)
	_poltrona(Bar.POLTRONA)
	for i in Bar.MESAS.size():
		_mesa_de_bar(Bar.MESAS[i], VERMELHO if i == 1 else Tela.OURO)
	# Os esteios do telhado; o telhado em si é do `Bar`, que o deixa transparente.
	for p: Vector3 in Bar.ESTEIOS:
		var esteio := _em(p)
		esteio.vara(Vector3.ZERO, Vector3(0, Bar.ALTURA, 0), 0.1, 0.09, 8, escura)
		_bloquear(p, 0.12, 0.12)
	_vaso(Vector3(3.7, 0, -1.2))
	_vaso(Vector3(3.7, 0, 3.4))
	_lixeira(Vector3(1.3, 0, -3.3), escura)


## A barraca e o Zé ficam por conta do passeio.
func _do_ze() -> void:
	_piso(Color("c9a56b"))
	_cerca(Vector3(-4.0, 0, -4.0), Vector3(4.0, 0, -4.0))
	_cerca(Vector3(-4.0, 0, -4.0), Vector3(-4.0, 0, 3.0))
	_palete(Vector3(-2.6, 0, -3.1))
	_palete(Vector3(2.7, 0, -3.1))
	for p: Vector3 in [Vector3(3.2, 0, 0.1), Vector3(3.2, 0, 1.5)]:
		var m := _em(p)
		m.vara(Vector3(0, 0.5, -0.55), Vector3(0, 0.5, 0.55), 0.5, 0.5, 10, Color("e0b84a"))
		for z: float in [-0.25, 0.25]:
			m.vara(Vector3(0, 0.5, z - 0.03), Vector3(0, 0.5, z + 0.03), 0.52, 0.52, 10, MADEIRA.darkened(0.3))
		_bloquear(p, 0.5, 0.55)
	var roda := _em(Vector3(-3.2, 0, 0.4))
	roda.caixa(Vector3(0, 0.5, 0), Vector3(1.2, 0.4, 1.9), MADEIRA)
	roda.caixa(Vector3(0, 0.71, 0), Vector3(1.0, 0.04, 1.7), TERRA)
	for lado: float in [-1.0, 1.0]:
		roda.vara(Vector3(lado * 0.62, 0.4, 0), Vector3(lado * 0.74, 0.4, 0), 0.42, 0.42, 10, MADEIRA.darkened(0.35))
	for z: float in [-0.5, 0.4]:
		_carimbar(_mudas[_qual], Vector3(-3.2, 0.7, 0.4 + z), 1.0)
	_bloquear(Vector3(-3.2, 0, 0.4), 0.75, 0.95)
	_descanso(Vector3(-2.4, 0, 3.7))
	_arvore(Vector3(3.5, 0, 3.6), 1.5)


## A roda livre em volta da água é o caminho do vendedor de picolé.
func _chafariz() -> void:
	_xadrez(Color("d8cfe6"), Color("bdb2d4"))
	var m := _em(Vector3.ZERO)
	m.vara(Vector3.ZERO, Vector3(0, 0.5, 0), 1.75, 1.7, 14, PEDRA)
	m.disco(1.45, 0.52, 14, Color("5fc4f0"))
	m.vara(Vector3(0, 0.5, 0), Vector3(0, 1.2, 0), 0.24, 0.18, 8, PEDRA)
	m.vara(Vector3(0, 1.2, 0), Vector3(0, 1.4, 0), 0.3, 0.85, 12, PEDRA.lightened(0.15))
	pintura.transformacao = Transform3D(Basis.IDENTITY, _c + Vector3(0, 0.9, 0))
	pintura.disco(0.75, 0.52, 12, Color("8ad8ff"))
	var agua := Malha.new()
	agua.vara(Vector3.ZERO, Vector3(0, 0.8, 0), 0.1, 0.16, 6, Color("d8f4ff"))
	for i in 7:
		var rumo := Vector3(cos(TAU * i / 7.0), 0, sin(TAU * i / 7.0))
		agua.vara(Vector3(0, 0.75, 0), rumo * 0.45 + Vector3(0, 0.62, 0), 0.07, 0.06, 4, Color("d8f4ff"))
		agua.vara(rumo * 0.45 + Vector3(0, 0.62, 0), rumo * 0.62, 0.06, 0.03, 4, Color("aee6ff"))
	_jato.mesh = agua.pronta()
	_jato.material_override = Malha.material()
	_jato.position = _c + Vector3(0, 1.4, 0)
	add_child(_jato)
	_bloquear(Vector3.ZERO, 1.7, 1.25)
	_bloquear(Vector3.ZERO, 1.25, 1.7)
	for z: float in [-4.45, 4.45]:
		_descanso(Vector3(-0.7, 0, z))
	for x: float in [-4.4, 4.4]:
		_canteiro(Vector3(x, 0, 0), 0.8, 3.4, PEDRA)
		_vaso(Vector3(x, 0, 4.4), ROXO)


func _feira() -> void:
	_piso(Color("c9bfae"))
	_barraca(Vector3(-2.6, 0, -2.6), VERMELHO)
	_barraca(Vector3(1.6, 0, -2.6), FOLHA)
	_barraca(Vector3(-2.6, 0, 1.6), Tela.OURO)
	_barraca(Vector3(1.6, 0, 1.6), AZUL)
	_letreiro("FEIRA", Vector3(-0.5, 3.0, -3.4), 0.009)
	for p: Vector3 in [Vector3(-0.5, 0, -2.8), Vector3(-0.5, 0, 1.4)]:
		var m := _em(p)
		m.caixa(Vector3(0, 0.22, 0), Vector3(0.95, 0.44, 0.7), MADEIRA.lightened(0.1))
		m.caixa(Vector3(0, 0.62, 0), Vector3(0.8, 0.36, 0.6), MADEIRA.lightened(0.25))
		_bloquear(p, 0.48, 0.35)
	_lixeira(Vector3(3.7, 0, -2.6))
	_vaso(Vector3(3.8, 0, 3.8))


func _palco() -> void:
	_piso(Mapa.GRAMA)
	var m := _em(Vector3(0, 0, -2.4))
	m.caixa(Vector3(0, 0.3, 0), Vector3(6.4, 0.6, 2.8), MADEIRA)
	m.caixa(Vector3(0, 0.62, 0), Vector3(6.6, 0.08, 3.0), MADEIRA.lightened(0.25))
	for k in 12:
		m.caixa(Vector3(-3.03 + k * 0.55, 1.75, -1.35), Vector3(0.55, 2.2, 0.1), ROXO if k % 2 else ROXO.darkened(0.25))
	for x: float in [-2.6, 2.6]:
		m.caixa(Vector3(x, 1.4, 0.6), Vector3(0.9, 1.5, 0.7), Color("2c2838"))
		for y: float in [1.05, 1.7]:
			m.ficha(Vector3(x, y, 0.96), Vector2(0.28, 0.28), 10, METAL)
	m.vara(Vector3(0, 0.66, 0.5), Vector3(0, 1.75, 0.5), 0.03, 0.03, 5, METAL)
	m.bola(Vector3(0, 1.82, 0.5), Vector3.ONE * 0.11, 7, 5, Tela.ESCURO)
	_bloquear(Vector3(0, 0, -2.4), 3.3, 1.5)
	_bandeirinhas(Vector3(-4.2, 0, 0.6), Vector3(4.2, 0, 0.6), 3.0)
	_banco(Vector3(-1.7, 0, 1.9))
	_banco(Vector3(1.7, 0, 1.9))
	_banco(Vector3(-1.7, 0, 3.3))
	_banco(Vector3(1.7, 0, 3.3))
	_lixeira(Vector3(3.7, 0, 3.3))


## Fica livre no meio: é onde se chega, a Dona Cida espera e o cachorro mora.
func _jardim_da_loja() -> void:
	_piso(Mapa.GRAMA)
	for k in 9:
		_faixa(Vector3(0, 0.005, -4.4 + k * 1.1), 2.2, 0.95, Color("d8cfe6"))
	_canteiro(Vector3(-3.5, 0, -1.2), 1.1, 4.4, PEDRA)
	_canteiro(Vector3(3.5, 0, 0.4), 1.1, 6.2, PEDRA)
	_banco(Vector3(-2.3, 0, -1.2), PI / 2)
	_banco(Vector3(2.3, 0, 0.4), PI / 2)
	_lixeira(Vector3(2.3, 0, 1.9))
	# A casinha do caramelo.
	var m := _em(Vector3(2.4, 0, -2.9))
	m.caixa(Vector3(0, 0.4, 0), Vector3(0.95, 0.8, 1.0), VERMELHO)
	m.caixa(Vector3(0, 0.32, 0.51), Vector3(0.5, 0.56, 0.02), Tela.ESCURO)
	for lado: float in [-1.0, 1.0]:
		pintura.transformacao = Transform3D(Basis(Vector3.BACK, -lado * 0.7), _c + Vector3(2.4 + lado * 0.3, 1.0, -2.9))
		pintura.caixa(Vector3.ZERO, Vector3(0.85, 0.1, 1.2), BRANCO)
	_bloquear(Vector3(2.4, 0, -2.9), 0.5, 0.5)


func _parquinho() -> void:
	_piso(Color("e6cf95"))
	var m := _em(Vector3(-2.2, 0, -1.9))
	for x: float in [-0.45, 0.45]:
		for z: float in [-1.4, -0.5]:
			m.vara(Vector3(x, 0, z), Vector3(x, 1.9, z), 0.06, 0.06, 5, Tela.OURO)
	m.caixa(Vector3(0, 1.3, -0.95), Vector3(1.05, 0.1, 1.05), AZUL)
	for y: float in [0.3, 0.6, 0.9, 1.2]:
		m.vara(Vector3(-0.45, y, -1.45), Vector3(0.45, y, -1.45), 0.04, 0.04, 4, METAL)
	for lado: float in [-0.45, 0.45]:
		m.vara(Vector3(lado, 1.45, -0.45), Vector3(lado, 0.2, 2.0), 0.07, 0.07, 5, VERMELHO)
	m.quadro(Vector3(-0.45, 1.33, -0.45), Vector3(0.45, 1.33, -0.45), Vector3(0.45, 0.1, 2.0), Vector3(-0.45, 0.1, 2.0), Vector3.UP, VERMELHO.lightened(0.2))
	_bloquear(Vector3(-2.2, 0, -1.6), 0.55, 1.75)
	m = _em(Vector3(1.8, 0, -2.4))
	# O que se mexe, assentos e tábua, é do Parquinho.
	var alto := Parquinho.TRAVE.y
	for x: float in [-1.6, 1.6]:
		for z: float in [-0.8, 0.8]:
			m.vara(Vector3(x, 0, z), Vector3(x, alto, 0), 0.07, 0.07, 5, FOLHA)
		_bloquear(Vector3(1.8 + x, 0, -2.4), 0.1, 0.7)
	m.vara(Vector3(-1.7, alto, 0), Vector3(1.7, alto, 0), 0.07, 0.07, 6, FOLHA)
	m = _em(Vector3(1.6, 0, 1.9))
	m.vara(Vector3(0, 0, 0), Vector3(0, 0.6, 0), 0.24, 0.1, 7, METAL)
	_bloquear(Vector3(1.6, 0, 1.9), 1.6, 0.2)
	# Amarelinha.
	for i in 6:
		for x: float in ([0.0] if i % 2 == 0 else [-0.36, 0.36]):
			_faixa(Vector3(-2.5 + x, 0.01, 3.7 - i * 0.6), 0.62, 0.52, CORES[i])
	_descanso(Vector3(1.6, 0, 3.9))


func _do_caio() -> void:
	_piso(Color("3b3257"))
	_faixa(Vector3(0, 0.01, 1.9), 2.4, 5.0, Color("8c2f5a"))
	for x: float in [-1.5, 1.5]:
		var m := _em(Vector3(x, 0, 0))
		for z: float in [2.2, 4.2]:
			m.vara(Vector3(0, 0, z), Vector3(0, 0.9, z), 0.06, 0.06, 6, Tela.OURO)
			m.bola(Vector3(0, 0.95, z), Vector3.ONE * 0.12, 7, 5, Tela.OURO)
		m.vara(Vector3(0, 0.8, 2.2), Vector3(0, 0.55, 3.2), 0.04, 0.04, 4, VERMELHO)
		m.vara(Vector3(0, 0.55, 3.2), Vector3(0, 0.8, 4.2), 0.04, 0.04, 4, VERMELHO)
		_bloquear(Vector3(x, 0, 3.2), 0.1, 1.05)
	for p: Vector3 in [Vector3(-3.5, 0, -3.5), Vector3(3.5, 0, -3.5), Vector3(-3.5, 0, 3.5), Vector3(3.5, 0, 3.5)]:
		_vaso(p, Tela.OURO)
	# A poltrona importada.
	var m := _em(Vector3(2.9, 0, 0.4), -0.5)
	m.caixa(Vector3(0, 0.35, 0), Vector3(1.1, 0.5, 1.0), ROXO)
	m.caixa(Vector3(0, 0.85, -0.45), Vector3(1.1, 1.1, 0.25), ROXO.darkened(0.15))
	for lado: float in [-0.55, 0.55]:
		m.caixa(Vector3(lado, 0.6, 0), Vector3(0.22, 0.5, 1.0), Tela.OURO)
	_bloquear(Vector3(2.9, 0, 0.4), 0.7, 0.65)
	_faixa(Vector3(-3.0, 0.0, 0.4), 1.5, 1.5, Color("8c2f5a"))
	_canteiro(Vector3(-3.0, 0, 0.4), 1.1, 2.6, Tela.OURO)


func _ponto_de_onibus() -> void:
	_piso(Color("a7a3b5"))
	_canteiro(Vector3(0.6, 0, -3.5), 5.6, 1.1, PEDRA)
	var m := _em(Vector3(-1.4, 0, 2.6))
	for x: float in [-1.7, 1.7]:
		m.caixa(Vector3(x, 1.15, -0.6), Vector3(0.1, 2.3, 0.1), METAL)
	m.caixa(Vector3(0, 1.2, -0.65), Vector3(3.4, 1.3, 0.06), Color("9fdcf5"))
	m.caixa(Vector3(0, 2.3, -0.35), Vector3(3.8, 0.1, 0.9), AZUL)
	_banco(Vector3(-1.4, 0, 2.6))
	_bloquear(Vector3(-1.4, 0, 1.97), 1.75, 0.1)
	m = _em(Vector3(1.2, 0, 3.6))
	m.vara(Vector3.ZERO, Vector3(0, 2.2, 0), 0.05, 0.05, 6, METAL)
	m.caixa(Vector3(0, 2.1, 0), Vector3(0.8, 0.8, 0.08), AZUL)
	m.caixa(Vector3(0, 2.15, 0.05), Vector3(0.5, 0.36, 0.04), BRANCO)
	for x: float in [-0.15, 0.15]:
		m.ficha(Vector3(x, 1.93, 0.08), Vector2(0.07, 0.07), 7, BRANCO)
	_bloquear(Vector3(1.2, 0, 3.6), 0.1, 0.1)
	_lixeira(Vector3(0.9, 0, 2.5), AZUL)
	# Bicicletário.
	m = _em(Vector3(1.6, 0, -0.6))
	for k in 4:
		m.vara(Vector3(-1.2 + k * 0.8, 0, -0.5), Vector3(-1.2 + k * 0.8, 0.7, -0.5), 0.04, 0.04, 5, METAL)
	m.vara(Vector3(-1.2, 0.7, -0.5), Vector3(1.2, 0.7, -0.5), 0.04, 0.04, 5, METAL)
	for k in 3:
		_em(Vector3(0.8 + k * 0.8, 0, -0.5))
		Ciclista.desenhar_quadro(pintura, CORES[k])
		for z: float in [Ciclista.EIXO, -Ciclista.EIXO]:
			_em(Vector3(0.8 + k * 0.8, Ciclista.RODA, -0.5 + z))
			Ciclista.desenhar_roda(pintura)
	_bloquear(Vector3(1.6, 0, -0.5), 1.3, 0.9)
	_arvore(Vector3(-3.4, 0, -1.2), 1.5)
	_vaso(Vector3(3.8, 0, 3.8), AZUL)


func _lago() -> void:
	_piso(Mapa.GRAMA)
	var m := _em(Vector3.ZERO)
	m.disco(3.0, 0.02, 18, Color("cbb98a"))
	m.disco(2.65, 0.04, 18, Color("4fb3e0"))
	m.disco(1.6, 0.05, 16, Color("6cc8ee"))
	for i in 16:
		var a := TAU * i / 16.0
		m.bola(Vector3(cos(a) * 2.8, 0.08, sin(a) * 2.8), Vector3(0.36, 0.22, 0.3), 6, 4, PEDRA if i % 3 else PEDRA.darkened(0.15))
	_bloquear(Vector3.ZERO, 2.9, 1.3)
	_bloquear(Vector3.ZERO, 1.3, 2.9)
	_bloquear(Vector3.ZERO, 2.2, 2.2)
	var pato := Malha.new()
	pato.bola(Vector3(0, 0.12, 0), Vector3(0.2, 0.16, 0.3), 8, 5, BRANCO)
	pato.bola(Vector3(0, 0.38, 0.22), Vector3.ONE * 0.13, 7, 5, BRANCO)
	pato.vara(Vector3(0, 0.2, 0.2), Vector3(0, 0.36, 0.22), 0.08, 0.07, 6, BRANCO)
	pato.caixa(Vector3(0, 0.36, 0.38), Vector3(0.12, 0.05, 0.14), Color("ff9a3d"))
	var malha := pato.pronta()
	for i in 3:
		_patos.append(_solto(malha, _c))
	for p: Vector3 in [Vector3(-3.5, 0, 3.5), Vector3(3.5, 0, -3.5), Vector3(3.5, 0, 3.5)]:
		_arvore(p, 1.5)
	_descanso(Vector3(-0.7, 0, -4.0))


func _banca() -> void:
	_xadrez(Color("d9c9a8"), Color("c7b28c"))
	var m := _em(Vector3(-0.6, 0, -2.2))
	m.caixa(Vector3(0, 1.1, -0.2), Vector3(3.6, 2.2, 1.8), FOLHA)
	m.caixa(Vector3(0, 2.25, 0), Vector3(4.0, 0.14, 2.4), FOLHA.darkened(0.25))
	m.caixa(Vector3(0, 1.3, 0.72), Vector3(3.2, 1.3, 0.06), Tela.ESCURO)
	for i in 7:
		for k in 2:
			m.caixa(Vector3(-1.35 + i * 0.45, 1.0 + k * 0.6, 0.78), Vector3(0.36, 0.48, 0.05), CORES[(i + k * 2) % CORES.size()])
	pintura.transformacao *= Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0, 0.5, 1.05))
	m.caixa(Vector3.ZERO, Vector3(3.4, 0.1, 0.8), MADEIRA)
	for i in 7:
		m.caixa(Vector3(-1.35 + i * 0.45, 0.08, 0), Vector3(0.36, 0.05, 0.6), CORES[(i * 5 + 1) % CORES.size()])
	_bloquear(Vector3(-0.6, 0, -2.0), 1.9, 1.35)
	_letreiro("BANCA", Vector3(-0.6, 2.8, -1.4), 0.009)
	_descanso(Vector3(-2.4, 0, 1.6))
	_arvore(Vector3(3.3, 0, 3.2))
	_arvore(Vector3(3.3, 0, -2.6), 1.5)
	_vaso(Vector3(-3.7, 0, 3.7))
	_mesa(Vector3(0.6, 0, 2.6), Tela.OURO)


func _horta() -> void:
	_piso(Mapa.GRAMA)
	for x: float in [-2.6, 0.0, 2.6]:
		_canteiro(Vector3(x, 0, -2.6), 1.6, 2.4)
		_canteiro(Vector3(x, 0, 1.6), 1.6, 2.4)
	_cerca(Vector3(-4.1, 0, -4.1), Vector3(4.1, 0, -4.1), BRANCO)
	_cerca(Vector3(4.1, 0, -4.1), Vector3(4.1, 0, 4.1), BRANCO)
	# Espantalho de gorro, para ninguém comer a horta.
	var m := _em(Vector3(1.3, 0, -0.5))
	m.vara(Vector3.ZERO, Vector3(0, 1.7, 0), 0.06, 0.06, 5, MADEIRA)
	m.vara(Vector3(-0.8, 1.2, 0), Vector3(0.8, 1.2, 0), 0.06, 0.06, 5, MADEIRA)
	m.caixa(Vector3(0, 1.05, 0), Vector3(0.6, 0.7, 0.3), AZUL)
	m.bola(Vector3(0, 1.75, 0), Vector3.ONE * 0.3, 8, 6, Color("e8d4a0"))
	m.vara(Vector3(0, 1.92, 0), Vector3(0, 2.0, 0), 0.6, 0.55, 10, Color("d9a63f"))
	m.vara(Vector3(0, 2.0, 0), Vector3(0, 2.3, 0), 0.32, 0.22, 10, Color("d9a63f"))
	_bloquear(Vector3(1.3, 0, -0.5), 0.15, 0.15)
	m = _em(Vector3(-3.4, 0, 3.8))
	m.vara(Vector3.ZERO, Vector3(0, 0.9, 0), 0.38, 0.38, 10, AZUL)
	m.disco(0.33, 0.91, 10, Color("8ad8ff"))
	_bloquear(Vector3(-3.4, 0, 3.8), 0.38, 0.38)


func _pastel() -> void:
	_xadrez(Color("e6d2c0"), Color("d69a86"))
	var m := _em(Vector3(-0.4, 0, -2.5))
	m.caixa(Vector3(0, 1.35, 0), Vector3(4.4, 1.9, 1.8), Tela.OURO)
	m.caixa(Vector3(0, 0.62, 0), Vector3(4.44, 0.4, 1.84), VERMELHO)
	m.caixa(Vector3(0, 2.34, 0), Vector3(4.2, 0.12, 1.6), BRANCO)
	m.caixa(Vector3(-0.3, 1.6, 0.9), Vector3(2.6, 0.9, 0.06), Tela.ESCURO)
	m.caixa(Vector3(-0.3, 1.1, 1.1), Vector3(2.8, 0.08, 0.5), BRANCO)
	for i in 4:
		m.bola(Vector3(-1.2 + i * 0.6, 1.24, 1.1), Vector3(0.24, 0.1, 0.16), 7, 4, Color("e0a04a"))
	for x: float in [-1.4, 1.4]:
		m.vara(Vector3(x, 0.36, 0.7), Vector3(x, 0.36, 0.98), 0.36, 0.36, 10, Color("2c2838"))
		m.vara(Vector3(x, 0.36, 0.96), Vector3(x, 0.36, 1.0), 0.17, 0.17, 8, METAL)
	_bloquear(Vector3(-0.4, 0, -2.4), 2.25, 1.1)
	_toldo(Vector3(-0.7, 2.3, -1.2), 0.0, 5, VERMELHO, BRANCO)
	_letreiro("PASTEL", Vector3(-0.4, 3.0, -2.2), 0.009)
	_mesa(Vector3(-2.4, 0, 1.6), VERMELHO)
	_mesa(Vector3(1.3, 0, 1.8), Tela.OURO)
	_lixeira(Vector3(2.7, 0, -2.4), VERMELHO)
	_arvore(Vector3(3.5, 0, 3.5), 1.5)
	_vaso(Vector3(-3.8, 0, 3.8))


func _piquenique() -> void:
	_piso(Mapa.GRAMA)
	var m := _em(Vector3(-0.4, 0, 0.6))
	for i in 6:
		for k in 5:
			m.caixa(Vector3(-1.25 + i * 0.5, 0.011, -1.0 + k * 0.5), Vector3(0.5, 0.03, 0.5), VERMELHO if (i + k) % 2 else BRANCO)
	m.caixa(Vector3(-0.7, 0.25, -0.5), Vector3(0.8, 0.42, 0.5), MADEIRA)
	m.vara(Vector3(-1.05, 0.45, -0.5), Vector3(-0.7, 0.8, -0.5), 0.04, 0.04, 4, MADEIRA.darkened(0.3))
	m.vara(Vector3(-0.7, 0.8, -0.5), Vector3(-0.35, 0.45, -0.5), 0.04, 0.04, 4, MADEIRA.darkened(0.3))
	m.vara(Vector3(0.5, 0.05, 0.3), Vector3(0.5, 0.1, 0.3), 0.32, 0.32, 10, AZUL)
	m.bola(Vector3(0.5, 0.18, 0.3), Vector3(0.22, 0.12, 0.22), 8, 4, Color("e0a04a"))
	_bloquear(Vector3(-1.1, 0, 0.1), 0.4, 0.25)
	for p: Vector3 in [Vector3(-3.4, 0, -2.6), Vector3(3.4, 0, -3.4), Vector3(3.4, 0, 1.0), Vector3(-3.4, 0, 3.4)]:
		_arvore(p)
	_descanso(Vector3(-0.3, 0, -3.6))
	_canteiro(Vector3(1.0, 0, 3.6), 3.4, 1.0, PEDRA)


## O aro e a tabela têm as medidas de Cesta, que é quem faz a conta.
func _basquete() -> void:
	_piso(Color("d9803f"))
	_faixa(Vector3(0, 0.004, -2.6), 2.6, 2.8, Color("3d5f9a"))
	for x: float in [-4.0, 4.0]:
		_faixa(Vector3(x, 0.015, 0), 0.1, 8.0)
	for z: float in [-4.0, 4.0]:
		_faixa(Vector3(0, 0.015, z), 8.1, 0.1)
	for x: float in [-1.3, 1.3]:
		_faixa(Vector3(x, 0.012, -2.6), 0.08, 2.8)
	_faixa(Vector3(0, 0.012, -1.2), 2.68, 0.08)
	_arco(Vector3(0, 0, -1.2), 0.9, 0.0, PI, 14)
	var antes := Vector3.ZERO
	for i in 25:
		var a := PI * i / 24.0
		var aqui := Vector3(cos(a) * 3.2, 0.028, -3.0 + sin(a) * 4.4)
		if i > 0:
			var lado := (aqui - antes).normalized().cross(Vector3.UP) * 0.05
			_em(Vector3.ZERO).quadro(antes - lado, aqui - lado, aqui + lado, antes + lado, Vector3.UP, BRANCO)
		antes = aqui
	var aro := Cesta.ARO - _c
	# A última linha, de onde vale 4: dourada e tracejada.
	for i in range(0, 60, 2):
		var u := Vector3(cos(PI * i / 60.0), 0, sin(PI * i / 60.0))
		var v := Vector3(cos(PI * (i + 1) / 60.0), 0, sin(PI * (i + 1) / 60.0))
		var chao := Vector3(aro.x, 0.028, aro.z)
		if absf(u.x) * Cesta.LONGE < 3.95 and absf(v.x) * Cesta.LONGE < 3.95:
			_em(Vector3.ZERO).quadro(chao + u * (Cesta.LONGE - 0.05), chao + v * (Cesta.LONGE - 0.05), chao + v * (Cesta.LONGE + 0.05), chao + u * (Cesta.LONGE + 0.05), Vector3.UP, Tela.OURO)
	var m := _em(Vector3(0, 0, -4.45))
	m.vara(Vector3.ZERO, Vector3(0, 2.5, 0), 0.11, 0.09, 8, METAL)
	m.vara(Vector3(0, 2.5, 0), Vector3(0, 2.7, 0.3), 0.08, 0.08, 6, METAL)
	m.caixa(Vector3(0, 0.55, 0), Vector3(0.42, 1.1, 0.42), VERMELHO)
	m = _em(Vector3(0, 0, Cesta.TABELA_Z - _c.z - 0.05))
	var meio_y := Cesta.TABELA.get_center().y
	m.caixa(Vector3(0, meio_y, 0), Vector3(Cesta.TABELA.size.x, Cesta.TABELA.size.y, 0.1), BRANCO)
	m.caixa(Vector3(0, Cesta.TABELA.end.y, 0), Vector3(Cesta.TABELA.size.x + 0.08, 0.09, 0.16), VERMELHO)
	m.caixa(Vector3(0, meio_y - 0.1, 0.052), Vector3(0.75, 0.55, 0.012), VERMELHO)
	m.caixa(Vector3(0, meio_y - 0.1, 0.056), Vector3(0.6, 0.4, 0.016), BRANCO)
	m = _em(aro)
	m.vara(Vector3(0, 0, -0.5), Vector3(0, 0, -Cesta.RAIO_DO_ARO), 0.05, 0.05, 5, VERMELHO)
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var u := Vector3(cos(a), 0, sin(a))
		var v := Vector3(cos(b), 0, sin(b))
		m.vara(u * Cesta.RAIO_DO_ARO, v * Cesta.RAIO_DO_ARO, 0.04, 0.04, 5, VERMELHO)
		var baixo := Vector3(cos((a + b) * 0.5), 0, sin((a + b) * 0.5)) * 0.27 + Vector3(0, -0.5, 0)
		m.vara(u * Cesta.RAIO_DO_ARO, baixo, 0.014, 0.014, 3, BRANCO)
		m.vara(v * Cesta.RAIO_DO_ARO, baixo, 0.014, 0.014, 3, BRANCO)
	_bloquear(Vector3(0, 0, -4.45), 0.22, 0.22)
	_banco(Vector3(4.5, 0, 0.6), PI / 2)
	_lixeira(Vector3(4.5, 0, 2.1), AZUL)
