class_name Jogador
extends Node3D

const VELOCIDADE := 4.6
const RAIO := 0.42
const PASSO_CHINELO := 0.08
const CHINELO_MAXIMO := 5
const DURACAO_ESQUIVA := 0.18
const RAPIDEZ_ESQUIVA := 21.0
const RECARGA_ESQUIVA := 3.0
## Parado, a esquiva é um pulo no mesmo lugar: quanto dura e quanto sobe.
const DURACAO_PULO_PARADO := 0.3
const ALTURA_PULO_PARADO := 1.2
const PASSO_TENIS := 0.03
## Com o tênis no máximo: tantos segundos andando sem parar e ele embala.
const DEMORA_A_EMBALAR := 3.0
const PASSO_EMBALADO := 0.1
## Em cima do skate o corpo vai de lado, como todo skatista.
const DE_LADO := 1.1

var direcao := Vector2.ZERO
## Alguém o leva pela mão, como o Parquinho até a escada: as pernas correm
## nesta velocidade, sem o controle.
var levado := 0.0
var limite := 35.0
## No passeio o mapa vai mais longe para o sul.
var limite_sul := 35.0
var chinelo := 0
var pressa := 1.0
## A sede pesa nas pernas, mas não nas armas.
var folego := 1.0
## Níveis comprados na loja.
var tenis := 0
var tenis_embala := false
var _sem_parar := 0.0
## O que os peixes do aquário somam na velocidade.
var nado := 0.0
var recarga_total := RECARGA_ESQUIVA
## Parte do tamanho da arrancada: menor enquanto a melhoria é fraca.
var arrancada := 1.0
## Segundos que faltam da esquiva em curso e para poder dar outra.
var esquivando := 0.0
## Esta esquiva passa por cima do que está no caminho.
var pulando := false
var _altura := 0.0
var _deitado := 0.0
var _cruza := 0.0
var _duracao := DURACAO_ESQUIVA
var _rapidez := RAPIDEZ_ESQUIVA
## Segundos até ter todas as esquivas de volta; cada uma custa `recarga_total`.
var recarga := 0.0
## Quantas esquivas cabem guardadas; zero, sem esquiva.
var cabem := 1
var skate := Skate.new()
## Velocidade em cima do skate, que não some de uma hora para outra.
var embalo := Vector2.ZERO
## Na cidade, a física das rampas; `na_pista` diz se é ela que manda agora.
var pista: Pista
var na_pista := false
## O que falta descer de um voo cortado, e o baque do pouso.
var _resto := 0.0
var _baque := 0.0
## Na cidade o chão é pintado: o Bud pisa em cima da tinta.
var chao := 0.0
var _sombra := MeshInstance3D.new()
var _rumo_esquiva := Vector2.ZERO
var _material := Malha.material()
var _no_chao := Luz.sombra_propria()
var _corpo := Boneco.new()
var _mira := Vector2.ZERO
var _mirando := 0.0
var _pisca := 0.0


func _ready() -> void:
	_material.set_shader_parameter("cor_pisca", Color("ff4d4d"))
	var s := Malha.new()
	s.disco(0.5, 0.03, 10, Color(0.2, 0.15, 0.32))
	_sombra.mesh = s.pronta()
	_sombra.material_override = Malha.material()
	add_child(_sombra)
	# A mancha marca o chão; quem aparece é a sombra projetada.
	_sombra.hide()
	add_child(_corpo)
	add_child(skate)
	_corpo.montar(_material)
	Luz.projetar(_corpo, _no_chao)
	Luz.projetar(skate, _no_chao)


