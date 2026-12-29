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
## Ouro por flor vendida na cidade: menos que na entrega, que tem horda.
const VENDA := 25.0
## A planta da semente rara já nasce com estas estrelas.
const ESTRELAS_DA_RARA := 2
const OURO_DO_RARO := 60
const AGRADO := 0.1
const AGRADO_MAXIMO := 0.5
const FLORES_DA_TROCA := 2
const TROCAS_DE_PARCEIRO := 3
const LANCHES: Array[String] = ["pastel", "picole"]
const PRECO_LANCHE := 8
const FLORES_DA_SEMENTE := 3
## Quem ouviu o violão começa a partida seguinte com esta vida a mais.
const VIDA_DO_ASTRAL := 20
const PREMIO_FORMIGAS := 15
const TAXA_DA_BLITZ := 10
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
## O que cada vizinho lembra. duelo: "", valendo, ganhou ou perdeu.
var cidade := { "pedido": {}, "atendidos": 0, "troca": {}, "trocas": 0, "duelo": "", "vencidos": 0, "raras": 0, "cavou": false,
	"skate": { "shape": 0, "eixos": 0, "rodas": 0 }, "pintura": 0, "pinturas": 1,
	"vara": 0, "isca": 0, "iscas": [0, 0, 0], "peixes": {}, "raros": 0, "pescados": 0, "peca_trocada": false, "recorde_cesta": 0, "arremessou": false, "aquario": [], "sem_estilingue": false,
	"pastel": 0, "picole": 0, "larica": [], "dicas": [false, false], "nando_quer": -1, "trocou_semente": false,
	"ronda": -1, "blitz": false, "astral": false, "formigas": false }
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


## O cachorro desenterra no máximo uma por partida jogada.
func achar_semente() -> bool:
	if cidade.cavou:
		return false
	cidade.cavou = true
	cidade.raras += 1
	gravar()
	return true


## Vale um plantio de graça de uma híbrida, de preferência uma ainda não cruzada.
func plantar_rara(i: int) -> bool:
	if vasos[i].flor >= 0 or cidade.raras <= 0:
		return false
	var novas := RECEITAS.keys().filter(func(f: int) -> bool: return not liberada(f))
	var flor: int = (RECEITAS.keys() if novas.is_empty() else novas).pick_random()
	cidade.raras -= 1
	vasos[i] = { "flor": flor, "falta": FLORES[flor].tempo, "regado": false, "estrelas": ESTRELAS_DA_RARA }
	marcos.plantou = true
	gravar()
	return true


## Quantas peças o skate já ganhou: é o que faz do Ralado um parceiro.
func parceria() -> int:
	return cidade.skate.values().reduce(func(a: int, b: int) -> int: return a + b, 0)


func falta_parceria(peca: String) -> int:
	var n: int = cidade.skate[peca]
	return 0 if n >= Skate.MAXIMO else maxi(0, Skate.PARCERIA[n] - parceria())


func pode_comprar_peca(peca: String) -> bool:
	var n: int = cidade.skate[peca]
	return n < Skate.MAXIMO and falta_parceria(peca) == 0 and ouro >= Skate.PRECOS[n]


func comprar_peca(peca: String) -> bool:
	if not pode_comprar_peca(peca):
		return false
	_pagar(Skate.PRECOS[cidade.skate[peca]])
	cidade.skate[peca] += 1
	gravar()
	return true


## Primeiro compra todas; depois troca entre elas de graça.
func pintar_skate() -> bool:
	if cidade.pinturas < Skate.PINTURAS.size():
		if not _pagar(Skate.PRECO_PINTURA):
			return false
		cidade.pintura = cidade.pinturas
		cidade.pinturas += 1
	else:
		cidade.pintura = (cidade.pintura + 1) % Skate.PINTURAS.size()
	gravar()
	return true


## A peça mais atrasada do skate, que é a que o Zé arranja; "" se não falta nada.
func peca_do_ze() -> String:
	var pior := ""
	for peca in Skate.PECAS:
		if cidade.skate[peca] < Skate.MAXIMO and (pior == "" or cidade.skate[peca] < cidade.skate[pior]):
			pior = peca
	return pior


## Uma peça por partida; com o skate completo, o Zé paga em ouro.
func pode_trocar_peixe() -> bool:
	return cidade.raros > 0 and (peca_do_ze() == "" or not cidade.peca_trocada)


func trocar_peixe() -> bool:
	if not pode_trocar_peixe():
		return false
	cidade.raros -= 1
	var peca := peca_do_ze()
	if peca == "":
		ouro += OURO_DO_RARO
	else:
		cidade.skate[peca] += 1
		cidade.peca_trocada = true
	gravar()
	return true


func comprar_vara() -> bool:
	if cidade.vara >= Pescaria.PRECO_VARA.size() or not _pagar(Pescaria.PRECO_VARA[cidade.vara]):
		return false
	cidade.vara += 1
	gravar()
	return true


