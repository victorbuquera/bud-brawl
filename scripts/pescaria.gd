class_name Pescaria
extends Control
## Pesca no lago: lança, espera a fisgada, segura para puxar e solta quando o
## peixe briga. Vara, isca e tempo mudam o que vem.

enum Fase { PRONTO, ESPERA, BRIGA, FIM }

## `tempo` é a chance em cada Clima.Tipo: nada, chuva, ventania, moedas, sol.
## `raro`: 0 comum, 1 raro, 2 lendário. O progresso guarda a posição nesta
## lista: peixe novo entra sempre no fim.
const PEIXES: Array[Dictionary] = [
	{ "nome": "Lambari", "raro": 0, "forca": 0, "isca": 0, "ouro": 4, "cor": "c9d6de", "tempo": [10.0, 4.0, 5.0, 0.0, 8.0] },
	{ "nome": "Tilápia", "raro": 0, "forca": 0, "isca": 0, "ouro": 6, "cor": "8fa3b8", "tempo": [7.0, 3.0, 2.0, 0.0, 9.0] },
	{ "nome": "Bagre", "raro": 0, "forca": 1, "isca": 0, "ouro": 8, "cor": "7a6a5a", "tempo": [5.0, 8.0, 3.0, 0.0, 0.0] },
	{ "nome": "Traíra", "raro": 0, "forca": 1, "isca": 1, "ouro": 11, "cor": "8a7a3a", "tempo": [6.0, 2.0, 10.0, 0.0, 2.0] },
	{ "nome": "Tucunaré", "raro": 0, "forca": 2, "isca": 1, "ouro": 15, "cor": "e0b83a", "tempo": [3.0, 1.0, 2.0, 0.0, 10.0] },
	{ "nome": "Dourado", "raro": 1, "forca": 3, "isca": 1, "ouro": 0, "cor": "ffb52e", "tempo": [0.0, 6.0, 0.0, 0.0, 0.0], "dica": "Só na chuva." },
	{ "nome": "Carpa Kush", "raro": 1, "forca": 1, "isca": 0, "ouro": 0, "cor": "7ed957", "tempo": [0.6, 8.0, 0.6, 0.0, 0.4] },
	{ "nome": "Bagre Chapado", "raro": 1, "forca": 2, "isca": 1, "ouro": 0, "cor": "a86bff", "tempo": [0.4, 7.0, 0.6, 0.0, 0.2] },
	{ "nome": "Pirarucu Ancião", "raro": 2, "forca": 4, "isca": 2, "ouro": 0, "cor": "ff5d73", "tempo": [0.2, 2.5, 0.3, 0.0, 0.2] },
	{ "nome": "Carpa", "raro": 0, "forca": 1, "isca": 0, "ouro": 9, "cor": "c98a4a", "tempo": [6.0, 3.0, 3.0, 0.0, 4.0] },
	{ "nome": "Piau", "raro": 0, "forca": 0, "isca": 0, "ouro": 7, "cor": "b9b36a", "tempo": [6.0, 2.0, 6.0, 0.0, 5.0] },
	{ "nome": "Carpa Colorida", "raro": 1, "forca": 2, "isca": 1, "ouro": 0, "cor": "fff1e0", "tempo": [5.0, 5.0, 5.0, 0.0, 5.0], "noite": true, "dica": "Só de noite." },
	{ "nome": "Tilápia Gigante", "raro": 2, "forca": 4, "isca": 2, "ouro": 0, "cor": "7fb0c9", "tempo": [0.4, 0.4, 0.4, 0.0, 0.4], "dica": "Todo mundo jura que existe. Ninguém tem foto." },
]
## O que o ímã do Tião tira do fundo, na ordem em que vem. Não brigam: enroscam.
const METAIS: Array[Dictionary] = [
	{ "nome": "Ferradura", "forca": 0, "conta": "Dizem que dá sorte. Para o cavalo, não deu." },
	{ "nome": "Panela velha", "forca": 1, "conta": "Ainda tem feijão. Melhor não mexer." },
	{ "nome": "Placa do ônibus 420", "forca": 1, "conta": "O Seu Tonho procura isto faz anos." },
]
## Como aparecem na coleção: comuns, raros e lendários.
const ORDEM: Array[int] = [0, 1, 3, 9, 2, 10, 4, 5, 6, 7, 11, 8, 12]
const RARIDADES: Array[String] = ["", "Raro", "Lendário"]
## Quem mora no aquário dá isto para sempre: comum dá pouco, raro dá mais.
const BONUS: Array[Dictionary] = [
	{ "chave": "vida", "quanto": 2.0, "texto": "+2 de vida" },
	{ "chave": "entrega", "quanto": 0.03, "texto": "+3% de ouro por entrega" },
	{ "chave": "vida", "quanto": 3.0, "texto": "+3 de vida" },
	{ "chave": "dano", "quanto": 0.01, "texto": "+1% de dano" },
	{ "chave": "passo", "quanto": 0.01, "texto": "Anda 1% mais rápido" },
	{ "chave": "entrega", "quanto": 0.1, "texto": "+10% de ouro por entrega" },
	{ "chave": "estufa", "quanto": 0.1, "texto": "Estufa 10% mais rápida" },
	{ "chave": "esquiva", "quanto": 0.06, "texto": "Dash recarrega 6% antes" },
	{ "chave": "dano", "quanto": 0.06, "texto": "+6% de dano" },
	{ "chave": "estufa", "quanto": 0.02, "texto": "Estufa 2% mais rápida" },
	{ "chave": "entrega", "quanto": 0.02, "texto": "+2% de ouro por entrega" },
	{ "chave": "passo", "quanto": 0.03, "texto": "Anda 3% mais rápido" },
	{ "chave": "vida", "quanto": 20.0, "texto": "+20 de vida" },
]
const VARAS: Array[String] = ["Bambu rachado", "Vara de bambu", "Vara de fibra", "Vara de carbono", "Vara do Zé"]
const PRECO_VARA: Array[int] = [60, 140, 240, 380]
const ISCAS: Array[String] = ["Miolo de pão", "Minhoca", "Vaga-lume"]
const ICONES_ISCA: Array[Texture2D] = [preload("res://icones/pao.svg"), preload("res://icones/minhoca.svg"), preload("res://icones/vagalume.svg")]
const PRECO_ISCA: Array[int] = [0, 15, 40]
const ISCAS_POR_COMPRA := 5
const SORTE_DA_ISCA: Array[float] = [1.0, 1.4, 3.0]
## Peixe mais forte que isso, acima da vara, nem morde.
const ALEM_DA_VARA := 2
## O lago sossega depois disso, até a próxima partida.
const POR_PARTIDA := 6
const AVISO := 0.4
const COMECO := 0.3