func avancar(dt: float) -> void:
	_sem_parar = _sem_parar + dt if direcao.length_squared() > 0.01 else 0.0
	var velocidade := VELOCIDADE * (1.0 + PASSO_CHINELO * chinelo + PASSO_TENIS * tenis + nado + (PASSO_EMBALADO if embalado() else 0.0)) * pressa * folego
	# No ar não se anda: o pulo já sabe onde vai cair.
	var passo := Vector2.ZERO if pulando else direcao * velocidade * dt
	na_pista = pista != null and pista.cuida()
	var vinha := rotation.y
	if na_pista:
		passo = Vector2.ZERO
		pista.avancar(dt, direcao)
	elif skate.visible and not pulando:
		embalo = embalo.move_toward(direcao * skate.rapidez(), (skate.arranque() if direcao != Vector2.ZERO else Skate.ROLAR) * dt)
		passo = embalo * dt
	_baque = pista.baque if na_pista else maxf(0.0, _baque - dt * 4.0)
	_resto = move_toward(_resto, 0.0, dt * 8.0)
	if pista != null and not na_pista:
		pista.parar()
	position.x = clampf(position.x + passo.x, -limite, limite)
	position.z = clampf(position.z + passo.y, -limite, limite_sul)
	recarga = maxf(0.0, recarga - dt * pressa)
	if esquivando > 0.0:
		var agora := minf(dt, esquivando)
		esquivando -= agora
		position.x = clampf(position.x + _rumo_esquiva.x * _rapidez * agora, -limite, limite)
		position.z = clampf(position.z + _rumo_esquiva.y * _rapidez * agora, -limite, limite_sul)
	var estica := esquivando / _duracao
	pulando = pulando and esquivando > 0.0
	if skate.visible:
		_aprumar()
	_corpo.position = Vector3.ZERO
	_corpo.position.y = _altura * sqrt(maxf(sin(estica * PI), 0.0)) if pulando else 0.0
	skate.position.y = _corpo.position.y
	_corpo.position.y += Skate.ALTO if skate.visible else chao
	_corpo.rotation.y = DE_LADO if skate.visible else 0.0
	_sombra.position.y = chao * 0.2
	_no_chao.set_shader_parameter("piso", _sombra.position.y)
	if skate.visible:
		_posar_no_skate(dt)
	# No pulo parado não há arrancada para esticar o corpo.
	var risco := estica if _rumo_esquiva != Vector2.ZERO else 0.0
	scale = Vector3(1.0 - 0.2 * risco, 1.0 - 0.2 * risco, 1.0 + 0.4 * risco)
	_mirando = maxf(0.0, _mirando - dt)
	var frente := _mira if _mirando > 0.0 else Vector2.ZERO if na_pista and pista.voltando else embalo if skate.visible and embalo.length() > 0.4 else direcao
	if frente.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(frente.x, frente.y), 1.0 - exp(-(30.0 if _mirando > 0.0 else 14.0) * dt))
	var ritmo := direcao.length() * velocidade if not skate.visible else 0.0
	if levado > 0.0:
		ritmo = levado
	# Mirando para trás, as pernas correm de ré em vez de deslizar.
	if direcao.dot(Vector2(sin(rotation.y), cos(rotation.y))) < -0.1:
		ritmo = -ritmo
	_corpo.avancar(dt, ritmo, _mirando > 0.0)
	# Deita na curva, tanto mais quanto mais rápido vai.
	var curva := wrapf(rotation.y - vinha, -PI, PI) / maxf(dt, 0.001)
	var solto := skate.visible and not (na_pista and (pista.no_ar or pista.no_trilho))
	_deitado = lerpf(_deitado, clampf(curva * embalo.length() * 0.012, -0.38, 0.38) if solto else 0.0, 1.0 - exp(-9.0 * dt))
	_pisca = maxf(0.0, _pisca - dt * 3.0)
	_material.set_shader_parameter("pisca", _pisca * 0.7)


func embalado() -> bool:
	return tenis_embala and _sem_parar >= DEMORA_A_EMBALAR


## Esquivas que dá para usar já.
func prontas() -> int:
	return maxi(0, cabem - ceili(recarga / recarga_total))


## De 0 a 1, o quanto da próxima esquiva já voltou.
func parte_da_recarga() -> float:
	return 1.0 if recarga <= 0.0 else ceilf(recarga / recarga_total) - recarga / recarga_total


## Arrancada para onde está andando; parado, um pulo no lugar.
func esquivar() -> bool:
	if cabem == 0:
		return false
	if recarga > 0.0 and (esquivando > 0.0 or prontas() == 0):
		return false
	recarga += recarga_total * (skate.recarga() if skate.visible else 1.0)
	_mirando = 0.0
	var rolando := skate.visible and embalo.length() > 0.5
	if direcao.length_squared() <= 0.01 and not rolando and not na_pista:
		_rumo_esquiva = Vector2.ZERO
		embalo = Vector2.ZERO
		pulando = true
		_altura = ALTURA_PULO_PARADO
		_duracao = DURACAO_PULO_PARADO
		_rapidez = 0.0
		esquivando = _duracao
		return true
	_duracao = DURACAO_ESQUIVA
	_rapidez = RAPIDEZ_ESQUIVA * arrancada
	esquivando = _duracao
	_rumo_esquiva = direcao.normalized() if direcao.length_squared() > 0.01 else Vector2(sin(rotation.y), cos(rotation.y))
	if skate.visible:
		embalo = _rumo_esquiva * maxf(embalo.length(), skate.rapidez() * 0.8)
	rotation.y = atan2(_rumo_esquiva.x, _rumo_esquiva.y)
	return true


