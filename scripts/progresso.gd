class_name Progresso
extends RefCounted
## O que fica de uma partida para a outra: ouro, melhorias, estufa e estoque.

enum Flor { CASA, INDICA, SATIVA, MEIO_A_MEIO, COLO_DE_VO, PUXA_PAPO, ROXA, GEADA, HERANCA }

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
	{ "nome": "Roxinha", "custo": 120, "tempo": 240.0, "preco": 3.0 },
	{ "nome": "Geada", "custo": 100, "tempo": 210.0, "preco": 2.75 },
	{ "nome": "Herança", "custo": 150, "tempo": 270.0, "preco": 3.5 },
]
## Daqui para cima são as do prédio, que os vizinhos não pedem.
const COMUNS := 6
const DO_FRIO: Array[int] = [Flor.ROXA, Flor.GEADA]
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
const PRECO_CAFE := 5
## Ajudar no temporal: uma vez de cada jeito por partida jogada.
const PAGA_DO_TEMPORAL := 20
const FLORES_DA_SEMENTE := 3
## Quem ouviu o violão começa a partida seguinte com esta vida a mais.
const VIDA_DO_ASTRAL := 20
const PREMIO_FORMIGAS := 15
const TAXA_DA_BLITZ := 10
## O olho vermelho vai de 0 a 1: quanto sobe cada baseado inteiro e em quantos
## segundos de cidade o vermelho todo some.
const OLHO_POR_FUMADA := 0.35
const OLHO_SOME_EM := 150.0
## Daqui para cima a polícia percebe.
const OLHO_NA_CARA := 0.3
## O que a taxa sobe com o olho todo vermelho, e quanto ela é de óculos escuros.
const TAXA_DO_OLHO := 15
const TAXA_DE_OCULOS := 5
## Com a melhoria no máximo, uma a cada tantas entregas e colheitas vale o dobro.
const DOBRA_A_CADA := 4
const MELHORIAS: Array[Dictionary] = [
	{ "chave": "vida", "nome": "Café da manhã", "texto": "+10 de vida máxima", "especial": "Subir de nível cura 10 de vida", "custo": 60, "maximo": 5 },
	{ "chave": "dano", "nome": "Muque", "texto": "+5% de dano em tudo", "especial": "A cada 100 abates, uma pancada no chão", "custo": 80, "maximo": 5 },
	{ "chave": "passo", "nome": "Tênis novo", "texto": "Anda 3% mais rápido", "especial": "3 s sem parar: 10% mais rápido", "custo": 60, "maximo": 5 },
	{ "chave": "esquiva", "nome": "Cadarço firme", "texto": "Libera a esquiva e a melhora", "especial": "Duas esquivas seguidas", "custo": 200, "maximo": 5 },
	{ "chave": "entrega", "nome": "Freguesia fiel", "texto": "+15% de ouro por entrega", "especial": "A cada 4 entregas, uma em dobro", "custo": 80, "maximo": 5 },
	{ "chave": "vaso", "nome": "Mais um vaso", "texto": "Outra planta na estufa", "especial": "A cada 4 colheitas, uma em dobro", "custo": 120, "maximo": 3 },
	{ "chave": "chance", "nome": "Segunda chance", "texto": "Levanta uma vez por partida", "custo": 500, "maximo": 1 },
	{ "chave": "quantum", "nome": "Quantum Board", "texto": "Estufa 15% mais rápida e arma na rua", "especial": "A arma começa no nível 2", "custo": 150, "maximo": 5 },
	{ "chave": "troca", "nome": "Carta na manga", "texto": "+1 troca de cartas por partida", "especial": "Trocar traz evolução de arma", "custo": 150, "maximo": 4 },
]

var ouro := 0
## Modo de desenvolvedor: as duas moedas sem fim. Não é gravado: fechar o jogo desliga.
const SEM_FIM := 999999999
var sem_fim := false
var _ouro_guardado := 0
var _colheita_guardada := 0
var niveis := {}
## Quantas flores de cada tipo e, em `_finas`, quantas de cada estrela.
var estoque: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var _finas: Array[Array] = [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]]
var hibridas: Array[int] = []
## O que já se fez pela primeira vez: partida, plantou, cuidou, exposicao.
## É o que vai abrindo a estufa aos poucos.
var marcos := {}
## O que cada vizinho lembra. duelo: "", valendo, ganhou ou perdeu.
## ordem: 1 depois que o Mestre da Brisa escolheu o Bud.
var cidade := { "pedido": {}, "atendidos": 0, "troca": {}, "trocas": 0, "duelo": "", "vencidos": 0, "raras": 0, "cavou": false,
	"skate": { "shape": 0, "eixos": 0, "rodas": 0 }, "pintura": 0, "pinturas": 1,
	"vara": 0, "isca": 0, "iscas": [0, 0, 0], "peixes": {}, "raros": 0, "pescados": 0, "peca_trocada": false, "recorde_cesta": 0, "recorde_balanco": 0, "recorde_amarelinha": 0, "recorde_gangorra": 0, "ordem": 0, "arremessou": false, "aquario": [], "sem_estilingue": false,
	"pastel": 0, "picole": 0, "larica": [], "dicas": [false, false], "nando_quer": -1, "trocou_semente": false,
	"ronda": -1, "blitz": false, "astral": false, "formigas": false, "pecas_catadas": false, "baldes_postos": false, "amigos": Amigos.conferir(null),
	"olho": 0.0, "flagrado": false, "oculos": 0, "estilo": 0, "de_oculos": false,
	"celular": Highphone.conferir(null), "salvos": {} }
