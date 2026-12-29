class_name Arma
extends Node3D
## Base das armas do personagem. Para criar outra, estenda esta classe e
## coloque um ItemArma dela no mapa.

var jogo: Principal
var nivel := 0


func nome() -> String:
	return ""


func icone() -> Texture2D:
	return null


## Último nível, contando a partir de zero.
func maximo() -> int:
	return 4


func descricao() -> String:
	return "%s %d" % [nome(), nivel + 1]


## Uma linha para o cartão de arma nova.
func apresentacao() -> String:
	return ""


## Texto do cartão de evolução; vazio quando a arma já está no máximo.
func proxima_evolucao() -> String:
	return ""


## Malha mostrada enquanto a arma está no chão, esperando ser achada.
func malha_item() -> Mesh:
	return null


func equipar() -> void:
	pass


func desequipar() -> void:
	pass


func avancar(_dt: float) -> void:
	pass


func evoluir() -> void:
	pass


## Leva o aparelho da arma atrás do personagem com atraso, como um bichinho
## solto no ar, em vez de colado nele. Devolve o quanto ainda falta.
func acompanhar(no: Node3D, destino: Vector3, ritmo: float, dt: float) -> Vector3:
	var falta := destino - no.position
	if falta.length() > 6.0:
		no.position = destino
		return Vector3.ZERO
	no.position += falta * (1.0 - exp(-ritmo * dt))
	return destino - no.position


## Descanso do aparelho: boia em volta do personagem, `angulo` radianos para o
## lado de onde ele olha.
func boiar(no: Node3D, angulo: float, altura: float, dt: float) -> Vector3:
	var giro := jogo.jogador.rotation.y + angulo
	var destino := jogo.jogador.position + Vector3(sin(giro), 0, cos(giro)) * 1.15
	destino.y = altura + sin(Time.get_ticks_msec() * 0.002 + angulo * 2.0) * 0.13
	return acompanhar(no, destino, 4.5, dt)


## Balança o aparelho na direção de onde ele vem.
static func inclinar(falta: Vector3, giro: float) -> Vector3:
	var local := falta.rotated(Vector3.UP, -giro)
	return Vector3(clampf(local.z * 0.45, -0.5, 0.5), 0, clampf(-local.x * 0.45, -0.5, 0.5))
