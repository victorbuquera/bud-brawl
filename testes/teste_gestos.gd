extends SceneTree
## Manobras de skate por gesto, com eventos de toque e de mouse de verdade.
## Fotos em user://capturas_gestos. Sem arquivo de progresso, como todo -s.

const PASTA := "user://capturas_gestos"
const LADOS := { Vector2.UP: "Ollie", Vector2.LEFT: "Kickflip", Vector2.RIGHT: "Heelflip", Vector2.DOWN: "Shove-it" }
const DEDO := -1
const RUA := Vector3(-6, 0, 0)
var falhas := 0
var jogo: Principal
var pos := Vector2.ZERO


func _initialize() -> void:
	_rodar.call_deferred()


func verificar(nome: String, ok: bool) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", nome])
	falhas += int(not ok)


func esperar(segundos: float) -> void:
	await create_timer(segundos).timeout


func quadros(n := 3) -> void:
	for i in n:
		await process_frame


func tecla(codigo: Key, apertada: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = apertada
	Input.parse_input_event(e)


func escala() -> Vector2:
	return Vector2(root.size) / root.get_visible_rect().size


## `com` é DEDO ou um botão do mouse; `onde` em pontos da tela do jogo.
func apertar(com: int, onde: Vector2, sim: bool, indice := 0) -> void:
	pos = onde
	var e: InputEvent
	if com == DEDO:
		e = InputEventScreenTouch.new()
		e.index = indice
	else:
		e = InputEventMouseButton.new()
		e.button_index = com
	e.position = onde * escala()
	e.pressed = sim
	Input.parse_input_event(e)


func arrastar(com: int, onde: Vector2, indice := 0) -> void:
	pos = onde
	var e: InputEvent
	if com == DEDO:
		e = InputEventScreenDrag.new()
		e.index = indice
	else:
		e = InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if com == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT
	e.position = onde * escala()
	Input.parse_input_event(e)


## Leva o dedo por `anda` em `segundos`, um pouco por quadro.
func puxar(com: int, anda: Vector2, segundos: float, indice := 0) -> void:
	var de := pos
	var t0 := Time.get_ticks_usec()
	var parte := 0.0
	while parte < 1.0:
		await process_frame
		parte = minf(1.0, (Time.get_ticks_usec() - t0) / 1000000.0 / segundos)
		arrastar(com, de + anda * parte, indice)
	await process_frame


func tranco(com: int, lado: Vector2, indice := 0) -> void:
	var tela := root.get_visible_rect().size
	await puxar(com, lado * minf(tela.x, tela.y) * 0.22, 0.1, indice)


## A manobra no toque: um segundo dedo encosta, dá o tranco e sai.
func manobra(lado: Vector2) -> void:
	apertar(DEDO, meio() + Vector2(90, 0), true, 1)
	await tranco(DEDO, lado, 1)
	apertar(DEDO, pos, false, 1)


func meio() -> Vector2:
	return root.get_visible_rect().size * Vector2(0.45, 0.6)


func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(PASTA)
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])


func por_no_skate(onde: Vector3, embalo := Vector2.ZERO) -> void:
	var j := jogo.jogador
	jogo.controle.soltar()
	j.montar_no_skate(true)
	j.position = onde
	j.recarga = 0.0
	j.esquivando = 0.0
	j.pulando = false
	j.embalo = embalo
	jogo.passeio._manobra_falta = 0.0


func na_pista(p: Vector2) -> Vector3:
	return Vector3(Pista.MEIO.x + p.x, 0, Pista.MEIO.y + p.y)


func fez(nome: String) -> bool:
	var p := jogo.jogador.pista
	return p.no_ar and p.virada < 1.0 and Pista.NOMES[p.manobra] == nome


## O dedo que guia vira depressa para todo lado: só vira, sem manobra nem atraso.
func _virando_rapido() -> void:
	var certo := true
	for lado: Vector2 in LADOS:
		por_no_skate(RUA)
		await quadros()
		apertar(DEDO, meio(), true)
		await puxar(DEDO, -lado * 60.0, 0.3)
		await tranco(DEDO, lado)
		await quadros()
		certo = certo and not jogo.jogador.pista.no_ar and jogo.controle.gesto == Vector2.ZERO and jogo.controle.direcao.dot(lado) > 0.99
		apertar(DEDO, pos, false)
		await esperar(0.35)
	verificar("virar rápido com o dedo que guia não faz manobra", certo)


