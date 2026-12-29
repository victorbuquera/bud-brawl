class_name Principal
extends Node3D

const CAPACIDADE := 4000
const HORDA_INICIAL := 8
const HORDA_MAXIMA := 600
## Tipos de tiro do C++.
const SEMENTE := 0
const FOGO := 1
const VIDA_MAXIMA := 100.0
const CURA_COMIDA := 30.0
const INTERVALO_MORDIDA := 0.6
const MAXIMO_ITENS_CHAO := 12
const CAMERA_BASE := Vector3(0, 17.3, 10)
const SEGUNDOS_AQUECENDO := 3.0
const SEGUNDOS_MEDINDO := 8.0
const LUGAR_DA_FOLHA := Vector3(3.2, 0, -4.5)

var jogador := Jogador.new()
var armas: Array[Arma] = []
var itens: Array[ItemArma] = []
var itens_chao: Array[ItemChao] = []
var por_achar: Array[Script] = []
var vida := VIDA_MAXIMA
var acabou := false
var efeitos := Efeitos.new()
var controle := Controle.new()
## No celular uma mão só basta: o dedo anda e o estilingue mira sozinho.
var tiro_automatico := OS.has_feature("mobile")
var tela := Tela.new()
var mapa := Mapa.new()
var camera := Camera3D.new()
var medidor := Medidor.new()
var horda: Horda
var modo_teste := false
var quantidade_teste := 1000
var medindo := false
var resultados: Array[Dictionary] = []
var nivel := 1
var opcoes: Array[Dictionary] = []

var _experiencia_do_nivel := 0
var _protegido := 0.0
var _tempo := 0.0
var _zoom := 1.0
var _proximo_texto := 0.0
var _aviso_ate := 0.0
var _ultimo_quadro := 0


func _ready() -> void:
	add_child(mapa)
	jogador.limite = Mapa.MEIA_ARENA
	add_child(jogador)
	add_child(controle)
	add_child(efeitos)
	add_child(tela)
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
	tela.recomeco_pedido.connect(recomecar)
	reiniciar()
	_ensinar()
	if "--medir" in OS.get_cmdline_user_args():
		definir_teste(true)
		await medir_tudo()
		get_tree().quit()


func _criar_horda() -> void:
	var material := Malha.material(1.0)
	var multis: Array[MultiMesh] = []
	for malha in Salgadinhos.malhas():
		multis.append(_novo_lote(malha, material))
	horda = Horda.new()
	var tiros: Array[MultiMesh] = [
		_novo_lote(Estilingue.semente(), Malha.material()),
		_novo_lote(Isqueiro.labareda(), Malha.material()),
	]
	var gemas := _novo_lote(ItemChao.gema(), Malha.material(0.6))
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


func reiniciar() -> void:
	_tempo = 0.0
	nivel = 1
	_experiencia_do_nivel = 0
	_protegido = 0.0
	acabou = false
	vida = VIDA_MAXIMA
	tela.vida(1.0)
	tela.fechar_fim()
	opcoes.clear()
	tela.fechar_escolha()
	jogador.chinelo = 0
	jogador.position = Vector3.ZERO
	jogador.levantar()
	controle.soltar()
	horda.limpar()
	horda.definir_vida(vida_do_inimigo(1))
	efeitos.limpar()
	horda.definir_anel(14.0, 18.0)
	_recolher_armas()
	equipar(Estilingue.new())
	colocar_item(Folha.new(), LUGAR_DA_FOLHA)
	por_achar.assign([Isqueiro, Cachimbo, Vaso, Ventilador])
	medidor.zerar()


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


func pegar_item(item: ItemArma) -> void:
	itens.erase(item)
	equipar(item.arma)
	item.queue_free()


func arma(tipo: Script) -> Arma:
	for a in armas:
		if a.get_script() == tipo:
			return a
	return null


func tem(tipo: Script) -> bool:
	return arma(tipo) != null


