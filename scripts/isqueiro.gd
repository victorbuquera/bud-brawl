class_name Isqueiro
extends Arma
## Cospe uma chama curta em cone na frente do personagem. A cada evolução ela
## cresce, como a folha.

const NIVEIS: Array[Dictionary] = [
	{ "alcance": 2.5, "meia_abertura": 0.4, "intervalo": 1.5, "dano": 0.6, "texto": "" },
	{ "alcance": 2.8, "meia_abertura": 0.44, "intervalo": 1.4, "dano": 0.6, "texto": "Deixa o chão em brasa.\nAchou o do amigo no bolso." },
	{ "alcance": 3.6, "meia_abertura": 0.52, "intervalo": 1.25, "dano": 0.8, "texto": "Chama maior e mais frequente.\nAcendeu de primeira!" },
	{ "alcance": 4.0, "meia_abertura": 0.57, "intervalo": 1.15, "dano": 1.0, "texto": "O fogo passa para o vizinho.\nNacho bem passado." },
	{ "alcance": 5.0, "meia_abertura": 0.66, "intervalo": 1.0, "dano": 1.5, "texto": "Chama no tamanho máximo.\nEsse ninguém devolve." },
]
const JEITOS := {
	1: "a chama deixa o chão em brasa, que queima quem pisa.",
	3: "salgadinho é gorduroso: o fogo passa para o vizinho.",
}
const BRASAS := 10
const DURACAO_BRASA := 2.4
const ENTRE_QUEIMADAS := 0.45
const RAIO_BRASA := 0.75
## Parte do dano da chama que cada queimada da brasa dá.
const DANO_BRASA := 0.5
const DURACAO := 0.55
const ENTRE_GOLPES := 0.17
## Só acende com a horda por perto, um pouco antes de ela entrar na chama.
const FOLGA := 1.5
## Distância do personagem até o bico do isqueiro aceso.
const BICO := 0.95
const TAMANHO := 0.8
const ALTURA_CORPO := 1.05
## Aceso, ele vira atrás do personagem com um pequeno atraso e a chama varre.
const VIRADA := 9.0

var _espera := 0.6
var _resta := 0.0
var _golpe := 0.0
var _mostrada := 0.0
var _frente := Vector2(0, 1)
var _aparelho := Node3D.new()
var _giro := 0.0
var _coice := 0.0
var _roda := MeshInstance3D.new()
var _chaminha := MeshInstance3D.new()
var _chama := MeshInstance3D.new()
var _fogo := ShaderMaterial.new()
var _brasas := Rastro.new()


## As peças entram já aqui porque os cartões criam a arma só para ler o texto.
func _init() -> void:
	_aparelho.add_child(_roda)
	_aparelho.add_child(_chaminha)
	add_child(_aparelho)
	add_child(_chama)
	_brasas.tremor = 0.22
	add_child(_brasas)


func nome() -> String:
	return "Isqueiro"


func icone() -> Texture2D:
	return preload("res://icones/isqueiro.svg")


func apresentacao() -> String:
	return "Chama curta na sua frente."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Cada chama termina numa explosão."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)
	_chama.mesh = _leque(NIVEIS[nivel])


func desequipar() -> void:
	jogo.horda.definir_contagio(false)


func equipar() -> void:
	_brasas.preparar(BRASAS, brasa())
	var material := Malha.material()
	var corpo := MeshInstance3D.new()
	var m := Malha.new()
	_desenhar_corpo(m)
	corpo.mesh = m.pronta()
	var r := Malha.new()
	_desenhar_roda(r)
	_roda.mesh = r.pronta()
	_roda.position = Vector3(0.15, 0.2, 0)
	var g := Malha.new()
	g.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)
	_gota(g, 0.13, -0.12, 0.42, Color("ff8a1f"), Color("ffd23f"))
	_chaminha.mesh = g.pronta()
	_chaminha.position = Vector3(-0.08, 0.4, 0)
	_aparelho.add_child(corpo)
	for no: MeshInstance3D in [corpo, _roda, _chaminha]:
		no.material_override = material
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.scale = Vector3.ONE * TAMANHO
	_aparelho.position = jogo.jogador.position
	_fogo.shader = preload("res://shaders/chama.gdshader")
	_chama.material_override = _fogo
	_chama.mesh = _leque(NIVEIS[nivel])
	_chama.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chama.visible = false


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	jogo.horda.definir_contagio(tem_jeito(3))
	_cuidar_das_brasas(dados, dt)
	_giro = lerp_angle(_giro, jogo.jogador.rotation.y, 1.0 - exp(-VIRADA * dt)) if _resta > 0.0 else jogo.jogador.rotation.y
	_frente = Vector2(sin(_giro), cos(_giro))
	if _resta > 0.0:
		_resta = maxf(0.0, _resta - dt)
		if _resta <= 0.0 and no_maximo():
			var ponta := jogo.jogador.plano() + _frente * float(dados.alcance) * 0.8
			jogo.horda.explodir(ponta, 2.2, dados.dano * 2.0, true)
			jogo.efeitos.onda(ponta, 2.2, Color(1.0, 0.55, 0.15, 0.8))
		_golpe -= dt
		if _golpe <= 0.0:
			_golpe += ENTRE_GOLPES
			_coice = 1.0
			jogo.horda.golpear_cone(jogo.jogador.plano(), _frente, dados.alcance, dados.meia_abertura, dados.dano, true, 3.0)
			if tem_jeito(1):
				var rumo := _frente.rotated(randf_range(-0.6, 0.6) * float(dados.meia_abertura))
				_brasas.deixar(jogo.jogador.plano() + rumo * float(dados.alcance) * randf_range(0.45, 0.95), DURACAO_BRASA, randf_range(0.85, 1.1))
	else:
		_espera = maxf(0.0, _espera - dt)
		if _espera <= 0.0 and jogo.horda.mais_proximo(jogo.jogador.plano(), dados.alcance + FOLGA) != null:
			_espera = dados.intervalo
			_resta = DURACAO
			jogo.sons.tocar("fogo")
			_golpe = ENTRE_GOLPES * 0.5
	_animar(dt)


