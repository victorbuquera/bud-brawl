class_name Gambiarra
extends Arma
## Benjamim com fio desencapado: o choque pula de um inimigo para o outro e
## dói em dobro em quem está molhado.

const NIVEIS: Array[Dictionary] = [
	{ "saltos": 3, "intervalo": 1.9, "dano": 1.2, "alcance": 5.5, "texto": "" },
	{ "saltos": 4, "intervalo": 1.7, "dano": 1.5, "alcance": 6.0, "texto": "Pula em mais um.\nFita isolante é para os fracos." },
	{ "saltos": 6, "intervalo": 1.6, "dano": 1.6, "alcance": 6.5, "texto": "Pula em seis.\nO disjuntor pediu demissão." },
	{ "saltos": 6, "intervalo": 1.5, "dano": 2.6, "alcance": 7.0, "texto": "Choque bem mais forte.\nLigaram no 220." },
	{ "saltos": 9, "intervalo": 1.2, "dano": 3.0, "alcance": 7.5, "texto": "Pula em nove, sem parar.\nApagou o bairro." },
]
const DURACAO := 0.2
const ALTURA := 0.9
const COR := Color("fff7a8")
const COR_FORA := Color("5fb8ff")

var _espera := 0.6
var _resta := 0.0
var _coice := 0.0
var _giro := 0.0
var _aparelho := MeshInstance3D.new()
var _raio := MeshInstance3D.new()
var _caminhos: Array[PackedVector2Array] = []


func _init() -> void:
	add_child(_aparelho)
	add_child(_raio)


func nome() -> String:
	return "Gambiarra"


func icone() -> Texture2D:
	return preload("res://icones/gambiarra.svg")


func apresentacao() -> String:
	return "Choque que pula de um\ninimigo para o outro."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "O último alvo do raio explode."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_aparelho.mesh = malha_item()
	_aparelho.position = jogo.jogador.position
	for no: MeshInstance3D in [_aparelho, _raio]:
		no.material_override = Malha.material()
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_raio.visible = false


func avancar(dt: float) -> void:
	_animar(dt)
	_espera = maxf(0.0, _espera - dt)
	if _espera > 0.0:
		return
	var dados := NIVEIS[nivel]
	var caminho: PackedVector2Array = jogo.horda.raio(jogo.jogador.plano(), dados.alcance, dados.saltos, dados.dano)
	if caminho.is_empty():
		return
	_espera = dados.intervalo
	_coice = 1.0
	_resta = DURACAO
	_caminhos.clear()
	caminho.insert(0, Vector2(_aparelho.position.x, _aparelho.position.z))
	_caminhos.append(caminho)
	_carregar_nuvens(dados)
	if no_maximo():
		var fim := caminho[-1]
		jogo.horda.explodir(fim, 2.0, dados.dano, false)
		jogo.efeitos.onda(fim, 2.0, Color(0.6, 0.85, 1.0, 0.8))
	jogo.sons.tocar("raio")
	for c in _caminhos:
		for i in range(1, c.size()):
			jogo.fagulhas.estourar(Vector3(c[i].x, ALTURA, c[i].y), 4, Fagulhas.BRILHO, 3.5, 0.12, 0.35)


## Cada nuvem do cachimbo também solta um raio nos inimigos em volta.
func _carregar_nuvens(dados: Dictionary) -> void:
	var cachimbo := jogo.arma(Cachimbo) as Cachimbo
	if cachimbo == null:
		return
	for nuvem in cachimbo.nuvens_vivas():
		var caminho: PackedVector2Array = jogo.horda.raio(nuvem.lugar, nuvem.tamanho + 1.5, 3, dados.dano * 0.7)
		if not caminho.is_empty():
			caminho.insert(0, nuvem.lugar)
			_caminhos.append(caminho)