## O prédio. `colheita` é a moeda das árvores, guardada até quando se perde.
## vitrine e precos têm uma casa por vaga; extratos, uma lista por tipo de `Extracao`; codigo é o do cadeado, já sorteado.
var predio := { "andares": 1, "colheita": 0, "arvore": {}, "vitrine": [-1, -1, -1], "precos": [1, 1, 1],
	"escondido": false, "cochilou": false, "vistoria": false, "recados": [], "festa": {},
	"extratos": [[0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0]],
	"bilhete": false, "pistas": [false, false, false], "codigo": [], "cofre": false,
	"pecas": [false, false, false, false], "antena": false, "quem": 0,
	"nome_loja": Predio.NOME_DA_LOJA, "nome_cachorro": Predio.NOME_DO_CACHORRO }
## Cada vaso: { flor, falta, regado, estrelas, sala }; flor -1 é vaso vazio.
var vasos: Array[Dictionary] = []
## A partida em andamento, anotada quando o jogo vai para segundo plano:
## { ganho, segundos, colhido, entregas }. Só é paga se o jogo for fechado antes do fim.
var _em_andamento := {}
## Vazio não grava nada: os testes não podem mexer no progresso de verdade.
var _arquivo := ""


func _init(arquivo := "") -> void:
	_arquivo = arquivo
	_ler()
	if predio.codigo.size() != Predio.PISTAS.size():
		predio.codigo = range(Predio.PISTAS.size()).map(func(_i: int) -> int: return randi_range(1, 9))
	_completar_vasos()
	_pagar_interrompida()


func nivel(chave: String) -> int:
	return niveis.get(chave, 0)


## O último nível de cada melhoria traz um efeito especial, o `especial` da tabela.
func no_maximo(chave: String) -> bool:
	for m in MELHORIAS:
		if m.chave == chave:
			return nivel(chave) >= m.maximo
	return false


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
	if vasos[i].flor >= 0 or not liberada(flor) or not nasce_em(flor, sala_de(i)) or not _pagar(FLORES[flor].custo):
		return false
	vasos[i] = { "flor": flor, "falta": FLORES[flor].tempo, "regado": false, "estrelas": 1, "sala": sala_de(i) }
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
	if vasos[i].flor >= 0 or cidade.raras <= 0 or sala_de(i) == Predio.Sala.FRIA:
		return false
	var novas := RECEITAS.keys().filter(func(f: int) -> bool: return not liberada(f))
	var flor: int = (RECEITAS.keys() if novas.is_empty() else novas).pick_random()
	cidade.raras -= 1
	vasos[i] = { "flor": flor, "falta": FLORES[flor].tempo, "regado": false, "estrelas": ESTRELAS_DA_RARA, "sala": sala_de(i) }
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
	anotar("peixe")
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


## Quantas flores a próxima colheita dá.
func rende() -> int:
	return COLHEITA * (2 if no_maximo("vaso") and marcos.get("colheitas", 0) % DOBRA_A_CADA == DOBRA_A_CADA - 1 else 1)


func colher(i: int) -> bool:
	if not pronta(i):
		return false
	guardar_flores(vasos[i].flor, vasos[i].estrelas, rende())
	marcos.colheitas = marcos.get("colheitas", 0) + 1
	if vasos[i].estrelas == ESTRELAS:
		marcos.exposicao = true
	vasos[i] = _vazio(sala_de(i))
	gravar()
	return true


## As plantas crescem com o tempo jogado, não com o relógio do aparelho.
## Devolve a parte da colheita que ficou guardada para as árvores do prédio.
func fechar_partida(ganho: int, segundos: float, colhido := 0, entregas := 0) -> int:
	_em_andamento = {}
	marcos.partida = true
	ouro += ganho
	var guardou := roundi((colhido * Predio.PARTE_DA_COLHEITA + entregas * (Predio.COLHEITA_POR_ENTREGA + arvore("fama"))) * (1.0 + 0.1 * arvore("guardado")))
	predio.colheita += guardou
	_movimento_da_loja(segundos)
	for v in vasos:
		if v.flor >= 0:
			v.falta = maxf(0.0, v.falta - segundos * (ADIANTO_DA_REGA if v.regado else 1.0) * (Predio.NO_SOL if v.get("sala", 0) == Predio.Sala.SOL else 1.0) * (1.0 + ADIANTO_DA_LUZ * nivel("quantum") + 0.1 * arvore("calor") + do_aquario("estufa")))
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
	cidade.pecas_catadas = false
	cidade.baldes_postos = false
	cidade.olho = 0.0
	for quem in Amigos.GENTE.size():
		var antes := missao_pronta(quem)
		var m := missao(quem)
		if m.get("tipo") == "entrega":
			anotar("entrega", -1, entregas)
		elif m.get("tipo") == "aguentar" and segundos >= m.segundos:
			anotar("aguentar")
		if missao_pronta(quem) and not antes:
			predio.recados.append("Missão pronta: %s espera por você na cidade" % Amigos.GENTE[quem].nome)
		amigo(quem).descansa = false
	if cidade.duelo == "valendo":
		cidade.duelo = "ganhou" if segundos >= alvo_do_duelo() else "perdeu"
	gravar()
	return guardou


