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
## Altura da boca da planta, de onde saem as sementes.
const BOCA := 1.0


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
	jogo.sons.tocar("plantar")
	var onde: Vector2 = jogo.horda.afastar(_lugar_livre(), Jogador.RAIO)
	v.no.position = Vector3(onde.x, 0, onde.y)
	v.no.scale = Vector3.ONE * 0.01
	v.no.visible = true
	v.resta = DURACAO
	v.espera = 0.3
	v.tamanho = 1.0
	v.rumo = jogo.jogador.rotation.y
	v.planta.rotation.y = v.rumo
	jogo.fagulhas.estourar(Vector3(onde.x, 0.3, onde.y), 10, Fagulhas.POEIRA, 2.4, 0.15, 0.5)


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
	var idade := DURACAO - v.resta
	# Brota com um pulo elástico e murcha no fim.
	var brota := 1.0 - exp(-9.0 * idade) * cos(idade * 16.0)
	v.no.scale = Vector3.ONE * clampf(minf(brota, v.resta / 0.3), 0.01, 1.3)
	v.planta.rotation.z = sin(idade * 3.2) * 0.09
	v.planta.rotation.x = sin(idade * 2.3 + 1.0) * 0.06
	v.tamanho = lerpf(v.tamanho, TAMANHO_ADUBADO if adubado else 1.0, 1.0 - exp(-6.0 * dt))
	v.planta.rotation.y = lerp_angle(v.planta.rotation.y, v.rumo, 1.0 - exp(-20.0 * dt))
	v.espera -= dt * (2.0 if adubado else 1.0)
	# Encolhe na hora do tiro e volta: um coice barato, sem animação à parte.
	var coice := clampf(v.espera / dados.intervalo, 0.0, 1.0) * 0.2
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
	jogo.sons.tocar("cuspe")
	jogo.fagulhas.jorrar(Vector3(origem.x + direcao.x * SAIDA, BOCA, origem.y + direcao.y * SAIDA), direcao, 0.6, 2, Fagulhas.VERDES, 2.5, 0.09, 0.3, 5.0, 0.6)
	jogo.horda.atirar(origem + direcao * SAIDA, direcao, RAPIDEZ, dados.dano, ALCANCE * 1.1 / RAPIDEZ, Principal.SEMENTE)


func _adubado(v: Plantado) -> bool:
	var folha := jogo.arma(Folha)
	return folha != null and folha.distancia_ate(_plano(v)) <= ALCANCE_ADUBO


static func _plano(v: Plantado) -> Vector2:
	return Vector2(v.no.position.x, v.no.position.z)


static func _desenhar_pote(m: Malha) -> void:
	var barro := Color("e07a45")
	m.altura_sombra = 0.4
	m.vara(Vector3(0, 0.0, 0), Vector3(0, 0.06, 0), 0.4, 0.44, 10, Color("c25f33"))
	m.vara(Vector3(0, 0.05, 0), Vector3(0, 0.36, 0), 0.25, 0.36, 10, barro)
	m.vara(Vector3(0, 0.34, 0), Vector3(0, 0.46, 0), 0.41, 0.43, 10, Color("f59a66"))
	m.altura_sombra = 0.0
	var de_pe := m.transformacao
	m.transformacao = de_pe * Transform3D(Basis.IDENTITY, Vector3(0, 0.465, 0))
	m.disco(0.35, 0.0, 10, Color("5a3a28"))
	# Faixa de triângulos claros, como pote de feira.
	for i in 10:
		m.transformacao = de_pe * Transform3D(Basis(Vector3.UP, TAU * (i + 0.5) / 10.0), Vector3.ZERO)
		m.triangulo(Vector3(-0.08, 0.28, 0.33), Vector3(0.08, 0.28, 0.33), Vector3(0, 0.14, 0.292), Vector3.BACK, Color("ffe9c9"))
	m.transformacao = de_pe