func ganhar_arma(tipo: Script) -> void:
	por_achar.erase(tipo)
	var nova: Arma = tipo.new()
	equipar(nova)
	_anunciar(nova)


func _anunciar(nova: Arma) -> void:
	var texto := "Achou: %s!" % nova.nome()
	for combo in Combos.que_completam(nova.get_script(), armas):
		texto += "\nCombo: %s!" % combo.nome
	avisar(texto, 3.5)


func soltar_item(tipo: ItemChao.Tipo, onde: Vector2) -> void:
	var item := ItemChao.new(tipo)
	item.position = Vector3(onde.x, 0, onde.y)
	itens_chao.append(item)
	add_child(item)


func usar_item(tipo: ItemChao.Tipo) -> void:
	match tipo:
		ItemChao.Tipo.COMIDA:
			vida = minf(VIDA_MAXIMA, vida + CURA_COMIDA)
			tela.vida(vida / VIDA_MAXIMA)
			avisar("Comida de verdade! +%d de vida" % CURA_COMIDA, 1.5)
		ItemChao.Tipo.IMA:
			horda.atrair_gemas()
			avisar("Ímã de geladeira!", 1.5)
		ItemChao.Tipo.BAU:
			_abrir_bau()


func _abrir_bau() -> void:
	if not por_achar.is_empty():
		ganhar_arma(por_achar.pick_random())
		return
	var evoluiveis := armas.filter(func(a: Arma) -> bool: return a.proxima_evolucao() != "")
	if evoluiveis.is_empty():
		horda.soltar_gema(jogador.plano(), 20)
		avisar("Baú de gemas!", 2.0)
		return
	var sorteada: Arma = evoluiveis.pick_random()
	sorteada.evoluir()
	avisar("Baú: %s!" % sorteada.descricao(), 2.5)


func _cuidar_dos_itens() -> void:
	for item in itens_chao.duplicate():
		if jogador.position.distance_to(item.position) < ItemChao.RAIO:
			itens_chao.erase(item)
			item.queue_free()
			usar_item(item.tipo)
	for onde in horda.tirar_mortes():
		if modo_teste or itens_chao.size() >= MAXIMO_ITENS_CHAO:
			continue
		var sorte := randf()
		if sorte < 0.004:
			soltar_item(ItemChao.Tipo.BAU, onde)
		elif sorte < 0.01:
			soltar_item(ItemChao.Tipo.IMA, onde)
		elif sorte < 0.028:
			soltar_item(ItemChao.Tipo.COMIDA, onde)


func morder(quantos: int) -> void:
	if modo_teste or _protegido > 0.0:
		return
	_protegido = INTERVALO_MORDIDA
	vida -= 3.0 + minf(quantos, 4.0)
	tela.vida(maxf(vida, 0.0) / VIDA_MAXIMA)
	jogador.mordido()
	if vida <= 0.0:
		acabou = true
		jogador.cair()
		controle.soltar()
		tela.mostrar_fim(nivel, abates(), int(_tempo))


func recomecar() -> void:
	if acabou:
		reiniciar()
		_ensinar()


static func vida_do_inimigo(n: int) -> float:
	return 2.0 + 0.2 * (n - 1)


static func experiencia_para_subir(n: int) -> int:
	return 6 + 5 * n


func escolher(i: int) -> void:
	if i >= opcoes.size():
		return
	var aplicar: Callable = opcoes[i].aplicar
	opcoes.clear()
	tela.fechar_escolha()
	aplicar.call()


func _conferir_nivel() -> void:
	var falta := experiencia_para_subir(nivel)
	if horda.experiencia() - _experiencia_do_nivel >= falta:
		var novas := _montar_opcoes()
		if novas.is_empty():
			tela.progresso(1.0)
			return
		_experiencia_do_nivel += falta
		nivel += 1
		horda.definir_vida(vida_do_inimigo(nivel))
		opcoes = novas
		controle.soltar()
		_proximo_texto = 0.0
		_atualizar_textos()
		tela.oferecer(opcoes)
	tela.progresso(clampf(float(horda.experiencia() - _experiencia_do_nivel) / experiencia_para_subir(nivel), 0.0, 1.0))


