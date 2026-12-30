class_name Fininho
extends Arma
## A arma do Seda: um fininho afiado como espada. Três cortes em sequência,
## avanço, dois especiais de botão e, no máximo, os Mil Cortes.

const NIVEIS: Array[Dictionary] = [
	{ "intervalo": 0.95, "dano": 1.5, "alcance": 2.2, "texto": "" },
	{ "intervalo": 0.85, "dano": 1.8, "alcance": 2.4, "texto": "Passo de Fumaça.\nQuem fica parado é cinzeiro." },
	{ "intervalo": 0.8, "dano": 2.2, "alcance": 2.6, "texto": "Redemoinho.\nRoda a baiana." },
	{ "intervalo": 0.7, "dano": 2.8, "alcance": 2.9, "texto": "Queda da Brasa.\nOlha a cabeça." },
	{ "intervalo": 0.6, "dano": 3.5, "alcance": 3.2, "texto": "Mais comprido e mais afiado.\nBolado com capricho." },
]
const JEITOS := {
	1: "o terceiro golpe vira um avanço que atravessa a horda.",
	2: "botão do Redemoinho, um corte em toda a volta.",
	3: "botão da Queda da Brasa, um salto que finca o fininho no chão.",
}
## Parte do combo que cada um dos três golpes toma.
const PARTES: Array[float] = [0.27, 0.27, 0.46]
const ABERTURA := 1.2
const ABERTURA_LARGA := 1.9
const RECUO := 9.0
const AVANCO := 4.0
const LARGURA_DO_AVANCO := 1.2
## Nível, contado do zero, em que cada especial chega, e a recarga dele.
const NIVEL_DO_ESPECIAL: Array[int] = [2, 3]
const RECARGAS: Array[float] = [6.0, 10.0]
const SALTO := 7.0
const RAIO_DA_QUEDA := 3.2
const DURA_BRASA := 1.5
const ABATES_POR_MIL_CORTES := 40
const CORTES_DO_ZIGUE := 6
const CREME := Color(0.99, 0.96, 0.88, 0.8)
const BRASA := Color(1.0, 0.48, 0.18, 0.85)
const OURO := Color(1.0, 0.82, 0.25, 0.85)

enum Modo { LIVRE, AVANCO, QUEDA, ZIGUE }

## Segundos que faltam para o Redemoinho e a Queda.
var recargas: Array[float] = [0.0, 0.0]
var _modo := Modo.LIVRE
var _passo := 0
var _espera := 0.0
var _ultimo_corte := Vector2.ZERO
var _cortes_no_zigue := 0
var _proximo_zigue := 0
var _brasa := 0.0
var _toque_da_brasa := 0.0
var _onde_brasa := Vector2.ZERO
## O fininho riscando o ar: de que ângulo a que ângulo, e por quanto tempo.
var _lamina := MeshInstance3D.new()
var _de := 0.0
var _ate := 0.0
var _risco := 0.0
var _dura_risco := 0.16
var _sacado := 0.0


func _init() -> void:
	add_child(_lamina)
	_lamina.hide()


func nome() -> String:
	return "Fininho"


func icone() -> Texture2D:
	return preload("res://icones/fininho.svg")


func apresentacao() -> String:
	return "Três cortes em sequência."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "A cada %d derrubados, Mil Cortes." % ABATES_POR_MIL_CORTES


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func equipar() -> void:
	_lamina.mesh = malha_item()
	_lamina.material_override = Malha.material()
	_lamina.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func desequipar() -> void:
	jogo.jogador.sacar_fininho(false)


func liberado(qual: int) -> bool:
	return nivel >= NIVEL_DO_ESPECIAL[qual]


## O botão de um especial foi apertado.
func pedir(qual: int) -> void:
	if not liberado(qual) or recargas[qual] > 0.0 or _modo != Modo.LIVRE:
		return
	recargas[qual] = RECARGAS[qual]
	if qual == 0:
		_redemoinho()
	else:
		_saltar()


func avancar(dt: float) -> void:
	for i in recargas.size():
		recargas[i] = maxf(0.0, recargas[i] - dt)
	_espera = maxf(0.0, _espera - dt)
	_queimar(dt)
	if not no_maximo():
		_proximo_zigue = jogo.abates() + ABATES_POR_MIL_CORTES
	var parado := jogo.jogador.esquivando <= 0.0
	match _modo:
		Modo.AVANCO:
			if parado or jogo.jogador.plano().distance_to(_ultimo_corte) >= 1.8:
				_cortar_aqui()
			if parado:
				_modo = Modo.LIVRE
		Modo.QUEDA:
			if parado:
				_fincar()
		Modo.ZIGUE:
			if parado:
				_cortar_aqui()
				_proximo_do_zigue()
		_:
			if no_maximo() and jogo.abates() >= _proximo_zigue:
				_proximo_zigue = jogo.abates() + ABATES_POR_MIL_CORTES
				_cortes_no_zigue = CORTES_DO_ZIGUE
				_proximo_do_zigue()
			elif _espera <= 0.0:
				_golpear()
	_desenhar_lamina(dt)


