extends SceneTree
## O prédio do dispensário de ponta a ponta, tocando nos botões da loja: andares,
## salas, árvores, vitrine, alçapão, porta trancada, antena, festa, nomes e quem
## sai para a rua. Fotos em user://capturas_predio. Não usa o progresso real.

const PASTA := "user://capturas_predio"
const ARQUIVO := "user://teste_predio.cfg"
var falhas := 0
var jogo: Principal
var loja: Loja
var p: Progresso


func _initialize() -> void:
	_rodar.call_deferred()


func verificar(nome: String, ok: bool) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", nome])
	falhas += int(not ok)


func quadros(n := 3) -> void:
	for i in n:
		await process_frame


func esperar(segundos: float) -> void:
	await create_timer(segundos).timeout


func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(PASTA)
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])


func botao(comeco: String) -> Button:
	for b: Button in loja._lista.find_children("*", "Button", true, false):
		if b.text.begins_with(comeco) and not b.is_queued_for_deletion():
			return b
	return null


## Toca no botão como quem joga: apagado não responde.
func tocar(comeco: String) -> bool:
	var b := botao(comeco)
	if b == null or b.disabled:
		return false
	b.pressed.emit()
	await quadros(2)
	return true


func ver(andar: int, sala: String, nome := "") -> void:
	loja._ir(andar, sala)
	await esperar(0.9)
	verificar("%s cabe na tela" % sala, root.get_visible_rect().encloses(loja._corpo.get_global_rect()))
	await foto(nome if nome != "" else sala)


func _rodar() -> void:
	root.mouse_passthrough = true
	root.unfocusable = true
	root.size = Vector2i(540, 960)
	jogo = load("res://cenas/principal.tscn").instantiate()
	root.add_child(jogo)
	await quadros(5)
	jogo.set_process(false)
	DirAccess.remove_absolute(ARQUIVO)
	p = Progresso.new(ARQUIVO)
	jogo.progresso = p
	loja = jogo.tela.loja
	await _testar_andares()
	await _testar_terreo()
	await _testar_primeiro()
	await _testar_segundo()
	await _testar_terraco()
	await _testar_nomes()
	await _testar_partida()
	await _testar_cidade()
	await _fotografar()
	print("%d falha(s)" % falhas)
	quit(falhas)


func _testar_andares() -> void:
	p.ouro = 5000
	loja.abrir(p)
	await quadros()
	verificar("antes da primeira partida o prédio está fechado", loja._abas[1].disabled and loja._abas[3].disabled and not loja._abas_das_salas.visible)
	verificar("perder também guarda colheita", p.fechar_partida(0, 60.0, 200, 1) > 0 and p.predio.colheita > 0)
	loja.abrir(p)
	verificar("depois dela só o próximo andar está à venda", not loja._abas[1].disabled and loja._abas[2].disabled)
	loja._ir(1)
	verificar("andar fechado mostra a obra", loja.sala == "obra")
	await esperar(0.9)
	await foto("obra")
	for i in range(1, 4):
		loja._ir(i)
		var antes := p.ouro
		var tocou := await tocar("Abrir por")
		verificar("abrir o andar %d cobra o preço" % i, tocou and p.predio.andares == i + 1 and p.ouro == antes - Predio.ANDARES[i].custo and loja.sala != "obra")
	p.predio.colheita = 9999


func _testar_terreo() -> void:
	p.guardar_flores(Progresso.Flor.INDICA, 1, 12)
	p.guardar_flores(Progresso.Flor.SATIVA, 2, 9)
	loja._ir(0, "vitrine")
	verificar("a vitrine recebe uma flor", await tocar("Escolher") and p.predio.vitrine[0] >= 0)
	var preco := p.preco_na_vitrine(0)
	verificar("o preço muda", await tocar("Justo") and p.preco_na_vitrine(0) > preco)
	await ver(0, "vitrine")
	loja._ir(0, "alcapao")
	verificar("o alçapão tem um bilhete", await tocar("Ler") and p.predio.bilhete)
	await ver(0, "alcapao", "alcapao_aberto")
	verificar("dá para esconder o estoque", await tocar("Esconder") and p.predio.escondido)
	await ver(0, "alcapao", "alcapao_fechado")
	p.predio.vistoria = true
	var tinha: int = p.estoque[0] + p.estoque[1] + p.estoque[2]
	p.fechar_partida(0, 10.0)
	verificar("escondido, a vistoria não leva nada", p.estoque[0] + p.estoque[1] + p.estoque[2] == tinha)
	loja._refazer()
	verificar("dá para tirar do alçapão", await tocar("Tirar") and not p.predio.escondido)
	p.predio.vistoria = true
	p.predio.vitrine = [-1, -1, -1]
	p.fechar_partida(0, 10.0)
	verificar("à vista, ela leva uma parte", p.estoque[0] + p.estoque[1] + p.estoque[2] < tinha)
	await _testar_arvore(0)


