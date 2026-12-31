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
		jogo.vida = Principal.VIDA_MAXIMA
		await process_frame


func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(PASTA)
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])


func _nuvem() -> Cachimbo.Nuvem:
	var cachimbo := jogo.arma(Cachimbo) as Cachimbo
	for n in cachimbo._nuvens:
		n.resta = 0.0
	cachimbo._soprar()
	cachimbo._nuvens[0].idade = 1.0
	cachimbo._nuvens[0].tamanho = 1.5
	return cachimbo._nuvens[0]


## Chama o avanço das armas à mão, com o jogo parado, para o resultado não
## depender do FPS nem de onde a horda nasceu.
func _altura_do_osso(nome: String) -> float:
	var ossos: Skeleton3D = jogo.jogador.find_children("*", "Skeleton3D", true, false)[0]
	return (ossos.global_transform * ossos.get_bone_global_pose(ossos.find_bone(nome)).origin).y


func _testar_heroi_e_cidade() -> void:
	jogo.set_process(false)
	var heroi := jogo.jogador
	var alturas: Array[float] = []
	for i in 60:
		heroi.direcao = Vector2(0, 1)
		heroi.avancar(1.0 / 60)
		alturas.append(_altura_do_osso("Foot.L"))
	verificar("correndo, o pé sobe e desce", alturas.max() - alturas.min() > 0.2)
	heroi.direcao = Vector2.ZERO
	heroi.cair()
	for i in 180:
		heroi.avancar_queda(1.0 / 60)
	verificar("no fim da partida o herói cai", _altura_do_osso("Head") < 0.8)
	jogo.reiniciar()
	for i in 15:
		heroi.avancar(1.0 / 60)
	verificar("ao recomeçar ele está de pé", _altura_do_osso("Head") > 1.2)

	var livre := true
	for bloco in jogo.mapa.obstaculos:
		for k in 16:
			heroi.position = Vector3(bloco.get_center().x, 0, bloco.get_center().y) + Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16)) * 4.0
			heroi.direcao = (bloco.get_center() - heroi.plano()).normalized()
			for i in 90:
				heroi.avancar(1.0 / 60)
				var onde: Vector2 = jogo.horda.afastar(heroi.plano(), Jogador.RAIO)
				heroi.position = Vector3(onde.x, 0, onde.y)
			livre = livre and not bloco.grow(Jogador.RAIO - 0.02).has_point(heroi.plano()) or _na_quina(bloco, heroi.plano())
	verificar("ninguém atravessa os %d obstáculos" % jogo.mapa.obstaculos.size(), livre)
	heroi.direcao = Vector2.ZERO
	jogo.reiniciar()
	jogo.set_process(true)


## O personagem é redondo: na quina ele chega mais perto que o retângulo crescido.
func _na_quina(bloco: Rect2, onde: Vector2) -> bool:
	return onde.distance_to(onde.clamp(bloco.position, bloco.end)) > Jogador.RAIO - 0.02


func _quadro(vezes := 1) -> void:
	for i in vezes:
		jogo.horda.avancar(1.0 / 60, jogo.jogador.plano(), Vector2(99, 99), 0.0)


func _testar_novidades() -> void:
	jogo.reiniciar()
	jogo.set_process(false)
	var heroi := jogo.jogador
	verificar("toda arma tem o seu ícone", _icones_diferentes())

	jogo.ganhar_arma(Isqueiro)
	var isqueiro := jogo.arma(Isqueiro) as Isqueiro
	jogo.horda.definir_vida(1000.0)
	heroi.rotation.y = 0.0
	jogo.horda.cercar(Vector2.ZERO, 2.0, 8)
	isqueiro._espera = 0.0
	for i in 40:
		isqueiro.avancar(1.0 / 60)
	var golpes: PackedFloat32Array = jogo.horda.tirar_golpes()
	var so_na_frente := golpes.size() > 0
	for i in golpes.size() / 4:
		so_na_frente = so_na_frente and golpes[i * 4 + 1] > 1.0
	verificar("a chama do isqueiro só queima quem está na frente", so_na_frente)
	verificar("cada golpe da chama vira um número", golpes.size() >= 12)
	jogo.tela.marcas.golpear(golpes)
	verificar("os números aparecem na tela", jogo.tela.marcas.total() > 0)
	var cresce := true
	for n in range(1, Isqueiro.NIVEIS.size()):
		cresce = cresce and Isqueiro.NIVEIS[n].alcance > Isqueiro.NIVEIS[n - 1].alcance and Isqueiro.NIVEIS[n].meia_abertura > Isqueiro.NIVEIS[n - 1].meia_abertura
	verificar("a chama cresce a cada nível", cresce)

	jogo.pegar_item(jogo.itens[0])
	for i in 4:
		jogo.evoluir_arma(isqueiro)
	verificar("só o isqueiro no máximo ainda não funde", jogo.tem(Isqueiro) and not jogo.tem(FolhaEmChamas))
	for i in 4:
		jogo.evoluir_arma(jogo._folha())
	verificar("folha e isqueiro no máximo viram a folha em chamas", jogo.tem(FolhaEmChamas) and not jogo.tem(Isqueiro) and jogo.armas.size() == 2)
	verificar("a fusão não volta a oferecer as armas gastas", jogo._montar_opcoes().all(func(o: Dictionary) -> bool: return o.titulo not in ["Folha", "Isqueiro", "Folha em chamas"]))
	jogo._folha().avancar(0.3)
	verificar("a folha em chamas solta labaredas", jogo.horda.tiros() > 0)

	jogo.reiniciar()
	jogo._tempo = Principal.PRIMEIRO_CERCO - 1.0
	jogo._cuidar_dos_eventos()
	verificar("o ataque de larica avisa antes", jogo.horda.total() == 0 and "larica" in jogo.tela._aviso.text)
	jogo._tempo = Principal.PRIMEIRO_CERCO
	jogo._cuidar_dos_eventos()
	var lados := 0
	for p: Vector2 in jogo.horda.posicoes():
		lados |= 1 << (int(p.x > 0) + 2 * int(p.y > 0))
	verificar("a onda cerca o personagem", lados == 15 and jogo.horda.total() >= 18)

	jogo.reiniciar()
	jogo._tempo = Principal.PRIMEIRO_CHEFE
	jogo._proximo_cerco = INF
	jogo._cuidar_dos_eventos()
	_quadro()
	jogo._mostrar_chefe()
	verificar("o chefe aparece com barra de vida e coroa", jogo.tela._linha_chefe.visible and jogo._coroa.visible)
	var chefe: Vector3 = jogo.horda.chefe()
	jogo.horda.explodir(Vector2(chefe.x, chefe.y), 1.0, 9999.0, false)
	_quadro()
	jogo._mostrar_chefe()
	var baus := jogo.itens_chao.filter(func(i: ItemChao) -> bool: return i.tipo == ItemChao.Tipo.BAU)
	verificar("ao cair ele solta um baú", baus.size() == 1 and not jogo.tela._linha_chefe.visible)
	heroi.position = baus[0].position
	jogo._cuidar_dos_itens()
	verificar("o baú evolui uma arma", jogo.armas.size() == 1 and jogo.armas[0].nivel == 1)

	jogo.horda.limpar()
	heroi.position = Vector3.ZERO
	jogo.horda.soltar_gema(Vector2(20, 0), 3)
	jogo.horda.soltar_ouro(Vector2(-20, 0), 7)
	_quadro(120)
	var longe: bool = jogo.horda.ouro() == 0 and jogo.horda.experiencia() == 0
	jogo.usar_item(ItemChao.Tipo.IMA)
	_quadro(180)
	verificar("o ímã puxa ouro e experiência de longe", longe and jogo.horda.ouro() == 7 and jogo.horda.experiencia() == 3)

	var entregas := jogo.entregas
	entregas.avancar(Entregas.PRIMEIRA + 0.1)
	verificar("aparece um pedido no mapa", entregas.fase == Entregas.Fase.BUSCAR and entregas.alvo() != null)
	heroi.position = entregas.alvo()
	entregas.avancar(0.01)
	verificar("pegar o pedido mostra o cliente", entregas.fase == Entregas.Fase.LEVAR and heroi.position.distance_to(entregas.alvo()) > 8.0)
	var antes: int = jogo.horda.ouro()
	var premio := entregas.premio()
	heroi.position = entregas.alvo()
	entregas.avancar(0.01)
	jogo.horda.atrair_gemas()
	_quadro(120)
	verificar("entregar rende o ouro prometido", entregas.feitas == 1 and jogo.horda.ouro() - antes == premio)
	entregas.avancar(Entregas.INTERVALO + 0.1)
	heroi.position = entregas.alvo()
	entregas.avancar(0.01)
	entregas.avancar(Entregas.PRAZO + 0.1)
	verificar("fora do prazo o cliente desiste", entregas.feitas == 1 and entregas.fase == Entregas.Fase.ESPERA)
	var bons := true
	for i in 300:
		heroi.position = Vector3(randf_range(-34, 34), 0, randf_range(-34, 34))
		var p := jogo.ponto_livre(9.0, 16.0)
		bons = bons and jogo.horda.afastar(p, 0.9) == p and maxf(absf(p.x), absf(p.y)) <= 33.0
	verificar("pedido e cliente nunca caem dentro de um obstáculo", bons)
	await _fotografar_novidades()
	jogo.reiniciar()
	jogo.set_process(true)


func _testar_animacoes() -> void:
	jogo.reiniciar()
	jogo.set_process(false)
	var corpo := jogo.jogador._corpo
	var ossos := corpo._esqueleto
	var elastico := func() -> float:
		var garfo := ossos.get_bone_global_pose(ossos.find_bone("Fist.R")) * Boneco._descanso
		return garfo.distance_to(ossos.get_bone_global_pose(ossos.find_bone("PoleTarget.R")).origin)
	for i in 60:
		corpo.avancar(1.0 / 60, 0.0, true)
	var esticado: float = elastico.call()
	var mao := ossos.get_bone_global_pose(ossos.find_bone("Fist.L")).origin
	var bolsa := ossos.get_bone_global_pose(ossos.find_bone("PoleTarget.R")).origin
	verificar("a mão esquerda puxa o elástico", esticado > 0.4 and mao.distance_to(bolsa) < 0.1)
	for i in 40000:
		corpo.avancar(1.0 / 60, 0.0, true)
	var braco := ossos.get_bone_global_pose(ossos.find_bone("LowerArm.L"))
	verificar("dez minutos mirando não deformam o braço", braco.is_finite() and absf(braco.basis.determinant() - 1.0) < 0.01)
	corpo.atirou(0.28)
	corpo.avancar(0.001, 0.0, true)
	for i in 3:
		corpo.avancar(1.0 / 60, 0.0, true)
	verificar("no tiro o elástico solta", elastico.call() < esticado * 0.5)

	jogo._pegar_tudo()
	var folha := jogo._folha()
	var quantas: Array[int] = []
	for n in Folha.NIVEIS.size():
		folha.definir_nivel(n)
		folha.avancar(0.01)
		quantas.append(folha._figuras.filter(func(f: MeshInstance3D) -> bool: return f.visible).size())
	verificar("as folhas vão de uma a três", quantas == [1, 1, 2, 2, 3])
	jogo.horda.limpar()
	jogo.horda.definir_vida(1.0)
	jogo.horda.definir_alvo(200)
	jogo.horda.definir_anel(2.0, 4.0)
	_quadro()
	jogo.horda.definir_alvo(0)
	verificar("cada folha está no próprio lugar", folha.lugar(0).distance_to(folha.lugar(1)) > 3.0 and folha.lugar(1).distance_to(folha.lugar(2)) > 3.0)

	for tipo: Script in [Isqueiro, Ventilador, Cachimbo, Bastao]:
		var a: Arma = jogo.arma(tipo)
		var aparelho: Node3D = a._aparelho
		jogo.jogador.position = Vector3.ZERO
		for i in 120:
			a.avancar(1.0 / 60)
		var perto := aparelho.position
		jogo.jogador.position = Vector3(2, 0, 0)
		a.avancar(1.0 / 60)
		var logo := aparelho.position.x - perto.x
		for i in 120:
			a.avancar(1.0 / 60)
		verificar("%s segue solto, com atraso" % a.nome(), logo < 1.0 and aparelho.position.x - perto.x > 1.5)

	jogo.reiniciar()
	jogo.ganhar_arma(Bastao)
	var bastao := jogo.arma(Bastao) as Bastao
	jogo.horda.definir_vida(1000.0)
	jogo.jogador.rotation.y = 0.0
	for n: int in [0, 4]:
		bastao.nivel = n
		bastao._espera = 0.0
		bastao._faltam = 0
		jogo.horda.limpar()
		jogo.horda.cercar(Vector2.ZERO, 1.8, 12)
		_quadro()
		jogo.horda.tirar_golpes()
		for i in 45:
			bastao.avancar(1.0 / 60)
		var golpes: PackedFloat32Array = jogo.horda.tirar_golpes()
		var atras := 0
		var fogo := 0.0
		for i in golpes.size() / 4:
			atras += int(golpes[i * 4 + 1] < -0.5)
			fogo += golpes[i * 4 + 3]
		if n == 0:
			verificar("o bastão começa batendo só na frente", golpes.size() > 0 and atras == 0 and fogo == 0.0)
		else:
			verificar("no máximo ele bate em toda a volta, duas vezes, com a onda", golpes.size() / 4 == 48 and atras > 0)

	jogo.fagulhas.limpar()
	jogo.fagulhas.avancar(0.01)
	verificar("sem nada acontecendo não há partícula", jogo.fagulhas.total() == 0)
	jogo.fagulhas.estourar(Vector3.UP, 20, Fagulhas.FESTA, 3.0)
	var soltas := jogo.fagulhas.total()
	jogo.fagulhas.avancar(2.0)
	verificar("as partículas nascem e somem", soltas == 20 and jogo.fagulhas.total() == 0)
	jogo.reiniciar()
	jogo.set_process(true)


func _icones_diferentes() -> bool:
	var vistos := {}
	for tipo: Script in [Estilingue, Folha, Isqueiro, Cachimbo, Vaso, Ventilador, Bastao, Dichavador, FolhaEmChamas, Trituradora, Gambiarra, Regador, Tesoura, Vaporizador, Trepadeira, Sementes, Bingo, Shape, Fininho]:
		var a: Arma = tipo.new()
		if a.icone() == null:
			return false
		vistos[a.icone().resource_path] = true
		a.free()
	return vistos.size() == 19


## Avança a partida um número certo de quadros e tira a foto.
func _rodar_quadros(quadros: int, nome: String) -> void:
	jogo.set_process(false)
	for i in quadros:
		jogo.vida = maxf(jogo.vida, 45.0)
		if not jogo.opcoes.is_empty():
			jogo.escolher(0)
		jogo._process(1.0 / 60)
	await foto(nome)


func _fotografar_novidades() -> void:
	jogo.tiro_automatico = true
	jogo.reiniciar()
	jogo.ganhar_arma(Isqueiro)
	for nivel: int in [0, 4]:
		var isqueiro := jogo.arma(Isqueiro) as Isqueiro
		while isqueiro.nivel < nivel:
			isqueiro.evoluir()
		isqueiro._resta = 0.0
		isqueiro._espera = 0.0
		jogo.horda.cercar(jogo.jogador.plano(), 2.6, 9)
		await _rodar_quadros(12, "isqueiro_%d" % nivel)
	jogo.reiniciar()
	jogo.ganhar_arma(Bastao)
	for nivel: int in [0, 4]:
		jogo.arma(Bastao).nivel = nivel
		jogo.arma(Bastao)._espera = 0.0
		jogo.horda.cercar(jogo.jogador.plano(), 1.9, 9)
		await _rodar_quadros(10, "bastao_%d" % nivel)
	jogo.reiniciar()
	jogo.ganhar_arma(Isqueiro)
	for i in 4:
		jogo.evoluir_arma(jogo.arma(Isqueiro))
	jogo._tempo = Principal.PRIMEIRO_CERCO - 1.0
	await _rodar_quadros(75, "cerco")
	jogo._tempo = Principal.PRIMEIRO_CHEFE
	await _rodar_quadros(190, "chefe")
	jogo.pegar_item(jogo.itens[0])
	for i in 4:
		jogo.evoluir_armas()
	jogo.horda.cercar(jogo.jogador.plano(), 5.0, 30)
	await _rodar_quadros(20, "folha_em_chamas")
	jogo.entregas._espera = 0.0
	if jogo.entregas.fase == Entregas.Fase.ESPERA:
		jogo.entregas.avancar(0.01)
	jogo.jogador.position = jogo.entregas.alvo()
	if jogo.entregas.fase == Entregas.Fase.BUSCAR:
		await _rodar_quadros(20, "levando")
	jogo.jogador.position = jogo.entregas.alvo() + Vector3(2.4, 0, 1.0)
	await _rodar_quadros(6, "cliente")
	jogo.jogador.position = jogo.entregas.alvo()
	await _rodar_quadros(6, "entregue")
	jogo.tiro_automatico = false


func _testar_dichavador() -> void:
	jogo.reiniciar()
	jogo.ganhar_arma(Dichavador)
	var moedor := jogo.arma(Dichavador) as Dichavador
	var primeiro := moedor._moedores[0]
	jogo.set_process(false)
	jogo.horda.definir_alvo(0)
	jogo.horda.limpar()
	for i in 60:
		moedor.avancar(1.0 / 60)
	verificar("sem inimigo o dichavador fica com o herói", not primeiro.solto and primeiro.no.visible)
	for n: int in [0, 4]:
		moedor.nivel = n
		moedor._espera = 0.0
		for d in moedor._moedores:
			d.solto = false
		jogo.horda.limpar()
		jogo.horda.definir_vida(3.0)
		jogo.horda.cercar(Vector2.ZERO, 4.5, 14)
		_quadro()
		jogo.horda.tirar_golpes()
		var longe := 0.0
		var soltos := 0
		var golpes := 0
		var fora := false
		for i in 60 * 9:
			moedor.avancar(1.0 / 60)
			_quadro()
			golpes += jogo.horda.tirar_golpes().size() / 4
			var agora := 0
			for d in moedor._moedores:
				if d.solto and d.resta > 0.0:
					agora += 1
					longe = maxf(longe, d.lugar.length())
					fora = fora or not d.lugar.is_finite() or jogo.horda.afastar(d.lugar, 0.3).distance_to(d.lugar) > 0.05
			soltos = maxi(soltos, agora)
			if i == 60:
				await foto("dichavador_%d" % n)
		verificar("dichavador nível %d sai pelo mapa e tritura" % (n + 1), golpes > 10 and longe > 2.5 and longe < 11.0)
		verificar("solta %d de uma vez, sem entrar em obstáculo" % Dichavador.NIVEIS[n].unidades, soltos == Dichavador.NIVEIS[n].unidades and not fora)
		print("      golpes: %d, mais longe: %.1f" % [golpes, longe])
	jogo.horda.limpar()
	for i in 60 * 9:
		moedor.avancar(1.0 / 60)
	verificar("acabado o tempo, todos voltam", moedor._moedores.all(func(d: Dichavador.Moedor) -> bool: return not d.solto))
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_poderes_e_fusoes() -> void:
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.morder(1)
	var normal := Principal.VIDA_MAXIMA - jogo.vida
	jogo._protegido = 0.0
	jogo.vida = Principal.VIDA_MAXIMA
	jogo.usar_item(ItemChao.Tipo.INDICA)
	jogo.morder(1)
	verificar("indica deixa mais resistente", Principal.VIDA_MAXIMA - jogo.vida < normal * 0.5)
	jogo._protegido = 0.0
	jogo.vida = Principal.VIDA_MAXIMA
	jogo.usar_item(ItemChao.Tipo.BASEADO)
	jogo.morder(4)
	verificar("baseado deixa invencível", jogo.vida == Principal.VIDA_MAXIMA)
	jogo.usar_item(ItemChao.Tipo.SATIVA)
	jogo._cuidar_dos_poderes(0.01)
	verificar("sativa acelera pés e armas", jogo.jogador.pressa > 1.2)
	jogo._proximo_texto = 0.0
	jogo._atualizar_textos()
	verificar("a tela mostra os três poderes", jogo.tela._poderes.visible and jogo.tela._poderes.get_child_count() == 3)
	await _rodar_quadros(20, "poderes")
	for i in 1300:
		jogo._cuidar_dos_poderes(0.01)
	jogo._protegido = 0.0
	jogo.morder(1)
	verificar("os poderes acabam", jogo.jogador.pressa == 1.0 and is_equal_approx(Principal.VIDA_MAXIMA - jogo.vida, normal))
	jogo._tempo = Principal.PRIMEIRO_PODER
	jogo._cuidar_dos_eventos()
	verificar("um poder aparece no mapa aos %d s" % Principal.PRIMEIRO_PODER, jogo.itens_chao.any(func(i: ItemChao) -> bool: return i.tipo >= ItemChao.Tipo.INDICA))

	jogo.reiniciar()
	jogo.pegar_item(jogo.itens[0])
	jogo.ganhar_arma(Dichavador)
	for i in 4:
		jogo.evoluir_arma(jogo.arma(Folha))
		jogo.evoluir_arma(jogo.arma(Dichavador))
	verificar("folha e dichavador viram a trituradora", jogo.tem(Trituradora) and not jogo.tem(Dichavador) and jogo.armas.size() == 2)
	jogo.ganhar_arma(Isqueiro)
	for i in 5:
		jogo.evoluir_arma(jogo.arma(Isqueiro))
	verificar("a trituradora não se funde de novo", jogo.tem(Trituradora) and jogo.tem(Isqueiro) and not jogo.tem(FolhaEmChamas))
	jogo.arma(Isqueiro)._espera = 99.0
	jogo.ganhar_arma(Bastao)
	jogo.horda.definir_vida(100.0)
	jogo.horda.cercar(Vector2.ZERO, 1.8, 10)
	_quadro()
	jogo.arma(Bastao)._espera = 0.0
	for i in 12:
		jogo.arma(Bastao).avancar(1.0 / 60)
	verificar("com o isqueiro o bastão queima e espirra fogo", jogo.horda.queimando() > 0 and jogo.horda.tiros() > 0)
	jogo.horda.cercar(Vector2.ZERO, 4.0, 14)
	await _rodar_quadros(12, "trituradora")

	jogo.reiniciar()
	jogo.ganhar_arma(Cachimbo)
	jogo.arma(Cachimbo).nivel = 2
	jogo.horda.definir_vida(100.0)
	jogo.horda.cercar(Vector2.ZERO, 4.0, 18)
	await _rodar_quadros(70, "fumaca")
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_eventos_novos() -> void:
	jogo.reiniciar()
	verificar("sem o Cadarço firme não há esquiva", not jogo.jogador.esquivar())
	jogo.progresso.niveis["esquiva"] = 4
	jogo.reiniciar()
	jogo.set_process(false)
	var antes := jogo.jogador.plano()
	# Andando: parado, a esquiva é um pulo no lugar.
	tecla(KEY_D, true)
	Input.flush_buffered_events()
	jogo.controle.esquivar = true
	for i in 12:
		jogo._process(1.0 / 60)
		if i == 3:
			jogo.morder(4)
	tecla(KEY_D, false)
	Input.flush_buffered_events()
	verificar("a esquiva arranca sem levar mordida", jogo.jogador.plano().distance_to(antes) > 2.5 and jogo.vida == Principal.VIDA_MAXIMA)
	antes = jogo.jogador.plano()
	jogo.controle.esquivar = true
	for i in 12:
		jogo._process(1.0 / 60)
	verificar("sem recarga não tem outra esquiva", jogo.jogador.plano().distance_to(antes) < 0.5 and jogo.jogador.recarga > 0.0)
	jogo.jogador.recarga = 0.0
	verificar("depois da recarga tem", jogo.jogador.esquivar())
	verificar("o botão de esquiva cabe na tela", root.get_visible_rect().encloses(jogo.controle.area_esquiva) and jogo.controle.area_esquiva.size.x >= 90)

	jogo.reiniciar()
	jogo.desafio.trancar(Vector2.ZERO)
	jogo.desafio.avancar(0.01)
	verificar("entrar na zona começa o desafio", jogo.desafio.fase == Desafio.Fase.VALENDO)
	jogo.desafio.avancar(0.01)
	verificar("o desafio chama a horda", jogo.horda.total() >= 10)
	verificar("o primeiro desafio é curto e conta na zona", jogo.desafio.aguentar() == 12.0 and jogo.desafio._contador.visible and jogo.desafio._contador.text == "12")
	await _rodar_quadros(20, "desafio")
	for i in 130:
		jogo.desafio.avancar(0.1)
	verificar("aguentar abre o baú", jogo.desafio.feitos == 1 and jogo.itens_chao.any(func(i: ItemChao) -> bool: return i.tipo == ItemChao.Tipo.BAU))
	verificar("o seguinte é mais longo", jogo.desafio.aguentar() == 16.0)
	jogo.desafio.trancar(Vector2.ZERO)
	jogo.desafio.avancar(0.01)
	jogo.jogador.position = Vector3(20, 0, 0)
	for i in 40:
		jogo.desafio.avancar(0.1)
	verificar("sair da zona perde o desafio", jogo.desafio.fase == Desafio.Fase.ESPERA and jogo.desafio.feitos == 1)

	jogo.reiniciar()
	for tipo: Clima.Tipo in [Clima.Tipo.CHUVA, Clima.Tipo.VENTANIA, Clima.Tipo.MOEDAS, Clima.Tipo.SOL]:
		jogo.clima.comecar(tipo)
		await _rodar_quadros(70, "clima_%d" % tipo)
		for i in 240:
			jogo.clima.avancar(0.1)
			if jogo.clima.tipo == Clima.Tipo.NADA:
				break
		verificar("o clima %d começa e termina" % tipo, jogo.clima.tipo == Clima.Tipo.NADA)
	var nunca := []
	for a: Script in [Estilingue, Folha, Isqueiro, Cachimbo, Ventilador, Vaso, Bastao, Dichavador, Gambiarra, Regador, Tesoura, Vaporizador, Trepadeira, Sementes, FolhaEmChamas, Trituradora, QuantumBoard, Bandeja, Polen, Bingo, Shape, Fininho]:
		if not jogo.clima._ajuda.values().any(func(d: Dictionary) -> bool: return a in d):
			nunca.append(a.get_global_name())
	verificar("toda arma tem um clima que ajuda %s" % [nunca], nunca.is_empty())
	verificar("choveu moeda", jogo.horda.gemas() + jogo.horda.ouro() > 10)

	jogo.reiniciar()
	verificar("a carta sabe o clima da arma", jogo.clima.que_ajudam(Vaso) == [Clima.Tipo.CHUVA] and jogo.clima.que_ajudam(FolhaEmChamas) == [Clima.Tipo.VENTANIA, Clima.Tipo.SOL])
	var novas := {}
	for i in 60:
		for o in jogo._montar_opcoes():
			if o.nova:
				novas[o.titulo] = o.climas
	verificar("toda carta de arma nova diz quando ela rende mais", novas.size() > 5 and novas.values().all(func(c: Array) -> bool: return not c.is_empty()))
	jogo.ganhar_arma(Ventilador)
	var vento := jogo.arma(Ventilador) as Ventilador
	var danos := []
	for n in Ventilador.NIVEIS.size():
		vento.nivel = n
		jogo.horda.limpar()
		jogo.horda.definir_vida(1000.0)
		jogo.horda.definir_alvo(0)
		jogo.horda.cercar(Vector2.ZERO, 3.0, 24)
		_quadro()
		jogo.horda.tirar_golpes()
		vento._espera = 0.0
		vento.avancar(0.001)
		var golpes: PackedFloat32Array = jogo.horda.tirar_golpes()
		danos.append(golpes[2] if golpes.size() > 2 else 0.0)
	verificar("o ventilador machuca desde o nível 1 e cada vez mais %s" % [danos], danos[0] > 0.0 and range(1, danos.size()).all(func(n: int) -> bool: return danos[n] > danos[n - 1]))
	jogo.reiniciar()
	jogo.horda.definir_vida(200.0)
	jogo.especiais.chamar(Especiais.COZINHEIRO)
	jogo.especiais.chamar(Especiais.ESCUDEIRO)
	jogo.horda.cercar(Vector2.ZERO, 5.0, 16)
	for a: Script in [Gambiarra, Regador, Cachimbo]:
		jogo.ganhar_arma(a)
	jogo.evoluir_armas()
	verificar("os dois especiais entram em campo", jogo.horda.especiais().size() == 2)
	var molhou := false
	var riscou := false
	for i in 300:
		jogo.vida = 100.0
		jogo._process(1.0 / 60)
		if not jogo.opcoes.is_empty():
			jogo.escolher(0)
		molhou = molhou or jogo.horda.molhados() > 0
		if jogo.arma(Gambiarra)._raio.visible and not riscou:
			riscou = true
			await foto("gambiarra")
		if i == 200:
			await foto("especiais")
	verificar("o regador molha e a gambiarra solta raio", molhou and riscou)
	verificar("o cozinheiro frita mais gente", jogo.sons.tocados.get("fritar", 0) > 0)
	jogo.set_process(true)
	jogo.reiniciar()


func _tiros_das_sementes(chovendo: bool) -> int:
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.horda.definir_vida(5000.0)
	jogo.ganhar_arma(Sementes)
	if chovendo:
		jogo.clima.comecar(Clima.Tipo.CHUVA)
	jogo.horda.cercar(Vector2.ZERO, 4.0, 20)
	var antes: int = jogo.sons.tocados.get("cuspe", 0)
	var s := jogo.arma(Sementes) as Sementes
	var brotos := 0
	for i in 240:
		s.avancar(jogo.clima.ajuda(s) / 60.0)
		for m in s._mudas:
			brotos += int(m.resta > 0.0 and m.no.scale.x > 1.0)
	return brotos + jogo.sons.tocados.get("cuspe", 0) - antes


