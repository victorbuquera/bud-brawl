class_name Arma
extends Node3D
## Base das armas do personagem. Para criar outra, estenda esta classe e
## coloque um ItemArma dela no mapa.

var jogo: Principal


func descricao() -> String:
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


## Evolui e devolve true quando houver nível seguinte.
func evoluir() -> bool:
	return false
