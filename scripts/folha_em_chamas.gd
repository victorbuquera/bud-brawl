class_name FolhaEmChamas
extends Folha
## O que a folha e o isqueiro viram quando os dois chegam ao nível máximo.

const FUSAO := { "pontas": 7, "tamanho": 2.7, "orbita": 3.1, "dano": 3.0 }
const ENTRE_LABAREDAS := 0.22
const RAPIDEZ := 11.0
const DURACAO := 0.7

var _espera := 0.0
var _volta := 0
var _linguas := MeshInstance3D.new()


func _init() -> void:
	super()
	_linguas.material_override = Malha.material()
	_linguas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_linguas)


func nome() -> String:
	return "Folha em chamas"


func descricao() -> String:
	return nome()


func icone() -> Texture2D:
	return preload("res://icones/folha_em_chamas.svg")


func maximo() -> int:
	return 0


func proxima_evolucao() -> String:
	return ""


func evoluir() -> void:
	pass


func equipar() -> void:
	super()
	_linguas.mesh = _desenhar_linguas()


func avancar(dt: float) -> void:
	super(dt)
	var agora := Time.get_ticks_msec() * 0.001
	_linguas.scale = Vector3(1.0 + sin(agora * 23.0) * 0.05, 1.0, 1.0 + sin(agora * 29.0 + 1.0) * 0.05)
	_figura.material_override.set_shader_parameter("pisca", 0.1 + 0.1 * sin(agora * 11.0))
	_espera -= dt
	if _espera > 0.0:
		return
	_espera = maxf(_espera + ENTRE_LABAREDAS, 0.0)
	_volta += 1
	var pontas_agora := pontas(FUSAO)
	var ponta := pontas_agora[_volta * 3 % pontas_agora.size()].rotated(-rotation.y)
	var centro := Vector2(position.x, position.z)
	jogo.horda.atirar(centro + ponta, ponta, RAPIDEZ, 1.0, DURACAO, Principal.FOGO)


func _dados() -> Dictionary:
	return FUSAO


func _queima() -> bool:
	return true


func _cores() -> Array[Color]:
	return [Color("6fcf3f"), Color("3d9a38"), Color("2f7a35")]


## Línguas de fogo na borda de trás de cada ponta, contra o giro.
static func _desenhar_linguas() -> ArrayMesh:
	var m := Malha.new()
	var meio := base(FUSAO)
	for ponta in pontas(FUSAO):
		var ate := ponta - meio
		var tras := Vector2(-ate.y, ate.x).normalized()
		for k in 4:
			var a := meio + ate * (0.3 + 0.18 * k)
			var b := meio + ate * (0.52 + 0.18 * k)
			var bico := (a + b) * 0.5 + tras * (0.95 - 0.1 * k) + ate * 0.12
			var dentro := (a + b) * 0.5 + tras * 0.55 + ate * 0.05
			m.triangulo(Vector3(a.x, -0.04, a.y), Vector3(b.x, -0.04, b.y), Vector3(bico.x, 0.05, bico.y), Vector3.UP, Color("f0431c"))
			m.triangulo(Vector3(a.x, 0.0, a.y), Vector3(b.x, 0.0, b.y), Vector3(dentro.x, 0.08, dentro.y), Vector3.UP, Color("ffb81f"))
	return m.pronta()