func _testar_jeitos() -> void:
	jogo.set_process(false)
	var com := func(tipo: Script, n: int, vida: float) -> Arma:
		jogo.opcoes.clear()
		jogo.tela.fechar_escolha()
		jogo.reiniciar()
		jogo.horda.definir_alvo(0)
		jogo.horda.limpar()
		jogo.horda.definir_vida(vida)
		if not jogo.tem(tipo):
			jogo.ganhar_arma(tipo)
		for i in n:
			jogo.arma(tipo).evoluir()
		return jogo.arma(tipo)
	var passo := func(a: Arma) -> void:
		jogo.quedas = jogo.horda.tirar_mortes()
		a.avancar(1.0 / 60)
		var f := jogo._folha()
		jogo.horda.avancar(1.0 / 60, jogo.jogador.plano(), Vector2(f.position.x, f.position.z) if f else Vector2(99, 99), f.rotation.y if f else 0.0)
	var tirou := []
	for bocas in [1, 4, 9]:
		jogo.reiniciar()
		jogo._protegido = 0.0
		var antes := jogo.vida
		jogo.morder(bocas)
		tirou.append(antes - jogo.vida)
	verificar("a mordida vai de 10 a 19 %s" % [tirou], tirou == [10.0, 19.0, 19.0])
	for tipo: Script in [Estilingue, Folha, Isqueiro, Dichavador, Tesoura]:
		var a: Arma = com.call(tipo, 0, 1.0)
		verificar("%s diz na carta os dois jeitos novos" % a.nome(), a.jeito(1) != "" and a.jeito(3) != "" and a.jeito(2) == "" and not a.tem_jeito(1))
	var acertos := []
	for fura in [0, 1]:
		com.call(Estilingue, 0, 1000.0)
		for x in [3.0, 4.2, 5.4]:
			jogo.horda.cercar(Vector2(x, 0), 0.0, 1)
		jogo.horda.atirar(Vector2(1, 0), Vector2.RIGHT, 18.0, 1.0, 1.1, Principal.SEMENTE, fura)
		_quadro(30)
		acertos.append(jogo.horda.tirar_golpes().size() / 4)
	verificar("a semente que fura acerta dois %s" % [acertos], acertos == [1, 2])
	var e: Estilingue = com.call(Estilingue, 3, 1000.0)
	var broto := e._brotos.deixar(Vector2(4, 0), 6.0)
	for i in 30:
		e._cuidar_dos_brotos(1.0 / 60)
	jogo.horda.cercar(Vector2(4, 0), 0.0, 1)
	e._cuidar_dos_brotos(1.0 / 60)
	verificar("o broto espeta uma vez e murcha", jogo.horda.tirar_golpes().size() == 4 and broto.resta <= 0.3)
	var lentos := []
	var abre := []
	for n in [0, 1, 3]:
		var f: Folha = com.call(Folha, n, 1000.0)
		jogo.horda.cercar(Vector2.ZERO, 1.8, 14)
		var mais := 0
		var de := 99.0
		var ate := 0.0
		for i in 260:
			passo.call(f)
			mais = maxi(mais, jogo.horda.lentos())
			de = minf(de, f.lugar(0).length())
			ate = maxf(ate, f.lugar(0).length())
		lentos.append(mais > 0)
		abre.append(ate - de > 1.0)
	verificar("a resina prende e a roda abre e fecha %s %s" % [lentos, abre], lentos == [false, true, true] and abre == [false, false, true])
	var brasas := []
	for n in [0, 1]:
		var q: Isqueiro = com.call(Isqueiro, n, 1000.0)
		jogo.horda.cercar(Vector2(0, 2), 0.4, 6)
		var mais := 0
		for i in 80:
			passo.call(q)
			mais = maxi(mais, q._brasas.vivas().size())
		brasas.append(mais > 0)
	verificar("a chama deixa brasa no chão a partir do nível 2", brasas == [false, true])
	var pico := []
	for passa in [false, true]:
		com.call(Estilingue, 0, 1000.0)
		jogo.horda.definir_contagio(passa)
		for k in 8:
			jogo.horda.cercar(Vector2(-8 + k * 0.7, 8), 0.0, 1)
		jogo.horda.golpear_cone(Vector2(-8, 8), Vector2.RIGHT, 0.1, PI, 0.1, true, 0.0)
		var mais := jogo.horda.queimando()
		for i in 600:
			jogo.horda.avancar(1.0 / 60, Vector2(60, 8), Vector2(99, 99), 0.0)
			mais = maxi(mais, jogo.horda.queimando())
		pico.append(mais)
		verificar("o fogo sempre acaba", jogo.horda.queimando() == 0)
	jogo.horda.definir_contagio(false)
	verificar("o fogo passa para o vizinho %s" % [pico], pico[0] == 1 and pico[1] >= 2)
	var d: Dichavador = com.call(Dichavador, 3, 1.5)
	var farelo := false
	var nuvem := false
	for i in 900:
		if jogo.horda.total() < 25:
			jogo.horda.cercar(Vector2.ZERO, 5.0, 20)
		passo.call(d)
		farelo = farelo or d._farelo.vivas().size() > 0 and jogo.horda.lentos() > 0
		nuvem = nuvem or d._nuvens[0].resta > 0.0
	verificar("o moedor deixa farelo e solta o pólen", farelo and nuvem)
	var podou := []
	for n in [0, 1, 3]:
		var t: Tesoura = com.call(Tesoura, n, 10.0)
		jogo.horda.cercar(Vector2(0, 1.6), 0.5, 5)
		t._frente = Vector2(0, 1)
		t._espera = 1.0
		var golpe: Dictionary = Tesoura.NIVEIS[n].duplicate()
		golpe.dano = 7.0
		t._cortar(Vector2.ZERO, golpe)
		var caidos: int = jogo.horda.abates()
		_quadro()
		podou.append([jogo.horda.abates() - caidos, t._espera < 0.9])
	verificar("a tesoura poda e pega embalo %s" % [podou], podou == [[0, false], [5, false], [5, true]])
	jogo.opcoes.clear()
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_tesoura() -> void:
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.ganhar_arma(Tesoura)
	jogo.horda.limpar()
	jogo.horda.cercar(Vector2.ZERO, 2.4, 14)
	var antes: int = jogo.horda.total()
	var tesoura := jogo.arma(Tesoura) as Tesoura
	var abriu := 0.0
	var fotos := 0
	for i in 240:
		tesoura.avancar(1.0 / 60)
		jogo.fagulhas.avancar(1.0 / 60)
		_quadro()
		abriu = maxf(abriu, absf(tesoura._metades[0].rotation.y))
		var t := tesoura._corte / Tesoura.DURACAO
		if fotos == 0 and t > 0.6 and t < 0.8 or fotos == 1 and tesoura._cortou:
			await foto("tesoura_%d" % fotos)
			fotos += 1
	verificar("a tesoura abre e corta quem está perto (%d de %d)" % [antes - jogo.horda.total(), antes], abriu > 0.5 and jogo.horda.total() <= antes - 5)
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_socorro() -> void:
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.horda.limpar()
	for raio: float in [3.0, 5.0, 7.0, 9.0]:
		jogo.horda.cercar(Vector2.ZERO, raio, 30)
	var antes: int = jogo.horda.total()
	var vida := jogo.vida
	jogo.usar_item(ItemChao.Tipo.AVIAO)
	for i in 200:
		jogo.socorro.avancar(1.0 / 60)
		_quadro()
		jogo.camera.position = jogo.jogador.position + Principal.CAMERA_BASE
		jogo._atualizar_textos()
		if i in [45, 60]:
			await foto("aviao_%d" % i)
	verificar("o avião limpa a tela (%d de %d)" % [jogo.horda.total(), antes], jogo.horda.total() < antes * 0.1 and jogo.vida == vida and not jogo.socorro.voando)
	jogo.horda.cercar(Vector2.ZERO, 6.0, 30)
	jogo.usar_item(ItemChao.Tipo.FUMACA)
	verificar("a bomba de fumaça trava a horda", jogo.horda.presos() >= 30)
	for i in 40:
		jogo.socorro.avancar(1.0 / 60)
		_quadro()
	await foto("fumaca")
	verificar("a fumaça cobre a área com nuvens macias", jogo.socorro.nuvens.visible and jogo.socorro.nuvens._proxima > 20)
	for i in 330:
		jogo.socorro.avancar(1.0 / 60)
	verificar("e some depois que a horda se solta", jogo.socorro._nevoa <= 0.0)
	jogo.reiniciar()
	verificar("recomeçar limpa a fumaça", not jogo.socorro.nuvens.visible)
	jogo.itens_chao.clear()
	jogo.socorro._espera = 0.0
	jogo.socorro.avancar(0.01)
	verificar("um especial aparece no mapa", jogo.itens_chao.any(func(i: ItemChao) -> bool: return i.tipo >= ItemChao.Tipo.AVIAO))
	jogo.set_process(true)
	jogo.reiniciar()


func _maximo(chave: String) -> int:
	return Progresso.MELHORIAS.filter(func(m: Dictionary) -> bool: return m.chave == chave)[0].maximo


func _oferecer_agora() -> void:
	jogo.opcoes = jogo._montar_opcoes()
	jogo._oferecer_cartas()


func _botao_de_trocar() -> Button:
	var linha: Node = jogo.tela._cartoes.get_child(0)
	return linha.get_child(1) if linha.get_child_count() > 1 else null


## Trocar as cartas: a grátis, as da loja, e o que não pode acontecer.
func _testar_troca() -> void:
	var escala := Vector2(root.size) / root.get_visible_rect().size
	jogo.progresso = Progresso.new()
	jogo.reiniciar()
	jogo.set_process(false)
	verificar("toda partida traz uma troca grátis", jogo.trocas == 1)
	_oferecer_agora()
	await _quadros_do_jogo()
	var antes := jogo.opcoes.map(func(o: Dictionary) -> String: return o.titulo)
	var b := _botao_de_trocar()
	verificar("o botão mostra quantas restam", b != null and "(1)" in b.text and not b.disabled)
	tecla(KEY_R, true)
	tecla(KEY_R, false)
	await process_frame
	verificar("troca imediata é ignorada", jogo.trocas == 1)
	await esperar(0.5)
	await foto("cartas_troca")
	# O botão clicado some junto com as cartas antigas.
	var onde := b.get_global_rect().get_center() * escala
	mouse(onde, true)
	await process_frame
	mouse(onde, false)
	await process_frame
	verificar("clicar troca as três por outras", jogo.trocas == 0 and jogo.opcoes.size() == 3 and jogo.opcoes.all(func(o: Dictionary) -> bool: return o.titulo not in antes))
	verificar("trocar não gasta o nível nem escolhe carta", jogo.nivel == 1 and jogo.armas.size() == 1 and jogo.bonus.is_empty())
	await esperar(0.5)
	verificar("sem trocas o botão fica apagado", _botao_de_trocar().disabled)
	var ficou := jogo.opcoes.duplicate()
	tecla(KEY_R, true)
	tecla(KEY_R, false)
	await process_frame
	jogo.trocar_cartas()
	verificar("e não troca mais", jogo.trocas == 0 and jogo.opcoes == ficou)
	await foto("cartas_troca_acabou")
	tecla(KEY_1, true)
	tecla(KEY_1, false)
	await process_frame
	verificar("depois de trocar dá para escolher", jogo.opcoes.is_empty())
	# As da loja, compradas antes e no meio da partida.
	jogo.progresso.niveis["troca"] = 2
	jogo.reiniciar()
	verificar("a loja soma trocas", jogo.trocas == 3)
	jogo.trocas = 0
	jogo.pausar()
	jogo._abrir_loja_na_pausa()
	jogo.progresso.niveis["troca"] = 4
	jogo.tela.loja._aceita_em = 0
	jogo.tela.loja._sair()
	verificar("comprada na pausa já vale, sem devolver as usadas", jogo.trocas == 2)
	jogo.continuar()
	# Perto do fim faltam cartas: as de antes completam, e sem outra o botão some.
	jogo.por_achar.clear()
	jogo.jogador.chinelo = Jogador.CHINELO_MAXIMO
	for i in Principal.BONUS.size():
		jogo.bonus[Principal.BONUS[i].chave] = 0 if i < 3 else Principal.BONUS_MAXIMO
	_oferecer_agora()
	antes = jogo.opcoes.map(func(o: Dictionary) -> String: return o.titulo)
	jogo.trocar_cartas()
	verificar("com quatro possíveis, a que estava fora entra", jogo.opcoes.size() == 3 and jogo.opcoes.any(func(o: Dictionary) -> bool: return o.titulo not in antes))
	jogo.bonus[Principal.BONUS[0].chave] = Principal.BONUS_MAXIMO
	_oferecer_agora()
	var tinha := jogo.trocas
	jogo.trocar_cartas()
	verificar("sem outra carta o botão some e a troca não se perde", _botao_de_trocar() == null and jogo.trocas == tinha)
	# O pior caso de altura, em pé e deitado.
	jogo.progresso = Progresso.new()
	jogo.reiniciar()
	for tipo: Script in [Dichavador, Bastao, Vaporizador]:
		jogo.ganhar_arma(tipo)
		jogo.arma(tipo).nivel = 3
	for i in 400:
		jogo.opcoes = jogo._montar_opcoes()
		if jogo.opcoes.all(func(o: Dictionary) -> bool: return o.get("premio", "") != ""):
			break
	for lado: Array in [[Vector2i(540, 960), "cartas_troca_cheias"], [Vector2i(1280, 720), "cartas_troca_deitado"]]:
		root.size = lado[0]
		jogo._oferecer_cartas()
		await esperar(0.3)
		verificar("com o botão as cartas cabem em %s" % lado[0], root.get_visible_rect().encloses(jogo.tela._cartoes.get_global_rect()) and _botao_de_trocar() != null and jogo.tela._cartoes.get_global_rect().encloses(_botao_de_trocar().get_global_rect()))
		await foto(lado[1])
	root.size = Vector2i(540, 960)
	jogo.opcoes.clear()
	jogo.tela.fechar_escolha()
	jogo.set_process(true)
	jogo.reiniciar()


## Derruba inimigos comuns até passar de `meta` abates.
func _abater_ate(meta: int) -> void:
	while jogo.horda.abates() < meta:
		jogo.horda.definir_vida(1.0)
		jogo.horda.cercar(Vector2(20, 20), 2.0, mini(40, meta - jogo.horda.abates()))
		jogo.horda.explodir(Vector2(20, 20), 8.0, 500.0, false)
		jogo.horda.avancar(0.001, Vector2.ZERO, Vector2(99, 99), 0.0)
		jogo.horda.tirar_mortes()


## O que cada melhoria da loja ganha no último nível, e só nele.
func _testar_especiais() -> void:
	var p := Progresso.new()
	jogo.progresso = p
	jogo.set_process(false)
	var com := func(chave: String, falta: int) -> void:
		p.niveis.clear()
		p.niveis[chave] = _maximo(chave) - falta
		jogo.opcoes.clear()
		jogo.tela.fechar_escolha()
		jogo.reiniciar()
		jogo.horda.definir_alvo(0)
		jogo.horda.limpar()
	# Café da manhã.
	var curas := []
	for falta in [1, 0]:
		com.call("vida", falta)
		jogo.vida = 50.0
		jogo.horda.soltar_gema(jogo.jogador.plano(), Principal.experiencia_para_subir(1))
		for i in 60:
			jogo.horda.avancar(1.0 / 60, jogo.jogador.plano(), Vector2(99, 99), 0.0)
		jogo._conferir_nivel()
		curas.append([jogo.nivel, jogo.vida])
	verificar("no máximo, subir de nível cura 10 %s" % [curas], curas == [[2, 50.0], [2, 60.0]])
	# Muque.
	var feridos := []
	for falta in [1, 0]:
		com.call("dano", falta)
		_abater_ate(Principal.ENTRE_PANCADAS - 1)
		jogo._cuidar_da_pancada(0.01)
		var cedo := jogo._pancada > 0.0
		_abater_ate(Principal.ENTRE_PANCADAS)
		jogo.horda.definir_vida(1000.0)
		jogo.horda.cercar(jogo.jogador.plano(), 3.0, 12)
		jogo.horda.avancar(0.001, Vector2.ZERO, Vector2(99, 99), 0.0)
		jogo.horda.tirar_golpes()
		for i in 60:
			jogo._cuidar_da_pancada(1.0 / 60)
		feridos.append([cedo, jogo.horda.tirar_golpes().size() / 4])
	verificar("no máximo, 100 abates soltam uma pancada só %s" % [feridos], feridos == [[false, 0], [false, 12]])
	# Tênis novo.
	var andou := []
	for falta in [1, 0]:
		com.call("passo", falta)
		var j := jogo.jogador
		j.limite = 1000.0
		j.direcao = Vector2.RIGHT
		var passos := []
		for i in 240:
			var de := j.position.x
			j.avancar(1.0 / 60)
			passos.append(j.position.x - de)
		andou.append(snappedf(passos[239] / passos[60], 0.001))
		var antes := j.embalado()
		j.mordido()
		andou.append([antes, j.embalado()])
		j.direcao = Vector2.ZERO
		j.limite = 35.0
	verificar("no máximo, 3 s sem parar embalam até a mordida %s" % [andou], andou[0] == 1.0 and andou[1] == [false, false] and andou[2] > 1.07 and andou[3] == [true, false])
	# Cadarço firme.
	var deu := []
	for falta in [1, 0]:
		com.call("esquiva", falta)
		var j := jogo.jogador
		j.recarga = 0.0
		var vezes := 0
		for i in 60:
			vezes += int(j.esquivar())
			j.avancar(1.0 / 60)
		deu.append(vezes)
	verificar("no máximo, duas esquivas seguidas e não três %s" % [deu], deu == [1, 2])
	var voltam := []
	for i in 300:
		jogo.jogador.avancar(1.0 / 60)
		if voltam.is_empty() or voltam[-1] != jogo.jogador.prontas():
			voltam.append(jogo.jogador.prontas())
	verificar("e elas voltam uma de cada vez %s" % [voltam], voltam == [0, 1, 2])
	# Freguesia fiel.
	var pagas := []
	for falta in [1, 0]:
		com.call("entrega", falta)
		var dobros := []
		for i in 8:
			jogo.entregas.feitas = i
			dobros.append(jogo.entregas.em_dobro())
		pagas.append(dobros.count(true))
		if falta == 0:
			jogo.entregas.feitas = 3
			var quarta := jogo.entregas.premio()
			p.niveis["entrega"] = 0
			verificar("a quarta entrega paga o dobro", quarta == roundi(jogo.entregas.premio() * 1.75 * 2.0))
	verificar("no máximo, uma entrega em cada quatro dobra %s" % [pagas], pagas == [0, 2])
	# Mais um vaso.
	var colheu := []
	for falta in [1, 0]:
		var q := Progresso.new()
		q.niveis["vaso"] = 3 - falta
		for i in 8:
			q.vasos[0] = { "flor": 0, "falta": 0.0, "regado": false, "estrelas": 1, "sala": 0 }
			q.colher(0)
		colheu.append(q.estoque[0])
	verificar("no máximo, uma colheita em cada quatro dobra %s" % [colheu], colheu == [8 * Progresso.COLHEITA, 10 * Progresso.COLHEITA])
	# Quantum Board, também comprada no meio da partida.
	var placas := []
	for falta in [1, 0]:
		com.call("quantum", falta)
		placas.append(jogo.arma(QuantumBoard).nivel)
	com.call("quantum", 1)
	jogo.pausar()
	jogo._abrir_loja_na_pausa()
	p.niveis["quantum"] = 5
	jogo.tela.loja._aceita_em = 0
	jogo.tela.loja._sair()
	jogo.continuar()
	placas.append(jogo.arma(QuantumBoard).nivel)
	jogo._voltar_da_loja()
	placas.append(jogo.arma(QuantumBoard).nivel)
	verificar("no máximo, a placa começa no nível 2 %s" % [placas], placas == [0, 1, 1, 1])
	# Carta na manga.
	com.call("troca", 0)
	jogo.ganhar_arma(Vaso)
	jogo.ganhar_arma(Bastao)
	var sempre := true
	for i in 200:
		var fora := jogo._montar_opcoes().map(func(o: Dictionary) -> String: return o.titulo)
		var saem := jogo._montar_opcoes(fora, true)
		var restam := ["Estilingue", "Vaso", "Bastão baseado"].filter(func(n: String) -> bool: return n not in fora)
		sempre = sempre and saem.size() == 3 and (restam.is_empty() or saem.any(func(o: Dictionary) -> bool: return o.titulo in restam)) and saem.all(func(o: Dictionary) -> bool: return o.titulo not in fora)
	verificar("no máximo, toda troca traz evolução de arma", sempre)
	jogo.progresso = Progresso.new()
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_melhorias() -> void:
	var todas: Array[Script] = [Estilingue, Folha, Isqueiro, Cachimbo, Ventilador, Vaso, Bastao, Dichavador, Gambiarra, Regador, Tesoura, Vaporizador, Trepadeira, Sementes, QuantumBoard, Bandeja, Polen, Bingo, Shape, Fininho]
	var piores := []
	for tipo in todas:
		var a: Arma = tipo.new()
		var tabela: Array = tipo.get_script_constant_map().NIVEIS
		if a.bonus_maximo() == "" or a.no_maximo():
			piores.append(a.nome())
		for n in a.maximo():
			a.nivel = n
			var texto := a.melhora()
			if texto == "" or "-" in texto or tabela[n + 1].keys().any(func(c: String) -> bool: return c != "texto" and c not in Arma.CONTAGENS and c not in Arma.MEDIDAS and c not in Arma.ESPERAS):
				piores.append("%s %d: %s" % [a.nome(), n, texto])
		a.free()
	verificar("todo nível melhora algo e nada piora %s" % [piores], piores.is_empty())
	for tipo in todas:
		var dano := [0.0, 0.0]
		jogo.reiniciar()
		jogo.set_process(false)
		if not jogo.tem(tipo):
			jogo.ganhar_arma(tipo)
		var a := jogo.arma(tipo)
		while not a.no_maximo():
			a.evoluir()
		jogo.horda.definir_vida(9000.0)
		jogo.horda.cercar(Vector2.ZERO, 2.5, 14)
		jogo.horda.cercar(Vector2.ZERO, 4.0, 18)
		jogo.controle.atirando = true
		for i in 700:
			a.avancar(1.0 / 60)
			jogo.vida = 100.0
			var folha := jogo._folha()
			jogo.horda.avancar(1.0 / 60, Vector2.ZERO, Vector2(folha.position.x, folha.position.z) if folha else Vector2.ZERO, 0.0)
			var golpes: PackedFloat32Array = jogo.horda.tirar_golpes()
			dano[0] += golpes.size() / 4
		verificar("%s no máximo funciona (%d golpes)" % [a.nome(), dano[0]], dano[0] > 0)
	jogo.controle.soltar()
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.opcoes.clear()
	for tipo: Script in [Dichavador, Bastao, Vaporizador]:
		jogo.ganhar_arma(tipo)
		jogo.arma(tipo).nivel = 3
	jogo.por_achar.clear()
	for i in 40:
		jogo.opcoes = jogo._montar_opcoes()
		if jogo.opcoes.all(func(o: Dictionary) -> bool: return o.get("premio", "") != ""):
			break
	jogo.tela.oferecer(jogo.opcoes)
	await esperar(0.3)
	var cabe := root.get_visible_rect().encloses(jogo.tela._cartoes.get_global_rect())
	for c in jogo.tela._cartoes.get_children().slice(1):
		cabe = cabe and c.get_global_rect().grow(1.0).encloses(c.get_child(0).get_child(0).get_child(1).get_global_rect())
	verificar("as cartas com números cabem na tela", cabe)
	await foto("cartas_maximo")
	jogo.opcoes.clear()
	jogo.tela.fechar_escolha()
	jogo.set_process(true)
	jogo.reiniciar()
	var praca := Vector2(-3 * Mapa.QUADRA, -3 * Mapa.QUADRA)
	var solido := jogo.mapa.obstaculos.any(func(r: Rect2) -> bool: return r.size.is_equal_approx(Vector2.ONE * 0.8) and r.position.distance_to(praca) < 5.0)
	verificar("os pés das praças não travam o caminho", not solido)


