class_name Clima
extends Node3D
## De tempos em tempos o tempo vira: chuva, ventania, solzão ou moedas caindo
## do céu. Cada tempo põe um grupo de armas em alta.

enum Tipo { NADA, CHUVA, VENTANIA, MOEDAS, SOL }

const PRIMEIRO := 50.0
const INTERVALO := 35.0
const DURACAO: Array[float] = [0.0, 22.0, 14.0, 10.0, 18.0]
## Para a frase da carta: "Mais rápida na chuva".
const QUANDO: Array[String] = ["", "na chuva", "na ventania", "na chuva de moedas", "no solzão"]
const PINGOS := 260
## Só na cidade: de vez em quando o tempo vira temporal, de chuva ou de vento.
const CHANCE_DE_TEMPORAL := 0.1
const DURA_O_TEMPORAL := 60.0
const LADO := 26.0
const ENTRE_RAJADAS := 1.7
const ENTRE_MOEDAS := 0.3
## O dia da cidade, em segundos. A hora continua de um passeio para o outro.
const DIA := 100.0
## O dia claro se divide em manhã e tarde.
const TARDE := 50.0
const NOITE := 70.0
const LUAR := Color(0.8, 0.82, 0.94)
const DOURADO := Color(1.0, 0.95, 0.88)
## O amarelo que o solzão põe por cima da tela.
const CLARAO := 0.07

enum Parte { MANHA, TARDE, NOITE }

var jogo: Principal
var tipo := Tipo.NADA
## Chuva ou vento muito fortes, só no passeio.
var temporal := false
var resta := 0.0
var _espera := PRIMEIRO
var _batida := 0.0
var _vento := Vector2.RIGHT
var _fila: Array[Tipo] = []
var _forca := 0.0
var _chuva := MeshInstance3D.new()
var _material := ShaderMaterial.new()
var _clarao := ColorRect.new()
var noite := false
var hora := 0.0
## De 0, dia claro, a 1, noite fechada.
var escuro := 0.0
## De 0 a 1, a luz dourada da tarde.
var dourado := 0.0
var _breu := ColorRect.new()
var ventania := Ventania.new()
var chuvarada := Chuvarada.new()
## Quanto mais rápido cada arma trabalha em cada tempo.
var _ajuda := {
	Tipo.CHUVA: { Sementes: 1.3, Vaso: 1.3, Trepadeira: 1.4, Regador: 1.5, Gambiarra: 1.15 },
	Tipo.VENTANIA: { Ventilador: 1.6, Folha: 1.35, FolhaEmChamas: 1.25, Cachimbo: 1.35, Tesoura: 1.3, Polen: 1.4, Shape: 1.35, Fininho: 1.35 },
	Tipo.MOEDAS: { Estilingue: 1.4, Bastao: 1.4, Dichavador: 1.4, Trituradora: 1.25, Bandeja: 1.4, Bingo: 1.4 },
	Tipo.SOL: { Isqueiro: 1.5, Vaporizador: 1.4, FolhaEmChamas: 1.25, QuantumBoard: 1.4 },
}


func _ready() -> void:
	_chuva.mesh = _desenhar_chuva()
	_material.shader = preload("res://shaders/chuva.gdshader")
	_chuva.material_override = _material
	_chuva.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chuva.custom_aabb = AABB(Vector3(-LADO, -1, -LADO), Vector3(LADO * 2, 14, LADO * 2))
	add_child(_chuva)
	add_child(ventania)
	add_child(chuvarada)
	var frente := CanvasLayer.new()
	# Entre o mundo e a interface.
	frente.layer = 0
	add_child(frente)
	_clarao.color = Color(1.0, 0.72, 0.2, 0.0)
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clarao.set_anchors_preset(Control.PRESET_FULL_RECT)
	frente.add_child(_clarao)
	var escurece := CanvasItemMaterial.new()
	escurece.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_breu.material = escurece
	_breu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_breu.set_anchors_preset(Control.PRESET_FULL_RECT)
	frente.add_child(_breu)
	limpar()


func limpar() -> void:
	tipo = Tipo.NADA
	temporal = false
	cobrir(Rect2())
	resta = 0.0
	_espera = PRIMEIRO
	_forca = 0.0
	_chuva.visible = false
	_clarao.visible = false
	_clarao.color.a = 0.0
	_fila.clear()
	noite = false
	dourado = 0.0
	_escurecer(0.0)
	Luz.acender([], Vector3.ZERO, 0.0)
	if jogo and jogo.horda:
		jogo.horda.definir_chuva(false)


## Multiplica o tempo que passa para a arma: 1 é o normal.
func ajuda(arma: Arma) -> float:
	return _ajuda.get(tipo, {}).get(arma.get_script(), 1.0)


## Os tempos que põem a arma em alta, para a carta mostrar antes de escolher.
func que_ajudam(arma: Script) -> Array[Tipo]:
	var lista: Array[Tipo] = []
	for t: Tipo in _ajuda:
		if _ajuda[t].get(arma, 1.0) > 1.0:
			lista.append(t)
	return lista


func icone() -> Texture2D:
	return icone_de(tipo)


