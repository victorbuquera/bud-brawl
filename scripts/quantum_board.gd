class_name QuantumBoard
extends Arma
## Placa de luz de cultivo comprada na loja. Na rua ela voa até a horda e
## frita quem estiver embaixo da luz.

const NIVEIS: Array[Dictionary] = [
	{ "raio": 1.6, "intervalo": 2.4, "dano": 0.45, "tempo": 1.5, "texto": "" },
	{ "raio": 1.9, "intervalo": 2.2, "dano": 0.55, "tempo": 1.7, "texto": "Luz mais aberta.\nTrouxeram óculos escuros." },
	{ "raio": 2.2, "intervalo": 2.0, "dano": 0.75, "tempo": 1.9, "texto": "Mais LED, mais calor.\nA conta de luz chorou." },
	{ "raio": 2.5, "intervalo": 1.8, "dano": 0.95, "tempo": 2.2, "texto": "Bem mais forte.\nDá para ver do espaço." },
	{ "raio": 3.0, "intervalo": 1.5, "dano": 1.2, "tempo": 2.6, "texto": "Espectro completo.\nO sol pediu um estágio." },
]
const ENTRE_BATIDAS := 0.25
const ALCANCE := 8.0
const RAPIDEZ_LUZ := 2.4
const ALTURA := 2.7
## Cada nível comprado na loja, depois do primeiro.
const FORCA_DA_LOJA := 0.15
const CURA := 2.5
const DANO_FINAL := 4.0
const COR := Color(1.0, 0.45, 0.95, 0.75)

var _espera := 0.5
var _resta := 0.0
var _batida := 0.0
var _lugar := Vector2.ZERO
var _aparelho := MeshInstance3D.new()
var _luz := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)
	add_child(_luz)


func nome() -> String:
	return "Quantum Board"


func icone() -> Texture2D:
	return preload("res://icones/quantum.svg")


func apresentacao() -> String:
	return "Placa de luz que frita\nquem estiver embaixo."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Ao apagar, a luz explode em fogo."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_aparelho.mesh = malha_item()
	_aparelho.material_override = Malha.material()
	_aparelho.position = jogo.jogador.position
	_luz.mesh = _facho()
	var brilho := StandardMaterial3D.new()
	brilho.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	brilho.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	brilho.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	brilho.vertex_color_use_as_albedo = true
	_luz.material_override = brilho
	_luz.visible = false
	for no: MeshInstance3D in [_aparelho, _luz]:
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func dano_da_loja() -> float:
	return 1.0 + FORCA_DA_LOJA * maxi(0, jogo.progresso.nivel("quantum") - 1)


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	if _resta > 0.0:
		_iluminar(dados, dt)
	else:
		_espera = maxf(0.0, _espera - dt)
		boiar(_aparelho, 2.6, 1.9, dt)
		_aparelho.rotation = Vector3(0.5, jogo.jogador.rotation.y, 0)
		_aparelho.scale = Vector3.ONE * 0.62
		if _espera <= 0.0:
			var alvo: Variant = jogo.horda.mais_proximo(jogo.jogador.plano(), ALCANCE)
			if alvo != null:
				_lugar = alvo
				_resta = dados.tempo
				_batida = 0.12
				jogo.sons.tocar("raio", 0.6)
	_luz.visible = _resta > 0.0