func _testar_jardinagem() -> void:
	var no_seco := _tiros_das_sementes(false)
	var na_chuva := _tiros_das_sementes(true)
	verificar("na chuva as sementes rendem mais (%d contra %d)" % [na_chuva, no_seco], na_chuva > no_seco * 1.2)
	jogo._proximo_texto = 0.0
	jogo._atualizar_textos()
	verificar("a tela marca a arma em alta", jogo.tela._armas.get_children().any(func(c: Casa) -> bool: return c.em_alta))
	await foto("em_alta")
	for a: Script in [Tesoura, Vaporizador, Trepadeira, Sementes, Regador]:
		jogo.reiniciar()
		jogo.set_process(false)
		jogo.horda.definir_vida(500.0)
		jogo.ganhar_arma(a)
		jogo.horda.cercar(Vector2.ZERO, 2.2, 12)
		jogo.horda.cercar(Vector2.ZERO, 4.5, 16)
		var golpes := 0
		for i in 420:
			jogo.arma(a).avancar(1.0 / 60)
			_quadro()
			golpes += jogo.horda.tirar_golpes().size() / 4
		verificar("%s acerta a horda" % jogo.arma(a).nome(), golpes > 5)
		await foto("jardim_%s" % a.get_global_name().to_lower())
	jogo.reiniciar()
	jogo.horda.definir_vida(500.0)
	jogo.ganhar_arma(Trepadeira)
	jogo.ganhar_arma(Tesoura)
	jogo.horda.cercar(Vector2.ZERO, 2.0, 12)
	_quadro()
	var trepadeira := jogo.arma(Trepadeira) as Trepadeira
	trepadeira._espera = 0.0
	trepadeira.avancar(0.01)
	trepadeira.avancar(0.01)
	verificar("a trepadeira prende", jogo.horda.presos() > 0)
	(jogo.arma(Tesoura) as Tesoura)._frente = trepadeira._galhos[0].lugar.normalized()
	(jogo.arma(Tesoura) as Tesoura)._cortar(Vector2.ZERO, Tesoura.NIVEIS[0])
	verificar("a tesoura corta o galho em folhas afiadas", jogo.horda.tiros() == Tesoura.LAMINAS and trepadeira._galhos[0].resta <= 0.0)
	for com_fumaca: bool in [false, true]:
		trepadeira._espera = 0.0
		trepadeira.avancar(0.01)
		var g := trepadeira._galhos[0]
		if com_fumaca:
			jogo.ganhar_arma(Cachimbo)
			var n := _nuvem()
			n.lugar = g.lugar
		var antes := g.resta
		trepadeira._espera = 9.0
		trepadeira.avancar(0.1)
		verificar("na fumaça o galho dura mais" if com_fumaca else "sem fumaça o galho gasta normal", (antes - g.resta < 0.06) == com_fumaca)
		g.resta = 0.0
	jogo.ganhar_arma(Vaporizador)
	jogo.ganhar_arma(Isqueiro)
	(jogo.arma(Vaporizador) as Vaporizador)._soprar(Vector2.ZERO, Vaporizador.NIVEIS[4])
	verificar("com o isqueiro o vaporizador vira lança-chamas", jogo.horda.queimando() > 0)
	jogo.reiniciar()
	jogo.horda.definir_vida(500.0)
	jogo.ganhar_arma(Sementes)
	var tiros: Array[int] = []
	for i in 2:
		if i == 1:
			jogo.ganhar_arma(Regador)
		jogo.horda.limpar()
		jogo.horda.cercar(Vector2.ZERO, 5.0, 20)
		var sementes := jogo.arma(Sementes) as Sementes
		for m in sementes._mudas:
			m.resta = 0.0
		sementes._espera = 0.0
		for k in 100:
			sementes.avancar(1.0 / 60)
		tiros.append(jogo.horda.tiros())
	verificar("adubadas, as mudas atiram em dobro", tiros[0] > 0 and tiros[1] >= tiros[0] * 2)
	jogo.musica.tensa = true
	for i in 90:
		jogo.musica._process(1.0 / 60)
	verificar("a música toca e acelera no aperto", jogo.musica.playing and jogo.musica.pitch_scale > 1.1)
	jogo.musica.tensa = false
	jogo.jogador.position = Vector3(-9.0, 0, -7.0)
	await _rodar_quadros(20, "praca")
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_loja() -> void:
	const ARQUIVO := "user://teste_progresso.cfg"
	DirAccess.remove_absolute(ARQUIVO)
	verificar("o teste não usa o progresso de verdade", jogo.progresso._arquivo == "")
	var p := Progresso.new(ARQUIVO)
	p.predio.andares = 2
	var vida := Progresso.MELHORIAS[0]
	verificar("sem ouro a loja não vende", not p.comecou() and not p.comprar(vida) and not p.plantar(0, Progresso.Flor.INDICA))
	p.ouro = 1000
	verificar("comprar cobra e o preço sobe", p.comprar(vida) and p.ouro == 940 and p.custo(vida) == 120)
	verificar("mais um vaso abre lugar na estufa", p.comprar(Progresso.MELHORIAS[5]) and p.vasos.size() == 3)
	p.plantar(0, Progresso.Flor.INDICA)
	p.plantar(1, Progresso.Flor.CASA)
	verificar("planta ocupada não aceita outra", not p.plantar(0, Progresso.Flor.CASA) and not p.colher(0))
	verificar("cuida uma vez por partida", p.cuidar(0, 3) and not p.cuidar(0, 1))
	p.fechar_partida(50, 80.0)
	verificar("bem cuidada cresce mais depressa", p.pronta(0) and p.pronta(1))
	verificar("colher enche o estoque", p.colher(0) and p.estoque[Progresso.Flor.INDICA] == 3 and p.quantas(Progresso.Flor.INDICA, 3) == 3 and p.vasos[0].flor < 0)
	var lido := Progresso.new(ARQUIVO)
	verificar("o progresso volta igual do arquivo", lido.ouro == p.ouro and lido.niveis == p.niveis and lido.estoque == p.estoque and lido._finas == p._finas and lido.vasos == p.vasos)
	DirAccess.remove_absolute(ARQUIVO)

	jogo.reiniciar()
	jogo.set_process(false)
	jogo.progresso = p
	p.niveis["chance"] = 1
	jogo.reiniciar()
	verificar("a melhoria de vida vale na partida", jogo.vida == 110.0)
	verificar("a flor de três estrelas sai primeiro", p.melhor(Progresso.Flor.INDICA) == 3 and p.melhor(Progresso.Flor.CASA) == 1)
	p.entregar_flor(Progresso.Flor.INDICA, 3)
	verificar("entregar tira só a flor daquela estrela", p.estoque[1] == 2 and p.quantas(1, 3) == 2 and p.quantas(1, 1) == 0)
	p._finas.assign(range(9).map(func(_i: int) -> Array: return [0, 0]))
	p.estoque.assign([0, 1, 0, 0, 0, 0, 0, 0, 0])
	jogo.entregas.avancar(Entregas.PRIMEIRA + 1.0)
	jogo.jogador.position = jogo.entregas._ponto.position
	jogo.entregas.avancar(0.01)
	verificar("o cliente pede a flor do estoque", jogo.entregas.flor == Progresso.Flor.INDICA and jogo.entregas.premio() == 40)
	jogo.jogador.position = jogo.entregas._ponto.position
	jogo.entregas.avancar(0.01)
	var normal: float = jogo.resistente
	verificar("entregar gasta a flor e dá o poder", p.estoque[Progresso.Flor.INDICA] == 0 and jogo.resistente > 0.0)
	p.guardar_flores(Progresso.Flor.INDICA, 3, 1)
	jogo.entregas.flor = Progresso.Flor.INDICA
	jogo.entregas.estrelas = 3
	jogo.entregas.feitas = 0
	verificar("três estrelas pagam o dobro", jogo.entregas.premio() == 80)
	jogo.entregas._entregar()
	verificar("e o poder dura mais", jogo.resistente > normal * 1.5 and p.estoque[1] == 0)
	var vida_antes := jogo.vida_maxima()
	var recarga_antes := jogo.jogador.recarga_total
	jogo.ganhar_bonus("couro")
	jogo.ganhar_bonus("molas")
	verificar("os bônus valem na hora", jogo.vida == vida_antes + 15.0 and is_equal_approx(jogo.jogador.recarga_total, recarga_antes * 0.9))
	jogo.resistente = 0.0
	jogo._protegido = 0.0
	jogo.vida = 1.0
	jogo.morder(4)
	verificar("a segunda chance levanta", not jogo.acabou and jogo.vida > 60.0)
	var guardado := p.ouro
	jogo._protegido = 0.0
	jogo.vida = 1.0
	jogo.morder(4)
	verificar("depois dela a partida acaba e o ouro fica", jogo.acabou and p.ouro == guardado + jogo.horda.ouro())
	await foto("fim_com_loja")
	p.plantar(0, Progresso.Flor.SATIVA)
	p.vasos[1] = { "flor": 0, "falta": 0.0, "regado": false, "estrelas": 1 }
	jogo.tela.loja.abrir(p)
	for q in 3:
		await process_frame
	verificar("a loja cabe na tela", root.get_visible_rect().encloses(jogo.tela.loja._corpo.get_global_rect()))
	var vitrine := jogo.tela.loja._vitrine
	verificar("a vitrine mostra só o que foi comprado", vitrine._objetos.vida.visible and vitrine._objetos.chance.visible and not vitrine._objetos.dano.visible)
	var mudam := true
	for melhoria in Progresso.MELHORIAS:
		var antes := 0
		for nivel in range(1, melhoria.maximo + 1) if melhoria.chave != "vaso" else []:
			p.niveis[melhoria.chave] = nivel
			vitrine.atualizar(p)
			var pontos: int = vitrine._objetos[melhoria.chave].mesh.surface_get_array_len(0)
			mudam = mudam and vitrine._objetos[melhoria.chave].visible and pontos > antes
			antes = pontos
	verificar("cada nível de cada melhoria põe algo novo na loja", mudam)
	for q in 30:
		await process_frame
	await foto("loja_cheia")
	jogo.tela.loja._trocar(true)
	for q in 60:
		await process_frame
	await foto("estufa_cheia")
	jogo.tela.loja._trocar(false)
	var livres := true
	for flor in Progresso.FLORES.size():
		livres = livres and Vitrine._vaso(flor, 1.0, true).get_aabb().end.y + 1.0 < Vitrine._acender(1).get_aabb().position.y
	verificar("planta crescida não encosta na luz da estufa", livres)
	for nivel in [1, 3]:
		for chave: String in Moveis.LUGARES:
			p.niveis[chave] = mini(nivel, _maximo(chave))
		vitrine.atualizar(p)
		for q in 60:
			await process_frame
		await foto("loja_nivel_%d" % nivel)
	root.size = Vector2i(1280, 720)
	for chave: String in Moveis.LUGARES:
		p.niveis[chave] = _maximo(chave)
	vitrine.atualizar(p)
	for q in 5:
		await process_frame
	await foto("loja_deitada")
	root.size = Vector2i(540, 960)
	for q in 3:
		await process_frame
	verificar("com a loja aberta a cidade não é desenhada", root.disable_3d)
	await foto("loja")
	jogo.tela.loja._trocar(true)
	verificar("a estufa tem um pé por vaso", vitrine._vasos.size() == p.vasos.size())
	var broto := vitrine._vasos[0].mesh
	await _testar_cuidado(p)
	verificar("regar muda o vaso na estufa", vitrine._vasos[0].mesh != broto)
	for q in 40:
		await process_frame
	await foto("estufa")
	root.size = Vector2i(1280, 720)
	for q in 3:
		await process_frame
	verificar("a loja cabe na tela deitada", root.get_visible_rect().encloses(jogo.tela.loja._corpo.get_global_rect()))
	await foto("estufa_deitada")
	root.size = Vector2i(540, 960)
	for q in 3:
		await process_frame
	jogo.tela.loja._aceita_em = 0
	jogo.tela.loja._sair()
	verificar("abrir a porta começa outra partida", not jogo.acabou and not jogo.tela.loja.visible and not root.disable_3d)
	jogo.opcoes.assign(jogo._montar_opcoes())
	jogo.opcoes[0] = { "titulo": Principal.BONUS[1].titulo, "texto": Principal.BONUS[1].texto, "icone": Principal.BONUS[1].icone, "nivel": 0, "maximo": 4, "nova": false, "etiqueta": "BÔNUS 2 DE 5", "aplicar": jogo.ganhar_bonus.bind("cafe") }
	jogo.tela.oferecer(jogo.opcoes)
	await foto("cartas")
	jogo.escolher(0)
	verificar("a carta de bônus funciona", jogo.bonus.cafe == 1)
	jogo.progresso = Progresso.new()
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_cuidado(p: Progresso) -> void:
	var loja := jogo.tela.loja
	var c := loja._cuidado
	p.vasos[0].falta = 60.0
	loja._cuidar(0)
	c.set_process(false)
	for q in 3:
		await process_frame
	verificar("o cuidado abre na planta tocada, inteira na tela", loja.cuidando() and c.fase == Cuidado.Fase.REGAR and not fora_da_tela(c))
	p.niveis["quantum"] = 5
	loja._vitrine.atualizar(p)
	loja._vitrine._vasos.map(func(v: MeshInstance3D) -> void: v.hide())
	var topo := -INF
	for parte in loja._vitrine._planta.get_children():
		if parte != c._regador and parte not in c._gotas:
			topo = maxf(topo, (parte.global_transform * parte.get_aabb()).end.y)
	var luz := loja._vitrine._placas
	verificar("a luz fica acima da planta", (luz.global_transform * luz.get_aabb()).position.y > topo)
	for i in 300:
		c.avancar(0.05)
	verificar("a rega espera o botão de começar", c._comecar.visible and c._regada == 0 and c._despejo <= 0.0)
	await foto("cuidado_espera")
	loja._sair()
	verificar("sair antes de começar não gasta o cuidado", not loja.cuidando() and p.pode_cuidar(0) and loja._vitrine._vasos[0].visible)
	loja._cuidar(0)
	for q in 3:
		await process_frame
	var botao := c._comecar.get_global_rect().get_center()
	mouse(botao, true)
	mouse(botao, false)
	for q in 3:
		await process_frame
	verificar("tocar em começar libera a rega", not c._esperando and not c._comecar.visible)
	c.tocar(Vector2.ZERO)
	verificar("tocar durante a explicação não vale", c._despejo <= 0.0)
	c.avancar(Cuidado.LEITURA + 0.01)
	c.avancar(0.02)
	await foto("cuidado_regar")
	for vez in 3:
		for i in 400:
			if absf(c.marcador() - c._alvo) < 0.02 and c._despejo <= 0.0:
				break
			c.avancar(0.005)
		if vez == 1:
			await apertar_espaco()
			verificar("o espaço também rega", c._despejo > 0.0)
		else:
			c.tocar(Vector2.ZERO)
		for i in 20:
			c.avancar(0.02)
		if vez == 0:
			await foto("cuidado_agua")
		for i in 40:
			c.avancar(0.02)
	verificar("acertar o verde dá nota cheia na rega", is_equal_approx(c.notas[0], 1.0) and c.fase == Cuidado.Fase.PODAR)
	for i in 60:
		c.avancar(0.05) if c._leitura > 0.0 else null
	await foto("cuidado_podar")
	var pelo_espaco := true
	for f in c._folhas.duplicate():
		if f.amarela and pelo_espaco:
			pelo_espaco = false
			mover_mouse(c._na_tela(c._meio(f)))
			await apertar_espaco()
			verificar("o espaço corta a folha embaixo do mouse", f.cortada)
		elif f.amarela:
			mouse(c._na_tela(c._meio(f)), true)
			mouse(c._na_tela(c._meio(f)), false)
			await process_frame
			await process_frame
	verificar("o toque corta a folha amarela certa", is_equal_approx(c.notas[1], 1.0) and c.fase == Cuidado.Fase.PRAGAS)
	await esperar(0.8)
	var visto := false
	for i in 1200:
		c.avancar(0.02)
		if c._pragas.size() == 3 and not visto:
			visto = true
			await foto("cuidado_pragas")
		if not c._pragas.is_empty() and c._pragas[0].idade > 1.9:
			c.tocar(c._na_tela(c._pragas[0].no.global_position))
		if c.fase == Cuidado.Fase.FIM:
			break
	verificar("espantar todas as pragas fecha com três estrelas", visto and c.estrelas == 3)
	c.avancar(1.4)
	await foto("cuidado_fim")
	loja._sair()
	await process_frame
	verificar("o capricho fica na planta e a estufa volta", p.vasos[0].estrelas == 3 and p.vasos[0].regado and not loja.cuidando() and loja.visible and loja._vitrine._vasos[0].visible)
	verificar("não dá para cuidar duas vezes", not p.pode_cuidar(0))
	p.plantar(1, Progresso.Flor.CASA) if p.vasos[1].flor < 0 else null
	p.vasos[1].falta = 30.0
	loja._cuidar(1)
	await apertar_espaco()
	verificar("o espaço começa o minigame", not c._esperando and loja.cuidando())
	for i in 3000:
		c.avancar(0.02)
		if c.fase == Cuidado.Fase.FIM:
			break
	verificar("sem tocar em nada o jogo termina sozinho com uma estrela", c.fase == Cuidado.Fase.FIM and c.estrelas == 1)
	root.size = Vector2i(1280, 720)
	for q in 3:
		await process_frame
	await foto("cuidado_deitado")
	root.size = Vector2i(540, 960)
	for q in 3:
		await process_frame
	loja._sair()
	p.vasos[1].falta = 0.0
	p.vasos[1].estrelas = 2
	p.guardar_flores(Progresso.Flor.CASA, 2, 3)
	p.guardar_flores(Progresso.Flor.SATIVA, 3, 3)
	loja._refazer()
	c.set_process(true)


func apertar_espaco() -> void:
	tecla(KEY_SPACE, true)
	tecla(KEY_SPACE, false)
	await process_frame
	await process_frame


## A planta do minigame tem de caber inteira na tela.
func fora_da_tela(c: Cuidado) -> bool:
	return c._folhas.any(func(f: Cuidado.Ramo) -> bool: return not Rect2(Vector2.ZERO, c.size).has_point(c._na_tela(c._meio(f))))


func _testar_pausa() -> void:
	jogo.reiniciar()
	await esperar(0.4)
	tecla(KEY_ESCAPE, true)
	tecla(KEY_ESCAPE, false)
	await process_frame
	await process_frame
	var tempo := jogo._tempo
	var onde: Vector2 = jogo.horda.posicoes()[0]
	var tudo := jogo.tela._pausa.visible and jogo.pausado
	await esperar(0.4)
	verificar("Esc para o relógio e a horda", tudo and jogo._tempo == tempo and jogo.horda.posicoes()[0] == onde)
	await foto("pausa")
	jogo.pausar()
	tecla(KEY_ESCAPE, true)
	tecla(KEY_ESCAPE, false)
	await esperar(0.2)
	verificar("Esc de novo continua de onde parou", not jogo.pausado and not jogo.tela._pausa.visible and jogo._tempo > tempo and jogo._tempo < tempo + 1.0)
	jogo.tela._botao_pausa.pressed.emit()
	verificar("o botão da tela pausa", jogo.pausado)
	jogo.tela._botao_encerrar.pressed.emit()
	verificar("encerrar pede um segundo toque", jogo.pausado and not jogo.acabou)
	jogo.tela._botao_encerrar.pressed.emit()
	verificar("encerrar mostra o fim da partida", jogo.acabou and not jogo.pausado and jogo.tela._fim.visible)
	jogo.pausar()
	verificar("não pausa depois do fim", not jogo.pausado)
	jogo.reiniciar()
	jogo.pausa_ao_sair = true
	jogo.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	verificar("sair do jogo pausa sozinho", jogo.pausado)
	jogo.pausa_ao_sair = false
	jogo.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	verificar("o botão voltar do celular continua", not jogo.pausado)
	jogo.reiniciar()


func _preparar_arma(tipo: Script, vida: float) -> Arma:
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.horda.limpar()
	jogo.horda.definir_vida(vida)
	jogo.ganhar_arma(tipo)
	return jogo.arma(tipo)


func _passar(a: Arma, quadros: int) -> void:
	for i in quadros:
		a.avancar(1.0 / 60)
		jogo.fagulhas.avancar(1.0 / 60)
		_quadro()


func _testar_seda() -> void:
	var p := jogo.progresso
	p.predio.andares = 3
	verificar("o Seda começa trancado", not p.escalar(3))
	p.predio.arvore = { "seda": 1 }
	verificar("liberado, o Seda sai para a rua", p.escalar(3))
	jogo.tiro_automatico = true
	jogo.reiniciar()
	jogo.set_process(false)
	var f := jogo.arma(Fininho) as Fininho
	verificar("o Seda começa com o Fininho e mais vida", f != null and not jogo.tem(Estilingue) and jogo.vida_maxima() == Principal.VIDA_MAXIMA + 10)
	jogo.horda.limpar()
	jogo.horda.definir_vida(1.0)
	jogo.horda.cercar(Vector2.ZERO, 1.5, 12)
	var antes: int = jogo.horda.total()
	_passar(f, 30)
	verificar("no celular o Seda não corta sem o botão", jogo.horda.total() == antes)
	jogo.controle.atacando = true
	_passar(f, 90)
	verificar("os três cortes derrubam quem está perto", jogo.horda.total() < antes)
	_testar_golpe_na_hora(f)
	_testar_dedos_do_seda()
	_testar_sopro(f)
	_testar_corpo_do_golpe(f)
	jogo._cuidar_dos_golpes()
	verificar("no nível 1 não há botão de especial", not jogo.tela.golpes[0].visible and not jogo.tela.golpes[1].visible and not jogo.controle.com_golpes)

	f.evoluir()
	jogo.horda.limpar()
	jogo.horda.definir_vida(1000.0)
	jogo.jogador.position = Vector3.ZERO
	jogo.horda.cercar(Vector2(2, 0), 0.3, 3)
	f.avancar_no_gesto(Vector2.RIGHT)
	for i in 30:
		jogo.jogador.avancar(1.0 / 60)
		f.avancar(1.0 / 60)
		if f._modo == Fininho.Modo.LIVRE:
			break
	verificar("o tranco faz o Passo de Fumaça no nível 2", jogo.jogador.plano().length() > 2.5)
	verificar("o avanço não gasta a esquiva", jogo.jogador.recarga == 0.0)

	f.evoluir()
	f.evoluir()
	jogo._cuidar_dos_golpes()
	verificar("os dois botões aparecem", jogo.tela.golpes[0].visible and jogo.tela.golpes[1].visible and jogo.controle.com_golpes)
	jogo.horda.tirar_golpes()
	jogo.horda.limpar()
	jogo.horda.cercar(jogo.jogador.plano(), 2.0, 10)
	jogo.controle.golpes[0] = true
	jogo._cuidar_dos_golpes()
	_passar(f, 12)
	verificar("o Redemoinho corta em volta e entra em recarga", jogo.horda.tirar_golpes().size() > 0 and f.recargas[0] > 0.0)
	jogo.horda.limpar()
	jogo.jogador.position = Vector3.ZERO
	jogo.jogador.esquivando = 0.0
	f._modo = Fininho.Modo.LIVRE
	jogo.horda.cercar(Vector2(5, 0), 0.3, 3)
	jogo.controle.golpes[1] = true
	jogo._cuidar_dos_golpes()
	for i in 60:
		jogo.jogador.avancar(1.0 / 60)
		f.avancar(1.0 / 60)
		if f._modo != Fininho.Modo.QUEDA:
			break
	verificar("a Queda da Brasa salta até a horda", jogo.jogador.plano().x > 3.0 and f._brasa > 0.0)

	jogo.jogador.position = Vector3.ZERO
	jogo.jogador.esquivando = 0.0
	jogo.horda.limpar()
	jogo.horda.cercar(Vector2.ZERO, 3.0, 8)
	f.evoluir()
	f._modo = Fininho.Modo.LIVRE
	f.soltar_mil_cortes()
	verificar("sem a barra cheia não há Mil Cortes", f._modo == Fininho.Modo.LIVRE)
	f.carga_de_cortes = Fininho.CORTES_PARA_ENCHER
	f.soltar_mil_cortes()
	var cortes := 0
	while f._modo == Fininho.Modo.ZIGUE and cortes < 200:
		jogo.jogador.avancar(1.0 / 60)
		f.avancar(1.0 / 60)
		cortes += 1
	verificar("no máximo, os Mil Cortes vão e terminam", cortes > 5 and f._modo == Fininho.Modo.LIVRE)
	jogo.ganhar_arma(Isqueiro)
	jogo.ganhar_arma(Ventilador)
	verificar("o Fininho tem os dois combos", f._em_brasa() and Combos.lista().filter(func(c: Dictionary) -> bool: return Fininho in c.armas).size() == 2)
	jogo.controle.atacando = false
	jogo.passear()
	verificar("na cidade os botões somem", not jogo.tela.golpes[0].visible and not jogo.controle.com_golpes)
	p.predio.quem = 0
	jogo.tiro_automatico = false
	jogo.reiniciar()
	jogo.set_process(true)


## O golpe largo só fere, e só segura o jogo, quando a lâmina desce.
func _testar_golpe_na_hora(f: Fininho) -> void:
	jogo.horda.limpar()
	jogo.horda.definir_vida(1000.0)
	jogo.jogador.position = Vector3.ZERO
	jogo.horda.cercar(Vector2(1.4, 0), 0.3, 3)
	jogo.jogador.sacar_fininho(false)
	verificar("nas costas, a lâmina não risca o ar", jogo.jogador.fio().is_empty())
	jogo.horda.tirar_golpes()
	jogo._congelado = 0.0
	f._passo = 2
	f._espera = 0.0
	jogo.controle.atacando = true
	f.avancar(1.0 / 60)
	_quadro()
	verificar("no começo do golpe largo ninguém apanha", jogo.horda.tirar_golpes().is_empty() and jogo._congelado == 0.0)
	verificar("a espada só aparece na mão já na pose", not jogo.jogador._corpo._na_espada.visible)
	jogo.controle.atacando = false
	for i in 20:
		jogo.jogador.avancar(1.0 / 60)
		f.avancar(1.0 / 60)
		_quadro()
	verificar("quando ela desce, acerta e segura o jogo", jogo.horda.tirar_golpes().size() > 0 and jogo._congelado > 0.0 and jogo.jogador._corpo._na_espada.visible)
	jogo._congelado = 0.0


## Parado, ele sopra a brasa; andar interrompe. E a espada cresce com o nível.
func _testar_sopro(f: Fininho) -> void:
	jogo.horda.limpar()
	jogo.controle.atacando = false
	jogo.controle.atirando = false
	jogo.jogador.direcao = Vector2.ZERO
	var corpo: Boneco = jogo.jogador._corpo
	var passa := func(quadros: int) -> void:
		for i in quadros:
			jogo.jogador.avancar(1.0 / 60)
			f.avancar(1.0 / 60)
	passa.call(120)
	verificar("sem golpe, a espada volta para as costas", corpo._nas_costas.visible and not corpo._na_espada.visible)
	f._quieto = 0.0
	passa.call(int(Fininho.QUIETO * 60) + 20)
	verificar("parado, ele puxa a espada e sopra a brasa", f._soprando > 0.0 and corpo._na_espada.visible)
	jogo.jogador.direcao = Vector2.RIGHT
	passa.call(2)
	verificar("andar interrompe o sopro", f._soprando == 0.0 and corpo._nas_costas.visible)
	jogo.jogador.direcao = Vector2.ZERO
	var antes := corpo._nas_costas.scale.y
	f.nivel = 4
	passa.call(1)
	verificar("a espada cresce até uma vez e meia", is_equal_approx(corpo._nas_costas.scale.y / antes, 1.5))
	f.nivel = 0
	passa.call(1)
	jogo.controle.atacando = true


## Os cortes usam o corpo inteiro e devolvem a guarda; o golpe forte segue à parte.
func _testar_corpo_do_golpe(f: Fininho) -> void:
	jogo.horda.limpar()
	jogo.controle.atacando = false
	jogo.jogador.direcao = Vector2.ZERO
	var corpo: Boneco = jogo.jogador._corpo
	var cabeca := func() -> float: return corpo._esqueleto.get_bone_global_pose(corpo._ossos["Head"]).origin.y
	var passa := func(quadros: int) -> void:
		for i in quadros:
			jogo.jogador.avancar(1.0 / 60)
			f.avancar(1.0 / 60)
	passa.call(120)
	var em_pe: float = cabeca.call()
	var tipos := GolpesDeEspada.Tipo
	verificar("cortes e avanço têm o corpo inteiro; o golpe forte, não", not PosesDeEspada.pose(tipos.DIREITO, 0.5).is_empty()
		and not PosesDeEspada.pose(tipos.REVES, 1.0).is_empty() and not PosesDeEspada.pose(tipos.AVANCO, 0.0).is_empty() and PosesDeEspada.pose(tipos.PESADO, 0.5).is_empty())
	for tipo: int in [tipos.DIREITO, tipos.REVES, tipos.AVANCO]:
		f._gesto(tipo, 0.3)
		var baixo := em_pe
		for i in 18:
			passa.call(1)
			baixo = minf(baixo, cabeca.call())
		verificar("o corpo desce no golpe %d" % tipo, baixo < em_pe - 0.2)
		passa.call(120)
		verificar("e volta a ficar em pé depois do golpe %d" % tipo, absf(cabeca.call() - em_pe) < 0.15)
	jogo.controle.atacando = true


## Com o Seda, o tranco não prende o rumo, e o dedo no botão atravessa uma carta.
func _testar_dedos_do_seda() -> void:
	var c := Controle.new()
	root.add_child(c)
	c.com_ataque = true
	c.gestos = true
	c.area_ataque = Rect2(400, 800, 100, 100)
	var toque := func(dedo: int, onde: Vector2, desce: bool) -> void:
		var e := InputEventScreenTouch.new()
		e.index = dedo
		e.position = onde
		e.pressed = desce
		c._input(e)
		c._unhandled_input(e)
	var arrasta := func(dedo: int, onde: Vector2) -> void:
		var e := InputEventScreenDrag.new()
		e.index = dedo
		e.position = onde
		c._input(e)
		c._unhandled_input(e)
	toque.call(0, Vector2(200, 500), true)
	arrasta.call(0, Vector2(260, 500))
	c.atualizar()
	var ia := c.direcao.x
	# O tranco conta desde onde o dedo encostou.
	arrasta.call(0, Vector2(200 - c._tranco() * 1.3, 500))
	var pediu := c.gesto.x
	c.atualizar()
	verificar("dedo rápido para trás pede o avanço e vira na hora %s" % [[ia, pediu, c.direcao.x]], ia > 0.9 and pediu < 0.0 and c.direcao.x < -0.9)
	toque.call(1, Vector2(450, 850), true)
	c.soltar()
	arrasta.call(1, Vector2(480, 850))
	c.atualizar()
	verificar("depois da carta, o dedo no botão segue cortando e não anda", c.atacando and c.direcao == Vector2.ZERO)
	toque.call(1, Vector2(480, 850), false)
	c.atualizar()
	verificar("tirou o dedo, parou de cortar", not c.atacando)
	c.queue_free()


func _testar_novas_armas() -> void:
	var luz := _preparar_arma(QuantumBoard, 40.0) as QuantumBoard
	luz.nivel = 3
	jogo.horda.cercar(Vector2(3, 1), 1.5, 12)
	var antes: int = jogo.horda.tirar_golpes().size()
	_passar(luz, 75)
	verificar("a Quantum Board acende em cima da horda", luz._luz.visible and jogo.horda.tirar_golpes().size() > antes)
	await foto("quantum")
	jogo.ganhar_arma(Regador)
	jogo.vida = 50.0
	luz._resta = 1.0
	luz._lugar = Vector2.ZERO
	luz._iluminar(QuantumBoard.NIVEIS[4], 0.5)
	verificar("com o regador a luz cura", jogo.vida > 50.5)
	jogo.progresso.niveis["quantum"] = 5
	verificar("a loja deixa a luz mais forte", is_equal_approx(luz.dano_da_loja(), 1.6))
	jogo.reiniciar()
	verificar("comprada na loja, a placa já vem na partida", jogo.tem(QuantumBoard))
	var p := Progresso.new()
	p.plantar(0, Progresso.Flor.CASA)
	p.niveis["quantum"] = 2
	p.fechar_partida(0, 30.0)
	verificar("a placa adianta a estufa", is_equal_approx(p.vasos[0].falta, 60.0 - 39.0))
	jogo.progresso.niveis.clear()

	var bandeja := _preparar_arma(Bandeja, 200.0) as Bandeja
	jogo.horda.cercar(Vector2.ZERO, 1.2, 10)
	_passar(bandeja, 4)
	verificar("a bandeja barra a mordida", bandeja.defesas == 1 and jogo._protegido > 0.5)
	jogo.vida = 80.0
	jogo.morder(3)
	verificar("protegido, não perde vida", jogo.vida == 80.0)
	_passar(bandeja, 5)
	await foto("bandeja")

	var polen := _preparar_arma(Polen, 200.0) as Polen
	polen.nivel = 2
	jogo.horda.cercar(Vector2(0, 2), 3.0, 20)
	_passar(polen, 110)
	verificar("o pólen deixa a horda tonta (%d)" % jogo.horda.tontos(), jogo.horda.tontos() > 2)
	await foto("polen")
	jogo.ganhar_arma(QuantumBoard)
	_passar(polen, 200)
	verificar("com a Quantum Board o pólen acende", polen.aceso())
	await foto("polen_aceso")
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_preguica_e_paranoia() -> void:
	var e := jogo.especiais
	var bud := jogo.jogador
	var passar := func(quadros: int) -> void:
		for i in quadros:
			e.avancar(1.0 / 60)
			jogo.horda.avancar(1.0 / 60, bud.plano(), Vector2.ZERO, 0.0)
			e.mostrar(1.0 / 60)
	jogo.reiniciar()
	jogo.itens_chao.clear()
	e._proximo = 999.0
	jogo.horda.soltar_especial(Vector2(2.6, 1.6), Especiais.PREGUICA, 200.0)
	passar.call(20)
	verificar("perto da Preguiça a perna pesa", is_equal_approx(bud.folego, Especiais.LERDEZA_DA_PREGUICA) and e._aneis_moles[0].visible)
	await foto("preguica")
	bud.position = Vector3(-9, 0, 0)
	passar.call(5)
	verificar("longe dela o passo volta", bud.folego == 1.0)

	jogo.reiniciar()
	e._proximo = 999.0
	jogo.itens_chao.clear()
	jogo.horda.soltar_especial(Vector2(3.0, 5.5), Especiais.PARANOIA, 200.0)
	passar.call(60 * 2 + 5)
	verificar("a Paranoia avisa antes de disparar", e._aneis_da_mira[0].visible and e.olhares.is_empty())
	passar.call(50)
	verificar("e dispara um olhar", e.olhares.size() == 1)
	var ela := jogo.horda.especiais()[0]
	verificar("sem sair da tela", jogo.camera.is_position_in_frustum(Vector3(ela.x, 0.8, ela.y)))
	await foto("paranoia")
	jogo._protegido = 0.0
	var vida := jogo.vida
	passar.call(75)
	verificar("o olhar fere e treme a tela", is_equal_approx(vida - jogo.vida, Especiais.DANO_DO_OLHAR) and e.tremor > 0.0 and e.tremida() != Vector3.ZERO)
	jogo._protegido = 0.0
	vida = jogo.vida
	for i in 60 * 6:
		# Andando de lado, nenhum acerta.
		bud.position.x -= Jogador.VELOCIDADE / 60.0
		if absf(bud.position.x) > 12.0:
			bud.position.x = 12.0
			e.olhares.clear()
		passar.call(1)
	verificar("andando de lado dá para desviar", jogo.vida == vida and e.tremor == 0.0)
	e.olhares.append({ "onde": bud.plano(), "rumo": Vector2.RIGHT, "resta": 1.0 })
	bud.esquivando = 0.2
	passar.call(1)
	verificar("na esquiva o olhar passa direto", jogo.vida == vida)
	bud.esquivando = 0.0
	jogo.reiniciar()
	verificar("recomeçar apaga os olhares", e.olhares.is_empty() and e.tremor == 0.0 and not e._nos_dos_olhares[0].visible)
	jogo.horda.limpar()
	var lugar := -7.5
	for papel: int in Especiais.ORDEM:
		jogo.horda.soltar_especial(Vector2(lugar, 1.5), papel, 500.0)
		lugar += 3.0
	for i in 40:
		jogo.horda.avancar(1.0 / 60, Vector2(0, 40), Vector2.ZERO, 0.0)
	e.mostrar(0.01)
	e.apontar()
	jogo.tela.marcas.atualizar(0.01, jogo.camera, Vector3.ZERO, 1.0, null, 0.0)
	var marcas := jogo.tela.marcas
	verificar("todo especial tem nome e carinha na tela", marcas._especiais.size() == Especiais.ORDEM.size() and marcas._especiais.all(func(q: Dictionary) -> bool: return q.nome != "" and q.icone != null))
	var toda := Rect2(30, 190, 480, 730)
	verificar("à vista leva o nome; fora da tela, a seta na borda", marcas._na_borda(Vector3(0, 0, 3), toda).is_empty() and marcas._na_borda(Vector3(-20, 0, 0), toda)[1].x < -0.9 and marcas._na_borda(Vector3(0, 0, 30), toda)[1].y > 0.9)
	await foto("todos_especiais")
	jogo.reiniciar()
	verificar("recomeçar tira os nomes", marcas._especiais.is_empty())
	verificar("no começo a horda não aperta", jogo.aperto() == 0.0 and is_equal_approx(jogo.vida_da_horda(), Principal.vida_do_inimigo(1)))
	jogo._tempo = Principal.APERTO_COMECA + 60.0
	var antes := jogo.vida_da_horda()
	jogo._tempo += 240.0
	verificar("com o tempo ela aguenta cada vez mais", antes > Principal.vida_do_inimigo(1) and jogo.vida_da_horda() > antes * 2.0)
	jogo._protegido = 0.0
	vida = jogo.vida
	jogo.morder(1)
	verificar("e morde mais forte", is_equal_approx(vida - jogo.vida, (Principal.MORDIDA + Principal.MORDIDA_POR_BOCA) * (1.0 + Principal.APERTO_MORDIDA * 5.0)))
	jogo._apertar()
	verificar("um aviso marca a virada", jogo._apertou)


