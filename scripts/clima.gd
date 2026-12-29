class_name Clima
extends Node3D
## De tempos em tempos o tempo vira: chuva, ventania, solzão ou moedas caindo
## do céu. Cada tempo põe um grupo de armas em alta.

enum Tipo { NADA, CHUVA, VENTANIA, MOEDAS, SOL }

const PRIMEIRO := 50.0
const INTERVALO := 35.0
const DURACAO: Array[float] = [0.0, 22.0, 14.0, 10.0, 18.0]
const PINGOS := 260
const LADO := 26.0
const ENTRE_RAJADAS := 1.7
const ENTRE_MOEDAS := 0.3
const ENTRE_SONS_DE_CHUVA := 1.3

var jogo: Principal
var tipo := Tipo.NADA
var resta := 0.0
var _espera := PRIMEIRO
var _batida := 0.0
var _vento := Vector2.RIGHT
var _fila: Array[Tipo] = []
var _forca := 0.0
var _chuva := MeshInstance3D.new()
var _material := ShaderMaterial.new()
var _clarao := ColorRect.new()
## Quanto mais rápido cada arma trabalha em cada tempo.
var _ajuda := {
	Tipo.CHUVA: { Sementes: 1.3, Vaso: 1.3, Trepadeira: 1.4, Regador: 1.5, Gambiarra: 1.15 },
	Tipo.VENTANIA: { Ventilador: 1.6, Folha: 1.35, FolhaEmChamas: 1.25, Cachimbo: 1.35, Tesoura: 1.3, Polen: 1.4 },
	Tipo.MOEDAS: { Estilingue: 1.4, Bastao: 1.4, Dichavador: 1.4, Trituradora: 1.25, Bandeja: 1.4 },
	Tipo.SOL: { Isqueiro: 1.5, Vaporizador: 1.4, FolhaEmChamas: 1.25, QuantumBoard: 1.4 },
}


func _ready() -> void:
	_chuva.mesh = _desenhar_chuva()
	_material.shader = preload("res://shaders/chuva.gdshader")
	_chuva.material_override = _material
	_chuva.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chuva.custom_aabb = AABB(Vector3(-LADO, -1, -LADO), Vector3(LADO * 2, 14, LADO * 2))
	add_child(_chuva)
	var frente := CanvasLayer.new()
	# Entre o mundo e a interface.
	frente.layer = 0
	add_child(frente)
	_clarao.color = Color(1.0, 0.72, 0.2, 0.0)
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clarao.set_anchors_preset(Control.PRESET_FULL_RECT)
	frente.add_child(_clarao)
	limpar()


func limpar() -> void:
	tipo = Tipo.NADA
	resta = 0.0
	_espera = PRIMEIRO
	_forca = 0.0
	_chuva.visible = false
	_clarao.visible = false
	_clarao.color.a = 0.0
	_fila.clear()
	if jogo and jogo.horda:
		jogo.horda.definir_chuva(false)


## Multiplica o tempo que passa para a arma: 1 é o normal.
func ajuda(arma: Arma) -> float:
	return _ajuda.get(tipo, {}).get(arma.get_script(), 1.0)


func icone() -> Texture2D:
	return [null, preload("res://icones/chuva.svg"), preload("res://icones/ventilador.svg"), preload("res://icones/ouro.svg"), preload("res://icones/sol.svg")][tipo]


func comecar(novo: Tipo) -> void:
	tipo = novo
	resta = DURACAO[novo]
	_batida = 0.0
	jogo.horda.definir_chuva(novo == Tipo.CHUVA)
	match novo:
		Tipo.CHUVA:
			jogo.sons.tocar("trovao")
			jogo.avisar("Chuva! Plantas e choque em alta,\nmas o fogo não pega.", 3.5, preload("res://icones/chuva.svg"))
		Tipo.VENTANIA:
			_vento = Vector2.from_angle(randf() * TAU)
			jogo.avisar("Ventania! Folha, fumaça, pólen,\ntesoura e vento em alta.", 3.0, preload("res://icones/ventilador.svg"))
		Tipo.MOEDAS:
			jogo.sons.tocar("achou")
			jogo.avisar("Chuva de moedas! Estilingue, bastão,\nbandeja e dichavador em alta.", 3.0, preload("res://icones/ouro.svg"), Tela.OURO)
		Tipo.SOL:
			jogo.sons.tocar("fogo", 0.7)
			jogo.avisar("Solzão! Fogo, vapor\ne luz em alta.", 3.0, preload("res://icones/sol.svg"), Tela.OURO)


func avancar(dt: float) -> void:
	if tipo == Tipo.NADA:
		_espera -= dt
		if _espera <= 0.0:
			if _fila.is_empty():
				_fila.assign([Tipo.CHUVA, Tipo.VENTANIA, Tipo.MOEDAS, Tipo.SOL])
				_fila.shuffle()
			comecar(_fila.pop_back())
	else:
		resta -= dt
		_batida -= dt
		if _batida <= 0.0:
			_bater()
		if resta <= 0.0:
			tipo = Tipo.NADA
			_espera = INTERVALO
			jogo.horda.definir_chuva(false)
	_forca = move_toward(_forca, 1.0 if tipo == Tipo.CHUVA else 0.0, dt * 1.5)
	_clarao.color.a = move_toward(_clarao.color.a, 0.16 if tipo == Tipo.SOL else 0.0, dt * 0.2)
	_clarao.visible = _clarao.color.a > 0.0
	_chuva.visible = _forca > 0.0
	if _chuva.visible:
		_chuva.position = jogo.jogador.position
		_material.set_shader_parameter("centro", jogo.jogador.plano())
		_material.set_shader_parameter("forca", _forca)


func _bater() -> void:
	var centro := jogo.jogador.plano()
	match tipo:
		Tipo.CHUVA:
			_batida += ENTRE_SONS_DE_CHUVA
			jogo.sons.tocar("chuva")
		Tipo.VENTANIA:
			_batida += ENTRE_RAJADAS
			jogo.sons.tocar("vento", 0.8)
			jogo.horda.empurrar(centro - _vento * 14.0, _vento, 30.0, 1.0, 24.0)
			for i in 26:
				var onde := centro + Vector2(randf_range(-7, 7), randf_range(-9, 9)) - _vento * 4.0
				jogo.fagulhas.soltar(Vector3(onde.x, randf_range(0.4, 1.8), onde.y), Vector3(_vento.x, 0, _vento.y) * randf_range(10, 16), Fagulhas.VENTO.pick_random(), 0.2, 0.7, 0.0, 0.25)
		Tipo.MOEDAS:
			_batida += ENTRE_MOEDAS
			var onde := centro + Vector2.from_angle(randf() * TAU) * randf_range(2.8, 6.5)
			onde = onde.clampf(-Mapa.MEIA_ARENA + 1.0, Mapa.MEIA_ARENA - 1.0)
			jogo.horda.soltar_ouro(onde, 1)
			jogo.fagulhas.estourar(Vector3(onde.x, 0.4, onde.y), 4, Fagulhas.OURO, 2.6, 0.12, 0.5)


static func _desenhar_chuva() -> ArrayMesh:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in PINGOS:
		var fase := Vector2(sorteio.randf(), 0)
		var lugar := Vector2(sorteio.randf(), sorteio.randf()) * LADO
		for p: Vector2 in [Vector2(-0.02, 0), Vector2(0.02, 0), Vector2(0, 1.0)]:
			st.set_uv(fase)
			st.set_uv2(lugar)
			st.add_vertex(Vector3(p.x, p.y, 0))
	return st.commit()
