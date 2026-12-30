class_name Saves
extends RefCounted
## Três jogos guardados, cada um no seu arquivo. O primeiro é o de sempre, então
## quem já jogava continua de onde parou. Começar outro não mexe nos demais.

const QUANTOS := 3
const PASTA := "user://"

## O teste troca a pasta para não encostar no progresso de verdade.
static var pasta := PASTA


static func caminho(qual: int) -> String:
	return pasta + ("progresso.cfg" if qual == 0 else "progresso_%d.cfg" % (qual + 1))


static func atual() -> int:
	return clampi(Arquivo.valor(Arquivo.ler(pasta + "saves.cfg"), "saves", "atual", 0), 0, QUANTOS - 1)


static func escolher(qual: int) -> bool:
	var c := ConfigFile.new()
	c.set_value("saves", "atual", clampi(qual, 0, QUANTOS - 1))
	return Arquivo.gravar(c, pasta + "saves.cfg") == OK


## O que mostrar na lista; vazio quando não há jogo ali. Só lê: abrir com
## `Progresso.new()` pagaria a partida interrompida.
static func resumo(qual: int) -> Dictionary:
	var c := Arquivo.ler(caminho(qual))
	if c.get_sections().is_empty():
		return {}
	var predio: Dictionary = Arquivo.valor(c, "predio", "dados", {})
	var quando := Time.get_datetime_dict_from_unix_time(FileAccess.get_modified_time(caminho(qual)) + int(Time.get_time_zone_from_system().bias) * 60)
	return { "nome": str(predio.get("nome_loja", "Dispensário do Bud")), "andares": int(predio.get("andares", 1)),
		"ouro": Arquivo.valor(c, "loja", "ouro", 0), "quando": "%02d/%02d às %02d:%02d" % [quando.day, quando.month, quando.hour, quando.minute] }


## Tira da lista, mas guarda uma cópia ao lado do arquivo. O jogo aberto não se apaga.
static func apagar(qual: int) -> bool:
	if qual == atual() or not FileAccess.file_exists(caminho(qual)):
		return false
	var copia := caminho(qual) + ".apagado"
	DirAccess.remove_absolute(copia)
	# Senão o jogo apagado voltaria por elas.
	for sobra: String in [Arquivo.NOVO, Arquivo.COPIA]:
		DirAccess.remove_absolute(caminho(qual) + sobra)
	return DirAccess.rename_absolute(caminho(qual), copia) == OK