func _cuidar_das_brasas(dados: Dictionary, dt: float) -> void:
	if jogo.clima.tipo == Clima.Tipo.CHUVA:
		_brasas.apagar()
		return
	_brasas.envelhecer(dt)
	for m in _brasas.vivas():
		if m.toque > 0.0:
			continue
		m.toque = ENTRE_QUEIMADAS
		jogo.horda.golpear_cone(m.lugar, Vector2.DOWN, RAIO_BRASA * m.tamanho, PI, dados.dano * DANO_BRASA, true, 0.0)
		jogo.fagulhas.soltar(Vector3(m.lugar.x, 0.3, m.lugar.y), Vector3(randf_range(-0.4, 0.4), 1.2, randf_range(-0.4, 0.4)), Fagulhas.FOGO.pick_random(), 0.1, 0.6, -1.5)


## Se o ponto está dentro da chama acesa agora.
func chama_em(ponto: Vector2, raio: float) -> bool:
	if _resta <= 0.0:
		return false
	var ate := ponto - jogo.jogador.plano()
	var distancia := ate.length()
	if distancia > NIVEIS[nivel].alcance + raio:
		return false
	return distancia <= raio or absf(_frente.angle_to(ate)) <= NIVEIS[nivel].meia_abertura + asin(raio / distancia)


## Apagado, flutua solto perto do personagem e balança ao segui-lo. Na hora do
## fogo salta para a frente, deita com o bico para a horda e dá coices.
func _animar(dt: float) -> void:
	var aceso := _resta > 0.0
	_mostrada = move_toward(_mostrada, 1.0 if aceso else 0.0, dt * (12.0 if aceso else 5.0))
	var t := smoothstep(0.0, 1.0, _mostrada)
	var agora := Time.get_ticks_msec() * 0.001
	var frente := Vector3(_frente.x, 0, _frente.y)
	var lado := Vector3(frente.z, 0, -frente.x)
	_coice = maxf(0.0, _coice - dt * 8.0)
	var destino := jogo.jogador.position + frente * lerpf(-0.35, 0.62 - _coice * 0.16, t) + lado * lerpf(1.05, 0.0, t)
	destino.y = lerpf(ALTURA_CORPO + sin(agora * 2.6) * 0.14, 0.85, t)
	var falta := acompanhar(_aparelho, destino, lerpf(5.0, 26.0, t), dt)
	var balanco := inclinar(falta, _giro) * (1.0 - t)
	_aparelho.rotation = Vector3(lerpf(balanco.x, 1.25 - _coice * 0.2, t), lerp_angle(_aparelho.rotation.y, _giro, 1.0 - exp(-lerpf(6.0, 30.0, t) * dt)), balanco.z + sin(agora * 1.9) * 0.1 * (1.0 - t))
	if aceso:
		_roda.rotation.z -= dt * 30.0
	elif randf() < dt * 5.0:
		jogo.fagulhas.soltar(_aparelho.position + Vector3.UP * 0.55, Vector3(randf_range(-0.3, 0.3), 0.9, 0), Fagulhas.FOGO.pick_random(), 0.07, 0.5, -1.0)
	var pulso := 1.0 + sin(agora * 31.0) * 0.18
	_chaminha.scale = Vector3(1.0, pulso, 1.0) * lerpf(0.75, 1.5, t)

	_chama.visible = aceso
	if aceso:
		var idade := 1.0 - _resta / DURACAO
		_chama.position = jogo.jogador.position + Vector3(0, 0.75, 0)
		_chama.rotation.y = _giro
		if randf() < dt * 45.0:
			var bico := jogo.jogador.plano() + _frente * BICO
			var alcance: float = NIVEIS[nivel].alcance
			jogo.fagulhas.jorrar(Vector3(bico.x, 0.8, bico.y), _frente, NIVEIS[nivel].meia_abertura * 0.9, 1, Fagulhas.FOGO, alcance * 2.0, 0.13, 0.55, -2.5)
		_fogo.set_shader_parameter("forca", smoothstep(0.0, 0.2, idade))
		_fogo.set_shader_parameter("apaga", lerpf(BICO / float(NIVEIS[nivel].alcance), 1.1, smoothstep(0.72, 1.0, idade)))