func _testar_novos_inimigos() -> void:
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.horda.limpar()
	jogo.horda.soltar_ouro(Vector2.ZERO, 100)
	_quadro()
	var tinha: int = jogo.horda.ouro()
	jogo.especiais.chamar(Especiais.BOLETO)
	jogo.horda.cercar(Vector2.ZERO, 7.0, 12)
	var foi := false
	var menor := tinha
	for i in 60 * 17:
		jogo.horda.avancar(1.0 / 60, Vector2.ZERO, Vector2.ZERO, 0.0)
		jogo.especiais.mostrar(1.0 / 60)
		menor = mini(menor, jogo.horda.ouro())
		if i == 60 * 5:
			jogo.tela.marcas.atualizar(0.1, jogo.camera, Vector3.ZERO, 1.0, null, 0.0)
			await foto("boleto")
		foi = foi or jogo.especiais._prazos[0].text == "VENCIDO!"
	verificar("boleto vencido leva parte do ouro (%d de %d)" % [tinha - menor, tinha], foi and menor == tinha - 20)
	for e in jogo.horda.especiais():
		jogo.horda.explodir(Vector2(e.x, e.y), 1.0, 9999.0, false)
	_quadro()
	jogo.especiais.mostrar(0.01)
	jogo.horda.atrair_gemas()
	for i in 120:
		jogo.horda.avancar(1.0 / 60, Vector2.ZERO, Vector2.ZERO, 0.0)
	verificar("rasgar o boleto devolve com prêmio", jogo.horda.ouro() >= tinha + Especiais.PREMIO_BOLETO and jogo.especiais._cobrado == 0)

	jogo.reiniciar()
	jogo.itens_chao.clear()
	jogo.ganhar_arma(Vaso)
	jogo.horda.soltar_especial(Vector2(2.5, 1.5), Especiais.BOCA_SECA, 50.0)
	for i in 90:
		jogo.horda.avancar(1.0 / 60, Vector2.ZERO, Vector2.ZERO, 0.0)
		jogo.especiais.avancar(1.0 / 60)
		jogo.especiais.mostrar(1.0 / 60)
	verificar("perto da Boca Seca dá sede e as plantas murcham", jogo.especiais.sede > 0.0 and jogo.jogador.folego < 1.0 and jogo.especiais.rega(jogo.arma(Vaso)) < 1.0)
	verificar("aparece água para beber", jogo.itens_chao.any(func(i: ItemChao) -> bool: return i.tipo == ItemChao.Tipo.AGUA))
	jogo._proximo_texto = 0.0
	jogo._atualizar_textos()
	await foto("boca_seca")
	jogo.usar_item(ItemChao.Tipo.AGUA)
	verificar("beber mata a sede", jogo.especiais.sede == 0.0 and jogo.jogador.folego == 1.0)
	await _testar_preguica_e_paranoia()
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_cruzamento() -> void:
	const ARQUIVO := "user://teste_progresso.cfg"
	DirAccess.remove_absolute(ARQUIVO)
	var p := Progresso.new(ARQUIVO)
	var loja := jogo.tela.loja
	jogo.reiniciar()
	jogo.set_process(false)
	p.ouro = 500
	loja.abrir(p)
	loja._trocar(true)
	verificar("antes da primeira partida a estufa está fechada", not loja.na_estufa and loja._abas[1].disabled)
	p.fechar_partida(0, 10.0)
	verificar("o primeiro andar se compra", p.abrir_andar())
	loja._trocar(true)
	verificar("com o primeiro andar a estufa abre e avisa", loja.na_estufa and loja._novidade().begins_with("A estufa abriu"))
	for q in 40:
		await process_frame
	await foto("estufa_nova")
	verificar("híbrida não cruzada não se planta", not p.plantar(0, Progresso.Flor.MEIO_A_MEIO) and not p.cruzar(Progresso.Flor.MEIO_A_MEIO))
	p.plantar(0, Progresso.Flor.INDICA)
	verificar("com a primeira planta vem a dica do cuidado", loja._novidade().begins_with("Toque em Cuidar"))
	p.cuidar(0, 2)
	p.vasos[0].falta = 0.0
	p.colher(0)
	verificar("duas estrelas ainda não ensinam a cruzar", not p.sabe_cruzar())
	p.plantar(0, Progresso.Flor.SATIVA)
	p.cuidar(0, 3)
	p.vasos[0].falta = 0.0
	p.colher(0)
	p.guardar_flores(Progresso.Flor.INDICA, 1, 1)
	p.predio.andares = 3
	loja._ir(2, "bancada")
	verificar("a colheita de três estrelas ensina a cruzar", p.sabe_cruzar() and p.pode_cruzar(Progresso.Flor.MEIO_A_MEIO) and not p.pode_cruzar(Progresso.Flor.PUXA_PAPO))
	for q in 5:
		await process_frame
	await foto("cruzar_antes")
	var botoes := loja._lista.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Cruzar")
	botoes[0].pressed.emit()
	verificar("cruzar gasta uma flor de cada, a mais simples primeiro", p.liberada(Progresso.Flor.MEIO_A_MEIO) and p.quantas(1, 1) == 0 and p.quantas(1, 2) == 3 and p.estoque[2] == 2)
	verificar("não se cruza a mesma duas vezes", not p.cruzar(Progresso.Flor.MEIO_A_MEIO))
	for q in 40:
		await process_frame
	await foto("cruzar_depois")
	p.guardar_flores(Progresso.Flor.CASA, 1, 2)
	p.cruzar(Progresso.Flor.COLO_DE_VO)
	p.cruzar(Progresso.Flor.PUXA_PAPO)
	p.ouro = 999
	verificar("a semente liberada se planta", p.plantar(0, Progresso.Flor.MEIO_A_MEIO) and p.ouro == 929)
	p.vasos[0].falta = 0.0
	p.plantar(1, Progresso.Flor.COLO_DE_VO)
	p.vasos[1].falta = 10.0
	for m in 3:
		p.comprar(Progresso.MELHORIAS[5])
	p.niveis["vaso"] = 3
	p._completar_vasos()
	p.vasos[p.vasos_da(Predio.Sala.QUENTE)[2]] = { "flor": Progresso.Flor.PUXA_PAPO, "falta": 5.0, "regado": false, "estrelas": 1, "sala": 0 }
	for flor in [3, 4, 5]:
		p.guardar_flores(flor, 3, 2)
	p.gravar()
	var lido := Progresso.new(ARQUIVO)
	verificar("sementes e marcos voltam do arquivo", lido.hibridas == p.hibridas and lido.marcos == p.marcos and lido.estoque == p.estoque and lido.vasos == p.vasos)
	loja._ir(1, "quente")
	for q in 5:
		await process_frame
	verificar("a lista com tudo aberto não passa da largura", loja._lista.size.x <= loja.size.x and loja._lista.get_children().all(func(c: Control) -> bool: return c.get_global_rect().end.x <= loja.size.x))
	await foto("estufa_tudo")
	loja.hide()
	jogo.progresso = p
	for caso: Array in [[3, true, true], [4, true, false], [5, false, true]]:
		jogo.resistente = 0.0
		jogo.ligeiro = 0.0
		jogo.vida = 40.0
		jogo.entregas.flor = caso[0]
		jogo.entregas.estrelas = 3
		jogo.entregas._entregar()
		verificar("%s dá os poderes certos" % Progresso.FLORES[caso[0]].nome, (jogo.resistente > 0.0) == caso[1] and (jogo.ligeiro > 0.0) == caso[2] and (jogo.vida > 40.0) == (caso[0] == 4) and p.quantas(caso[0], 3) == 1)
	await foto("entrega_hibrida")
	var velho := ConfigFile.new()
	velho.set_value("loja", "ouro", 10)
	velho.set_value("estufa", "estoque", [2, 1, 0])
	velho.save(ARQUIVO)
	lido = Progresso.new(ARQUIVO)
	verificar("progresso antigo mantém a estufa aberta e as flores", lido.estufa_aberta() and lido.estoque == [2, 1, 0, 0, 0, 0, 0, 0, 0] and not lido.sabe_cruzar())
	DirAccess.remove_absolute(ARQUIVO)
	jogo.progresso = Progresso.new()
	jogo.set_process(true)
	jogo.reiniciar()


func _testar_ruas(passeio: Passeio) -> void:
	# A ronda e os eventos vêm na sorte: cada um tem o seu teste, sem atrapalhar os outros.
	passeio.viatura.falta = 9999.0
	passeio.piquenique._espera = 9999.0
	var paredes := passeio.bairro.obstaculos + passeio._obstaculos
	verificar("no passeio entra o bairro e saem as praças da partida (%d obstáculos)" % paredes.size(), not jogo.mapa.partida.visible and paredes.size() < 255)
	# Alaga o mapa a partir da porta: tudo o que importa tem de ser alcançado a pé.
	var visto := {}
	var fila: Array[Vector2i] = [Vector2i(20, -63)]
	visto[fila[0]] = true
	while not fila.is_empty():
		var aqui: Vector2i = fila.pop_back()
		for passo: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var ali := aqui + passo
			if visto.has(ali) or absi(ali.x) > 70 or ali.y < -70 or ali.y > Bairro.FIM * 2:
				continue
			if paredes.all(func(b: Rect2) -> bool: return not b.grow(Jogador.RAIO).has_point(Vector2(ali) * 0.5)):
				visto[ali] = true
				fila.append(ali)
	var chega := func(p: Vector3) -> bool: return visto.keys().any(func(v: Vector2i) -> bool: return Vector2(v).distance_to(Vector2(p.x, p.z) * 2.0) < 4.8)
	verificar("dá para chegar a pé nos vizinhos, na porta e na rua nova", (Passeio.LUGARES + (Moradores.PONTOS.values() + [Moradores.NOITE.values()]).reduce(func(t: Array, l: Array) -> Array: return t + l.filter(func(p: Vector3) -> bool: return p != Moradores.FORA), []) + Amigos.GENTE.filter(func(g: Dictionary) -> bool: return g.has("lugar")).map(func(g: Dictionary) -> Vector3: return g.lugar) + passeio._achados.map(func(a: Dictionary) -> Vector3: return a.no.position) + [Passeio.PORTA, Vector3(-30, 0, 50), Vector3(30, 0, 50)]).all(chega))
	var cachorro: Cachorro = passeio.figurantes[0]
	var longe := Vector3(-30, 0, 50)
	var limpos := true
	for f: Figurante in passeio.figurantes.slice(1, 3):
		for i in int(f.volta.get_baked_length() * 4):
			var ponto := f.volta.sample_baked(i * 0.25)
			limpos = limpos and paredes.all(func(b: Rect2) -> bool: return not b.grow(0.3).has_point(Vector2(ponto.x, ponto.z)))
		var antes := f.position
		for i in 60:
			f.avancar(1.0 / 60, longe)
		verificar("%s anda sozinho" % f.get_script().get_global_name(), f.position.distance_to(antes) > 0.6)
		var barra := f.centro() + f._frente() * 1.6
		for i in 60:
			f.avancar(1.0 / 60, barra)
		verificar("%s para antes de atropelar" % f.get_script().get_global_name(), f._ritmo == 0.0 and f.centro().distance_to(barra) > 0.4)
	verificar("a volta dos figurantes não atravessa nada", limpos)
	cachorro._cansado = 0.0
	jogo.jogador.position = cachorro.position + Vector3(0.0, 0, 2.5)
	await _quadros_do_jogo()
	verificar("o cachorro percebe o Bud", cachorro.seguindo > 0.0)
	jogo.jogador.position = Vector3(10, 0, -25.4)
	await esperar(1.5)
	verificar("e vai atrás dele sem subir em cima", cachorro.position.distance_to(jogo.jogador.position) < 2.2 and cachorro.position.distance_to(jogo.jogador.position) > 0.6)
	await foto("cidade_cachorro")
	for i in [1, 2]:
		var f := passeio.figurantes[i]
		if f is Sorveteiro:
			f._relogio = Sorveteiro.ENTRE_PARADAS + 0.5
		jogo.jogador.position = f.position + Vector3(1.9, 0, 1.4)
		await _quadros_do_jogo()
		await foto("cidade_figurante_%d" % i)
	jogo.jogador.position = Vector3(10, 0, 44.2)
	tecla(KEY_S, true)
	await esperar(0.3)
	tecla(KEY_S, false)
	verificar("a rua nova ao sul dá para andar", jogo.jogador.position.z > 45.0)
	await foto("cidade_sul")
	jogo.jogador.position = Vector3(-30, 0, -6.6)
	await _quadros_do_jogo()
	await foto("cidade_reciclagem")


func _testar_bairro(passeio: Passeio) -> void:
	await _testar_ruas(passeio)
	var cachorro: Cachorro = passeio.figurantes[0]
	await _testar_cavar(passeio, cachorro)
	await _testar_latido(passeio, cachorro)
	await _testar_bola(passeio, cachorro)
	_testar_vento(passeio)
	await _testar_guardar(passeio)
	await _testar_noite(passeio)
	await _testar_banquinho(passeio)
	await _testar_parquinho(passeio)
	_testar_brinquedos(passeio)
	await _testar_pista(passeio)
	await _testar_bowl(passeio)
	await _testar_chao(passeio)
	await _testar_basquete(passeio)
	await _testar_turma(passeio)
	await _testar_piquenique(passeio)
	await _testar_ronda(passeio)
	await _testar_olho(passeio)
	await _testar_aquario(passeio)
	await _testar_pulo(passeio)
	await _testar_mapinha(passeio)
	await _testar_highphone(passeio)
	await _testar_skate(passeio)
	await _testar_pesca(passeio)
	await _testar_skate_shop(passeio)
	_testar_tempo_da_cidade(passeio)


func _testar_cavar(passeio: Passeio, cachorro: Cachorro) -> void:
	var p := jogo.progresso
	jogo.set_process(false)
	p.predio.andares = 2
	p.cidade.cavou = false
	p.cidade.raras = 0
	cachorro.vir(true)
	verificar("o cachorro não cava logo que o Bud chega", cachorro._cava_em >= 15.0)
	cachorro._cava_em = 0.0
	cachorro.position = Vector3(10, 0, -20)
	jogo.jogador.position = Vector3(10, 0, -18.4)
	for i in 30:
		passeio.avancar(1.0 / 60)
	verificar("no asfalto ele não cava", cachorro._cavando <= 0.0 and p.cidade.raras == 0)
	cachorro.position = Vector3(12, 0, -27)
	jogo.jogador.position = Vector3(12, 0, -25.4)
	for i in 70:
		passeio.avancar(1.0 / 60)
	verificar("na grama ele cava", cachorro._cavando > 0.0 and p.cidade.raras == 0)
	jogo.camera.position = jogo.jogador.position + Principal.CAMERA_BASE
	await foto("cidade_cavando")
	for i in 150:
		passeio.avancar(1.0 / 60)
	verificar("cavando ele acha uma semente rara e o jogo avisa", p.cidade.raras == 1 and passeio._aviso.visible and jogo.sons.tocados.get("achou", 0) > 0)
	for q in 40:
		await process_frame
	await foto("cidade_semente")
	verificar("só há uma por partida", not p.achar_semente() and p.cidade.raras == 1 and cachorro._cava_em == INF)
	p.fechar_partida(0, 1.0)
	verificar("depois de outra partida há outra", p.achar_semente() and p.cidade.raras == 2)
	var q := Progresso.new("")
	q.predio.andares = 2
	q.cidade.raras = 2
	verificar("a rara planta de graça uma híbrida de duas estrelas", q.plantar_rara(0) and Progresso.RECEITAS.has(q.vasos[0].flor) and q.vasos[0].estrelas == 2 and q.cidade.raras == 1 and q.ouro == 0)
	verificar("mas não libera a semente para sempre", q.hibridas.is_empty())
	q.hibridas.assign([3, 4])
	verificar("e prefere a que ainda não foi cruzada", q.plantar_rara(1) and q.vasos[1].flor == 5 and not q.plantar_rara(1))
	var loja := jogo.tela.loja
	q.cidade.raras = 1
	q.vasos[0] = Progresso._vazio()
	q.marcos.partida = true
	q.guardar_flores(Progresso.Flor.PUXA_PAPO, 2, 3)
	loja.abrir(q)
	loja._trocar(true)
	for k in 30:
		await process_frame
	await foto("estufa_rara")
	var raras := loja._lista.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("Rara"))
	verificar("a estufa oferece a semente rara", raras.size() == 1)
	raras[0].pressed.emit()
	verificar("e o botão planta", q.vasos[0].flor >= 3 and q.cidade.raras == 0)
	loja.hide()
	jogo.set_process(true)


func _testar_latido(passeio: Passeio, cachorro: Cachorro) -> void:
	jogo.set_process(false)
	cachorro.vir(false)
	jogo.jogador.position = Vector3(12, 0, -25.4)
	jogo.sons.tocados.clear()
	for i in 120:
		passeio.avancar(1.0 / 60)
	verificar("sem polícia o cachorro não late", not jogo.sons.tocados.has("latido"))
	var guarda := Node3D.new()
	guarda.add_to_group(Cachorro.POLICIA)
	passeio.add_child(guarda)
	guarda.position = cachorro.position + Vector3(Cachorro.FARO + 3.0, 0, 0)
	for i in 10:
		passeio.avancar(1.0 / 60)
	verificar("com a polícia longe também não", not jogo.sons.tocados.has("latido"))
	guarda.position = cachorro.position + Vector3(6, 0, 0)
	for i in 10:
		passeio.avancar(1.0 / 60)
	verificar("com a polícia perto ele late", jogo.sons.tocados.has("latido") and cachorro._au.visible)
	jogo.camera.position = jogo.jogador.position + Principal.CAMERA_BASE
	await foto("cidade_latido")
	guarda.free()
	jogo.set_process(true)


## Vento: nenhum som batendo igual, e o dash toca uma vez só.
func _testar_vento(passeio: Passeio) -> void:
	jogo.set_process(false)
	var c := jogo.clima
	var v := c.ventania
	c.tipo = Clima.Tipo.VENTANIA
	c.resta = 999.0
	jogo.sons.tocados.clear()
	var volumes := []
	var rajadas := []
	var desde := 0.0
	v.set_process(false)
	for i in 60 * 60:
		c.passear(1.0 / 60)
		var parte := v._parte
		v._process(1.0 / 60)
		desde += 1.0 / 60
		if v._parte == 0 and parte != 0:
			rajadas.append(desde)
			desde = 0.0
		volumes.append(v.volume_db)
	verificar("a ventania é um som só, que não bate de novo", not jogo.sons.tocados.has("vento") and v.playing)
	verificar("o vento sobe e desce de verdade", volumes.max() - volumes.slice(120).min() > 12.0)
	verificar("nenhuma rajada vem no mesmo compasso", rajadas.size() >= 7 and rajadas.max() - rajadas.min() > 1.0)
	c.tipo = Clima.Tipo.NADA
	for i in 120:
		c.passear(1.0 / 60)
		v._process(1.0 / 60)
	verificar("parou de ventar, o vento some", not v.playing)
	jogo.sons.tocados.clear()
	jogo.jogador.position = Vector3(0, 0, 0)
	jogo.jogador.recarga = 0.0
	jogo.jogador.cabem = 1
	jogo.controle.esquivar = true
	for i in 240:
		jogo._andar(1.0 / 60)
	verificar("um dash toca um som só", jogo.sons.tocados.get("esquiva", 0) == 1 and not jogo.sons.tocados.has("vento"))
	v.set_process(true)
	jogo.set_process(true)


func _testar_guardar(passeio: Passeio) -> void:
	var j := jogo.jogador
	var b := j._corpo
	await _quadros_do_jogo()
	var botao := passeio._botao_guardar.get_global_rect()
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(540, 960)]:
		root.size = tamanho
		await _quadros_do_jogo()
		botao = passeio._botao_guardar.get_global_rect()
		verificar("o botão do estilingue tem lugar só dele %s" % tamanho, passeio._botao_guardar.visible and not [passeio._botao_skate, passeio._esquiva, passeio._mini].any(func(c: Control) -> bool: return c.get_global_rect().intersects(botao)))
	mouse(botao.get_center(), true)
	mouse(botao.get_center(), false)
	await _quadros_do_jogo()
	verificar("o botão começa a guardar", b.guardado and b.guardando() and b._solto.visible and b._corpo.mesh == Boneco._malha_livre)
	await esperar(1.4)
	verificar("o estilingue fica nas costas", not b.guardando() and b._solto.position.z < -0.2 and jogo.progresso.cidade.sem_estilingue)
	tecla(KEY_R, true)
	tecla(KEY_R, false)
	await esperar(1.4)
	verificar("a tecla R traz de volta para a mão", not b.guardado and not b._solto.visible and b._corpo.mesh == Boneco._malha and not jogo.progresso.cidade.sem_estilingue)
	b.guardar(true, true)
	passeio.terminar()
	verificar("na partida ele está sempre na mão", not b.guardado and not b._solto.visible)
	jogo.passeio.comecar()
	await _quadros_do_jogo()


func _testar_noite(passeio: Passeio) -> void:
	jogo.set_process(false)
	var c := jogo.clima
	var hora := c.hora
	c.tipo = Clima.Tipo.SOL
	c.resta = 999.0
	# O temporal vem na sorte e fecha o céu mesmo de dia.
	c.temporal = false
	c.hora = Clima.DIA - 0.5
	# Em computador lento já pode ter anoitecido antes daqui, com o céu ainda clareando.
	c._escurecer(0.0)
	passeio.avancar(0.1)
	var de_dia := not c.noite and not passeio.bairro._luzes.visible
	for i in 60 * 5:
		passeio.avancar(1.0 / 60)
	verificar("anoitece com as luzes acesas e sem solzão", de_dia and c.noite and c.escuro == 1.0 and passeio.bairro._luzes.visible and c.tipo != Clima.Tipo.SOL)
	jogo.jogador.position = Passeio.LAGO + Vector3(0, 0, -3.8)
	jogo.set_process(true)
	await esperar(1.0)
	await foto("cidade_noite")
	jogo.set_process(false)
	c.hora = Clima.DIA + Clima.NOITE - 0.1
	c.tipo = Clima.Tipo.NADA
	c.resta = 999.0
	c.temporal = false
	for i in 60 * 5:
		passeio.avancar(1.0 / 60)
	verificar("e amanhece de novo", not c.noite and c.escuro == 0.0 and not passeio.bairro._luzes.visible)
	# Quem vai a pé olha para onde anda, e não para onde olhava parado.
	var quem: Vizinho = passeio.moradores.tiao
	passeio.caminhada.mandar(quem, Vector3(6.6, 0, 50.4), Vector3(-13.8, 0, -30.8), passeio._da_rotina[quem])
	var torto := 0
	for i in 300:
		var de := quem.position
		passeio.avancar(1.0 / 60)
		var foi := quem.position - de
		if foi.length() > 0.01 and absf(angle_difference(quem.rotation.y, atan2(foi.x, foi.z))) > 0.5:
			torto += 1
	verificar("morador a pé anda de frente (%d de 300 instantes torto)" % torto, torto < 45)
	passeio._seguir_rotina()
	c.hora = hora
	jogo.set_process(true)


func _esperar_fumada(b: Banquinho, ate: float) -> void:
	for i in 1200:
		if b.fase == Banquinho.Fase.FUMANDO and b._t >= ate:
			return
		await process_frame


## O meio do baseado cai nos dedos, longe do pulso, onde o osso nasce.
func _na_ponta_dos_dedos(corpo: Boneco) -> bool:
	var mao: Transform3D = corpo._esqueleto.global_transform * corpo._esqueleto.get_bone_global_pose(corpo._ossos["Fist.R"])
	var onde := mao.affine_inverse() * (corpo._baseado.global_transform * Vector3(0, 0, Boneco.FILTRO))
	return onde.distance_to(Boneco.ENTRE_OS_DEDOS) < 0.02