## Põe corpo, prancha e sombra na altura e na inclinação do chão, e diz ao
## boneco o que ele está fazendo em cima da prancha.
func _posar_no_skate(dt: float) -> void:
	var tomba := Basis.IDENTITY
	var alto := _corpo.position.y - Skate.ALTO + _resto
	var gira := Basis.IDENTITY
	# O corpo ajuda cada manobra de um jeito: vira, tomba e chuta com o pé da frente.
	var ginga := Basis.IDENTITY
	var chute := 0.0
	var p := pista if na_pista else null
	if p != null:
		tomba = Basis(Quaternion(Vector3.UP, p.normal.rotated(Vector3.UP, -rotation.y)))
		alto = p.y
		_sombra.position.y = Pista.chao_em(plano())
		_no_chao.set_shader_parameter("piso", _sombra.position.y)
		if p.no_ar and p.virada < 1.0:
			var parte := smoothstep(0.1, 0.9, p.virada)
			var meio := sin(p.virada * PI)
			match p.manobra:
				Pista.Manobra.OLLIE:
					gira = Basis(Vector3.RIGHT, -1.2 * meio * (1.0 - p.virada))
				Pista.Manobra.FLIP:
					gira = Basis(Vector3.BACK, TAU * parte)
					ginga = Basis(Vector3.BACK, -0.3 * meio) * Basis(Vector3.UP, 0.35 * meio)
					chute = -meio
				Pista.Manobra.HEEL:
					gira = Basis(Vector3.BACK, -TAU * parte)
					ginga = Basis(Vector3.BACK, 0.3 * meio) * Basis(Vector3.UP, -0.5 * meio)
					chute = meio
				Pista.Manobra.SHOVE:
					gira = Basis(Vector3.UP, TAU * parte)
					ginga = Basis(Vector3.UP, -0.45 * meio)
	_cruza = lerpf(_cruza, PI * 0.5 if p != null and p.no_trilho and p.atravessado else 0.0, 1.0 - exp(-16.0 * dt))
	tomba = tomba * Basis(Vector3.BACK, -_deitado) * Basis(Vector3.UP, _cruza)
	# A prancha roda em torno do próprio meio, não das rodas.
	var eixo := Vector3(0, 0.2, 0)
	skate.transform = Transform3D(tomba * gira, Vector3(0, alto, 0) + tomba * (eixo - gira * eixo))
	_corpo.transform = Transform3D(tomba * ginga * Basis(Vector3.UP, DE_LADO), Vector3(0, alto, 0) + tomba.y * Skate.ALTO)
	var no_ar := pulando or (p != null and p.no_ar)
	_corpo.pose.no_ar = no_ar
	_corpo.pose.agarra = p != null and p.no_ar and (p.voltando or p._no_ar_ha > 0.22) and p.virada >= 1.0
	_corpo.pose.trilho = p != null and p.no_trilho
	_corpo.pose.rapidez = clampf(embalo.length() / 9.0, 0.0, 1.0)
	_corpo.pose.rema = direcao != Vector2.ZERO and not no_ar and (p == null or (not p.no_trilho and p.normal.y > 0.99)) and embalo.dot(direcao) > 0.5
	_corpo.pose.ladeira = p.normal.y < 0.97 if p != null else false
	_corpo.pose.solta = p.virada if p != null and p.manobra != Pista.Manobra.OLLIE else 1.0
	_corpo.pose.chute = chute
	_corpo.pose.baque = _baque


func _aprumar() -> void:
	skate.transform = Transform3D.IDENTITY
	_corpo.transform = Transform3D.IDENTITY


func montar_no_skate(subir: bool) -> void:
	_aprumar()
	if pista != null:
		pista.parar()
	na_pista = false
	_deitado = 0.0
	_cruza = 0.0
	_resto = 0.0
	_baque = 0.0
	_corpo.no_skate = subir
	skate.visible = subir
	embalo = Vector2.ZERO
	_corpo.position.y = Skate.ALTO if subir else 0.0
	_corpo.rotation.y = DE_LADO if subir else 0.0