func _guiando(com: int, qual: String) -> void:
	var j := jogo.jogador
	var certas := 0
	var pior_rumo := 0.0
	var pior_embalo := 1.0
	var rumo_fica := true
	for lado: Vector2 in LADOS:
		por_no_skate(RUA)
		await quadros()
		var guia := MOUSE_BUTTON_RIGHT if com != DEDO else DEDO
		if com == MOUSE_BUTTON_LEFT:
			tecla(KEY_D, true)
			apertar(com, meio(), true)
		else:
			apertar(guia, meio(), true)
			await puxar(guia, Vector2(60, 0), 0.4)
		await esperar(0.4)
		var antes := j.embalo
		var guiava := pos
		if com == DEDO:
			await manobra(lado)
		else:
			await tranco(com, lado)
		if com == DEDO:
			pos = guiava
		certas += int(fez(LADOS[lado]))
		pior_rumo = maxf(pior_rumo, absf(rad_to_deg(antes.angle_to(j.embalo))))
		pior_embalo = minf(pior_embalo, j.embalo.length() / antes.length())
		await esperar(0.45)
		rumo_fica = rumo_fica and jogo.controle.direcao.dot(Vector2.RIGHT) > 0.99
		if jogo.controle.direcao.dot(Vector2.RIGHT) <= 0.99:
			print("      lado %s: guiou para %s; janela com foco: %s; dedo %d" % [lado, jogo.controle.direcao, root.has_focus(), jogo.controle._dedo])
		apertar(com, pos, false)
		tecla(KEY_D, false)
		await esperar(0.35)
	print("      %s: %d de 4; pior desvio %.1f graus; embalo mínimo %.0f%%" % [qual, certas, pior_rumo, pior_embalo * 100.0])
	verificar("%s: cada lado faz a sua manobra na rua" % qual, certas == 4)
	verificar("%s: o tranco não estraga rumo nem embalo" % qual, pior_rumo < 5.0 and pior_embalo > 0.93 and rumo_fica)


func _fotos(jeito: String) -> void:
	for lado: Vector2 in LADOS:
		por_no_skate(na_pista(Vector2(-1.0, -1.0)), Vector2(3, 0))
		await quadros()
		apertar(DEDO, meio(), true)
		await quadros()
		apertar(DEDO, meio() + Vector2(90, 0), true, 1)
		await tranco(DEDO, lado, 1)
		var acertou := fez(LADOS[lado])
		while jogo.jogador.pista.no_ar and jogo.jogador.pista.virada < 0.38:
			await process_frame
		await foto("%s_%s" % [jeito, LADOS[lado]])
		apertar(DEDO, pos, false, 1)
		apertar(DEDO, meio(), false)
		verificar("%s: %s na pista com o segundo dedo" % [jeito, LADOS[lado]], acertou and jogo.passeio._manobra.visible and jogo.passeio._manobra.text == LADOS[lado])
		await esperar(0.7)


