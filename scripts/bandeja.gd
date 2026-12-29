class_name Bandeja
extends Arma
## Bandeja de colheita usada de escudo: quem chega perto demais leva uma
## bandejada, e a mordida não entra.

const NIVEIS: Array[Dictionary] = [
	{ "intervalo": 3.4, "dano": 1.5, "alcance": 2.1, "meia_abertura": 1.0, "forca": 14.0, "texto": "" },
	{ "intervalo": 3.0, "dano": 2.0, "alcance": 2.3, "meia_abertura": 1.2, "forca": 16.0, "texto": "Defende mais vezes.\nAlumínio reforçado." },
	{ "intervalo": 2.6, "dano": 2.6, "alcance": 2.6, "meia_abertura": 1.5, "forca": 18.0, "texto": "Bandejada mais larga.\nSom de cantina." },
	{ "intervalo": 2.2, "dano": 3.4, "alcance": 2.8, "meia_abertura": 1.9, "forca": 21.0, "texto": "Bate bem mais forte.\nO garçom se emocionou." },
	{ "intervalo": 1.7, "dano": 4.2, "alcance": 3.2, "meia_abertura": PI, "forca": 24.0, "texto": "Gira em volta de você.\nCapitão quem?" },
]
const PERTO := 1.35
const PROTEGE := 0.8
const DURACAO := 0.3
const CRISTAIS := 8
const TONTURA := 2.0
const COR := Color(0.85, 0.95, 1.0, 0.7)

var defesas := 0
var _espera := 0.0
var _pancada := 0.0
var _frente := Vector2(0, 1)
var _giro := 0.0
var _aparelho := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)


func nome() -> String:
	return "Bandeja"


func icone() -> Texture2D:
	return preload("res://icones/bandeja.svg")


func apresentacao() -> String:
	return "Escudo que barra a mordida\ne joga a larica longe."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Cada bandejada espalha %d cristais." % CRISTAIS


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_aparelho.mesh = malha_item()
	_aparelho.material_override = Malha.material()
	_aparelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aparelho.position = jogo.jogador.position


func avancar(dt: float) -> void:
	_espera = maxf(0.0, _espera - dt)
	_pancada = maxf(0.0, _pancada - dt / DURACAO)
	var centro := jogo.jogador.plano()
	var alvo: Variant = jogo.horda.mais_proximo(centro, 5.0)
	if alvo != null and _pancada <= 0.0 and centro.distance_squared_to(alvo) > 0.0001:
		_frente = centro.direction_to(alvo)
	if _espera <= 0.0 and alvo != null and centro.distance_to(alvo) < PERTO:
		_bater(centro)
	var pronta := _espera <= 0.0 or _pancada > 0.0
	var destino := atan2(_frente.x, _frente.y) if pronta else jogo.jogador.rotation.y + PI
	_giro = lerp_angle(_giro, destino, 1.0 - exp(-(16.0 if pronta else 6.0) * dt))
	var volta := _giro + (_pancada * TAU if nivel == maximo() else 0.0)
	var longe := 0.95 + 0.75 * sin(_pancada * PI)
	acompanhar(_aparelho, jogo.jogador.position + Vector3(sin(volta) * longe, 0.85, cos(volta) * longe), 26.0, dt)
	# Recarregando, vai baixada nas costas; pronta, fica de pé na frente.
	_aparelho.rotation = Vector3(-0.35 if pronta else -1.0, volta, 0.0)
	_aparelho.scale = Vector3.ONE * (0.9 if pronta else 0.7)


func _bater(centro: Vector2) -> void:
	var dados := NIVEIS[nivel]
	defesas += 1
	_espera = dados.intervalo
	_pancada = 1.0
	jogo.proteger(PROTEGE)
	jogo.horda.golpear_cone(centro, _frente, dados.alcance, dados.meia_abertura, dados.dano, false, dados.forca)
	jogo.efeitos.leque(centro, _frente, dados.alcance, dados.meia_abertura, COR)
	jogo.sons.tocar("pancada", 1.5)
	var onde := centro + _frente * 1.2
	jogo.fagulhas.estourar(Vector3(onde.x, 1.0, onde.y), 12, Fagulhas.BRILHO, 5.0, 0.16, 0.4)
	if no_maximo():
		estourar(centro, CRISTAIS, dados.dano * 0.5, Principal.SEMENTE)
	if jogo.tem(Polen):
		jogo.horda.entontecer(centro, dados.alcance + 0.8, 0.3, TONTURA)
		jogo.fagulhas.estourar(Vector3(centro.x, 0.8, centro.y), 18, Fagulhas.OURO, 5.0, 0.2, 0.7, 1.0)


## De pé, com a frente para +Z e a folha estampada.
func malha_item() -> Mesh:
	var m := Malha.new()
	var metal := Color("c4d3e2")
	m.caixa(Vector3.ZERO, Vector3(1.25, 0.85, 0.06), metal)
	m.caixa(Vector3(0, 0, 0.035), Vector3(1.05, 0.65, 0.03), Color("35704c"))
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.62, 0, 0.07), Vector3(0.08, 0.92, 0.16), metal.lightened(0.35))
		m.caixa(Vector3(0, lado * 0.42, 0.07), Vector3(1.3, 0.08, 0.16), metal.lightened(0.35))
	m.transformacao = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, -0.2, 0.08))
	Planta.folha(m, 0.52, Color("a8f07a"), Color("6fd05a"))
	return m.pronta()
