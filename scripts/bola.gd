class_name Bola
extends Figurante

signal gol
## A bola do campinho: rola com o esbarrão de quem passa, bate no que é duro e
## volta para o meio quando para fora das linhas ou dentro do gol.

const MEIO := Vector3(-30, 0, 50)
const CAMPO := Vector2(4.2, 3.5)
const RAIO := 0.24
const RAPIDEZ_MAXIMA := 16.0
const QUIQUE := 0.65
const ESPERA_FORA := 2.0
## Até onde vai a rede, a partir do meio do campo, e metade da boca do gol.
const REDE := 4.82
const BOCA := 1.2
## Fora das linhas por mais que isso, volta mesmo que ainda role.
const PACIENCIA := 12.0

var meio := MEIO
var campo := CAMPO
var basquete := false
var _valeu := false
## Passou da linha pela boca do gol; por trás ou por cima da rede não vale.
var _entrou := false
var _gol_ha := 0.0
var _perdida_ha := 0.0
## A de basquete também pula.
var _alto := 0.0
var _sobe := 0.0
var rapidez := Vector2.ZERO
var _fora_ha := 0.0
var _calada := 0.0
var _antes := {}
var _gomos: MeshInstance3D


func _init(de_basquete := false) -> void:
	raio = RAIO
	basquete = de_basquete
	if basquete:
		meio = Cesta.BOLA
		campo = Vector2(4.4, 5.0)
	position = meio
	_sombra(RAIO, RAIO)
	if basquete:
		_gomos = _peca(desenhar_basquete(), Vector3(0, RAIO + 0.02, 0))
		return
	var m := Malha.new()
	m.bola(Vector3.ZERO, Vector3.ONE * RAIO, 10, 7, Bairro.BRANCO)
	for rumo: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3(1, 0.4, 0), Vector3(-1, 0.4, 0), Vector3(0, -0.4, 1), Vector3(0, -0.4, -1), Vector3(0.6, -0.5, 0.6), Vector3(-0.6, 0.5, -0.8)]:
		m.bola(rumo.normalized() * RAIO * 0.8, Vector3.ONE * RAIO * 0.3, 5, 4, Tela.ESCURO)
	_gomos = _peca(m.pronta(), Vector3(0, RAIO + 0.02, 0))


static func desenhar_basquete() -> ArrayMesh:
	var m := Malha.new()
	m.bola(Vector3.ZERO, Vector3.ONE * RAIO, 12, 8, Color("ff8a1f"))
	for eixo in 3:
		for i in 14:
			var a := TAU * i / 14.0
			var b := TAU * (i + 1) / 14.0
			var p := Vector3(cos(a), sin(a), 0)
			var q := Vector3(cos(b), sin(b), 0)
			if eixo > 0:
				p = Vector3(p.x, p.z, p.y) if eixo == 1 else Vector3(p.z, p.x, p.y)
				q = Vector3(q.x, q.z, q.y) if eixo == 1 else Vector3(q.z, q.x, q.y)
			m.vara(p * RAIO, q * RAIO, 0.018, 0.018, 3, Tela.ESCURO)
	return m.pronta()


func voltar() -> void:
	position = meio
	_valeu = false
	_entrou = false
	_gol_ha = 0.0
	_perdida_ha = 0.0
	_alto = 0.0
	_sobe = 0.0
	rapidez = Vector2.ZERO
	_fora_ha = 0.0
	_antes.clear()


func fora() -> bool:
	return absf(position.x - meio.x) > campo.x or absf(position.z - meio.z) > campo.y


## A rede amortece: a bola que entra fica lá dentro.
func no_gol() -> bool:
	var longe := absf(position.x - MEIO.x)
	return not basquete and longe > CAMPO.x - 0.1 and longe < REDE and absf(position.z - MEIO.z) < BOCA