func _iluminar(dados: Dictionary, dt: float) -> void:
	_resta -= dt
	var raio: float = dados.raio
	var alvo: Variant = jogo.horda.mais_proximo(_lugar, raio + 3.0)
	if alvo != null:
		_lugar = _lugar.move_toward(alvo, RAPIDEZ_LUZ * dt)
	# A placa fica atrás da luz para não tapar, da câmera, quem está fritando.
	acompanhar(_aparelho, Vector3(_lugar.x, ALTURA, _lugar.y - raio), 16.0, dt)
	_aparelho.rotation = Vector3(0.25, 0, sin(_resta * 30.0) * 0.02)
	_aparelho.scale = Vector3.ONE * (0.75 + raio * 0.12)
	_luz.position = Vector3(_lugar.x, 0.06, _lugar.y)
	var pulso := 1.0 + 0.05 * sin(_resta * 38.0)
	_luz.scale = Vector3(raio * pulso, 1.0, raio)
	if jogo.tem(Regador) and jogo.jogador.plano().distance_to(_lugar) < raio:
		jogo.vida = minf(jogo.vida_maxima(), jogo.vida + CURA * dt)
		if randf() < dt * 14.0:
			jogo.fagulhas.estourar(jogo.jogador.position + Vector3.UP, 1, Fagulhas.VERDES, 1.6, 0.14, 0.6, -1.0)
	_batida -= dt
	if _batida <= 0.0:
		_batida += ENTRE_BATIDAS
		var dano: float = dados.dano * dano_da_loja()
		jogo.horda.enfumacar(_lugar, raio, dano, 0.0)
		jogo.fagulhas.estourar(Vector3(_lugar.x, 0.4, _lugar.y), 4, Fagulhas.LED, raio * 1.8, 0.13, 0.45, 1.0)
		if randi() % 2 == 0:
			jogo.sons.tocar("vapor", 1.5)
	if _resta <= 0.0:
		_espera = dados.intervalo
		if no_maximo():
			jogo.horda.explodir(_lugar, raio * 1.2, DANO_FINAL * dano_da_loja(), true)
			jogo.efeitos.onda(_lugar, raio * 1.2, COR)
			jogo.sons.tocar("explosao", 1.3)


## Facho de raio 1: do painel, atrás e em cima, até um círculo no chão.
static func _facho() -> ArrayMesh:
	var m := Malha.new()
	var chao := Color(1.0, 0.35, 0.9, 0.34)
	var miolo := Color(1.0, 0.8, 1.0, 0.3)
	for i in 28:
		var a := Vector3(cos(TAU * i / 28), 0, sin(TAU * i / 28))
		var b := Vector3(cos(TAU * (i + 1) / 28), 0, sin(TAU * (i + 1) / 28))
		m.triangulo(Vector3.ZERO, a, b, Vector3.UP, chao)
		m.triangulo(Vector3.UP * 0.02, a * 0.6 + Vector3.UP * 0.02, b * 0.6 + Vector3.UP * 0.02, Vector3.UP, miolo)
		var topo := Vector3(0, ALTURA - 0.1, -1.0)
		m.quadro(a, b, topo + b * Vector3(0.4, 0, 0.2), topo + a * Vector3(0.4, 0, 0.2), a + b, Color(1.0, 0.5, 0.95, 0.1))
	return m.pronta()


func malha_item() -> Mesh:
	var m := Malha.new()
	desenhar(m)
	return m.pronta()


## Painel deitado: em cima o dissipador, embaixo e na borda os LEDs.
static func desenhar(m: Malha) -> void:
	m.caixa(Vector3.ZERO, Vector3(1.5, 0.1, 0.9), Color("e9eef7"))
	m.caixa(Vector3(0, 0.08, 0), Vector3(1.36, 0.07, 0.76), Color("3a3148"))
	for i in 7:
		m.caixa(Vector3(-0.54 + i * 0.18, 0.14, 0), Vector3(0.05, 0.08, 0.7), Color("6b6085"))
	m.caixa(Vector3(0, 0.2, 0), Vector3(0.36, 0.1, 0.3), Color("ffd23f"))
	for i in 8:
		for z: float in [-0.46, 0.46]:
			m.caixa(Vector3(-0.63 + i * 0.18, 0, z), Vector3(0.1, 0.07, 0.03), Color("ff6be0") if i % 2 else Color("fff3c4"))
	for i in 8:
		for j in 4:
			m.caixa(Vector3(-0.63 + i * 0.18, -0.06, -0.33 + j * 0.22), Vector3(0.09, 0.03, 0.09), Color("ff6be0") if (i + j) % 3 == 0 else Color("fff3c4"))