## Cada anotação troca a anterior, com os mesmos números que iriam para `fechar_partida()`.
func anotar_partida(ganho: int, segundos: float, colhido: int, entregas: int) -> void:
	_em_andamento = { "ganho": ganho, "segundos": segundos, "colhido": colhido, "entregas": entregas }
	gravar()


## Anotação ainda no arquivo ao abrir: o aparelho encerrou o jogo no meio da partida.
func _pagar_interrompida() -> void:
	if not _em_andamento.is_empty():
		var a := _em_andamento
		fechar_partida(maxi(0, int(a.get("ganho", 0))), maxf(0.0, float(a.get("segundos", 0.0))), maxi(0, int(a.get("colhido", 0))), maxi(0, int(a.get("entregas", 0))))


func arvore(chave: String) -> int:
	return predio.arvore.get(chave, 0)


func custo_do_no(chave: String) -> int:
	return Predio.no(chave).custo * (arvore(chave) + 1)


func no_aberto(chave: String) -> bool:
	var antes := Predio.antes_de(chave)
	return predio.andares > Predio.andar_de(chave) and (antes.is_empty() or arvore(antes.chave) >= Predio.no(chave).pede)


func pode_crescer(chave: String) -> bool:
	return no_aberto(chave) and arvore(chave) < Predio.no(chave).maximo and predio.colheita >= custo_do_no(chave)


func crescer(chave: String) -> bool:
	if not pode_crescer(chave):
		return false
	predio.colheita -= custo_do_no(chave)
	predio.arvore[chave] = arvore(chave) + 1
	_completar_vasos()
	gravar()
	return true


## Um andar de cada vez, de baixo para cima.
func pode_abrir_andar() -> bool:
	return marcos.has("partida") and predio.andares < Predio.ANDARES.size() and ouro >= Predio.ANDARES[predio.andares].custo


func abrir_andar() -> bool:
	if not pode_abrir_andar():
		return false
	_pagar(Predio.ANDARES[predio.andares].custo)
	predio.andares += 1
	_completar_vasos()
	receber()
	return true


## Antes de abrir a loja: chama o convidado da festa, se o último já foi embora.
func receber() -> void:
	if predio.andares >= 4 and predio.festa.is_empty():
		var minhas := range(FLORES.size()).filter(liberada)
		predio.festa = { "quem": randi() % Predio.CONVIDADOS.size(), "flor": minhas.pick_random(), "estrelas": randi_range(1, 2), "feita": false }
	gravar()


## Quantas flores deste tipo têm pelo menos estas estrelas.
func a_partir_de(flor: int, estrelas: int) -> int:
	return range(estrelas, ESTRELAS + 1).reduce(func(soma: int, e: int) -> int: return soma + quantas(flor, e), 0)


func paga_da_festa() -> int:
	var f: Dictionary = predio.festa
	return roundi(Predio.FLORES_DA_FESTA * VENDA * FLORES[f.flor].preco * 1.4 * PAGA[f.estrelas - 1] * (1.0 + 0.15 * arvore("convite")))


func pode_servir() -> bool:
	var f: Dictionary = predio.festa
	return predio.andares >= 4 and not f.is_empty() and not f.feita and a_partir_de(f.flor, f.estrelas) >= Predio.FLORES_DA_FESTA


func servir() -> bool:
	if not pode_servir():
		return false
	var f: Dictionary = predio.festa
	ouro += paga_da_festa()
	predio.colheita += Predio.COLHEITA_DA_FESTA
	_tirar_flores(f.flor, Predio.FLORES_DA_FESTA, f.estrelas)
	f.feita = true
	gravar()
	return true


func vagas() -> int:
	return mini(Predio.VAGAS, 1 + arvore("prateleira"))


## Quanto se tem de uma flor ou extração, pelo código de `Extracao`.
func tem(cod: int) -> int:
	var tipo := Extracao.tipo_de(cod)
	return estoque[cod] if tipo == Extracao.Tipo.FLOR else predio.extratos[tipo - 1][Extracao.flor_de(cod)]


func _tirar(cod: int, numero: int) -> void:
	if Extracao.tipo_de(cod) == Extracao.Tipo.FLOR:
		_tirar_flores(cod, numero)
	else:
		predio.extratos[Extracao.tipo_de(cod) - 1][Extracao.flor_de(cod)] -= numero


## O código de tudo o que há para vender ou para a polícia levar.
func _guardados() -> Array:
	return range(Extracao.POR_TIPO * Extracao.TIPOS.size()).filter(func(cod: int) -> bool: return Extracao.valido(cod) and tem(cod) > 0)


## Passa para a próxima coisa que se tem, ou para nenhuma; não repete.
func trocar_exposta(vaga: int) -> void:
	var fila := [-1]
	for tipo in Extracao.TIPOS.size():
		for flor in estoque.size():
			var cod := Extracao.codigo(tipo, flor)
			if cod == predio.vitrine[vaga] or (tem(cod) > 0 and cod not in predio.vitrine):
				fila.append(cod)
	predio.vitrine[vaga] = fila[(fila.find(predio.vitrine[vaga]) + 1) % fila.size()]
	gravar()