func _em_brasa() -> bool:
	return jogo.tem(Isqueiro) or jogo.tem(FolhaEmChamas)


## Para onde cortar; zero quando não é hora.
func _direcao(alcance: float) -> Vector2:
	var origem := jogo.jogador.plano()
	if jogo.tiro_automatico:
		var alvo: Variant = jogo.horda.mais_proximo(origem, alcance)
		return Vector2.ZERO if alvo == null else origem.direction_to(alvo)
	if not jogo.controle.atirando:
		return Vector2.ZERO
	return origem.direction_to(jogo.ponto_no_chao(jogo.controle.mira))


func _golpear() -> void:
	var dados := NIVEIS[nivel]
	var rumo := _direcao(dados.alcance + 1.0)
	if rumo == Vector2.ZERO:
		# Parou de atacar: o combo recomeça do primeiro corte.
		if _sacado <= 0.0:
			_passo = 0
		return
	var passo := _passo
	_passo = (_passo + 1) % PARTES.size()
	_espera = dados.intervalo * PARTES[passo]
	jogo.jogador.mirar(rumo)
	var centro := jogo.jogador.plano()
	jogo.sons.tocar("bastao", 1.5 + 0.15 * passo)
	if passo == 2 and nivel >= 1:
		_avancar_cortando(rumo)
	else:
		var largo := passo == 2
		var abertura := ABERTURA_LARGA if largo else ABERTURA
		var alcance: float = dados.alcance * (1.2 if largo else 1.0)
		jogo.horda.golpear_cone(centro, rumo, alcance, abertura, dados.dano * (2.0 if largo else 1.0), _em_brasa(), RECUO if largo else RECUO * 0.4)
		jogo.efeitos.leque(centro, rumo, alcance, abertura, BRASA if largo else CREME)
		_riscar(rumo, abertura * (-1.0 if passo == 1 else 1.0), 0.16)
	if passo == 2 and jogo.tem(Ventilador):
		_onda_de_corte(rumo)


## Combo com o Ventilador: o golpe largo manda o corte adiante.
func _onda_de_corte(rumo: Vector2) -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	jogo.horda.golpear_cone(centro, rumo, dados.alcance * 2.4, 0.35, dados.dano, _em_brasa(), RECUO)
	jogo.efeitos.leque(centro, rumo, dados.alcance * 2.4, 0.35, Color(0.8, 0.95, 1.0, 0.75))


func _avancar_cortando(rumo: Vector2) -> void:
	_modo = Modo.AVANCO
	jogo.jogador.arrancar(rumo, AVANCO)
	_riscar(rumo, 0.5, 0.2)
	_cortar_aqui()


## Um corte onde ele está agora, no meio de um avanço.
func _cortar_aqui() -> void:
	var dados := NIVEIS[nivel]
	_ultimo_corte = jogo.jogador.plano()
	jogo.horda.golpear_cone(_ultimo_corte, Vector2.DOWN, LARGURA_DO_AVANCO, PI, dados.dano * 1.6, _em_brasa(), RECUO * 0.5)
	jogo.efeitos.onda(_ultimo_corte, LARGURA_DO_AVANCO, OURO)
	jogo.fagulhas.estourar(Vector3(_ultimo_corte.x, 0.8, _ultimo_corte.y), 6, Fagulhas.POEIRA, 2.5, 0.2, 0.5)


func _redemoinho() -> void:
	var dados := NIVEIS[nivel]
	var centro := jogo.jogador.plano()
	var raio: float = dados.alcance * 1.5
	jogo.horda.golpear_cone(centro, Vector2.DOWN, raio, PI, dados.dano * 2.5, _em_brasa(), RECUO * 1.4)
	jogo.efeitos.onda(centro, raio, OURO)
	jogo.efeitos.onda(centro, raio * 0.65, CREME)
	jogo.fagulhas.estourar(Vector3(centro.x, 1.0, centro.y), 22, Fagulhas.BRILHO, 6.0, 0.15, 0.6)
	jogo.sons.tocar("vento", 1.3)
	_riscar(Vector2.from_angle(randf() * TAU), PI, 0.3)
	_espera = 0.3


func _saltar() -> void:
	var centro := jogo.jogador.plano()
	var alvo: Variant = jogo.horda.mais_proximo(centro, SALTO)
	# Clicando no próprio botão, o mouse não está apontando para lugar nenhum.
	if not jogo.tiro_automatico and not jogo.controle.area_golpes[1].has_point(jogo.controle.mira):
		alvo = jogo.ponto_no_chao(jogo.controle.mira)
	var onde: Vector2 = alvo if alvo != null else centro + Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y)) * 3.0
	var rumo := centro.direction_to(onde)
	if rumo == Vector2.ZERO:
		rumo = Vector2.DOWN
	_modo = Modo.QUEDA
	jogo.jogador.arrancar(rumo, clampf(centro.distance_to(onde), 0.5, SALTO), 2.0)
	jogo.sons.tocar("vento", 0.9)


