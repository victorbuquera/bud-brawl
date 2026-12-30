class_name Arquivo
extends RefCounted
## Lê e grava os arquivos do jogador. Só entram dados: `ConfigFile.load()` também
## aceita objetos, e um jogo salvo baixado de um estranho rodaria código ao abrir.
## Nunca use `load()` do ConfigFile, `str_to_var()` nem `load()` em arquivo de `user://`.

## Gravação ainda não terminada, a gravação anterior e o que não deu para ler.
const NOVO := ".novo"
const COPIA := ".copia"
const ESTRAGADO := ".estragado"
const TAMANHO := 1000000
const FUNDO := 32
const PECA := "\\G\\s*+(&?\"(?:[^\"\\\\]++|\\\\.)*+\"|-?\\d+(?:\\.\\d+)?(?:[eE][+-]?\\d+)?|Array\\[\\w+\\]\\(|(?:true|false|null)\\b|[\\[\\]{}(),:])"

static var _peca := RegEx.create_from_string("(?s)" + PECA)
static var _secao := RegEx.create_from_string("\\G\\s*+\\[(\\w+)\\]")
static var _chave := RegEx.create_from_string("\\G\\s*+(\\w+)=")

var _texto := ""
var _onde := 0
var _falhou := false


## Só lê. Vazio quando não há arquivo ou nada se aproveita. A cópia só vale se o
## arquivo existe: apagar o arquivo é começar de novo.
static func ler(caminho: String) -> ConfigFile:
	for nome in _candidatos(caminho):
		var c := _abrir(nome)
		if c != null:
			return c
	return ConfigFile.new()


## Põe a cópia no lugar do arquivo estragado, que fica guardado ao lado.
static func recuperar(caminho: String) -> void:
	if _abrir(caminho) != null:
		return
	var candidatos := _candidatos(caminho)
	if FileAccess.file_exists(caminho):
		push_warning("Arquivo estragado: %s" % caminho)
		if DirAccess.rename_absolute(caminho, caminho + ESTRAGADO) != OK:
			return
	for nome in candidatos:
		if _abrir(nome) != null:
			DirAccess.copy_absolute(nome, caminho)
			return


## O arquivo bom só sai do lugar depois que o novo está inteiro no disco.
static func gravar(c: ConfigFile, caminho: String) -> Error:
	var texto := c.encode_to_text()
	if interpretar(texto) == null:
		return ERR_INVALID_DATA
	var f := FileAccess.open(caminho + NOVO, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(texto)
	f.close()
	if FileAccess.get_file_as_string(caminho + NOVO) != texto:
		return ERR_FILE_CORRUPT
	if FileAccess.file_exists(caminho):
		DirAccess.copy_absolute(caminho, caminho + COPIA)
	return DirAccess.rename_absolute(caminho + NOVO, caminho)


## O que está guardado, se for do mesmo tipo do padrão; senão, o padrão.
static func valor(c: ConfigFile, secao: String, chave: String, padrao: Variant) -> Variant:
	var lido: Variant = c.get_value(secao, chave, padrao)
	return lido if typeof(lido) == typeof(padrao) else padrao


## Nulo se houver qualquer coisa além de número, texto, sim ou não, lista e dicionário.
static func interpretar(texto: String) -> ConfigFile:
	if texto.length() > TAMANHO:
		return null
	var l := Arquivo.new()
	l._texto = texto
	var c := ConfigFile.new()
	var secao := ""
	while l._texto.substr(l._onde).strip_edges() != "":
		var m := _secao.search(texto, l._onde)
		if m != null:
			secao = m.get_string(1)
			l._onde = m.get_end()
			continue
		m = _chave.search(texto, l._onde)
		if m == null or secao == "":
			return null
		l._onde = m.get_end()
		var lido: Variant = l._valor(l._proxima(), 0)
		if l._falhou:
			return null
		c.set_value(secao, m.get_string(1), lido)
	return c


static func _candidatos(caminho: String) -> Array[String]:
	var nomes: Array[String] = [caminho, caminho + NOVO]
	if FileAccess.file_exists(caminho):
		nomes.append(caminho + COPIA)
	return nomes


static func _abrir(nome: String) -> ConfigFile:
	if not FileAccess.file_exists(nome):
		return null
	var f := FileAccess.open(nome, FileAccess.READ)
	if f == null or f.get_length() == 0 or f.get_length() > TAMANHO:
		return null
	return interpretar(f.get_as_text())


func _proxima() -> String:
	var m := _peca.search(_texto, _onde)
	if m == null:
		_falhou = true
		return ""
	_onde = m.get_end()
	return m.get_string(1)


func _valor(p: String, fundo: int) -> Variant:
	if _falhou or fundo > FUNDO:
		_falhou = true
		return null
	match p:
		"true": return true
		"false": return false
		"null": return null
		"[": return _lista(fundo)
		"{": return _dicionario(fundo)
	if p.begins_with("Array["):
		if _proxima() != "[":
			_falhou = true
			return null
		var lista := _lista(fundo)
		_falhou = _falhou or _proxima() != ")"
		return lista
	if p.begins_with("&"):
		return StringName(_limpo(p.substr(1)))
	if p.begins_with("\""):
		return _limpo(p)
	if p.is_valid_int():
		return p.to_int()
	if p.is_valid_float():
		return p.to_float()
	_falhou = true
	return null


func _lista(fundo: int) -> Array:
	var lista := []
	var p := _proxima()
	if p == "]":
		return lista
	while not _falhou:
		lista.append(_valor(p, fundo + 1))
		p = _proxima()
		if p == "]":
			break
		_falhou = _falhou or p != ","
		p = _proxima()
	return lista


func _dicionario(fundo: int) -> Dictionary:
	var d := {}
	var p := _proxima()
	if p == "}":
		return d
	while not _falhou:
		var chave: Variant = _valor(p, fundo + 1)
		_falhou = _falhou or _proxima() != ":"
		if _falhou:
			break
		d[chave] = _valor(_proxima(), fundo + 1)
		p = _proxima()
		if p == "}":
			break
		_falhou = _falhou or p != ","
		p = _proxima()
	return d


## O Godot só protege a barra e as aspas ao gravar um texto.
static func _limpo(p: String) -> String:
	return p.substr(1, p.length() - 2).replace("\\\\", "\u0001").replace("\\\"", "\"").replace("\u0001", "\\")
