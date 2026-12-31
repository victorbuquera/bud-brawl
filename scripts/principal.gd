class_name Principal
extends Node3D

const CAPACIDADE := 4000
const HORDA_INICIAL := 8
const HORDA_MAXIMA := 600
## Tipos de tiro do C++.
const SEMENTE := 0
const FOGO := 1
const LAMINA := 2
const VIDA_MAXIMA := 100.0
## Daqui em diante a horda endurece com o tempo, mesmo que o jogador pare de subir
## de nível: por minuto passado, quanto ganha de vida, de mordida e de passo.
const APERTO_COMECA := 90.0
const APERTO_VIDA := 0.2
const APERTO_VIDA_DOBRA := 0.15
const APERTO_MORDIDA := 0.2
const APERTO_PASSO := 0.07
const APERTO_PASSO_MAXIMO := 1.3
## Multiplica o passo da horda comum desde o começo; o aperto vem por cima.
const PASSO_DA_HORDA := 1.25
## Quantas armas o Bud carrega de uma vez. Uma fusão libera um lugar.
const MAXIMO_DE_ARMAS := 6
const BONUS: Array[Dictionary] = [
	{ "chave": "couro", "titulo": "Casca grossa", "texto": "+15 de vida máxima,\ne já vem cheia.", "icone": preload("res://icones/coracao.svg") },
	{ "chave": "cafe", "titulo": "Café coado", "texto": "Todas as armas ficam\n6% mais rápidas.", "icone": preload("res://icones/cafe.svg") },
	{ "chave": "adubo", "titulo": "Adubo especial", "texto": "+8% de dano em tudo.", "icone": preload("res://icones/flor.svg") },
	{ "chave": "molas", "titulo": "Molas no pé", "texto": "A esquiva recarrega\n10% mais rápido.", "icone": preload("res://icones/esquiva.svg") },
]
const BONUS_MAXIMO := 5
## Trocas de cartas que toda partida já traz; a melhoria "troca" soma mais.
const TROCAS_GRATIS := 1
## Especiais do último nível da loja: Café da manhã e Muque.
const CURA_AO_SUBIR := 10.0
const ENTRE_PANCADAS := 100
const RAIO_DA_PANCADA := 4.5
## Parte da vida de um inimigo comum daquela hora.
const FORCA_DA_PANCADA := 0.5
const CURA_COMIDA := 20.0
## A esquiva vem da loja (Cadarço firme): por nível, a recarga na partida e a
## parte do tamanho da arrancada. No nível 0 não há esquiva.
const RECARGA_POR_NIVEL: Array[float] = [5.0, 5.0, 4.2, 3.4, 2.6, 1.8]
const ARRANCADA_POR_NIVEL: Array[float] = [0.6, 0.6, 0.7, 0.8, 0.9, 1.0]
const CURA_AGUA := 8.0
const INTERVALO_MORDIDA := 0.6
## Uma boca tira 10 de vida; quatro ou mais, 19.
const MORDIDA := 7.0
const MORDIDA_POR_BOCA := 3.0
const MAXIMO_ITENS_CHAO := 12
const CAMERA_BASE := Vector3(0, 17.3, 10)
const SEGUNDOS_AQUECENDO := 3.0
const SEGUNDOS_MEDINDO := 8.0
const PRIMEIRO_CERCO := 30.0
const ENTRE_CERCOS := 45.0
const AVISO_DO_CERCO := 2.0
## A música continua agitada por este tempo depois que o cerco fecha.
const DEPOIS_DO_CERCO := 10.0
const RAIO_DO_CERCO := 8.5
const PRIMEIRO_CHEFE := 60.0
const ENTRE_CHEFES := 90.0
const ENTRE_IMAS := 50.0
## De quantas vezes mais longe o ouro vem, por nível do Ímã de Pescador.
const IMA_POR_NIVEL: Array[float] = [1.0, 1.3]
const PRIMEIRO_PODER := 20.0
const ENTRE_PODERES := 35.0
const DURA_INDICA := 12.0
const DURA_SATIVA := 10.0
const DURA_BASEADO := 6.0
## No meio da horda o passo fica mais baixo que na cidade.
const PASSO_NA_PARTIDA := -5.0
## Vida por segundo, em cada nível do Chá da casa.
const CHA_DA_CASA := 0.2
## Com a indica só entra esta parte da mordida.
const COURO_GROSSO := 0.4
const PRESSA := 1.3
const CHEFES: Array[String] = ["Dom Nachão", "Batatona", "Palitossauro"]
const PERIGO := Color("ff4d5a")
const LUGAR_DA_FOLHA := Vector3(3.2, 0, -4.5)

var jogador := Jogador.new()
var armas: Array[Arma] = []
var itens: Array[ItemArma] = []
var itens_chao: Array[ItemChao] = []
## Onde a horda caiu no quadro passado; as armas que reagem a quedas leem daqui.
var quedas := PackedVector2Array()
var por_achar: Array[Script] = []
var vida := VIDA_MAXIMA
var acabou := false
var pausado := false
## Pausa sozinho ao sair do jogo; testes e medições rodam sem isso.
var pausa_ao_sair := false
var _pausou_em := 0
var _antes_da_loja: Array[int] = [0, 0, 0]
var progresso: Progresso
## Níveis das cartas de bônus desta partida.
var bonus := {}
## Se a horda já começou a endurecer nesta partida.
var _apertou := false
var _segundas_chances := 0
## Parte do ouro desta partida que já foi para a loja.
var _ouro_guardado := 0
var chefes := 0
var cercos := 0
var entregas := Entregas.new()
var clima := Clima.new()
var socorro := Socorro.new()
var desafio := Desafio.new()
var especiais := Especiais.new()
var efeitos := Efeitos.new()
var fagulhas := Fagulhas.new()
var sons := Sons.new()
var musica := Musica.new()
var controle := Controle.new()
var menu_som: MenuSom
var menu_saves: MenuSaves
## Só enquanto a tela de título está aberta.
var na_abertura: Titulo
## Trocar de jogo salvo recarrega a cena: ali já se escolheu jogar.
static var _sem_titulo := false
## A partida só estava rodando antes de abrir o menu se foi ele que pausou.
var _pausou_pelo_som := false
## No celular uma mão só basta: o dedo anda e o estilingue mira sozinho.
var tiro_automatico := OS.has_feature("mobile")
var tela := Tela.new()
var passeio := Passeio.new()
var passeando := false
var _duelo_avisado := false
var mapa := Mapa.new()
var camera := Camera3D.new()
var medidor := Medidor.new()
var horda: Horda
var _lotes_da_horda: Array[MultiMesh] = []
var modo_teste := false
var quantidade_teste := 1000
var medindo := false
var resultados: Array[Dictionary] = []
var nivel := 1
var opcoes: Array[Dictionary] = []
## Quantas vezes ainda dá para trocar as cartas nesta partida.
var trocas := 0
var _cartas_possiveis := 0

var _experiencia_do_nivel := 0
var _protegido := 0.0
## Um instante parado no impacto dos cortes fortes do Seda.
var _congelado := 0.0
## Com quantos abates sai a próxima pancada, e o que falta para ela descer.
var _proxima_pancada := ENTRE_PANCADAS
var _pancada := 0.0
var _tempo := 0.0
var _proximo_cerco := 0.0
var _cerco_avisado := false
var _proximo_chefe := 0.0
var _proximo_ima := 0.0
## Segundos que restam de cada item de poder.
var resistente := 0.0
var ligeiro := 0.0
var invencivel := 0.0
var _proximo_poder := 0.0
var _coroa := MeshInstance3D.new()
var _zoom := 1.0
var _proximo_texto := 0.0
var _aviso_ate := 0.0
var _ultimo_quadro := 0
var _passo := 0.0
var _ouro_visto := 0
var _experiencia_vista := 0


