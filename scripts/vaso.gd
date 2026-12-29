class_name Vaso
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "vasos": 1, "intervalo": 0.55, "dano": 1.0, "texto": "" },
	{ "vasos": 1, "intervalo": 0.38, "dano": 1.0, "texto": "Atira mais rápido.\nTrocou a terra e o humor." },
	{ "vasos": 2, "intervalo": 0.38, "dano": 1.0, "texto": "Dois vasos ao mesmo tempo.\nJá dá para chamar de varanda." },
	{ "vasos": 2, "intervalo": 0.38, "dano": 2.0, "texto": "Dobro do dano.\nAlguém conversou com a planta." },
	{ "vasos": 3, "intervalo": 0.28, "dano": 2.0, "texto": "Três vasos e mais rápido.\nVirou selva de apartamento." },
]
const DURACAO := 10.0
const ESPERA_PLANTIO := 2.0
const ALCANCE := 8.0
const RAPIDEZ := 16.0
const SAIDA := 0.5
## Sem alvo, procura de novo depois deste tempo em vez de a cada quadro.
const ESPERA_PROCURA := 0.12
const ALCANCE_ADUBO := 3.2
const TAMANHO_ADUBADO := 1.4
const DISTANCIA_ENTRE_VASOS := 1.3


class Plantado:
	extends RefCounted
	var no := Node3D.new()
	var planta := MeshInstance3D.new()
	var resta := 0.0
	var espera := 0.0
	var tamanho := 1.0
	var rumo := 0.0


var _vasos: Array[Plantado] = []
var _espera := 0.0


func nome() -> String:
	return "Vaso"


func icone() -> Texture2D:
	return preload("res://icones/vaso.svg")


func apresentacao() -> String:
	return "Planta no chão que atira sozinha."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func malha_item() -> Mesh:
	var m := Malha.new()
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0, -0.45, 0))
	_desenhar_pote(m)
	_desenhar_planta(m, 0.4)
	return m.pronta()


func equipar() -> void:
	var material := Malha.material()
	var pote := Malha.new()
	_desenhar_pote(pote)
	var malha_pote := pote.pronta()
	var planta := Malha.new()
	_desenhar_planta(planta, 0.0)
	var malha_planta := planta.pronta()
	for i: int in NIVEIS[-1].vasos:
		var v := Plantado.new()
		var figura := MeshInstance3D.new()
		figura.mesh = malha_pote
		figura.material_override = material
		v.planta.mesh = malha_planta
		v.planta.material_override = material
		v.planta.position.y = 0.4
		v.no.add_child(figura)
		v.no.add_child(v.planta)
		v.no.visible = false
		add_child(v.no)
		_vasos.append(v)


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	var livre: Plantado = null
	var plantados := 0
	for v in _vasos:
		if v.resta > 0.0:
			_cuidar(v, dados, dt)
		if v.resta > 0.0:
			plantados += 1
		else:
			livre = v
	_espera = maxf(0.0, _espera - dt)
	if _espera <= 0.0 and livre and plantados < dados.vasos:
		_plantar(livre)


func _plantar(v: Plantado) -> void:
	_espera = ESPERA_PLANTIO
	var onde: Vector2 = jogo.horda.afastar(_lugar_livre(), Jogador.RAIO)
	v.no.position = Vector3(onde.x, 0, onde.y)
	v.no.scale = Vector3.ONE * 0.01
	v.no.visible = true
	v.resta = DURACAO
	v.espera = 0.3
	v.tamanho = 1.0
	v.rumo = jogo.jogador.rotation.y
	v.planta.rotation.y = v.rumo


## Parado no mesmo lugar, o personagem empilharia um vaso dentro do outro.
func _lugar_livre() -> Vector2:
	var centro := jogo.jogador.plano()
	if _cabe(centro):
		return centro
	for i in 6:
		var lugar := centro + Vector2.from_angle(TAU * i / 6.0) * DISTANCIA_ENTRE_VASOS * 1.05
		lugar = lugar.clampf(-Mapa.MEIA_ARENA, Mapa.MEIA_ARENA)
		if _cabe(lugar):
			return lugar
	return centro


func _cabe(lugar: Vector2) -> bool:
	for v in _vasos:
		if v.resta > 0.0 and lugar.distance_to(_plano(v)) < DISTANCIA_ENTRE_VASOS:
			return false
	return true


