class_name DiscoVoador
extends Node3D
## O segredo de quem fica no banco: no quinto baseado seguido escurece, passa um
## disco voador de coxinha e o Bud pergunta se mais alguém viu.

## Quantos seguidos, sem levantar, para ele aparecer.
const SEGUIDOS := 5
const DURA := 6.0
const VOA := Vector2(0.7, 3.9)
const OLHA := Vector2(3.6, 5.8)
const ALTO := 3.6
const DE_UM_LADO := 6.5
const ESCURIDAO := 0.55

var passeio: Passeio
var _t := -1.0
var _nave := Node3D.new()
var _fala := Label3D.new()
var _sombra := ColorRect.new()
var _virado := 0.0


func _init(de: Passeio) -> void:
	passeio = de
	var m := Malha.new()
	# O prato, com a cúpula de coxinha em cima.
	m.vara(Vector3(0, -0.18, 0), Vector3(0, 0, 0), 0.45, 1.15, 14, Color("9aa6b8"))
	m.vara(Vector3(0, 0, 0), Vector3(0, 0.16, 0), 1.15, 0.6, 14, Color("c9d3dc"))
	m.bola(Vector3(0, 0.45, 0), Vector3(0.6, 0.45, 0.6), 12, 6, Color("e09a35"))
	m.vara(Vector3(0, 0.62, 0), Vector3(0, 1.25, 0), 0.5, 0.03, 12, Color("e8a640"))
	for i in 9:
		var a := TAU * i / 9.0
		m.bola(Vector3(cos(a), 0.0, sin(a)) * 1.05 + Vector3(0, 0.04, 0), Vector3.ONE * 0.11, 6, 4, Color("7dff9a") if i % 2 else Tela.OURO)
	var no := MeshInstance3D.new()
	no.mesh = m.pronta()
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nave.add_child(no)
	_nave.hide()
	add_child(_nave)
	_fala.font_size = 80
	_fala.outline_size = 26
	_fala.pixel_size = 0.0075
	_fala.outline_modulate = Tela.ESCURO
	_fala.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fala.no_depth_test = true
	_fala.text = "Cê viu isso?"
	_fala.hide()
	add_child(_fala)
	_sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sombra.color = Color(0.04, 0.02, 0.14, 0.0)
	_sombra.hide()


func _ready() -> void:
	# Embaixo dos botões, por cima da cidade.
	passeio._camada.add_child(_sombra)
	passeio._camada.move_child(_sombra, 0)


func passando() -> bool:
	return _t >= 0.0


func comecar() -> void:
	_t = 0.0
	_virado = passeio.jogo.jogador.rotation.y
	_sombra.show()


func terminar() -> void:
	if not passando():
		return
	_t = -1.0
	_nave.hide()
	_fala.hide()
	_sombra.hide()
	passeio.jogo.jogador.rotation.y = _virado


func avancar(dt: float) -> void:
	if not passando():
		return
	_t += dt
	if _t >= DURA:
		terminar()
		return
	var j := passeio.jogo.jogador
	_sombra.color.a = ESCURIDAO * smoothstep(0.0, 0.8, _t) * (1.0 - smoothstep(DURA - 1.0, DURA, _t))
	var k := (_t - VOA.x) / (VOA.y - VOA.x)
	_nave.visible = k > 0.0 and k < 1.0
	# Para no meio do caminho, bem em cima do Bud, e segue.
	var x := lerpf(-DE_UM_LADO, 0.0, smoothstep(0.0, 0.4, k)) + lerpf(0.0, DE_UM_LADO, smoothstep(0.65, 1.0, k))
	_nave.position = j.position + Vector3(x, ALTO + 0.15 * sin(_t * 7.0), -0.6)
	_nave.rotation = Vector3(0, _t * 3.0, 0.12 * sin(_t * 4.0))
	var olha := smoothstep(OLHA.x, OLHA.x + 0.4, _t) * (1.0 - smoothstep(OLHA.y - 0.3, OLHA.y, _t))
	# Vira para a câmera e levanta o rosto.
	j.rotation.y = lerp_angle(_virado, 0.0, olha)
	_fala.visible = olha > 0.5
	_fala.position = j.position + Vector3.UP * 3.1
	if olha > 0.0:
		j.tragar(0.0, { "sopra": olha })