func _ready() -> void:
	# Teste, robô e medição rodam sem arquivo, para não mexer no progresso real.
	var de_verdade: bool = get_tree().get_script() == null and "--medir" not in OS.get_cmdline_user_args()
	progresso = Progresso.new(Saves.caminho(Saves.atual()) if de_verdade or Saves.pasta != Saves.PASTA else "")
	pausa_ao_sair = de_verdade
	get_tree().quit_on_go_back = false
	add_child(mapa)
	jogador.limite = Mapa.MEIA_ARENA
	add_child(jogador)
	add_child(controle)
	add_child(efeitos)
	add_child(fagulhas)
	add_child(sons)
	add_child(musica)
	entregas.jogo = self
	add_child(entregas)
	clima.jogo = self
	socorro.jogo = self
	desafio.jogo = self
	especiais.jogo = self
	add_child(clima)
	add_child(socorro)
	add_child(desafio)
	add_child(especiais)
	_coroa.mesh = Salgadinhos.coroa()
	_coroa.material_override = Malha.material()
	_coroa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_coroa.visible = false
	add_child(_coroa)
	add_child(tela)
	menu_som = MenuSom.new(sons, tela._tema)
	add_child(menu_som)
	menu_som.fechou.connect(_fechou_o_som)
	menu_saves = MenuSaves.new(sons, tela._tema)
	add_child(menu_saves)
	menu_som.saves_pedidos.connect(func() -> void: menu_saves.abrir(_partida_valendo(), na_abertura != null))
	menu_saves.escolhido.connect(trocar_de_save)
	passeio.jogo = self
	add_child(passeio)
	camera.fov = 50
	camera.near = 1.0
	camera.far = 160
	camera.current = true
	add_child(camera)
	_criar_horda()
	tela.teste_pedido.connect(definir_teste)
	tela.quantidade_pedida.connect(func(n: int) -> void:
		if not medindo:
			definir_quantidade(n))
	tela.nivel_pedido.connect(evoluir_armas)
	tela.medicao_pedida.connect(medir_tudo)
	tela.evolucao_escolhida.connect(escolher)
	tela.troca_pedida.connect(trocar_cartas)
	tela.recomeco_pedido.connect(recomecar)
	tela.pausa_pedida.connect(pausar)
	tela.volta_pedida.connect(continuar)
	tela.encerrar_pedido.connect(encerrar)
	tela.som_pedido.connect(abrir_menu_som)
	tela.loja.som_pedido.connect(abrir_menu_som)
	tela.loja_na_pausa_pedida.connect(_abrir_loja_na_pausa)
	tela.loja_pedida.connect(func() -> void: tela.loja.abrir(progresso))
	tela.loja.clima = clima
	tela.loja.passeio_pedido.connect(passear)
	tela.loja.mexeu.connect(func(som: String) -> void: sons.tocar(som))
	tela.loja.porta_aberta.connect(func() -> void:
		sons.tocar("porta")
		if pausado:
			_voltar_da_loja()
			return
		reiniciar()
		_ensinar())
	reiniciar()
	if de_verdade and not _sem_titulo:
		abrir_titulo()
	else:
		_comecar()
	_sem_titulo = false
	if "--medir" in OS.get_cmdline_user_args():
		definir_teste(true)
		await medir_tudo()
		get_tree().quit()


## Jogo novo cai direto na partida; quem já jogou começa pela loja.
func _comecar() -> void:
	_ensinar()
	if progresso.comecou():
		tela.loja.abrir(progresso)


## O bairro da partida fica de cenário, parado, até alguém apertar Jogar.
func abrir_titulo() -> void:
	na_abertura = Titulo.new(tela._tema)
	add_child(na_abertura)
	tela.hide()
	tela.marcas.hide()
	jogador.hide()
	mapa.letreiro.hide()
	na_abertura.jogar_pedido.connect(_sair_do_titulo)
	na_abertura.opcoes_pedidas.connect(abrir_menu_som)
	na_abertura.saves_pedidos.connect(func() -> void: menu_saves.abrir(false, true))


func _sair_do_titulo() -> void:
	if na_abertura == null:
		return
	sons.tocar("escolher")
	menu_saves.hide()
	menu_som.hide()
	na_abertura.queue_free()
	na_abertura = null
	tela.show()
	tela.marcas.show()
	jogador.show()
	mapa.letreiro.show()
	camera.look_at_from_position(CAMERA_BASE * _zoom, Vector3.ZERO)
	_comecar()


func _criar_horda() -> void:
	var material := Malha.material(1.0)
	var multis: Array[MultiMesh] = []
	for malha in Salgadinhos.malhas():
		multis.append(_novo_lote(malha, material))
	_lotes_da_horda = multis
	horda = Horda.new()
	var tiros: Array[MultiMesh] = [
		_novo_lote(Estilingue.semente(), Malha.material()),
		_novo_lote(Isqueiro.labareda(), Malha.material()),
		_novo_lote(Planta.lamina(), Malha.material()),
	]
	var gemas: Array[MultiMesh] = [
		_novo_lote(ItemChao.gema(), Malha.material(0.6)),
		_novo_lote(ItemChao.moeda(), Malha.material(0.6)),
	]
	horda.configurar(multis, tiros, gemas, CAPACIDADE, Mapa.MEIA_ARENA)
	horda.definir_obstaculos(mapa.obstaculos)


func _novo_lote(malha: Mesh, material: Material) -> MultiMesh:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	# Sem a cor por instância, o modo Compatibility lê lixo no lugar dela.
	multi.use_colors = true
	multi.use_custom_data = true
	multi.mesh = malha
	# Limites fixos evitam recalcular a caixa de milhares de instâncias por quadro.
	multi.custom_aabb = AABB(Vector3(-40, -1, -40), Vector3(80, 4, 80))
	var no := MultiMeshInstance3D.new()
	no.multimesh = multi
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)
	return multi


## A cidade é a mesma da partida, só que sem horda, armas nem relógio.
func passear() -> void:
	reiniciar()
	_recolher_armas()
	horda.definir_alvo(0)
	musica.tensa = false
	passeando = true
	# Na cidade quem anda é sempre o Bud: os outros já moram lá.
	jogador.vestir(Predio.TURMA[0])
	_aplicar_melhorias()
	tela._margem.hide()
	tela.marcas.hide()
	controle.area_esquiva = Rect2()
	_cuidar_dos_golpes()
	passeio.comecar()


func voltar_do_passeio() -> void:
	_parar_de_passear()
	tela.loja.abrir(progresso)


func _parar_de_passear() -> void:
	if passeando:
		passeando = false
		passeio.terminar()
		tela._margem.show()
		tela.marcas.show()


func _passear(dt: float) -> void:
	if passeio.ocupado() and not passeio.na_cesta():
		controle.soltar()
		jogador.direcao = Vector2.ZERO
		jogador.avancar(dt)
	elif passeio.na_cesta():
		controle.esquivar = false
		_andar(dt)
		passeio.cesta.cercar()
	else:
		_andar(dt)
	horda.avancar(dt, jogador.plano(), Vector2.ZERO, 0.0)
	fagulhas.avancar(dt)
	passeio.avancar(dt)
	var foco := jogador.position + passeio.desvio
	camera.position = foco + CAMERA_BASE * passeio.zoom
	camera.look_at(foco)


