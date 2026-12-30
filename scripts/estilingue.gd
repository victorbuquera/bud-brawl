class_name Estilingue
extends Arma

const NIVEIS: Array[Dictionary] = [
	{ "sementes": 1, "intervalo": 0.28, "dano": 1.0, "texto": "" },
	{ "sementes": 1, "intervalo": 0.24, "dano": 1.0, "texto": "A semente atravessa.\nElástico novo." },
	{ "sementes": 2, "intervalo": 0.21, "dano": 1.0, "texto": "Duas sementes por tiro.\nPlantio em dupla." },
	{ "sementes": 2, "intervalo": 0.21, "dano": 1.6, "texto": "Quem cai vira broto.\nPlantou, colheu." },
	{ "sementes": 3, "intervalo": 0.17, "dano": 2.0, "texto": "Tiro triplo e mais rápido.\nVirou agronegócio." },
]
## Nível em que cada jeito chega, contado do zero, e o que a carta diz.
const JEITOS := {
	1: "a semente atravessa o primeiro e acerta quem vem atrás.",
	3: "onde alguém cai, às vezes nasce um broto que espeta a horda.",
}
const ABERTURA := 0.16
const ENTRE_SEMENTES := 0.24
const RAPIDEZ := 18.0
const ALCANCE := 11.0
const SAIDA := 0.55
const BROTOS := 8
const CHANCE_DE_BROTO := 0.2
const DURACAO_BROTO := 6.0
## Só espeta depois de crescido.
const CRESCER := 0.35
const DANO_BROTO := 2.5
const RAIO_BROTO := 0.7

var _tiros := 0
var _brotos := Rastro.new()

var _espera := 0.0


func _init() -> void:
	add_child(_brotos)


func equipar() -> void:
	_brotos.preparar(BROTOS, broto())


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
	_cuidar_dos_brotos(dt)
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
		jogo.horda.atirar(origem + rumo * SAIDA, rumo, RAPIDEZ, dados.dano, 1.1, Principal.SEMENTE, 1 if tem_jeito(1) else 0)


func _cuidar_dos_brotos(dt: float) -> void:
	_brotos.envelhecer(dt)
	var vivos := _brotos.vivas()
	if tem_jeito(3):
		for onde in jogo.quedas:
			if vivos.size() < BROTOS and randf() < CHANCE_DE_BROTO:
				vivos.append(_brotos.deixar(onde, DURACAO_BROTO))
				jogo.sons.tocar("brotar", 1.5)
				jogo.fagulhas.estourar(Vector3(onde.x, 0.1, onde.y), 4, Fagulhas.POEIRA, 2.0, 0.12, 0.35)
	for m in vivos:
		# Murchando, já gastou os espinhos.
		if m.idade < CRESCER or m.resta < 0.4:
			continue
		if jogo.horda.mais_proximo(m.lugar, RAIO_BROTO) == null:
			continue
		jogo.horda.enfumacar(m.lugar, RAIO_BROTO, NIVEIS[nivel].dano * DANO_BROTO, 0.0)
		m.resta = 0.3
		jogo.fagulhas.estourar(Vector3(m.lugar.x, 0.4, m.lugar.y), 9, Fagulhas.VERDES, 4.2, 0.14, 0.4, 8.0, 0.4)


func _direcao_do_tiro() -> Vector2:
	var origem := jogo.jogador.plano()
	if jogo.tiro_automatico:
		var alvo: Variant = jogo.horda.mais_proximo(origem, ALCANCE)
		return Vector2.ZERO if alvo == null else origem.direction_to(alvo)
	if not jogo.controle.atirando:
		return Vector2.ZERO
	return origem.direction_to(jogo.ponto_no_chao(jogo.controle.mira))


## Folhinhas abertas em volta de três espinhos.
static func broto() -> ArrayMesh:
	var m := Malha.new()
	m.disco(0.32, 0.01, 8, Color("5a3a28"))
	Planta.saia(m, 0.1, 0.5, 5, -0.2)
	for i in 3:
		var a := TAU * i / 3.0
		m.vara(Vector3(cos(a) * 0.07, 0, sin(a) * 0.07), Vector3(cos(a) * 0.22, 0.75, sin(a) * 0.22), 0.07, 0.005, 5, Color("e9f7b0"))
	return m.pronta()


static func semente() -> ArrayMesh:
	var m := Malha.new()
	m.caixa(Vector3.ZERO, Vector3(0.17, 0.15, 0.26), Color("d8c08a"))
	m.caixa(Vector3(0, 0.02, -0.02), Vector3(0.18, 0.15, 0.07), Color("7a5a34"))
	return m.pronta()
