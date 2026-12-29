class_name Dichavador
extends Arma
## Moedor que o herói solta no chão: persegue salgadinho pelo mapa, tritura
## quem estiver embaixo e volta para recarregar.

const NIVEIS: Array[Dictionary] = [
	{ "unidades": 1, "raio": 0.8, "rapidez": 6.0, "dano": 0.7, "tempo": 4.0, "recarga": 3.0, "texto": "" },
	{ "unidades": 1, "raio": 1.0, "rapidez": 7.5, "dano": 0.8, "tempo": 5.0, "recarga": 2.6, "texto": "Maior e mais veloz.\nNacho entra, farofa sai." },
	{ "unidades": 2, "raio": 1.0, "rapidez": 7.5, "dano": 0.8, "tempo": 5.0, "recarga": 2.6, "texto": "Dois soltos pelo mapa.\nAdotou um irmãozinho." },
	{ "unidades": 2, "raio": 1.15, "rapidez": 8.5, "dano": 1.6, "tempo": 6.0, "recarga": 2.2, "texto": "Dobro do dano.\nDentes novos, dentista em dia." },
	{ "unidades": 3, "raio": 1.4, "rapidez": 9.5, "dano": 1.8, "tempo": 7.0, "recarga": 1.6, "texto": "Três, enormes e famintos.\nParecem aspirador de pó." },
]
const ENTRE_MORDIDAS := 0.16
const ENTRE_BUSCAS := 0.12
const FARO := 9.0
## Longe demais do personagem, sairia da tela do celular.
const COLEIRA := 7.5
const RAPIDEZ_VOLTA := 13.0
const CORPO := 0.35
const EMPURRAO := 1.2


class Moedor:
	var no := Node3D.new()
	var tampa := MeshInstance3D.new()
	var lugar := Vector2.ZERO
	var rumo := Vector2.DOWN
	var resta := 0.0
	var solto := false
	var mordida := 0.0
	var busca := 0.0
	var alvo: Variant = null
	var mastiga := 0.0


var _espera := 0.6
var _moedores: Array[Moedor] = []


func nome() -> String:
	return "Dichavador"


func icone() -> Texture2D:
	return preload("res://icones/dichavador.svg")


func apresentacao() -> String:
	return "Anda sozinho pelo mapa\ntriturando salgadinho."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Cospe lâminas enquanto tritura."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func malha_item() -> Mesh:
	var m := Malha.new()
	_desenhar_base(m)
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(0, 0.3, -0.08))
	_desenhar_tampa(m)
	return m.pronta()


func equipar() -> void:
	var base := Malha.new()
	_desenhar_base(base)
	var malha_base := base.pronta()
	var tampa := Malha.new()
	_desenhar_tampa(tampa)
	var malha_tampa := tampa.pronta()
	for i: int in NIVEIS[-1].unidades:
		var d := Moedor.new()
		var corpo := MeshInstance3D.new()
		corpo.mesh = malha_base
		d.tampa.mesh = malha_tampa
		for parte: MeshInstance3D in [corpo, d.tampa]:
			parte.material_override = Malha.material()
			parte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			d.no.add_child(parte)
		d.lugar = jogo.jogador.plano()
		d.no.visible = false
		add_child(d.no)
		_moedores.append(d)


func avancar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	var soltos := 0
	for d in _moedores:
		if d.solto:
			_andar(d, dados, dt)
			soltos += int(d.solto)
	if soltos == 0:
		_espera = maxf(0.0, _espera - dt)
		if _espera <= 0.0 and jogo.horda.mais_proximo(jogo.jogador.plano(), FARO) != null:
			_soltar(dados)
	for i in _moedores.size():
		_animar(_moedores[i], i, dados, dt)


func _soltar(dados: Dictionary) -> void:
	_espera = dados.recarga
	jogo.sons.tocar("plantar", 0.8)
	var frente := Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y))
	for i: int in dados.unidades:
		var d := _moedores[i]
		d.solto = true
		d.resta = dados.tempo
		d.lugar = jogo.jogador.plano()
		# Cada um sai para um lado, senão todos correm atrás do mesmo alvo.
		d.rumo = frente.rotated(TAU * i / float(dados.unidades))
		d.mordida = 0.0
		d.busca = 0.35
		d.alvo = null


func _andar(d: Moedor, dados: Dictionary, dt: float) -> void:
	d.resta -= dt
	var eu := jogo.jogador.plano()
	if d.resta <= 0.0:
		var passo := RAPIDEZ_VOLTA * dt
		if d.lugar.distance_to(eu) <= passo + 0.5:
			d.solto = false
			return
		d.lugar += d.lugar.direction_to(eu) * passo
	else:
		d.busca -= dt
		if d.busca <= 0.0:
			d.busca = ENTRE_BUSCAS
			# Fareja à frente do nariz: assim cada um segue o próprio caminho.
			d.alvo = eu if d.lugar.distance_to(eu) > COLEIRA else jogo.horda.mais_proximo(d.lugar + d.rumo * 1.2, FARO)
		if d.alvo != null and d.lugar.distance_squared_to(d.alvo) > 0.01:
			var falta := d.rumo.angle_to(d.lugar.direction_to(d.alvo))
			d.rumo = d.rumo.rotated(clampf(falta, -9.0 * dt, 9.0 * dt))
		d.lugar += d.rumo * float(dados.rapidez) * dt
	# Na volta ele vem por cima dos prédios; por baixo ficaria preso atrás de um.
	var livre := d.lugar
	if d.resta > 0.0:
		# Duas vezes: sair de um obstáculo pode empurrar para dentro do vizinho.
		livre = jogo.horda.afastar(jogo.horda.afastar(d.lugar, CORPO), CORPO)
	if livre.distance_squared_to(d.lugar) > 0.000001:
		d.rumo = d.rumo.bounce(d.lugar.direction_to(livre)) if d.rumo.dot(d.lugar.direction_to(livre)) < 0.0 else d.rumo
	d.lugar = livre.clampf(-Mapa.MEIA_ARENA, Mapa.MEIA_ARENA)
	d.mordida -= dt
	if d.mordida <= 0.0:
		d.mordida += ENTRE_MORDIDAS
		_triturar(d, dados)