var fase := Fase.PRONTO
var peixe := -1
## Na ponta da linha vai o ímã do Tião, não a isca.
var de_ima := false
var pegou := false
var segurando := false
var puxado := 0.0
var tensao := 0.0
var brava := false
var passeio: Passeio
var _troca := 0.0
var _espera := 0.0
var _idade := 0.0
var _tique := 0.0
var _boia_em := Vector3.ZERO
var _titulo := Label.new()
var _ordem := Label.new()
var _quadro := PanelContainer.new()
var _botoes := HBoxContainer.new()
var _sair: Button
var _isca: Button
var _lancar: Button
var _colecao: Button
var _cena := Node3D.new()
var _vara := MeshInstance3D.new()
var _linha := MeshInstance3D.new()
var _boia := MeshInstance3D.new()
var _bicho := MeshInstance3D.new()


func _init(dono: Passeio) -> void:
	passeio = dono
	theme = passeio.jogo.tela._tema
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()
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
	_sair = Loja._botao("Sair", terminar)
	_isca = Loja._botao("", trocar_isca)
	_isca.add_theme_constant_override("icon_max_width", 34)
	_lancar = Loja._botao("", lancar)
	_colecao = Loja._botao("", passeio.abrir_colecao.bind(true))
	Passeio._verde(_lancar)
	_lancar.add_theme_font_size_override("font_size", 21)
	for b: Button in [_sair, _colecao, _isca, _lancar]:
		b.custom_minimum_size.y = 72
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_botoes.add_child(b)
	_sair.size_flags_stretch_ratio = 0.5
	_colecao.size_flags_stretch_ratio = 0.55
	_colecao.icon = preload("res://icones/peixe.svg")
	_colecao.add_theme_constant_override("icon_max_width", 30)
	for no: MeshInstance3D in [_vara, _linha, _boia, _bicho]:
		no.material_override = Malha.material()
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_cena.add_child(no)
	var m := Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0, 1), 0.012, 0.012, 3, Color("fff4ec"))
	_linha.mesh = m.pronta()
	_cena.hide()
	passeio.add_child(_cena)


