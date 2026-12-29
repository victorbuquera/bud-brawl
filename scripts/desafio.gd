class_name Desafio
extends Node3D
## Baú trancado no meio de uma zona: abre para quem aguentar lá dentro.

enum Fase { ESPERA, TRANCADO, VALENDO }

const PRIMEIRO := 75.0
const INTERVALO := 80.0
## O primeiro é curto; cada baú aberto deixa o seguinte mais longo.
const AGUENTAR := 12.0
const MAIS_A_CADA := 4.0
const AGUENTAR_MAXIMO := 28.0
const RAIO := 4.5
const TOLERANCIA := 3.0
const ENTRE_ONDAS := 9.0
const DESISTE_EM := 60.0
const OURO := 30

var jogo: Principal
var fase := Fase.ESPERA
var resta := 0.0
var feitos := 0
var _espera := PRIMEIRO
var _fora := 0.0
var _onda := 0.0
var _idade := 0.0
var _zona := MeshInstance3D.new()
var _bau := MeshInstance3D.new()
var _contador := Label3D.new()


func _ready() -> void:
	var material := Malha.material()
	var z := Malha.new()
	const LADOS := 40
	for i in LADOS:
		# Tracejado: gasta metade e não se confunde com o chão da entrega.
		if i % 2:
			continue
		var a := Vector3(cos(TAU * i / LADOS), 0, sin(TAU * i / LADOS))
		var b := Vector3(cos(TAU * (i + 1.2) / LADOS), 0, sin(TAU * (i + 1.2) / LADOS))
		z.quadro(a * RAIO, b * RAIO, b * (RAIO - 0.28), a * (RAIO - 0.28), Vector3.UP, Color("ff7a3d"))
	_zona.mesh = z.pronta()
	_zona.position.y = 0.05
	_bau.mesh = ItemChao._bau()
	for no: MeshInstance3D in [_zona, _bau]:
		no.material_override = material
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(no)
	_contador.font_size = 150
	_contador.outline_size = 44
	_contador.pixel_size = 0.011
	_contador.outline_modulate = Tela.ESCURO
	_contador.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	# Sempre por cima da horda, que se amontoa em volta do baú.
	_contador.no_depth_test = true
	_contador.render_priority = 2
	_contador.outline_render_priority = 1
	# No chão, à frente do baú: em cima brigaria com a barra de vida e os avisos.
	_contador.position = Vector3(0, 0.4, 2.9)
	add_child(_contador)
	limpar()


func limpar() -> void:
	feitos = 0
	_descansar(PRIMEIRO)


func avancar(dt: float) -> void:
	_idade += dt
	_bau.rotation.y = sin(_idade * 2.0) * 0.25
	_zona.rotation.y = _idade * (0.8 if fase == Fase.VALENDO else 0.2)
	_contador.visible = fase == Fase.VALENDO
	var dentro := jogo.jogador.position.distance_to(position) <= RAIO
	match fase:
		Fase.ESPERA:
			_espera -= dt
			if _espera <= 0.0:
				trancar(jogo.ponto_livre(10.0, 15.0))
		Fase.TRANCADO:
			_espera -= dt
			if dentro:
				fase = Fase.VALENDO
				resta = aguentar()
				_fora = 0.0
				_onda = 0.0
				jogo.avisar("Aguente %d segundos\nna zona do baú!" % aguentar(), 3.0, preload("res://icones/bau.svg"), Tela.PERIGO)
			elif _espera <= 0.0:
				_descansar(INTERVALO)
		Fase.VALENDO:
			_valer(dentro, dt)
			_contar(dentro)


func aguentar() -> float:
	return minf(AGUENTAR_MAXIMO, AGUENTAR + MAIS_A_CADA * feitos)


## Segundos que faltam, à frente do baú; fora da zona, quanto resta para voltar.
func _contar(dentro: bool) -> void:
	_contador.text = str(ceili(resta)) if dentro else "VOLTE! %d" % ceili(TOLERANCIA - _fora)
	_contador.modulate = Tela.PERIGO if not dentro else Tela.VERDE if resta <= 3.0 else Tela.OURO


func _valer(dentro: bool, dt: float) -> void:
	if not dentro:
		if _fora == 0.0:
			jogo.avisar("Volte para a zona!", 1.5, preload("res://icones/bau.svg"), Tela.PERIGO)
		_fora += dt
		if _fora > TOLERANCIA:
			jogo.sons.tocar("desistiu")
			jogo.avisar("O baú perdeu a paciência.", 2.5, preload("res://icones/bau.svg"))
			_descansar(INTERVALO)
		return
	_fora = 0.0
	resta -= dt
	_onda -= dt
	if _onda <= 0.0:
		_onda = ENTRE_ONDAS
		jogo.sons.tocar("cerco")
		jogo.horda.cercar(Vector2(position.x, position.z), RAIO + 3.5, 10 + 4 * feitos)
	if resta <= 0.0:
		feitos += 1
		var onde := Vector2(position.x, position.z)
		_descansar(INTERVALO)
		jogo.horda.soltar_ouro(onde, OURO)
		jogo.efeitos.onda(onde, RAIO, Color(1.0, 0.82, 0.25, 0.9))
		jogo.soltar_item(ItemChao.Tipo.BAU, onde)


func trancar(onde: Vector2) -> void:
	position = Vector3(onde.x, 0, onde.y)
	fase = Fase.TRANCADO
	_espera = DESISTE_EM
	visible = true
	jogo.sons.tocar("pedido")
	jogo.avisar("Baú trancado por perto!\nEntre na zona se tiver coragem.", 3.5, preload("res://icones/bau.svg"), Tela.OURO)


func alvo() -> Variant:
	return position if fase == Fase.TRANCADO else null


func _descansar(quanto: float) -> void:
	fase = Fase.ESPERA
	_espera = quanto
	resta = 0.0
	visible = false
