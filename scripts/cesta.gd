class_name Cesta
extends Control
## O basquete da quadra: cinco bolas, de onde o jogador quiser. Anda pela quadra,
## segura para carregar a força e solta na faixa verde. De mais longe vale mais. A bola voa de verdade: bate no aro, na tabela
## e no chão, e às vezes cai de sorte.

enum Fase { MIRA, VOO, FIM }

const QUADRA := Vector3(30, 0, 50)
const BOLA := Vector3(30, 0, 51.2)
const ARO := Vector3(30, 2.3, 46.45)
const RAIO_DO_ARO := 0.42
## Frente da tabela e onde ela começa e acaba.
const TABELA_Z := 45.9
const TABELA := Rect2(29.05, 2.1, 1.9, 1.25)
## Por onde o Bud anda durante o jogo.
const CHAO := Rect2(26.2, 47.9, 7.6, 5.9)
const BOLAS := 5
## Até aqui, do aro, vale 1; dali à linha de três vale 2; depois da última linha vale 4.
const PERTO := 2.4
const LONGE := 6.2
const GRAVIDADE := 12.0
const SOBE_EM := 0.95
const OURO_POR_PONTO := 1

var fase := Fase.MIRA
var segurando := false
var forca := 0.0
var arremesso := 0
## Quanto vale a bola que está no ar.
var valor := 0
var _dedo := -1
var _botao := BotaoEsquiva.new()
var pontos := 0
var seguidas := 0
var acertou := false
var passeio: Passeio
var _carga := 0.0
var _bola := MeshInstance3D.new()
var _vai := Vector3.ZERO
var _voando_ha := 0.0
var _espera := 0.0
var _toque := 0.0
var _titulo := Label.new()
var _ordem := Label.new()
var _quadro := PanelContainer.new()
var _botoes := HBoxContainer.new()
var _de_novo: Button


