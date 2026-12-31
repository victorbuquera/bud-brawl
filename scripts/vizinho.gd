class_name Vizinho
extends Node3D
## Um morador da cidade: modelo pronto repintado numa superfície só.

const ESCALA := 0.72
const ALCANCE := 2.7
const OLHOS := "2b1d1a"

var nome := ""
var icone: Texture2D
var _tocador: AnimationPlayer
var _placa := Label3D.new()
var _frente := 0.0
## Sentado, não vira para olhar o Bud.
var parado := false
var _cena: Node3D
## A pé, quem vira o corpo é a `Caminhada`: olha para onde vai.
var caminhando := false
## Metros por segundo que a animação de andar cobre sem o pé escorregar.
const PASSADA := 1.26


## `cores` troca a cor de cada material do modelo; o que não estiver nela some.
func _init(como_se_chama: String, imagem: Texture2D, modelo: PackedScene, cores: Dictionary) -> void:
	nome = como_se_chama
	icone = imagem
	var cena := vestir(modelo, cores)
	add_child(cena)
	Luz.projetar(cena)
	_cena = cena
	_tocador = cena.find_children("*", "AnimationPlayer", true, false)[0]
	_tocador.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
	_placa.font_size = 72
	_placa.outline_size = 24
	_placa.pixel_size = 0.0075
	_placa.outline_modulate = Tela.ESCURO
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_placa.no_depth_test = true
	_placa.position.y = 2.75
	add_child(_placa)


## Modelo do pacote no tamanho do jogo e com as cores trocadas.
static func vestir(modelo: PackedScene, cores: Dictionary) -> Node3D:
	var cena: Node3D = modelo.instantiate()
	cena.scale = Vector3.ONE * ESCALA
	var corpo: MeshInstance3D = cena.find_children("*", "MeshInstance3D", true, false)[0]
	corpo.mesh = _pintar(corpo.mesh, cores)
	corpo.material_override = Malha.material()
	corpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cena


## A cor do triângulo `n` da pele: a da roupa que cobre o osso dele, ou `nua`.
static func _cobrir(dados: Array, ordem: PackedInt32Array, n: int, roupa: Dictionary, pele: Skin, nua: String) -> String:
	var v: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var meio := (v[ordem[n]] + v[ordem[n + 1]] + v[ordem[n + 2]]) / 3.0
	var maior := ordem[n] * 4
	for k in 4:
		if dados[Mesh.ARRAY_WEIGHTS][ordem[n] * 4 + k] > dados[Mesh.ARRAY_WEIGHTS][maior]:
			maior = ordem[n] * 4 + k
	var osso := pele.get_bind_name(dados[Mesh.ARRAY_BONES][maior])
	if osso in ["Head", "Neck"]:
		return roupa.get("mascara", nua) if meio.y < 2.43 else nua
	return roupa.get(osso.get_slice(".", 0), nua)


## O boné do Ralado, virado para trás.
static func bone() -> ArrayMesh:
	var m := Malha.new()
	m.bola(Vector3(0, 0.62, -0.02), Vector3(0.7, 0.56, 0.76), 10, 6, Color("8e5bd6"))
	m.caixa(Vector3(0, 0.55, -0.86), Vector3(0.7, 0.07, 0.5), Tela.OURO)
	return m.pronta()


func na_cabeca(malha: Mesh) -> void:
	var osso := BoneAttachment3D.new()
	find_children("*", "Skeleton3D", true, false)[0].add_child(osso)
	osso.bone_name = "Head"
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = Malha.material()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	osso.add_child(no)


## Sai o corpo e ficam a sombra e o nome: outro desenho ocupa o lugar dele.
func esconder_corpo(sim: bool) -> void:
	_cena.visible = not sim


func acordar() -> void:
	_frente = rotation.y
	_tocador.play("Idle")


## Para quem sai correndo do temporal.
func correr(sim: bool) -> void:
	var qual := "Run" if sim and _tocador.has_animation("Run") else "Idle"
	if _tocador.current_animation != qual:
		_tocador.get_animation(qual).loop_mode = Animation.LOOP_LINEAR
		_tocador.play(qual, 0.2)


## Para quem vai a pé até o lugar da próxima hora.
func andar(sim: bool) -> void:
	caminhando = sim
	var qual := "Walk" if sim and _tocador.has_animation("Walk") else "Idle"
	if _tocador.current_animation in ["Walk", "Idle", "Run", ""] and _tocador.current_animation != qual:
		_tocador.get_animation(qual).loop_mode = Animation.LOOP_LINEAR
		_tocador.play(qual, 0.2, Caminhada.PASSO / PASSADA if qual == "Walk" else 1.0)


func dormir() -> void:
	rotation.y = _frente
	_tocador.stop()


func comemorar() -> void:
	_tocador.play("Victory", 0.15)
	_tocador.queue("Idle")


func avancar(dt: float, jogador: Vector3, novidade: bool) -> void:
	_placa.text = nome + " !" if novidade else nome
	_placa.modulate = Tela.OURO if novidade else Color.WHITE
	if caminhando:
		return
	var ate := jogador - position
	var alvo := atan2(ate.x, ate.z) if ate.length() < ALCANCE * 2.0 else _frente
	if parado:
		alvo = _frente
	rotation.y = lerp_angle(rotation.y, alvo, 1.0 - exp(-8.0 * dt))


## `roupa` cobre a pele de alguns ossos, de triângulo em triângulo: a chave é o começo
## do nome do osso, e "mascara", o rosto abaixo dos olhos.
static func _pintar(original: Mesh, cores: Dictionary, roupa := {}, pele: Skin = null) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in original.get_surface_count():
		var parte := original.surface_get_material(s).resource_name
		if not cores.has(parte):
			continue
		var dados := original.surface_get_arrays(s)
		st.set_color(Color(cores[parte]))
		var ordem: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
		for n in ordem.size():
			var i := ordem[n]
			if n % 3 == 0 and parte == "Skin" and not roupa.is_empty():
				st.set_color(Color(_cobrir(dados, ordem, n, roupa, pele, cores[parte])))
			st.set_normal(dados[Mesh.ARRAY_NORMAL][i])
			st.set_bones(dados[Mesh.ARRAY_BONES].slice(i * 4, i * 4 + 4))
			st.set_weights(dados[Mesh.ARRAY_WEIGHTS].slice(i * 4, i * 4 + 4))
			st.add_vertex(dados[Mesh.ARRAY_VERTEX][i])
	st.index()
	return st.commit()
