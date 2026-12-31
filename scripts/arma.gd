class_name Arma
extends Node3D
## Base das armas do personagem. Para criar outra, estenda esta classe e
## coloque um ItemArma dela no mapa.

## Nome de cada número da tabela NIVEIS na carta; contagens viram "1 → 2".
const CONTAGENS := {
	"sementes": "Sementes", "mudas": "Mudas", "folhas": "Folhas", "pontas": "Pontas", "nuvens": "Nuvens", "vasos": "Vasos",
	"galhos": "Galhos", "unidades": "Moedores", "saltos": "Alvos", "cortes": "Cortes", "bolinhas": "Bolinhas", "quiques": "Quiques", "jatos": "Jatos", "batidas": "Batidas",
}
const MEDIDAS := {
	"dano": "Dano", "alcance": "Alcance", "raio": "Tamanho", "tamanho": "Tamanho", "orbita": "Distância", "meia_abertura": "Largura",
	"forca": "Empurrão", "recuo": "Empurrão", "rapidez": "Velocidade", "tempo": "Duração", "tontura": "Tontura",
}
## Segundos de espera: quanto menor, mais rápido.
const ESPERAS := { "intervalo": "Rapidez", "recarga": "Rapidez", "cadencia": "Tiro das mudas" }

## Desenho de cada ganho na carta; o que não está aqui é quantidade.
const ICONE_DO_GANHO := {
	"dano": preload("res://icones/ganho_dano.svg"), "alcance": preload("res://icones/ganho_alcance.svg"), "orbita": preload("res://icones/ganho_alcance.svg"),
	"raio": preload("res://icones/ganho_tamanho.svg"), "tamanho": preload("res://icones/ganho_tamanho.svg"), "meia_abertura": preload("res://icones/ganho_tamanho.svg"),
	"forca": preload("res://icones/ganho_empurrao.svg"), "recuo": preload("res://icones/ganho_empurrao.svg"),
	"rapidez": preload("res://icones/ganho_rapidez.svg"), "intervalo": preload("res://icones/ganho_rapidez.svg"), "recarga": preload("res://icones/ganho_rapidez.svg"), "cadencia": preload("res://icones/ganho_rapidez.svg"),
	"tempo": preload("res://icones/ganho_tempo.svg"), "tontura": preload("res://icones/ganho_tempo.svg"),
}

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


## O que o próximo nível melhora, tirado da tabela da arma para a carta não
## prometer nada diferente do que acontece.
func melhora() -> String:
	# Espaço que não quebra: cada ganho fica inteiro na mesma linha.
	return "  · ".join(ganhos().map(func(g: Dictionary) -> String: return ("%s %s" % [g.nome, g.valor]).strip_edges().replace(" ", "\u00a0")))


## Os mesmos ganhos, um a um: `nome`, `valor` e `icone`.
func ganhos() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var niveis: Array = get_script().get_script_constant_map().get("NIVEIS", [])
	if nivel + 1 >= niveis.size():
		return lista
	var antes: Dictionary = niveis[nivel]
	var depois: Dictionary = niveis[nivel + 1]
	for chave: String in depois:
		if chave == "texto" or antes[chave] == depois[chave]:
			continue
		var ganho := { "nome": "Acerta em toda a volta", "valor": "", "icone": ICONE_DO_GANHO.get(chave, preload("res://icones/ganho_mais.svg")) }
		if chave in CONTAGENS:
			ganho.nome = CONTAGENS[chave]
			ganho.valor = "%d → %d" % [antes[chave], depois[chave]]
		elif chave != "meia_abertura" or depois[chave] < PI:
			var razao: float = float(antes[chave]) / depois[chave] if chave in ESPERAS else float(depois[chave]) / antes[chave]
			ganho.nome = ESPERAS.get(chave, MEDIDAS.get(chave, chave))
			ganho.valor = "%+d%%" % roundi((razao - 1.0) * 100.0)
		lista.append(ganho)
	return lista


## Efeito que só existe no último nível, escrito na carta que leva até ele.
func bonus_maximo() -> String:
	return ""


## O jeito novo que a arma ganha ao chegar em `qual`, contando do zero. Vem da
## constante JEITOS dela; vazio quando esse nível só melhora números.
func jeito(qual: int) -> String:
	return get_script().get_script_constant_map().get("JEITOS", {}).get(qual, "")


## A fusão guarda os jeitos da arma que ela era.
func tem_jeito(qual: int) -> bool:
	return nivel >= qual or maximo() == 0


## As fusões, sem níveis, ficam de fora: já são o prêmio.
func no_maximo() -> bool:
	return maximo() > 0 and nivel >= maximo()


## Tiros em roda, para os estouros de nível máximo.
func estourar(onde: Vector2, quantos: int, dano: float, tipo: int, duracao := 0.45) -> void:
	var inicio := randf() * TAU
	for i in quantos:
		var rumo := Vector2.from_angle(inicio + TAU * i / quantos)
		jogo.horda.atirar(onde + rumo * 0.3, rumo, 12.0, dano, duracao, tipo)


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