func _init(dono: Passeio) -> void:
	passeio = dono
	theme = passeio.jogo.tela._tema
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# O toque passa: quem anda com o dedo é o Controle.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	_botao.icone = preload("res://icones/bola_basquete.svg")
	add_child(_botao)
	_quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("24183a", 0.92), Color("7a5cb5"), 3, 18, 10))
	_quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_quadro)
	var coluna := VBoxContainer.new()
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_theme_constant_override("separation", 0)
	_quadro.add_child(coluna)
	for par: Array in [[_titulo, 28, Tela.OURO], [_ordem, 20, Color.WHITE]]:
		Tela._texto(par[0], par[1])
		par[0].add_theme_color_override("font_color", par[2])
		par[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coluna.add_child(par[0])
	_botoes.add_theme_constant_override("separation", 10)
	add_child(_botoes)
	var sair := Loja._botao("Sair", terminar)
	_de_novo = Loja._botao("De novo" if OS.has_feature("mobile") else "De novo  [Espaço]", comecar)
	Passeio._verde(_de_novo)
	for b: Button in [sair, _de_novo]:
		b.custom_minimum_size.y = 72
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_botoes.add_child(b)
	_bola.mesh = Bola.desenhar_basquete()
	_bola.material_override = Malha.material()
	_bola.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bola.hide()
	passeio.add_child(_bola)


static func vale_tres(p: Vector3) -> bool:
	return pow((p.x - QUADRA.x) / 3.2, 2) + pow((p.z - QUADRA.z + 3.0) / 4.4, 2) > 1.0


static func distancia(p: Vector3) -> float:
	return Vector2(p.x - ARO.x, p.z - ARO.z).length()


static func vale(p: Vector3) -> int:
	var longe := distancia(p)
	return 4 if longe > LONGE else 3 if vale_tres(p) else 1 if longe < PERTO else 2


## Onde fica o meio da faixa verde e metade da largura dela: de longe, mais
## força e menos folga.
static func faixa(de_onde: Vector3) -> Vector2:
	var longe := distancia(de_onde)
	return Vector2(0.34 + 0.062 * longe, 0.1 - 0.0075 * longe)


## Só segurando a bola para arremessar é que os pés ficam plantados.
func andando() -> bool:
	return visible and fase != Fase.FIM and not segurando


func cercar() -> void:
	var j := passeio.jogo.jogador
	j.position.x = clampf(j.position.x, CHAO.position.x, CHAO.end.x)
	j.position.z = clampf(j.position.z, CHAO.position.y, CHAO.end.y)


func comecar() -> void:
	arremesso = 0
	pontos = 0
	seguidas = 0
	passeio.quicada.hide()
	_bola.show()
	show()
	_preparar()


func terminar() -> void:
	segurando = false
	_dedo = -1
	hide()
	_bola.hide()
	if passeio.quicada != null:
		passeio.quicada.show()
		passeio.quicada.voltar()


func _preparar() -> void:
	fase = Fase.MIRA
	segurando = false
	forca = 0.0
	_carga = 0.0
	cercar()
	_escrever()


func _virar_para_o_aro(dt: float) -> void:
	var j := passeio.jogo.jogador
	j.rotation.y = lerp_angle(j.rotation.y, atan2(ARO.x - j.position.x, ARO.z - j.position.z), 1.0 - exp(-12.0 * dt))


func soltar_bola() -> void:
	segurando = false
	var alvo := faixa(passeio.jogo.jogador.position)
	valor = vale(passeio.jogo.jogador.position)
	var erro := forca - alvo.x
	# Na faixa verde é cesta limpa; fora dela, o quanto errou vira força a mais ou a menos.
	erro = 0.0 if absf(erro) <= alvo.y else erro - signf(erro) * alvo.y * 0.6
	var de := _mao()
	var reta := Vector2(ARO.x - de.x, ARO.z - de.z)
	var tempo := 0.8 + 0.06 * reta.length()
	var k := 1.0 + erro * 0.75
	_vai = Vector3(reta.x / tempo, (ARO.y - de.y + 0.5 * GRAVIDADE * tempo * tempo) / tempo, reta.y / tempo) * k
	_bola.position = de
	_voando_ha = 0.0
	_espera = 0.0
	acertou = false
	fase = Fase.VOO
	passeio.jogo.sons.tocar("esquiva", 1.4, -6.0)
	_escrever()


func _mao() -> Vector3:
	var j := passeio.jogo.jogador
	return j.position + Vector3(0, 1.75, 0) + (ARO - j.position).normalized() * Vector3(0.35, 0, 0.35)


## Voo em passos curtos, para a bola não atravessar o aro nem a tabela.
func _voar(dt: float) -> void:
	var passos := maxi(1, ceili(dt * 240.0))
	var h := dt / passos
	for i in passos:
		_vai.y -= GRAVIDADE * h
		var antes := _bola.position
		var p := antes + _vai * h
		if p.y < Bola.RAIO and _vai.y < 0.0:
			p.y = Bola.RAIO
			_bater("quique", -_vai.y)
			_vai = Vector3(_vai.x * 0.8, -_vai.y * 0.68, _vai.z * 0.8)
		var na_tabela := p.x > TABELA.position.x - 0.1 and p.x < TABELA.end.x + 0.1 and p.y > TABELA.position.y - 0.1 and p.y < TABELA.end.y + 0.1
		if na_tabela and p.z < TABELA_Z + Bola.RAIO and antes.z >= TABELA_Z + Bola.RAIO - 0.001 and _vai.z < 0.0:
			p.z = TABELA_Z + Bola.RAIO
			_bater("pouso", -_vai.z)
			_vai.z *= -0.55
		if not acertou:
			var plano := Vector2(p.x - ARO.x, p.z - ARO.z)
			var no_aro := ARO + (Vector3(plano.x, 0, plano.y).normalized() if plano.length() > 0.001 else Vector3.RIGHT) * RAIO_DO_ARO
			var entre := p - no_aro
			if entre.length() < Bola.RAIO * 0.85 + 0.03:
				var fora := entre.normalized()
				p = no_aro + fora * (Bola.RAIO * 0.85 + 0.03)
				var bate := _vai.dot(fora)
				if bate < 0.0:
					_bater("aro", -bate)
					_vai -= fora * bate * 1.5
			if antes.y >= ARO.y and p.y < ARO.y and plano.length() < RAIO_DO_ARO - 0.05:
				_marcar()
		_bola.position = p
	_bola.rotate(Vector3(_vai.z, 0, -_vai.x).normalized() if absf(_vai.x) + absf(_vai.z) > 0.01 else Vector3.RIGHT, -5.0 * dt)


func _bater(som: String, forte: float) -> void:
	if forte > 0.7:
		passeio.jogo.sons.tocar(som, 1.0, clampf(-14.0 + forte * 2.0, -14.0, 0.0))


func _marcar() -> void:
	acertou = true
	seguidas += 1
	pontos += valor
	# A rede segura a bola e a deixa cair reta.
	_vai = Vector3(_vai.x * 0.15, _vai.y * 0.45, _vai.z * 0.15)
	passeio.jogo.sons.tocar("cesta", 1.0 + 0.05 * seguidas)
	passeio.jogo.fagulhas.estourar(ARO, 14 + 4 * seguidas, Fagulhas.FESTA, 3.2, 0.13, 0.6)
	_escrever()


func _acabar() -> void:
	fase = Fase.FIM
	var p := passeio.jogo.progresso
	var recorde: bool = pontos > p.cidade.recorde_cesta
	var ganho := p.fechar_basquete(pontos, pontos * OURO_POR_PONTO)
	passeio._ouro.text = str(p.ouro)
	_escrever()
	_titulo.text = "%d pontos%s" % [pontos, ": recorde!" if recorde else ""]
	_ordem.text = ("Valeu %d de ouro." % ganho if ganho > 0 else "Seu recorde: %d." % p.cidade.recorde_cesta)
	if recorde:
		passeio.jogo.festejar(24)
		passeio.jogo.sons.tocar("achou")


func _escrever() -> void:
	_de_novo.visible = fase == Fase.FIM
	_titulo.text = "Bola %d de %d   ·   %d pontos" % [arremesso + 1, BOLAS, pontos]
	match fase:
		Fase.MIRA:
			var n := vale(passeio.jogo.jogador.position)
			_ordem.text = "Daqui vale %d. %s" % [n, "Ande e segure a bola" if OS.has_feature("mobile") else "Ande e segure  [Espaço]"]
			_ordem.add_theme_color_override("font_color", [Color.WHITE, Color.WHITE, Color("8fd3ff"), Tela.VERDE, Tela.OURO][n])
		Fase.VOO:
			_ordem.text = "Vai, vai, vai!" if not acertou else "Cesta! +%d" % valor if seguidas < 2 else "+%d   ·   %d seguidas!" % [valor, seguidas]


func _input(evento: InputEvent) -> void:
	if not visible:
		return
	# O botão tem dedo próprio: o outro continua andando.
	if evento is InputEventScreenTouch:
		if evento.pressed and _dedo < 0 and _botao.visible and _botao.get_global_rect().has_point(evento.position):
			_dedo = evento.index
			_apertar(true)
			get_viewport().set_input_as_handled()
		elif not evento.pressed and evento.index == _dedo:
			_dedo = -1
			_apertar(false)
			get_viewport().set_input_as_handled()
		return
	if evento is InputEventScreenDrag:
		if evento.index == _dedo:
			get_viewport().set_input_as_handled()
		return
	# Soltar o mouse em cima de um botão também arremessa.
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT and not evento.pressed and segurando and _dedo < 0 and not Controle._veio_do_toque(evento):
		_apertar(false)
		return
	if not evento is InputEventKey or evento.physical_keycode != KEY_SPACE:
		return
	get_viewport().set_input_as_handled()
	if not evento.echo:
		_apertar(evento.pressed)


func _unhandled_input(evento: InputEvent) -> void:
	if visible and fase != Fase.FIM and evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT and evento.pressed and not Controle._veio_do_toque(evento):
		_apertar(true)


func _apertar(sim: bool) -> void:
	if fase == Fase.FIM:
		if sim:
			comecar()
	elif fase == Fase.MIRA:
		if sim:
			_carga = 0.0
			forca = 0.0
			segurando = true
		elif segurando:
			soltar_bola()


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_APPLICATION_FOCUS_OUT or aviso == NOTIFICATION_APPLICATION_PAUSED:
		segurando = false
		_dedo = -1


func avancar(dt: float) -> void:
	if not visible:
		return
	match fase:
		Fase.MIRA:
			if segurando:
				_virar_para_o_aro(dt)
				_carga += dt / SOBE_EM
				forca = pingpong(_carga, 1.0)
				_bola.position = _mao()
			else:
				if passeio.jogo.jogador.direcao == Vector2.ZERO:
					_virar_para_o_aro(dt)
				_quicar(dt)
				_escrever()
		Fase.VOO:
			_voar(dt)
			_voando_ha += dt
			if _bola.position.y < 0.5 and _voando_ha > 0.5:
				_espera += dt
			if _espera > 0.7 or _voando_ha > 4.0:
				if not acertou:
					seguidas = 0
				if arremesso + 1 < BOLAS:
					arremesso += 1
					_preparar()
				else:
					_acabar()
	_arrumar()
	queue_redraw()


## Esperando a vez, o Bud bate a bola no chão.
func _quicar(dt: float) -> void:
	var antes := _toque
	_toque = fmod(_toque + dt * 1.7, 1.0)
	if _toque < antes:
		passeio.jogo.sons.tocar("quique", 1.0, -8.0)
	var j := passeio.jogo.jogador
	_bola.position = j.position + j.basis.orthonormalized() * Vector3(-0.55, 0, 0.35) + Vector3(0, Bola.RAIO + 0.75 * sin(_toque * PI), 0)


func _arrumar() -> void:
	var largo := minf(size.x - 28.0, 540.0)
	_quadro.size = Vector2(minf(largo, 440.0), 0)
	_quadro.position = Vector2((size.x - _quadro.size.x) * 0.5, passeio._margem.get_theme_constant("margin_top") + 64.0)
	_botoes.size = Vector2(largo if fase == Fase.FIM else 130.0, 72)
	_botoes.position = Vector2((size.x - _botoes.size.x) * 0.5 if fase == Fase.FIM else 14.0, size.y - 90.0)
	_botao.visible = OS.has_feature("mobile") and fase != Fase.FIM
	_botao.size = Vector2.ONE * BotaoEsquiva.LADO
	_botao.position = size - Vector2(14.0 + BotaoEsquiva.LADO, 170.0 + BotaoEsquiva.LADO)


func _draw() -> void:
	if fase != Fase.MIRA:
		return
	var largo := minf(size.x - 60.0, 480.0)
	var r := Rect2((size.x - largo) * 0.5, size.y - 146.0, largo, 34)
	draw_style_box(Tela.caixa(Color("1b1230"), Color("7a5cb5"), 3, 14), r.grow(4))
	var alvo := faixa(passeio.jogo.jogador.position)
	draw_style_box(Tela.caixa(Color("3f9e3b"), Tela.VERDE, 2, 8), Rect2(r.position + Vector2((alvo.x - alvo.y) * largo, 0), Vector2(alvo.y * 2.0 * largo, r.size.y)))
	var x := r.position.x + forca * largo
	draw_rect(Rect2(x - 4, r.position.y - 7, 8, r.size.y + 14), Tela.ESCURO)
	draw_rect(Rect2(x - 2.5, r.position.y - 5, 5, r.size.y + 10), Color.WHITE)