## Compra a árvore inteira do andar pelos cartões; cada nível muda o desenho.
func _testar_arvore(andar: int) -> void:
	loja._ir(andar, "arvore")
	await esperar(0.9)
	await foto("arvore_%d_vazia" % andar)
	var mudou := true
	for galho: Dictionary in Predio.ARVORES[andar]:
		for n: Dictionary in galho.nos:
			var pontos := 0
			for nivel in range(1, n.maximo + 1):
				mudou = mudou and p.crescer(n.chave)
				if Salas.OBJETOS.has(n.chave):
					var agora := Salas.objeto(n.chave, nivel).surface_get_array_len(0)
					mudou = mudou and agora > pontos
					pontos = agora
			mudou = mudou and p.custo_do_no(n.chave) > 0 and not p.pode_crescer(n.chave)
	verificar("todo nível das melhorias do andar %d põe algo novo" % andar, mudou)
	loja._refazer()
	await quadros(3)
	await foto("arvore_%d_cheia" % andar)


## Joga o minigame passo a passo, sem depender do relógio. `capricho` de 0 a 1.
func _jogar_na_prensa(tipo: int, capricho: float, fotos := "") -> void:
	var g := loja._prensagem
	g.set_process(false)
	loja._vitrine.set_process(false)
	g.iniciar()
	var passo := 1.0 / 60.0
	var batida := 0
	var tirou := {}
	for i in 1500:
		if g.fase == Prensagem.Fase.JOGA:
			if tipo == Extracao.Tipo.HAXIXE:
				if batida < Prensagem.BATIDAS and g._t >= Prensagem.hora_da_batida(batida):
					if batida < roundi(capricho * Prensagem.BATIDAS):
						g.tocar()
					batida += 1
			else:
				g.segurando = capricho > 0.0 and g.calor < g.meio_da_faixa()
		g.avancar(passo)
		loja._vitrine.prensa.avancar(passo)
		if fotos != "" and not tirou.has(g.fase) and g._t > { Prensagem.Fase.ENCHE: 0.45, Prensagem.Fase.JOGA: 2.1, Prensagem.Fase.APERTA: 0.4, Prensagem.Fase.FIM: 1.6 }.get(g.fase, 99.0):
			tirou[g.fase] = true
			await foto("%s_%d" % [fotos, g.fase])
		if g.fase == Prensagem.Fase.FIM and g._t > 1.7:
			break
	g.set_process(true)
	loja._vitrine.set_process(true)
	g.desistir()
	await quadros()