## Leque do tamanho exato do golpe, com o meio levantado para ter volume.
static func _leque(dados: Dictionary) -> ArrayMesh:
	const LADOS := 12
	const PASSOS := 6
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in PASSOS + 1:
		for i in LADOS + 1:
			var u := 2.0 * i / LADOS - 1.0
			var v := float(j) / PASSOS
			var angulo := u * float(dados.meia_abertura)
			st.set_uv(Vector2(u, v))
			st.add_vertex(Vector3(sin(angulo) * v * dados.alcance, (1.0 - u * u) * sin(v * PI) * 0.35, cos(angulo) * v * dados.alcance))
	for j in PASSOS:
		for i in LADOS:
			var a := j * (LADOS + 1) + i
			for k: int in [a, a + 1, a + LADOS + 1, a + 1, a + LADOS + 2, a + LADOS + 1]:
				st.add_index(k)
	return st.commit()


func malha_item() -> Mesh:
	var m := Malha.new()
	_desenhar_corpo(m)
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0.15, 0.2, 0))
	_desenhar_roda(m)
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.08, 0.42, 0))
	_gota(m, 0.13, -0.12, 0.4, Color("ff8a1f"), Color("ffd23f"))
	return m.pronta()


static func _desenhar_corpo(m: Malha) -> void:
	var corpo := PackedVector2Array([
		Vector2(-0.2, -0.5), Vector2(0.2, -0.5), Vector2(0.24, -0.44),
		Vector2(0.24, 0.14), Vector2(-0.24, 0.14), Vector2(-0.24, -0.44),
	])
	m.prisma(corpo, -0.13, 0.13, Color("e8505b"), Color("b93546"))
	m.caixa(Vector3(0, -0.16, 0.135), Vector3(0.3, 0.12, 0.02), Color("ffe27a"))
	m.caixa(Vector3(0, -0.16, -0.135), Vector3(0.3, 0.12, 0.02), Color("ffe27a"))
	m.caixa(Vector3(-0.08, 0.22, 0), Vector3(0.28, 0.16, 0.22), Color("cfd3de"))


static func _desenhar_roda(m: Malha) -> void:
	var dentes := PackedVector2Array()
	for i in 8:
		dentes.append(Vector2.from_angle(TAU * i / 8) * 0.1)
	m.prisma(dentes, -0.08, 0.08, Color("8b7fb8"), Color("55467d"))


## Voa para +Z: a frente é redonda e as línguas ficam para trás.
static func labareda() -> ArrayMesh:
	var m := Malha.new()
	_gota(m, 0.19, 0.24, -0.5, Color("ff9a24"), Color("f0431c"))
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0.06))
	_gota(m, 0.11, 0.13, -0.28, Color("fff3a8"), Color("ffd23f"))
	m.transformacao = Transform3D.IDENTITY
	for lado: float in [-1.0, 1.0]:
		m.triangulo(Vector3(lado * 0.08, 0.03, 0.05), Vector3(lado * 0.2, 0.03, -0.02), Vector3(lado * 0.25, 0.05, -0.36), Vector3.UP, Color("ff6a1c"))
	return m.pronta()


## Chão tostado com cinco linguinhas de fogo.
static func brasa() -> ArrayMesh:
	var m := Malha.new()
	m.disco(0.62, 0.0, 11, Color("3a2418"))
	m.disco(0.45, 0.012, 9, Color("c4431a"))
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		var longe := 0.0 if i == 0 else 0.34
		var alto := 0.62 if i == 0 else 0.4
		m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(cos(a) * longe, 0.12, sin(a) * longe))
		_gota(m, 0.14, -0.1, alto, Color("ffd23f"), Color("ff7a1f"))
	return m.pronta()


static func _gota(m: Malha, raio: float, ponta: float, cauda: float, cor_ponta: Color, cor_cauda: Color) -> void:
	for i in 4:
		var a := Vector3(cos(TAU * i / 4), sin(TAU * i / 4), 0) * raio
		var b := Vector3(cos(TAU * (i + 1) / 4), sin(TAU * (i + 1) / 4), 0) * raio
		m.triangulo(a, b, Vector3(0, 0, ponta), a + b, cor_ponta)
		m.triangulo(a, b, Vector3(0, 0, cauda), a + b, cor_cauda)