func reiniciar() -> void:
	_parar_de_passear()
	_duelo_avisado = false
	_tempo = 0.0
	nivel = 1
	_experiencia_do_nivel = 0
	_protegido = 0.0
	_congelado = 0.0
	acabou = false
	bonus.clear()
	_ouro_guardado = 0
	_segundas_chances = progresso.nivel("chance")
	trocas = TROCAS_GRATIS + progresso.nivel("troca")
	jogador.vestir(progresso.quem_vai())
	jogador.mostrar_rosto(0.0, progresso.oculos_no_rosto())
	mapa.letreiro.text = progresso.predio.nome_loja.to_upper()
	_aplicar_melhorias()
	vida = vida_maxima()
	camera.look_at_from_position(CAMERA_BASE * _zoom, Vector3.ZERO)
	chefes = 0
	cercos = 0
	_proximo_cerco = PRIMEIRO_CERCO
	_cerco_avisado = false
	_proximo_chefe = PRIMEIRO_CHEFE
	_proximo_ima = ENTRE_IMAS
	_proximo_poder = PRIMEIRO_PODER
	resistente = 0.0
	ligeiro = 0.0
	invencivel = 0.0
	jogador.pressa = 1.0
	_coroa.visible = false
	_proxima_pancada = ENTRE_PANCADAS
	_pancada = 0.0
	entregas.limpar()
	tela.marcas.limpar()
	tela.chefe("", -1.0)
	tela.fechar_fim()
	opcoes.clear()
	tela.fechar_escolha()
	jogador.chinelo = 0
	jogador.position = Vector3.ZERO
	jogador.levantar()
	controle.soltar()
	horda.limpar()
	quedas.clear()
	horda.definir_vida(vida_do_inimigo(1))
	horda.definir_pressa(PASSO_DA_HORDA)
	_apertou = false
	clima.limpar()
	socorro.limpar()
	desafio.limpar()
	especiais.limpar()
	efeitos.limpar()
	fagulhas.limpar()
	_ouro_visto = 0
	_experiencia_vista = 0
	horda.definir_anel(14.0, 18.0)
	_recolher_armas()
	equipar(progresso.quem_vai().arma.new())
	_equipar_da_loja()
	colocar_item(Folha.new(), LUGAR_DA_FOLHA)
	por_achar.assign([Isqueiro, Cachimbo, Vaso, Ventilador, Bastao, Dichavador, Gambiarra, Regador, Tesoura, Vaporizador, Trepadeira, Sementes, Bandeja, Polen])
	if progresso.arvore("ferramenta") > 0:
		var extra: Script = por_achar.pick_random()
		por_achar.erase(extra)
		equipar(extra.new())
	medidor.zerar()


## A Quantum Board é da loja: comprada uma vez, vai junto em toda partida.
func _equipar_da_loja() -> bool:
	if progresso.nivel("quantum") <= 0:
		return false
	var falta := not tem(QuantumBoard)
	if falta:
		equipar(QuantumBoard.new())
	if progresso.no_maximo("quantum") and arma(QuantumBoard).nivel == 0:
		arma(QuantumBoard).evoluir()
	return falta


## Ouro da partida que ainda não foi depositado na loja.
func ouro_na_mao() -> int:
	return maxi(0, horda.ouro() - _ouro_guardado)


func proteger(segundos: float) -> void:
	_protegido = maxf(_protegido, segundos)


func vida_maxima() -> float:
	return VIDA_MAXIMA + 10.0 * progresso.nivel("vida") + progresso.do_aquario("vida") + 15.0 * bonus.get("couro", 0) + (Progresso.VIDA_DO_ASTRAL if progresso.cidade.astral else 0.0) \
		+ 8.0 * progresso.arvore("raiz") + progresso.quem_vai().vida + (Predio.VIDA_DO_COCHILO if progresso.predio.cochilou else 0)


func _aplicar_melhorias() -> void:
	jogador.tenis = progresso.nivel("passo")
	# Os especiais são da rua: na cidade o dash também é pulo e manobra.
	jogador.tenis_embala = not passeando and progresso.no_maximo("passo")
	var cadarco: int = mini(progresso.nivel("esquiva"), RECARGA_POR_NIVEL.size() - 1)
	# Na cidade a esquiva também é pulo e manobra: ela fica inteira mesmo sem a melhoria.
	jogador.cabem = 1 if passeando else 2 if progresso.no_maximo("esquiva") else mini(cadarco, 1)
	jogador.arrancada = 1.0 if passeando else ARRANCADA_POR_NIVEL[cadarco]
	var recarga := minf(Jogador.RECARGA_ESQUIVA, RECARGA_POR_NIVEL[cadarco]) if passeando else RECARGA_POR_NIVEL[cadarco]
	jogador.nado = progresso.do_aquario("passo") + 0.02 * progresso.arvore("vento") + (0.0 if passeando else progresso.quem_vai().passo - 1.0)
	jogador.recarga_total = recarga * (1.0 - progresso.do_aquario("esquiva")) * (1.0 - 0.1 * bonus.get("molas", 0))
	horda.definir_fator_dano(1.0 + 0.05 * progresso.nivel("dano") + progresso.do_aquario("dano") + 0.08 * bonus.get("adubo", 0) \
		+ 0.04 * progresso.arvore("prensa"))
	horda.definir_ima(IMA_POR_NIVEL[mini(progresso.ima(), IMA_POR_NIVEL.size() - 1)])


func ganhar_bonus(chave: String) -> void:
	bonus[chave] = bonus.get(chave, 0) + 1
	_aplicar_melhorias()
	if chave == "couro":
		vida = vida_maxima()


func abates() -> int:
	return horda.abates()


func equipar(nova: Arma) -> void:
	nova.jogo = self
	armas.append(nova)
	add_child(nova)
	nova.equipar()


func colocar_item(nova: Arma, lugar: Vector3) -> void:
	var item := ItemArma.new(nova)
	item.position = lugar
	itens.append(item)
	add_child(item)


func cabe_arma() -> bool:
	return armas.size() < MAXIMO_DE_ARMAS


func pegar_item(item: ItemArma) -> void:
	itens.erase(item)
	equipar(item.arma)
	item.queue_free()


func arma(tipo: Script) -> Arma:
	for a in armas:
		if is_instance_of(a, tipo):
			return a
	return null


func tem(tipo: Script) -> bool:
	return arma(tipo) != null


## As plantas estão molhadas, pelo regador ou pela chuva.
func regando() -> bool:
	return tem(Regador) or clima.tipo == Clima.Tipo.CHUVA


func ganhar_arma(tipo: Script) -> void:
	por_achar.erase(tipo)
	var nova: Arma = tipo.new()
	equipar(nova)
	_anunciar(nova)


func _anunciar(nova: Arma) -> void:
	var texto := "Achou: %s!" % nova.nome()
	for combo in Combos.que_completam(nova.get_script(), armas):
		texto += "\nCombo: %s!" % combo.nome
	avisar(texto, 3.5, nova.icone())
	sons.tocar("achou")


func soltar_item(tipo: ItemChao.Tipo, onde: Vector2) -> void:
	var item := ItemChao.new(tipo)
	item.position = Vector3(onde.x, 0, onde.y)
	itens_chao.append(item)
	add_child(item)