func _triturar(d: Moedor, dados: Dictionary) -> void:
	if jogo.horda.golpear_cone(d.lugar, d.rumo, dados.raio, PI, dados.dano, false, EMPURRAO) == 0:
		return
	d.mastiga = 1.0
	if no_maximo() and randf() < 0.35:
		estourar(d.lugar, 3, dados.dano, Principal.LAMINA)
	jogo.sons.tocar("triturar")
	jogo.fagulhas.jorrar(Vector3(d.lugar.x, 0.5, d.lugar.y), -d.rumo, 0.7, 3, Fagulhas.MIGALHAS, 4.0, 0.13, 0.5, 7.0, 1.0)


## Na folga, só o primeiro aparece, girando devagar atrás do personagem.
func _animar(d: Moedor, i: int, dados: Dictionary, dt: float) -> void:
	d.mastiga = maxf(0.0, d.mastiga - dt * 5.0)
	d.no.visible = d.solto or i == 0
	if not d.no.visible:
		return
	var agora := Time.get_ticks_msec() * 0.001
	if d.solto:
		d.no.position = Vector3(d.lugar.x, move_toward(d.no.position.y, 0.04 if d.resta > 0.0 else 1.6, dt * 8.0), d.lugar.y)
		d.no.rotation.y -= dt * 16.0
		d.no.rotation.x = d.rumo.y * 0.12
		d.no.rotation.z = -d.rumo.x * 0.12
	else:
		var giro := jogo.jogador.rotation.y
		var destino := jogo.jogador.position - Vector3(sin(giro - 0.75), 0, cos(giro - 0.75)) * 1.15
		destino.y = 0.55 + sin(agora * 2.2 + 3.0) * 0.1
		acompanhar(d.no, destino, 5.0, dt)
		d.no.rotation = Vector3(0, d.no.rotation.y - dt * 1.5, 0)
		d.lugar = Vector2(d.no.position.x, d.no.position.z)
	# O dente chega até onde o dano chega.
	var tamanho := lerpf(d.no.scale.x, float(dados.raio) / 0.72 if d.solto else 0.7, 1.0 - exp(-10.0 * dt))
	d.no.scale = Vector3.ONE * tamanho
	d.tampa.position.y = 0.3 + (0.06 + 0.16 * absf(sin(agora * 24.0)) * d.mastiga if d.solto else 0.0)
	d.tampa.rotation.y -= dt * (22.0 if d.solto else 1.0)


static func _desenhar_base(m: Malha) -> void:
	var metal := Color("8f7fd6")
	m.altura_sombra = 0.3
	m.vara(Vector3(0, 0.02, 0), Vector3(0, 0.26, 0), 0.47, 0.5, 14, metal)
	m.altura_sombra = 0.0
	_serra(m, 0.24, 12, 0.0)


## Tampa com ranhuras de pegar e uma estrela no meio.
static func _desenhar_tampa(m: Malha) -> void:
	var metal := Color("b7a8f2")
	m.vara(Vector3(0, 0.02, 0), Vector3(0, 0.22, 0), 0.5, 0.45, 14, metal)
	_serra(m, 0.03, 12, 0.5)
	var de_pe := m.transformacao
	m.transformacao = de_pe * Transform3D(Basis.IDENTITY, Vector3(0, 0.225, 0))
	m.disco(0.36, 0.0, 14, Color("6a58b8"))
	for i in 5:
		var a := TAU * i / 5.0
		var p := Vector3(sin(a), 0, cos(a))
		var q := Vector3(cos(a), 0, -sin(a))
		m.triangulo(q * 0.1 + Vector3.UP * 0.012, -q * 0.1 + Vector3.UP * 0.012, p * 0.31 + Vector3.UP * 0.012, Vector3.UP, Color("ffd23f"))
	m.transformacao = de_pe


## Dentes de aço apontados para fora, inclinados para o lado do giro.
static func _serra(m: Malha, altura: float, dentes: int, fase: float) -> void:
	for i in dentes:
		var a := TAU * (i + fase) / dentes
		var b := TAU * (i + fase + 0.8) / dentes
		var p := Vector3(cos(a), 0, sin(a)) * 0.47 + Vector3.UP * altura
		var q := Vector3(cos(b), 0, sin(b)) * 0.47 + Vector3.UP * altura
		var bico := Vector3(cos(b + 0.12), 0, sin(b + 0.12)) * 0.72 + Vector3.UP * altura
		m.triangulo(p, q, bico, Vector3.UP, Color("f4f7ff"))
		m.quadro(p, bico, bico + Vector3.DOWN * 0.05, p + Vector3.DOWN * 0.05, Vector3(cos(a), 0, sin(a)), Color("9aa6c4"))