static func desenhar_vara(m: Malha, nivel: int) -> void:
	var cor: Color = [Color("8a6a3a"), Color("c9a24a"), Color("e8505b"), Color("3a3f55"), Tela.OURO][nivel]
	m.vara(Vector3(0, 0, -0.25), Vector3(0, 0, 0.3), 0.08, 0.075, 6, Color("5b3a29"))
	m.vara(Vector3(0, 0, 0.3), Vector3(0, 0, 1.9), 0.06, 0.03, 5, cor)
	if nivel == 0:
		m.vara(Vector3(0, 0, 0.9), Vector3(0, 0, 1.05), 0.08, 0.08, 6, Color("d8d2c4"))
	else:
		m.vara(Vector3(-0.07, -0.08, 0.1), Vector3(0.07, -0.08, 0.1), 0.09, 0.09, 8, Color("8d8798"))


static func desenhar_peixe(m: Malha, dados: Dictionary) -> void:
	var cor := Color(dados.cor)
	m.bola(Vector3.ZERO, Vector3(0.13, 0.19, 0.42), 9, 6, cor)
	m.bola(Vector3(0, -0.05, 0.04), Vector3(0.115, 0.15, 0.34), 8, 5, cor.lightened(0.45))
	for lado: Vector3 in [Vector3.RIGHT, Vector3.LEFT]:
		m.triangulo(Vector3(0, 0, -0.34), Vector3(0, 0.24, -0.66), Vector3(0, -0.2, -0.62), lado, cor.darkened(0.25))
		m.triangulo(Vector3(0, 0.16, 0.12), Vector3(0, 0.32, -0.12), Vector3(0, 0.14, -0.2), lado, cor.darkened(0.25))
		if dados.nome == "Carpa Colorida":
			m.bola(lado * 0.06 + Vector3(0, 0.08, 0.1), Vector3(0.09, 0.1, 0.14), 7, 4, Color("ff6a2e"))
			m.bola(lado * 0.06 + Vector3(0, 0.07, -0.18), Vector3(0.07, 0.09, 0.09), 7, 4, Color("2b2438"))
		m.bola(lado * 0.1 + Vector3(0, 0.05, 0.26), Vector3(0.035, 0.05, 0.05), 6, 4, Color("2b1d1a"))


static func desenhar_metal(m: Malha, qual: int) -> void:
	var ferro := Color("8d95a6")
	match qual:
		0:
			for i in 9:
				var a := lerpf(-0.75, 3.9, i / 9.0)
				var b := lerpf(-0.75, 3.9, (i + 1) / 9.0)
				m.vara(Vector3(cos(a) * 0.25, 0, sin(a) * 0.3), Vector3(cos(b) * 0.25, 0, sin(b) * 0.3), 0.065, 0.065, 6, ferro)
		1:
			m.vara(Vector3(0, -0.2, 0), Vector3(0, 0.12, 0), 0.24, 0.3, 14, ferro)
			m.vara(Vector3(0, 0.12, 0), Vector3(0, 0.16, 0), 0.33, 0.33, 14, ferro.lightened(0.3))
			m.vara(Vector3(0, 0.161, 0), Vector3(0, 0.17, 0), 0.27, 0.27, 14, Color("4a3428"))
			m.vara(Vector3(0.28, 0.06, 0), Vector3(0.75, 0.1, 0), 0.05, 0.06, 6, Color("5b3a29"))
		2:
			m.caixa(Vector3.ZERO, Vector3(0.78, 0.06, 0.46), Color("2f7d4a"))
			for lado: float in [-1.0, 1.0]:
				m.caixa(Vector3(0, lado * 0.035, 0), Vector3(0.68, 0.01, 0.36), Color("fff4ec"))
				var y := lado * 0.045
				# 4, 2 e 0, em barrinhas.
				for b: Array in [[-0.27, -0.06, 0.04, 0.14], [-0.15, 0.0, 0.04, 0.26], [-0.21, 0.0, 0.14, 0.04],
						[0.0, -0.11, 0.14, 0.04], [0.05, -0.06, 0.04, 0.12], [0.0, 0.0, 0.14, 0.04], [-0.05, 0.06, 0.04, 0.12], [0.0, 0.11, 0.14, 0.04],
						[0.16, 0.0, 0.04, 0.26], [0.26, 0.0, 0.04, 0.26], [0.21, -0.11, 0.1, 0.04], [0.21, 0.11, 0.1, 0.04]]:
					m.caixa(Vector3(b[0] * lado, y, b[1]), Vector3(b[2], 0.01, b[3]), Color("2b2636"))