static func icone_de(qual: Tipo) -> Texture2D:
	return [null, preload("res://icones/chuva.svg"), preload("res://icones/vento.svg"), preload("res://icones/ouro.svg"), preload("res://icones/sol.svg")][qual]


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
			jogo.avisar("Ventania! Folha, fumaça, pólen,\ntesoura e vento em alta.", 3.0, preload("res://icones/vento.svg"))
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
	_mostrar(dt)


func _mostrar(dt: float) -> void:
	if tipo == Tipo.VENTANIA:
		ventania.soprar()
	elif tipo == Tipo.CHUVA:
		chuvarada.chover(jogo.sons)
	_forca = move_toward(_forca, 1.0 if tipo == Tipo.CHUVA else 0.0, dt * 1.5)
	_clarao.color.a = move_toward(_clarao.color.a, CLARAO if tipo == Tipo.SOL else 0.0, dt * 0.1)
	_clarao.visible = _clarao.color.a > 0.0
	_iluminar()
	_chuva.visible = _forca > 0.0
	if _chuva.visible:
		_chuva.position = jogo.jogador.position
		_material.set_shader_parameter("centro", jogo.jogador.plano())
		_material.set_shader_parameter("forca", _forca * lerpf(0.55, 1.25, chuvarada.aperto))
		_material.set_shader_parameter("aperto", chuvarada.aperto)


func _escurecer(quanto: float) -> void:
	escuro = quanto
	_breu.visible = quanto > 0.0 or dourado > 0.0
	_breu.color = Color.WHITE.lerp(DOURADO, dourado).lerp(LUAR, quanto)
	_iluminar()


func _iluminar() -> void:
	Luz.pintar(dourado, escuro, _forca, _clarao.color.a / CLARAO, hora if jogo != null and jogo.passeando else -1.0)


## A hora da cidade como relógio, de dez em dez minutos: o dia claro vai das 6h
## às 18h e a noite, das 18h às 6h.
func relogio() -> String:
	var passou := hora / DIA * 720.0 if hora < DIA else 720.0 + (hora - DIA) / NOITE * 720.0
	var minutos := (360 + int(passou)) % 1440
	return "%02d:%02d" % [minutos / 60, minutos % 60 / 10 * 10]


func parte() -> Parte:
	return Parte.NOITE if hora >= DIA else Parte.TARDE if hora >= TARDE else Parte.MANHA


## Segundos até a próxima virada: manhã, tarde, noite e manhã de novo.
func ate_o_proximo() -> float:
	return [TARDE, DIA, DIA + NOITE][parte()] - hora


func acertar(nova: float) -> void:
	hora = fmod(nova, DIA + NOITE)


## Na cidade o tempo também vira, sem horda e sem moedas do céu.
func passear(dt: float) -> bool:
	hora = fmod(hora + dt, DIA + NOITE)
	noite = parte() == Parte.NOITE
	dourado = move_toward(dourado, float(parte() == Parte.TARDE), dt * 0.4)
	# No temporal o céu fecha, mesmo de dia.
	_escurecer(move_toward(escuro, maxf(float(noite), 0.55 if temporal else 0.0), dt * 0.4))
	resta -= dt
	var virou := resta <= 0.0 or (noite and tipo == Tipo.SOL)
	if virou:
		var outros := [Tipo.NADA, Tipo.CHUVA, Tipo.VENTANIA, Tipo.SOL].filter(func(t: Tipo) -> bool: return t != tipo and not (noite and t == Tipo.SOL))
		tipo = outros.pick_random()
		resta = randf_range(50.0, 80.0)
		temporal = false
		if randf() < CHANCE_DE_TEMPORAL:
			armar_temporal([Tipo.CHUVA, Tipo.VENTANIA].pick_random())
	# Na cidade as folhas voam junto com a rajada que se ouve.
	if ventania.subiu() and tipo == Tipo.VENTANIA:
		_ventar(jogo.jogador.plano())
	if temporal and tipo == Tipo.VENTANIA:
		_batida -= dt
		if _batida <= 0.0:
			_batida = 0.3
			_ventar(jogo.jogador.plano())
	_mostrar(dt)
	if temporal and tipo == Tipo.CHUVA:
		chuvarada.aperto = 1.0
	return virou


func armar_temporal(qual: Tipo) -> void:
	tipo = qual
	temporal = true
	resta = DURA_O_TEMPORAL


## Debaixo deste retângulo de chão a chuva não cai.
func cobrir(teto: Rect2) -> void:
	_material.set_shader_parameter("teto", Vector4(teto.position.x, teto.position.y, teto.end.x, teto.end.y))


func _ventar(centro: Vector2) -> void:
	for i in 26:
		var onde := centro + Vector2(randf_range(-7, 7), randf_range(-9, 9)) - _vento * 4.0
		jogo.fagulhas.soltar(Vector3(onde.x, randf_range(0.4, 1.8), onde.y), Vector3(_vento.x, 0, _vento.y) * randf_range(10, 16), Fagulhas.VENTO.pick_random(), 0.2, 0.7, 0.0, 0.25)


func _bater() -> void:
	var centro := jogo.jogador.plano()
	match tipo:
		Tipo.VENTANIA:
			_batida += ENTRE_RAJADAS
			_ventar(centro)
			jogo.horda.empurrar(centro - _vento * 14.0, _vento, 30.0, 1.0, 24.0)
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
