class_name Progresso
extends RefCounted
## O que fica de uma partida para a outra: ouro, melhorias, estufa e estoque.

enum Flor { CASA, INDICA, SATIVA }

const ARQUIVO := "user://progresso.cfg"
const COLHEITA := 3
const VASOS_INICIAIS := 2
const ADIANTO_DA_REGA := 1.6
const ADIANTO_DA_LUZ := 0.15
const FLORES: Array[Dictionary] = [
	{ "nome": "Flor da casa", "custo": 0, "tempo": 60.0, "preco": 1.5 },
	{ "nome": "Indica", "custo": 40, "tempo": 120.0, "preco": 2.0 },
	{ "nome": "Sativa", "custo": 40, "tempo": 120.0, "preco": 2.0 },
]
const MELHORIAS: Array[Dictionary] = [
	{ "chave": "vida", "nome": "Café da manhã", "texto": "+10 de vida máxima", "custo": 60, "maximo": 5 },
	{ "chave": "dano", "nome": "Muque", "texto": "+5% de dano em tudo", "custo": 80, "maximo": 5 },
	{ "chave": "passo", "nome": "Tênis novo", "texto": "Anda 3% mais rápido", "custo": 60, "maximo": 5 },
	{ "chave": "esquiva", "nome": "Cadarço firme", "texto": "Esquiva recarrega 8% antes", "custo": 60, "maximo": 5 },
	{ "chave": "entrega", "nome": "Freguesia fiel", "texto": "+15% de ouro por entrega", "custo": 80, "maximo": 5 },
	{ "chave": "vaso", "nome": "Mais um vaso", "texto": "Outra planta na estufa", "custo": 120, "maximo": 3 },
	{ "chave": "chance", "nome": "Segunda chance", "texto": "Levanta uma vez por partida", "custo": 500, "maximo": 1 },
	{ "chave": "quantum", "nome": "Quantum Board", "texto": "Estufa 15% mais rápida e arma na rua", "custo": 150, "maximo": 5 },
]

var ouro := 0
var niveis := {}
var estoque: Array[int] = [0, 0, 0]
## Cada vaso: { flor, falta, regado }; flor -1 é vaso vazio.
var vasos: Array[Dictionary] = []
## Vazio não grava nada: os testes não podem mexer no progresso de verdade.
var _arquivo := ""


func _init(arquivo := "") -> void:
	_arquivo = arquivo
	_ler()
	_completar_vasos()


func nivel(chave: String) -> int:
	return niveis.get(chave, 0)


func custo(melhoria: Dictionary) -> int:
	return melhoria.custo * (nivel(melhoria.chave) + 1)


func comprar(melhoria: Dictionary) -> bool:
	if nivel(melhoria.chave) >= melhoria.maximo or not _pagar(custo(melhoria)):
		return false
	niveis[melhoria.chave] = nivel(melhoria.chave) + 1
	_completar_vasos()
	gravar()
	return true


func plantar(i: int, flor: Flor) -> bool:
	if vasos[i].flor >= 0 or not _pagar(FLORES[flor].custo):
		return false
	vasos[i] = { "flor": flor, "falta": FLORES[flor].tempo, "regado": false }
	gravar()
	return true


func regar(i: int) -> bool:
	if vasos[i].flor < 0 or vasos[i].regado or pronta(i):
		return false
	vasos[i].regado = true
	gravar()
	return true


func pronta(i: int) -> bool:
	return vasos[i].flor >= 0 and vasos[i].falta <= 0.0


func crescida(i: int) -> float:
	return 0.0 if vasos[i].flor < 0 else 1.0 - vasos[i].falta / FLORES[vasos[i].flor].tempo


func colher(i: int) -> bool:
	if not pronta(i):
		return false
	estoque[vasos[i].flor] += COLHEITA
	vasos[i] = _vazio()
	gravar()
	return true


## As plantas crescem com o tempo jogado, não com o relógio do aparelho.
func fechar_partida(ganho: int, segundos: float) -> void:
	ouro += ganho
	for v in vasos:
		if v.flor >= 0:
			v.falta = maxf(0.0, v.falta - segundos * (ADIANTO_DA_REGA if v.regado else 1.0) * (1.0 + ADIANTO_DA_LUZ * nivel("quantum")))
			v.regado = false
	gravar()


func guardar(ganho: int) -> void:
	ouro += ganho
	gravar()


## Uma das flores em estoque, ou -1.
func sortear_flor() -> int:
	var tem := []
	for flor in estoque.size():
		if estoque[flor] > 0:
			tem.append(flor)
	return -1 if tem.is_empty() else tem.pick_random()


func entregar_flor(flor: Flor) -> void:
	estoque[flor] = maxi(0, estoque[flor] - 1)
	gravar()


func comecou() -> bool:
	return ouro > 0 or not niveis.is_empty() or estoque.max() > 0 or vasos.any(func(v: Dictionary) -> bool: return v.flor >= 0)


func gravar() -> void:
	if _arquivo == "":
		return
	var c := ConfigFile.new()
	c.set_value("loja", "ouro", ouro)
	c.set_value("loja", "niveis", niveis)
	c.set_value("estufa", "estoque", estoque)
	c.set_value("estufa", "vasos", vasos)
	var erro := c.save(_arquivo)
	if erro != OK:
		push_error("Não deu para gravar o progresso: %s" % error_string(erro))


func _ler() -> void:
	var c := ConfigFile.new()
	if _arquivo == "" or c.load(_arquivo) != OK:
		return
	ouro = maxi(0, int(c.get_value("loja", "ouro", 0)))
	var lidos: Dictionary = c.get_value("loja", "niveis", {})
	for m in MELHORIAS:
		if lidos.has(m.chave):
			niveis[m.chave] = clampi(int(lidos[m.chave]), 0, m.maximo)
	var guardado: Array = c.get_value("estufa", "estoque", [])
	for flor in mini(guardado.size(), estoque.size()):
		estoque[flor] = maxi(0, int(guardado[flor]))
	for v: Dictionary in c.get_value("estufa", "vasos", []):
		var flor := int(v.get("flor", -1))
		vasos.append({ "flor": flor, "falta": float(v.get("falta", 0.0)), "regado": bool(v.get("regado", false)) } if flor in Flor.values() else _vazio())


func _pagar(quanto: int) -> bool:
	if ouro < quanto:
		return false
	ouro -= quanto
	return true


func _completar_vasos() -> void:
	while vasos.size() < VASOS_INICIAIS + nivel("vaso"):
		vasos.append(_vazio())


static func _vazio() -> Dictionary:
	return { "flor": -1, "falta": 0.0, "regado": false }