func mudar_preco(vaga: int) -> void:
	predio.precos[vaga] = (predio.precos[vaga] + 1) % Predio.PRECOS.size()
	gravar()


func preco_na_vitrine(vaga: int) -> int:
	return roundi(valor(predio.vitrine[vaga]) * Predio.PRECOS[predio.precos[vaga]].vezes)


func valor(cod: int) -> float:
	return VENDA * FLORES[Extracao.flor_de(cod)].preco * Extracao.TIPOS[Extracao.tipo_de(cod)].vezes


## De quantos em quantos segundos sai uma unidade: extração demora mais.
func espera_na_vitrine(vaga: int) -> float:
	return Predio.PRECOS[predio.precos[vaga]].espera * Extracao.TIPOS[Extracao.tipo_de(predio.vitrine[vaga])].demora


func esconder(sim: bool) -> void:
	predio.escondido = sim
	gravar()


## Enquanto o Bud estava na rua: a vitrine vende e a vistoria passa.
func _movimento_da_loja(segundos: float) -> void:
	predio.recados = []
	predio.cochilou = false
	var ritmo := 1.0 if not predio.escondido else 0.5 if arvore("fundo") > 0 else 0.0
	var vendidas := 0
	var rendeu := 0
	for vaga in vagas():
		var cod: int = predio.vitrine[vaga]
		if cod < 0:
			continue
		var n := mini(tem(cod), int(segundos * ritmo / espera_na_vitrine(vaga)))
		rendeu += n * preco_na_vitrine(vaga)
		vendidas += n
		_tirar(cod, n)
	if vendidas > 0:
		ouro += rendeu
		predio.recados.append("A vitrine vendeu %d ite%s: +%d de ouro" % [vendidas, "m" if vendidas == 1 else "ns", rendeu])
	var total: int = _guardados().reduce(func(soma: int, cod: int) -> int: return soma + tem(cod), 0)
	if predio.vistoria and predio.escondido:
		predio.recados.append("A polícia fez vistoria e não achou nada!")
	elif predio.vistoria and total > 0:
		var leva := mini(Predio.LEVA_ATE, ceili(total * Predio.LEVA))
		for i in leva:
			_tirar(_guardados().reduce(func(a: int, b: int) -> int: return a if tem(a) >= tem(b) else b), 1)
		predio.recados.append("Vistoria da polícia: levaram %d ite%s!\nO alçapão esconde o estoque." % [leva, "m" if leva == 1 else "ns"])
	# Nunca duas seguidas, e só depois que a loja cresce.
	predio.vistoria = not predio.vistoria and predio.andares >= 2 and randf() < Predio.CHANCE_DA_VISTORIA
	if predio.festa.get("feita", false):
		predio.festa = {}


func sabe_extrair(tipo: int) -> bool:
	return predio.andares >= 2 and (tipo == Extracao.Tipo.HAXIXE or arvore("rosin") > 0)


func pode_extrair(tipo: int, flor: int) -> bool:
	return sabe_extrair(tipo) and estoque[flor] >= Extracao.TIPOS[tipo].flores


## Cada estrela do minigame é uma unidade.
func extrair(tipo: int, flor: int, unidades: int) -> bool:
	if not pode_extrair(tipo, flor):
		return false
	_tirar_flores(flor, Extracao.TIPOS[tipo].flores)
	predio.extratos[tipo - 1][flor] += clampi(unidades, 1, ESTRELAS)
	gravar()
	return true


func cochilar() -> void:
	predio.cochilou = true
	gravar()


func ler_bilhete() -> void:
	predio.bilhete = true
	gravar()


func ver_pista(i: int) -> bool:
	if not predio.bilhete or predio.pistas[i]:
		return false
	predio.pistas[i] = true
	gravar()
	return true


func abrir_cofre(tentativa: Array) -> bool:
	if predio.andares < 3 or predio.cofre or tentativa != predio.codigo:
		return false
	predio.cofre = true
	gravar()
	return true


func falta_peca(i: int) -> bool:
	return predio.andares >= 4 and not predio.pecas[i]


func pegar_peca(i: int) -> bool:
	if not falta_peca(i):
		return false
	predio.pecas[i] = true
	gravar()
	return true


func comprar_cabo() -> bool:
	return falta_peca(Predio.CABO) and _pagar(Predio.PRECO_DO_CABO) and pegar_peca(Predio.CABO)


func ganhar_valvula() -> bool:
	return cidade.atendidos >= Predio.PEDIDOS_DA_VALVULA and pegar_peca(Predio.VALVULA)


func consertar_antena() -> bool:
	if predio.antena or false in predio.pecas:
		return false
	predio.antena = true
	gravar()
	return true


## Por que rua e a que horas a polícia passa: conta da turma ou da antena.
func sabe_da_ronda(o_que: int) -> bool:
	return predio.antena or cidade.dicas[o_que]


func batizar(loja: String, cachorro: String) -> void:
	predio.nome_loja = Predio.limpar_nome(loja, Predio.NOME_DA_LOJA)
	predio.nome_cachorro = Predio.limpar_nome(cachorro, Predio.NOME_DO_CACHORRO)
	gravar()


func pode_escalar(quem: int) -> bool:
	if Predio.TURMA[quem].has("so_mora"):
		return false
	return Predio.TURMA[quem].chave == "" or arvore(Predio.TURMA[quem].chave) > 0