func usar_item(tipo: ItemChao.Tipo) -> void:
	match tipo:
		ItemChao.Tipo.COMIDA:
			vida = minf(vida_maxima(), vida + CURA_COMIDA)
			fagulhas.estourar(jogador.position + Vector3.UP, 12, Fagulhas.VERDES, 3.0, 0.13, 0.7, 4.0)
			sons.tocar("comida")
			avisar("Comida de verdade! +%d de vida" % CURA_COMIDA, 1.5)
		ItemChao.Tipo.IMA:
			horda.atrair_gemas()
			efeitos.onda(jogador.plano(), 7.0, Color(1.0, 0.35, 0.4, 0.7))
			sons.tocar("ima")
			avisar("Ímã! Vem tudo para você.", 1.8, preload("res://icones/ima.svg"))
		ItemChao.Tipo.BAU:
			_abrir_bau()
		ItemChao.Tipo.AVIAO:
			socorro.chamar_aviao()
		ItemChao.Tipo.FUMACA:
			socorro.soltar_fumaca()
		ItemChao.Tipo.AGUA:
			especiais.beber()
			vida = minf(vida_maxima(), vida + CURA_AGUA)
			fagulhas.estourar(jogador.position + Vector3.UP, 14, Fagulhas.BRILHO, 3.5, 0.15, 0.7, 5.0)
			sons.tocar("agua")
			avisar("Água! A língua voltou.", 1.8, preload("res://icones/agua.svg"), Tela.AZUL)
		ItemChao.Tipo.INDICA:
			resistente = DURA_INDICA
			_ganhar_poder("Indica! Couro grosso:\nmordida dói bem menos.", preload("res://icones/indica.svg"), Fagulhas.INDICA)
		ItemChao.Tipo.SATIVA:
			ligeiro = DURA_SATIVA
			_ganhar_poder("Sativa! Pés e armas\nmais rápidos.", preload("res://icones/sativa.svg"), Fagulhas.SATIVA)
		ItemChao.Tipo.BASEADO:
			invencivel = DURA_BASEADO
			_ganhar_poder("Baseado! Ninguém te\nmorde por %d segundos." % DURA_BASEADO, preload("res://icones/baseado.svg"), Fagulhas.PAPEL)


func _ganhar_poder(texto: String, icone: Texture2D, cores: Array[Color]) -> void:
	sons.tocar("poder")
	fagulhas.estourar(jogador.position + Vector3.UP, 24, cores, 4.5, 0.18, 0.8, 3.0)
	efeitos.onda(jogador.plano(), 3.0, Color(cores[0], 0.8))
	jogador.comemorar()
	avisar(texto, 2.5, icone)


func _cuidar_dos_poderes(dt: float) -> void:
	resistente = maxf(0.0, resistente - dt)
	ligeiro = maxf(0.0, ligeiro - dt)
	invencivel = maxf(0.0, invencivel - dt)
	jogador.pressa = PRESSA if ligeiro > 0.0 else 1.0
	vida = minf(vida_maxima(), vida + CHA_DA_CASA * progresso.arvore("cha") * dt)
	for par: Array in [[resistente, Fagulhas.INDICA], [ligeiro, Fagulhas.SATIVA], [invencivel, Fagulhas.PAPEL]]:
		if par[0] > 0.0 and randf() < dt * 28.0:
			var volta := Vector2.from_angle(randf() * TAU) * 0.6
			var cores: Array[Color] = par[1]
			fagulhas.soltar(jogador.position + Vector3(volta.x, 0.2, volta.y), Vector3(volta.x * 0.4, 1.8, volta.y * 0.4), cores.pick_random(), 0.15, 0.7, -0.5)


func _abrir_bau() -> void:
	var evoluiveis := armas.filter(func(a: Arma) -> bool: return a.proxima_evolucao() != "")
	var bau := preload("res://icones/bau.svg")
	sons.tocar("conquista")
	if evoluiveis.is_empty():
		horda.soltar_ouro(jogador.plano(), 50)
		avisar("Tudo no máximo: +50 de ouro!", 2.5, bau, Tela.OURO)
		return
	var sorteada: Arma = evoluiveis.pick_random()
	var ganhos := sorteada.bonus_maximo() if sorteada.nivel + 1 == sorteada.maximo() else sorteada.melhora().replace("  ·  ", "\n")
	if sorteada.jeito(sorteada.nivel + 1) != "":
		ganhos = "Jeito novo: " + sorteada.jeito(sorteada.nivel + 1)
	efeitos.onda(jogador.plano(), 3.5, Color(1.0, 0.82, 0.25, 0.8))
	avisar("O baú evoluiu: %s!\n%s" % [sorteada.nome(), ganhos], 4.5, sorteada.icone(), Tela.OURO)
	festejar(26)
	evoluir_arma(sorteada)


func evoluir_arma(qual: Arma) -> void:
	qual.evoluir()
	_conferir_fusoes()


func _conferir_fusoes() -> void:
	for fusao in Combos.fusoes():
		# A fusão pronta também é uma Folha; só a original pode se fundir.
		var partes: Array = fusao.armas.map(func(t: Script) -> Arma:
			var achada := arma(t)
			return achada if achada and achada.get_script() == t else null)
		if not partes.all(func(a: Arma) -> bool: return a != null and a.nivel >= a.maximo()):
			continue
		for parte: Arma in partes:
			parte.desequipar()
			armas.erase(parte)
			parte.queue_free()
		var nova: Arma = fusao.vira.new()
		equipar(nova)
		efeitos.onda(jogador.plano(), 6.0, Color(1.0, 0.5, 0.1, 0.9))
		festejar(40)
		sons.tocar("explosao")
		sons.tocar("conquista")
		avisar("%s viraram\n%s!" % [" e ".join(partes.map(func(a: Arma) -> String: return a.nome())), nova.nome()], 4.0, nova.icone(), Tela.OURO)


## Um lugar da arena sem obstáculo, a uma distância do personagem.
func ponto_livre(perto: float, longe: float) -> Vector2:
	var centro := jogador.plano()
	var limite := Mapa.MEIA_ARENA - 2.0
	var melhor := centro
	for i in 60:
		var ponto := (centro + Vector2.from_angle(randf() * TAU) * randf_range(perto, longe)).clampf(-limite, limite)
		if horda.afastar(ponto, 0.9) != ponto:
			continue
		if ponto.distance_to(centro) >= perto:
			return ponto
		if ponto.distance_to(centro) > melhor.distance_to(centro):
			melhor = ponto
	return melhor


func cercar() -> void:
	cercos += 1
	var centro := jogador.plano()
	horda.cercar(centro, RAIO_DO_CERCO, mini(46, 16 + 5 * cercos))
	efeitos.onda(centro, RAIO_DO_CERCO, Color(1.0, 0.25, 0.3, 0.75))


func soltar_chefe() -> void:
	chefes += 1
	horda.soltar_chefe(ponto_livre(10.0, 12.0), (30.0 + 25.0 * chefes) * vida_da_horda() / 2.0)
	sons.tocar("chefe")
	avisar("%s chegou!" % _nome_do_chefe(), 3.0, preload("res://icones/chefe.svg"), PERIGO)


func _nome_do_chefe() -> String:
	return CHEFES[(chefes - 1) % CHEFES.size()]


func _cuidar_dos_eventos() -> void:
	if not _duelo_avisado and progresso.cidade.duelo == "valendo" and _tempo >= progresso.alvo_do_duelo():
		_duelo_avisado = true
		sons.tocar("conquista")
		avisar("Aposta ganha!\nO Caio Gourmet te deve na cidade.", 3.5, preload("res://icones/ouro.svg"), Tela.OURO)
	if _tempo >= _proximo_cerco - AVISO_DO_CERCO and not _cerco_avisado:
		_cerco_avisado = true
		sons.tocar("cerco")
		avisar("Ataque de larica!\nEles vão te cercar.", AVISO_DO_CERCO + 1.0, preload("res://icones/larica.svg"), PERIGO)
	if _tempo >= _proximo_cerco:
		_proximo_cerco += ENTRE_CERCOS
		_cerco_avisado = false
		cercar()
	if _tempo >= _proximo_chefe and horda.chefe() == null:
		_proximo_chefe = _tempo + ENTRE_CHEFES
		soltar_chefe()
	if _tempo >= _proximo_poder:
		_oferecer_poder()
	if _tempo >= _proximo_ima:
		_proximo_ima = _tempo + ENTRE_IMAS
		if not itens_chao.any(func(i: ItemChao) -> bool: return i.tipo == ItemChao.Tipo.IMA):
			soltar_item(ItemChao.Tipo.IMA, ponto_livre(6.0, 9.0))