func comprar_iscas(qual: int) -> bool:
	if not _pagar(Pescaria.PRECO_ISCA[qual]):
		return false
	cidade.iscas[qual] += Pescaria.ISCAS_POR_COMPRA
	cidade.isca = qual
	gravar()
	return true


func trocar_isca() -> void:
	for i in range(1, Pescaria.ISCAS.size() + 1):
		var outra: int = (cidade.isca + i) % Pescaria.ISCAS.size()
		if outra == 0 or cidade.iscas[outra] > 0:
			cidade.isca = outra
			gravar()
			return


func gastar_isca() -> void:
	if cidade.isca == 0:
		return
	cidade.iscas[cidade.isca] -= 1
	if cidade.iscas[cidade.isca] <= 0:
		cidade.isca = 0
	gravar()


func pode_pescar() -> bool:
	return cidade.pescados < Pescaria.POR_PARTIDA


## Diz se é a primeira vez que esse peixe aparece.
func pegar_peixe(qual: int) -> bool:
	var dados := Pescaria.PEIXES[qual]
	ouro += dados.ouro
	cidade.raros += mini(dados.raro, 1)
	cidade.pescados += 1
	var novo: bool = not cidade.peixes.has(qual)
	cidade.peixes[qual] = cidade.peixes.get(qual, 0) + 1
	gravar()
	return novo


## Cada espécie já pega pode morar no aquário, uma vez só, sem custo.
func pode_morar(qual: int) -> bool:
	return cidade.peixes.has(qual) and qual not in cidade.aquario


func colocar_no_aquario(qual: int) -> bool:
	if not pode_morar(qual):
		return false
	cidade.aquario.append(qual)
	gravar()
	return true


## Quanto os moradores do aquário somam nesta melhoria.
func do_aquario(chave: String) -> float:
	var soma := 0.0
	for qual: int in cidade.aquario:
		if Pescaria.BONUS[qual].chave == chave:
			soma += Pescaria.BONUS[qual].quanto
	return soma


func texto_do_bonus(qual: int) -> String:
	return Pescaria.BONUS[qual].texto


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
			v.falta = maxf(0.0, v.falta - segundos * (ADIANTO_DA_REGA if v.regado else 1.0) * (1.0 + ADIANTO_DA_LUZ * nivel("quantum") + do_aquario("estufa")))
			v.regado = false
	# Vizinho atendido volta com assunto novo depois de cada partida.
	if cidade.pedido.get("feito", false):
		cidade.pedido = {}
	if cidade.troca.get("feita", false):
		cidade.troca = {}
	cidade.cavou = false
	cidade.pescados = 0
	cidade.arremessou = false
	cidade.peca_trocada = false
	cidade.larica = []
	cidade.dicas = [false, false]
	cidade.nando_quer = -1
	cidade.trocou_semente = false
	cidade.ronda = -1
	cidade.blitz = false
	cidade.astral = false
	cidade.formigas = false
	if cidade.duelo == "valendo":
		cidade.duelo = "ganhou" if segundos >= alvo_do_duelo() else "perdeu"
	gravar()


func visitar() -> void:
	var minhas := range(FLORES.size()).filter(liberada)
	if cidade.pedido.is_empty():
		@warning_ignore("integer_division")
		cidade.pedido = { "flor": minhas.pick_random(), "quantas": mini(5, 2 + cidade.atendidos / 3), "feito": false }
	if cidade.troca.is_empty():
		minhas.shuffle()
		cidade.troca = { "quer": minhas[0], "da": minhas[1], "feita": false }
	if cidade.larica.is_empty():
		cidade.larica = LANCHES.duplicate()
		cidade.larica.shuffle()
	if cidade.nando_quer < 0:
		cidade.nando_quer = minhas.pick_random()
	if cidade.ronda < 0:
		cidade.ronda = randi() % Viatura.RUAS.size()
	gravar()


## Um de cada por vez no bolso.
func comprar_lanche(qual: String) -> bool:
	if cidade[qual] > 0 or not _pagar(PRECO_LANCHE):
		return false
	cidade[qual] = 1
	gravar()
	return true


func pode_dar_lanche(quem: int) -> bool:
	return quem < cidade.larica.size() and not cidade.dicas[quem] and cidade[cidade.larica[quem]] > 0


func dar_lanche(quem: int) -> bool:
	if not pode_dar_lanche(quem):
		return false
	cidade[cidade.larica[quem]] -= 1
	cidade.dicas[quem] = true
	gravar()
	return true


func pode_trocar_semente() -> bool:
	return cidade.nando_quer >= 0 and not cidade.trocou_semente and estoque[cidade.nando_quer] >= FLORES_DA_SEMENTE


func trocar_semente() -> bool:
	if not pode_trocar_semente():
		return false
	_tirar_flores(cidade.nando_quer, FLORES_DA_SEMENTE)
	cidade.raras += 1
	cidade.trocou_semente = true
	gravar()
	return true


func ouvir_violao() -> bool:
	if cidade.astral:
		return false
	cidade.astral = true
	gravar()
	return true


func espantar_formigas() -> int:
	if cidade.formigas:
		return 0
	cidade.formigas = true
	ouro += PREMIO_FORMIGAS
	gravar()
	return PREMIO_FORMIGAS