func escalar(quem: int) -> bool:
	if not pode_escalar(quem):
		return false
	predio.quem = quem
	gravar()
	return true


func quem_vai() -> Dictionary:
	return Predio.TURMA[predio.quem]


func sala_de(i: int) -> int:
	return vasos[i].get("sala", Predio.Sala.QUENTE)


func vasos_da(sala: int) -> Array:
	return range(vasos.size()).filter(func(i: int) -> bool: return sala_de(i) == sala)


## As do frio só nascem na sala fria, e na sala fria só nascem elas.
static func nasce_em(flor: int, sala: int) -> bool:
	return (flor in DO_FRIO) == (sala == Predio.Sala.FRIA)


func visitar() -> void:
	var minhas := range(COMUNS).filter(liberada)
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


## O que já se viveu com cada um de `Amigos.GENTE`.
func amigo(quem: int) -> Dictionary:
	return cidade.amigos[Amigos.GENTE[quem].chave]


## A missão aceita, ou vazio.
func missao(quem: int) -> Dictionary:
	var a := amigo(quem)
	return Amigos.GENTE[quem].missoes[a.feitas] if a.aceita else {}


func andamento(quem: int) -> int:
	var m := missao(quem)
	match m.get("tipo", ""):
		"":
			return 0
		"flor":
			return mini(estoque[m.flor], m.quanto)
		"pastel":
			return mini(cidade.pastel, m.quanto)
	return mini(amigo(quem).conta, m.quanto)


func missao_pronta(quem: int) -> bool:
	var m := missao(quem)
	return not m.is_empty() and andamento(quem) >= m.quanto


## Tem missão para oferecer ou para receber. Segredo ninguém avisa.
func novidade_do_amigo(quem: int) -> bool:
	var a := amigo(quem)
	return missao_pronta(quem) or (not a.aceita and not a.descansa and a.feitas < Amigos.GENTE[quem].missoes.size())


## O nível do ímã que puxa o ouro de mais longe: quantos já vieram em prêmios.
func ima() -> int:
	var nivel := 0
	for quem in Amigos.GENTE.size():
		for i: int in amigo(quem).feitas:
			nivel += Amigos.GENTE[quem].missoes[i].premio.get("ima", 0)
	return nivel


## O nível do Bolador, também ganho em prêmios de missão.
func bolador() -> int:
	var nivel := 0
	for quem in Amigos.GENTE.size():
		for i: int in amigo(quem).feitas:
			nivel += Amigos.GENTE[quem].missoes[i].premio.get("bolador", 0)
	return nivel


## Põe ou tira um poder do plano. Cheio, só tira.
func planejar(chave: String) -> bool:
	var plano: Array = cidade.celular.plano
	if chave in plano:
		plano.erase(chave)
	elif plano.size() >= Bolador.CABEM or not Bolador.poderes().has(chave):
		return false
	else:
		plano.append(chave)
	gravar()
	return true


func aceitar_missao(quem: int) -> bool:
	var a := amigo(quem)
	if a.aceita or a.descansa or a.feitas >= Amigos.GENTE[quem].missoes.size():
		return false
	a.aceita = true
	a.conta = 0
	a.achados = []
	gravar()
	return true


## Conta para as missões aceitas deste tipo; devolve de quem elas são.
func anotar(tipo: String, alvo := -1, quantos := 1) -> Array[int]:
	var de: Array[int] = []
	for quem in Amigos.GENTE.size():
		var m := missao(quem)
		if quantos <= 0 or m.get("tipo") != tipo or amigo(quem).conta >= m.quanto or (tipo == "recado" and m.alvo != alvo):
			continue
		amigo(quem).conta = mini(amigo(quem).conta + quantos, m.quanto)
		de.append(quem)
	if not de.is_empty():
		gravar()
	return de


func pegar_achado(quem: int, i: int) -> bool:
	var a := amigo(quem)
	if missao(quem).get("tipo") != "achar" or i in a.achados:
		return false
	a.achados.append(i)
	a.conta = a.achados.size()
	gravar()
	return true


func entregar_missao(quem: int) -> bool:
	if not missao_pronta(quem):
		return false
	var m := missao(quem)
	if m.tipo == "flor":
		_tirar_flores(m.flor, m.quanto)
	elif m.tipo == "pastel":
		cidade.pastel -= m.quanto
	var a := amigo(quem)
	a.feitas += 1
	a.aceita = false
	a.descansa = true
	_premiar(m.premio)
	gravar()
	return true


## A missão nova que ainda não foi lida no Highphone. A primeira de cada um é
## pedida cara a cara: só manda mensagem quem já conhece o Bud.
func mensagem_nova(quem: int) -> bool:
	var a := amigo(quem)
	return a.feitas > 0 and not a.aceita and not a.descansa and a.feitas < Amigos.GENTE[quem].missoes.size() and cidade.celular.lidas.get(Amigos.GENTE[quem].chave, 0) < a.feitas


func mensagens_novas() -> int:
	return range(Amigos.GENTE.size()).filter(mensagem_nova).size()


func ler_mensagens(quem: int) -> void:
	if mensagem_nova(quem):
		cidade.celular.lidas[Amigos.GENTE[quem].chave] = amigo(quem).feitas
		gravar()