func _oferecer_poder() -> void:
	const FLORES: Array[ItemChao.Tipo] = [ItemChao.Tipo.INDICA, ItemChao.Tipo.SATIVA]
	_proximo_poder = _tempo + ENTRE_PODERES
	if not itens_chao.any(func(i: ItemChao) -> bool: return i.tipo in [ItemChao.Tipo.INDICA, ItemChao.Tipo.SATIVA, ItemChao.Tipo.BASEADO]):
		soltar_item(ItemChao.Tipo.BASEADO if randf() < 0.2 else FLORES.pick_random(), ponto_livre(6.0, 9.0))


func _mostrar_chefe() -> void:
	var queda: Variant = horda.tirar_queda_do_chefe()
	if queda != null:
		soltar_item(ItemChao.Tipo.BAU, queda)
		efeitos.onda(queda, 5.0, Color(1.0, 0.82, 0.25, 0.9))
		fagulhas.estourar(Vector3(queda.x, 1.2, queda.y), 45, Fagulhas.MIGALHAS, 8.0, 0.28, 1.0)
		sons.tocar("explosao", 0.7)
		avisar("%s caiu! Pegue o baú." % _nome_do_chefe(), 3.0, preload("res://icones/bau.svg"), Tela.OURO)
	var chefe: Variant = horda.chefe()
	_coroa.visible = chefe != null
	if chefe == null:
		tela.chefe("", -1.0)
		return
	tela.chefe(_nome_do_chefe(), maxf(chefe.z, 0.0))
	var onde := Vector3(chefe.x, 0, chefe.y)
	# O salgadinho é inclinado para trás, então o topo fica atrás do pé.
	_coroa.position = onde - onde.direction_to(jogador.position) * 1.25 + Vector3.UP * (3.05 + absf(sin(_tempo * 9.0)) * 0.25)
	_coroa.rotation.y = _tempo * 1.5


func _cuidar_dos_itens() -> void:
	for item in itens_chao.duplicate():
		if jogador.position.distance_to(item.position) < ItemChao.RAIO:
			itens_chao.erase(item)
			item.queue_free()
			usar_item(item.tipo)
	quedas = horda.tirar_mortes()
	for onde in quedas:
		sons.croc()
		fagulhas.estourar(Vector3(onde.x, 0.6, onde.y), 6, Fagulhas.MIGALHAS, 3.6, 0.13, 0.5)
		if modo_teste or itens_chao.size() >= MAXIMO_ITENS_CHAO:
			continue
		var sorte := randf()
		if sorte < 0.006:
			soltar_item(ItemChao.Tipo.IMA, onde)
		elif sorte < 0.012:
			soltar_item(ItemChao.Tipo.COMIDA, onde)


## Muque no máximo: a cada tantos abates ele pula, e a descida bate no chão.
func _cuidar_da_pancada(dt: float) -> void:
	if _pancada > 0.0:
		_pancada -= dt
		if _pancada <= 0.0:
			var centro := jogador.plano()
			horda.empurrar(centro, Vector2.DOWN, RAIO_DA_PANCADA, PI, 24.0)
			horda.golpear_cone(centro, Vector2.DOWN, RAIO_DA_PANCADA, PI, vida_da_horda() * FORCA_DA_PANCADA, false, 0.0)
			efeitos.onda(centro, RAIO_DA_PANCADA, Color(1.0, 0.72, 0.3, 0.85))
			fagulhas.estourar(jogador.position + Vector3.UP * 0.2, 26, Fagulhas.POEIRA, 7.0, 0.2, 0.5)
			especiais.tremor = maxf(especiais.tremor, Especiais.DURA_TREMOR * 0.5)
			sons.tocar("explosao", 0.7)
	elif abates() >= _proxima_pancada and progresso.no_maximo("dano"):
		_proxima_pancada = abates() - abates() % ENTRE_PANCADAS + ENTRE_PANCADAS
		_pancada = Boneco.DURACAO_DO_SALTO
		jogador.comemorar()


func morder(quantos: int) -> void:
	machucar((MORDIDA + MORDIDA_POR_BOCA * minf(quantos, 4.0)) * (1.0 + APERTO_MORDIDA * aperto()), "A larica venceu!")


## Devolve se o golpe entrou.
func machucar(dano: float, culpa: String) -> bool:
	if modo_teste or _protegido > 0.0 or invencivel > 0.0 or jogador.esquivando > 0.0:
		return false
	_protegido = INTERVALO_MORDIDA
	vida -= dano * (COURO_GROSSO if resistente > 0.0 else 1.0)
	jogador.mordido()
	sons.tocar("mordida")
	if vida <= 0.0 and _segundas_chances > 0:
		_segundas_chances -= 1
		vida = vida_maxima() * 0.5
		_protegido = 2.0
		horda.empurrar(jogador.plano(), Vector2.DOWN, 6.0, PI, 26.0)
		efeitos.onda(jogador.plano(), 6.0, Color(0.5, 1.0, 0.45, 0.8))
		sons.tocar("conquista")
		avisar("Segunda chance!\nLevanta que tem entrega.", 2.5, preload("res://icones/coracao.svg"), Tela.VERDE)
	elif vida <= 0.0:
		jogador.cair()
		sons.tocar("fim")
		_acabar(culpa)
	return true


func _acabar(titulo: String) -> void:
	acabou = true
	var guardou := progresso.fechar_partida(horda.ouro() - _ouro_guardado, _tempo, horda.experiencia(), entregas.feitas)
	controle.soltar()
	tela.mostrar_fim(nivel, abates(), horda.ouro(), entregas.feitas, int(_tempo), titulo, guardou)


func pausar() -> void:
	if na_abertura != null or passeando or pausado or acabou or medindo or not opcoes.is_empty() or tela.loja.visible:
		return
	pausado = true
	_pausou_em = Time.get_ticks_msec()
	controle.soltar()
	tela.mostrar_pausa(true, not modo_teste)


func abrir_menu_som() -> void:
	if medindo or menu_som.visible:
		return
	if not pausado:
		pausar()
		_pausou_pelo_som = pausado
	controle.soltar()
	menu_som.abrir()


func _fechou_o_som() -> void:
	if _pausou_pelo_som:
		_pausou_pelo_som = false
		continuar()


func continuar() -> void:
	if not pausado:
		return
	pausado = false
	if _aviso_ate > 0.0:
		_aviso_ate += (Time.get_ticks_msec() - _pausou_em) / 1000.0
	controle.soltar()
	tela.mostrar_pausa(false)


## O ouro juntado até aqui já vale na loja, sem precisar perder antes.
func _abrir_loja_na_pausa() -> void:
	if not pausado or modo_teste:
		return
	progresso.guardar(horda.ouro() - _ouro_guardado)
	_ouro_guardado = horda.ouro()
	_antes_da_loja = [vida_maxima(), progresso.nivel("chance"), progresso.nivel("troca")]
	tela.loja.abrir(progresso, true)


## O que foi comprado passa a valer nesta mesma partida.
func _voltar_da_loja() -> void:
	_aplicar_melhorias()
	vida = minf(vida_maxima(), vida + vida_maxima() - _antes_da_loja[0])
	_segundas_chances += progresso.nivel("chance") - _antes_da_loja[1]
	trocas += progresso.nivel("troca") - _antes_da_loja[2]
	if _equipar_da_loja():
		_atualizar_textos()


## Fecha a partida pela pausa: o ouro juntado fica, como na derrota.
func encerrar() -> void:
	if pausado and not modo_teste:
		continuar()
		_acabar("Fim do expediente!")