func _testar_parquinho(passeio: Passeio) -> void:
	var j := jogo.jogador
	var q := passeio.parquinho
	var p := jogo.progresso
	var meio := Parquinho.QUADRA
	var cao := passeio.figurantes[0] as Cachorro
	p.cidade.recorde_balanco = 0
	p.cidade.recorde_amarelinha = 0
	p.cidade.recorde_gangorra = 0
	p.cidade.ordem = 0
	jogo.clima.hora = 5.0
	var lugares: Array[Vector3] = [Vector3(-1.1, 0, -1.0), Vector3(1.8, 0, -1.6), Vector3(0.2, 0, 2.7), Vector3(-2.5, 0, 4.0)]
	for i in 4:
		j.position = meio + lugares[i]
		await _quadros_do_jogo()
		verificar("perto do brinquedo aparece %s" % Parquinho.CONVITES[i], passeio._acao.visible and passeio._acao.text.begins_with(Parquinho.CONVITES[i]))
	# Escorregador: vai e volta sozinho.
	j.position = meio + lugares[0]
	await _quadros_do_jogo()
	tecla(KEY_E, true)
	tecla(KEY_E, false)
	await _ate(func() -> bool: return j._corpo.brinca.sobe > 0.0)
	verificar("ele sobe pela escada do escorregador", q.fase == Parquinho.Fase.SUBINDO and Vector2(j.position.x, j.position.z).distance_to(Vector2(meio.x, meio.z) + Vector2(Parquinho.ESCADA.x, Parquinho.ESCADA.z)) < 0.2)
	await foto("parque_escada")
	await _ate(func() -> bool: return q.fase == Parquinho.Fase.BRINCANDO)
	await esperar(0.4)
	verificar("ele desce o escorregador sentado", q.fase == Parquinho.Fase.BRINCANDO and j._corpo.sentado and j.position.y > 0.0 and not j._corpo._baseado.visible and passeio.ocupado())
	await foto("parque_escorregador")
	await _ate(func() -> bool: return not q.ativo())
	verificar("e levanta no chão, sem ficar preso", not q.ativo() and j.position.y == 0.0 and j.rotation.x == 0.0 and jogo.horda.afastar(j.plano(), Jogador.RAIO).distance_to(j.plano()) < 0.05)
	# Balanço.
	j.position = meio + lugares[1]
	await _quadros_do_jogo()
	passeio._acao.pressed.emit()
	await _ate(func() -> bool: return q.fase == Parquinho.Fase.BRINCANDO)
	await _quadros_do_jogo()
	verificar("no balanço há impulso e salto", passeio._acao.text.begins_with("Dar impulso") and passeio._assento.visible and passeio._assento.text.begins_with("Saltar"))
	var rende := func(angulo: float, rapidez: float) -> float:
		_por_no_balanco(q, angulo, rapidez)
		q.agir()
		return q._empurra
	verificar("o impulso na hora certa rende mais", rende.call(-0.02, 1.5) > rende.call(-0.5, 0.1) and q._empurra > 0.0)
	q.agir()
	verificar("dois toques na mesma passagem valem um", q._empurra <= Parquinho.IMPULSO[0] + 0.001)
	_por_no_balanco(q, 0.0, 1.0)
	var maior_tranco := 0.0
	var passagens := 0
	for i in 60 * 22:
		var antes := q._vel[q._lugar]
		if not q._usou and q._desde < 0.02:
			q.agir()
			passagens += 1
		q._mover_os_balancos(1.0 / 60)
		maior_tranco = maxf(maior_tranco, absf(q._vel[q._lugar] - antes))
	verificar("%d impulsos no tempo levam ao alto, sem tranco (%.2f)" % [passagens, maior_tranco], q.vaivem(q._lugar) > 1.1 and maior_tranco < 0.25)
	# Já no máximo e com impulso sobrando, ele tem de continuar indo e voltando.
	var voltas := 0
	for i in 60 * 20:
		var antes := q._ang[q._lugar]
		if not q._usou:
			q._empurra = Parquinho.IMPULSO[2]
			q._usou = true
		q._mover_os_balancos(1.0 / 60)
		voltas += int(antes * q._ang[q._lugar] < 0.0)
	verificar("no alto ele não trava (%d passagens)" % voltas, voltas >= 12)
	_por_no_balanco(q, 0.75, 1.0)
	await _quadros_do_jogo()
	await foto("parque_balanco")
	root.size = Vector2i(1280, 720)
	await _quadros_do_jogo()
	verificar("deitado os botões cabem", root.get_visible_rect().encloses(passeio._acao.get_global_rect()) and root.get_visible_rect().encloses(passeio._assento.get_global_rect()))
	await foto("parque_balanco_deitado")
	root.size = Vector2i(540, 960)
	await _quadros_do_jogo()
	_por_no_balanco(q, 0.5, 1.4)
	passeio._assento.pressed.emit()
	var longe: int = p.cidade.recorde_balanco
	verificar("saltar vai longe e marca recorde", longe > 15 and longe < Parquinho.ALEM_DA_GANGORRA * 10.0 and not q._passou)
	await foto("parque_salto")
	await _ate(func() -> bool: return not q.ativo())
	verificar("e ele cai de pé", not q.ativo() and j.position.y == 0.0 and not j._corpo.sentado and p.cidade.ordem == 0)
	j.position = meio + lugares[1]
	q.brincar(Parquinho.Qual.BALANCO)
	await _ate(func() -> bool: return q.fase == Parquinho.Fase.BRINCANDO)
	q.outro()
	verificar("salto fraco não apaga o recorde", p.cidade.recorde_balanco == longe)
	await _ate(func() -> bool: return not q.ativo())
	# O segredo: por cima da gangorra.
	await _saltar_alem(q, meio + lugares[1])
	verificar("do alto ele passa da gangorra", q._passou and p.cidade.recorde_balanco >= Parquinho.ALEM_DA_GANGORRA * 10.0)
	await _ate(func() -> bool: return q.mestre.visible)
	verificar("e encontra o Mestre", q.em_cena() and q.mestre.visible and p.cidade.ordem == 0)
	await _ate(func() -> bool: return q.mestre.botao() != "")
	q.mestre.continuar()
	await _quadros_do_jogo()
	var tela := root.get_visible_rect()
	verificar("a fala do Mestre cabe na tela", passeio._acao.visible and passeio._acao.text.begins_with("Continuar") and q.mestre._painel.visible and tela.encloses(q.mestre._painel.get_global_rect()) and tela.encloses(passeio._acao.get_global_rect()))
	await foto("parque_mestre")
	root.size = Vector2i(1280, 720)
	await _quadros_do_jogo()
	verificar("deitado também", root.get_visible_rect().encloses(q.mestre._painel.get_global_rect()) and root.get_visible_rect().encloses(passeio._acao.get_global_rect()))
	await foto("parque_mestre_deitado")
	root.size = Vector2i(540, 960)
	await _quadros_do_jogo()
	var toques := 0
	while q.mestre.botao() != "" and toques < 40:
		passeio._acao.pressed.emit()
		toques += 1
	verificar("todas as falas passam com o botão", toques < 40 and q.mestre._qual == Mestre.CONVITE.size())
	await _ate(func() -> bool: return not q.ativo())
	verificar("ele some e o Bud é escolhido", not q.ativo() and not q.mestre.visible and p.cidade.ordem == 1 and not passeio.ocupado())
	await _saltar_alem(q, meio + lugares[1])
	await _ate(func() -> bool: return q.mestre.botao() != "")
	verificar("na volta ele dá só um ensinamento", q.mestre._falas.size() == 1 and q.mestre._falas[0] in Mestre.ENSINAMENTOS)
	q.largar()
	await _ate(func() -> bool: return not q.ativo())
	verificar("e o botão de voltar encerra a conversa", not q.ativo() and not q.mestre.visible and p.cidade.ordem == 1)
	# Gangorra.
	cao.position = Cachorro.CASA
	j.position = meio + lugares[2]
	await _quadros_do_jogo()
	passeio._acao.pressed.emit()
	await _ate(func() -> bool: return q.fase == Parquinho.Fase.BRINCANDO)
	await _quadros_do_jogo()
	var ponta := meio + Parquinho.PIVO + Vector3(Parquinho.PONTA, 0, 0)
	verificar("o Caramelo vem para a outra ponta", cao.carona and cao.position.distance_to(ponta) < 1.0)
	await foto("parque_gangorra")
	verificar("a gangorra convida para a música", passeio._acao.text.begins_with("Tocar a música") and passeio._assento.text.begins_with("Descer"))
	passeio._acao.pressed.emit()
	await _quadros_do_jogo()
	verificar("tocando, os botões dão lugar à pista", q.ritmo.tocando and q.ritmo.visible and not passeio._acao.visible)
	var notas := q.ritmo._notas
	var alturas := [9.0, -9.0]
	# As duas primeiras, na tecla e no dedo; a terceira passa; o resto no ponto.
	q.ritmo.batida = notas[0].batida
	tecla(KEY_A if notas[0].pista == 0 else KEY_D, true)
	tecla(KEY_A if notas[0].pista == 0 else KEY_D, false)
	await process_frame
	verificar("a tecla toca a nota", notas[0].nota > 0.0)
	q.ritmo.batida = notas[1].batida
	var polegar := Vector2(root.get_visible_rect().size.x * (0.2 if notas[1].pista == 0 else 0.8), root.get_visible_rect().size.y * 0.85)
	dedo(polegar, true)
	dedo(polegar, false)
	await process_frame
	verificar("o dedo também, em cada lado da tela", notas[1].nota > 0.0)
	jogo.set_process(false)
	var fotografou := false
	for i in 60 * 60:
		if not q.ritmo.tocando:
			break
		for n in notas.slice(3):
			if n.nota < 0.0 and absf(n.batida - q.ritmo.batida) < 0.03:
				q.ritmo.tocar(n.pista)
		if q.ritmo.batida > 30.0:
			alturas = [minf(alturas[0], j.position.y), maxf(alturas[1], j.position.y)]
			if not fotografou:
				fotografou = true
				await foto("parque_gangorra_musica")
		q.avancar(1.0 / 60)
	jogo.set_process(true)
	verificar("nota esquecida conta como erro", notas[2].nota == 0.0)
	verificar("com a música os dois sobem e descem", alturas[1] - alturas[0] > 0.4)
	verificar("a música acaba e marca o recorde (%d%%)" % p.cidade.recorde_gangorra, not q.ritmo.visible and q.ativo() and p.cidade.recorde_gangorra >= Ritmo.PARA_TRES and p.cidade.recorde_gangorra < 100)
	await _quadros_do_jogo()
	verificar("e dá para tocar de novo", passeio._acao.visible and passeio._acao.text.begins_with("Tocar a música"))
	passeio._acao.pressed.emit()
	await _quadros_do_jogo()
	q.largar()
	verificar("parar no meio volta para a gangorra", not q.ritmo.tocando and q.fase == Parquinho.Fase.BRINCANDO)
	await _quadros_do_jogo()
	passeio._assento.pressed.emit()
	await _ate(func() -> bool: return not q.ativo())
	verificar("descer solta os dois no chão", not q.ativo() and not cao.carona and cao.position.y == 0.0 and j.position.y == 0.0)
	# Amarelinha.
	j.position = meio + lugares[3]
	await _quadros_do_jogo()
	verificar("na amarelinha o convite aparece", passeio._acao.text.begins_with("Pular amarelinha"))
	passeio._acao.pressed.emit()
	await esperar(Parquinho.PULA + 0.2)
	verificar("há um botão para cada pé", passeio._acao.text.begins_with("Um pé") and passeio._assento.text.begins_with("Dois pés"))
	verificar("o Caramelo assiste ao lado, sem o nome na frente", cao.carona and not cao._placa.visible and cao.position.distance_to(meio + Parquinho.ASSISTE) < 1.5)
	var pisou_na_pedra := false
	var marcou := true
	for i in 14:
		await _quadros_do_jogo()
		marcou = marcou and q._alvos[0].visible and int(q._alvos[0].visible) + int(q._alvos[1].visible) == q._pes_da_casa(q._proxima())
		var pedra := q._com_pedra
		if q._pes_da_casa(q._proxima()) == 1:
			q.agir()
		else:
			q.outro()
		pisou_na_pedra = pisou_na_pedra or q._casa == pedra
		await esperar(Parquinho.PULINHO + 0.08)
		if i == 2 or i == 3:
			await foto("parque_amarelinha_%d" % i)
	verificar("acertando os pés ele vai e volta sem pisar na pedra", q.ativo() and q._feitas == 14 and not pisou_na_pedra)
	verificar("a moldura mostra a casa certa, já depois da pedra", marcou)
	verificar("e o tempo para pensar aperta", q.folga() < Parquinho.FOLGA)
	if q._pes_da_casa(q._proxima()) == 1:
		q.outro()
	else:
		q.agir()
	verificar("pé errado acaba e guarda o recorde", q.fase == Parquinho.Fase.SAINDO and p.cidade.recorde_amarelinha == 14)
	await _ate(func() -> bool: return not q.ativo())
	verificar("depois dela o Caramelo volta a andar, com o nome", not cao.carona and cao._placa.visible and not q._alvos[0].visible)
	# A pedra na casa sozinha logo à frente, e o toque dado antes de pousar.
	j.position = meio + lugares[3]
	q.brincar(Parquinho.Qual.AMARELINHA)
	await _ate(func() -> bool: return q.fase == Parquinho.Fase.BRINCANDO)
	q._com_pedra = 2
	q.agir()
	await _ate(func() -> bool: return not q._no_ar)
	q.outro()
	await _ate(func() -> bool: return not q._no_ar)
	await _quadros_do_jogo()
	verificar("com a pedra na casa sozinha, brilham duas", q._proxima() == 3 and q._alvos[0].visible and q._alvos[1].visible)
	await foto("parque_amarelinha_pedra")
	root.size = Vector2i(1280, 720)
	q._t = -1.0
	await _quadros_do_jogo()
	await foto("parque_amarelinha_deitado")
	root.size = Vector2i(540, 960)
	await _quadros_do_jogo()
	q.outro()
	await _ate(func() -> bool: return q._t > Parquinho.PULINHO - Parquinho.ADIANTADO)
	q.agir()
	verificar("toque certo antes de pousar fica guardado", q._no_ar and q._guardado == 1)
	await _ate(func() -> bool: return q._casa == 4)
	verificar("e vale para a casa seguinte", q._casa == 4 and q.fase == Parquinho.Fase.BRINCANDO)
	q.largar()
	await _ate(func() -> bool: return not q.ativo())
	verificar("o estilingue volta como estava", j.guardou() == p.cidade.sem_estilingue and not q.ativo() and j._corpo.fuma)
	q.brincar(Parquinho.Qual.GANGORRA)
	await esperar(0.3)
	q.terminar()
	verificar("acabar o passeio no meio não deixa ninguém no ar", not q.ativo() and j.position.y == 0.0 and not cao.carona and not j._corpo.sentado)
	await _saltar_alem(q, meio + lugares[1])
	await _ate(func() -> bool: return q.mestre.botao() != "")
	q.terminar()
	await _quadros_do_jogo()
	verificar("nem o Mestre esperando", not q.ativo() and not q.mestre.visible and not q.mestre._painel.visible)


## O que quebra um brinquedo: quadro lento, toque demais, hora errada. Aqui o
## tempo é contado à mão, então não depende do FPS e passa depressa.
func _testar_brinquedos(passeio: Passeio) -> void:
	var j := jogo.jogador
	var q := passeio.parquinho
	var p := jogo.progresso
	var meio := Parquinho.QUADRA
	p.cidade.recorde_balanco = 0
	p.cidade.recorde_gangorra = 0
	p.cidade.ordem = 1
	jogo.set_process(false)
	# Balanço: um minuto e meio de impulsos, em cada assento e ritmo de quadro.
	for assento in 2:
		for quadros: int in [144, 60, 30, 10]:
			j.position = meio + Vector3(1.1 if assento == 0 else 2.5, 0, -1.6)
			_montar_no_brinquedo(q, Parquinho.Qual.BALANCO)
			var dt := 1.0 / quadros
			var parado := 0.0
			var maior_parada := 0.0
			var mais_alto := 0.0
			var passagens := 0
			for i in 90 * quadros:
				var antes := q._ang[assento]
				if not q._usou and q._desde < 0.05 + dt:
					q.agir()
				q.avancar(dt)
				mais_alto = maxf(mais_alto, absf(q._ang[assento]))
				passagens += int(antes * q._ang[assento] < 0.0)
				parado = 0.0 if absf(q._ang[assento] - antes) > 0.02 * dt else parado + dt
				maior_parada = maxf(maior_parada, parado)
			verificar("balanço %d a %d quadros: vai ao alto e não trava (%d passagens, %.2f s parado)" % [assento + 1, quadros, passagens, maior_parada],
				q._lugar == assento and mais_alto > 1.15 and mais_alto <= Parquinho.BALANCO_MAXIMO + 0.001 and passagens > 45 and maior_parada < 0.3)
			q.outro()
			_andar_ate_largar(q)
	verificar("depois de todos os saltos ele está solto no chão", _solto(q))
	# Saltar parado no ponto mais alto, dos dois lados, e bem embaixo.
	for angulo: float in [-Parquinho.BALANCO_MAXIMO, 0.0, Parquinho.BALANCO_MAXIMO]:
		j.position = meio + Vector3(1.1, 0, -1.6)
		_montar_no_brinquedo(q, Parquinho.Qual.BALANCO)
		_por_no_balanco(q, angulo, 0.0)
		q._balancar(j, 0.0)
		q.outro()
		_andar_ate_largar(q)
		verificar("saltar parado em %.1f também cai de pé" % angulo, _solto(q))
	# Escorregador: de qualquer lado ele acha a escada.
	for de: Vector3 in [Vector3(-3.4, 0, -1.0), Vector3(-1.0, 0, -1.0), Vector3(-2.2, 0, 0.9), Vector3(-2.2, 0, -4.1), Vector3(-3.4, 0, -4.0)]:
		j.position = meio + de
		q.brincar(Parquinho.Qual.ESCORREGADOR)
		var escalou := false
		var tempo := 0.0
		while q.ativo() and tempo < 12.0:
			q.avancar(1.0 / 60)
			tempo += 1.0 / 60
			escalou = escalou or j._corpo.brinca.sobe > 0.0
		verificar("escorregar saindo de (%.1f, %.1f) termina em %.1f s" % [de.x, de.z, tempo], escalou and _solto(q))
	# Gangorra: a música sem nenhum acerto.
	j.position = meio + Vector3(0.2, 0, 2.7)
	_montar_no_brinquedo(q, Parquinho.Qual.GANGORRA)
	p.cidade.recorde_gangorra = 70
	q.agir()
	var espera := q.ritmo.batida
	jogo.menu_som.visible = true
	for i in 30:
		q.avancar(1.0 / 60)
	verificar("com o menu aberto a música espera", is_equal_approx(q.ritmo.batida, espera))
	jogo.menu_som.visible = false
	for i in 60 * 60:
		if not q.ritmo.tocando:
			break
		q.avancar(1.0 / 60)
	verificar("música sem acerto acaba e não apaga o recorde", not q.ritmo.tocando and q.fase == Parquinho.Fase.BRINCANDO and p.cidade.recorde_gangorra == 70)
	# Acertos seguidos levam o Caramelo ao alto e somam faixas; o erro tira altura.
	q.agir()
	verificar("a música começa só com a base", q.ritmo.cancao._altas == [1.0, 0.0, 0.0, 0.0] and passeio.tocando_na_gangorra())
	var cao := passeio.figurantes[0] as Cachorro
	var ate_onde := [0.0, 0.0]
	var viradas := 0
	for i in 60 * 60:
		if q.ritmo.batida > 40.0:
			break
		for n in q.ritmo._notas:
			if n.nota < 0.0 and n.batida <= q.ritmo.batida:
				q.ritmo.tocar(n.pista)
		var antes := q._tabua.rotation.z
		q.avancar(1.0 / 60)
		viradas += int(q.ritmo.batida > 0.0 and antes * q._tabua.rotation.z < 0.0)
		var parte := 0 if q.ritmo.batida < 8.0 else 1
		ate_onde[parte] = maxf(ate_onde[parte], cao.position.y)
	verificar("uma subida e descida por compasso (%d viradas em 10)" % viradas, viradas >= 19 and viradas <= 21)
	verificar("o Caramelo sobe mais no embalo (%.1f e %.1f m)" % ate_onde, ate_onde[1] > ate_onde[0] + 1.0)
	verificar("no embalo tocam as quatro faixas", q.ritmo.cancao._altas == [1.0, 1.0, 1.0, 1.0])
	q._tocar_nota(0, 0.0, 1.0)
	verificar("erro abafa a música e tira embalo", q.ritmo.cancao._abafa == 1.0 and q._embalo < 0.75)
	q.largar()
	# Toque sem parar nas duas pistas não pode render nota boa.
	q.agir()
	for i in 60 * 60:
		if not q.ritmo.tocando:
			break
		q.ritmo.tocar(i % 2)
		q.avancar(1.0 / 60)
	verificar("tocar sem parar não vale Show da dupla", p.cidade.recorde_gangorra < Ritmo.PARA_TRES)
	q.outro()
	_andar_ate_largar(q)
	verificar("e a gangorra solta os dois", _solto(q) and not (passeio.figurantes[0] as Cachorro).carona)
	# Todos os botões ao mesmo tempo, em todos os brinquedos.
	for qual in 4:
		j.position = meio + [Vector3(-1.1, 0, -1.0), Vector3(1.8, 0, -1.6), Vector3(0.2, 0, 2.7), Vector3(-2.5, 0, 4.0)][qual]
		q.brincar(qual)
		for i in 60 * 3:
			q.agir()
			q.outro()
			q.brincar((qual + 1) % 4)
			q.avancar(1.0 / 60)
		for i in 60 * 20:
			if not q.ativo():
				break
			q.largar()
			q.avancar(1.0 / 60)
		verificar("apertar tudo em %s não prende ninguém" % Parquinho.CONVITES[qual], _solto(q))
	_testar_contas_do_ritmo()
	# O que fica guardado volta igual do arquivo.
	const ARQUIVO := "user://teste_parquinho.json"
	var guarda := Progresso.new(ARQUIVO)
	guarda.cidade.recorde_gangorra = 87
	guarda.cidade.recorde_balanco = 51
	guarda.cidade.ordem = 1
	guarda.gravar()
	var volta := Progresso.new(ARQUIVO)
	verificar("recordes e a escolha da Ordem ficam gravados", volta.cidade.recorde_gangorra == 87 and volta.cidade.recorde_balanco == 51 and volta.cidade.ordem == 1)
	DirAccess.remove_absolute(ARQUIVO)
	jogo.set_process(true)


func _testar_contas_do_ritmo() -> void:
	verificar("no ponto é perfeito, perto é bom, longe é nada", Ritmo.julgar(0.0) == 1.0 and Ritmo.julgar(-Ritmo.NO_PONTO * 0.9) == 1.0 and Ritmo.julgar(Ritmo.QUASE * 0.9) == 0.6 and Ritmo.julgar(Ritmo.QUASE * 1.1) == 0.0)
	verificar("as estrelas seguem a porcentagem", Ritmo.estrelas(100) == 3 and Ritmo.estrelas(Ritmo.PARA_TRES - 1) == 2 and Ritmo.estrelas(0) == 1)
	var notas := Ritmo.compor()
	var por_lado := [0, 0]
	var em_ordem := true
	for i in notas.size():
		por_lado[notas[i].pista] += 1
		em_ordem = em_ordem and (i == 0 or notas[i].batida >= notas[i - 1].batida)
	verificar("a música tem nota para os dois, em ordem (%d e %d)" % por_lado, em_ordem and por_lado[0] > 10 and por_lado[1] > 10)


func _montar_no_brinquedo(q: Parquinho, qual: Parquinho.Qual) -> void:
	q.brincar(qual)
	for i in 60 * 8:
		if q.fase == Parquinho.Fase.BRINCANDO:
			return
		q.avancar(1.0 / 60)


## Pula a conversa do Mestre, se o salto o chamar.
func _andar_ate_largar(q: Parquinho) -> void:
	for i in 60 * 15:
		if not q.ativo():
			return
		if q.em_cena():
			q.agir()
		q.avancar(1.0 / 60)


func _solto(q: Parquinho) -> bool:
	var j := jogo.jogador
	return not q.ativo() and j.position.y == 0.0 and j.rotation.x == 0.0 and not j._corpo.sentado and not q.ritmo.visible and not q.mestre.visible and jogo.horda.afastar(j.plano(), Jogador.RAIO).distance_to(j.plano()) < 0.05


## Espera jogando até acontecer, com um limite para não travar a rodada.
func _ate(aconteceu: Callable, limite := 8.0) -> void:
	var fim := Time.get_ticks_msec() + limite * 1000.0
	while not aconteceu.call() and Time.get_ticks_msec() < fim:
		await process_frame


func _por_no_balanco(q: Parquinho, angulo: float, rapidez: float) -> void:
	q._ang[q._lugar] = angulo
	q._vel[q._lugar] = rapidez
	q._empurra = 0.0
	q._desde = 9.0
	q._usou = false
	q._usou_a_proxima = false


## Senta no balanço, já no alto, e salta na melhor hora.
func _saltar_alem(q: Parquinho, de: Vector3) -> void:
	jogo.jogador.position = de
	q.brincar(Parquinho.Qual.BALANCO)
	await _ate(func() -> bool: return q.fase == Parquinho.Fase.BRINCANDO)
	_por_no_balanco(q, 0.6, sqrt(2.0 * Parquinho.PESO / Parquinho.CORRENTE * (cos(0.6) - cos(1.18))))
	q._balancar(jogo.jogador, 0.0)
	q.outro()


func _testar_banquinho(passeio: Passeio) -> void:
	var c := jogo.clima
	var j := jogo.jogador
	var b := passeio.banquinho
	# A visita vem na sorte e esconde os botões: aqui ela não aparece.
	b.visita.chance = 0.0
	var hora := c.hora
	var preso: bool = jogo.progresso.cidade.sem_estilingue
	c.tipo = Clima.Tipo.NADA
	c.resta = 999.0
	c.hora = 5.0
	var bancos := passeio.bairro.bancos
	verificar("a cidade tem bancos para sentar", bancos.size() >= 10)
	# Em cada banco há um lado livre em que o botão aparece.
	var alcancam := true
	for r in bancos:
		var algum := false
		for lado: Vector2 in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
			var p := r.get_center() + lado * (r.size * 0.5 + Vector2.ONE * 0.5)
			algum = algum or (jogo.horda.afastar(p, Jogador.RAIO).distance_to(p) < 0.05 and not b.perto_de(p).is_empty())
		alcancam = alcancam and algum
	verificar("dá para chegar em todos os bancos", alcancam)
	var meio := bancos[0].get_center()
	j.position = Vector3(meio.x, 0, bancos[0].end.y + 0.5)
	await _quadros_do_jogo()
	var de := j.position
	verificar("perto do banco aparece sentar e fumar", passeio._assento.visible and passeio._assento.text.begins_with("Sentar e fumar"))
	await foto("banco_antes")
	tecla(KEY_F, true)
	tecla(KEY_F, false)
	await _esperar_fumada(b, Banquinho.BOLA + 1.5)
	var corpo := j._corpo
	verificar("ele acende com o isqueiro na ponta do baseado", corpo._isqueiro.visible and corpo._fogo.visible and corpo._fogo.global_position.distance_to(corpo._brasa.global_position) < 0.2)
	await foto("banco_acendendo")
	await _esperar_fumada(b, Banquinho.BOLA + 2.7)
	verificar("o baseado fica entre os dedos e encosta na boca", corpo._baseado.global_position.distance_to(corpo.boca()) < 0.05 and _na_ponta_dos_dedos(corpo) and not corpo._isqueiro.visible)
	verificar("sentado ele fuma e não sai andando", b.fase == Banquinho.Fase.FUMANDO and j.plano().distance_to(meio) < 0.6 and j._corpo._baseado.visible and passeio.ocupado())
	verificar("as opções já aparecem enquanto ele fuma", passeio._passar.visible and passeio._acao.text.begins_with("Fumar mais um") and passeio._assento.text.begins_with("Levantar"))
	await foto("banco_tragando")
	await _esperar_fumada(b, Banquinho.BOLA + 4.3)
	verificar("com a mão no joelho ele continua entre os dedos", _na_ponta_dos_dedos(corpo))
	await foto("banco_fumaca")
	await esperar(4.0 + Banquinho.BOLA)
	verificar("só fumar não muda a hora do dia", b.esperando() and c.parte() == Clima.Parte.MANHA and c.hora < 5.0 + 12.0 + Banquinho.BOLA)
	verificar("sentado ele escolhe fumar mais, passar o tempo ou levantar", passeio._acao.visible and passeio._acao.text.begins_with("Fumar mais um") and passeio._passar.visible and passeio._passar.text.begins_with("Passar o tempo até a tarde") and passeio._assento.text.begins_with("Levantar"))
	await foto("banco_opcoes")
	c.hora = 5.0
	tecla(KEY_E, true)
	tecla(KEY_E, false)
	await _quadros_do_jogo()
	verificar("a tecla E fuma mais um", b.fase == Banquinho.Fase.FUMANDO)
	await esperar(5.5 + Banquinho.BOLA)
	verificar("e o segundo baseado também não muda a hora", b.esperando() and c.parte() == Clima.Parte.MANHA and c.hora < 5.0 + 8.0)
	tecla(KEY_T, true)
	tecla(KEY_T, false)
	await esperar(6.0)
	verificar("passar o tempo leva da manhã para a tarde", c.parte() == Clima.Parte.TARDE and b.esperando() and c.dourado == 1.0 and not c.noite)
	await foto("banco_tarde")
	passeio._passar.pressed.emit()
	await esperar(6.0)
	verificar("de novo, leva para a noite, com as luzes acesas", c.parte() == Clima.Parte.NOITE and c.noite and c.escuro == 1.0 and c.dourado == 0.0 and passeio.bairro._luzes.visible)
	await foto("banco_noite")
	root.size = Vector2i(1280, 720)
	await _quadros_do_jogo()
	verificar("deitado os três botões cabem na tela", root.get_visible_rect().encloses(passeio._passar.get_global_rect()) and root.get_visible_rect().encloses(passeio._acao.get_global_rect()) and root.get_visible_rect().encloses(passeio._assento.get_global_rect()))
	await foto("banco_deitado")
	root.size = Vector2i(540, 960)
	passeio._passar.pressed.emit()
	await esperar(6.0)
	verificar("e o terceiro amanhece", c.parte() == Clima.Parte.MANHA and c.escuro == 0.0)
	tecla(KEY_S, true)
	tecla(KEY_S, false)
	await esperar(1.8)
	verificar("andar levanta o Bud no lugar de onde veio", not b.ativo() and j.position.distance_to(de) < 0.3 and not j._corpo._baseado.visible)
	verificar("sentar não muda a escolha do estilingue", jogo.progresso.cidade.sem_estilingue == preso and j.guardou() == preso)
	j.position = Passeio.LAGO + Vector3(0, 0, -3.8)
	await _quadros_do_jogo()
	verificar("no banco do lago dá para pescar ou sentar", passeio._acao.text.begins_with("Pescar") and passeio._assento.visible and not passeio._assento.get_global_rect().intersects(passeio._esquiva.get_global_rect()) and not passeio._assento.get_global_rect().intersects(passeio._acao.get_global_rect()))
	await foto("banco_lago")
	var de_lado := bancos.filter(func(r: Rect2) -> bool: return r.size.y > r.size.x)
	j.position = Vector3(de_lado[0].end.x + 0.5, 0, de_lado[0].get_center().y)
	await _quadros_do_jogo()
	passeio.banquinho.sentar()
	await esperar(3.0)
	await foto("banco_de_lado")
	b.terminar()
	await _quadros_do_jogo()
	verificar("sair no meio não deixa o Bud sentado", not b.ativo() and not j._corpo._baseado.visible and j._corpo._no_banco == 0.0)
	j.guardar(preso, true)
	c.hora = hora


func _testar_pista(passeio: Passeio) -> void:
	jogo.set_process(false)
	var j := jogo.jogador
	var guardado: Dictionary = jogo.progresso.cidade.skate
	j.recarga = 0.0
	j.montar_no_skate(false)
	jogo.controle.soltar()
	var pos := func(p: Vector2) -> Vector3: return Vector3(Pista.MEIO.x + p.x, 0, Pista.MEIO.y + p.y)
	var anda := func(quadros: int, rumo: Vector2) -> Dictionary:
		var r := { "alto": 0.0, "voou": false, "deslizou": 0, "longe": -INF }
		for i in quadros:
			j.direcao = rumo
			j.avancar(1.0 / 60)
			if not j.na_pista and not j.pulando:
				var livre := jogo.horda.afastar(j.plano(), Jogador.RAIO)
				j.position = Vector3(livre.x, 0, livre.y)
			if j.na_pista:
				r.alto = maxf(r.alto, j.pista.y)
				r.voou = r.voou or j.pista.no_ar
				r.deslizou += int(j.pista.no_trilho)
			r.longe = maxf(r.longe, j.position.x - Pista.MEIO.x)
		return r
	j.position = pos.call(Vector2(0, -2))
	anda.call(90, Vector2.RIGHT)
	verificar("a pé, a rampa continua sendo parede", j.position.x < Pista.MEIO.x + Pista.PE.x and not j.na_pista)
	var alturas := []
	for n: int in [0, 4]:
		jogo.progresso.cidade.skate = { "shape": n, "eixos": n, "rodas": n }
		passeio._montar_skate()
		j.position = pos.call(Vector2(-1.8, -2))
		j.montar_no_skate(true)
		var r: Dictionary = anda.call(100, Vector2.RIGHT)
		alturas.append(r.alto)
		verificar("subir a rampa voa na borda e volta para dentro (skate %d)" % n, r.voou and r.longe < Pista.PE.x + Pista.LARGO + 0.01)
	print("      altura na rampa: skate ferrado %.1f, completo %.1f" % alturas)
	verificar("skate melhor voa mais alto", alturas[0] > Pista.ALTO and alturas[1] > alturas[0] + 0.5)
	j.montar_no_skate(true)
	j.position = pos.call(Vector2(3.6, -2))
	j.embalo = Vector2.ZERO
	anda.call(150, Vector2.ZERO)
	verificar("parado na rampa, o skate desce sozinho", absf(j.position.x - Pista.MEIO.x - 3.6) > 0.4 and Pista.altura(j.plano() - Pista.MEIO) < 0.35)
	j.montar_no_skate(true)
	j.position = pos.call(Vector2(-3, 3.6))
	j.embalo = Vector2(9, 0)
	verificar("a pirâmide joga para o alto", anda.call(50, Vector2.RIGHT).voou)
	j.montar_no_skate(true)
	j.position = pos.call(Vector2(4.7, 6.9))
	j.embalo = Vector2(-9, 0)
	var trilho: Dictionary = anda.call(70, Vector2.LEFT)
	verificar("da rampinha ao corrimão, desliza até o fim e cai rolando", trilho.deslizou > 7 and not j.pista.no_trilho)
	j.montar_no_skate(true)
	j.position = pos.call(Vector2(0, -0.2))
	j.recarga = 0.0
	j.embalo = Vector2.ZERO
	verificar("o dash na pista vira ollie", j.esquivar() and j.pista.ollie() and j.pista.no_ar and j.esquivando == 0.0)
	anda.call(90, Vector2.ZERO)
	verificar("e o ollie pousa", not j.pista.no_ar and j.pista.y < Pista.ALTO + 0.01)
	j.montar_no_skate(false)
	verificar("descer do skate apruma tudo", not j.na_pista and j.skate.transform == Transform3D.IDENTITY)
	jogo.progresso.cidade.skate = guardado
	passeio._montar_skate()
	j.recarga = 0.0
	jogo.set_process(true)
	await _quadros_do_jogo()


