class_name Estilingue
extends Arma

const INTERVALO := 0.28
const RAPIDEZ := 18.0
const DANO := 1.0
const ALCANCE := 11.0
const SAIDA := 0.55

var _espera := 0.0


func descricao() -> String:
	return "Estilingue"


func avancar(dt: float) -> void:
	_espera = maxf(0.0, _espera - dt)
	var direcao := _direcao_do_tiro()
	if direcao == Vector2.ZERO:
		return
	jogo.jogador.mirar(direcao)
	if _espera > 0.0:
		return
	_espera = INTERVALO
	jogo.horda.atirar(jogo.jogador.plano() + direcao * SAIDA, direcao, RAPIDEZ, DANO)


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
