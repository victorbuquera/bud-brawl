class_name Entregas
extends Node3D
## Pega o pedido no ponto marcado e leva até o cliente antes do prazo: rende ouro.

enum Fase { ESPERA, BUSCAR, LEVAR }

const PRIMEIRA := 10.0
const INTERVALO := 18.0
const PRAZO := 40.0
const RAIO := 1.5
const MOEDAS := 10
const MARGEM := 3.0
const CURA := 30.0
const RAIO_DA_GEADA := 9.0
const DURA_A_GEADA := 4.0
const RESUMOS := {
	Progresso.Flor.MEIO_A_MEIO: "Couro grosso e pé ligeiro.",
	Progresso.Flor.COLO_DE_VO: "Vida de volta e couro grosso.",
	Progresso.Flor.PUXA_PAPO: "Pé ligeiro, e vem tudo junto.",
	Progresso.Flor.ROXA: "Couro grosso, e vem tudo junto.",
	Progresso.Flor.GEADA: "Congelou a larica em volta!",
	Progresso.Flor.HERANCA: "Vida, couro grosso e pé ligeiro.",
}
const PEDIDOS: Array[String] = ["potinho de flor", "beque pré-enrolado", "óleo pro joelho da vó", "seda e piteira, de novo", "dichavador novo", "cinzeiro em forma de pé"]

var jogo: Principal
var fase := Fase.ESPERA
var feitas := 0
## Flor da estufa que o cliente pediu; -1 quando é um pedido comum.
var flor := -1
var estrelas := 1
var resta := 0.0
var _espera := PRIMEIRA
var _idade := 0.0
var _ponto := Node3D.new()
var _seta := MeshInstance3D.new()
var _pacote := MeshInstance3D.new()
var _cliente := MeshInstance3D.new()


func _ready() -> void:
	var material := Malha.material()
	var base := MeshInstance3D.new()
	var b := Malha.new()
	b.disco(RAIO, 0.03, 20, Color("ffd23f"))
	b.disco(RAIO - 0.16, 0.05, 20, Color("5c6468"))
	base.mesh = b.pronta()
	var s := Malha.new()
	s.prisma(PackedVector2Array([Vector2(0, 0), Vector2(0.42, 0.5), Vector2(-0.42, 0.5)]), -0.12, 0.12, Color("ffd23f"), Color("d98a12"))
	s.caixa(Vector3(0, 0.7, 0), Vector3(0.32, 0.4, 0.24), Color("ffd23f"))
	_seta.mesh = s.pronta()
	_pacote.mesh = _desenhar_pacote()
	_cliente.mesh = _desenhar_cliente()
	add_child(_ponto)
	_ponto.add_child(base)
	_ponto.add_child(_seta)
	_ponto.add_child(_cliente)
	add_child(_pacote)
	for no: MeshInstance3D in [base, _seta, _pacote, _cliente]:
		no.material_override = material
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	limpar()


func limpar() -> void:
	feitas = 0
	_descansar(PRIMEIRA)