## O ímã em U, preso na linha, com as pontas claras para baixo.
static func desenhar_ima(m: Malha) -> void:
	for i in 6:
		var a := PI * i / 6.0
		var b := PI * (i + 1) / 6.0
		m.vara(Vector3(cos(a) * 0.17, 0.1 + sin(a) * 0.17, 0), Vector3(cos(b) * 0.17, 0.1 + sin(b) * 0.17, 0), 0.065, 0.065, 6, Color("e8505b"))
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(lado * 0.17, 0.1, 0), Vector3(lado * 0.17, -0.02, 0), 0.065, 0.065, 6, Color("e8505b"))
		m.vara(Vector3(lado * 0.17, -0.02, 0), Vector3(lado * 0.17, -0.12, 0), 0.066, 0.066, 6, Color("eef2f7"))


## Enquanto a missão do Tião não acaba, dá para lançar o ímã.
func tem_ima() -> bool:
	var p := passeio.jogo.progresso
	return range(Amigos.GENTE.size()).any(func(q: int) -> bool: return p.missao(q).get("tipo") == "metal" and not p.missao_pronta(q))


func pode_lancar() -> bool:
	return de_ima or passeio.jogo.progresso.pode_pescar()


## O que está na linha agora: peixe ou metal.
func _dados() -> Dictionary:
	return METAIS[peixe] if de_ima else PEIXES[peixe]


func _por_na_linha() -> void:
	var m := Malha.new()
	if de_ima:
		desenhar_ima(m)
	else:
		m.bola(Vector3(0, 0.04, 0), Vector3(0.13, 0.13, 0.13), 8, 5, Color("e8505b"))
		m.bola(Vector3(0, 0.11, 0), Vector3(0.09, 0.09, 0.09), 8, 5, Color("fff4ec"))
	_boia.mesh = m.pronta()
	# De cima, o U só se entende deitado para a câmera.
	_boia.rotation.x = -0.9 if de_ima else 0.0
	_boia.scale = Vector3.ONE * (1.7 if de_ima else 1.0)


func comecar() -> void:
	de_ima = tem_ima()
	_por_na_linha()
	var j := passeio.jogo.jogador
	var do_meio := (j.position - Passeio.LAGO).normalized()
	j.rotation.y = atan2(-do_meio.x, -do_meio.z)
	_boia_em = Passeio.LAGO + do_meio * 1.2 + Vector3(0, 0.08, 0)
	var m := Malha.new()
	desenhar_vara(m, passeio.jogo.progresso.cidade.vara)
	_vara.mesh = m.pronta()
	_bicho.hide()
	_cena.show()
	show()
	_ir(Fase.PRONTO)
	avancar(0.0)


func terminar() -> void:
	segurando = false
	hide()
	_cena.hide()


## Com o ímã emprestado, ele entra na roda das iscas, depois da última.
func trocar_isca() -> void:
	var p := passeio.jogo.progresso
	_bicho.hide()
	if de_ima:
		de_ima = false
		if p.cidade.isca != 0:
			p.trocar_isca()
	else:
		var antes: int = p.cidade.isca
		p.trocar_isca()
		if tem_ima() and p.cidade.isca <= antes:
			de_ima = true
	_por_na_linha()
	passeio.jogo.sons.tocar("toque")
	_ir(Fase.PRONTO)