## `o_que` é "toque" ou "fundo"; bloqueado não entra.
func personalizar(o_que: String, qual: int) -> bool:
	if not Highphone.livre(cidade.celular, o_que, qual):
		return false
	cidade.celular[o_que] = qual
	gravar()
	return true


func _premiar(premio: Dictionary) -> void:
	ouro += premio.get("ouro", 0)
	cidade.raras += premio.get("raras", 0)
	predio.colheita += premio.get("colheita", 0)
	_liberar_toque(premio)


## O toque do Highphone que veio num prêmio.
func _liberar_toque(premio: Dictionary) -> void:
	var item := "toque_%d" % premio.get("toque", -1)
	if premio.has("toque") and item not in cidade.celular.livres:
		cidade.celular.livres.append(item)


func ler_papo(quem: int, i: int) -> void:
	if i not in amigo(quem).lidos:
		amigo(quem).lidos.append(i)
		gravar()


## O segredo que a pessoa conta agora, ou vazio. `em_volta` diz como está a
## hora: "noite", "chuva", "sem_estilingue". Cada um vale o prêmio uma vez só.
func ouvir_segredo(quem: int, em_volta: Array) -> Dictionary:
	var a := amigo(quem)
	var g := Amigos.GENTE[quem]
	for i in g.segredos.size():
		var s: Dictionary = g.segredos[i]
		var chegou: bool = s.quando in em_volta or (s.quando == "todos" and range(Amigos.GENTE.size()).all(func(q: int) -> bool: return Amigos.GENTE[q].has("morador") or amigo(q).feitas >= Amigos.GENTE[q].missoes.size()))
		if i not in a.segredos and a.feitas >= s.desde and chegou:
			a.segredos.append(i)
			_premiar(s.premio)
			gravar()
			return s
	return {}


## Quantas vezes o Bud salvou este vizinho no banco: é a amizade do sorteio.
func salvos(chave: String) -> int:
	return int(cidade.salvos.get(chave, 0))


func salvar_vizinho(chave: String) -> void:
	cidade.salvos[chave] = salvos(chave) + 1
	gravar()


## Um de cada por vez no bolso.
func comprar_lanche(qual: String) -> bool:
	if cidade[qual] > 0 or not _pagar(PRECO_LANCHE):
		return false
	cidade[qual] = 1
	gravar()
	return true


## O café do Arlindo é só pelo gosto.
func pedir_cafe() -> bool:
	if not _pagar(PRECO_CAFE):
		return false
	gravar()
	return true


## `qual` é "pecas_catadas" ou "baldes_postos".
func ajudar_no_temporal(qual: String) -> bool:
	if cidade[qual]:
		return false
	cidade[qual] = true
	ouro += PAGA_DO_TEMPORAL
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
	var taxa := mini(ouro, taxa_da_blitz())
	ouro -= taxa
	cidade.blitz = true
	cidade.flagrado = cidade.flagrado or na_cara()
	gravar()
	return taxa


func taxa_da_blitz() -> int:
	return TAXA_DE_OCULOS if cidade.de_oculos else TAXA_DA_BLITZ + roundi(TAXA_DO_OLHO * cidade.olho)


## O vermelho que dá para ver: de óculos, nenhum.
func desconfianca() -> float:
	return 0.0 if cidade.de_oculos else cidade.olho


func na_cara() -> bool:
	return desconfianca() >= OLHO_NA_CARA


## `parte` é quanto de um baseado inteiro foi fumado agora.
func avermelhar(parte: float) -> void:
	cidade.olho = minf(1.0, cidade.olho + OLHO_POR_FUMADA * parte)


func clarear_o_olho(dt: float) -> void:
	cidade.olho = maxf(0.0, cidade.olho - dt / OLHO_SOME_EM)


## O Ralado dá os primeiros a quem já caiu numa blitz de olho vermelho.
func pode_ganhar_oculos() -> bool:
	return cidade.flagrado and cidade.oculos == 0


func ganhar_oculos() -> bool:
	if not pode_ganhar_oculos():
		return false
	cidade.oculos = 1
	cidade.estilo = 0
	cidade.de_oculos = true
	gravar()
	return true


## Como a pintura do skate: primeiro compra todos; depois troca de graça.
func trocar_oculos() -> bool:
	if cidade.oculos == 0:
		return false
	if cidade.oculos < Oculos.ESTILOS.size():
		if not _pagar(Oculos.PRECO_ESTILO):
			return false
		cidade.estilo = cidade.oculos
		cidade.oculos += 1
	else:
		cidade.estilo = (cidade.estilo + 1) % Oculos.ESTILOS.size()
	cidade.de_oculos = true
	gravar()
	return true


func por_oculos(sim: bool) -> void:
	cidade.de_oculos = sim and cidade.oculos > 0
	gravar()


## O estilo que está no rosto, ou -1.
func oculos_no_rosto() -> int:
	return cidade.estilo if cidade.de_oculos else -1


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
func _tirar_flores(flor: int, numero: int, desde := 1) -> void:
	for estrelas in range(desde, ESTRELAS + 1):
		var vao := mini(numero, quantas(flor, estrelas))
		guardar_flores(flor, estrelas, -vao)
		numero -= vao