func _notification(aviso: int) -> void:
	if not is_node_ready():
		return
	if aviso == NOTIFICATION_WM_GO_BACK_REQUEST:
		if menu_saves.visible:
			menu_saves.fechar()
		elif menu_som.visible:
			menu_som.fechar()
		elif na_abertura != null:
			get_tree().quit()
		elif tela.loja.visible and (pausado or tela.loja.cuidando()):
			tela.loja._sair()
		elif passeando and passeio.ocupado():
			passeio.largar()
		elif passeando:
			passeio.entrar_na_loja()
		elif pausado:
			continuar()
		elif acabou or tela.loja.visible:
			get_tree().quit()
		else:
			pausar()
	elif pausa_ao_sair and (aviso == NOTIFICATION_APPLICATION_FOCUS_OUT or aviso == NOTIFICATION_APPLICATION_PAUSED):
		pausar()
		_anotar_partida()


## O celular pode encerrar o jogo em segundo plano sem avisar de novo.
func _anotar_partida() -> void:
	if _partida_valendo():
		progresso.anotar_partida(ouro_na_mao(), _tempo, horda.experiencia(), entregas.feitas)


func _partida_valendo() -> bool:
	return _tempo > 0.0 and not (acabou or passeando or modo_teste or medindo)


## Larga este jogo como se o aparelho tivesse fechado e abre o outro do zero.
func trocar_de_save(qual: int) -> void:
	if na_abertura != null and qual == Saves.atual():
		_sair_do_titulo()
		return
	if progresso._arquivo == "" or qual == Saves.atual():
		return
	_anotar_partida()
	if Saves.escolher(qual):
		_sem_titulo = true
		get_tree().reload_current_scene()


func recomecar() -> void:
	if acabou:
		reiniciar()
		_ensinar()


static func vida_do_inimigo(n: int) -> float:
	return 2.0 + 0.2 * (n - 1)


## Minutos de aperto até agora.
func aperto() -> float:
	return 0.0 if modo_teste else maxf(0.0, _tempo - APERTO_COMECA) / 60.0


func vida_da_horda() -> float:
	var m := aperto()
	return vida_do_inimigo(nivel) * (1.0 + APERTO_VIDA * m + APERTO_VIDA_DOBRA * m * m)


func _apertar() -> void:
	horda.definir_vida(vida_da_horda())
	horda.definir_pressa(PASSO_DA_HORDA * minf(APERTO_PASSO_MAXIMO, 1.0 + APERTO_PASSO * aperto()))
	if not _apertou and aperto() > 0.0:
		_apertou = true
		sons.tocar("cerco")
		avisar("A larica apertou!\nDaqui pra frente só piora.", 3.0, preload("res://icones/larica.svg"), PERIGO)


static func experiencia_para_subir(n: int) -> int:
	return 6 + 5 * n


func escolher(i: int) -> void:
	if i >= opcoes.size():
		return
	var aplicar: Callable = opcoes[i].aplicar
	opcoes.clear()
	tela.fechar_escolha()
	sons.tocar("escolher")
	aplicar.call()
	festejar(18)


func _conferir_nivel() -> void:
	var falta := experiencia_para_subir(nivel)
	if horda.experiencia() - _experiencia_do_nivel >= falta:
		var novas := _montar_opcoes()
		if novas.is_empty():
			tela.progresso(1.0)
			return
		_experiencia_do_nivel += falta
		nivel += 1
		if progresso.no_maximo("vida"):
			vida = minf(vida_maxima(), vida + CURA_AO_SUBIR)
			fagulhas.estourar(jogador.position + Vector3.UP, 12, Fagulhas.VERDES, 3.0, 0.13, 0.7, 2.0)
		opcoes = novas
		controle.soltar()
		_proximo_texto = 0.0
		_atualizar_textos()
		_oferecer_cartas()
		sons.tocar("nivel")
	tela.progresso(clampf(float(horda.experiencia() - _experiencia_do_nivel) / experiencia_para_subir(nivel), 0.0, 1.0))


## Sem outra carta para pôr no lugar, o botão de trocar nem aparece.
func _oferecer_cartas() -> void:
	tela.oferecer(opcoes, trocas if _cartas_possiveis > opcoes.size() else -1)


func trocar_cartas() -> void:
	if opcoes.is_empty() or trocas <= 0 or _cartas_possiveis <= opcoes.size():
		return
	trocas -= 1
	opcoes = _montar_opcoes(opcoes.map(func(o: Dictionary) -> String: return o.titulo), progresso.no_maximo("troca"))
	_oferecer_cartas()
	sons.tocar("esquiva", 1.3)


## As cartas de `fora` só voltam se não houver outras que cheguem. `com_evolucao`
## garante uma evolução de arma, se houver alguma que não estava em `fora`.
func _montar_opcoes(fora := [], com_evolucao := false) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var planejados := Bolador.tipos(progresso.cidade.celular.plano)
	for a in armas:
		var texto := a.proxima_evolucao()
		if texto != "":
			lista.append({ "titulo": a.nome(), "texto": texto.get_slice("\n", 1), "numeros": a.melhora(), "ganhos": a.ganhos(), "fusoes": Combos.contas_de_fusao(a.get_script()), "premio": a.bonus_maximo() if a.nivel + 1 == a.maximo() else "", "jeito": a.jeito(a.nivel + 1), "icone": a.icone(), "nivel": a.nivel, "maximo": a.maximo(), "nova": false, "climas": clima.que_ajudam(a.get_script()), "aplicar": evoluir_arma.bind(a) })
	for tipo in (por_achar if cabe_arma() else []):
		var nova: Arma = tipo.new()
		var pares: Array[Dictionary] = []
		for combo in Combos.que_completam(tipo, armas):
			pares.append({ "nome": combo.nome, "com": Combos.icone_de(combo.armas[1 - combo.armas.find(tipo)]) })
		lista.append({ "titulo": nova.nome(), "texto": nova.apresentacao(), "icone": nova.icone(), "nivel": -1, "maximo": nova.maximo(), "nova": true, "combos": pares, "fusoes": Combos.contas_de_fusao(tipo), "climas": clima.que_ajudam(tipo), "aplicar": ganhar_arma.bind(tipo), "plano": tipo in planejados })
		nova.free()
	if jogador.chinelo < Jogador.CHINELO_MAXIMO:
		lista.append({ "titulo": "Chinelo", "icone": preload("res://icones/chinelo.svg"), "nivel": jogador.chinelo - 1, "maximo": Jogador.CHINELO_MAXIMO - 1, "nova": false, "etiqueta": "BÔNUS %d DE %d" % [jogador.chinelo + 1, Jogador.CHINELO_MAXIMO], "texto": "Anda 8% mais rápido.", "aplicar": func() -> void: jogador.chinelo += 1 })
	for b in BONUS:
		var atual: int = bonus.get(b.chave, 0)
		# Sem esquiva, a carta que a recarrega não faz nada.
		if atual < BONUS_MAXIMO and (b.chave != "molas" or jogador.cabem > 0):
			lista.append({ "titulo": b.titulo, "texto": b.texto, "icone": b.icone, "nivel": atual - 1, "maximo": BONUS_MAXIMO - 1, "nova": false, "etiqueta": "BÔNUS %d DE %d" % [atual + 1, BONUS_MAXIMO], "aplicar": ganhar_bonus.bind(b.chave) })
	Bolador.embaralhar(lista, Bolador.PESO[mini(progresso.bolador(), Bolador.PESO.size() - 1)])
	_cartas_possiveis = lista.size()
	var novas := lista.filter(func(o: Dictionary) -> bool: return o.titulo not in fora)
	var saem := (novas + lista.filter(func(o: Dictionary) -> bool: return o.titulo in fora)).slice(0, 3)
	# Só as evoluções têm `numeros`.
	if com_evolucao and not saem.any(func(o: Dictionary) -> bool: return o.has("numeros") and o.titulo not in fora):
		var evolucoes := novas.filter(func(o: Dictionary) -> bool: return o.has("numeros"))
		if not evolucoes.is_empty():
			saem[-1] = evolucoes[0]
	return saem