## O voo do gesto acabou antes do chão: o corpo termina de descer sem pulo na imagem.
func aterrar(de: float) -> void:
	_resto = de


## Bateu ou raspou: o embalo fica só com o que andou de verdade.
func raspar(andou: Vector2) -> void:
	if skate.visible and andou.length() < embalo.length() * 0.95:
		embalo = andou


## A esquiva que acabou de começar vira um pulo deste tamanho.
func pular(distancia: float, altura: float) -> void:
	pulando = true
	_altura = altura
	_duracao = maxf(distancia / RAPIDEZ_ESQUIVA, 0.08 + 0.09 * altura)
	_rapidez = distancia / _duracao
	esquivando = _duracao


## Arrancada de um golpe: anda sozinho e sem gastar a esquiva. Com `altura`,
## é um salto, que passa por cima do que houver no caminho.
func arrancar(rumo: Vector2, distancia: float, altura := 0.0) -> void:
	pulando = altura > 0.0
	_altura = altura
	_duracao = maxf(distancia / RAPIDEZ_ESQUIVA, 0.08 + 0.09 * altura)
	_rapidez = distancia / _duracao
	esquivando = _duracao
	_rumo_esquiva = rumo
	_mirando = 0.0
	rotation.y = atan2(rumo.x, rumo.y)


func golpear(tipo: int, dura: float) -> void:
	_corpo.golpear(tipo, dura)


## O pé e a ponta da lâmina na mão, no mundo; vazio com ela nas costas.
func fio() -> Array[Vector3]:
	return _corpo.fio()


func crescer_espada(tamanho: float) -> void:
	_corpo.crescer_espada(tamanho)


func sacar_fininho(sim: bool) -> void:
	_corpo.sacar_fininho(sim)


func plano() -> Vector2:
	return Vector2(position.x, position.z)


func mirar(para: Vector2) -> void:
	_mira = para
	_mirando = 0.35


## Verdadeiro uma vez a cada pé que encosta no chão, no quadro em que encosta.
func pisou() -> bool:
	return _corpo.pisou


func guardar(sim: bool, ja := false) -> void:
	_corpo.guardar(sim, ja)


## Sentado num banco, com um baseado na mão.
func sentar(sim: bool, ja := false, de_rua := false) -> void:
	_corpo.sentar(sim, ja, de_rua)


## De 0, a mão no joelho, a 1, o baseado na boca. `resto` é o que mudar em
## `Boneco.fumada`: isqueiro, chama, brasa e o quanto queimou.
func tragar(quanto: float, resto := { "isqueiro": 0.0, "chama": 0.0, "sopra": 0.0, "bolando": 0.0 }) -> void:
	_corpo.tragada = quanto
	_corpo.fumada.merge(resto, true)


## O quanto o olho está vermelho e os óculos no rosto (-1 é nenhum).
func mostrar_rosto(vermelho: float, oculos: int) -> void:
	_corpo.por_oculos(oculos)
	_corpo.avermelhar(vermelho)


func boca() -> Vector3:
	return _corpo.boca()


func vestir(pessoa: Dictionary) -> void:
	_corpo.vestir(pessoa)


func guardando() -> bool:
	return _corpo.guardando()


func guardou() -> bool:
	return _corpo.guardado


func atirou(intervalo: float) -> void:
	_corpo.atirou(intervalo)


func comemorar() -> void:
	_corpo.comemorar()


func pulo() -> float:
	return _corpo.pulo()


func cair() -> void:
	_corpo.cair()


## Só a queda continua depois do fim da partida.
func avancar_queda(dt: float) -> void:
	_pisca = maxf(0.0, _pisca - dt * 3.0)
	_material.set_shader_parameter("pisca", _pisca * 0.7)
	_corpo.avancar(dt, 0.0, false)


func levantar() -> void:
	pulando = false
	_corpo.position.y = 0.0
	esquivando = 0.0
	recarga = 0.0
	scale = Vector3.ONE
	_mirando = 0.0
	_corpo.levantar()


func mordido() -> void:
	_sem_parar = 0.0
	if _pisca <= 0.0:
		_pisca = 1.0

