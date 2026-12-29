class_name Peixario
extends VBoxContainer
## A coleção de peixes: quem já foi pego aparece com nome, conta e bônus; quem
## falta é só uma sombra com uma dica de como pegar.

const TEMPOS: Array[String] = ["tempo limpo", "chuva", "ventania", "", "solzão"]


## Sem `colocar`, é só para olhar.
func montar(p: Progresso, colocar := Callable()) -> void:
	Tela._esvaziar(self)
	add_theme_constant_override("separation", 8)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var resumo := "Peixes: %d de %d" % [p.cidade.peixes.size(), Pescaria.PEIXES.size()]
	if colocar.is_valid():
		resumo += "   ·   No aquário: %d\nCada espécie no aquário dá um bônus para sempre." % p.cidade.aquario.size()
	add_child(Loja._faixa(resumo, false))
	for i in Pescaria.ORDEM:
		add_child(_ficha(p, i, colocar))


static func dica(i: int) -> String:
	var d := Pescaria.PEIXES[i]
	var melhor := 0
	for t in d.tempo.size():
		if d.tempo[t] > d.tempo[melhor]:
			melhor = t
	var texto: String = d.get("dica", "Prefere %s." % TEMPOS[melhor])
	if d.isca > 0:
		texto += " Só morde %s." % ["", "minhoca ou vaga-lume", "vaga-lume"][d.isca]
	if d.forca > Pescaria.ALEM_DA_VARA:
		texto += " Pede %s." % Pescaria.VARAS[d.forca - Pescaria.ALEM_DA_VARA].to_lower()
	return texto


static func _ficha(p: Progresso, i: int, colocar: Callable) -> Control:
	var d := Pescaria.PEIXES[i]
	var tem: bool = p.cidade.peixes.has(i)
	var mora: bool = i in p.cidade.aquario
	var quadro := PanelContainer.new()
	quadro.mouse_filter = Control.MOUSE_FILTER_PASS
	quadro.add_theme_stylebox_override("panel", Tela.caixa(Color("4a3a16") if mora else Color("24483e") if tem else Color("1b2f2b"), Tela.OURO if mora or (tem and d.raro) else Color("5f9e7c") if tem else Color("35604f"), 2, 16, 8))
	var linha := HBoxContainer.new()
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_theme_constant_override("separation", 10)
	quadro.add_child(linha)
	linha.add_child(Retrato.new(i, tem))
	var meio := VBoxContainer.new()
	meio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.alignment = BoxContainer.ALIGNMENT_CENTER
	meio.add_theme_constant_override("separation", 0)
	linha.add_child(meio)
	var nome := "Nº %d  %s" % [Pescaria.ORDEM.find(i) + 1, d.nome if tem else "???"]
	var textos: Array = [[nome, 19, [Color.WHITE, Tela.OURO, Color("ff9ad5")][d.raro]]]
	if tem:
		textos.append(["%s   ·   pego %d vez%s" % [p.texto_do_bonus(i), p.cidade.peixes[i], "" if p.cidade.peixes[i] == 1 else "es"], 15, Color("c9e8d4")])
	textos.append([(Pescaria.RARIDADES[d.raro] + ". " if d.raro else "") + dica(i), 14, Color("d9cdf2")])
	for par: Array in textos:
		var l := Loja._rotulo(par[0], par[1], par[2])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		meio.add_child(l)
	if colocar.is_valid() and tem:
		var b := Loja._botao("Mora aqui" if mora else "Colocar", colocar.bind(i))
		b.disabled = mora
		b.custom_minimum_size = Vector2(110, 50)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		if not mora:
			Passeio._verde(b)
			b.add_theme_font_size_override("font_size", 19)
		linha.add_child(b)
	return quadro


