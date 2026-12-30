class_name Viatura
extends Figurante
## A ronda da polícia: de tempos em tempos cruza a cidade por uma rua só, a
## mesma até a próxima partida. Quem estiver no caminho leva uma blitz.

signal parou

## Cada rua com o nome do lugar mais conhecido dela, na mão que a bicicleta não usa.
const RUAS: Array[Dictionary] = [
	{ "nome": "Rua do Chafariz", "por": [Vector3(-1.5, 0, -46), Vector3(-1.5, 0, 62)] },
	{ "nome": "Rua da Horta", "por": [Vector3(21.5, 0, -46), Vector3(21.5, 0, 21.5), Vector3(46, 0, 21.5)] },
	{ "nome": "Rua do Pastel", "por": [Vector3(-46, 0, 1.5), Vector3(46, 0, 1.5)] },
	{ "nome": "Rua da Banca", "por": [Vector3(46, 0, -21.5), Vector3(-46, 0, -21.5)] },
	{ "nome": "Rua do Campinho", "por": [Vector3(-46, 0, 41.5), Vector3(-1.5, 0, 41.5), Vector3(-1.5, 0, 62)] },
]
const RAPIDEZ := 6.5
const PRIMEIRA := Vector2(45, 75)
const ENTRE := Vector2(60, 90)
const ALCANCE := 4.8
## Quanto mais longe ela para com o olho todo vermelho, e de quão perto precisa
## chegar de quem está de óculos. Este não pode ser menor que 3,3: é onde ela
## freia atrás de quem está na frente.
const ALCANCE_DO_OLHO := 4.2
const ALCANCE_DE_OCULOS := 3.6
const PARADA := 4.0
const OUVE := 22.0

var rua := 0
## Segundos até a próxima passada.
var falta := 0.0
## Já parou o Bud nesta partida: só passa reto.
var satisfeita := false
var pode_parar := true
## O olho vermelho que ela consegue ver, de 0 a 1.
var desconfia := 0.0
var de_oculos := false
var _parada := 0.0
var _andou := 0.0
var _pisca := 0.0
var _sirene := 0.0
var _luzes: Array[MeshInstance3D] = []


func _init() -> void:
	raio = -1.0
	add_to_group(Cachorro.POLICIA)
	_sombra(1.0, 2.0)
	var cena: Node = load(Pecas.PECAS % "car_police").instantiate()
	var partes := []
	Pecas.coletar(cena, Transform3D.IDENTITY, partes)
	cena.free()
	var st := SurfaceTool.new()
	for parte: Array in partes:
		st.append_from(parte[0], 0, parte[1])
	var carro := _peca(st.commit(), Vector3(0, 0.061 * Pecas.ESCALA, 0))
	carro.scale = Vector3.ONE * Pecas.ESCALA
	carro.material_override = Pecas.tinta()
	for lado: float in [-1.0, 1.0]:
		var m := Malha.new()
		m.bola(Vector3.ZERO, Vector3(0.3, 0.2, 0.2), 8, 5, Bairro.VERMELHO if lado < 0.0 else Bairro.AZUL)
		_luzes.append(_peca(m.pronta(), Vector3(lado * 0.3, 1.72, 0)))
	hide()


func vir(qual: int, ja_parou: bool) -> void:
	rua = clampi(qual, 0, RUAS.size() - 1)
	satisfeita = ja_parou
	falta = randf_range(PRIMEIRA.x, PRIMEIRA.y)
	_parada = 0.0
	_sumir()


func _sumir() -> void:
	hide()
	raio = -1.0


func alcance() -> float:
	return ALCANCE_DE_OCULOS if de_oculos else ALCANCE + ALCANCE_DO_OLHO * desconfia


func nome_da_rua() -> String:
	return RUAS[rua].nome


## As esquinas são arredondadas.
func _tracar() -> Curve3D:
	var por: Array = RUAS[rua].por
	var c := Curve3D.new()
	c.bake_interval = 0.2
	c.add_point(por[0])
	for i in range(1, por.size() - 1):
		var de: Vector3 = por[i].direction_to(por[i - 1]) * 3.0
		var para: Vector3 = por[i].direction_to(por[i + 1]) * 3.0
		c.add_point(por[i] + de, Vector3.ZERO, -de * 0.55)
		c.add_point(por[i] + para, -para * 0.55, Vector3.ZERO)
	c.add_point(por[-1])
	return c


func _sair() -> void:
	show()
	raio = 1.45
	_andou = 0.0
	_ritmo = RAPIDEZ
	volta = _tracar()
	position = volta.sample_baked(0.0)
	var rumo := volta.sample_baked(1.0) - position
	rotation.y = atan2(rumo.x, rumo.z)


func avancar(dt: float, bud: Vector3) -> void:
	if not visible:
		falta -= dt
		if falta <= 0.0:
			_sair()
		return
	var ate := bud - position
	var na_frente := ate.dot(_frente())
	var de_lado := absf(ate.dot(Vector3(_frente().z, 0, -_frente().x)))
	var barrado := na_frente > 0.0 and na_frente < 4.2 and de_lado < 1.6
	if _parada > 0.0:
		_parada -= dt
		barrado = true
	elif not satisfeita and pode_parar and ate.length() < alcance():
		satisfeita = true
		_parada = PARADA
		jogo.sons.tocar("sirene")
		parou.emit()
	_ritmo = move_toward(_ritmo, 0.0 if barrado else RAPIDEZ, (22.0 if barrado else 5.0) * dt)
	_andou += _ritmo * dt
	var total := volta.get_baked_length()
	position = volta.sample_baked(_andou)
	var rumo := volta.sample_baked(minf(_andou + 0.5, total)) - position
	if rumo.length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(rumo.x, rumo.z), 1.0 - exp(-10.0 * dt))
	_pisca += dt * 5.0
	for i in 2:
		_luzes[i].scale = Vector3.ONE * (1.25 if int(_pisca) % 2 == i else 0.7)
	_sirene -= dt
	if _sirene <= 0.0 and ate.length() < OUVE and _parada <= 0.0:
		_sirene = 2.6
		jogo.sons.tocar("sirene", 1.0, -4.0 - 14.0 * ate.length() / OUVE)
	if _andou >= total:
		falta = randf_range(ENTRE.x, ENTRE.y)
		_sumir()