func avancar(dt: float) -> void:
	_idade += dt
	var jogador := jogo.jogador.position
	match fase:
		Fase.ESPERA:
			_espera -= dt
			if _espera <= 0.0:
				_marcar(9.0, 16.0)
				fase = Fase.BUSCAR
				_pacote.visible = true
				jogo.sons.tocar("pedido")
				jogo.avisar("Chegou um pedido! Siga a seta.", 3.0, preload("res://icones/pacote.svg"))
		Fase.BUSCAR:
			_pacote.position = _ponto.position + Vector3.UP * (0.25 + 0.1 * sin(_idade * 3.0))
			_pacote.rotation.y = _idade * 1.5
			if jogador.distance_to(_ponto.position) < RAIO:
				_marcar(18.0, 32.0)
				fase = Fase.LEVAR
				resta = PRAZO
				_cliente.visible = true
				jogo.sons.tocar("achou")
				flor = jogo.progresso.sortear_flor()
				estrelas = 1 if flor < 0 else jogo.progresso.melhor(flor)
				var pedido: String = PEDIDOS.pick_random() if flor < 0 else "%s da estufa,\n%s" % [Progresso.FLORES[flor].nome, ["1 estrela", "2 estrelas", "3 estrelas"][estrelas - 1]]
				jogo.avisar("Leve até o cliente: %s!%s" % [pedido, "\nEste paga em dobro!" if em_dobro() else ""], 3.0, preload("res://icones/pacote.svg") if flor < 0 else Loja.FLORES[flor])
		Fase.LEVAR:
			resta -= dt
			# Nas costas: não tampa o estilingue nem o isqueiro.
			var giro := jogo.jogador.rotation.y
			_pacote.position = jogador + Vector3(-sin(giro) * 0.42, 0.55, -cos(giro) * 0.42)
			_pacote.rotation.y = giro
			_cliente.rotation.y = sin(_idade * 2.0) * 0.3
			_cliente.position.y = absf(sin(_idade * 6.0)) * 0.18
			if jogador.distance_to(_ponto.position) < RAIO:
				_entregar()
			elif resta <= 0.0:
				jogo.sons.tocar("desistiu")
				jogo.avisar("O cliente cansou de esperar e dormiu.", 3.0, preload("res://icones/pacote.svg"))
				_descansar(INTERVALO)
	_seta.position.y = 2.1 + absf(sin(_idade * 4.0)) * 0.35
	_seta.rotation.y = 0.0


func premio() -> int:
	var preco: float = 1.0 if flor < 0 else Progresso.FLORES[flor].preco * Progresso.PAGA[estrelas - 1]
	return roundi(MOEDAS * (2 + mini(feitas, 4)) * preco * (1.0 + 0.15 * jogo.progresso.nivel("entrega") + 0.05 * jogo.progresso.arvore("troco") + jogo.progresso.do_aquario("entrega")) * (2.0 if em_dobro() else 1.0))


## Com a Freguesia fiel no máximo, a quarta entrega da partida, a oitava...
func em_dobro() -> bool:
	return feitas % Progresso.DOBRA_A_CADA == Progresso.DOBRA_A_CADA - 1 and jogo.progresso.no_maximo("entrega")


## Para onde a seta da tela aponta; nulo sem pedido.
func alvo() -> Variant:
	return null if fase == Fase.ESPERA else _ponto.position


func _entregar() -> void:
	var valor := premio()
	var dobrou := em_dobro()
	var onde := Vector2(_ponto.position.x, _ponto.position.z)
	for i in MOEDAS:
		jogo.horda.soltar_ouro(onde + Vector2.from_angle(TAU * i / MOEDAS) * 1.3, valor / MOEDAS + int(i < valor % MOEDAS))
	feitas += 1
	jogo.efeitos.onda(onde, 3.0, Color(1.0, 0.82, 0.25, 0.8))
	jogo.sons.tocar("entregue")
	jogo.avisar("%s +%d de ouro" % ["Entregue em dobro!" if dobrou else "Entregue!", valor], 2.5, preload("res://icones/ouro.svg"))
	if flor >= 0:
		jogo.progresso.entregar_flor(flor, estrelas)
		_dar_poder(valor)
	_descansar(INTERVALO)


