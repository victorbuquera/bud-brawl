extends SceneTree

const PASTA := "user://capturas"
var falhas := 0


func _initialize() -> void:
	_rodar.call_deferred()


func verificar(nome: String, ok: bool) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", nome])
	falhas += int(not ok)


func esperar(segundos: float) -> void:
	await create_timer(segundos).timeout


func mouse(pos: Vector2, apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = apertado
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


func arrastar(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(e)


func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(PASTA)
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])


func _rodar() -> void:
	# O mouse de quem usa o PC não pode interferir nos toques simulados.
	root.mouse_passthrough = true
	root.unfocusable = true
	var jogo: Node3D = load("res://cenas/principal.tscn").instantiate()
	root.add_child(jogo)
	await esperar(0.5)

	var escala := Vector2(root.size) / root.get_visible_rect().size
	var centro := Vector2(270, 600) * escala
	mouse(centro, true)
	await process_frame
	arrastar(centro + Vector2(60, 0) * escala)
	await esperar(0.6)
	verificar("arrastar para a direita anda para +X", jogo.jogador.position.x > 1.5 and absf(jogo.jogador.position.z) < 0.3)
	arrastar(centro + Vector2(0, 0) * escala)
	await esperar(0.1)
	verificar("voltar o dedo inverte a direção", jogo.controle.direcao.x < -0.9)
	mouse(centro, false)
	await esperar(0.1)
	var parado: Vector3 = jogo.jogador.position
	await esperar(0.3)
	verificar("soltar para o personagem", jogo.jogador.position.is_equal_approx(parado))

	var base := Basis(Vector3.UP, 0.7)
	var ponta := Vector2(0.3, 0.9)
	var g := base * Vector3(ponta.x, 0, ponta.y)
	var c := Vector2(ponta.x * cos(0.7) + ponta.y * sin(0.7), -ponta.x * sin(0.7) + ponta.y * cos(0.7))
	verificar("fórmula de rotação usada no C++ igual à do Godot", Vector2(g.x, g.z).is_equal_approx(c))

	await esperar(9.0)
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
	verificar("nível acompanha os derrotados", [0, 14, 15, 50, 120, 250].map(Folha.nivel_para) == [0, 0, 1, 2, 3, 4])

	var botao: Button = jogo.tela._botao_teste
	var alvo := botao.get_global_rect().get_center() * escala
	mouse(alvo, true)
	await process_frame
	await process_frame
	verificar("tocar no botão não vira arrasto", jogo.controle._dedo == -1)
	mouse(alvo, false)
	await esperar(0.2)
	verificar("botão liga o modo teste", jogo.modo_teste)
	jogo._definir_nivel(4)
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
	verificar("voltar reinicia a horda normal", jogo.horda.total() < 30 and jogo.folha.nivel == 0)
	for n in Folha.NIVEIS.size():
		jogo._definir_nivel(n)
		await process_frame
		await foto("folha_%d" % n)
	print("%d falha(s)" % falhas)
	quit(1 if falhas else 0)