## Por cima do lábio do bowl só o dash passa: embalo e gesto voltam para dentro.
## Tenta tudo com o pior e o melhor skate, em vários momentos da subida.
func _testar_bowl(passeio: Passeio) -> void:
	jogo.set_process(false)
	var j := jogo.jogador
	var guardado: Dictionary = jogo.progresso.cidade.skate
	jogo.controle.soltar()
	var dentro := func() -> bool: return Pista._no_bowl(j.plano() - Pista.MEIO).length() <= Pista.LARGO + 0.001
	var por := func(p: Vector2, embalo: Vector2) -> void:
		j.montar_no_skate(true)
		j.position = Vector3(Pista.MEIO.x + p.x, 0, Pista.MEIO.y + p.y)
		j.embalo = embalo
		j.rotation.y = atan2(embalo.x, embalo.y)
		j.recarga = 0.0
		j.esquivando = 0.0
		j.pulando = false
	var saidas := {
		"oeste": [Vector2(-1.5, -2), Vector2.LEFT], "leste": [Vector2(1.5, -2), Vector2.RIGHT], "norte": [Vector2(0, -2), Vector2.UP],
		"canto": [Vector2(1, -2.5), Vector2(1, -1).normalized()], "raspando o canto": [Vector2(2.6, -1), Vector2(0.4, -1).normalized()],
	}
	var anda := func(rumo: Vector2) -> void:
		j.direcao = rumo
		j.avancar(1.0 / 60)
		if not j.na_pista:
			var livre := jogo.horda.afastar(j.plano(), Jogador.RAIO)
			j.position = Vector3(livre.x, 0, livre.y)
	# "dash, depois gesto": o gesto só vem depois que o dash pousou.
	for modo: String in ["só embalo", "gesto", "dash", "dash, depois gesto"]:
		var fugas: Array[String] = []
		var pulos := {}
		var no_ar := 0
		var presos := 0
		for nivel: int in [0, Skate.MAXIMO]:
			jogo.progresso.cidade.skate = { "shape": nivel, "eixos": nivel, "rodas": nivel }
			passeio._montar_skate()
			for lado: String in saidas:
				var rumo: Vector2 = saidas[lado][1]
				for vel: float in [4.0, 7.0, 12.4]:
					for quando: int in [6, 10, 14, 20, 30]:
						for segura: bool in [true, false]:
							por.call(saidas[lado][0], rumo * vel)
							var saiu := false
							var deu_dash := false
							var fez_gesto := false
							# O voo mais longo, com o melhor skate, passa um pouco de um segundo e meio.
							for q in 270:
								if saiu or (q >= 120 and not j.pista.no_ar):
									break
								if q == quando and modo.begins_with("dash") and j.esquivar():
									deu_dash = j.pista.ollie()
								elif modo == "gesto" and q == quando or modo.ends_with("depois gesto") and deu_dash and not fez_gesto and not j.pista.no_ar:
									fez_gesto = j.pista.manobrar(Vector2.UP)
								var antes: bool = dentro.call() and j.position.z <= Pista.MEIO.y
								anda.call(rumo if segura and q < 60 else Vector2.ZERO)
								saiu = antes and not dentro.call()
							if saiu and deu_dash and not fez_gesto and j.pista.no_ar:
								pulos[lado] = true
								# Pousa do lado de fora e consegue ir embora para algum lado.
								for q in 150:
									anda.call(Vector2.ZERO)
								no_ar += int(j.na_pista and j.pista.no_ar)
								var pousou := j.position
								var longe := 0.0
								for lado_livre in 4:
									j.position = pousou
									j.embalo = Vector2.ZERO
									for q in 40:
										anda.call(Vector2.from_angle(lado_livre * PI * 0.5))
									longe = maxf(longe, j.position.distance_to(pousou))
								presos += int(longe < 1.5)
							elif saiu:
								fugas.append("%s, skate %d, embalo %.1f, quadro %d" % [lado, nivel, vel, quando])
							else:
								no_ar += int(j.pista.no_ar)
		if not fugas.is_empty():
			print("      escapou %d vezes; a primeira: %s" % [fugas.size(), fugas[0]])
		verificar("do bowl não se escapa sem querer (%s)" % modo, fugas.is_empty())
		verificar("e o skate sempre volta ao chão (%s)" % modo, no_ar == 0)
		if modo == "dash":
			verificar("o dash pula a borda do bowl por todos os lados", pulos.size() == saidas.size())
			verificar("e quem pula não fica preso do lado de fora", presos == 0)
	por.call(Vector2(0, -3), Vector2(0, 8))
	for i in 40:
		j.direcao = Vector2.DOWN
		j.avancar(1.0 / 60)
	verificar("pela boca do bowl se sai rolando", j.position.z > Pista.MEIO.y + 0.5)
	j.direcao = Vector2.ZERO
	j.montar_no_skate(false)
	jogo.progresso.cidade.skate = guardado
	passeio._montar_skate()
	j.recarga = 0.0
	jogo.set_process(true)
	await _quadros_do_jogo()


func _testar_chao(passeio: Passeio) -> void:
	var j := jogo.jogador
	var vistos := {}
	for n in Bairro.NOMES.size():
		vistos[Bairro.chao_em(Bairro.meio_da_quadra(n) + Vector3(2.0, 0, 3.0))] = true
	vistos[Bairro.chao_em(Vector3(20, 0, 20))] = true
	vistos[Bairro.chao_em(Vector3(10, 0, 14.6))] = true
	verificar("cada tipo de chão existe e tem som", vistos.size() == 7 and vistos.keys().all(func(n: String) -> bool: return Rolagem.VOLUME.has(n)))
	verificar("o parquinho é de areia e a rua de asfalto", Bairro.chao_em(Bairro.meio_da_quadra(11)) == "areia" and Bairro.chao_em(Vector3.ZERO) == "asfalto")
	jogo.set_process(false)
	j.montar_no_skate(false)
	var pisos := {
		"asfalto": Vector3(0, 0, 0), "calcada": Vector3(-14.7, 0, 5.5), "pedra": Bairro.meio_da_quadra(15) + Vector3(-1, 0, 3), "madeira": Bairro.meio_da_quadra(5) + Vector3(-1, 0, 2),
		"grama": Bairro.meio_da_quadra(18) + Vector3(-1, 0, 3), "areia": Bairro.meio_da_quadra(11) + Vector3(-1, 0, 3), "quadra": Cesta.QUADRA,
		"tapete": Bairro.meio_da_quadra(12) + Vector3(0, 0, 1), "terra": Bairro.meio_da_quadra(4) + Vector3(4.6, 0, 0),
	}
	var certos := true
	var juntos := true
	for piso: String in pisos:
		jogo.sons.tocados.clear()
		var pes := 0
		for i in 90:
			j.position = pisos[piso]
			j.direcao = Vector2.RIGHT
			j.avancar(1.0 / 60)
			pes += int(j.pisou())
			jogo.sons._livre_em.clear()
			passeio._onde_estava = j.position
			passeio._soar_o_chao()
		var meus: Array = jogo.sons.tocados.keys().filter(func(n: String) -> bool: return n.begins_with("pisada_"))
		certos = certos and meus == ["pisada_" + piso]
		juntos = juntos and pes >= 4 and jogo.sons.tocados.get("pisada_" + piso, 0) == pes
		if meus != ["pisada_" + piso]:
			print("      ", piso, " tocou ", meus)
	verificar("os nove pisos têm cada um o seu passo", certos)
	verificar("cada pé no chão é um som, nem mais nem menos", juntos)
	jogo.sons.tocados.clear()
	j.direcao = Vector2.ZERO
	for i in 60:
		j.avancar(1.0 / 60)
		passeio._soar_o_chao()
	verificar("parado não tem passo", not jogo.sons.tocados.keys().any(func(n: String) -> bool: return n.begins_with("pisada_")))
	verificar("na partida também: rua, calçada e grama", Mapa.passo_em(Vector3.ZERO) == "asfalto" and Mapa.passo_em(Vector3(-30, 0, -30)) == "grama" and Mapa.passo_em(Vector3(-30, 0, -10)) == "calcada")
	j.montar_no_skate(true)
	var tocou := {}
	for par: Array in [["asfalto", Vector3.ZERO], ["areia", Bairro.meio_da_quadra(11)], ["madeira", Bairro.meio_da_quadra(5)]]:
		j.position = par[1]
		j.embalo = Vector2(8, 0)
		for i in 40:
			passeio._soar_o_chao()
			await process_frame
			if passeio.rolagem.tocando() == [par[0]]:
				tocou[par[0]] = true
	verificar("o skate troca de som com o chão", tocou.size() == 3)
	j.montar_no_skate(false)
	await esperar(0.5)
	verificar("sem skate, sem rodinha", passeio.rolagem.tocando().is_empty())
	jogo.set_process(true)


func _testar_basquete(passeio: Passeio) -> void:
	var c := passeio.cesta
	var p := jogo.progresso
	var guardado := [p.ouro, p.cidade.duplicate(true)]
	p.cidade.arremessou = false
	p.cidade.recorde_cesta = 0
	jogo.set_process(false)
	jogo.jogador.position = Cesta.BOLA + Vector3(1.4, 0, 0)
	passeio.quicada.voltar()
	for i in 30:
		jogo.jogador.position.x -= 5.0 / 60
		passeio.avancar(1.0 / 60)
	verificar("esbarrar empurra a bola de basquete", passeio.quicada.position.x < Cesta.BOLA.x - 0.8)
	jogo.jogador.position = Cesta.QUADRA
	passeio.avancar(1.0 / 60)
	verificar("na quadra aparece arremessar", passeio._acao.visible and passeio._acao.text.begins_with("Arremessar"))
	passeio.agir()
	verificar("arremessar abre o minigame", c.visible and passeio.ocupado() and not passeio.quicada.visible)
	var arremessar := func(de: Vector3, forca: float) -> bool:
		jogo.jogador.position = de
		c._preparar()
		c.forca = forca
		c.soltar_bola()
		for i in 240:
			c._voar(1.0 / 60)
		return c.acertou
	var verde := true
	var fraco := false
	var cabe := true
	for x: float in [26.2, 27.5, 29, 30, 31, 32.5, 33.8]:
		for z: float in [47.9, 48.6, 50, 51.5, 53, 53.8]:
			var de := Vector3(x, 0, z)
			var f := Cesta.faixa(de)
			for k: float in [-0.95, 0.0, 0.95]:
				if not arremessar.call(de, f.x + f.y * k):
					verde = false
					print("      errou de ", de, " k ", k)
			if Cesta.distancia(de) > 2.0:
				fraco = arremessar.call(de, 0.02) or fraco
			cabe = cabe and f.x + f.y < 0.95
	verificar("soltar no verde é cesta de qualquer lugar da quadra", verde)
	verificar("fraco demais não chega", not fraco)
	verificar("a faixa verde cabe na barra", cabe)
	verificar("quanto mais longe, mais pontos", [Vector3(30, 0, 48), Vector3(30, 0, 50), Vector3(30, 0, 52), Vector3(30, 0, 53.5)].map(Cesta.vale) == [1, 2, 3, 4] and Cesta.vale(Vector3(33.7, 0, 49)) == 3)
	c.comecar()
	jogo.jogador.position = Vector3(30, 0, 50)
	jogo.set_process(true)
	tecla(KEY_D, true)
	await esperar(0.4)
	var andou := jogo.jogador.position.x
	await esperar(1.6)
	verificar("na quadra o Bud anda, mas não sai dela", andou > 30.8 and jogo.jogador.position.x > 33.5 and jogo.jogador.position.x <= Cesta.CHAO.end.x and c.visible)
	tecla(KEY_SPACE, true)
	await esperar(0.2)
	var parado := jogo.jogador.position
	tecla(KEY_A, true)
	tecla(KEY_D, false)
	await esperar(0.2)
	verificar("segurando a bola os pés ficam plantados", c.segurando and jogo.jogador.position.distance_to(parado) < 0.01)
	tecla(KEY_SPACE, false)
	await esperar(0.3)
	tecla(KEY_A, false)
	verificar("com a bola no ar já dá para andar", c.fase == Cesta.Fase.VOO and jogo.jogador.position.x < parado.x - 0.5)
	jogo.set_process(false)
	jogo.controle.soltar()
	jogo.jogador.direcao = Vector2.ZERO
	c.comecar()
	var ouro := p.ouro
	for de: Vector3 in [Vector3(30, 0, 48), Vector3(30, 0, 50), Vector3(30, 0, 52), Vector3(30, 0, 53.5), Vector3(30, 0, 53.5)]:
		jogo.jogador.position = de
		c._apertar(true)
		c.avancar(0.1)
		c.forca = Cesta.faixa(de).x
		c._apertar(false)
		jogo.jogador.position = Vector3(30, 0, 48)
		for i in 300:
			if c.fase != Cesta.Fase.VOO:
				break
			c.avancar(1.0 / 60)
	verificar("vale o lugar de onde a bola saiu: 1, 2, 3, 4 e 4", c.fase == Cesta.Fase.FIM and c.pontos == 14 and p.cidade.recorde_cesta == 14 and p.ouro == ouro + 14)
	verificar("o ouro do basquete é um por partida", p.fechar_basquete(9, 9) == 0 and p.ouro == ouro + 14 and p.cidade.recorde_cesta == 14)
	await foto("cidade_basquete")
	passeio.largar()
	verificar("sair devolve o controle e a bola", not passeio.ocupado() and passeio.quicada.visible)
	p.ouro = guardado[0]
	p.cidade = guardado[1]
	jogo.set_process(true)


func _testar_turma(passeio: Passeio) -> void:
	verificar("três amigos no piquenique", passeio.turma.size() == 3 and passeio.turma.all(func(f: Figurante) -> bool: return f.position.distance_to(Bairro.meio_da_quadra(18)) < 3.0))
	jogo.jogador.position = passeio.turma[1].position + Vector3(0.1, 0, 0)
	await _quadros_do_jogo()
	verificar("o Bud não fica dentro deles", jogo.jogador.position.distance_to(passeio.turma[1].position) > 0.7)
	var de := passeio._nuvens._proxima
	await esperar(6.5)
	verificar("eles soltam fumaça", passeio._nuvens._proxima != de)


func _testar_piquenique(passeio: Passeio) -> void:
	var p := jogo.progresso
	var pq := passeio.piquenique
	var guardado := [p.ouro, p.cidade.duplicate(true), p.estoque.duplicate(), p._finas.duplicate(true)]
	jogo.set_process(false)
	jogo.jogador.direcao = Vector2.ZERO
	p.ouro = 100
	p.cidade.larica = ["pastel", "picole"]
	p.cidade.dicas = [false, false]
	jogo.jogador.position = Passeio.BALCAO_DO_PASTEL
	passeio.avancar(1.0 / 60)
	verificar("na barraca dá para comprar pastel", passeio._acao.visible and "pastel" in passeio._acao.text)
	passeio.agir()
	verificar("o pastel custa ouro e cabe um no bolso", p.ouro == 100 - Progresso.PRECO_LANCHE and p.cidade.pastel == 1 and not p.comprar_lanche("pastel"))
	jogo.jogador.position = passeio.figurantes[2].position + Vector3(1.4, 0, 0)
	passeio.avancar(1.0 / 60)
	verificar("com o sorveteiro, picolé", "picolé" in passeio._acao.text)
	jogo.jogador.position = passeio.turma[0].position + Vector3(0, 0, 0.9)
	passeio.avancar(1.0 / 60)
	passeio.agir()
	verificar("dá para falar com o Juca", passeio.falando == Passeio.TURMA and passeio.ocupado())
	await foto("cidade_lanche")
	passeio._fechar_negocio(passeio._assunto(passeio.falando))
	verificar("o lanche vira a dica da rua", p.cidade.pastel == 0 and p.cidade.dicas == [true, false] and passeio.viatura.nome_da_rua() in passeio._assunto(passeio.falando).fala)
	verificar("a Bia sem picolé não conta nada", not p.dar_lanche(1))
	passeio.calar()
	p.cidade.nando_quer = 0
	p.cidade.trocou_semente = false
	p.guardar_flores(0, 1, 5)
	var raras: int = p.cidade.raras
	var flores := p.estoque[0]
	verificar("o Nando troca flores por uma semente rara, uma vez", p.trocar_semente() and p.cidade.raras == raras + 1 and p.estoque[0] == flores - Progresso.FLORES_DA_SEMENTE and not p.trocar_semente())
	p.cidade.astral = false
	jogo.jogador.position = pq.position + Vector3(0, 0, 3)
	pq.acontecer(Piquenique.Evento.VIOLAO)
	var vida := jogo.vida_maxima()
	var cedo := false
	for i in 60 * 10:
		pq.avancar(1.0 / 60)
		if i == 60 * 5:
			cedo = p.cidade.astral
	verificar("quem para e ouve o violão ganha vida para a próxima partida", not cedo and p.cidade.astral and jogo.vida_maxima() == vida + Progresso.VIDA_DO_ASTRAL)
	verificar("o violão toca e a música do jogo baixa", pq._violao.playing and pq._violao.volume_db > -12.0 and passeio.ouvindo_violao())
	verificar("o bônus é um por partida", not p.ouvir_violao())
	jogo.camera.position = jogo.jogador.position + Principal.CAMERA_BASE
	await foto("cidade_violao")
	pq.acontecer(Piquenique.Evento.FORMIGAS)
	verificar("mudou o evento, o violão para", not pq._violao.playing)
	var ouro := p.ouro
	var alcanca := true
	for f in pq.formigas:
		var livre := jogo.horda.afastar(Vector2(f.global_position.x, f.global_position.z), Jogador.RAIO)
		jogo.jogador.position = Vector3(livre.x, 0, livre.y)
		pq.avancar(1.0 / 60)
		alcanca = alcanca and not f.visible
	verificar("pisar nas cinco filas de formigas salva o lanche", alcanca and p.ouro == ouro + Progresso.PREMIO_FORMIGAS and p.espantar_formigas() == 0)
	pq.acontecer(Piquenique.Evento.RISADA)
	jogo.jogador.position = pq.position + Vector3(0, 0, 3)
	pq.avancar(1.0 / 60)
	verificar("na crise de riso contam uma piada", passeio._texto_aviso.text in Piquenique.PIADAS)
	var vistos := {}
	for i in 60 * 60 * 20:
		pq.avancar(1.0 / 60)
		vistos[pq.evento] = true
	verificar("os eventos se revezam, com pausa entre eles", vistos.size() == 4)
	pq.comecar()
	pq._espera = 9999.0
	p.ouro = guardado[0]
	p.cidade = guardado[1]
	p.estoque.assign(guardado[2])
	p._finas.assign(guardado[3])
	jogo.set_process(true)


func _testar_ronda(passeio: Passeio) -> void:
	var p := jogo.progresso
	var v := passeio.viatura
	var guardado := [p.ouro, p.cidade.duplicate(true)]
	jogo.set_process(false)
	var livre := true
	for n in Viatura.RUAS.size():
		v.rua = n
		var c := v._tracar()
		for k in 200:
			var q := c.sample_baked(c.get_baked_length() * k / 199.0)
			livre = livre and passeio._paredes().all(func(r: Rect2) -> bool: return not r.grow(0.8).has_point(Vector2(q.x, q.z)))
	verificar("a viatura cabe nas cinco ruas", livre)
	v.vir(2, false)
	p.ouro = 100
	p.cidade.olho = 0.0
	p.cidade.de_oculos = false
	p.cidade.dicas = [true, true]
	jogo.jogador.position = Vector3(0, 0, 45)
	v.falta = 0.01
	for i in 60 * 20:
		passeio.avancar(1.0 / 60)
	verificar("longe da rua a polícia passa e vai embora", p.ouro == 100 and not v.visible and v.falta > 20.0)
	jogo.jogador.position = Vector3(0, 0, 1.5)
	v.falta = 0.01
	for i in 60 * 9:
		passeio.avancar(1.0 / 60)
	verificar("no caminho dela tem blitz, com taxa, uma vez só", p.ouro == 100 - Progresso.TAXA_DA_BLITZ and p.cidade.blitz and v.visible)
	verificar("e a viatura não atropela", v.position.x < -3.0)
	jogo.camera.position = jogo.jogador.position + Principal.CAMERA_BASE
	await foto("cidade_blitz")
	jogo.jogador.position = Vector3(0, 0, 45)
	for i in 60 * 12:
		passeio.avancar(1.0 / 60)
	verificar("caminho livre, ela segue", not v.visible)
	p.ouro = guardado[0]
	p.cidade = guardado[1]
	v.vir(p.cidade.ronda, p.cidade.blitz)
	v.falta = 9999.0
	jogo.set_process(true)


func _testar_olho(passeio: Passeio) -> void:
	var p := jogo.progresso
	var v := passeio.viatura
	var b := passeio.banquinho
	var corpo := jogo.jogador._corpo
	var guardado := [p.ouro, p.cidade.duplicate(true)]
	jogo.set_process(false)
	for chave: String in ["olho", "flagrado", "oculos", "estilo", "de_oculos"]:
		p.cidade[chave] = Progresso.new().cidade[chave]
	v.falta = 9999.0
	passeio.avancar(1.0 / 60)
	verificar("sem fumar o olho é o de sempre", not corpo._olhos.visible and not passeio._olho.visible)
	var banco := passeio.bairro.bancos[0]
	jogo.jogador.position = Vector3(banco.get_center().x, 0, banco.end.y + 0.5)
	b.sentar()
	for i in 60 * 10:
		jogo.jogador.avancar(1.0 / 60)
		passeio.avancar(1.0 / 60)
	verificar("um baseado já deixa o olho vermelho", p.na_cara() and corpo._olhos.visible and passeio._olho.visible and b.esperando())
	await foto("olho_um")
	p.cidade.olho = 1.0
	passeio.avancar(1.0 / 60)
	await foto("olho_vermelho")
	verificar("de olho vermelho ela para de mais longe e cobra mais", v.alcance() > Viatura.ALCANCE + 4.0 and p.taxa_da_blitz() == Progresso.TAXA_DA_BLITZ + Progresso.TAXA_DO_OLHO)
	var na_loja := func() -> bool: return passeio._itens_do_ralado().any(func(item: Dictionary) -> bool: return item.titulo == Oculos.ESTILOS[0].nome)
	verificar("antes da blitz os óculos nem aparecem no Ralado", not na_loja.call() and not p.ganhar_oculos())
	p.ouro = 1000
	verificar("a blitz cobra a taxa maior", p.pagar_blitz() == Progresso.TAXA_DA_BLITZ + Progresso.TAXA_DO_OLHO and p.ouro == 1000 - Progresso.TAXA_DA_BLITZ - Progresso.TAXA_DO_OLHO)
	verificar("depois dela os óculos aparecem no Ralado", na_loja.call())
	verificar("e ele dá os óculos, uma vez só", passeio.tem_novidade(Passeio.Quem.RALADO) and p.ganhar_oculos() and not p.ganhar_oculos())
	passeio.avancar(1.0 / 60)
	verificar("eles escondem o olho e a polícia chega mais perto", corpo._oculos.visible and not corpo._olhos.visible and not p.na_cara() and v.alcance() < Viatura.ALCANCE and p.taxa_da_blitz() == Progresso.TAXA_DE_OCULOS)
	await foto("olho_de_oculos")
	passeio.trocar_oculos()
	passeio.avancar(1.0 / 60)
	verificar("dá para tirar, e o vermelho volta a aparecer", not corpo._oculos.visible and corpo._olhos.visible and p.na_cara())
	var ouro := p.ouro
	for i in Oculos.ESTILOS.size() - 1:
		p.trocar_oculos()
	verificar("os outros estilos se compram e depois trocam de graça", p.ouro == ouro - Oculos.PRECO_ESTILO * (Oculos.ESTILOS.size() - 1) and p.trocar_oculos() and p.cidade.estilo == 0 and p.ouro == ouro - Oculos.PRECO_ESTILO * (Oculos.ESTILOS.size() - 1))
	p.clarear_o_olho(Progresso.OLHO_SOME_EM * 0.5)
	verificar("o vermelho some devagar", p.cidade.olho > 0.4 and p.cidade.olho < 0.6)
	p.clarear_o_olho(Progresso.OLHO_SOME_EM)
	verificar("até voltar ao normal", p.cidade.olho == 0.0)
	b.terminar()
	p.ouro = guardado[0]
	p.cidade = guardado[1]
	jogo.jogador.guardar(p.cidade.sem_estilingue, true)
	jogo.set_process(true)


func _testar_aquario(passeio: Passeio) -> void:
	var p := jogo.progresso
	var guardado: Dictionary = p.cidade.duplicate(true)
	p.cidade.peixes = {}
	p.cidade.aquario = []
	var vida := jogo.vida_maxima()
	verificar("peixe nunca pego não entra no aquário", not p.colocar_no_aquario(0))
	p.cidade.peixes = { 0: 2, 6: 1, 8: 1 }
	verificar("cada espécie entra uma vez só", p.colocar_no_aquario(0) and not p.colocar_no_aquario(0) and p.cidade.peixes[0] == 2)
	verificar("o lambari dá vida", jogo.vida_maxima() == vida + 2.0)
	verificar("os raros dão estufa e dano", p.colocar_no_aquario(6) and p.colocar_no_aquario(8) and p.do_aquario("estufa") == 0.1 and p.do_aquario("dano") == 0.06)
	for chave: String in ["dano", "vida"]:
		var comum := 0.0
		for i in Pescaria.BONUS.size():
			comum = maxf(comum, Pescaria.BONUS[i].quanto if Pescaria.BONUS[i].chave == chave and Pescaria.PEIXES[i].raro == 0 else 0.0)
		verificar("o bônus comum de %s é pequeno" % chave, comum <= (0.01 if chave == "dano" else 3.0))
	verificar("há um bônus para cada peixe", Pescaria.BONUS.size() == Pescaria.PEIXES.size())
	passeio.pescaria.comecar()
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(540, 960)]:
		root.size = tamanho
		passeio.abrir_colecao(true)
		await _quadros_do_jogo()
		verificar("o peixário cabe na tela %s" % tamanho, passeio._peixario.get_child_count() == Pescaria.PEIXES.size() + 1 and root.get_visible_rect().encloses(passeio._colecao.get_child(0).get_global_rect()))
		await foto("peixario_%d" % tamanho.x)
	passeio.largar()
	verificar("fechar o peixário volta para a pesca", not passeio.lendo_colecao() and passeio.pescaria.visible)
	passeio.largar()
	var loja := jogo.tela.loja
	loja.progresso = p
	loja._trocar(false, true)
	var antes: int = p.cidade.aquario.size()
	p.cidade.peixes[1] = 1
	loja._refazer()
	var botoes := loja._lista.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Colocar" and not b.is_queued_for_deletion())
	botoes[0].pressed.emit()
	await process_frame
	verificar("a aba do aquário coloca o peixe", botoes.size() == 1 and p.cidade.aquario.size() == antes + 1 and loja._aquario.moradores.size() == antes + 1)
	loja._trocar(false)
	verificar("a loja volta com a vitrine", loja._vitrine.visible and not loja._aquario.visible)
	p.cidade = guardado
	jogo._aplicar_melhorias()


func _testar_bola(passeio: Passeio, cachorro: Cachorro) -> void:
	var bola := passeio.bola
	cachorro.position = Cachorro.CASA
	cachorro.seguindo = 0.0
	cachorro._cansado = 99.0
	jogo.set_process(false)
	jogo.jogador.position = Bola.MEIO + Vector3(-1.5, 0, 0)
	bola.voltar()
	for i in 60:
		passeio.avancar(1.0 / 60)
	verificar("sem esbarrão a bola fica parada", bola.position == Bola.MEIO)
	for i in 30:
		jogo.jogador.position.x += 6.0 / 60
		passeio.avancar(1.0 / 60)
	verificar("andando, o Bud empurra a bola para a frente", bola.position.x > Bola.MEIO.x + 1.5 and absf(bola.position.z - Bola.MEIO.z) < 0.1)
	for i in 400:
		passeio.avancar(1.0 / 60)
	verificar("a bola para sozinha ou volta ao meio", bola.rapidez.length() < 0.2)
	bola.voltar()
	jogo.jogador.position = Vector3(-30, 0, 40)
	bola.rapidez = Vector2(14, 0)
	var antes_do_gol := passeio.gols
	var maximo := -INF
	for i in 90:
		passeio.avancar(1.0 / 60)
		maximo = maxf(maximo, bola.position.x)
	verificar("o gol conta uma vez, com som e placar", passeio.gols == antes_do_gol + 1 and jogo.sons.tocados.get("gol", 0) >= 1 and passeio.bairro.placar.text == "GOLS %d" % passeio.gols)
	verificar("a rede segura a bola dentro do gol", maximo > -25.8 and maximo < -25.2 and bola.fora())
	for i in 300:
		passeio.avancar(1.0 / 60)
	verificar("depois do gol ela volta para o meio", bola.position.distance_to(Bola.MEIO) < 0.01)
	var tinha := passeio.gols
	for lado: float in [1.0, -1.0]:
		# Por trás, contra a rede; e pelo lado, raspando a trave.
		for de: Array in [[Vector3(lado * 5.6, 0, 0), Vector2(-lado * 12, 0)], [Vector3(lado * 4.6, 0, 2.4), Vector2(0, -12)]]:
			bola.voltar()
			bola.position = Bola.MEIO + de[0]
			bola.rapidez = de[1]
			for i in 60:
				passeio.avancar(1.0 / 60)
	verificar("por trás ou pelo lado do gol não vale", passeio.gols == tinha)
	for i in 60 * 14:
		passeio.avancar(1.0 / 60)
	verificar("e a bola volta sozinha para o meio", bola.position.distance_to(Bola.MEIO) < 0.01)
	bola.rapidez = Vector2(-14, 0)
	for i in 30:
		passeio.avancar(1.0 / 60)
	bola.position = Bola.MEIO + Vector3(1, 0, 0)
	bola.rapidez = Vector2.ZERO
	for i in 130:
		passeio.avancar(1.0 / 60)
	bola.rapidez = Vector2(14, 0)
	for i in 60:
		passeio.avancar(1.0 / 60)
	verificar("depois de um gol, mesmo que a bola escape da rede, o próximo conta", passeio.gols == tinha + 2)
	bola.voltar()
	cachorro._cansado = 0.0
	cachorro.position = Bola.MEIO + Vector3(0, 0, 3)
	jogo.jogador.position = Bola.MEIO + Vector3(3, 0, 2.6)
	var tocou := false
	for i in 120:
		passeio.avancar(1.0 / 60)
		tocou = tocou or bola.rapidez.length() > 1.0
	verificar("o cachorro também corre atrás e empurra a bola", tocou)
	jogo.set_process(true)
	await _quadros_do_jogo()
	await foto("cidade_bola")