## O peixe de lado, em traço chapado; `sombra` esconde quem ainda não foi pego.
static func desenhar(tela: CanvasItem, i: int, meio: Vector2, tamanho: float, lado := 1.0, balanco := 0.0, sombra := false) -> void:
	var d := Pescaria.PEIXES[i]
	var cor := Color("0f1d1a") if sombra else Color(d.cor)
	var t := tamanho
	# Bagre é comprido, tucunaré é alto, pirarucu é um torpedo.
	var corpo: Vector2 = [Vector2(0.4, 0.17), Vector2(0.38, 0.26), Vector2(0.45, 0.17), Vector2(0.45, 0.16), Vector2(0.42, 0.24), Vector2(0.44, 0.22), Vector2(0.4, 0.25), Vector2(0.45, 0.2), Vector2(0.5, 0.15), Vector2(0.42, 0.21), Vector2(0.43, 0.16), Vector2(0.42, 0.2), Vector2(0.42, 0.31)][i]
	var ponto := func(x: float, y: float) -> Vector2: return meio + Vector2(x * lado, y) * t
	var rabo := 0.09 * balanco
	var escura := cor.darkened(0.25)
	tela.draw_colored_polygon(PackedVector2Array([ponto.call(-corpo.x + 0.08, 0.0), ponto.call(-corpo.x - 0.16, -0.2 + rabo), ponto.call(-corpo.x - 0.09, rabo), ponto.call(-corpo.x - 0.16, 0.2 + rabo)]), escura)
	tela.draw_colored_polygon(PackedVector2Array([ponto.call(0.14, -corpo.y * 0.8), ponto.call(-0.08, -corpo.y - 0.12), ponto.call(-0.22, -corpo.y * 0.7)]), escura)
	var volta := PackedVector2Array()
	for k in 20:
		var a := TAU * k / 20.0
		volta.append(ponto.call(cos(a) * corpo.x, sin(a) * corpo.y * (1.0 if cos(a) > 0.0 else 1.0 - 0.45 * cos(a) * cos(a))))
	tela.draw_colored_polygon(volta, cor)
	if sombra:
		return
	var barriga := PackedVector2Array()
	for k in 11:
		var a := PI * k / 10.0
		barriga.append(ponto.call(cos(a) * corpo.x * 0.82, corpo.y * 0.18 + sin(a) * corpo.y * 0.62))
	tela.draw_colored_polygon(barriga, cor.lightened(0.4))
	if i == 11:
		for mancha: Array in [[0.16, 0.13, "ff6a2e"], [-0.12, 0.11, "2b2438"], [-0.27, 0.07, "ff6a2e"]]:
			tela.draw_circle(ponto.call(mancha[0], -corpo.y * 0.35), t * mancha[1] * 0.8, Color(mancha[2]), true, -1.0, true)
	elif i == 10:
		for x: float in [-0.2, 0.0, 0.2]:
			tela.draw_circle(ponto.call(x, -0.01), t * 0.04, escura, true, -1.0, true)
	elif i in [9, 12]:
		# Escamas.
		for x: float in [-0.2, -0.08, 0.04]:
			for y: float in [-0.45, -0.1]:
				tela.draw_arc(ponto.call(x, corpo.y * y), t * 0.05, -PI * 0.5, PI * 0.5, 8, escura, maxf(1.5, t * 0.02), true)
	if i in [2, 7]:
		for y: float in [0.02, 0.08]:
			tela.draw_line(ponto.call(corpo.x * 0.9, y), ponto.call(corpo.x + 0.12, y + 0.08), escura, maxf(1.5, t * 0.025), true)
	elif i in [4, 6]:
		for x: float in [-0.14, 0.0, 0.14]:
			tela.draw_line(ponto.call(x, -corpo.y * 0.75), ponto.call(x, corpo.y * 0.1), escura, maxf(2.0, t * 0.05), true)
	tela.draw_colored_polygon(PackedVector2Array([ponto.call(0.08, 0.03), ponto.call(-0.1, 0.13 + rabo), ponto.call(-0.08, 0.0)]), escura)
	var olho: Vector2 = ponto.call(corpo.x * 0.66, -corpo.y * 0.22)
	tela.draw_circle(olho, t * 0.055, Color("ff7a7a") if i == 7 else Color.WHITE, true, -1.0, true)
	tela.draw_circle(olho + Vector2(t * 0.012 * lado, 0), t * 0.03, Tela.ESCURO, true, -1.0, true)
	if d.raro:
		tela.draw_circle(ponto.call(-0.12, -corpo.y * 0.3), t * 0.03, Color(1, 1, 1, 0.7), true, -1.0, true)


class Retrato:
	extends Control
	var qual := 0
	var tem := false

	func _init(i: int, pego: bool) -> void:
		qual = i
		tem = pego
		custom_minimum_size = Vector2(86, 58)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_style_box(Tela.caixa(Color("2f7fa8") if tem else Color("16423f"), Color("5fc4f0") if tem else Color("35604f"), 2, 12), Rect2(Vector2.ZERO, size))
		Peixario.desenhar(self, qual, size * 0.5 + Vector2(4, 0), 66.0, 1.0, 0.0, not tem)
