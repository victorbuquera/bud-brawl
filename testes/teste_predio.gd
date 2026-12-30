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


func _testar_primeiro() -> void:
	await ver(1, "quente")
	loja._ir(1, "prensa")
	p.guardar_flores(Progresso.Flor.INDICA, 1, 12)
	loja._refazer()
	verificar("prensar gasta flores e deixa o dano pronto", await tocar("Prensar") and p.predio.prensado)
	verificar("a prensa mostra o que se ganhou", loja._recado.contains("+15%"))
	await ver(1, "prensa")
	loja._ir(1, "quarto")
	var antes := loja.clima.parte()
	verificar("cochilar muda a hora e descansa", await tocar("Cochilar") and loja.clima.parte() != antes and p.predio.cochilou)
	verificar("a pista do quartinho aparece com o bilhete", await tocar(Predio.PISTAS[0].botao) and p.predio.pistas[0])
	verificar("ele dorme no sofá e acorda sozinho", loja._vitrine.cochilando() and loja._vitrine._bud.dormindo)
	await esperar(Vitrine.COCHILO + 0.3)
	verificar("acordou e dá para cochilar de novo", not loja._vitrine.cochilando() and botao("Cochilar") != null)
	var melhorias: Dictionary = p.predio.arvore.duplicate()
	p.predio.arvore.erase("cida")
	p.predio.arvore.erase("ralado")
	loja._vitrine.tocou.emit()
	var apertado := Salas.estado("quarto", p)
	verificar("sem gente nova, tocar no sofá só avisa", p.predio.quem == 0 and loja._recado != "")
	p.predio.arvore["cida"] = 1
	loja._vitrine.tocou.emit()
	verificar("quem se libera faz o quarto crescer", Salas.estado("quarto", p) != apertado)
	verificar("tocar em quem está no sofá troca quem sai", p.predio.quem == 1 and loja._vitrine._no_corpo == 1)
	await ver(1, "quarto", "sofa_cida")
	loja._vitrine.tocou.emit()
	verificar("e volta para o Bud", p.predio.quem == 0 and loja._vitrine._no_corpo == 0)
	p.predio.arvore = melhorias
	await ver(1, "quarto")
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
