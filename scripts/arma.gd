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