func _pular_de(passeio: Passeio, de: Vector2, rumo: Vector2, retrato := "") -> Dictionary:
	var j := jogo.jogador
	j.levantar()
	j.position = Vector3(de.x, 0, de.y)
	j.direcao = rumo
	j.esquivar()
	passeio.saltar()
	var r := { "pulou": j.pulando, "alto": 0.0, "tempo": j.esquivando }
	while j.pulando:
		j.avancar(1.0 / 60)
		r.alto = maxf(r.alto, j._corpo.position.y)
		if retrato != "" and j.esquivando < r.tempo * 0.5:
			jogo.camera.position = j.position + Principal.CAMERA_BASE
			await foto(retrato)
			retrato = ""
	r.cabe = passeio._paredes().all(func(p: Rect2) -> bool: return not p.grow(Jogador.RAIO - 0.05).has_point(j.plano()))
	return r


func _testar_pulo(passeio: Passeio) -> void:
	jogo.set_process(false)
	var parado := jogo.jogador
	parado.levantar()
	parado.position = Vector3(0, 0, -4)
	parado.direcao = Vector2.ZERO
	parado.esquivar()
	passeio.saltar()
	var subiu := 0.0
	while parado.pulando:
		parado.avancar(1.0 / 60)
		subiu = maxf(subiu, parado._corpo.position.y)
	verificar("parado, o dash é um pulo no lugar", subiu > 0.8 and parado.plano() == Vector2(0, -4))
	for f in passeio.figurantes:
		f.position = Vector3(0, 0, -60)
	# De cada lado livre de cada obstáculo do bairro, encostado nele.
	var paredes := passeio._paredes()
	var sem_pulo := []
	var ruins := []
	var pulos := 0
	var mais_alto := 0.0
	var mais_longo := 0.0
	for r in paredes:
		var deu := false
		# O começo é o lugar livre mais perto, até 3 m para trás.
		for rumo: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var de: Vector2 = r.get_center() - rumo * ((r.size * 0.5).dot(rumo.abs()) + Jogador.RAIO + 0.01)
			var preso := func() -> bool: return paredes.any(func(p: Rect2) -> bool: return p.grow(Jogador.RAIO - 0.02).has_point(de))
			for recuo in 12:
				if not preso.call():
					break
				de -= rumo * 0.25
			if absf(de.x) > 35.0 or de.y < -35.0 or de.y > Bairro.FIM or paredes.any(func(p: Rect2) -> bool: return p.grow(Jogador.RAIO - 0.02).has_point(de)):
				continue
			var salto: Dictionary = await _pular_de(passeio, de, rumo)
			if not salto.pulou:
				continue
			pulos += 1
			mais_alto = maxf(mais_alto, salto.alto)
			mais_longo = maxf(mais_longo, de.distance_to(jogo.jogador.plano()))
			var passou: bool = (jogo.jogador.plano() - r.get_center()).dot(rumo) > (r.size * 0.5).dot(rumo.abs())
			if passou and salto.cabe and is_equal_approx(jogo.jogador._corpo.position.y, jogo.jogador.chao):
				deu = true
			else:
				ruins.append([r, rumo])
		if not deu:
			sem_pulo.append(r)
	print("      %d obstáculos, %d pulos; o mais alto %.1f, o mais longo %.1f; sem pulo: %s" % [paredes.size(), pulos, mais_alto, mais_longo, sem_pulo])
	verificar("todo pulo passa para o outro lado e cai onde cabe", pulos > 0 and ruins.is_empty())
	verificar("todos os obstáculos se pulam", sem_pulo.is_empty())
	jogo.jogador.levantar()
	jogo.jogador.position = Vector3(0, 0, 0)
	verificar("sem nada na frente, o dash continua rente ao chão", not (await _pular_de(passeio, Vector2(0, -4), Vector2.DOWN)).pulou)
	var lago := Bairro.meio_da_quadra(14)
	await _pular_de(passeio, Vector2(lago.x, lago.z - 3.4), Vector2.DOWN, "cidade_pulo_lago")
	var carro: Rect2 = passeio.bairro.obstaculos.filter(func(r: Rect2) -> bool: return minf(r.size.x, r.size.y) > 1.8 and maxf(r.size.x, r.size.y) > 4.0 and maxf(r.size.x, r.size.y) < 4.9)[0]
	var lado := Vector2.DOWN if carro.size.x > carro.size.y else Vector2.RIGHT
	await _pular_de(passeio, carro.get_center() - lado * 1.6, lado, "cidade_pulo_carro")
	jogo.jogador.levantar()
	passeio.comecar()
	jogo.set_process(true)
	jogo.jogador.position = Vector3(34.9, 0, -11)
	tecla(KEY_A, true)
	await esperar(0.6)
	tecla(KEY_A, false)
	verificar("andando, a cerca continua barrando", jogo.jogador.position.x > 34.3)
	jogo.jogador.recarga = 0.0
	tecla(KEY_A, true)
	await _quadros_do_jogo()
	await apertar_espaco()
	await esperar(0.4)
	tecla(KEY_A, false)
	verificar("com a tecla do dash ele passa a cerca", jogo.jogador.position.x < 34.0)


func _testar_mapinha(passeio: Passeio) -> void:
	jogo.jogador.position = Vector3(10, 0, -5)
	await _quadros_do_jogo()
	verificar("o minimapa fica na tela, sem o mapa grande", passeio._mini.visible and not passeio._mapa.visible and root.get_visible_rect().encloses(passeio._mini.get_global_rect()))
	verificar("no minimapa o Bud fica no meio", passeio._mini.na_tela(jogo.jogador.position).distance_to(passeio._mini.size * 0.5) < 1.0)
	await foto("cidade_minimapa")
	var onde := passeio._mini.get_global_rect().get_center()
	mouse(onde, true)
	mouse(onde, false)
	await _quadros_do_jogo()
	verificar("tocar no minimapa abre o mapa", passeio._mapa.visible and passeio.ocupado() and not passeio._acao.visible)
	await foto("cidade_mapa")
	var parado := jogo.jogador.position
	tecla(KEY_S, true)
	await esperar(0.3)
	tecla(KEY_S, false)
	verificar("com o mapa aberto o Bud fica parado", jogo.jogador.position.distance_to(parado) < 0.1)
	root.size = Vector2i(1280, 720)
	await _quadros_do_jogo()
	await foto("cidade_mapa_deitado")
	verificar("deitado o mapa cabe na tela", root.get_visible_rect().encloses(passeio._grande.get_global_rect()))
	tecla(KEY_M, true)
	tecla(KEY_M, false)
	await _quadros_do_jogo()
	verificar("a tecla M fecha o mapa", not passeio._mapa.visible and passeio._mini.visible)
	await foto("cidade_minimapa_deitado")
	root.size = Vector2i(540, 960)
	await _quadros_do_jogo()


func _testar_highphone(passeio: Passeio) -> void:
	const ARQUIVO := "user://teste_highphone.cfg"
	DirAccess.remove_absolute(ARQUIVO)
	var antes := jogo.progresso
	var p := Progresso.new(ARQUIVO)
	p.marcos.partida = true
	jogo.progresso = p
	p.visitar()
	var tel := passeio.celular
	jogo.jogador.position = Passeio.CHEGADA
	await _quadros_do_jogo()
	verificar("o botão do Highphone fica na tela", passeio._botao_celular.visible and root.get_visible_rect().encloses(passeio._botao_celular.get_global_rect()))
	verificar("sem missão feita ninguém manda mensagem", p.mensagens_novas() == 0 and not passeio._novas.visible)
	tecla(KEY_C, true)
	tecla(KEY_C, false)
	await _quadros_do_jogo()
	verificar("a tecla C abre o Highphone e para o Bud", tel.visible and passeio.ocupado() and not passeio._acao.visible and not passeio._botao_celular.visible)
	passeio.abrir_mapa(true)
	verificar("com o Highphone na mão o mapa não abre", not passeio._mapa.visible)
	for app in range(1, Highphone.APPS.size() + 1):
		tel._ir(app)
		await _quadros_do_jogo()
		verificar("o aplicativo %s abre vazio, em jogo novo" % Highphone.APPS[app - 1].nome, tel.app == app and tel._pagina.get_child_count() == 2)
	p.amigo(0).feitas = 1
	p.amigo(1).aceita = true
	p.amigo(2).feitas = 1
	p.amigo(2).descansa = true
	verificar("só manda mensagem quem tem missão nova", p.mensagem_nova(0) and not p.mensagem_nova(1) and not p.mensagem_nova(2))
	verificar("a conversa traz só o que já foi dito", tel._baloes(p, 0).size() == 3 and tel._baloes(p, 1).size() == 2 and tel._baloes(p, 2).size() == 2)
	jogo.sons.tocados.erase("cel_brisa")
	tel.fechar()
	passeio._toca_em = 0.01
	await _quadros_do_jogo()
	verificar("a mensagem nova toca e aparece no botão", jogo.sons.tocados.get("cel_brisa", 0) == 1 and passeio._novas.visible and passeio._novas.text == "1")
	passeio.abrir_celular()
	tel._ir(Highphone.App.MENSAGENS)
	tel.conversa = 0
	p.ler_mensagens(0)
	tel._refazer()
	verificar("ler apaga o aviso", p.mensagens_novas() == 0)
	(tel._pagina.get_child(2) as Button).pressed.emit()
	verificar("responder aceita a missão", p.amigo(0).aceita and tel._pagina.get_child_count() == 2 and not p.aceitar_missao(0))
	tel.voltar()
	verificar("voltar sai da conversa para a lista", tel.app == Highphone.App.MENSAGENS and tel.conversa < 0)
	tel.voltar()
	tel.voltar()
	verificar("e do início para o bolso", not tel.visible and not passeio.ocupado())
	verificar("item bloqueado não entra", not p.personalizar("toque", 3) and not p.personalizar("fundo", 2) and not p.personalizar("toque", 99) and p.cidade.celular.toque == 0)
	verificar("item livre fica gravado", p.personalizar("toque", 2) and p.personalizar("fundo", 1) and Progresso.new(ARQUIVO).cidade.celular.toque == 2 and Progresso.new(ARQUIVO).cidade.celular.fundo == 1 and not Progresso.new(ARQUIVO).mensagem_nova(0))
	p.amigo(0).feitas = 4
	p.gravar()
	verificar("quem já fez as missões do vizinho recebe o toque dele", Progresso.new(ARQUIVO).cidade.celular.livres == ["toque_4"])
	p.cidade.celular.livres.append("toque_3")
	verificar("liberado, o item entra e continua depois de fechar o jogo", p.personalizar("toque", 3) and Progresso.new(ARQUIVO).cidade.celular.toque == 3)
	verificar("gravação estragada volta ao de fábrica", Highphone.conferir({ "toque": 5, "fundo": -1, "livres": [7], "lidas": { "tonho": "x" } }) == Highphone.conferir(null))
	jogo.progresso = antes
	DirAccess.remove_absolute(ARQUIVO)


func _testar_skate(passeio: Passeio) -> void:
	var j := jogo.jogador
	var p := jogo.progresso
	var anda := func() -> float:
		j.position = Vector3(-6, 0, 0)
		j.embalo = Vector2.ZERO
		tecla(KEY_D, true)
		await esperar(1.2)
		tecla(KEY_D, false)
		return j.position.x + 6.0
	var a_pe: float = await anda.call()
	tecla(KEY_Q, true)
	tecla(KEY_Q, false)
	await _quadros_do_jogo()
	verificar("a tecla Q sobe no skate", j.skate.visible)
	var ferrado: float = await anda.call()
	var solto := j.position.x
	await esperar(0.4)
	verificar("sem apertar nada o skate continua rolando", j.position.x > solto + 0.6)
	await foto("cidade_skate")
	p.cidade.skate = { "shape": 4, "eixos": 4, "rodas": 4 }
	passeio._montar_skate()
	var novo: float = await anda.call()
	print("      em 1,2 s: a pé %.1f, skate ferrado %.1f, skate completo %.1f" % [a_pe, ferrado, novo])
	verificar("até a tábua ferrada ganha de andar, e a completa ganha dela", ferrado > a_pe and novo > ferrado * 1.2)
	p.cidade.skate = { "shape": 0, "eixos": 0, "rodas": 0 }
	passeio._montar_skate()
	var botao := passeio._botao_skate.get_global_rect()
	verificar("o botão do skate não encosta no do dash", passeio._botao_skate.visible and not botao.intersects(passeio._esquiva.get_global_rect()))
	jogo.controle.soltar()
	var escala := Vector2(root.size) / root.get_visible_rect().size
	mouse(botao.get_center() * escala, true)
	mouse(botao.get_center() * escala, false)
	await _quadros_do_jogo()
	verificar("tocar no botão desce do skate", not j.skate.visible and not j.pulando)


func _testar_pesca(passeio: Passeio) -> void:
	var p := jogo.progresso
	var pe := passeio.pescaria
	var guardado := [p.ouro, p.cidade.duplicate(true)]
	jogo.jogador.position = Passeio.LAGO + Vector3(0, 0, -3.8)
	passeio.trocar_skate()
	await _quadros_do_jogo()
	verificar("na beira do lago aparece pescar", passeio._acao.visible and passeio._acao.text.begins_with("Pescar"))
	tecla(KEY_E, true)
	tecla(KEY_E, false)
	await _quadros_do_jogo()
	verificar("pescar abre a pescaria e desce do skate", pe.visible and passeio.ocupado() and not jogo.jogador.skate.visible)
	await apertar_espaco()
	verificar("o espaço lança a linha", pe.fase == Pescaria.Fase.ESPERA)
	await esperar(3.6)
	verificar("o peixe morde sozinho", pe.fase in [Pescaria.Fase.BRIGA, Pescaria.Fase.FIM])
	jogo.set_process(false)
	# Quem espera a hora certa ganha; quem só segura arrebenta; quem não puxa perde.
	var pescar := func(vara: int, qual: int, jeito: int) -> bool:
		p.cidade.vara = vara
		p.cidade.pescados = 0
		pe.fisgar(qual)
		var visto := []
		for i in 3000:
			if pe.fase != Pescaria.Fase.BRIGA:
				break
			visto.append(pe.brava)
			pe.segurando = [not visto[maxi(0, visto.size() - 16)], true, false][jeito]
			pe._idade += 1.0 / 60
			pe._brigar(1.0 / 60)
		return pe.pegou
	var conta := func(vara: int, qual: int, jeito: int) -> int: return range(30).filter(func(_i: int) -> bool: return pescar.call(vara, qual, jeito)).size()
	verificar("soltar na hora certa pega o peixe", conta.call(0, 0, 0) >= 28 and conta.call(1, 5, 0) >= 20 and conta.call(4, 8, 0) >= 28)
	verificar("só segurar arrebenta a linha com peixe forte", conta.call(0, 4, 1) <= 3 and conta.call(2, 8, 1) == 0)
	verificar("sem puxar o peixe escapa", conta.call(4, 0, 2) == 0)
	var soma := func(tempo: int, isca: int, vara: int) -> float:
		var c := Pescaria.chances(vara, isca, tempo)
		var raros := 0.0
		for i in c.size():
			raros += c[i] if Pescaria.PEIXES[i].raro > 0 else 0.0
		return raros / c.reduce(func(a: float, b: float) -> float: return a + b)
	print("      raros: tempo limpo %.0f%%, chuva %.0f%%, chuva com vaga-lume %.0f%%" % [soma.call(0, 0, 0) * 100, soma.call(1, 0, 0) * 100, soma.call(1, 2, 2) * 100])
	verificar("a chuva traz os raros e a isca boa mais ainda", soma.call(0, 0, 0) < 0.06 and soma.call(1, 0, 0) > 0.25 and soma.call(1, 2, 2) > soma.call(1, 0, 0) * 1.5)
	verificar("peixe grande pede vara e isca", Pescaria.chances(0, 0, 1)[5] == 0.0 and Pescaria.chances(1, 1, 1)[5] > 0.0 and Pescaria.chances(1, 2, 1)[8] == 0.0 and Pescaria.chances(2, 2, 1)[8] > 0.0)
	verificar("o dourado só vem na chuva", range(5).all(func(t: int) -> bool: return (Pescaria.chances(4, 2, t)[5] > 0.0) == (t == 1)))
	verificar("a carpa colorida só vem de noite", Pescaria.chances(4, 2, 0)[11] == 0.0 and Pescaria.chances(4, 2, 0, true)[11] > 0.0)
	verificar("os lendários existem e são os mais difíceis", Pescaria.chances(4, 2, 0)[12] > 0.0 and Pescaria.chances(4, 2, 1)[8] < Pescaria.chances(4, 2, 1)[5])
	var ordem := Pescaria.ORDEM.duplicate()
	ordem.sort()
	verificar("a coleção mostra todos os peixes uma vez", ordem == range(Pescaria.PEIXES.size()))
	p.cidade.peixes = {}
	p.cidade.pescados = 0
	p.cidade.raros = 0
	p.ouro = 0
	verificar("peixe comum vira ouro e o raro fica guardado", p.pegar_peixe(1) and not p.pegar_peixe(1) and p.pegar_peixe(6) and p.ouro == 12 and p.cidade.raros == 1)
	p.cidade.pescados = Pescaria.POR_PARTIDA
	pe.fase = Pescaria.Fase.PRONTO
	pe.lancar()
	verificar("o lago sossega até a próxima partida", pe.fase == Pescaria.Fase.PRONTO and not p.pode_pescar())
	p.cidade.skate = { "shape": 1, "eixos": 0, "rodas": 1 }
	p.cidade.raros = 2
	verificar("o Zé troca um raro pela peça mais atrasada, uma por partida", p.trocar_peixe() and p.cidade.skate.eixos == 1 and p.cidade.raros == 1 and not p.trocar_peixe())
	p.ouro = 75
	verificar("vara e isca se compram com ouro", p.cidade.vara == 4 and not p.comprar_vara())
	p.cidade.vara = 0
	verificar("a vara melhora e a minhoca se gasta", p.comprar_vara() and p.cidade.vara == 1 and p.comprar_iscas(1) and p.ouro == 0 and p.cidade.isca == 1)
	for i in Pescaria.ISCAS_POR_COMPRA:
		p.gastar_isca()
	verificar("sem minhoca volta para o miolo de pão", p.cidade.isca == 0 and p.cidade.iscas[1] == 0)
	jogo.set_process(true)
	passeio.largar()
	await _quadros_do_jogo()
	verificar("sair da pesca devolve o controle", not passeio.ocupado())
	p.ouro = guardado[0]
	p.cidade = guardado[1]


func _testar_skate_shop(passeio: Passeio) -> void:
	var p := jogo.progresso
	var guardado := [p.ouro, p.cidade.duplicate(true)]
	jogo.jogador.position = Passeio.LUGARES[Passeio.Quem.RALADO] + Vector3(0.3, 0, 1.6)
	await _quadros_do_jogo()
	verificar("o Ralado atende na frente da loja", passeio._acao.text.begins_with("Falar com Ralado"))
	p.ouro = 0
	verificar("sem ouro não sai peça", not p.comprar_peca("rodas"))
	p.ouro = 10000
	passeio.falar(Passeio.Quem.RALADO)
	_apertar_na_conversa("50")
	verificar("comprar troca a peça do skate na hora", p.parceria() == 1 and p.ouro == 9950 and jogo.jogador.skate.niveis == p.cidade.skate)
	verificar("peça melhor só para parceiro", not p.comprar_peca("shape") and p.falta_parceria("shape") == 1)
	var compras := 1
	while Skate.PECAS.any(func(q: String) -> bool: return p.comprar_peca(q)):
		compras += 1
	verificar("comprando sempre se chega ao skate completo", compras == 12 and p.parceria() == 12)
	verificar("a pintura muda e depois troca de graça", p.pintar_skate() and p.cidade.pintura == 1 and p.pintar_skate() and p.pintar_skate() and p.pintar_skate() and p.pintar_skate() and p.cidade.pintura == 0)
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(540, 960)]:
		root.size = tamanho
		for q: int in [Passeio.Quem.RALADO, Passeio.Quem.ZE]:
			passeio.falar(q)
			await _quadros_do_jogo()
			verificar("a conversa com lista cabe na tela (%s, %d)" % [tamanho, q], root.get_visible_rect().encloses(passeio._painel.get_global_rect()))
	passeio.calar()
	p.ouro = guardado[0]
	p.cidade = guardado[1]
	passeio._montar_skate()


func _testar_tempo_da_cidade(passeio: Passeio) -> void:
	var c := jogo.clima
	var vistos := {}
	var ouro := jogo.progresso.ouro
	c.hora = 0.0
	for i in 60:
		c.resta = 0.0
		verificar_calado("virou", c.passear(0.1))
		vistos[c.tipo] = true
	verificar("na cidade o tempo vira entre limpo, chuva, vento e sol", vistos.size() == 4 and not vistos.has(Clima.Tipo.MOEDAS) and jogo.progresso.ouro == ouro)
	c.tipo = Clima.Tipo.CHUVA
	passeio._virar_tempo()
	verificar("a chuva avisa dos peixes raros", "raros" in passeio._texto_aviso.text)


## Só aparece na lista se der errado.
func verificar_calado(nome: String, ok: bool) -> void:
	if not ok:
		verificar(nome, false)


func _testar_passeio() -> void:
	const ARQUIVO := "user://teste_progresso.cfg"
	DirAccess.remove_absolute(ARQUIVO)
	var p := Progresso.new(ARQUIVO)
	jogo.progresso = p
	var loja := jogo.tela.loja
	var passeio := jogo.passeio
	loja.abrir(p)
	verificar("antes da primeira partida não há passeio", not loja._passear.visible)
	p.fechar_partida(0, 5.0)
	loja.abrir(p)
	await esperar(0.5)
	await foto("loja_passear")
	loja._passear.pressed.emit()
	await esperar(1.0)
	verificar("passear abre a cidade sem horda nem armas", jogo.passeando and passeio.visible and not loja.visible and jogo.horda.total() == 0 and jogo.armas.is_empty() and jogo.itens.is_empty())
	verificar("na cidade o relógio não anda e não há pausa", jogo._tempo == 0.0 and not jogo.tela._margem.visible)
	await foto("cidade_chegada")
	var antes := jogo.jogador.position
	tecla(KEY_S, true)
	await esperar(0.5)
	tecla(KEY_S, false)
	verificar("dá para andar na cidade", jogo.jogador.position.z > antes.z + 1.0)
	var livres := true
	for i in passeio.vizinhos.size():
		var lugar := passeio.vizinhos[i].position
		var pe := Vector2(lugar.x, lugar.z)
		livres = livres and passeio.bairro.obstaculos.all(func(b: Rect2) -> bool: return not b.grow(0.6).has_point(pe))
		jogo.jogador.position = lugar
		await _quadros_do_jogo()
		livres = livres and jogo.jogador.plano().distance_to(pe) > 0.7
	verificar("os vizinhos têm lugar e ninguém passa por dentro deles", livres)

	await _testar_bairro(passeio)
	await _testar_amigos(passeio)
	await _testar_bar(passeio)
	p.cidade.pedido = { "flor": 0, "quantas": 2, "feito": false }
	p.cidade.troca = { "quer": 0, "da": 2, "feita": false }
	jogo.jogador.position = passeio.vizinhos[Passeio.Quem.CIDA].position + Vector3(0.3, 0, 1.6)
	await _quadros_do_jogo()
	verificar("perto aparece o botão de falar", passeio._acao.visible and passeio._acao.text.begins_with("Falar com Dona Cida"))
	await foto("cidade_cida")
	tecla(KEY_E, true)
	tecla(KEY_E, false)
	await _quadros_do_jogo()
	verificar("a tecla E abre a conversa e sem flor não se vende", passeio.falando == 0 and passeio._painel.visible and not p.atender())
	var parado := jogo.jogador.position
	tecla(KEY_S, true)
	await esperar(0.3)
	verificar("durante a conversa ninguém sai andando", jogo.jogador.position.distance_to(parado) < 0.3)
	tecla(KEY_S, false)
	p.guardar_flores(0, 1, 1)
	p.guardar_flores(0, 3, 4)
	passeio.falar(0)
	await _quadros_do_jogo()
	await foto("conversa_cida")
	var ouro := p.ouro
	_apertar_na_conversa("Vender")
	verificar("a freguesa paga e leva as flores mais simples", p.ouro == ouro + 75 and p.estoque[0] == 3 and p.quantas(0, 1) == 0 and p.quantas(0, 3) == 3 and p.cidade.pedido.feito)
	verificar("não se vende o mesmo pedido duas vezes", not p.atender())
	passeio.calar()
	jogo.jogador.position = Passeio.LUGARES[1] + Vector3(0.3, 0, 1.7)
	await esperar(0.5)
	await foto("cidade_ze")
	passeio.falar(1)
	await _quadros_do_jogo()
	await foto("conversa_ze")
	_apertar_na_conversa("Trocar")
	verificar("o caubói troca por flores de duas estrelas", p.estoque[0] == 1 and p.quantas(2, 2) == 2 and not p.trocar())
	passeio.calar()
	jogo.jogador.position = Passeio.LUGARES[2] + Vector3(0.3, 0, 1.7)
	await esperar(0.5)
	passeio.falar(2)
	await _quadros_do_jogo()
	await foto("conversa_caio")
	root.size = Vector2i(1280, 720)
	passeio.falar(2)
	await _quadros_do_jogo()
	await foto("conversa_deitada")
	var painel := passeio._painel.get_global_rect()
	verificar("deitado a conversa cabe na tela", root.get_visible_rect().encloses(painel))
	passeio.calar()
	await _quadros_do_jogo()
	await foto("cidade_deitada")
	root.size = Vector2i(540, 960)
	passeio.falar(2)
	await _quadros_do_jogo()
	# O arquivo arredonda o vermelho do olho; aqui interessa o resto.
	p.cidade.olho = 0.0
	_apertar_na_conversa("Aceitar")
	verificar("a aposta fica valendo", p.cidade.duelo == "valendo" and not p.aceitar_duelo())
	var lido := Progresso.new(ARQUIVO)
	verificar("os vizinhos lembram depois de fechar o jogo", lido.cidade == p.cidade)
	p.fechar_partida(0, 60.0)
	verificar("durar pouco perde a aposta sem cobrar nada", p.cidade.duelo == "perdeu" and p.ouro == ouro + 75)
	verificar("depois da partida há pedido e troca novos", p.cidade.pedido.is_empty() and p.cidade.troca.is_empty())
	p.visitar()
	p.aceitar_duelo()
	p.fechar_partida(0, 130.0)
	verificar("aguentar o tempo paga uma vez e aperta a próxima", p.receber_duelo() and not p.receber_duelo() and p.ouro == ouro + 155 and p.alvo_do_duelo() == 180)
	p.cidade.trocas = 3
	verificar("parceiro antigo ganha uma flor a mais", p.flores_do_ze() == 3)
	p.visitar()
	passeio.calar()
	jogo.jogador.position = Passeio.PORTA
	await _quadros_do_jogo()
	verificar("na porta aparece entrar", passeio._acao.text.begins_with("Entrar no dispensário") and passeio._acao.visible)
	passeio.agir()
	verificar("entrar leva de volta para a loja", loja.visible and not jogo.passeando and not passeio.visible and jogo.tela._margem.visible)
	await esperar(0.5)
	loja._sair()
	await esperar(1.0)
	verificar("abrir a porta começa a partida com horda", not jogo.passeando and jogo._tempo > 0.0 and jogo.horda.total() > 0 and jogo.armas.size() == 1)
	p.cidade.duelo = "valendo"
	jogo._tempo = 181.0
	jogo._cuidar_dos_eventos()
	verificar("na partida o jogo avisa que a aposta foi ganha", jogo._duelo_avisado)
	var velho := ConfigFile.new()
	velho.set_value("loja", "ouro", 10)
	velho.save(ARQUIVO)
	lido = Progresso.new(ARQUIVO)
	lido.visitar()
	verificar("progresso antigo entra na cidade", lido.cidade.pedido.quantas == 2 and lido.cidade.duelo == "")
	DirAccess.remove_absolute(ARQUIVO)
	jogo.progresso = Progresso.new()
	jogo.reiniciar()


## As doze missões de ponta a ponta, os segredos e o que volta do arquivo.
func _testar_bar(passeio: Passeio) -> void:
	jogo.set_process(false)
	var j := jogo.jogador
	var antes := j.position
	var um: Vizinho = passeio.vizinhos[0]
	var outro: Vizinho = passeio.moradores.values()[0]
	var lugares := [um.position, outro.position]
	j.position = Vector3(0, 0, -4)
	j.rotation.y = 0.0
	um.show()
	outro.show()
	um.position = j.position + Vector3(0, 0, 0.8)
	outro.position = j.position + Vector3(0, 0, -1.6)
	passeio._escolher_com_quem_falar()
	verificar("com dois ao alcance, fala com o mais perto", passeio._perto == 0)
	j.rotation.y = PI
	um.position = j.position + Vector3(0, 0, 1.0)
	outro.position = j.position + Vector3(0, 0, -1.0)
	passeio._escolher_com_quem_falar()
	verificar("à mesma distância, fala com quem está na frente", passeio._perto == Passeio.MORADORES)
	um.position = lugares[0]
	outro.position = lugares[1]
	j.position = antes
	var equipe := passeio.bar.equipe
	equipe.recomecar()
	equipe._vai_para = EquipeDoBar.DE_UM_LADO.y
	for i in 30:
		equipe._cuidar_do_barman(1.0 / 60)
		equipe.barman._tocador.advance(1.0 / 60)
	verificar("o Beto anda dando passos", equipe.barman._tocador.current_animation == "Walk" and equipe.barman._tocador.current_animation_position > 0.3)
	equipe._barman_espera = 9.0
	for i in 90:
		equipe._cuidar_do_barman(1.0 / 60)
	verificar("parado no balcão, o Beto não fica andando no lugar", equipe.barman._tocador.current_animation == "Idle")
	equipe.recomecar()
	jogo.set_process(true)
	# Um toque de verdade, que dura alguns quadros, levanta da mesa.
	passeio.bar.sentar(0)
	await _quadros_do_jogo()
	var onde: Vector2 = passeio._assento.get_global_rect().get_center() * (Vector2(root.size) / root.get_visible_rect().size)
	dedo(onde, true)
	await _quadros_do_jogo()
	dedo(onde, false)
	await _quadros_do_jogo()
	verificar("um toque em Levantar tira o Bud da mesa", not passeio.bar.sentado())
	passeio.bar.levantar()
	j.position = antes