func _cuidar(v: Plantado, dados: Dictionary, dt: float) -> void:
	v.resta -= dt
	if v.resta <= 0.0:
		v.no.visible = false
		return
	var adubado := _adubado(v)
	v.no.scale = Vector3.ONE * clampf(minf((DURACAO - v.resta) / 0.25, v.resta / 0.3), 0.01, 1.0)
	v.tamanho = lerpf(v.tamanho, TAMANHO_ADUBADO if adubado else 1.0, 1.0 - exp(-6.0 * dt))
	v.planta.rotation.y = lerp_angle(v.planta.rotation.y, v.rumo, 1.0 - exp(-20.0 * dt))
	v.espera -= dt * (2.0 if adubado else 1.0)
	# Encolhe na hora do tiro e volta: um coice barato, sem animação à parte.
	var coice := clampf(v.espera / dados.intervalo, 0.0, 1.0) * 0.14
	v.planta.scale = Vector3(1.0 + coice, 1.0 - coice, 1.0 + coice) * v.tamanho
	if v.espera > 0.0:
		return
	var origem := _plano(v)
	var alvo: Variant = jogo.horda.mais_proximo(origem, ALCANCE)
	if alvo == null:
		v.espera = ESPERA_PROCURA
		return
	var direcao := origem.direction_to(alvo)
	if direcao == Vector2.ZERO:
		direcao = Vector2.DOWN
	v.rumo = atan2(direcao.x, direcao.y)
	# Soma em vez de atribuir para a cadência não depender do FPS.
	v.espera = maxf(v.espera + dados.intervalo, 0.0)
	jogo.horda.atirar(origem + direcao * SAIDA, direcao, RAPIDEZ, dados.dano, ALCANCE * 1.1 / RAPIDEZ, Principal.SEMENTE)


func _adubado(v: Plantado) -> bool:
	var folha := jogo.arma(Folha)
	return folha != null and _plano(v).distance_to(Vector2(folha.position.x, folha.position.z)) <= ALCANCE_ADUBO


static func _plano(v: Plantado) -> Vector2:
	return Vector2(v.no.position.x, v.no.position.z)


static func _desenhar_pote(m: Malha) -> void:
	var barro := Color("d9713f")
	var de_pe := m.transformacao
	# prisma() estica em Z; deitado, o contorno vira a boca redonda do pote.
	m.transformacao = de_pe * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
	m.prisma(_roda(0.32), 0.0, 0.32, barro, barro)
	m.prisma(_roda(0.42), 0.32, 0.44, Color("5a3a28"), Color("ee8a55"))
	m.transformacao = de_pe


static func _roda(raio: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in 8:
		pontos.append(Vector2.from_angle(TAU * i / 8.0) * raio)
	return pontos


static func _desenhar_planta(m: Malha, y: float) -> void:
	var claro := Color("7ed957")
	var escuro := Color("3f9e46")
	m.caixa(Vector3(0, y + 0.16, 0), Vector3(0.09, 0.34, 0.09), escuro)
	for i in 4:
		var fora := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 0.5) / 4.0)
		var lado := fora.cross(Vector3.UP) * 0.12
		var pe := Vector3(0, y + 0.04, 0)
		var meio := pe + fora * 0.21 + Vector3.UP * 0.12
		var ponta := pe + fora * 0.42 + Vector3.UP * 0.03
		m.triangulo(pe, meio + lado, ponta, Vector3.UP, claro)
		m.triangulo(pe, meio - lado, ponta, Vector3.UP, escuro)
	m.caixa(Vector3(0, y + 0.46, 0), Vector3(0.36, 0.32, 0.34), claro)
	m.caixa(Vector3(0, y + 0.4, 0.24), Vector3(0.2, 0.17, 0.16), escuro)
	m.caixa(Vector3(0, y + 0.4, 0.325), Vector3(0.12, 0.1, 0.01), Color("21321f"))
	m.caixa(Vector3(0, y + 0.54, 0.18), Vector3(0.4, 0.1, 0.05), Color("2a2140"))
	for s: float in [-1.0, 1.0]:
		m.triangulo(Vector3(s * 0.04, y + 0.6, 0), Vector3(s * 0.2, y + 0.82, 0), Vector3(s * 0.2, y + 0.62, 0.1), Vector3(0, 1, 1), claro)
		m.triangulo(Vector3(s * 0.04, y + 0.6, 0), Vector3(s * 0.2, y + 0.82, 0), Vector3(s * 0.2, y + 0.62, -0.1), Vector3(0, 1, -1), escuro)
