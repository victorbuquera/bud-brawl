extends SceneTree

const PASTA := "user://capturas"
var falhas := 0
var jogo: Principal


func _initialize() -> void:
	_rodar.call_deferred()


func verificar(nome: String, ok: bool) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", nome])
	falhas += int(not ok)


func esperar(segundos: float) -> void:
	await create_timer(segundos).timeout


func tecla(codigo: Key, apertada: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = apertada
	Input.parse_input_event(e)


func dedo(pos: Vector2, apertado: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = pos
	e.pressed = apertado
	Input.parse_input_event(e)


func deslizar(pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 0
	e.position = pos
	Input.parse_input_event(e)


func mouse(pos: Vector2, apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = apertado
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


func mover_mouse(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


## Espera jogando: fecha os cartões de evolução que aparecerem no caminho.
func jogar(segundos: float) -> void:
	var fim := Time.get_ticks_msec() + segundos * 1000.0
	while Time.get_ticks_msec() < fim:
		if not jogo.opcoes.is_empty():
			jogo.escolher(0)
		await process_frame


func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(PASTA)
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])


func _rodar() -> void:
	# O mouse de quem usa o PC não pode interferir nos toques simulados.
	root.mouse_passthrough = true
	root.unfocusable = true
	jogo = load("res://cenas/principal.tscn").instantiate()
	root.add_child(jogo)
	await esperar(0.5)

	var escala := Vector2(root.size) / root.get_visible_rect().size
	var centro := Vector2(270, 600) * escala
	dedo(centro, true)
	await process_frame
	deslizar(centro + Vector2(60, 0) * escala)
	await esperar(0.6)
	verificar("deslizar o dedo para a direita anda para +X", jogo.jogador.position.x > 1.5 and absf(jogo.jogador.position.z) < 0.3)
	verificar("o toque não dispara o tiro manual", not jogo.controle.atirando)
	deslizar(centro)
	await esperar(0.1)
	verificar("voltar o dedo inverte a direção", jogo.controle.direcao.x < -0.9)
	dedo(centro, false)
	await esperar(0.1)
	var parado: Vector3 = jogo.jogador.position
	await esperar(0.3)
	verificar("soltar para o personagem", jogo.jogador.position.is_equal_approx(parado))

	for par: Array in [[KEY_W, Vector2(0, -1)], [KEY_LEFT, Vector2(-1, 0)], [KEY_S, Vector2(0, 1)], [KEY_RIGHT, Vector2(1, 0)]]:
		var antes: Vector2 = jogo.jogador.plano()
		tecla(par[0], true)
		await esperar(0.3)
		tecla(par[0], false)
		await esperar(0.1)
		var andou: Vector2 = jogo.jogador.plano() - antes
		verificar("tecla %s anda para %s" % [OS.get_keycode_string(par[0]), par[1]], andou.length() > 0.8 and andou.normalized().dot(par[1]) > 0.99)

	verificar("começa só com o estilingue", jogo.armas.size() == 1 and jogo.armas[0] is Estilingue)
	verificar("sem clicar não atira", jogo.horda.tiros() == 0)
	for lado: Vector2 in [Vector2(200, 0), Vector2(-150, -250), Vector2(0, 250)]:
		var pe: Vector2 = jogo.camera.unproject_position(jogo.jogador.position)
		mover_mouse((pe + lado) * escala)
		mouse((pe + lado) * escala, true)
		await esperar(0.35)
		var esperado: Vector2 = jogo.jogador.plano().direction_to(jogo.ponto_no_chao(pe + lado))
		var frente := Vector2(sin(jogo.jogador.rotation.y), cos(jogo.jogador.rotation.y))
		verificar("clicar em %s vira o personagem e atira" % lado, frente.dot(esperado) > 0.99 and jogo.horda.tiros() > 0)
		if lado.x > 0:
			await foto("tiro")
		mouse((pe + lado) * escala, false)
		await esperar(0.1)
	await esperar(1.3)
	verificar("soltar para de atirar", jogo.horda.tiros() == 0)

	jogo.reiniciar()
	jogo.tiro_automatico = true
	await jogar(9.0)
	verificar("mira automática do celular derrota inimigos", jogo.abates() > 0)
	print("      derrotados pelo estilingue em 9 s: %d" % jogo.abates())
	await foto("estilingue")
	jogo.tiro_automatico = false
	jogo.reiniciar()
	await process_frame
	jogo.jogador.position = Principal.LUGAR_DA_FOLHA
	await esperar(0.2)
	verificar("encostar na folha equipa a folha", jogo.armas.size() == 2 and jogo.itens.is_empty())

	jogo.reiniciar()
	jogo._pegar_tudo()
	jogo.tiro_automatico = true
	var limite := Time.get_ticks_msec() + 25000
	while jogo.opcoes.is_empty() and Time.get_ticks_msec() < limite:
		await process_frame
	jogo.tiro_automatico = false
	verificar("subir de nível oferece 3 cartões", jogo.opcoes.size() == 3 and jogo.nivel == 2)
	var total_antes: int = jogo.abates()
	var folha_antes := jogo._folha().position
	tecla(KEY_1, true)
	tecla(KEY_1, false)
	await esperar(0.1)
	verificar("escolha imediata é ignorada", not jogo.opcoes.is_empty())
	await esperar(0.6)
	verificar("o jogo para durante a escolha", jogo.abates() == total_antes and jogo._folha().position == folha_antes)
	await foto("escolha")
	var qual := 0
	for i in jogo.opcoes.size():
		if jogo.opcoes[i].titulo.begins_with("Estilingue"):
			qual = i
	var cartao: Button = jogo.tela._cartoes.get_child(qual + 1)
	mouse(cartao.get_global_rect().get_center() * escala, true)
	await process_frame
	mouse(cartao.get_global_rect().get_center() * escala, false)
	await esperar(0.2)
	verificar("clicar no cartão evolui só aquela arma", jogo.opcoes.is_empty() and jogo.armas[0].nivel == 1 and jogo._folha().nivel == 0)
	verificar("o jogo continua depois da escolha", jogo._folha().position != folha_antes)
	for i in 6:
		jogo.evoluir_armas()
	jogo.horda.definir_alvo(0)
	verificar("armas param no nível 5", jogo.armas.all(func(a: Arma) -> bool: return a.nivel == 4 and a.proxima_evolucao() == ""))
	jogo.jogador.chinelo = Jogador.CHINELO_MAXIMO
	verificar("tudo no máximo não oferece cartão", jogo._montar_opcoes().is_empty())
	await esperar(1.3)
	var antes_do_triplo: int = jogo.horda.tiros()
	jogo.armas[0]._espera = 0.0
	jogo.controle.mira = Vector2(270, 100)
	mouse(Vector2(270, 100) * escala, true)
	await process_frame
	await process_frame
	verificar("nível 5 atira três sementes", jogo.horda.tiros() - antes_do_triplo == 3)
	mouse(Vector2(270, 100) * escala, false)
	jogo.reiniciar()
	verificar("reiniciar zera nível e evoluções", jogo.nivel == 1 and jogo.armas[0].nivel == 0 and jogo.jogador.chinelo == 0)
	jogo._pegar_tudo()

	var base := Basis(Vector3.UP, 0.7)
	var ponta := Vector2(0.3, 0.9)
	var g := base * Vector3(ponta.x, 0, ponta.y)
	var c := Vector2(ponta.x * cos(0.7) + ponta.y * sin(0.7), -ponta.x * sin(0.7) + ponta.y * cos(0.7))
	verificar("fórmula de rotação usada no C++ igual à do Godot", Vector2(g.x, g.z).is_equal_approx(c))

	await jogar(9.0)
	verificar("inimigos aparecem", jogo.horda.total() > 15)
	verificar("folha derrota inimigos", jogo.abates() > 0)
	print("      derrotados em 10 s parado: %d" % jogo.abates())
	await foto("jogo")

	var pontas: Array[int] = []
	var tamanhos: Array[float] = []
	for n in Folha.NIVEIS.size():
		pontas.append(Folha.pontas(n).size())
		tamanhos.append(Folha.NIVEIS[n].tamanho)
	verificar("pontas vão de 3 a 7", pontas == [3, 3, 5, 5, 7])
	var crescente := true
	for n in range(1, tamanhos.size()):
		crescente = crescente and tamanhos[n] > tamanhos[n - 1]
	verificar("folha cresce a cada nível", crescente)

	var botao: Button = jogo.tela._botao_teste
	var alvo := botao.get_global_rect().get_center() * escala
	mouse(alvo, true)
	await process_frame
	await process_frame
	verificar("clicar no botão não atira nem anda", jogo.controle._dedo == -1 and not jogo.controle.atirando)
	mouse(alvo, false)
	await esperar(0.2)
	verificar("botão liga o modo teste", jogo.modo_teste)
	jogo._folha().definir_nivel(4)
	await esperar(3.0)
	verificar("modo teste mantém 1000 inimigos", jogo.horda.total() >= 950)
	await foto("teste_1000")
	jogo.definir_quantidade(4000)
	await esperar(4.0)
	verificar("modo teste chega a 4000", jogo.horda.total() >= 3900)
	print("      na tela: %d" % jogo.na_tela())
	await foto("teste_4000")
	jogo.definir_teste(false)
	await esperar(0.5)
	verificar("voltar reinicia a horda normal", jogo.horda.total() < 30 and jogo.armas.size() == 1)
	jogo._pegar_tudo()
	for n in Folha.NIVEIS.size():
		jogo._folha().definir_nivel(n)
		await process_frame
		await foto("folha_%d" % n)
	print("%d falha(s)" % falhas)
	quit(1 if falhas else 0)