func lancar() -> void:
	var p := passeio.jogo.progresso
	if fase in [Fase.ESPERA, Fase.BRIGA] or not pode_lancar():
		return
	_bicho.hide()
	passeio.jogo.sons.tocar("esquiva", 1.3)
	_espera = randf_range(1.4, 3.2) * (0.8 if de_ima else [1.0, 0.8, 0.7][p.cidade.isca])
	_ir(Fase.ESPERA)


## O que pode morder com esta vara, esta isca e este tempo.
static func chances(vara: int, isca: int, tempo: int, noite := false) -> Array[float]:
	var r: Array[float] = []
	for d in PEIXES:
		var pode: bool = d.isca <= isca and d.forca <= vara + ALEM_DA_VARA and (noite or not d.get("noite", false))
		r.append(d.tempo[tempo] * (SORTE_DA_ISCA[isca] if d.raro else 1.0) if pode else 0.0)
	return r


func fisgar(qual := -1) -> void:
	var p := passeio.jogo.progresso
	if de_ima:
		qual = 0
		for q in Amigos.GENTE.size():
			if p.missao(q).get("tipo") == "metal":
				qual = clampi(p.andamento(q), 0, METAIS.size() - 1)
	elif qual < 0:
		qual = RandomNumberGenerator.new().rand_weighted(PackedFloat32Array(chances(p.cidade.vara, p.cidade.isca, passeio.jogo.clima.tipo, passeio.jogo.clima.noite)))
	peixe = qual
	if not de_ima:
		p.gastar_isca()
	puxado = COMECO
	tensao = 0.0
	brava = false
	_troca = randf_range(1.1, 1.6)
	passeio.jogo.sons.tocar("fisgada")
	passeio.jogo.fagulhas.estourar(_boia_em, 10, Fagulhas.BRILHO, 2.6, 0.12, 0.5)
	_ir(Fase.BRIGA)


func _brigar(dt: float) -> void:
	var dados := _dados()
	var dureza: int = dados.forca - passeio.jogo.progresso.cidade.vara
	_troca -= dt
	if _troca <= 0.0:
		brava = not brava
		_troca = randf_range(0.7, 1.0) + 0.08 * dados.forca if brava else maxf(0.75, randf_range(1.2, 1.9) - 0.1 * dados.forca)
		_escrever()
	if segurando:
		puxado += (0.08 if brava else 0.34 - 0.035 * dureza) * dt
		tensao += (maxf(0.5, 1.6 + 0.35 * dureza) if brava else 0.08) * dt
		_tique -= dt
		if _tique <= 0.0:
			_tique = 0.09
			passeio.jogo.sons.tocar("molinete", 1.0 + tensao * 0.5)
	else:
		puxado -= (0.06 + 0.012 * dados.forca) * dt
	if not segurando or not brava:
		tensao -= (0.9 if not segurando else 0.25) * dt
	tensao = maxf(0.0, tensao)
	if brava and fmod(_idade, 0.2) < dt:
		passeio.jogo.fagulhas.estourar(_boia.position, 4, Fagulhas.BRILHO, 2.2, 0.1, 0.4)
	if tensao >= 1.0:
		_acabar(false, "O ímã soltou!" if de_ima else "A linha arrebentou!", "Solte quando ele enroscar." if de_ima else "Solte quando o peixe brigar.")
	elif puxado <= 0.0:
		_acabar(false, "Afundou de novo!" if de_ima else "Escapou!", "Segure para puxar." if de_ima else "Segure para puxar quando ele cansar.")
	elif puxado >= 1.0:
		_ganhar()


func _ganhar_metal() -> void:
	var dados := METAIS[peixe]
	var m := Malha.new()
	desenhar_metal(m, peixe)
	_bicho.mesh = m.pronta()
	_bicho.show()
	passeio.jogo.festejar(20)
	_acabar(true, dados.nome + "!", dados.conta)
	passeio.jogo.sons.tocar("achou")
	passeio.anotar("metal")
	if not tem_ima():
		_ordem.text = dados.conta + "\nLeve as peças para o Tião!"
		_escrever_botoes()


