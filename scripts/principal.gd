extends Node3D

const CAPACIDADE := 4000
const HORDA_INICIAL := 12
const HORDA_MAXIMA := 260
const CAMERA_BASE := Vector3(0, 17.3, 10)
const SEGUNDOS_AQUECENDO := 3.0
const SEGUNDOS_MEDINDO := 8.0
const FRASES: Array[String] = [
	"A larica contra-atacou.",
	"Cinco pontas. O salgadinho sentiu.",
	"O pacote está abrindo sozinho.",
	"Sete pontas. Corre, nacho!",
]

var jogador := Jogador.new()
var folha := Folha.new()
var controle := ControleToque.new()
var tela := Tela.new()
var camera := Camera3D.new()
var medidor := Medidor.new()
var horda: Horda
var modo_teste := false
var quantidade_teste := 1000
var medindo := false
var resultados: Array[Dictionary] = []

var _tempo := 0.0
var _zoom := 1.0
var _proximo_texto := 0.0
var _aviso_ate := 0.0
var _ultimo_quadro := 0
var _abates_base := 0


func _ready() -> void:
	add_child(Mapa.new())
	jogador.limite = Mapa.MEIA_ARENA
	add_child(jogador)
	add_child(folha)
	add_child(controle)
	add_child(tela)
	camera.fov = 50
	camera.far = 160
	camera.current = true
	add_child(camera)
	_criar_horda()
	tela.teste_pedido.connect(definir_teste)
	tela.quantidade_pedida.connect(definir_quantidade)
	tela.nivel_pedido.connect(func() -> void: _definir_nivel((folha.nivel + 1) % Folha.NIVEIS.size()))
	tela.medicao_pedida.connect(medir_tudo)
	reiniciar()
	if "--medir" in OS.get_cmdline_user_args():
		definir_teste(true)
		await medir_tudo()
		get_tree().quit()


func _criar_horda() -> void:
	var material := Malha.material(1.0)
	var multis: Array[MultiMesh] = []
	for malha in Salgadinhos.malhas():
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
		multis.append(multi)
	horda = Horda.new()
	horda.configurar(multis, CAPACIDADE, Mapa.MEIA_ARENA)


func reiniciar() -> void:
	_tempo = 0.0
	jogador.position = Vector3.ZERO
	controle.soltar()
	horda.definir_alvo(0)
	horda.definir_anel(14.0, 18.0)
	_abates_base = horda.abates()
	_definir_nivel(0)
	medidor.zerar()



func abates() -> int:
	return horda.abates() - _abates_base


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
		definir_quantidade(quantidade_teste)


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
	_definir_nivel(Folha.NIVEIS.size() - 1)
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
	_avisar("\n".join(linhas), 60.0)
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
	dt = minf(dt, 0.05)
	_tempo += dt

	jogador.direcao = controle.direcao
	jogador.avancar(dt)
	folha.avancar(dt, jogador.position)
	if not modo_teste:
		horda.definir_alvo(mini(HORDA_MAXIMA, HORDA_INICIAL + int(_tempo * 1.6)))
	var j := Vector2(jogador.position.x, jogador.position.z)
	var f := Vector2(folha.position.x, folha.position.z)
	if horda.avancar(dt, j, f, folha.rotation.y) > 0:
		jogador.mordido()
	if not primeiro:
		medidor.registrar(quadro_ms, horda.tempo_usec() / 1000.0)
	if not modo_teste:
		var n := Folha.nivel_para(abates())
		if n > folha.nivel:
			_definir_nivel(n)
			_avisar(FRASES[n - 1], 2.5)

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
	var pontas: int = Folha.NIVEIS[folha.nivel].pontas
	tela.placar("Derrotados: %d   Folha: %d pontas" % [abates(), pontas])
	if not modo_teste:
		tela.numeros("FPS: %d" % Engine.get_frames_per_second())
		return
	var r := medidor.resumo()
	tela.numeros("Inimigos: %d%s\nFPS médio: %.0f   1%% piores: %.0f\nPior quadro: %.1f ms   C++: %.2f ms" % [horda.total(), "   (medindo...)" if medindo else "", r.fps, r.fps_1pc, r.pior_ms, r.cpp_ms])


func _definir_nivel(n: int) -> void:
	folha.definir_nivel(n)
	horda.definir_folha(Folha.pontas(n), Folha.meia_largura(n), Folha.NIVEIS[n].dano)


func _avisar(texto: String, segundos: float) -> void:
	tela.avisar(texto)
	_aviso_ate = Time.get_ticks_msec() / 1000.0 + segundos


static func _raio_multidao(n: int) -> float:
	return sqrt(n * 0.36 / PI) + 3.0