## O que está no plano e ainda não veio. Com as mãos cheias, não falta nada.
func _falta_do_plano() -> Array[Script]:
	var faltam: Array[Script] = []
	if cabe_arma():
		faltam.assign(Bolador.tipos(progresso.cidade.celular.plano).filter(func(t: Script) -> bool:
			return t in por_achar or (t == Folha and not tem(Folha))))
	return faltam


func evoluir_armas() -> void:
	for a in armas:
		a.evoluir()
	_conferir_fusoes()


## Confete e pulinho do herói.
func festejar(quantos: int) -> void:
	jogador.comemorar()
	fagulhas.estourar(jogador.position + Vector3.UP * 1.4, quantos, Fagulhas.FESTA, 5.0, 0.15, 0.9, 8.0, 0.6)


func _soltar_fagulhas(golpes: PackedFloat32Array, dt: float) -> void:
	for i in mini(golpes.size() / 4, 14):
		var fogo := golpes[i * 4 + 3] > 0.0
		if not fogo:
			sons.tocar("acerto")
		fagulhas.estourar(Vector3(golpes[i * 4], 0.8, golpes[i * 4 + 1]), 2, Fagulhas.FOGO if fogo else Fagulhas.MIGALHAS, 2.6, 0.09, 0.3, -1.0 if fogo else 7.0)
	if horda.ouro() > _ouro_visto:
		sons.tocar("ouro")
		tela.marcas.ganhar_ouro(horda.ouro() - _ouro_visto)
		fagulhas.estourar(jogador.position + Vector3.UP * 0.9, 9, Fagulhas.OURO, 3.2, 0.14, 0.55, 3.0)
	elif horda.experiencia() > _experiencia_vista:
		sons.gema()
		fagulhas.estourar(jogador.position + Vector3.UP * 0.7, 3, Fagulhas.BRILHO, 2.0, 0.09, 0.4, 2.0)
	_ouro_visto = horda.ouro()
	_experiencia_vista = horda.experiencia()
	_passo -= dt * jogador.direcao.length()
	if _passo <= 0.0:
		_passo = 0.11
		var atras := jogador.direcao.normalized() * -0.3
		var cores := Fagulhas.VENTO if jogador.embalado() else Fagulhas.POEIRA
		fagulhas.soltar(jogador.position + Vector3(atras.x + randf_range(-0.15, 0.15), 0.1, atras.y), Vector3(atras.x * 2.0, 0.9, atras.y * 2.0), cores.pick_random(), 0.15, 0.4, 1.5)


func ponto_no_chao(na_tela_px: Vector2) -> Vector2:
	var origem := camera.project_ray_origin(na_tela_px)
	var raio := camera.project_ray_normal(na_tela_px)
	var p := origem - raio * (origem.y / raio.y)
	return Vector2(p.x, p.z)


func _recolher_armas() -> void:
	for a in armas:
		a.desequipar()
		a.queue_free()
	armas.clear()
	for item in itens:
		item.queue_free()
	itens.clear()
	for item in itens_chao:
		item.queue_free()
	itens_chao.clear()


func definir_teste(ligado: bool) -> void:
	if medindo and not ligado:
		tela.mostrar_teste(true)
		return
	modo_teste = ligado
	tela.mostrar_teste(ligado)
	# No PC, sem V-Sync o FPS mostra a folga real em vez da taxa do monitor.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if ligado else DisplayServer.VSYNC_ENABLED)
	reiniciar()
	if ligado:
		_pegar_tudo()
		definir_quantidade(quantidade_teste)
	else:
		_ensinar()


func _pegar_tudo() -> void:
	for item in itens.duplicate():
		pegar_item(item)
	for tipo in por_achar.duplicate():
		ganhar_arma(tipo)
	if not tem(QuantumBoard):
		equipar(QuantumBoard.new())


func _ensinar() -> void:
	var texto := "Deslize o dedo para andar." if OS.has_feature("mobile") else "WASD anda, clique atira."
	if progresso.nivel("esquiva") > 0:
		texto = "Deslize o dedo para andar.\nToque com outro dedo para esquivar." if OS.has_feature("mobile") else "WASD anda, clique atira, espaço esquiva."
	avisar(texto, 5.0)


func definir_quantidade(n: int) -> void:
	quantidade_teste = n
	horda.definir_alvo(0)
	horda.definir_anel(3.0, _raio_multidao(n))
	horda.definir_alvo(n)
	medidor.zerar()


func medir_tudo() -> void:
	if medindo:
		return
	medindo = true
	resultados.clear()
	for i in 10:
		evoluir_armas()
	var automatico_antes := tiro_automatico
	tiro_automatico = true
	for n in Tela.QUANTIDADES:
		definir_quantidade(n)
		await get_tree().create_timer(SEGUNDOS_AQUECENDO).timeout
		medidor.zerar()
		await get_tree().create_timer(SEGUNDOS_MEDINDO).timeout
		var r := medidor.resumo()
		r.inimigos = n
		r.na_tela = na_tela()
		r.desenhos = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		resultados.append(r)
		print("MEDIDA inimigos=%d na_tela=%d fps=%.1f fps_1pc=%.1f pior_ms=%.2f cpp_ms=%.3f desenhos=%d" % [n, r.na_tela, r.fps, r.fps_1pc, r.pior_ms, r.cpp_ms, r.desenhos])
	var linhas := PackedStringArray(["Inimigos: FPS médio / 1% piores"])
	for r in resultados:
		linhas.append("%d: %.0f / %.0f" % [r.inimigos, r.fps, r.fps_1pc])
	avisar("\n".join(linhas), 60.0)
	tiro_automatico = automatico_antes
	medindo = false


func na_tela() -> int:
	var n := 0
	for p in horda.posicoes():
		if camera.is_position_in_frustum(Vector3(p.x, 0.4, p.y)):
			n += 1
	return n


