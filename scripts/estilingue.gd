class_name Estilingue
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "sementes": 1, "intervalo": 0.28, "dano": 1.0, "texto": "" },
	{ "sementes": 1, "intervalo": 0.21, "dano": 1.0, "texto": "Atira mais rápido.\nElástico novo." },
	{ "sementes": 2, "intervalo": 0.21, "dano": 1.0, "texto": "Duas sementes por tiro.\nPlantio em dupla." },
	{ "sementes": 2, "intervalo": 0.21, "dano": 2.0, "texto": "Dobro do dano.\nSemente torrada dói mais." },
	{ "sementes": 3, "intervalo": 0.17, "dano": 2.0, "texto": "Tiro triplo e mais rápido.\nVirou agronegócio." },
]
var _tiros := 0

const ABERTURA := 0.16
const ENTRE_SEMENTES := 0.24
const RAPIDEZ := 18.0
const ALCANCE := 11.0
const SAIDA := 0.55

var _espera := 0.0


func nome() -> String:
	return "Estilingue"


func icone() -> Texture2D:
	return preload("res://icones/estilingue.svg")


func apresentacao() -> String:
	return "Atira sementes."


func proxima_evolucao() -> String:
	return NIVEIS[nivel + 1].texto if nivel + 1 < NIVEIS.size() else ""


func bonus_maximo() -> String:
	return "A cada 5 tiros, sementes para todo lado."


func evoluir() -> void:
	nivel = mini(nivel + 1, NIVEIS.size() - 1)


func avancar(dt: float) -> void:
	_espera = maxf(0.0, _espera - dt)
	var direcao := _direcao_do_tiro()
	if direcao == Vector2.ZERO:
		return
	jogo.jogador.mirar(direcao)
	if _espera > 0.0:
		return
	var dados := NIVEIS[nivel]
	_espera = dados.intervalo
	jogo.jogador.atirou(dados.intervalo)
	jogo.sons.tocar("estilingue")
	_tiros += 1
	if no_maximo() and _tiros % 5 == 0:
		estourar(jogo.jogador.plano(), 10, dados.dano, Principal.SEMENTE)
	var garfo := jogo.jogador.plano() + direcao * SAIDA * 1.6
	jogo.fagulhas.jorrar(Vector3(garfo.x, 1.3, garfo.y), direcao, 0.5, 2, Fagulhas.POEIRA, 3.0, 0.08, 0.25, 3.0)
	for i: int in dados.sementes:
		var lugar: float = i - (dados.sementes - 1) * 0.5
		var rumo := direcao
		var origem := jogo.jogador.plano()
		# Em leque, um par de sementes passaria dos dois lados do alvo.
		if dados.sementes == 2:
			origem += direcao.orthogonal() * lugar * ENTRE_SEMENTES
		else:
			rumo = direcao.rotated(lugar * ABERTURA)
		jogo.horda.atirar(origem + rumo * SAIDA, rumo, RAPIDEZ, dados.dano, 1.1, Principal.SEMENTE)


func _direcao_do_tiro() -> Vector2:
	var origem := jogo.jogador.plano()
	if jogo.tiro_automatico:
		var alvo: Variant = jogo.horda.mais_proximo(origem, ALCANCE)
		return Vector2.ZERO if alvo == null else origem.direction_to(alvo)
	if not jogo.controle.atirando:
		return Vector2.ZERO
	return origem.direction_to(jogo.ponto_no_chao(jogo.controle.mira))


static func semente() -> ArrayMesh:
	var m := Malha.new()
	m.caixa(Vector3.ZERO, Vector3(0.17, 0.15, 0.26), Color("d8c08a"))
	m.caixa(Vector3(0, 0.02, -0.02), Vector3(0.18, 0.15, 0.07), Color("7a5a34"))
	return m.pronta()
