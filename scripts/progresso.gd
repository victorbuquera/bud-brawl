class_name Progresso
extends RefCounted
## O que fica de uma partida para a outra: ouro, melhorias, estufa e estoque.

enum Flor { CASA, INDICA, SATIVA, MEIO_A_MEIO, COLO_DE_VO, PUXA_PAPO }

const ARQUIVO := "user://progresso.cfg"
const COLHEITA := 3
const VASOS_INICIAIS := 2
const ESTRELAS := 3
## Ouro da entrega e duração do poder, por estrela da flor.
const PAGA: Array[float] = [1.0, 1.5, 2.0]
const DURA: Array[float] = [1.0, 1.35, 1.7]
const ADIANTO_DA_REGA := 1.6
const ADIANTO_DA_LUZ := 0.15
const FLORES: Array[Dictionary] = [
	{ "nome": "Flor da casa", "custo": 0, "tempo": 60.0, "preco": 1.5 },
	{ "nome": "Indica", "custo": 40, "tempo": 120.0, "preco": 2.0 },
	{ "nome": "Sativa", "custo": 40, "tempo": 120.0, "preco": 2.0 },
	{ "nome": "Meio a Meio", "custo": 70, "tempo": 150.0, "preco": 2.5 },
	{ "nome": "Colo de Vó", "custo": 60, "tempo": 150.0, "preco": 2.25 },
	{ "nome": "Puxa-Papo", "custo": 60, "tempo": 150.0, "preco": 2.25 },
]
## Cruzar gasta uma flor de cada e libera a semente para sempre.
const RECEITAS := {
	Flor.MEIO_A_MEIO: { "pais": [Flor.INDICA, Flor.SATIVA], "efeito": "Na entrega: resistência e velocidade" },
	Flor.COLO_DE_VO: { "pais": [Flor.CASA, Flor.INDICA], "efeito": "Na entrega: cura e resistência" },
	Flor.PUXA_PAPO: { "pais": [Flor.CASA, Flor.SATIVA], "efeito": "Na entrega: velocidade e ímã" },
}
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
## Quantas flores de cada tipo e, em `_finas`, quantas de cada estrela.
var estoque: Array[int] = [0, 0, 0, 0, 0, 0]
var _finas: Array[Array] = [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]]
var hibridas: Array[int] = []
## O que já se fez pela primeira vez: partida, plantou, cuidou, exposicao.
## É o que vai abrindo a estufa aos poucos.
var marcos := {}
## Cada vaso: { flor, falta, regado, estrelas }; flor -1 é vaso vazio.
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
	if vasos[i].flor >= 0 or not liberada(flor) or not _pagar(FLORES[flor].custo):
		return false
	vasos[i] = { "flor": flor, "falta": FLORES[flor].tempo, "regado": false, "estrelas": 1 }
	marcos.plantou = true
	gravar()
	return true


func pode_cuidar(i: int) -> bool:
	return vasos[i].flor >= 0 and not vasos[i].regado and not pronta(i)


## Vale o melhor cuidado que a planta já teve.
func cuidar(i: int, estrelas: int) -> bool:
	if not pode_cuidar(i):
		return false
	vasos[i].regado = true
	marcos.cuidou = true
	vasos[i].estrelas = maxi(vasos[i].estrelas, estrelas)
	gravar()
	return true


func pronta(i: int) -> bool:
	return vasos[i].flor >= 0 and vasos[i].falta <= 0.0


func crescida(i: int) -> float:
	return 0.0 if vasos[i].flor < 0 else 1.0 - vasos[i].falta / FLORES[vasos[i].flor].tempo


func colher(i: int) -> bool:
	if not pronta(i):
		return false
	guardar_flores(vasos[i].flor, vasos[i].estrelas, COLHEITA)
	if vasos[i].estrelas == ESTRELAS:
		marcos.exposicao = true
	vasos[i] = _vazio()
	gravar()
	return true


## As plantas crescem com o tempo jogado, não com o relógio do aparelho.
func fechar_partida(ganho: int, segundos: float) -> void:
	marcos.partida = true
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


func guardar_flores(flor: Flor, estrelas: int, quantas: int) -> void:
	estoque[flor] += quantas
	if estrelas > 1:
		_finas[flor][estrelas - 2] += quantas


## Quantas flores deste tipo têm exatamente estas estrelas.
func quantas(flor: Flor, estrelas: int) -> int:
	return _finas[flor][estrelas - 2] if estrelas > 1 else estoque[flor] - _finas[flor][0] - _finas[flor][1]


func estufa_aberta() -> bool:
	return marcos.has("partida")


func sabe_cruzar() -> bool:
	return marcos.has("exposicao")


func liberada(flor: int) -> bool:
	return not RECEITAS.has(flor) or flor in hibridas


func pode_cruzar(flor: int) -> bool:
	return sabe_cruzar() and not liberada(flor) and RECEITAS[flor].pais.all(func(pai: int) -> bool: return estoque[pai] > 0)


## Usa as flores com menos estrelas: as boas ficam para as entregas.
func cruzar(flor: int) -> bool:
	if not pode_cruzar(flor):
		return false
	for pai: int in RECEITAS[flor].pais:
		for estrelas in range(1, ESTRELAS + 1):
			if quantas(pai, estrelas) > 0:
				guardar_flores(pai, estrelas, -1)
				break
	hibridas.append(flor)
	gravar()
	return true


func melhor(flor: Flor) -> int:
	for estrelas in range(ESTRELAS, 1, -1):
		if quantas(flor, estrelas) > 0:
			return estrelas
	return 1


func entregar_flor(flor: Flor, estrelas := 1) -> void:
	if quantas(flor, estrelas) > 0:
		guardar_flores(flor, estrelas, -1)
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
	c.set_value("estufa", "finas", _finas)
	c.set_value("estufa", "vasos", vasos)
	c.set_value("estufa", "hibridas", hibridas)
	c.set_value("estufa", "marcos", marcos)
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
	var finas: Array = c.get_value("estufa", "finas", [])
	for flor in mini(finas.size(), _finas.size()):
		var sobra := estoque[flor]
		for i in [1, 0]:
			_finas[flor][i] = clampi(int(finas[flor][i]), 0, sobra)
			sobra -= _finas[flor][i]
	for v: Dictionary in c.get_value("estufa", "vasos", []):
		var flor := int(v.get("flor", -1))
		vasos.append({ "flor": flor, "falta": float(v.get("falta", 0.0)), "regado": bool(v.get("regado", false)), "estrelas": clampi(int(v.get("estrelas", 1)), 1, ESTRELAS) } if flor in Flor.values() else _vazio())
	for flor in c.get_value("estufa", "hibridas", []):
		if RECEITAS.has(int(flor)) and int(flor) not in hibridas:
			hibridas.append(int(flor))
	if c.has_section_key("estufa", "marcos"):
		marcos = c.get_value("estufa", "marcos")
	else:
		# Progresso de antes dos marcos: quem já jogava não perde a estufa.
		if comecou():
			marcos.partida = true
		if range(estoque.size()).any(func(flor: int) -> bool: return quantas(flor, ESTRELAS) > 0):
			marcos.exposicao = true


func _pagar(quanto: int) -> bool:
	if ouro < quanto:
		return false
	ouro -= quanto
	return true


func _completar_vasos() -> void:
	while vasos.size() < VASOS_INICIAIS + nivel("vaso"):
		vasos.append(_vazio())


static func _vazio() -> Dictionary:
	return { "flor": -1, "falta": 0.0, "regado": false, "estrelas": 1 }