func _testar_prensa() -> void:
	var haxixe := Extracao.codigo(Extracao.Tipo.HAXIXE, Progresso.Flor.INDICA)
	var rosin := Extracao.codigo(Extracao.Tipo.ROSIN, Progresso.Flor.INDICA)
	p.guardar_flores(Progresso.Flor.INDICA, 1, 30)
	loja._na_prensa = Progresso.Flor.INDICA
	loja._refazer()
	verificar("o rosin começa trancado", not p.sabe_extrair(Extracao.Tipo.ROSIN) and botao("Ver") != null)
	var flores: int = p.estoque[Progresso.Flor.INDICA]
	verificar("prensar abre o minigame", await tocar("Prensar") and loja._prensagem.visible and loja.cuidando())
	await foto("haxixe_0")
	loja._prensagem.desistir()
	verificar("sair antes de começar não gasta nada", p.estoque[Progresso.Flor.INDICA] == flores and p.tem(haxixe) == 0)
	await tocar("Prensar")
	await _jogar_na_prensa(Extracao.Tipo.HAXIXE, 1.0, "haxixe")
	verificar("no ritmo saem três haxixes por três flores", p.tem(haxixe) == 3 and p.estoque[Progresso.Flor.INDICA] == flores - 3)
	verificar("a prensa mostra o que se ganhou", loja._recado.contains("3 Haxixe de Indica"))
	await tocar("Prensar")
	await _jogar_na_prensa(Extracao.Tipo.HAXIXE, 0.0)
	verificar("errar tudo ainda rende um", p.tem(haxixe) == 4)
	var antes: Dictionary = p.predio.arvore.duplicate()
	p.predio.arvore["rosin"] = 1
	loja._refazer()
	loja._prensar(Extracao.Tipo.ROSIN)
	await _jogar_na_prensa(Extracao.Tipo.ROSIN, 1.0, "rosin")
	verificar("na faixa dourada saem três rosins por cinco flores", p.tem(rosin) == 3 and p.estoque[Progresso.Flor.INDICA] == flores - 11)
	loja._prensar(Extracao.Tipo.ROSIN)
	await _jogar_na_prensa(Extracao.Tipo.ROSIN, 0.0)
	verificar("sem segurar, o rosin rende um", p.tem(rosin) == 4)
	verificar("extração vale mais que as flores gastas", p.valor(haxixe) * 2 > p.valor(Progresso.Flor.INDICA) * 3 and p.valor(rosin) * 2 > p.valor(Progresso.Flor.INDICA) * 5)
	await ver(1, "prensa")
	var vagas: Array = p.predio.vitrine.duplicate()
	var estava: Dictionary = p.predio.arvore.duplicate()
	p.predio.arvore["prateleira"] = 2
	p.predio.vitrine = [haxixe, rosin, Progresso.Flor.INDICA]
	p.predio.precos = [1, 1, 1]
	await ver(0, "vitrine", "vitrine_extracoes")
	var ouro := p.ouro
	p.predio.vistoria = false
	p._movimento_da_loja(100.0)
	verificar("a vitrine vende extração, mais devagar que flor", p.tem(haxixe) == 3 and p.tem(rosin) == 3 and p.ouro > ouro)
	p.predio.vitrine = vagas
	p.predio.arvore = antes
	p.predio.arvore.merge(estava)
	p.predio.arvore.erase("rosin")
	p.predio.arvore["prateleira"] = antes.get("prateleira", 0)
	loja._ir(1, "prensa")


func _testar_turma(turma: Turma) -> void:
	var v := loja._vitrine
	verificar("os três estão juntos no quarto", turma.pessoas.all(func(b: Boneco) -> bool: return b.is_visible_in_tree()) and not v._bud.visible)
	for quem in 3:
		verificar("tocar em %s acha a pessoa certa" % Predio.TURMA[quem].nome, turma.em(v._no_quadro(turma.to_global(turma.pessoas[quem].position + Vector3.UP)), v._no_quadro) == quem)
	v.set_process(false)
	turma.calar()
	turma._monte.assign(range(Turma.CONVERSAS.size()))
	var falaram := {}
	var fora := 0
	var comeu := {}
	for i in 60 * 260:
		turma.avancar(1.0 / 60.0, v._no_quadro, v)
		if turma._falando >= 0:
			falaram[turma._texto.text] = turma._falando
			if i % 20 == 0:
				fora += int(not Rect2(Vector2.ZERO, v.size).encloses(turma._balao.get_rect()))
		if turma._para >= 0 and turma._voo > Turma.VOO:
			comeu[turma._para] = true
	v.set_process(true)
	verificar("todos conversam, sem repetir logo (%d falas)" % falaram.size(), [0, 1, 2].all(func(q: int) -> bool: return q in falaram.values()) and falaram.size() > 35)
	verificar("o balão fica sempre dentro da vitrine", fora == 0)
	verificar("o biscoito chega no Bud e no Ralado", comeu.has(0) and comeu.has(2))
	turma.calar()


