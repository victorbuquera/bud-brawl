class_name Oculos
extends Button
## Os óculos escuros do Bud: os estilos, o desenho no rosto e, no alto da tela
## da cidade, o olho que mostra o quanto ele está vermelho. Tocar nele põe ou
## tira os óculos.

## Só a aparência muda. O progresso guarda a posição: estilo novo entra no fim.
const ESTILOS: Array[Dictionary] = [
	{ "nome": "Óculos escuros", "aro": Color("2b2636"), "lente": Color("17131f"), "brilho": Color("5a5470"), "redondo": false },
	{ "nome": "Óculos redondos", "aro": Color("ffd23f"), "lente": Color("5b3f9a"), "brilho": Color("a78be0"), "redondo": true },
	{ "nome": "Óculos de camelô", "aro": Color("e8505b"), "lente": Color("ff9a2f"), "brilho": Color("ffe27a"), "redondo": false },
]
const PRECO_ESTILO := 60
const BRANCO := Color("fff4ec")
const VERMELHO := Color("ff3b3b")
const LARGO := 72.0
const ALTO := 48.0

var vermelho := 0.0
## O estilo no rosto, ou -1 sem óculos.
var estilo := -1


func _init() -> void:
	custom_minimum_size = Vector2(LARGO, ALTO)
	focus_mode = Control.FOCUS_NONE
	for estado: String in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(estado, Tela.caixa(Color(Tela.FUNDO, 0.94), Color("7a5cb5"), 3, 16, 5))


## `tem` diz se já há óculos para pôr; sem eles, é só um mostrador.
func mostrar(quanto: float, qual: int, tem: bool) -> void:
	visible = tem or quanto > 0.02
	disabled = not tem
	mouse_filter = Control.MOUSE_FILTER_STOP if tem else Control.MOUSE_FILTER_IGNORE
	if absf(quanto - vermelho) > 0.01 or qual != estilo or (quanto <= 0.0 and vermelho > 0.0):
		vermelho = quanto
		estilo = qual
		queue_redraw()


func _draw() -> void:
	var meio := size * 0.5
	if estilo >= 0:
		var e := ESTILOS[estilo]
		# Contorno claro por baixo: o aro preto some no fundo roxo do botão.
		draw_line(meio + Vector2(-26, -5), meio + Vector2(26, -5), BRANCO, 8.0, true)
		for lado: float in [-1.0, 1.0]:
			draw_circle(meio + Vector2(lado * 13, 1), 13.0, BRANCO, true, -1, true)
		draw_line(meio + Vector2(-24, -5), meio + Vector2(24, -5), e.aro, 4.0, true)
		for lado: float in [-1.0, 1.0]:
			var c := meio + Vector2(lado * 13, 1)
			draw_circle(c, 11.0, e.aro, true, -1, true)
			draw_circle(c, 8.5, e.lente, true, -1, true)
			draw_line(c + Vector2(-4, 1), c + Vector2(1, -4), e.brilho, 2.0, true)
	else:
		var contorno := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			contorno.append(meio + Vector2(cos(a) * 24.0, sin(a) * 13.0))
		draw_colored_polygon(contorno, BRANCO.lerp(VERMELHO, vermelho))
		contorno.append(contorno[0])
		draw_polyline(contorno, Tela.ESCURO, 3.0, true)
		draw_circle(meio, 7.5, Tela.ESCURO, true, -1, true)
		draw_circle(meio + Vector2(-2.5, -2.5), 2.2, Color.WHITE, true, -1, true)


## No espaço do corpo do Bud, na frente dos olhos: lentes para fora, senão a
## aba do gorro as esconderia da câmera de cima.
static func desenhar(qual: int) -> ArrayMesh:
	var e := ESTILOS[qual]
	var m := Malha.new()
	for lado: float in [-1.0, 1.0]:
		var c := Vector3(lado * 0.21, 2.55, 0.6)
		if e.redondo:
			m.vara(c - Vector3(0, 0, 0.04), c + Vector3(0, 0, 0.03), 0.17, 0.17, 12, e.aro)
			m.vara(c, c + Vector3(0, 0, 0.05), 0.13, 0.13, 12, e.lente)
		else:
			m.caixa(c, Vector3(0.36, 0.24, 0.07), e.aro)
			m.caixa(c + Vector3(0, -0.01, 0.03), Vector3(0.3, 0.17, 0.05), e.lente)
		m.caixa(c + Vector3(-0.05, 0.04, 0.055), Vector3(0.1, 0.03, 0.02), e.brilho)
		# As hastes vão até debaixo do gorro.
		m.caixa(Vector3(lado * 0.45, 2.62, 0.3), Vector3(0.05, 0.06, 0.62), e.aro)
		m.caixa(Vector3(lado * 0.41, 2.62, 0.6), Vector3(0.12, 0.06, 0.06), e.aro)
	m.caixa(Vector3(0, 2.6, 0.6), Vector3(0.12, 0.05, 0.06), e.aro)
	return m.pronta()
