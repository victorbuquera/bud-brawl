class_name Shape
extends Arma
## A arma do Ralado: ele joga o skate, que atropela na ida e na volta e para de
## novo na mão dele.

const NIVEIS: Array[Dictionary] = [
	{ "intervalo": 0.75, "dano": 1.6, "alcance": 5.5, "raio": 0.85, "texto": "" },
	{ "intervalo": 0.6, "dano": 1.8, "alcance": 6.2, "raio": 0.85, "texto": "Vai mais longe e volta antes.\nRolamento novo." },
	{ "intervalo": 0.5, "dano": 2.4, "alcance": 6.6, "raio": 1.0, "texto": "Atropela mais largo.\nShape de maple." },
	{ "intervalo": 0.4, "dano": 3.2, "alcance": 7.2, "raio": 1.1, "texto": "Bate bem mais forte.\nEixo de aço." },
	{ "intervalo": 0.28, "dano": 4.0, "alcance": 8.0, "raio": 1.25, "texto": "Mais longe, mais largo, mais tudo.\nPatrocinado, finalmente." },
]
const RAPIDEZ := 15.0
const ENTRE_GOLPES := 0.1
const RECUO := 9.0

var _parte := -1.0
var _espera := 0.0
var _golpe := 0.0
var _rumo := Vector2(0, 1)
var _onde := Vector2.ZERO
var _voltando := false
var _aparelho := MeshInstance3D.new()
var _segundo := MeshInstance3D.new()


func _init() -> void:
	add_child(_aparelho)
	add_child(_segundo)
	_segundo.hide()


func nome() -> String:
	return "Skate Bumerangue"


func icone() -> Texture2D:
	return preload("res://icones/bumerangue.svg")


func apresentacao() -> String:
	return "Joga o skate: atropela\nna ida e na volta."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "Um segundo skate vai para trás."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	for no: MeshInstance3D in [_aparelho, _segundo]:
		no.mesh = malha_item()
		no.material_override = Malha.material()
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.position = jogo.jogador.position


func avancar(dt: float) -> void:
	_espera -= dt
	if _parte >= 0.0:
		_voar(dt)
		return
	var falta := boiar(_aparelho, PI * 0.5, 0.9, dt)
	_aparelho.rotation = inclinar(falta, 0.0) + Vector3(-1.1, jogo.jogador.rotation.y, 0)
	var centro := jogo.jogador.plano()
	var alvo: Variant = jogo.horda.mais_proximo(centro, NIVEIS[nivel].alcance + 0.5) if _espera <= 0.0 else null
	if alvo != null and centro.distance_squared_to(alvo) > 0.0001:
		_rumo = centro.direction_to(alvo)
		_onde = centro
		_parte = 0.0
		_golpe = 0.0
		_voltando = false
		_segundo.visible = no_maximo()
		jogo.sons.tocar("vento", 1.4)


func _voar(dt: float) -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	if not _voltando:
		_parte += dt * RAPIDEZ / dados.alcance
		# Freia na ponta, como quem pisa no tail.
		_onde = centro + _rumo * dados.alcance * sin(minf(_parte, 1.0) * PI * 0.5)
		_voltando = _parte >= 1.0
	else:
		_onde = _onde.move_toward(centro, RAPIDEZ * dt)
		if _onde.distance_to(centro) < 0.6:
			_parte = -1.0
			_espera = dados.intervalo
			_segundo.hide()
			return
	var giro := _aparelho.rotation.y + dt * 17.0
	var outro := centro * 2.0 - _onde
	_aparelho.position = Vector3(_onde.x, 0.5, _onde.y)
	_segundo.position = Vector3(outro.x, 0.5, outro.y)
	for no: MeshInstance3D in [_aparelho, _segundo]:
		no.rotation = Vector3(0, giro, 0)
	_golpe -= dt
	if _golpe > 0.0:
		return
	_golpe += ENTRE_GOLPES
	var em_brasa := jogo.tem(Isqueiro)
	for p: Vector2 in [_onde, outro] if no_maximo() else [_onde]:
		# O dano da tabela é o de uma passada, que acerta umas duas vezes.
		jogo.horda.golpear_cone(p, _rumo, dados.raio, PI, dados.dano * 0.6, em_brasa, RECUO)
		jogo.fagulhas.estourar(Vector3(p.x, 0.3, p.y), 3, Fagulhas.FOGO if em_brasa else Fagulhas.POEIRA, 2.4, 0.12, 0.35)


## O skate visto de cima, de bico para +Z.
func malha_item() -> Mesh:
	var m := Malha.new()
	m.caixa(Vector3.ZERO, Vector3(0.42, 0.06, 0.95), Color("8e5bd6"))
	for lado: float in [-1.0, 1.0]:
		m.transformacao = Transform3D(Basis(Vector3.RIGHT, -lado * 0.35), Vector3(0, 0.05, lado * 0.58))
		m.caixa(Vector3.ZERO, Vector3(0.38, 0.06, 0.28), Color("ffd23f"))
		m.transformacao = Transform3D.IDENTITY
		m.caixa(Vector3(0, -0.08, lado * 0.32), Vector3(0.36, 0.05, 0.07), Color("b9c6d6"))
		for x: float in [-0.2, 0.2]:
			m.vara(Vector3(x - 0.05, -0.12, lado * 0.32), Vector3(x + 0.05, -0.12, lado * 0.32), 0.085, 0.085, 8, Color("fdf6e6"))
	m.caixa(Vector3(0, 0.035, 0), Vector3(0.3, 0.02, 0.7), Color("2c2440"))
	return m.pronta()