## Florzinha bochechuda de olhos grandes que cospe sementes, com pétalas em
## volta do rosto, um topete e uma saia de folhas largas em volta do caule.
static func _desenhar_planta(m: Malha, y: float) -> void:
	var rosa := Color("f07ab8")
	var medio := Color("57c04a")
	var escuro := Color("2f9147")
	var de_pe := m.transformacao * Transform3D(Basis.IDENTITY, Vector3(0, y, 0))
	m.transformacao = de_pe
	m.vara(Vector3(0, 0.0, 0), Vector3(0, 0.2, -0.05), 0.08, 0.065, 6, escuro)
	m.vara(Vector3(0, 0.2, -0.05), Vector3(0, 0.44, 0), 0.065, 0.075, 6, medio)
	for i in 6:
		m.transformacao = de_pe * Transform3D(Basis(Vector3.UP, TAU * (i + 0.5) / 6.0), Vector3(0, 0.07, 0))
		var grande := 1.0 if i % 2 else 0.8
		_folhinha(m, [Vector3(0, 0, 0.04), Vector3(0, 0.15, 0.22) * grande, Vector3(0, 0.12, 0.42) * grande, Vector3(0, -0.02, 0.6) * grande], 0.13 * grande, medio, escuro)
	var cabeca := de_pe * Transform3D(Basis(Vector3.RIGHT, -0.28), Vector3(0, 0.62, 0))
	m.transformacao = cabeca
	m.bola(Vector3.ZERO, Vector3(0.3, 0.27, 0.28), 9, 6, rosa)
	m.ficha(Vector3(0, -0.09, 0.29), Vector2(0.13, 0.1), 9, Color("fff0c9"))
	m.ficha(Vector3(0, -0.09, 0.3), Vector2(0.095, 0.07), 8, Color("6b1f45"))
	for i in 7:
		m.transformacao = cabeca * Transform3D(Basis(Vector3.BACK, TAU * i / 7.0), Vector3(0, 0, -0.04))
		_folhinha(m, [Vector3(0, 0.18, 0), Vector3(0, 0.3, 0.04), Vector3(0, 0.4, 0.02), Vector3(0, 0.47, -0.06)], 0.13, Color("ffb3da"), Color("d9559c"))
	for s: float in [-1.0, 1.0]:
		m.transformacao = cabeca * Transform3D(Basis(Vector3.UP, s * 0.3) * Basis(Vector3.RIGHT, -0.35), Vector3(s * 0.125, 0.12, 0.25))
		Salgadinhos._olho(m, Vector3.ZERO, 0.095, Vector2(-s * 0.02, -0.01))
		m.ficha(Vector3(s * 0.1, -0.15, 0.0), Vector2(0.05, 0.035), 6, Color("ff4f8f"))
	for i in 5:
		var abre := (i - 2) * 0.55
		var alto := 0.42 - 0.06 * absf(i - 2.0)
		m.transformacao = cabeca * Transform3D(Basis(Vector3.BACK, -abre), Vector3(0, 0.22, -0.04))
		_folhinha(m, [Vector3.ZERO, Vector3(0, alto * 0.4, -0.05), Vector3(0, alto * 0.75, -0.02), Vector3(0, alto, 0.06)], 0.075, medio, escuro)
	m.transformacao = de_pe


## Folha dobrada na nervura, seguindo os quatro pontos do pé à ponta.
static func _folhinha(m: Malha, nervura: Array, largura: float, claro: Color, escuro: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var cor := claro if s > 0.0 else escuro
		var a := (nervura[1] as Vector3) + Vector3(s * largura, 0.02, 0)
		var b := (nervura[2] as Vector3) + Vector3(s * largura * 0.75, 0.02, 0)
		for frente: float in [-1.0, 1.0]:
			var fora := Vector3(0, 1, 0.8) * frente
			m.triangulo(nervura[0], a, nervura[1], fora, cor)
			m.quadro(nervura[1], a, b, nervura[2], fora, cor)
			m.triangulo(nervura[2], b, nervura[3], fora, cor)