func _testar_nao_dispara() -> void:
	var j := jogo.jogador
	await _virando_rapido()
	for com: int in [DEDO, MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		por_no_skate(RUA)
		await quadros()
		var disparou := false
		apertar(com, meio() - Vector2(130, 0), true)
		for vai: Vector2 in [Vector2(260, 0), Vector2(0, 200), Vector2(-260, 0)]:
			await puxar(com, vai, 0.9)
			disparou = disparou or j.pista.no_ar or jogo.controle.gesto != Vector2.ZERO
		verificar("arrasto lento não dispara (%d)" % com, not disparou)
		if com != MOUSE_BUTTON_LEFT:
			verificar("e continua guiando (%d)" % com, jogo.controle.direcao.x < -0.9)
		apertar(com, pos, false)
		await quadros()
	# O dedo que nasce no botão do skate não vira gesto.
	for com: int in [DEDO, MOUSE_BUTTON_LEFT]:
		por_no_skate(RUA)
		await quadros()
		apertar(com, jogo.passeio._esquiva.get_global_rect().get_center(), true)
		await tranco(com, Vector2.LEFT)
		verificar("puxar a partir do botão do dash não é gesto (%d)" % com, jogo.controle._puxando == Controle.SEM_DEDO and not j.pista.no_ar)
		apertar(com, pos, false)
		await esperar(0.4)


func _testar_na_pista() -> void:
	var j := jogo.jogador
	# No corrimão.
	por_no_skate(na_pista(Vector2(4.7, 6.9)), Vector2(-9, 0))
	apertar(DEDO, meio(), true)
	var limite := Time.get_ticks_msec() + 2000
	while not j.pista.no_trilho and Time.get_ticks_msec() < limite:
		await process_frame
	var deslizou := j.pista.no_trilho
	await manobra(Vector2.LEFT)
	verificar("no corrimão, o gesto sai em kickflip", deslizou and fez("Kickflip"))
	apertar(DEDO, pos, false)
	await esperar(0.8)
	# No voo da borda, sem perder a volta.
	jogo.progresso.cidade.skate = { "shape": 4, "eixos": 4, "rodas": 4 }
	jogo.passeio._montar_skate()
	por_no_skate(na_pista(Vector2(-1.8, -2)), Vector2(12, 0))
	apertar(DEDO, meio(), true)
	limite = Time.get_ticks_msec() + 2000
	while not j.pista.voltando and Time.get_ticks_msec() < limite:
		await process_frame
	await manobra(Vector2.RIGHT)
	verificar("no voo da borda, heelflip sem perder a volta", fez("Heelflip") and j.pista.voltando)
	apertar(DEDO, pos, false)
	await esperar(1.0)
	verificar("e pousa de volta na pista", not j.pista.no_ar and Pista.AREA.has_point(j.plano() - Pista.MEIO))


func _testar_dash() -> void:
	var j := jogo.jogador
	por_no_skate(na_pista(Vector2(0, -0.2)))
	tecla(KEY_SPACE, true)
	tecla(KEY_SPACE, false)
	await quadros()
	verificar("na pista o dash ainda vira manobra", j.pista.no_ar)
	await esperar(0.8)
	por_no_skate(na_pista(Vector2(0, -0.2)))
	apertar(DEDO, meio(), true)
	await quadros()
	apertar(DEDO, meio() + Vector2(60, 60), true, 1)
	await quadros()
	apertar(DEDO, pos, false, 1)
	await quadros()
	verificar("o segundo dedo ainda dá o dash", j.pista.no_ar and j.recarga > 0.0)
	apertar(DEDO, meio(), false)
	await esperar(0.8)
	for no_ar: bool in [false, true]:
		por_no_skate(Vector3(34.9, 0, -11), Vector2(-0.5, 0))
		await quadros()
		if no_ar:
			apertar(MOUSE_BUTTON_LEFT, meio(), true)
			await tranco(MOUSE_BUTTON_LEFT, Vector2.UP)
			apertar(MOUSE_BUTTON_LEFT, pos, false)
		var voava := j.pista.no_ar
		tecla(KEY_A, true)
		await quadros()
		tecla(KEY_SPACE, true)
		tecla(KEY_SPACE, false)
		await quadros()
		var pulou := j.pulando
		await esperar(0.4)
		tecla(KEY_A, false)
		verificar("de skate, o dash pula a cerca%s" % (" até no meio do ollie" if no_ar else ""), pulou and voava == no_ar and j.position.x < 34.0)
		await esperar(0.5)


func _rodar() -> void:
	root.mouse_passthrough = true
	root.unfocusable = true
	jogo = load("res://cenas/principal.tscn").instantiate()
	root.add_child(jogo)
	await esperar(0.5)
	verificar("o teste não usa o progresso de verdade", jogo.progresso._arquivo == "")

	# Na partida, tudo como antes.
	apertar(MOUSE_BUTTON_LEFT, meio(), true)
	await tranco(MOUSE_BUTTON_LEFT, Vector2.UP)
	await esperar(0.35)
	verificar("na partida o botão esquerdo atira e não faz gesto", jogo.horda.tiros() > 0 and jogo.controle.gesto == Vector2.ZERO)
	apertar(MOUSE_BUTTON_LEFT, pos, false)
	await quadros()
	var de := jogo.jogador.position
	apertar(DEDO, meio(), true)
	await tranco(DEDO, Vector2.RIGHT)
	await esperar(0.3)
	verificar("na partida o dedo rápido só anda", jogo.jogador.position.x > de.x + 0.8 and jogo.controle.gesto == Vector2.ZERO)
	apertar(DEDO, pos, false)

	jogo.passear()
	await esperar(0.5)
	var j := jogo.jogador
	for com: int in [DEDO, MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		j.position = RUA
		apertar(com, meio(), true)
		await tranco(com, Vector2.UP)
		verificar("a pé o tranco não faz manobra (%d)" % com, not j.pista.no_ar and jogo.controle.gesto == Vector2.ZERO)
		apertar(com, pos, false)
		await quadros()
	j.position = RUA
	tecla(KEY_Q, true)
	tecla(KEY_Q, false)
	await quadros(5)
	verificar("ao subir no skate o jogo ensina o gesto", j.skate.visible and jogo.passeio._aviso.visible and "Kickflip" in jogo.passeio._texto_aviso.text)
	verificar("a dica não cobre os botões", not jogo.passeio._aviso.get_global_rect().intersects(jogo.passeio._esquiva.get_global_rect()))
	await foto("ensina_em_pe")
	jogo.passeio._aviso_falta = 0.0
	jogo.passeio.trocar_skate()
	jogo.passeio.trocar_skate()
	await quadros()
	verificar("só na primeira vez", j.skate.visible and not jogo.passeio._aviso.visible)
	for jeito: String in ["em_pe", "deitado"]:
		root.size = Vector2i(540, 960) if jeito == "em_pe" else Vector2i(1280, 720)
		await quadros(5)
		await _guiando(DEDO, jeito + ", dedo")
		await _guiando(MOUSE_BUTTON_LEFT, jeito + ", mouse esquerdo")
		await _fotos(jeito)
	root.size = Vector2i(540, 960)
	await quadros(5)
	await _testar_nao_dispara()
	await _testar_dash()
	await _testar_na_pista()
	print("%d falha(s)" % falhas)
	quit(1 if falhas else 0)