func _montar_opcoes() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for a in armas:
		var texto := a.proxima_evolucao()
		if texto != "":
			lista.append({ "titulo": "%s %d" % [a.nome(), a.nivel + 2], "texto": texto, "aplicar": a.evoluir })
	for tipo in por_achar:
		var nova: Arma = tipo.new()
		var texto := nova.apresentacao()
		for combo in Combos.que_completam(tipo, armas):
			texto += "\nCombo: %s" % combo.nome
		lista.append({ "titulo": "Arma nova: %s" % nova.nome(), "texto": texto, "aplicar": ganhar_arma.bind(tipo) })
		nova.free()
	if jogador.chinelo < Jogador.CHINELO_MAXIMO:
		lista.append({ "titulo": "Chinelo %d" % (jogador.chinelo + 1), "texto": "Anda 8% mais rápido.\nDe meia, claro.", "aplicar": func() -> void: jogador.chinelo += 1 })
	lista.shuffle()
	return lista.slice(0, 3)


func evoluir_armas() -> void:
	for a in armas:
		a.evoluir()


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


func _ensinar() -> void:
	avisar("Deslize o dedo para andar." if OS.has_feature("mobile") else "WASD ou setas andam. Clique para atirar.", 5.0)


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
	if not opcoes.is_empty():
		return
	dt = minf(dt, 0.05)
	if acabou:
		jogador.avancar_queda(dt)
		return
	_tempo += dt
	_protegido = maxf(0.0, _protegido - dt)

	controle.atualizar()
	jogador.direcao = controle.direcao
	jogador.avancar(dt)
	var livre := horda.afastar(jogador.plano(), Jogador.RAIO)
	jogador.position = Vector3(livre.x, 0, livre.y)
	for item in itens.duplicate():
		if jogador.position.distance_to(item.position) < ItemArma.RAIO:
			pegar_item(item)
			_anunciar(item.arma)
	_cuidar_dos_itens()
	for a in armas:
		a.avancar(dt)
	if not modo_teste:
		horda.definir_alvo(mini(HORDA_MAXIMA, HORDA_INICIAL + int(_tempo * 0.8 + _tempo * _tempo * 0.009)))
	var folha := _folha()
	var centro := Vector2(folha.position.x, folha.position.z) if folha else Vector2.ZERO
	var contatos := horda.avancar(dt, jogador.plano(), centro, folha.rotation.y if folha else 0.0)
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
	_atualizar_textos()


func _atualizar_textos() -> void:
	if _aviso_ate > 0.0 and Time.get_ticks_msec() / 1000.0 > _aviso_ate:
		_aviso_ate = 0.0
		tela.avisar("")
	if Time.get_ticks_msec() / 1000.0 < _proximo_texto:
		return
	_proximo_texto = Time.get_ticks_msec() / 1000.0 + 0.5
	tela.placar("Nível %d   Derrotados: %d\n%s" % [nivel, abates(), " + ".join(armas.map(func(a: Arma) -> String: return a.descricao()))])
	if not modo_teste:
		tela.numeros("FPS: %d" % Engine.get_frames_per_second())
		return
	var r := medidor.resumo()
	tela.numeros("Inimigos: %d%s\nFPS médio: %.0f   1%% piores: %.0f\nPior quadro: %.1f ms   C++: %.2f ms" % [horda.total(), "   (medindo...)" if medindo else "", r.fps, r.fps_1pc, r.pior_ms, r.cpp_ms])


func _folha() -> Folha:
	return arma(Folha)


func avisar(texto: String, segundos: float) -> void:
	tela.avisar(texto)
	_aviso_ate = Time.get_ticks_msec() / 1000.0 + segundos


static func _raio_multidao(n: int) -> float:
	return sqrt(n * 0.36 / PI) + 3.0