func pagar_blitz() -> int:
	var taxa := mini(ouro, TAXA_DA_BLITZ)
	ouro -= taxa
	cidade.blitz = true
	gravar()
	return taxa


func agrado() -> float:
	return minf(AGRADO_MAXIMO, AGRADO * cidade.atendidos)


func paga_do_pedido() -> int:
	return roundi(cidade.pedido.quantas * VENDA * FLORES[cidade.pedido.flor].preco * (1.0 + agrado()))


func pode_atender() -> bool:
	return not cidade.pedido.feito and estoque[cidade.pedido.flor] >= cidade.pedido.quantas


func atender() -> bool:
	if not pode_atender():
		return false
	ouro += paga_do_pedido()
	_tirar_flores(cidade.pedido.flor, cidade.pedido.quantas)
	cidade.pedido.feito = true
	cidade.atendidos += 1
	gravar()
	return true


func flores_do_ze() -> int:
	return FLORES_DA_TROCA + int(cidade.trocas >= TROCAS_DE_PARCEIRO)


func pode_trocar() -> bool:
	return not cidade.troca.feita and estoque[cidade.troca.quer] >= FLORES_DA_TROCA


func trocar() -> bool:
	if not pode_trocar():
		return false
	_tirar_flores(cidade.troca.quer, FLORES_DA_TROCA)
	guardar_flores(cidade.troca.da, 2, flores_do_ze())
	cidade.troca.feita = true
	cidade.trocas += 1
	gravar()
	return true


## Segundos que é preciso aguentar; cada vitória aperta mais.
func alvo_do_duelo() -> int:
	return mini(600, 120 + 60 * cidade.vencidos)


func premio_do_duelo() -> int:
	return mini(400, 80 + 40 * cidade.vencidos)


func aceitar_duelo() -> bool:
	if cidade.duelo in ["valendo", "ganhou"]:
		return false
	cidade.duelo = "valendo"
	gravar()
	return true


func receber_duelo() -> bool:
	if cidade.duelo != "ganhou":
		return false
	ouro += premio_do_duelo()
	cidade.duelo = ""
	cidade.vencidos += 1
	gravar()
	return true


## Saem primeiro as de menos estrelas: as boas ficam para as entregas.
func _tirar_flores(flor: int, numero: int) -> void:
	for estrelas in range(1, ESTRELAS + 1):
		var vao := mini(numero, quantas(flor, estrelas))
		guardar_flores(flor, estrelas, -vao)
		numero -= vao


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


func cruzar(flor: int) -> bool:
	if not pode_cruzar(flor):
		return false
	for pai: int in RECEITAS[flor].pais:
		_tirar_flores(pai, 1)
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
	c.set_value("cidade", "vizinhos", cidade)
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
	var lembram: Dictionary = c.get_value("cidade", "vizinhos", {})
	for chave: String in cidade:
		if typeof(lembram.get(chave)) == typeof(cidade[chave]):
			cidade[chave] = lembram[chave]
	cidade.raras = maxi(0, cidade.raras)
	var guardado_skate: Dictionary = cidade.skate
	cidade.skate = {}
	for peca in Skate.PECAS:
		cidade.skate[peca] = clampi(int(guardado_skate.get(peca, 0)), 0, Skate.MAXIMO)
	cidade.pinturas = clampi(cidade.pinturas, 1, Skate.PINTURAS.size())
	cidade.pintura = clampi(cidade.pintura, 0, cidade.pinturas - 1)
	cidade.vara = clampi(cidade.vara, 0, Pescaria.PRECO_VARA.size())
	cidade.raros = maxi(0, cidade.raros)
	if cidade.larica.size() != 2 or not cidade.larica.all(func(q: Variant) -> bool: return q in LANCHES):
		cidade.larica = []
	if cidade.dicas.size() != 2:
		cidade.dicas = [false, false]
	if cidade.nando_quer not in Flor.values():
		cidade.nando_quer = -1
	for qual: Variant in cidade.peixes.keys():
		if not qual is int or qual < 0 or qual >= Pescaria.PEIXES.size():
			cidade.peixes.erase(qual)
	var moram := []
	for qual: Variant in cidade.aquario:
		if cidade.peixes.has(qual) and qual not in moram:
			moram.append(qual)
	cidade.aquario = moram
	if cidade.iscas.size() != Pescaria.ISCAS.size():
		cidade.iscas = [0, 0, 0]
	cidade.isca = clampi(cidade.isca, 0, Pescaria.ISCAS.size() - 1)
	if cidade.iscas[cidade.isca] <= 0:
		cidade.isca = 0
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


## Guarda o recorde; só a primeira rodada depois de cada partida paga.
func fechar_basquete(pontos: int, premio: int) -> int:
	cidade.recorde_cesta = maxi(cidade.recorde_cesta, pontos)
	var ganho := 0 if cidade.arremessou else premio
	cidade.arremessou = cidade.arremessou or ganho > 0
	ouro += ganho
	gravar()
	return ganho