func _ganhar() -> void:
	if de_ima:
		_ganhar_metal()
		return
	var dados := PEIXES[peixe]
	var p := passeio.jogo.progresso
	var novo: bool = p.pegar_peixe(peixe)
	var m := Malha.new()
	desenhar_peixe(m, dados)
	_bicho.mesh = m.pronta()
	_bicho.show()
	passeio._ouro.text = str(p.ouro)
	passeio.jogo.festejar([14, 30, 60][dados.raro])
	_acabar(true, dados.nome + ("!" if not novo else ": novo!"), ("%s! O Zé Bota troca por peça de skate." % RARIDADES[dados.raro] if dados.raro else "Vendido por %d de ouro." % dados.ouro) + ("\nJá pode ir para o aquário da loja." if novo else ""))
	passeio.jogo.sons.tocar("conquista" if dados.raro else "achou")


func _acabar(deu: bool, titulo: String, texto: String) -> void:
	pegou = deu
	segurando = false
	if not deu:
		passeio.jogo.sons.tocar("arrebentou")
	_ir(Fase.FIM)
	_titulo.text = titulo
	if not pode_lancar():
		texto += "\nO lago sossegou. Volte depois de uma partida."
	_ordem.text = texto


func _ir(nova: Fase) -> void:
	fase = nova
	_escrever()


func _escrever() -> void:
	var p := passeio.jogo.progresso
	var pc := not OS.has_feature("mobile")
	match fase:
		Fase.PRONTO:
			_titulo.text = "Ímã do Tião" if de_ima else VARAS[p.cidade.vara]
			_ordem.text = "Segure para puxar.\nSolte quando enroscar!" if de_ima else "Segure para puxar.\nSolte quando o peixe brigar!" if p.pode_pescar() else "O lago sossegou.\nVolte depois de uma partida."
			if de_ima:
				pass
			elif p.pode_pescar() and passeio.jogo.clima.tipo == Clima.Tipo.CHUVA:
				_ordem.text = "Está chovendo: hora dos raros!\nSolte quando o peixe brigar."
			elif p.pode_pescar() and passeio.jogo.clima.noite:
				_ordem.text = "De noite aparece a carpa colorida.\nSolte quando o peixe brigar."
		Fase.ESPERA:
			_titulo.text = "Esperando..."
			_ordem.text = "O ímã está descendo." if de_ima else "Fique de olho na boia."
		Fase.BRIGA:
			_titulo.text = "SOLTE!" if brava else "Segure!"
			_ordem.text = ("Enroscou no fundo." if de_ima else "Ele está brigando.") if brava else ("Grudou! Puxe para cima." if de_ima else "Puxe enquanto ele cansa.") + ("  [Espaço]" if pc else "")
	_titulo.add_theme_color_override("font_color", Tela.PERIGO if fase == Fase.BRIGA and brava else Tela.OURO)
	_escrever_botoes()


func _escrever_botoes() -> void:
	var p := passeio.jogo.progresso
	var pc := not OS.has_feature("mobile")
	var parado := fase in [Fase.PRONTO, Fase.FIM]
	_isca.visible = parado
	_lancar.visible = parado
	_colecao.visible = parado
	_colecao.text = "%d/%d" % [p.cidade.peixes.size(), PEIXES.size()]
	_lancar.disabled = not pode_lancar() or (de_ima and not tem_ima())
	_lancar.text = ("Lançar" if fase == Fase.PRONTO else "De novo") + ("  [Espaço]" if pc else "")
	_isca.icon = preload("res://icones/ima.svg") if de_ima else ICONES_ISCA[p.cidade.isca]
	_isca.text = "Ímã" if de_ima else ISCAS[p.cidade.isca] if p.cidade.isca == 0 else "%s x%d" % [ISCAS[p.cidade.isca], p.cidade.iscas[p.cidade.isca]]


func _input(evento: InputEvent) -> void:
	if not visible or passeio.lendo_colecao() or not evento is InputEventKey or evento.physical_keycode != KEY_SPACE:
		return
	get_viewport().set_input_as_handled()
	if evento.echo:
		return
	if evento.pressed and fase in [Fase.PRONTO, Fase.FIM]:
		lancar()
	else:
		segurando = evento.pressed


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		segurando = evento.pressed


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_APPLICATION_FOCUS_OUT or aviso == NOTIFICATION_APPLICATION_PAUSED:
		segurando = false


func avancar(dt: float) -> void:
	if not visible:
		return
	_idade += dt
	if fase == Fase.ESPERA:
		_espera -= dt
		if _espera <= 0.0:
			fisgar()
	elif fase == Fase.BRIGA:
		_brigar(dt)
	_arrumar()
	_mover_cena()
	queue_redraw()