## Quem encosta empurra; a velocidade de quem chega vira a força do chute.
func esbarrar(quem: Node3D, raio_dele: float, dt: float) -> void:
	var agora := quem.position * Vector3(1, 0, 1)
	var antes: Vector3 = _antes.get(quem, agora)
	_antes[quem] = agora
	# Rápido assim só quem mudou de lugar sem andar.
	if dt <= 0.0 or antes.distance_to(agora) / dt > 40.0:
		return
	# No dash, um quadro só pode passar direto pela bola.
	var perto := Geometry3D.get_closest_point_to_segment(position, antes, agora) if antes != agora else agora
	var entre := Vector2(position.x - perto.x, position.z - perto.z)
	var falta := raio_dele + RAIO - entre.length()
	if falta <= 0.0:
		return
	var dele := Vector2(agora.x - antes.x, agora.z - antes.z) / dt
	var rumo := entre.normalized() if entre.length() > 0.01 else dele.normalized() if dele != Vector2.ZERO else Vector2.RIGHT
	_mover(rumo * falta)
	var chegada := dele.dot(rumo)
	var ja := rapidez.dot(rumo)
	var nova := maxf(ja, chegada * 1.35 + 1.0) if chegada > 0.1 else absf(ja) * 0.4
	if nova - ja > 2.0 and _calada <= 0.0:
		_calada = 0.2
		if basquete:
			_sobe = minf(4.5, 1.2 + (nova - ja) * 0.45)
		var forca := clampf((nova - ja) / 14.0, 0.08, 1.0)
		jogo.sons.tocar("quique" if basquete else "chute", 1.08 - 0.16 * forca, linear_to_db(forca) * 0.9)
	rapidez = ((rapidez - rumo * ja) * 0.5 + rumo * nova).limit_length(RAPIDEZ_MAXIMA)


func avancar(dt: float, _bud: Vector3) -> void:
	_calada -= dt
	if basquete:
		_pular(dt)
	var passos := maxi(1, ceili(rapidez.length() * dt / 0.12))
	for i in passos:
		_mover(rapidez * dt / passos)
	if not _valeu and _entrou and absf(position.x - MEIO.x) > CAMPO.x + RAIO:
		_valeu = true
		gol.emit()
	rapidez = rapidez.move_toward(Vector2.ZERO, 2.0 * dt) * exp(-0.9 * dt)
	_fora_ha = _fora_ha + dt if fora() and rapidez.length() < 0.2 else 0.0
	# Marcou, volta: nem que quique para dentro do campo ou alguém a segure na rede.
	_gol_ha = _gol_ha + dt if _valeu else 0.0
	_perdida_ha = _perdida_ha + dt if fora() else 0.0
	if _fora_ha > ESPERA_FORA or _gol_ha > ESPERA_FORA or _perdida_ha > PACIENCIA:
		voltar()
		_gomos.scale = Vector3.ONE * 0.1
		create_tween().tween_property(_gomos, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _pular(dt: float) -> void:
	_sobe -= 14.0 * dt
	_alto += _sobe * dt
	if _alto <= 0.0:
		_alto = 0.0
		if _sobe < -1.2:
			jogo.sons.tocar("quique", 1.0, clampf(_sobe * -2.0 - 14.0, -14.0, 0.0))
			_sobe *= -0.68
		else:
			_sobe = 0.0
	_gomos.position.y = RAIO + 0.02 + _alto


func _mover(passo: Vector2) -> void:
	var antes := Vector2(position.x, position.z)
	var quer := antes + passo
	var livre := jogo.horda.afastar(quer, RAIO)
	var beira := Mapa.MEIA_ARENA + 0.3
	livre = livre.clamp(Vector2(-beira, -beira), Vector2(beira, Bairro.FIM + 0.3))
	if livre.distance_to(quer) > 0.0005:
		var parede := (livre - quer).normalized()
		if rapidez.dot(parede) < 0.0:
			rapidez = rapidez.bounce(parede) * (0.1 if no_gol() else QUIQUE)
	position = Vector3(livre.x, 0, livre.y)
	if not basquete:
		_olhar_a_linha(antes.x - MEIO.x)
	var andou := livre - antes
	if andou.length() > 0.0001:
		_gomos.global_rotate(Vector3(andou.y, 0, -andou.x).normalized(), andou.length() / RAIO)


## `antes`: onde a bola estava, do meio do campo, antes deste passo.
func _olhar_a_linha(antes: float) -> void:
	if not no_gol():
		_entrou = false
	elif absf(antes) <= CAMPO.x and absf(position.x - MEIO.x) > CAMPO.x:
		_entrou = true