func _dar_poder(valor: int) -> void:
	var dura := Progresso.DURA[estrelas - 1]
	if flor in [Progresso.Flor.INDICA, Progresso.Flor.MEIO_A_MEIO, Progresso.Flor.COLO_DE_VO, Progresso.Flor.ROXA, Progresso.Flor.HERANCA]:
		jogo.usar_item(ItemChao.Tipo.INDICA)
		jogo.resistente *= dura
	if flor in [Progresso.Flor.SATIVA, Progresso.Flor.MEIO_A_MEIO, Progresso.Flor.PUXA_PAPO, Progresso.Flor.HERANCA]:
		jogo.usar_item(ItemChao.Tipo.SATIVA)
		jogo.ligeiro *= dura
	if flor in [Progresso.Flor.COLO_DE_VO, Progresso.Flor.HERANCA]:
		jogo.vida = minf(jogo.vida_maxima(), jogo.vida + CURA * dura)
	if flor in [Progresso.Flor.PUXA_PAPO, Progresso.Flor.ROXA]:
		jogo.usar_item(ItemChao.Tipo.IMA)
	if flor == Progresso.Flor.GEADA:
		jogo.horda.enredar(jogo.jogador.plano(), RAIO_DA_GEADA, 1.0, DURA_A_GEADA * dura)
		jogo.efeitos.onda(jogo.jogador.plano(), RAIO_DA_GEADA, Color(0.7, 0.92, 1.0, 0.9))
		jogo.fagulhas.estourar(jogo.jogador.position + Vector3.UP, 40, Fagulhas.VENTO, 8.0, 0.2, 0.9, 2.0)
	if RESUMOS.has(flor):
		jogo.avisar("%s: +%d de ouro!\n%s" % [Progresso.FLORES[flor].nome, valor, RESUMOS[flor]], 3.0, Loja.FLORES[flor], Tela.OURO)


func _descansar(quanto: float) -> void:
	fase = Fase.ESPERA
	flor = -1
	_espera = quanto
	_ponto.visible = false
	_pacote.visible = false
	_cliente.visible = false


func _marcar(perto: float, longe: float) -> void:
	var onde := jogo.ponto_livre(perto, longe)
	_ponto.position = Vector3(onde.x, 0, onde.y)
	_ponto.visible = true


static func _desenhar_pacote() -> ArrayMesh:
	var m := Malha.new()
	m.caixa(Vector3(0, 0.3, 0), Vector3(0.62, 0.6, 0.4), Color("e8a55b"))
	m.caixa(Vector3(0, 0.62, 0), Vector3(0.66, 0.08, 0.44), Color("c47a3c"))
	for giro: float in [0.0, PI]:
		m.transformacao = Transform3D(Basis(Vector3.UP, giro) * Basis(Vector3.RIGHT, -PI / 2), Basis(Vector3.UP, giro) * Vector3(0, 0.12, 0.24))
		Planta.folha(m, 0.4)
	m.transformacao = Transform3D.IDENTITY
	return m.pronta()


static func _desenhar_cliente() -> ArrayMesh:
	var m := Malha.new()
	var pele := Color("8d5a3b")
	var roupao := Color("b06fe0")
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.14, 0.15, 0), Vector3(0.18, 0.3, 0.22), pele)
		m.caixa(Vector3(lado * 0.14, 0.04, 0.08), Vector3(0.22, 0.1, 0.4), Color("ff9ecb"))
		m.caixa(Vector3(lado * 0.42, 1.2, 0), Vector3(0.15, 0.55, 0.18), roupao)
		m.caixa(Vector3(lado * 0.42, 1.54, 0), Vector3(0.16, 0.16, 0.18), pele)
		m.caixa(Vector3(lado * 0.11, 1.32, 0.26), Vector3(0.09, 0.1, 0.02), Color("21182f"))
	m.caixa(Vector3(0, 0.62, 0), Vector3(0.6, 0.72, 0.4), roupao)
	m.caixa(Vector3(0, 0.6, 0), Vector3(0.64, 0.1, 0.44), Color("ffd23f"))
	m.caixa(Vector3(0, 1.26, 0), Vector3(0.5, 0.48, 0.48), pele)
	m.caixa(Vector3(0, 1.55, -0.04), Vector3(0.58, 0.2, 0.56), Color("ffe27a"))
	m.caixa(Vector3(0, 1.72, -0.04), Vector3(0.3, 0.18, 0.3), Color("ffe27a"))
	return m.pronta()