func _fincar() -> void:
	_modo = Modo.LIVRE
	var dados := NIVEIS[nivel]
	_onde_brasa = jogo.jogador.plano()
	_brasa = DURA_BRASA
	_toque_da_brasa = 0.3
	jogo.horda.explodir(_onde_brasa, RAIO_DA_QUEDA, dados.dano * 4.0, true)
	jogo.efeitos.onda(_onde_brasa, RAIO_DA_QUEDA, BRASA)
	jogo.fagulhas.estourar(Vector3(_onde_brasa.x, 0.3, _onde_brasa.y), 30, Fagulhas.FOGO, 6.0, 0.2, 0.8)
	jogo.sons.tocar("pancada")
	_espera = 0.25


func _queimar(dt: float) -> void:
	if _brasa <= 0.0:
		return
	_brasa -= dt
	_toque_da_brasa -= dt
	if _toque_da_brasa > 0.0:
		return
	_toque_da_brasa += 0.3
	jogo.horda.explodir(_onde_brasa, 1.6, NIVEIS[nivel].dano * 0.4, true)
	jogo.fagulhas.estourar(Vector3(_onde_brasa.x, 0.2, _onde_brasa.y), 8, Fagulhas.FOGO, 2.0, 0.14, 0.5)


## Mil Cortes: um avanço atrás do outro, sempre no inimigo mais perto.
func _proximo_do_zigue() -> void:
	var centro := jogo.jogador.plano()
	var perto: Variant = jogo.horda.mais_proximo(centro + Vector2.from_angle(randf() * TAU) * 3.0, 6.0)
	if _cortes_no_zigue <= 0 or perto == null or centro.distance_squared_to(perto) < 0.01:
		_modo = Modo.LIVRE
		return
	_cortes_no_zigue -= 1
	_modo = Modo.ZIGUE
	var rumo := centro.direction_to(perto)
	jogo.jogador.arrancar(rumo, clampf(centro.distance_to(perto) + 0.5, 1.5, 6.0))
	jogo.efeitos.leque(centro, rumo, centro.distance_to(perto) + 0.5, 0.12, OURO)
	jogo.sons.tocar("bastao", 2.0)
	_riscar(rumo, 0.5, 0.15)


func _riscar(rumo: Vector2, abertura: float, dura: float) -> void:
	var meio := atan2(rumo.x, rumo.y)
	_de = meio - abertura
	_ate = meio + abertura
	_dura_risco = dura
	_risco = dura
	_sacado = 0.7
	jogo.jogador.golpear()


## Na mão enquanto corta; parado um instante, volta para as costas.
func _desenhar_lamina(dt: float) -> void:
	_risco = maxf(0.0, _risco - dt)
	_sacado = maxf(0.0, _sacado - dt)
	_lamina.visible = _sacado > 0.0
	jogo.jogador.sacar_fininho(_lamina.visible)
	if not _lamina.visible:
		return
	var angulo := lerpf(_ate, _de, _risco / _dura_risco)
	var frente := Vector3(sin(angulo), 0, cos(angulo))
	_lamina.position = jogo.jogador.position + frente * 0.45 + Vector3.UP * 0.85
	_lamina.basis = Basis(Vector3.UP, angulo) * Basis(Vector3.RIGHT, PI * 0.5)


## De pé, com o cabo na origem e a brasa em cima: seda, emenda, piteira e guarda.
func malha_item() -> Mesh:
	return malha()


static func malha() -> ArrayMesh:
	var m := Malha.new()
	m.vara(Vector3(0, -0.22, 0), Vector3(0, 0.05, 0), 0.055, 0.055, 8, Color("5b3a29"))
	m.caixa(Vector3(0, 0.07, 0), Vector3(0.34, 0.07, 0.11), Color("46c48a"))
	m.vara(Vector3(0, 0.1, 0), Vector3(0, 0.36, 0), 0.062, 0.072, 8, Color("d9a860"))
	m.vara(Vector3(0, 0.36, 0), Vector3(0, 1.45, 0), 0.072, 0.135, 8, Color("fbf6e6"))
	m.vara(Vector3(0, 0.4, 0.07), Vector3(0.06, 1.42, 0.12), 0.014, 0.018, 4, Color("d6c091"))
	m.vara(Vector3(0, 1.45, 0), Vector3(0, 1.56, 0), 0.13, 0.08, 8, Color("ff7a2f"))
	m.bola(Vector3(0, 1.55, 0), Vector3(0.075, 0.05, 0.075), 8, 4, Color("ffd23f"))
	return m.pronta()