## Ouro da partida que já vai para a loja; sai da anotação para não contar duas vezes.
func guardar(ganho: int) -> void:
	ouro += ganho
	if not _em_andamento.is_empty():
		_em_andamento.ganho = 0
	gravar()


## Uma das flores em estoque, ou -1. Flor no alçapão não sai para entrega.
func sortear_flor() -> int:
	var tem := []
	if predio.escondido:
		return -1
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


## Quem já jogou uma vez pode passear e ver o aquário.
func ja_saiu() -> bool:
	return marcos.has("partida")


func estufa_aberta() -> bool:
	return predio.andares >= 2


func sabe_cruzar() -> bool:
	return marcos.has("exposicao")


func liberada(flor: int) -> bool:
	match flor:
		Flor.ROXA:
			return arvore("roxa") > 0
		Flor.GEADA:
			return arvore("geada") > 0
		Flor.HERANCA:
			return predio.cofre
	return not RECEITAS.has(flor) or flor in hibridas


func pode_cruzar(flor: int) -> bool:
	return sabe_cruzar() and predio.andares >= 3 and not liberada(flor) and RECEITAS[flor].pais.all(func(pai: int) -> bool: return estoque[pai] > 0)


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


## Liga ou desliga o ouro e a colheita sem fim. Ao desligar, volta o que se tinha.
func alternar_sem_fim() -> void:
	sem_fim = not sem_fim
	if sem_fim:
		_ouro_guardado = ouro
		_colheita_guardada = predio.colheita
	else:
		ouro = _ouro_guardado
		predio.colheita = _colheita_guardada
	gravar()


func ouro_na_tela() -> String:
	return "∞" if sem_fim else str(ouro)


func colheita_na_tela() -> String:
	return "∞" if sem_fim else str(predio.colheita)


func gravar() -> void:
	# Toda compra grava: é aqui que o bolso se enche de novo.
	if sem_fim:
		ouro = SEM_FIM
		predio.colheita = SEM_FIM
	if _arquivo == "":
		return
	var c := ConfigFile.new()
	c.set_value("loja", "ouro", _ouro_guardado if sem_fim else ouro)
	c.set_value("loja", "niveis", niveis)
	c.set_value("estufa", "estoque", estoque)
	c.set_value("estufa", "finas", _finas)
	c.set_value("estufa", "vasos", vasos)
	c.set_value("estufa", "hibridas", hibridas)
	c.set_value("estufa", "marcos", marcos)
	c.set_value("cidade", "vizinhos", cidade)
	var dados := predio
	if sem_fim:
		dados = predio.duplicate()
		dados.colheita = _colheita_guardada
	c.set_value("predio", "dados", dados)
	if not _em_andamento.is_empty():
		c.set_value("partida", "em_andamento", _em_andamento)
	var erro := Arquivo.gravar(c, _arquivo)
	if erro != OK:
		push_error("Não deu para gravar o progresso: %s" % error_string(erro))


func _ler() -> void:
	if _arquivo == "":
		return
	Arquivo.recuperar(_arquivo)
	var c := Arquivo.ler(_arquivo)
	if c.get_sections().is_empty():
		return
	ouro = maxi(0, Arquivo.valor(c, "loja", "ouro", 0))
	_em_andamento = Arquivo.valor(c, "partida", "em_andamento", {})
	var lidos: Dictionary = Arquivo.valor(c, "loja", "niveis", {})
	for m in MELHORIAS:
		if lidos.has(m.chave):
			niveis[m.chave] = clampi(int(lidos[m.chave]), 0, m.maximo)
	var guardado: Array = Arquivo.valor(c, "estufa", "estoque", [])
	for flor in mini(guardado.size(), estoque.size()):
		estoque[flor] = maxi(0, int(guardado[flor]))
	var finas: Array = Arquivo.valor(c, "estufa", "finas", [])
	for flor in mini(finas.size(), _finas.size()):
		var sobra := estoque[flor]
		for i in [1, 0]:
			_finas[flor][i] = clampi(int(finas[flor][i]), 0, sobra)
			sobra -= _finas[flor][i]
	for v: Dictionary in Arquivo.valor(c, "estufa", "vasos", []):
		var flor := int(v.get("flor", -1))
		vasos.append({ "flor": flor, "falta": float(v.get("falta", 0.0)), "regado": bool(v.get("regado", false)), "estrelas": clampi(int(v.get("estrelas", 1)), 1, ESTRELAS), "sala": clampi(int(v.get("sala", 0)), 0, 2) } if flor in Flor.values() else _vazio(clampi(int(v.get("sala", 0)), 0, 2)))
	for flor in Arquivo.valor(c, "estufa", "hibridas", []):
		if RECEITAS.has(int(flor)) and int(flor) not in hibridas:
			hibridas.append(int(flor))
	var lembram: Dictionary = Arquivo.valor(c, "cidade", "vizinhos", {})
	for chave: String in cidade:
		if typeof(lembram.get(chave)) == typeof(cidade[chave]):
			cidade[chave] = lembram[chave]
	cidade.raras = maxi(0, cidade.raras)
	cidade.amigos = Amigos.conferir(cidade.amigos)
	cidade.celular = Highphone.conferir(cidade.celular)
	# Quem já tinha feito as missões antes de existir o celular recebe também.
	for quem in Amigos.GENTE.size():
		for i: int in amigo(quem).feitas:
			_liberar_toque(Amigos.GENTE[quem].missoes[i].premio)
	var guardado_skate: Dictionary = cidade.skate
	cidade.skate = {}
	for peca in Skate.PECAS:
		cidade.skate[peca] = clampi(int(guardado_skate.get(peca, 0)), 0, Skate.MAXIMO)
	cidade.pinturas = clampi(cidade.pinturas, 1, Skate.PINTURAS.size())
	cidade.pintura = clampi(cidade.pintura, 0, cidade.pinturas - 1)
	cidade.vara = clampi(cidade.vara, 0, Pescaria.PRECO_VARA.size())
	cidade.raros = maxi(0, cidade.raros)
	cidade.olho = clampf(cidade.olho, 0.0, 1.0)
	cidade.oculos = clampi(cidade.oculos, 0, Oculos.ESTILOS.size())
	cidade.estilo = clampi(cidade.estilo, 0, maxi(0, cidade.oculos - 1))
	cidade.de_oculos = cidade.de_oculos and cidade.oculos > 0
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
		marcos = Arquivo.valor(c, "estufa", "marcos", {})
		if not marcos.get("colheitas", 0) is int:
			marcos.erase("colheitas")
	else:
		# Progresso de antes dos marcos: quem já jogava não perde a estufa.
		if comecou():
			marcos.partida = true
		if range(estoque.size()).any(func(flor: int) -> bool: return quantas(flor, ESTRELAS) > 0):
			marcos.exposicao = true
	_ler_predio(c)