func _testar_amigos(passeio: Passeio) -> void:
	const ARQUIVO := "user://teste_amigos.cfg"
	DirAccess.remove_absolute(ARQUIVO)
	var antes := jogo.progresso
	var p := Progresso.new(ARQUIVO)
	p.marcos.partida = true
	jogo.progresso = p
	p.visitar()
	jogo.set_process(false)
	jogo.jogador.direcao = Vector2.ZERO
	var andou := true
	var pagou := true
	for quem in Amigos.GENTE.size():
		var g := Amigos.GENTE[quem]
		for m: Dictionary in g.missoes:
			andou = andou and p.novidade_do_amigo(quem) and not p.entregar_missao(quem) and p.aceitar_missao(quem) and not p.aceitar_missao(quem) and not p.missao_pronta(quem)
			match m.tipo:
				"achar":
					for a in passeio._achados:
						if a.quem == quem:
							jogo.jogador.position = Vector3(a.no.position.x, 0, a.no.position.z)
							passeio._cuidar_dos_achados()
							passeio._cuidar_dos_achados()
				"recado":
					passeio.falar(m.alvo)
					andou = andou and passeio._na_vez.get("fala") == m.resposta
					passeio.falar(m.alvo)
					andou = andou and passeio._na_vez.is_empty()
				"flor":
					p.guardar_flores(m.flor, 1, m.quanto)
				"pastel":
					p.ouro += Progresso.PRECO_LANCHE
					p.comprar_lanche("pastel")
				"aguentar":
					p.fechar_partida(0, m.segundos - 1.0)
					andou = andou and not p.missao_pronta(quem)
					p.fechar_partida(0, m.segundos)
				"entrega":
					p.fechar_partida(0, 5.0, 0, 1)
					andou = andou and p.andamento(quem) == 1
					p.fechar_partida(0, 5.0, 0, m.quanto)
				_:
					for i in m.quanto:
						passeio.anotar(m.tipo)
			andou = andou and p.missao_pronta(quem) and p.novidade_do_amigo(quem)
			# Falar pode render um segredo: a conta do prêmio começa depois.
			passeio.falar(passeio.quem_e(quem))
			var tinha := [p.ouro, p.cidade.raras, p.predio.colheita]
			passeio._na_vez = {}
			passeio._mostrar()
			_apertar_na_conversa("Entregar")
			pagou = pagou and [p.ouro, p.cidade.raras, p.predio.colheita] == [tinha[0] + m.premio.get("ouro", 0), tinha[1] + m.premio.get("raras", 0), tinha[2] + m.premio.get("colheita", 0)] and not p.entregar_missao(quem)
			andou = andou and not p.aceitar_missao(quem)
			p.fechar_partida(0, 5.0)
			p.visitar()
	verificar("as missões dos amigos andam do começo ao fim", andou)
	verificar("o Tião dá o ímã, que puxa mais longe", p.ima() == 1 and Progresso.new(ARQUIVO).ima() == 1 and Principal.IMA_POR_NIVEL[1] > 1.0)
	verificar("cada missão paga o prêmio prometido uma vez só", pagou and p.estoque[0] == 0 and p.cidade.pastel == 0)
	var contou := true
	for quem in Amigos.GENTE.size():
		var a := p.amigo(quem)
		a.segredos = []
		for i in Amigos.GENTE[quem].segredos.size():
			var s: Dictionary = Amigos.GENTE[quem].segredos[i]
			a.segredos = range(i)
			if s.quando != "todos":
				a.segredos = range(Amigos.GENTE[quem].segredos.size()).filter(func(k: int) -> bool: return k != i)
				contou = contou and p.ouvir_segredo(quem, []).is_empty()
				a.feitas = s.desde - 1
				contou = contou and p.ouvir_segredo(quem, [s.quando]).is_empty()
				a.feitas = Amigos.GENTE[quem].missoes.size()
			contou = contou and p.ouvir_segredo(quem, [s.quando]) == s and p.ouvir_segredo(quem, [s.quando]).is_empty()
	verificar("os segredos só saem na hora certa e uma vez", contou)
	verificar("missões e segredos voltam do arquivo", Progresso.new(ARQUIVO).cidade.amigos == p.cidade.amigos)
	var torto := Amigos.conferir({ "tonho": { "feitas": 99, "aceita": true, "lidos": [0, 50, "x"], "conta": "muito" }, "lila": 3 })
	verificar("dado estragado não quebra os amigos", torto.tonho.feitas == 4 and not torto.tonho.aceita and torto.tonho.lidos == [0] and torto.lila == Amigos.novo() and torto.size() == Amigos.GENTE.size())
	# O painel mais cheio, com missão e todos os assuntos, em pé e deitado.
	var coube := true
	for tamanho: Vector2i in [Vector2i(540, 960), Vector2i(1280, 720)]:
		root.size = tamanho
		for quem in Amigos.GENTE.size():
			p.amigo(quem).feitas = mini(3, Amigos.GENTE[quem].missoes.size() - 1)
			p.amigo(quem).descansa = false
			passeio.falar(passeio.quem_e(quem))
			passeio._na_vez = {}
			passeio._mostrar()
			await _quadros_do_jogo()
			coube = coube and root.get_visible_rect().encloses(passeio._painel.get_global_rect())
	verificar("a conversa dos amigos cabe na tela", coube)
	root.size = Vector2i(540, 960)
	passeio.calar()
	passeio._aviso_falta = 0.0
	jogo.set_process(true)
	jogo.progresso = antes
	passeio.mostrar_ouro()
	DirAccess.remove_absolute(ARQUIVO)
	await _quadros_do_jogo()


func _quadros_do_jogo() -> void:
	for i in 4:
		await process_frame


func _apertar_na_conversa(texto: String) -> void:
	for b: Button in jogo.passeio._conversa.find_children("*", "Button", true, false):
		if b.text == texto and not b.disabled and not b.is_queued_for_deletion():
			b.pressed.emit()
			return


func _testar_ouro_visivel() -> void:
	jogo.reiniciar()
	for i in 6:
		jogo.horda.soltar_ouro(Vector2.from_angle(i) * 5.0, 1 + i % 2)
	await esperar(0.2)
	jogo.horda.soltar_ouro(Vector2.ZERO, 5)
	jogo.horda.soltar_ouro(Vector2(0.2, 0), 7)
	await esperar(0.15)
	var marcas: Marcas = jogo.tela.marcas
	verificar("o ouro pego aparece somado em cima do herói", marcas._idade_ganho < 1.0 and marcas._ganho == jogo.horda.ouro() and marcas._ganho >= 12)
	await foto("ouro")
	await esperar(1.6)
	verificar("o aviso de ouro some sozinho", marcas._idade_ganho >= 1.0 and jogo.tela._ficha_ouro.scale.is_equal_approx(Vector2.ONE))


func _testar_loja_na_pausa() -> void:
	jogo.progresso = Progresso.new()
	jogo.reiniciar()
	jogo.horda.soltar_ouro(Vector2.ZERO, 200)
	await esperar(0.5)
	var juntou: int = jogo.horda.ouro()
	jogo.pausar()
	jogo.tela._botao_da_loja.pressed.emit()
	verificar("a loja abre na pausa com o ouro da partida", jogo.tela.loja.visible and juntou >= 200 and jogo.progresso.ouro == juntou)
	await esperar(0.5)
	await foto("loja_na_pausa")
	jogo.tela.loja._tentar(jogo.progresso.comprar(Progresso.MELHORIAS[0]), "caixa", "vida")
	jogo.tela.loja._sair()
	verificar("fechar volta para a mesma partida", jogo.pausado and not jogo.tela.loja.visible and jogo.tela._pausa.visible and jogo.horda.ouro() == juntou)
	verificar("a compra vale na hora", jogo.vida_maxima() == 110.0 and jogo.vida > 100.0)
	jogo.encerrar()
	verificar("o ouro não conta duas vezes", jogo.progresso.ouro == juntou - 60)
	jogo.progresso = Progresso.new()
	jogo.reiniciar()


## O Android pode encerrar o jogo em segundo plano: abrir o arquivo de novo faz o
## papel do jogo reaberto, e `jogo.progresso` segue como quem só foi e voltou.
func _testar_fechar_no_meio() -> void:
	const ARQUIVO := "user://teste_progresso.cfg"
	DirAccess.remove_absolute(ARQUIVO)
	var p := Progresso.new(ARQUIVO)
	p.plantar(0, Progresso.Flor.CASA)
	jogo.progresso = p
	jogo.reiniciar()
	jogo.pausa_ao_sair = true
	jogo.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	verificar("sair antes de a partida andar não conta partida", not Progresso.new(ARQUIVO).ja_saiu())
	jogo.continuar()
	jogo.horda.soltar_ouro(Vector2.ZERO, 200)
	jogo.horda.soltar_gema(Vector2.ZERO, 5)
	await esperar(0.5)
	jogo._tempo = 30.0
	jogo.entregas.feitas = 2
	jogo.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	jogo.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var juntou: int = jogo.horda.ouro()
	var colheita := roundi(jogo.horda.experiencia() * Predio.PARTE_DA_COLHEITA + 2 * Predio.COLHEITA_POR_ENTREGA)
	verificar("ir para segundo plano não paga nada na hora", p.ouro == 0 and jogo.pausado)
	var salvo := FileAccess.get_file_as_string(ARQUIVO)
	var volta := Progresso.new(ARQUIVO)
	verificar("o ouro sobrevive ao fechamento", juntou >= 200 and volta.ouro == juntou)
	verificar("a colheita sobrevive ao fechamento", colheita > 0 and volta.predio.colheita == colheita)
	verificar("a planta cresce o tempo jogado", is_equal_approx(volta.vasos[0].falta, 30.0))
	volta = Progresso.new(ARQUIVO)
	verificar("abrir outra vez não conta de novo", volta.ouro == juntou and volta.predio.colheita == colheita and is_equal_approx(volta.vasos[0].falta, 30.0))
	# Daqui em diante o jogo não foi fechado: a pessoa voltou para a partida.
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	f.store_string(salvo)
	f.close()
	jogo._abrir_loja_na_pausa()
	verificar("a loja na pausa não repete o ouro anotado", Progresso.new(ARQUIVO).ouro == juntou)
	p.comprar(Progresso.MELHORIAS[0])
	jogo.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	volta = Progresso.new(ARQUIVO)
	verificar("fechar com a loja da pausa aberta guarda compra e troco", volta.nivel("vida") == 1 and volta.ouro == juntou - 60 and is_equal_approx(volta.vasos[0].falta, 30.0))
	await esperar(0.5)
	jogo.tela.loja._sair()
	jogo.continuar()
	jogo.horda.soltar_ouro(jogo.jogador.plano(), 50)
	await esperar(0.5)
	jogo.opcoes.assign([{}])
	jogo.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	juntou = jogo.horda.ouro()
	verificar("fechar na escolha de carta também guarda", juntou >= 250 and Progresso.new(ARQUIVO).ouro == juntou - 60)
	jogo.opcoes.clear()
	jogo.pausar()
	jogo.encerrar()
	jogo.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	volta = Progresso.new(ARQUIVO)
	verificar("ir, voltar e terminar conta uma vez só", p.ouro == juntou - 60 and volta.ouro == p.ouro and volta.predio.colheita == p.predio.colheita and is_equal_approx(volta.vasos[0].falta, p.vasos[0].falta))
	# O arquivo guarda o número com a última casa arredondada: comparar com folga.
	jogo.passear()
	jogo.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	verificar("sair no passeio não conta como partida", is_equal_approx(Progresso.new(ARQUIVO).vasos[0].falta, p.vasos[0].falta))
	jogo.pausa_ao_sair = false
	jogo.progresso = Progresso.new()
	jogo.reiniciar()
	DirAccess.remove_absolute(ARQUIVO)


func _testar_sons() -> void:
	# O mudo escolhido no jogo de verdade também vale aqui; não gravar por cima.
	jogo.sons._ligar(true)
	# Nem o volume salvo por quem joga: o pico é medido no de fábrica.
	for canal in Sons.CANAIS:
		jogo.sons.definir_volume(canal, Sons.DE_FABRICA)
	jogo.definir_teste(true)
	jogo.sons.tocados.clear()
	var pico := -200.0
	for i in 10:
		jogo.evoluir_armas()
	jogo.tiro_automatico = true
	var comeco := Time.get_ticks_msec()
	# Quem acerta quem depende da sorte, e em computador lento a partida anda devagar.
	var esperados: Array[String] = ["estilingue", "croc_1", "vento", "baforada", "plantar", "cuspe", "bastao", "pancada", "acerto", "triturar"]
	while Time.get_ticks_msec() - comeco < (4000 if jogo.sons.tocados.has_all(esperados) else 45000):
		jogo.jogador.position = Vector3.ZERO
		await process_frame
		pico = maxf(pico, AudioServer.get_bus_peak_volume_left_db(0, 0))
	jogo.tiro_automatico = false
	jogo.definir_teste(false)
	print("      pico com mil inimigos: %.1f dB; tocados: %s" % [pico, jogo.sons.tocados])
	for nome in esperados:
		verificar("som de %s toca" % nome, jogo.sons.tocados.get(nome, 0) > 0)
	verificar("a soma dos sons não estoura", pico > -40.0 and pico <= 0.0)

	var antes: int = jogo.sons.tocados.get("acerto", 0)
	for i in 500:
		jogo.sons.tocar("acerto")
	verificar("quinhentos golpes juntos não viram quinhentos sons", jogo.sons.tocados.acerto <= antes + 2)
	var usados := {}
	for arquivo in DirAccess.get_files_at("res://scripts"):
		if arquivo.ends_with(".gd"):
			var achados := RegEx.create_from_string("sons\\.tocar\\(\"(\\w+)\"").search_all(FileAccess.get_file_as_string("res://scripts/" + arquivo))
			for achado in achados:
				usados[achado.get_string(1)] = true
	verificar("todo som pedido no código existe", usados.size() > 20 and usados.keys().all(func(n: String) -> bool: return n in Sons.TABELA or (n.ends_with("_") and Sons.TABELA.keys().any(func(m: String) -> bool: return m.begins_with(n)))))
	verificar("todo som da tabela carrega", Sons.TABELA.keys().all(func(n: String) -> bool: return jogo.sons._sons[n] is AudioStream))

	var estava := jogo.sons.ligado
	var volumes: Dictionary = jogo.sons.volumes.duplicate()
	jogo.tela._botao_som.pressed.emit()
	verificar("o botão de som abre o menu", jogo.menu_som.visible)
	await foto("menu_som")
	jogo.menu_som._liga.pressed.emit()
	verificar("nele dá para calar tudo", jogo.sons.ligado != estava and AudioServer.is_bus_mute(0) == estava)
	jogo.menu_som._liga.pressed.emit()
	verificar("e voltar como estava", jogo.sons.ligado == estava)
	var separados := true
	for nome in Sons.CANAIS:
		var outros := Sons.CANAIS.filter(func(n: String) -> bool: return n != nome)
		var antes_deles := outros.map(func(n: String) -> float: return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(n)))
		jogo.sons.definir_volume(nome, 0.4)
		separados = separados and AudioServer.get_bus_volume_db(AudioServer.get_bus_index(nome)) < -5.0
		separados = separados and outros.map(func(n: String) -> float: return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(n))) == antes_deles
		jogo.sons.definir_volume(nome, volumes[nome])
	verificar("música, efeitos e passos têm cada um o seu volume", separados)
	jogo.menu_som.fechar()
	verificar("e o menu fecha", not jogo.menu_som.visible)
	var chuva := jogo.clima.chuvarada
	var fortes := []
	for aperto: float in [0.0, 1.0]:
		chuva.aperto = aperto
		for i in 60 * 4:
			chuva.chover(jogo.sons)
			chuva.aperto = aperto
			chuva._process(1.0 / 60)
		fortes.append(chuva.find_children("*", "AudioStreamPlayer", true, false).map(func(a: AudioStreamPlayer) -> float: return a.volume_db if a.playing else -80.0).max())
	verificar("a chuva tem fundo contínuo e aperta", chuva.tocando() and fortes[1] > fortes[0] + 3.0)
	for i in 60 * 5:
		chuva._process(1.0 / 60)
	verificar("parou a chuva, para o chiado", not chuva.tocando())


func _testar_armas_e_itens() -> void:
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.horda.definir_anel(4.0, 6.0)
	verificar("sem combo com uma arma só", Combos.que_completam(Isqueiro, []).is_empty())
	jogo.ganhar_arma(Isqueiro)
	jogo.ganhar_arma(Cachimbo)
	jogo.arma(Isqueiro)._resta = 0.0
	jogo.horda.definir_vida(100.0)
	jogo.horda.definir_alvo(0)
	jogo.horda.limpar()
	jogo.horda.cercar(Vector2.ZERO, 5.0, 24)
	_quadro()
	var n := _nuvem()
	n.lugar = jogo.horda.mais_proximo(Vector2.ZERO, 20.0)
	n.tosse = 0.0
	jogo.arma(Cachimbo).avancar(0.001)
	verificar("a fumaça deixa os inimigos lerdos, sem fogo", n.resta > 0.0 and jogo.horda.lentos() > 0 and jogo.horda.queimando() == 0)
	jogo.horda.atirar(n.lugar, Vector2(1, 0), 0.1, 1.0, 1.0, Principal.FOGO)
	jogo.arma(Cachimbo).avancar(0.001)
	verificar("fogo explode a nuvem e incendeia", n.resta <= 0.0 and jogo.horda.tiros() == 0 and jogo.horda.queimando() > 0)
	jogo.ganhar_arma(Ventilador)
	n = _nuvem()
	n.lugar = Vector2(0, 1)
	var vento := jogo.arma(Ventilador) as Ventilador
	vento._centro = Vector2.ZERO
	vento._direcao = Vector2(0, 1)
	vento._alcance = 5.0
	vento._meia_abertura = 1.0
	vento.rajada_numero += 1
	var raio_antes := n.raio
	jogo.arma(Cachimbo).avancar(0.001)
	verificar("o ventilador espalha a nuvem em três", n.raio > raio_antes and jogo.arma(Cachimbo)._nuvens.filter(func(q: Cachimbo.Nuvem) -> bool: return q.resta > 0.0).size() == 3)
	jogo.pegar_item(jogo.itens[0])
	jogo.ganhar_arma(Vaso)
	jogo.ganhar_arma(Bastao)
	jogo.ganhar_arma(Dichavador)
	for tipo in jogo.por_achar.duplicate():
		jogo.ganhar_arma(tipo)
	verificar("as dezesseis armas da rua ficam ativas juntas", jogo.armas.size() == 16 and jogo.por_achar.is_empty())

	var centro := jogo.jogador.plano()
	var antes := centro.distance_to(jogo.horda.mais_proximo(centro, 20.0))
	for i in jogo.arma(Ventilador).NIVEIS.size():
		jogo.arma(Ventilador).evoluir()
	jogo.arma(Ventilador)._espera = 0.0
	jogo.arma(Ventilador).avancar(0.001)
	for i in 20:
		jogo.horda.avancar(1.0 / 60.0, centro, Vector2(99, 99), 0.0)
	verificar("ventilador afasta a horda", centro.distance_to(jogo.horda.mais_proximo(centro, 20.0)) > antes + 0.5)

	jogo.vida = 50.0
	jogo.soltar_item(ItemChao.Tipo.COMIDA, centro)
	jogo._cuidar_dos_itens()
	verificar("comida cura", jogo.vida == 50.0 + Principal.CURA_COMIDA and jogo.itens_chao.is_empty())
	jogo.soltar_item(ItemChao.Tipo.BAU, centro)
	var niveis := 0
	for a in jogo.armas:
		niveis -= a.nivel
	jogo._cuidar_dos_itens()
	for a in jogo.armas:
		niveis += a.nivel
	verificar("baú evolui uma arma quando já tenho todas", niveis == 1)
	jogo.vida = 1.0
	jogo._protegido = 0.0
	jogo.morder(3)
	verificar("vida zerada termina o jogo", jogo.acabou and jogo.tela._fim.visible)
	jogo.set_process(true)
	await foto("fim")
	await esperar(0.7)
	tecla(KEY_ENTER, true)
	tecla(KEY_ENTER, false)
	await esperar(0.2)
	verificar("Enter recomeça do zero", not jogo.acabou and jogo.vida == Principal.VIDA_MAXIMA and jogo.armas.size() == 1 and not jogo.tela._fim.visible)

	jogo._pegar_tudo()
	for i in 2:
		jogo.evoluir_armas()
	for tipo in ItemChao.Tipo.values():
		jogo.soltar_item(tipo, Vector2(-3.0 + 3.0 * (tipo % 3), 3.2 + 2.6 * (tipo / 3)))
	verificar("todo item do chão tem desenho", ItemChao._figuras.size() == ItemChao.Tipo.size() and ItemChao._figuras.all(func(m: Mesh) -> bool: return m != null and m.get_surface_count() > 0))
	jogo.horda.definir_alvo(0)
	await jogar(6.0)
	await foto("armas")


## Se a janela perde o foco, o jogo solta os controles; quem usa o PC durante o
## teste causa isso, então o movimento é refeito em vez de contar como falha.
func _sem_perder_o_foco(perdeu: Array, movimento: Callable) -> void:
	for vez in 5:
		perdeu[0] = false
		jogo.reiniciar()
		var resultados: Dictionary = await movimento.call()
		if perdeu[0] and vez < 4:
			continue
		for nome: String in resultados:
			verificar(nome, resultados[nome])
		return


func _testar_dedo(centro: Vector2, escala: Vector2) -> Dictionary:
	var r := {}
	dedo(centro, true)
	await process_frame
	deslizar(centro + Vector2(60, 0) * escala)
	await esperar(0.6)
	r["deslizar o dedo para a direita anda para +X"] = jogo.jogador.position.x > 1.5 and absf(jogo.jogador.position.z) < 0.3
	r["o toque não dispara o tiro manual"] = not jogo.controle.atirando
	deslizar(centro)
	await esperar(0.1)
	r["voltar o dedo inverte a direção"] = jogo.controle.direcao.x < -0.9
	dedo(centro, false)
	await esperar(0.1)
	var parado: Vector3 = jogo.jogador.position
	await esperar(0.3)
	r["soltar para o personagem"] = jogo.jogador.position.is_equal_approx(parado)
	return r


func _testar_tecla(codigo: Key, rumo: Vector2) -> Dictionary:
	var antes: Vector2 = jogo.jogador.plano()
	tecla(codigo, true)
	await esperar(0.3)
	tecla(codigo, false)
	await esperar(0.1)
	var andou: Vector2 = jogo.jogador.plano() - antes
	return { "tecla %s anda para %s" % [OS.get_keycode_string(codigo), rumo]: andou.length() > 0.8 and andou.normalized().dot(rumo) > 0.99 }


func _abrir_o_jogo() -> void:
	# O mouse de quem usa o PC não pode interferir nos toques simulados.
	root.mouse_passthrough = true
	root.unfocusable = true
	jogo = load("res://cenas/principal.tscn").instantiate()
	root.add_child(jogo)
	await esperar(0.5)


func _testar_controles() -> void:
	var escala := Vector2(root.size) / root.get_visible_rect().size
	var centro := Vector2(270, 600) * escala
	var perdeu := [false]
	root.focus_exited.connect(func() -> void: perdeu[0] = true)
	await _sem_perder_o_foco(perdeu, _testar_dedo.bind(centro, escala))
	for par: Array in [[KEY_W, Vector2(0, -1)], [KEY_LEFT, Vector2(-1, 0)], [KEY_S, Vector2(0, 1)], [KEY_RIGHT, Vector2(1, 0)]]:
		await _sem_perder_o_foco(perdeu, _testar_tecla.bind(par[0], par[1]))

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


func _testar_cartas() -> void:
	var escala := Vector2(root.size) / root.get_visible_rect().size
	jogo.reiniciar()
	jogo.pegar_item(jogo.itens[0])
	jogo.horda.soltar_gema(jogo.jogador.plano(), Principal.experiencia_para_subir(1))
	var limite := Time.get_ticks_msec() + 25000
	while jogo.opcoes.is_empty() and Time.get_ticks_msec() < limite:
		await process_frame
	verificar("pegar gemas sobe de nível e oferece 3 cartões", jogo.opcoes.size() == 3 and jogo.nivel == 2)
	verificar("o placar já mostra o nível novo", "2" in jogo.tela._nivel.text)
	while not jogo.opcoes.any(func(o: Dictionary) -> bool: return o.titulo.begins_with("Estilingue")):
		jogo.opcoes = jogo._montar_opcoes()
	jogo.tela.oferecer(jogo.opcoes)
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
	jogo.por_achar.clear()
	for b in Principal.BONUS:
		jogo.bonus[b.chave] = Principal.BONUS_MAXIMO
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


func _testar_horda() -> void:
	var escala := Vector2(root.size) / root.get_visible_rect().size
	jogo.reiniciar()
	jogo._pegar_tudo()
	var base := Basis(Vector3.UP, 0.7)
	var ponta := Vector2(0.3, 0.9)
	var g := base * Vector3(ponta.x, 0, ponta.y)
	var c := Vector2(ponta.x * cos(0.7) + ponta.y * sin(0.7), -ponta.x * sin(0.7) + ponta.y * cos(0.7))
	verificar("fórmula de rotação usada no C++ igual à do Godot", Vector2(g.x, g.z).is_equal_approx(c))

	await jogar(9.0)
	verificar("inimigos aparecem", jogo.horda.total() > 10)
	verificar("folha derrota inimigos", jogo.abates() > 0)
	print("      derrotados em 10 s parado: %d" % jogo.abates())
	await foto("jogo")

	var pontas: Array[int] = []
	var tamanhos: Array[float] = []
	for n in Folha.NIVEIS.size():
		pontas.append(Folha.pontas(Folha.NIVEIS[n]).size())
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


func _fotografar_folha() -> void:
	jogo.reiniciar()
	jogo._pegar_tudo()
	for n in Folha.NIVEIS.size():
		jogo._folha().definir_nivel(n)
		await process_frame
		await foto("folha_%d" % n)


## A rodada completa. Para testar só uma parte: teste_parte.gd.
func _rodar() -> void:
	await _abrir_o_jogo()
	await _testar_controles()
	await _testar_cartas()
	await _testar_troca()
	_testar_bolador()
	await _testar_horda()
	_testar_heroi_e_cidade()
	_testar_animacoes()
	await _testar_dichavador()
	await _testar_poderes_e_fusoes()
	await _testar_eventos_novos()
	await _testar_jardinagem()
	await _testar_loja()
	_testar_especiais()
	await _testar_pausa()
	await _testar_novas_armas()
	await _testar_novos_inimigos()
	await _testar_cruzamento()
	await _testar_passeio()
	await _testar_ouro_visivel()
	await _testar_loja_na_pausa()
	await _testar_fechar_no_meio()
	await _testar_melhorias()
	await _testar_tesoura()
	_testar_jeitos()
	await _testar_socorro()
	await _testar_sons()
	await _testar_novidades()
	await _testar_armas_e_itens()
	await _fotografar_folha()
	print("%d falha(s)" % falhas)
	quit(1 if falhas else 0)


## O plano do Bolador: o que se marca, o que o progresso guarda e o que chega à horda.
func _testar_bolador() -> void:
	const ARQ := "user://teste_bolador.cfg"
	DirAccess.remove_absolute(ARQ)
	var p := Progresso.new(ARQ)
	for chave: String in ["tesoura", "vaso", "regador", "trepadeira", "cachimbo"]:
		p.planejar(chave)
	verificar("o plano leva cinco poderes e recusa o sexto", p.cidade.celular.plano.size() == Bolador.CABEM and not p.planejar("folha"))
	verificar("o plano continua depois de fechar o jogo", Progresso.new(ARQ).cidade.celular.plano == p.cidade.celular.plano)
	verificar("plano estragado é limpo", Bolador.conferir(["vaso", "vaso", 3, "nada", "folha"]) == ["vaso", "folha"])
	verificar("os combos do plano aparecem", Bolador.combos(p.cidade.celular.plano, Estilingue).any(func(c: Dictionary) -> bool: return c.nome == "Vaso regado"))
	verificar("todo combo tem a sua explicação", Combos.lista().all(func(c: Dictionary) -> bool: return Bolador.EFEITOS.has(c.nome)))
	jogo.progresso = p
	jogo.reiniciar()
	jogo.set_process(false)
	jogo.ganhar_arma(Vaso)
	verificar("o que já veio sai da lista do que falta", jogo._falta_do_plano().size() == 4 and Vaso not in jogo._falta_do_plano())
	var saiu: Array[int] = [0, 0]
	for vez in 2:
		for i in 20000:
			var cartas: Array[Dictionary] = []
			for k in 19:
				cartas.append({ "plano": k == 0 })
			Bolador.embaralhar(cartas, [1.0, 1.3][vez])
			saiu[vez] += int(cartas.slice(0, 3).any(func(c: Dictionary) -> bool: return c.plano))
	verificar("o aplicativo ajuda pouco: %d e %d em 20 mil" % saiu, saiu[1] > saiu[0] * 1.12 and saiu[1] < saiu[0] * 1.4)
	jogo.set_process(true)
	DirAccess.remove_absolute(ARQ)