func _process(dt: float) -> void:
	var agora := Time.get_ticks_usec()
	var quadro_ms := (agora - _ultimo_quadro) / 1000.0
	var primeiro := _ultimo_quadro == 0
	_ultimo_quadro = agora
	if na_abertura != null:
		controle.soltar()
		na_abertura.avancar(minf(dt, 0.05), camera)
		return
	musica.baixinho = not menu_som.visible and (pausado or acabou or not opcoes.is_empty() or tela.loja.visible or passeio.ouvindo_violao())
	musica.calada = passeio.tocando_na_gangorra()
	if tela.loja.visible or pausado:
		controle.soltar()
		return
	if not opcoes.is_empty():
		controle.esquivar = false
		return
	dt = minf(dt, 0.05)
	if acabou:
		jogador.avancar_queda(dt)
		return
	if passeando:
		_passear(dt)
		return
	if _congelado > 0.0:
		_congelado -= dt
		return
	_tempo += dt
	_protegido = maxf(0.0, _protegido - dt)

	fagulhas.avancar(dt)
	_andar(dt)
	if jogador.pisou() and not jogador.pulando:
		sons.tocar("pisada_" + Mapa.passo_em(jogador.position), 1.0, PASSO_NA_PARTIDA)
	tela.esquiva.visible = jogador.cabem > 0
	tela.esquiva.cabem = jogador.cabem
	tela.esquiva.prontas = jogador.prontas()
	tela.esquiva.parte = jogador.parte_da_recarga()
	controle.area_esquiva = tela.esquiva.get_global_rect() if tela.esquiva.visible else Rect2()
	_cuidar_dos_golpes()
	for item in itens.duplicate():
		if jogador.position.distance_to(item.position) < ItemArma.RAIO:
			if cabe_arma():
				pegar_item(item)
				_anunciar(item.arma)
			elif _aviso_ate <= 0.0:
				avisar("Já são %d armas.\nNão cabe mais nenhuma." % MAXIMO_DE_ARMAS, 2.0, item.arma.icone())
	_cuidar_dos_itens()
	if not modo_teste:
		_cuidar_dos_eventos()
		entregas.avancar(dt)
		clima.avancar(dt)
		socorro.avancar(dt)
		desafio.avancar(dt)
		especiais.avancar(dt)
		_cuidar_da_pancada(dt)
	_cuidar_dos_poderes(dt)
	for a in armas:
		a.avancar(dt * jogador.pressa * clima.ajuda(a) * especiais.rega(a) * (1.0 + 0.06 * bonus.get("cafe", 0) + 0.04 * progresso.arvore("chapa")))
	if not modo_teste:
		_apertar()
		horda.definir_alvo(mini(HORDA_MAXIMA, HORDA_INICIAL + int(_tempo * 0.8 + _tempo * _tempo * 0.009)))
	var folha := _folha()
	var centro := Vector2(folha.position.x, folha.position.z) if folha else Vector2.ZERO
	var contatos := horda.avancar(dt, jogador.plano(), centro, folha.rotation.y if folha else 0.0)
	var golpes := horda.tirar_golpes()
	tela.marcas.golpear(golpes)
	_soltar_fagulhas(golpes, dt)
	_mostrar_chefe()
	musica.tensa = not acabou and (horda.chefe() != null or desafio.fase == Desafio.Fase.VALENDO or _cerco_avisado or _tempo < _proximo_cerco - ENTRE_CERCOS + DEPOIS_DO_CERCO and cercos > 0)
	especiais.mostrar(dt)
	if contatos > 0:
		morder(contatos)
	if not modo_teste and not acabou:
		_conferir_nivel()
	if not primeiro:
		medidor.registrar(quadro_ms, horda.tempo_usec() / 1000.0)

	var alvo_zoom := maxf(1.0, _raio_multidao(quantidade_teste) / 9.0) if modo_teste else 1.0
	_zoom = lerpf(_zoom, alvo_zoom, 1.0 - exp(-5.0 * dt))
	camera.position = jogador.position + CAMERA_BASE * _zoom
	camera.look_at(jogador.position)
	camera.position += especiais.tremida()
	especiais.apontar()
	tela.marcas.atualizar(dt, camera, jogador.position, maxf(vida, 0.0) / vida_maxima(), entregas.alvo() if entregas.alvo() != null else desafio.alvo(), entregas.resta if entregas.fase == Entregas.Fase.LEVAR else 0.0)
	_atualizar_textos()


func congelar(segundos: float) -> void:
	_congelado = maxf(_congelado, segundos)


## Tremida curta da câmera, de 0 a 1.
func sacudir(forca: float) -> void:
	especiais.tremor = maxf(especiais.tremor, Especiais.DURA_TREMOR * 0.5 * forca)


## O desenho de quem está caindo neste ponto, para cortar em dois.
func salgadinho_em(onde: Vector2) -> Mesh:
	var achou: Mesh = null
	var perto := 0.8
	for multi in _lotes_da_horda:
		for i in multi.visible_instance_count if multi.visible_instance_count >= 0 else multi.instance_count:
			var o := multi.get_instance_transform(i).origin
			var d := Vector2(o.x, o.z).distance_squared_to(onde)
			if d < perto:
				perto = d
				achou = multi.mesh
	return achou


## Os botões dos especiais do Seda: aparecem quando o nível libera cada um.
func _cuidar_dos_golpes() -> void:
	var fininho := arma(Fininho) as Fininho
	var no_celular := fininho != null and tiro_automatico and not passeando
	tela.ataque.visible = fininho != null and not passeando and (no_celular or fininho.no_maximo())
	controle.com_ataque = no_celular
	controle.area_ataque = tela.ataque.get_global_rect() if no_celular else Rect2()
	if not no_celular:
		controle.atacando = false
	if fininho != null:
		tela.ataque.parte = fininho.carga() if fininho.no_maximo() else 1.0
		tela.ataque.aceso = fininho.carga() >= 1.0
		if controle.atacou:
			fininho.soltar_mil_cortes()
	controle.atacou = false
	for botao in tela.golpes:
		botao.lado = 76.0 if no_celular else BotaoEsquiva.LADO
	controle.com_golpes = false
	for i in tela.golpes.size():
		var botao := tela.golpes[i]
		botao.visible = fininho != null and fininho.liberado(i)
		controle.area_golpes[i] = botao.get_global_rect() if botao.visible else Rect2()
		if botao.visible:
			controle.com_golpes = true
			botao.parte = 1.0 - fininho.recargas[i] / Fininho.RECARGAS[i]
			if controle.golpes[i]:
				fininho.pedir(i)
		controle.golpes[i] = false


func _andar(dt: float) -> void:
	controle.gestos = controle.com_ataque or (passeando and jogador.skate.visible)
	controle.atualizar()
	jogador.direcao = controle.direcao
	var seda := arma(Fininho) as Fininho
	if controle.gesto != Vector2.ZERO and controle.com_ataque and seda != null:
		seda.avancar_no_gesto(controle.gesto_rumo)
		controle.gesto = Vector2.ZERO
	if controle.gesto != Vector2.ZERO and jogador.pista.manobrar(controle.gesto):
		controle.gesto = Vector2.ZERO
		fagulhas.estourar(jogador.position + Vector3.UP * 0.2, 6, Fagulhas.POEIRA, 2.0, 0.14, 0.35)
	if controle.esquivar:
		controle.esquivar = false
		if jogador.esquivar():
			sons.tocar("esquiva")
			if passeando and not jogador.pista.ollie():
				passeio.saltar()
			fagulhas.estourar(jogador.position + Vector3.UP * 0.3, 10, Fagulhas.POEIRA, 3.0, 0.2, 0.45)
	var antes := jogador.plano()
	jogador.avancar(dt)
	if jogador.pulando or jogador.na_pista:
		return
	var livre := horda.afastar(jogador.plano(), Jogador.RAIO)
	jogador.position = Vector3(livre.x, 0, livre.y)
	if dt > 0.0:
		jogador.raspar((livre - antes) / dt)


func _atualizar_textos() -> void:
	if _aviso_ate > 0.0 and Time.get_ticks_msec() / 1000.0 > _aviso_ate:
		_aviso_ate = 0.0
		tela.avisar("")
	if Time.get_ticks_msec() / 1000.0 < _proximo_texto:
		return
	_proximo_texto = Time.get_ticks_msec() / 1000.0 + 0.2
	tela.placar(nivel, abates(), horda.ouro(), int(_tempo))
	tela.mostrar_armas(armas, armas.filter(func(a: Arma) -> bool: return clima.ajuda(a) > 1.0), _falta_do_plano())
	var poderes := { preload("res://icones/indica.svg"): resistente, preload("res://icones/sativa.svg"): ligeiro, preload("res://icones/baseado.svg"): invencivel, preload("res://icones/bau.svg"): desafio.resta, preload("res://icones/boca_seca.svg"): especiais.sede }
	if clima.tipo != Clima.Tipo.NADA:
		poderes[clima.icone()] = clima.resta
	tela.mostrar_poderes(poderes)
	if not modo_teste:
		tela.numeros("FPS: %d" % Engine.get_frames_per_second())
		return
	var r := medidor.resumo()
	tela.numeros("Inimigos: %d%s\nFPS médio: %.0f   1%% piores: %.0f\nPior quadro: %.1f ms   C++: %.2f ms" % [horda.total(), "   (medindo...)" if medindo else "", r.fps, r.fps_1pc, r.pior_ms, r.cpp_ms])


func _folha() -> Folha:
	return arma(Folha)


func avisar(texto: String, segundos: float, icone: Texture2D = null, cor := Color("7a5cb5")) -> void:
	tela.avisar(texto, icone, cor)
	_aviso_ate = Time.get_ticks_msec() / 1000.0 + segundos


static func _raio_multidao(n: int) -> float:
	return sqrt(n * 0.36 / PI) + 3.0