func _testar_primeiro() -> void:
	await ver(1, "quente")
	loja._ir(1, "prensa")
	p.guardar_flores(Progresso.Flor.INDICA, 1, 12)
	loja._refazer()
	await _testar_prensa()
	loja._ir(1, "quarto")
	var antes := loja.clima.parte()
	verificar("cochilar muda a hora e descansa", await tocar("Cochilar") and loja.clima.parte() != antes and p.predio.cochilou)
	verificar("a pista do quartinho aparece com o bilhete", await tocar(Predio.PISTAS[0].botao) and p.predio.pistas[0])
	verificar("ele dorme no sofá e acorda sozinho", loja._vitrine.cochilando() and loja._vitrine.turma.pessoas.all(func(b: Boneco) -> bool: return b.dormindo))
	await esperar(Vitrine.COCHILO + 0.3)
	verificar("acordou e dá para cochilar de novo", not loja._vitrine.cochilando() and botao("Cochilar") != null)
	var melhorias: Dictionary = p.predio.arvore.duplicate()
	p.predio.arvore.erase("cida")
	p.predio.arvore.erase("ralado")
	loja._vitrine.tocou.emit(0)
	var apertado := Salas.estado("quarto", p)
	verificar("sem gente nova, tocar no sofá só avisa", p.predio.quem == 0 and loja._recado != "")
	p.predio.arvore["cida"] = 1
	loja._vitrine.tocou.emit(1)
	verificar("quem se libera faz o quarto crescer", Salas.estado("quarto", p) != apertado)
	var turma := loja._vitrine.turma
	verificar("tocar em alguém troca quem sai", p.predio.quem == 1 and turma._quem_vai == 1 and turma.presentes() == [0, 1])
	await ver(1, "quarto", "sofa_cida")
	loja._vitrine.tocou.emit(0)
	verificar("e volta para o Bud", p.predio.quem == 0 and turma._quem_vai == 0)
	p.predio.arvore = melhorias.duplicate()
	p.predio.arvore["cida"] = 1
	p.predio.arvore["ralado"] = 1
	await ver(1, "quarto")
	await _testar_turma(turma)
	p.predio.arvore = melhorias
	loja._refazer()
	await _testar_arvore(1)


func _testar_segundo() -> void:
	await _testar_arvore(2)
	p.ouro = 9000
	var frio: int = p.vasos_da(Predio.Sala.FRIA)[0]
	var quente: int = p.vasos_da(Predio.Sala.QUENTE)[0]
	verificar("a roxa só nasce na sala fria", not p.plantar(quente, Progresso.Flor.ROXA) and p.plantar(frio, Progresso.Flor.ROXA))
	for i: int in p.vasos_da(Predio.Sala.FRIA):
		p.plantar(i, Progresso.Flor.GEADA)
	for i: int in p.vasos_da(Predio.Sala.FRIA):
		p.vasos[i].falta = 0.0
	await ver(2, "fria")
	loja._ir(2, "bancada")
	verificar("a pista da bancada aparece", await tocar(Predio.PISTAS[1].botao) and p.predio.pistas[1])
	p.marcos.cruzar = true
	await ver(2, "bancada")
	loja._ir(2, "porta")
	loja._codigo = p.predio.codigo.map(func(n: int) -> int: return n % 9 + 1)
	await tocar("Tentar")
	verificar("código errado não abre", not p.predio.cofre)
	await ver(2, "porta", "porta_fechada")


func _testar_terraco() -> void:
	await _testar_arvore(3)
	for i: int in p.vasos_da(Predio.Sala.SOL):
		p.plantar(i, i % 3)
		p.vasos[i].falta = 0.0
	await ver(3, "sol")
	loja._ir(3, "antena")
	verificar("sem as peças a antena não conserta", not await tocar("Consertar") and not p.predio.antena)
	verificar("a pista da antena aparece", await tocar(Predio.PISTAS[2].botao) and p.predio.pistas[2])
	await ver(3, "antena", "antena_quebrada")
	loja._ir(2, "porta")
	loja._codigo = p.predio.codigo.duplicate()
	verificar("as três pistas abrem a porta", await tocar("Tentar") and p.predio.cofre and p.liberada(Progresso.Flor.HERANCA))
	await ver(2, "porta", "porta_aberta")
	p.receber()
	var f: Dictionary = p.predio.festa
	p.guardar_flores(f.flor, 3, 3)
	await ver(3, "festa")
	var ouro := p.ouro
	verificar("servir a festa paga", await tocar("Servir") and p.ouro > ouro and f.feita)
	await esperar(0.9)
	await foto("festa_feita")


