class_name Trituradora
extends Folha
## O que a folha e o dichavador viram no nível máximo: folhas-serra que dão a
## volta no personagem no dobro da velocidade.

const FUSAO := { "folhas": 3, "pontas": 7, "tamanho": 1.9, "orbita": 2.9, "dano": 4.0 }
const ENTRE_SONS := 0.28

var _som := 0.0


func _init() -> void:
	super()
	var m := Malha.new()
	Dichavador._desenhar_base(m)
	m.transformacao = Transform3D(Basis.IDENTITY, Vector3(0, 0.28, 0))
	Dichavador._desenhar_tampa(m)
	var malha := m.pronta()
	var material := Malha.material()
	for figura in _figuras:
		var moedor := MeshInstance3D.new()
		moedor.mesh = malha
		moedor.material_override = material
		moedor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		moedor.scale = Vector3.ONE * 0.95
		figura.add_child(moedor)


func nome() -> String:
	return "Trituradora de folhas"


func descricao() -> String:
	return nome()


func icone() -> Texture2D:
	return preload("res://icones/trituradora.svg")


func maximo() -> int:
	return 0


func proxima_evolucao() -> String:
	return ""


func evoluir() -> void:
	pass


func avancar(dt: float) -> void:
	super(dt)
	_som -= dt
	if _som <= 0.0 and jogo.horda.mais_proximo(jogo.jogador.plano(), FUSAO.orbita + FUSAO.tamanho * 0.5) != null:
		_som = ENTRE_SONS
		jogo.sons.tocar("triturar", 1.25)


func _dados() -> Dictionary:
	return FUSAO


func _rapidez_orbita() -> float:
	return VELOCIDADE_ORBITA * 2.0


func _rapidez_giro() -> float:
	return VELOCIDADE_GIRO * 2.4


func _cores() -> Array[Color]:
	return [Color("8fdc4a"), Color("4aa83c"), Color("6a58b8")]
