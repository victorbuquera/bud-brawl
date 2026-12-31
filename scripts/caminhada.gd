class_name Caminhada
extends RefCounted
## Quem muda de lugar quando a hora vira vai andando: acha o caminho que desvia
## das coisas, dando preferência às ruas, e leva a pessoa até lá.

const PASSO := 3.0
const CELULA := 0.5
## Metade do lado da grade: o mapa inteiro.
const CANTO := 56.0
const FOLGA := 0.3
## As ruas passam de 20 em 20; andar fora delas custa mais.
const ENTRE_RUAS := 20.0
const MEIA_RUA := 3.0
const CUSTO_FORA_DA_RUA := 1.6
## Onde desaparece e aparece quem vai embora: a ponta da rua mais perto.
const PONTA := 53.0

var passeio: Passeio
var _grade := AStarGrid2D.new()
## Vizinho -> { pontos, proximo, some, obstaculo }
var _indo := {}


func _init(do_passeio: Passeio) -> void:
	passeio = do_passeio


func andando(quem: Vizinho) -> bool:
	return _indo.has(quem)


func limpar() -> void:
	for quem: Vizinho in _indo:
		quem.andar(false)
	_indo.clear()


## Leva de `de` até `para`. `Moradores.FORA` é quem está indo embora ou chegando.
func mandar(quem: Vizinho, de: Vector3, para: Vector3, obstaculo: int) -> void:
	if de == para:
		return
	var some := para == Moradores.FORA
	if de == Moradores.FORA:
		de = _ponta(para)
	if some:
		para = _ponta(de)
	var pontos := caminho(de, para)
	quem.position = de
	quem.visible = true
	passeio._obstaculos[obstaculo] = Rect2()
	_indo[quem] = { "pontos": pontos, "proximo": 1, "some": some, "obstaculo": obstaculo }
	quem.andar(true)


## Quem está em `parado` é com quem o Bud está falando: espera a conversa acabar.
func avancar(dt: float, parado: Vizinho) -> void:
	var chegou := false
	for quem: Vizinho in _indo.keys():
		var ida: Dictionary = _indo[quem]
		quem.andar(quem != parado)
		if quem == parado:
			continue
		var pontos: PackedVector3Array = ida.pontos
		var resta := PASSO * dt
		while resta > 0.0 and ida.proximo < pontos.size():
			var alvo := pontos[ida.proximo]
			var ate := alvo - quem.position
			if ate.length() <= resta:
				resta -= ate.length()
				quem.position = alvo
				ida.proximo += 1
			else:
				quem.position += ate.normalized() * resta
				quem.rotation.y = lerp_angle(quem.rotation.y, atan2(ate.x, ate.z), 1.0 - exp(-10.0 * dt))
				resta = 0.0
		if ida.proximo >= pontos.size():
			_indo.erase(quem)
			quem.andar(false)
			if ida.some:
				quem.hide()
				quem.position = Moradores.FORA
			else:
				var onde := quem.position
				passeio._obstaculos[ida.obstaculo] = Rect2(onde.x - 0.35, onde.z - 0.35, 0.7, 0.7)
				chegou = true
	if chegou:
		passeio.jogo.horda.definir_obstaculos(passeio._paredes())


func caminho(de: Vector3, para: Vector3) -> PackedVector3Array:
	_montar()
	var achado := _grade.get_id_path(_livre(de), _livre(para), true)
	var pontos := PackedVector3Array([de])
	# Só ficam os pontos em que o caminho muda de direção.
	for i in range(1, achado.size() - 1):
		if achado[i] - achado[i - 1] != achado[i + 1] - achado[i]:
			pontos.append(_no_mapa(achado[i]))
	if not achado.is_empty():
		pontos.append(_no_mapa(achado[-1]))
	pontos.append(para)
	return pontos


func _ponta(perto_de: Vector3) -> Vector3:
	var rua_x := clampf(snappedf(perto_de.x, ENTRE_RUAS), -40.0, 40.0)
	var rua_z := clampf(snappedf(perto_de.z, ENTRE_RUAS), -20.0, 40.0)
	var pontas: Array[Vector3] = [Vector3(-PONTA, 0, rua_z), Vector3(PONTA, 0, rua_z), Vector3(rua_x, 0, -34.0), Vector3(rua_x, 0, PONTA)]
	var melhor := pontas[0]
	for p in pontas:
		if p.distance_to(perto_de) < melhor.distance_to(perto_de):
			melhor = p
	return melhor


## A grade é montada uma vez, no primeiro caminho: o cenário não muda.
func _montar() -> void:
	if not _grade.region.has_area():
		var n := int(CANTO / CELULA)
		_grade.region = Rect2i(-n, -n, n * 2 + 1, n * 2 + 1)
		_grade.cell_size = Vector2(CELULA, CELULA)
		_grade.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_grade.update()
		for x in range(-n, n + 1):
			for z in range(-n, n + 1):
				var fora := func(v: float) -> bool: return absf(v - snappedf(v, ENTRE_RUAS)) > MEIA_RUA
				if fora.call(x * CELULA) and fora.call(z * CELULA):
					_grade.set_point_weight_scale(Vector2i(x, z), CUSTO_FORA_DA_RUA)
		var paredes := passeio.bairro.obstaculos.duplicate()
		# O lago e a pista de skate, que o Bud atravessa e os outros contornam.
		paredes.append(Rect2(Passeio.LAGO.x, Passeio.LAGO.z, 0, 0).grow(2.8))
		paredes.append(Rect2(Pista.MEIO + Pista.AREA.position, Pista.AREA.size))
		for r: Rect2 in paredes:
			var cheio := r.grow(FOLGA)
			for x in range(ceili(cheio.position.x / CELULA), floori(cheio.end.x / CELULA) + 1):
				for z in range(ceili(cheio.position.y / CELULA), floori(cheio.end.y / CELULA) + 1):
					if _grade.is_in_bounds(x, z):
						_grade.set_point_solid(Vector2i(x, z))


## O quadradinho livre mais perto do ponto.
func _livre(p: Vector3) -> Vector2i:
	var meio := Vector2i(roundi(p.x / CELULA), roundi(p.z / CELULA))
	for raio in 12:
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				var id := meio + Vector2i(dx, dz)
				if _grade.is_in_boundsv(id) and not _grade.is_point_solid(id):
					return id
	return meio


func _no_mapa(id: Vector2i) -> Vector3:
	return Vector3(id.x * CELULA, 0, id.y * CELULA)