func _testar_nomes() -> void:
	loja._ir(0)
	loja._abrir_nomes()
	loja._nome_da_loja.text = "Toca da Fumaça"
	loja._nome_do_cachorro.text = "Paçoca"
	await quadros(5)
	await foto("nomes")
	loja._batizar()
	await quadros(3)
	verificar("os nomes novos valem na loja e na vitrine", loja._titulo.text == "Toca da Fumaça" and loja._vitrine._letreiros[0].text + loja._vitrine._letreiros[1].text == "TOCA DAFUMAÇA")
	var lido := Progresso.new(ARQUIVO)
	verificar("tudo do prédio volta do arquivo", lido.predio == p.predio)
	verificar("as extrações voltam do arquivo", lido.tem(Extracao.codigo(Extracao.Tipo.ROSIN, Progresso.Flor.INDICA)) > 0)
	# Um arquivo de antes das extrações, com a prensa usada e a vitrine só de flores.
	var antigo := ConfigFile.new()
	antigo.load(ARQUIVO)
	var dados: Dictionary = antigo.get_value("predio", "dados")
	dados.erase("extratos")
	dados["prensado"] = true
	dados["vitrine"] = [Progresso.Flor.INDICA, -1, 999]
	antigo.set_value("predio", "dados", dados)
	antigo.save(ARQUIVO + ".antigo")
	lido = Progresso.new(ARQUIVO + ".antigo")
	verificar("progresso antigo abre e troca o prensado por um haxixe", lido.tem(Extracao.codigo(Extracao.Tipo.HAXIXE, Progresso.Flor.CASA)) == 1 and lido.predio.vitrine == [Progresso.Flor.INDICA, -1, -1])
	DirAccess.remove_absolute(ARQUIVO + ".antigo")
	await esperar(0.9)
	await foto("loja_nome_novo")


func _testar_partida() -> void:
	loja._aceita_em = 0
	loja._sair()
	for quem in Predio.TURMA.size():
		p.escalar(quem)
		jogo.reiniciar()
		jogo.set_process(false)
		verificar("%s sai com a sua arma e a ferramenta extra" % Predio.TURMA[quem].nome, is_instance_of(jogo.armas[0], Predio.TURMA[quem].arma) and jogo.armas.size() == 2)
		jogo.set_process(true)
		for i in 240:
			jogo.vida = jogo.vida_maxima()
			if not jogo.opcoes.is_empty():
				jogo.escolher(0)
			await process_frame
		await foto("partida_%d" % quem)
	verificar("as melhorias aumentam a vida", jogo.vida_maxima() > Principal.VIDA_MAXIMA)
	verificar("a fachada tem o nome novo", jogo.mapa.letreiro.text == "TOCA DA FUMAÇA")
	jogo.vida = 1.0
	jogo.morder(50)
	await quadros(10)
	verificar("a partida acabou", jogo.acabou)
	await foto("fim")


func _testar_cidade() -> void:
	p.predio.pecas = [false, false, false, false]
	p.cidade.atendidos = 2
	jogo.passear()
	await quadros(20)
	await foto("cidade")
	var passeio := jogo.passeio
	verificar("o cachorro tem nome", (passeio.figurantes[0] as Cachorro)._placa.text == "Paçoca")
	for i in Predio.PECAS_NA_CIDADE:
		jogo.jogador.position = passeio._pecas[i].position * Vector3(1, 0, 1) + Vector3(2.2, 0, 0)
		await quadros(20)
		await foto("peca_%d" % i)
		jogo.jogador.position = passeio._pecas[i].position * Vector3(1, 0, 1)
		await quadros(5)
		verificar("a peça %d se pega andando" % i, p.predio.pecas[i])
	p.ouro = 500
	var skate_antes: Dictionary = p.cidade.skate.duplicate()
	p.cidade.raros = 1
	p.cidade.peca_trocada = false
	passeio.falar(Passeio.Quem.ZE)
	for b: Button in passeio._conversa.find_children("*", "Button", true, false):
		if b.text == "Dar peixe":
			b.pressed.emit()
			break
	verificar("dar peixe pro Zé mostra o que se ganhou", p.cidade.skate != skate_antes and passeio._conversa.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == "Você ganhou" and not l.is_queued_for_deletion()))
	passeio.calar()
	verificar("o cabo e a válvula vêm dos vizinhos", passeio._itens_do_ze()[0].acao.call() and passeio._itens_da_cida()[0].acao.call())
	verificar("com as quatro peças a antena conserta", p.consertar_antena() and p.sabe_da_ronda(0) and p.sabe_da_ronda(1))
	loja.abrir(p)
	await ver(3, "antena", "antena_pronta")


func _fotografar() -> void:
	root.size = Vector2i(1280, 720)
	await quadros(5)
	for par: Array in [[0, "vitrine"], [0, "alcapao"], [1, "quarto"], [2, "fria"], [2, "arvore"], [3, "festa"], [3, "antena"]]:
		await ver(par[0], par[1], "deitado_" + par[1])