func _ler_predio(c: ConfigFile) -> void:
	if not c.has_section_key("predio", "dados"):
		# Quem jogava antes do prédio não perde a estufa nem a bancada.
		if marcos.has("partida"):
			predio.andares = 3 if marcos.has("exposicao") or not hibridas.is_empty() else 2
		return
	var lido: Dictionary = Arquivo.valor(c, "predio", "dados", {})
	for chave: String in predio:
		if typeof(lido.get(chave)) == typeof(predio[chave]):
			if predio[chave] is Array and chave not in ["recados", "codigo"] and lido[chave].size() != predio[chave].size():
				continue
			predio[chave] = lido[chave]
	predio.andares = clampi(predio.andares, 1, Predio.ANDARES.size())
	predio.colheita = maxi(0, predio.colheita)
	var niveis_lidos: Dictionary = predio.arvore
	predio.arvore = {}
	for andar in Predio.ARVORES:
		for galho: Dictionary in andar:
			for n: Dictionary in galho.nos:
				if niveis_lidos.has(n.chave):
					predio.arvore[n.chave] = clampi(int(niveis_lidos[n.chave]), 0, n.maximo)
	# Some da árvore e vira colheita na mesma gravação: não devolve duas vezes.
	for chave: String in Predio.DEVOLVE:
		if int(niveis_lidos.get(chave, 0)) > 0:
			predio.colheita += Predio.DEVOLVE[chave]
	for tipo in predio.extratos.size():
		var lidos: Variant = predio.extratos[tipo]
		predio.extratos[tipo] = range(FLORES.size()).map(func(flor: int) -> int: return maxi(0, int(lidos[flor])) if lidos is Array and flor < lidos.size() else 0)
	# Quem tinha prensado para ganhar dano fica com um haxixe no lugar.
	if lido.get("prensado") == true:
		predio.extratos[0][Flor.CASA] += 1
	for i in Predio.VAGAS:
		predio.vitrine[i] = predio.vitrine[i] if predio.vitrine[i] is int and Extracao.valido(predio.vitrine[i]) else -1
		predio.precos[i] = clampi(int(predio.precos[i]), 0, Predio.PRECOS.size() - 1)
	if not predio.festa.is_empty() and not predio.festa.has_all(["quem", "flor", "estrelas", "feita"]):
		predio.festa = {}
	predio.quem = clampi(predio.quem, 0, Predio.TURMA.size() - 1)
	if not pode_escalar(predio.quem):
		predio.quem = 0
	predio.nome_loja = Predio.limpar_nome(predio.nome_loja, Predio.NOME_DA_LOJA)
	predio.nome_cachorro = Predio.limpar_nome(predio.nome_cachorro, Predio.NOME_DO_CACHORRO)


func _pagar(quanto: int) -> bool:
	if ouro < quanto:
		return false
	ouro -= quanto
	return true


func _completar_vasos() -> void:
	var cabem := [VASOS_INICIAIS + nivel("vaso"), 2 + arvore("vaso_frio") if predio.andares >= 3 else 0, 2 + arvore("vaso_sol") if predio.andares >= 4 else 0]
	for sala in cabem.size():
		for i in cabem[sala] - vasos_da(sala).size():
			vasos.append(_vazio(sala))


static func _vazio(sala := 0) -> Dictionary:
	return { "flor": -1, "falta": 0.0, "regado": false, "estrelas": 1, "sala": sala }


## Guarda o recorde; só a primeira rodada depois de cada partida paga.
func fechar_basquete(pontos: int, premio: int) -> int:
	cidade.recorde_cesta = maxi(cidade.recorde_cesta, pontos)
	var ganho := 0 if cidade.arremessou else premio
	cidade.arremessou = cidade.arremessou or ganho > 0
	ouro += ganho
	gravar()
	return ganho