func _arrumar() -> void:
	var largo := minf(size.x - 28.0, 540.0)
	_quadro.size = Vector2(minf(largo, 440.0), 0)
	_quadro.position = Vector2((size.x - _quadro.size.x) * 0.5, passeio._margem.get_theme_constant("margin_top") + 64.0)
	_botoes.size = Vector2(largo, 72)
	_botoes.position = Vector2((size.x - largo) * 0.5, size.y - 90.0)


func _mover_cena() -> void:
	var j := passeio.jogo.jogador
	var forca := tensao if fase == Fase.BRIGA else 0.0
	# No pulo de comemorar a vara sobe na mão dele, erguendo a ponta.
	var pulo := j.pulo()
	var mao := j.transform * Vector3(0.3, 1.0 + pulo, 0.3)
	_vara.transform = Transform3D(j.basis.orthonormalized() * Basis(Vector3.UP, 0.55) * Basis(Vector3.RIGHT, -0.75 - 0.5 * pulo + 0.5 * forca + (0.05 * sin(_idade * 40.0) if brava and fase == Fase.BRIGA else 0.0)), mao)
	var ponta := _vara.transform * Vector3(0, 0, 1.9)
	var na_agua := fase in [Fase.ESPERA, Fase.BRIGA]
	_boia.visible = na_agua
	_linha.visible = na_agua or _bicho.visible
	var fim := _boia_em + Vector3(0, 0.03 * sin(_idade * 3.0), 0)
	if fase == Fase.BRIGA:
		var nada := j.basis.x.normalized() * sin(_idade * (7.0 if brava else 2.0)) * (0.55 if brava else 0.25)
		fim = _boia_em.lerp(Passeio.LAGO + (j.position - Passeio.LAGO).normalized() * 2.5 + Vector3(0, 0.05, 0), clampf(puxado, 0.0, 1.0)) + nada
	_boia.position = fim
	if _bicho.visible:
		_bicho.position = ponta + Vector3(0, -0.55, 0)
		# O peixe se debate; o ferro só balança, de frente para a câmera.
		_bicho.rotation = Vector3(0.6, 0.25 * sin(_idade * 1.8), 0.12 * sin(_idade * 2.6)) if de_ima else Vector3(-PI / 2 + 0.2, _idade * 1.5, 0.15 * sin(_idade * 14.0))
		_bicho.scale = Vector3.ONE * (1.25 if de_ima else 0.9 + 0.22 * PEIXES[peixe].forca)
		fim = _bicho.position + Vector3(0, 0.4, 0)
	if _linha.visible and ponta.distance_to(fim) > 0.05:
		_linha.transform = Transform3D(Basis.looking_at(fim - ponta, Vector3.UP if absf((fim - ponta).normalized().y) < 0.98 else Vector3.RIGHT, true).scaled_local(Vector3(1, 1, ponta.distance_to(fim))), ponta)


func _draw() -> void:
	if fase != Fase.BRIGA:
		return
	var largo := minf(size.x - 60.0, 480.0)
	var x := (size.x - largo) * 0.5
	var fonte := get_theme_default_font()
	var quase := not brava and _troca < AVISO
	for linha: Array in [["Ferro" if de_ima else "Peixe", puxado, Tela.VERDE, 190.0], ["Linha", tensao, Tela.VERDE.lerp(Tela.PERIGO, clampf(tensao * 1.3, 0.0, 1.0)), 138.0]]:
		var r := Rect2(x, size.y - linha[3], largo, 30)
		draw_style_box(Tela.caixa(Color("1b1230"), Tela.PERIGO if brava else Tela.OURO if quase else Color("7a5cb5"), 3, 14), r.grow(4))
		if linha[1] > 0.02:
			draw_style_box(Tela.caixa(linha[2], linha[2], 0, 11), Rect2(r.position, Vector2(maxf(24.0, largo * clampf(linha[1], 0.0, 1.0)), 30)))
		draw_string_outline(fonte, r.position + Vector2(12, 22), linha[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Tela.ESCURO)
		draw_string(fonte, r.position + Vector2(12, 22), linha[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