func _animar(dt: float) -> void:
	_coice = maxf(0.0, _coice - dt * 4.0)
	var agora := Time.get_ticks_msec() * 0.001
	var giro := jogo.jogador.rotation.y
	var destino := jogo.jogador.position + Vector3(cos(giro), 0, -sin(giro)) * 0.75 - Vector3(sin(giro), 0, cos(giro)) * 0.95
	destino.y = 1.45 + sin(agora * 2.4 + 1.0) * 0.12
	var falta := acompanhar(_aparelho, destino, 4.5, dt)
	_giro = lerp_angle(_giro, giro, 1.0 - exp(-5.0 * dt))
	_aparelho.rotation = inclinar(falta, _giro) + Vector3(-0.4, _giro, sin(agora * 55.0) * 0.2 * _coice)
	_aparelho.scale = Vector3.ONE * (0.75 + 0.3 * _coice)
	if randf() < dt * 4.0:
		jogo.fagulhas.estourar(_aparelho.position + Vector3.UP * 0.3, 2, Fagulhas.BRILHO, 1.8, 0.08, 0.25)
	_resta = maxf(0.0, _resta - dt)
	_raio.visible = _resta > 0.0
	if _raio.visible:
		_raio.mesh = _riscar(_resta / DURACAO)


## Refeito a cada quadro com quinas sorteadas, para o raio tremer.
func _riscar(forca: float) -> ArrayMesh:
	var m := Malha.new()
	for caminho in _caminhos:
		for i in caminho.size() - 1:
			var de := Vector3(caminho[i].x, ALTURA, caminho[i].y)
			var ate := Vector3(caminho[i + 1].x, ALTURA, caminho[i + 1].y)
			var passos := maxi(2, int(de.distance_to(ate) / 0.6))
			var antes := de
			for k in range(1, passos + 1):
				var p := de.lerp(ate, float(k) / passos)
				if k < passos:
					p += Vector3(randf_range(-0.22, 0.22), 0, randf_range(-0.22, 0.22))
				var lado := (p - antes).cross(Vector3.UP).normalized()
				for faixa: Array in [[0.13, 0.0, COR_FORA], [0.055, 0.03, COR]]:
					var l: Vector3 = lado * faixa[0] * (0.4 + 0.6 * forca)
					var y: Vector3 = Vector3.UP * faixa[1]
					m.quadro(antes - l + y, antes + l + y, p + l + y, p - l + y, Vector3.UP, faixa[2])
				antes = p
	return m.pronta()


func malha_item() -> Mesh:
	var m := Malha.new()
	var branco := Color("f4f1ea")
	m.caixa(Vector3(0, 0, 0), Vector3(0.62, 0.3, 0.26), branco)
	m.caixa(Vector3(0, 0.22, 0), Vector3(0.28, 0.2, 0.24), branco.darkened(0.1))
	for x: float in [-0.18, 0.18]:
		for f: float in [-0.05, 0.05]:
			m.caixa(Vector3(x + f, 0, 0.135), Vector3(0.035, 0.1, 0.02), Color("3a3148"))
	for x: float in [-0.07, 0.07]:
		m.vara(Vector3(x, 0.3, 0), Vector3(x, 0.52, 0), 0.03, 0.025, 5, Color("ffd23f"))
	m.vara(Vector3(-0.3, 0, 0), Vector3(-0.5, -0.12, 0.04), 0.045, 0.045, 5, Color("ec3b46"))
	m.vara(Vector3(-0.5, -0.12, 0.04), Vector3(-0.4, -0.38, 0.08), 0.045, 0.04, 5, Color("ec3b46"))
	m.vara(Vector3(0.3, 0, 0), Vector3(0.52, -0.1, 0.04), 0.045, 0.045, 5, Color("3d7be0"))
	m.vara(Vector3(0.52, -0.1, 0.04), Vector3(0.46, -0.36, 0.08), 0.045, 0.04, 5, Color("3d7be0"))
	for p: Vector3 in [Vector3(-0.4, -0.4, 0.08), Vector3(0.46, -0.38, 0.08)]:
		m.bola(p, Vector3.ONE * 0.07, 5, 3, Color("ffb06a"))
	return m.pronta()
