class_name Boneco
extends Node3D

## Tempo para sair de um golpe de corpo inteiro para a guarda ou para outro golpe.
const EMENDA := 0.25
## A ponta da espada não desce mais que isto, a não ser na Queda da Brasa.
const PONTA_BAIXA := 0.3
## Radianos por segundo a partir dos quais o gume vira para o lado do corte.
const CORTANDO := 12.0
## Nestes, o gume aponta para a frente e para baixo, sem seguir o movimento.
const GUME_A_FRENTE := [GolpesDeEspada.Tipo.GUARDA, GolpesDeEspada.Tipo.ERGUE, GolpesDeEspada.Tipo.SOPRA]
const CENA := preload("res://modelos/personagem/casual.gltf")
const ESCALA := 0.72
## Velocidade do pé no chão na animação de corrida, para ele não patinar.
const PASSO := 4.8 * ESCALA
const BRACOS: Array[String] = ["Torso", "Neck", "Head", "Shoulder.L", "UpperArm.L", "LowerArm.L", "Fist.L", "Shoulder.R", "UpperArm.R", "LowerArm.R", "Fist.R"]
const PELE := Color("e0a27a")
const MOLETOM := Color("35b8a6")
const GORRO := Color("e8505b")
const BARBA := Color("5b3a29")

## Tempo do puxão depois do tiro, em partes do intervalo entre tiros.
const COMECA_A_PUXAR := 0.2
const TERMINA_DE_PUXAR := 0.85
## Até onde a mão esquerda leva o elástico, no espaço do esqueleto. Mais para
## trás, o gorro esconderia a mão da câmera de cima.
const PUXADO := Vector3(-0.16, 1.85, 0.66)
const DURACAO_DO_SALTO := 0.45
## Guardar o estilingue: ergue, roda no dedo, joga por cima do ombro e prende
## nas costas. Sacar é o mesmo caminho de volta.
const GUARDAR := 1.0
const RODA_ATE := 0.5
const PRENDE_EM := 0.84
const VOLTAS := 2.0
## Por onde a mão passa, no espaço do esqueleto.
const MAO_NO_ALTO := Vector3(-0.75, 2.25, 0.55)
const MAO_NO_OMBRO := Vector3(-0.5, 2.3, -0.3)
const NAS_COSTAS := Vector3(-0.08, 1.5, -0.42)
## Ponta de cada braço da forquilha, no desenho do estilingue.
const PONTA := Vector2(0.27, 0.46)

## Sentado: altura do quadril em cima do banco e onde ficam pés e mãos, no
## espaço do esqueleto. O lado esquerdo é +x.
const QUADRIL_NO_BANCO := 0.82
const PE_SENTADO := Vector3(0.27, 0.05, 0.62)
const MAO_NO_JOELHO := Vector3(0.36, 1.0, 0.5)
## No banco da rua, de assento grosso, o quadril encosta em cima dele e os pés
## ficam pendurados além da beirada, para a perna não passar por dentro.
const QUADRIL_NO_ASSENTO := 0.68
const PE_NO_ASSENTO := Vector3(0.27, 0.28, 0.4)
## A boca, no desenho do corpo: o repouso do osso da cabeça é torto e a poria
## fora do lugar.
const BOCA := Vector3(0, 2.36, 0.54)
## O osso da mão nasce no pulso: +y são os dedos, +z o polegar e, na direita,
## +x as costas da mão. O baseado passa entre os dedos, com a brasa para fora.
const ENTRE_OS_DEDOS := Vector3(0.0, 0.3, 0.02)
const FILTRO := 0.2
const BASEADO := 0.52
## Onde o isqueiro fica na mão esquerda, o bico dele visto do meio, a altura da
## chama e onde a seda é bolada, à frente do peito.
const SEGURA := Vector3(0, 0.24, 0)
const BICO := 0.17
const ALTURA_DA_CHAMA := 0.24
const NA_BOLA := Vector3(0, 1.5, 0.78)

## Segundos entre uma remada e outra.
const REMADA := 1.05
## Altura do tornozelo com o pé levantado e com ele no chão, na corrida.
const PE_NO_ALTO := 0.2
const PE_NO_CHAO := 0.06

static var _malha: ArrayMesh
## O mesmo Bud, de mãos vazias.
static var _malha_livre: ArrayMesh
## A forquilha vista da mão que segura.
static var _na_mao := Transform3D.IDENTITY
## Meio do elástico em descanso, visto da mão que segura o estilingue.
static var _descanso := Vector3.ZERO

var _arvore := AnimationTree.new()
var _correndo := 0.0
var _mirando := 0.0
var _desde_o_tiro := 9.0
var _intervalo := 0.3
var _salto := 0.0
var _giro_antes := 0.0
var _curva := 0.0
var _inclinado := 0.0
var _cena: Node3D
var _esqueleto: Skeleton3D
var _ossos := {}
var guardado := false
## Um pé encostou no chão neste quadro.
var pisou := false
var _no_alto := {}
## O que o corpo faz em cima do skate; quem preenche é o Jogador.
var no_skate := false
var pose := { "no_ar": false, "agarra": false, "trilho": false, "rapidez": 0.0, "rema": false, "ladeira": false, "solta": 1.0, "chute": 0.0, "baque": 0.0 }
var _suave := { "no_ar": 0.0, "agarra": 0.0, "trilho": 0.0, "rapidez": 0.0, "ladeira": 0.0 }
var _em_cima := 0.0
var _remada := 0.0
var _tempo := 0.0
var _canela := {}
## De 0, na mão, a 1, preso nas costas.
var _guarda := 0.0
var _tranco := 0.0
var _corpo: MeshInstance3D
## O corpo de outra pessoa da turma, no mesmo esqueleto; vazio é o Bud.
var _outra: ArrayMesh
var _pele: Skin
var _chapeu: BoneAttachment3D
## O que o Seda leva no corpo: capuz, máscara, tênis, correia e a espada nas costas.
var _enfeites: Array[BoneAttachment3D] = []
var _nas_costas: MeshInstance3D
## O fininho na mão e o golpe em curso, de GolpesDeEspada.
var _na_espada: MeshInstance3D
## O comprimento da espada, que cresce com o nível.
var _tamanho_da_espada := 1.0
## Como o corpo estava no quadro anterior, para um golpe emendar no outro sem salto.
var _antes := {}
var _lamina := Vector3.UP
var _emenda := 0.0
var _duas_maos := false
## Para que lado está o fio, e a lâmina do quadro anterior.
## Para onde o gume aponta, visto do corpo inteiro.
var _fio := Vector3.BACK
var _lamina_antes := Vector3.UP
## Do punho ao meio da palma, nas medidas do modelo.
const MEIO_DA_PALMA := 0.12
var _sacado := false
var _golpe := 0
var _golpe_t := 0.0
var _golpe_dura := 0.2
var _postura := {}
static var _prontas := {}
var _solto := MeshInstance3D.new()
## Por cima dos olhos do desenho: o vermelho de quem fumou e os óculos escuros.
var _rosto: BoneAttachment3D
var _olhos := MeshInstance3D.new()
var _palpebras := MeshInstance3D.new()
var _oculos := MeshInstance3D.new()
var _tinta_do_olho := Malha.material()
var _estilo := -1
var sentado := false
var tragada := 0.0
var _de_rua := false
var _no_banco := 0.0
## Sentado, cabeceia até acordar.
var dormindo := false
var _sono := 0.0
var _respira := 0.0
## No quartinho com a turma: o que faz com as mãos e como participa da conversa.
var fuma := true
var falando := false
## Giro da cabeça para o lado de quem fala.
var olha := 0.0
## 1 estende a mão, 2 leva à boca.
var pega := 0
var _afazer := ""
var _objeto: MeshInstance3D
var _falou := 0.0
var _olhou := 0.0
var _estende := 0.0
var _come := 0.0
var _riso := 0.0
var _baseado := Node3D.new()
var _papel := MeshInstance3D.new()
var _brasa := MeshInstance3D.new()
var _isqueiro := MeshInstance3D.new()
var _fogo := MeshInstance3D.new()
## A torcida da ponta, que some quando acende, e a seda aberta enquanto bola.
var _torcida := MeshInstance3D.new()
var _seda := Node3D.new()
var _erva := MeshInstance3D.new()
var _tinta_da_brasa := Malha.material()
## A fumada, de 0 a 1: isqueiro na altura da brasa, chama, brasa acesa, quanto
## do papel já queimou e a cabeça para trás na hora de soltar a fumaça. Antes
## disso, quanto as mãos estão bolando e quanto a seda já enrolou.
var fumada := { "isqueiro": 0.0, "chama": 0.0, "acesa": 1.0, "queimou": 0.25, "sopra": 0.0, "bolando": 0.0, "enrolado": 0.0 }


## Nos brinquedos da cidade: onde vão mãos e pés de quem está sentado (lado
## esquerdo; o direito é espelhado) e, de pé, um pé no alto ou os dois abertos.
## `deita` inclina as costas, para a frente quando positivo. De pé: `voa` abre
## os braços no ar, `encolhe` recolhe as pernas, `agacha` amortece o pouso,
## `sobe` escala (com `degrau` contando as passadas).
var brinca := { "maos": 0.0, "mao": Vector3.ZERO, "pes": 0.0, "pe": PE_SENTADO, "deita": 0.0, "degrau": 0.0, "encolhe": 0.0,
	"um_pe": 0.0, "abertos": 0.0, "voa": 0.0, "agacha": 0.0, "sobe": 0.0 }
var _pulinho := { "um_pe": 0.0, "abertos": 0.0, "voa": 0.0, "agacha": 0.0, "sobe": 0.0 }
var _brincou := 0.0


func montar(material: Material) -> void:
	var cena := CENA.instantiate()
	cena.scale = Vector3.ONE * ESCALA
	add_child(cena)
	var tocador: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	var corpo: MeshInstance3D = cena.find_children("*", "MeshInstance3D", true, false)[0]
	var esqueleto: Skeleton3D = corpo.get_parent()
	_cena = cena
	_esqueleto = esqueleto
	for nome: String in ["UpperArm.L", "LowerArm.L", "Fist.L", "UpperArm.R", "LowerArm.R", "Fist.R", "Torso", "PoleTarget.L", "PoleTarget.R", "Body_2", "Hips", "Abdomen", "Neck", "Head", "UpperLeg.L", "LowerLeg.L", "Foot.L", "UpperLeg.R", "LowerLeg.R", "Foot.R"]:
		_ossos[nome] = esqueleto.find_bone(nome)
	for lado: String in ["L", "R"]:
		_canela[lado] = esqueleto.get_bone_global_rest(_ossos["LowerLeg." + lado]).affine_inverse() * esqueleto.get_bone_global_rest(_ossos["Foot." + lado]).origin
	if _malha == null:
		_malha = _pintar(corpo, esqueleto, tocador, true)
		_malha_livre = _pintar(corpo, esqueleto, tocador, false)
	_corpo = corpo
	_pele = corpo.skin
	corpo.mesh = _malha
	_solto.mesh = _estilingue_solto()
	_solto.material_override = material
	_solto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_solto.hide()
	esqueleto.add_child(_solto)
	_enrolar()
	_montar_rosto()
	corpo.material_override = material
	corpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for nome: String in ["Idle", "Run"]:
		tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_arvore.tree_root = _misturas(cena.get_path_to(esqueleto))
	_arvore.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	cena.add_child(_arvore)
	_arvore.anim_player = _arvore.get_path_to(tocador)
	_arvore.active = true
	# Só a pose do braço esticado interessa; o recuo da animação é de arma de fogo.
	_arvore["parameters/firme/scale"] = 0.0
	levantar()


## `ritmo` é a velocidade para a frente do corpo; negativa quando ele recua mirando.
func avancar(dt: float, ritmo: float, mirando: bool) -> void:
	_correndo = lerpf(_correndo, 1.0 if ritmo != 0.0 else 0.0, 1.0 - exp(-14.0 * dt))
	_mirando = lerpf(_mirando, 1.0 if mirando else 0.0, 1.0 - exp(-22.0 * dt))
	_arvore["parameters/correr/blend_amount"] = _correndo
	_arvore["parameters/ritmo/scale"] = ritmo / PASSO
	_arvore["parameters/mirar/blend_amount"] = _mirando
	_arvore.advance(dt)
	_pisar()
	_andar_de_skate(dt)
	_desde_o_tiro += dt
	_puxar_elastico()
	_guardar(dt)
	_sentar(dt)
	_brincar(dt)
	_balancar(dt, ritmo)
	_esgrimir(dt)


## O passo é o pé que estava no alto chegando ao chão: assim o som casa com a
## animação em qualquer velocidade.
func _pisar() -> void:
	pisou = false
	for lado: String in ["L", "R"]:
		var y := _esqueleto.get_bone_global_pose(_ossos["Foot." + lado]).origin.y
		if y > PE_NO_ALTO:
			_no_alto[lado] = true
		elif y < PE_NO_CHAO and _no_alto.get(lado, false):
			_no_alto[lado] = false
			pisou = pisou or _correndo > 0.4


## Em cima da prancha: joelhos dobrados, pés nos parafusos, braços de
## equilíbrio e a cabeça virada para onde vai. A mesma conta serve para remar
## com o pé, agachar no ar, agarrar a prancha e absorver o pouso.
func _andar_de_skate(dt: float) -> void:
	_em_cima = move_toward(_em_cima, float(no_skate), dt * 6.0)
	if _em_cima <= 0.0:
		_remada = 0.0
		return
	var k := 1.0 - exp(-13.0 * dt)
	for nome: String in _suave:
		_suave[nome] = lerpf(_suave[nome], float(pose[nome]), k)
	# Uma remada que começou vai até o fim.
	if pose.rema and not pose.no_ar or _remada > 0.0:
		_remada += dt / REMADA
		if _remada >= 1.0 or pose.no_ar or pose.trilho:
			_remada = 0.0
	var pe_fora := smoothstep(0.0, 0.14, _remada) * (1.0 - smoothstep(0.46, 0.62, _remada))
	_tempo += dt * (1.5 + 3.0 * _suave.rapidez)
	var ar: float = _suave.no_ar
	var trilho: float = _suave.trilho
	var agarra: float = _suave.agarra
	var solta := sin(clampf(pose.solta, 0.0, 1.0) * PI) if pose.no_ar else 0.0
	var dobra := clampf(0.12 + 0.2 * _suave.rapidez + 0.22 * _suave.ladeira + 0.3 * ar + 0.3 * agarra + 0.3 * trilho + 0.7 * pose.baque, 0.0, 1.0)
	dobra = lerpf(dobra, 0.62, pe_fora)
	var peso := _em_cima
	# Quadril para baixo e para trás dos pés.
	var bacia: int = _ossos["Body_2"]
	var descida := 0.52 * dobra - 0.16 * solta
	_esqueleto.set_bone_pose_position(bacia, _esqueleto.get_bone_pose_position(bacia) + _para_o_osso(bacia, Vector3(0, -descida, -0.3 * dobra)) * peso)
	# As costas fecham para a frente; o pescoço devolve o olhar para o caminho.
	var curva := (0.12 + 0.62 * dobra + 0.25 * agarra) * peso
	var torce := (-0.25 - 0.45 * pe_fora) * peso
	for nome: String in ["Abdomen", "Torso"]:
		var osso: int = _ossos[nome]
		_girar(osso, Basis(Vector3.UP, torce * 0.5) * Basis(Vector3.RIGHT, curva * 0.5) * _esqueleto.get_bone_global_pose(osso).basis)
	for nome: String in ["Neck", "Head"]:
		var osso: int = _ossos[nome]
		_girar(osso, Basis(Vector3.UP, (-0.42 - torce * -0.2) * peso) * Basis(Vector3.RIGHT, -curva * 0.42) * _esqueleto.get_bone_global_pose(osso).basis)
	# Os pés moram na prancha: o direito na frente, o esquerdo atrás.
	for lado: String in ["R", "L"]:
		var na_prancha := Vector3(0.02, 0.0, 0.3 if lado == "R" else -0.33)
		if lado == "R":
			# O pé da frente chuta a beira da prancha para ela girar.
			na_prancha += Vector3(0.42 * pose.chute, 0.0, 0.14 * absf(pose.chute))
		var alvo := _da_prancha(na_prancha) + Vector3(0, 0.03 + 0.24 * solta, 0)
		if lado == "L" and pe_fora > 0.0:
			# Pisa ao lado, na frente, e empurra o chão para trás.
			var empurra := smoothstep(0.1, 0.5, _remada)
			var no_chao := _da_prancha(Vector3(0.36, -Skate.ALTO, lerpf(0.34, -0.62, empurra))) + Vector3(0, 0.03 + 0.12 * smoothstep(0.44, 0.6, _remada), 0)
			alvo = alvo.lerp(no_chao, pe_fora)
		_levar_pe(lado, alvo, peso)
	# Braços: caídos parado, abertos no embalo, no alto no ar.
	var abre := clampf(0.25 + 0.5 * _suave.rapidez + 0.45 * trilho + 0.35 * ar + 0.4 * _suave.ladeira, 0.0, 1.0)
	for lado: String in ["R", "L"]:
		var s := 1.0 if lado == "L" else -1.0
		var ombro := _esqueleto.get_bone_global_pose(_ossos["UpperArm." + lado]).origin
		var onda := sin(_tempo * 1.7 + s) * (0.05 + 0.13 * trilho)
		var caido := ombro + Vector3(s * 0.22, -0.82, 0.18)
		var aberto := ombro + Vector3(s * 0.8, -0.28 + onda + 0.35 * ar, 0.12 - s * onda)
		var mao := caido.lerp(aberto, abre)
		if pe_fora > 0.0:
			# Na remada os braços vão e voltam trocados com a perna.
			mao = mao.lerp(ombro + Vector3(s * 0.4, -0.55, 0.5 * s * cos(_remada * TAU)), pe_fora * 0.8)
		if lado == "L":
			mao = mao.lerp(_da_prancha(Vector3(0.24, 0.02, -0.02)), agarra)
		elif agarra > 0.0:
			mao = mao.lerp(ombro + Vector3(-0.55, 0.62, -0.05), agarra)
		var agora := _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
		_levar_mao(agora.lerp(mao, peso), peso, lado)


## Um ponto da prancha (em metros, z para a frente) no espaço do esqueleto.
static func _da_prancha(p: Vector3) -> Vector3:
	return p.rotated(Vector3.UP, -Jogador.DE_LADO) / ESCALA


## Um deslocamento do esqueleto visto pelo pai do osso.
func _para_o_osso(osso: int, d: Vector3) -> Vector3:
	return _esqueleto.get_bone_global_pose(_esqueleto.get_bone_parent(osso)).basis.inverse() * d


## Dobra coxa e canela para o pé chegar ao ponto, com o joelho para a frente.
func _levar_pe(lado: String, ate: Vector3, peso: float) -> void:
	var coxa: int = _ossos["UpperLeg." + lado]
	var canela: int = _ossos["LowerLeg." + lado]
	var pe: int = _ossos["Foot." + lado]
	ate = _esqueleto.get_bone_global_pose(pe).origin.lerp(ate, peso)
	var de := _esqueleto.get_bone_global_pose(coxa)
	var joelho := _esqueleto.get_bone_global_pose(canela).origin
	var a := de.origin.distance_to(joelho)
	var b: float = _canela[lado].length()
	var eixo := ate - de.origin
	var longe := clampf(eixo.length(), absf(a - b) + 0.01, a + b - 0.01)
	eixo = eixo.normalized()
	var ao_longo := (a * a - b * b + longe * longe) / (2.0 * longe)
	var fora := Vector3(0.35 if lado == "L" else -0.35, 0.1, 1.0).slide(eixo).normalized()
	var novo := de.origin + eixo * ao_longo + fora * sqrt(maxf(a * a - ao_longo * ao_longo, 0.0))
	_girar(coxa, Basis(Quaternion((joelho - de.origin).normalized(), (novo - de.origin).normalized())) * de.basis.orthonormalized())
	var perna := _esqueleto.get_bone_global_pose(canela)
	var ponta: Vector3 = (perna.basis.orthonormalized() * _canela[lado]).normalized()
	_girar(canela, Basis(Quaternion(ponta, (de.origin + eixo * longe - perna.origin).normalized())) * perna.basis.orthonormalized())
	var pai := _esqueleto.get_bone_global_pose(_esqueleto.get_bone_parent(pe))
	_esqueleto.set_bone_pose_position(pe, pai.affine_inverse() * (de.origin + eixo * longe))


func atirou(intervalo: float) -> void:
	_desde_o_tiro = 0.0
	_intervalo = intervalo


func guardar(sim: bool, ja := false) -> void:
	guardado = sim
	if ja:
		_guarda = float(sim)
		_tranco = 0.0
		_guardar(0.0)


## Troca o corpo pelo de alguém de Predio.TURMA. Os modelos do pacote têm
## todos os mesmos ossos, então as animações continuam valendo.
func vestir(pessoa: Dictionary) -> void:
	_outra = null
	_corpo.skin = _pele
	if _chapeu != null:
		_chapeu.queue_free()
		_chapeu = null
	for enfeite in _enfeites:
		enfeite.queue_free()
	_enfeites.clear()
	_nas_costas = null
	if _na_espada != null:
		_na_espada.queue_free()
		_na_espada = null
	_sacado = false
	_golpe = 0
	_postura = {}
	if _cena != null:
		_cena.position.y = 0.0
	if pessoa.has("modelo"):
		if not _prontas.has(pessoa.chave):
			var cena: Node = pessoa.modelo.instantiate()
			var corpo: MeshInstance3D = cena.find_children("*", "MeshInstance3D", true, false)[0]
			_prontas[pessoa.chave] = [Vizinho._pintar(corpo.mesh, pessoa.cores, pessoa.get("roupa", {}), corpo.skin), corpo.skin]
			cena.free()
		_outra = _prontas[pessoa.chave][0]
		_corpo.skin = _prontas[pessoa.chave][1]
		if pessoa.chave == "ralado":
			_chapeu = BoneAttachment3D.new()
			_esqueleto.add_child(_chapeu)
			_chapeu.bone_name = "Head"
			var bone := MeshInstance3D.new()
			bone.mesh = Vizinho.bone()
			# Empurrado para trás, senão tampa os olhos.
			bone.position = Vector3(0, 0.16, -0.12)
			bone.rotation.x = -0.3
			bone.material_override = _corpo.material_override
			bone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_chapeu.add_child(bone)
		if pessoa.chave == "seda":
			_vestir_de_seda()
		if pessoa.has("enfeite"):
			_chapeu = BoneAttachment3D.new()
			_esqueleto.add_child(_chapeu)
			_chapeu.bone_name = "Head"
			var enfeite := MeshInstance3D.new()
			enfeite.mesh = Amigos.enfeite(pessoa.enfeite)
			enfeite.material_override = Malha.material()
			enfeite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_chapeu.add_child(enfeite)
	_rosto.visible = _outra == null
	_guardar(0.0)


## Peça presa a um osso, desenhada nas medidas do corpo parado.
func _prender(osso: String, malha: Mesh, onde: Transform3D) -> MeshInstance3D:
	var junta := BoneAttachment3D.new()
	_esqueleto.add_child(junta)
	junta.bone_name = osso
	_enfeites.append(junta)
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = _corpo.material_override
	no.material_overlay = _corpo.material_overlay
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.transform = _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).affine_inverse() * onde
	junta.add_child(no)
	return no


## Ninja de rua: moletom de capuz, máscara, calça e tênis escuros, com o verde
## só nos detalhes, e a espada nas costas.
func _vestir_de_seda() -> void:
	var verde := Color("46c48a")
	var pano := Color("4c586e")
	var escuro := Color("1d2028")
	var calca := Color("2a2e3a")
	# A máscara é pintada no rosto, em vizinho.gd; aqui, só a dobra e a gola.
	var m := Malha.new()
	for i in 16:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		m.vara(Vector3(sin(a) * 0.485, 2.41, cos(a) * 0.485), Vector3(sin(b) * 0.485, 2.41, cos(b) * 0.485), 0.03, 0.03, 5, escuro.lightened(0.05))
		m.vara(Vector3(sin(a) * 0.25, 2.06, cos(a) * 0.25), Vector3(sin(b) * 0.25, 2.06, cos(b) * 0.25), 0.1, 0.1, 5, escuro)
	_prender("Head", m.pronta(), Transform3D.IDENTITY)
	m = Malha.new()
	# Capuz caído: um rolo de pano em volta da nuca, aberto na frente.
	for i in 10:
		var a := lerpf(0.55, TAU - 0.55, i / 10.0)
		var b := lerpf(0.55, TAU - 0.55, (i + 1) / 10.0)
		var gordo := func(x: float) -> float: return 0.09 + 0.1 * (0.5 - 0.5 * cos(x))
		m.vara(Vector3(sin(a) * 0.4, -0.05, cos(a) * 0.38), Vector3(sin(b) * 0.4, -0.05, cos(b) * 0.38), gordo.call(a), gordo.call(b), 6, pano if i % 2 else pano.lightened(0.05))
	m.bola(Vector3(0, -0.12, -0.46), Vector3(0.3, 0.2, 0.17), 8, 5, pano)
	m.bola(Vector3(0, -0.01, -0.43), Vector3(0.2, 0.1, 0.12), 8, 4, verde.darkened(0.25))
	_prender("Torso", m.pronta(), Transform3D(Basis.IDENTITY, Vector3(0, 1.93, 0.0)))
	# Punhos e tênis.
	for lado: String in ["L", "R"]:
		var pe := Vector3(0.265 if lado == "L" else -0.265, 0, -0.03)
		var punho := _repouso("Fist." + lado)
		m = Malha.new()
		m.vara(punho.lerp(_repouso("LowerArm." + lado), 0.2), punho, 0.14, 0.14, 8, escuro)
		_calcar("LowerArm." + lado, m.pronta())
		m = Malha.new()
		m.caixa(Vector3(pe.x, 0.015, pe.z + 0.1), Vector3(0.3, 0.1, 0.56), Color("dfe3ea"))
		m.caixa(Vector3(pe.x, 0.13, pe.z + 0.06), Vector3(0.27, 0.14, 0.46), escuro)
		m.caixa(Vector3(pe.x, 0.13, pe.z + 0.1), Vector3(0.285, 0.05, 0.16), verde)
		_calcar("Foot." + lado, m.pronta())
	# Correia da espada, bolso do moletom e pochete.
	m = Malha.new()
	m.vara(Vector3(-0.27, 1.86, 0.24), Vector3(0.24, 1.14, 0.38), 0.045, 0.045, 4, escuro)
	m.caixa(Vector3(-0.02, 1.49, 0.365), Vector3(0.12, 0.1, 0.05), verde.darkened(0.2))
	_prender("Torso", m.pronta(), Transform3D.IDENTITY)
	m = Malha.new()
	m.caixa(Vector3(0.34, 0.95, 0.12), Vector3(0.16, 0.24, 0.26), escuro)
	m.caixa(Vector3(0.425, 1.0, 0.12), Vector3(0.02, 0.05, 0.2), verde.darkened(0.2))
	_prender("Hips", m.pronta(), Transform3D.IDENTITY)
	_nas_costas = _prender("Torso", Fininho.malha(), Transform3D.IDENTITY)
	_tamanho_da_espada = 1.0
	_embainhar()
	_na_espada = MeshInstance3D.new()
	_na_espada.mesh = Fininho.malha()
	_na_espada.material_override = _corpo.material_override
	_na_espada.material_overlay = _corpo.material_overlay
	_na_espada.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_na_espada.hide()
	_esqueleto.add_child(_na_espada)


## Onde o osso fica no desenho do corpo, de braços abertos. O repouso do
## esqueleto é outra pose, a de corrida.
func _repouso(osso: String) -> Vector3:
	return _corpo.skin.get_bind_pose(_vinculo(_corpo.skin, osso)).affine_inverse().origin


## Peça que veste o corpo, nas medidas do desenho dele.
func _calcar(osso: String, malha: Mesh) -> void:
	_prender(osso, malha, Transform3D.IDENTITY).transform = _corpo.skin.get_bind_pose(_vinculo(_corpo.skin, osso))


## Mais comprida e, na metade disso, mais grossa; na mão e nas costas.
func crescer_espada(tamanho: float) -> void:
	if _nas_costas == null or tamanho == _tamanho_da_espada:
		return
	_tamanho_da_espada = tamanho
	_embainhar()


## Nas costas, o cabo fica acima do ombro direito e a lâmina desce, com o gume
## para cima; quanto mais comprida, mais deitada, para não encostar no chão.
func _embainhar() -> void:
	var deita := lerpf(0.78, 1.1, clampf((_tamanho_da_espada - 1.0) / 0.5, 0.0, 1.0))
	var onde := Transform3D(Basis(Vector3.BACK, deita + PI), Vector3(-0.52, 1.96, -0.64))
	_nas_costas.transform = _esqueleto.get_bone_global_rest(_ossos["Torso"]).affine_inverse() * onde.scaled_local(_escala_da_espada() * 1.15)


func _escala_da_espada() -> Vector3:
	var grossa := 1.0 + (_tamanho_da_espada - 1.0) * 0.5
	return Vector3(grossa, _tamanho_da_espada, grossa)


func golpear(tipo: int, dura: float) -> void:
	_golpe = tipo
	_golpe_t = 0.0
	_golpe_dura = dura


func sacar_fininho(sim: bool) -> void:
	if _nas_costas == null:
		return
	if sim and not _sacado:
		_postura = {}
	_sacado = sim
	# Para a mão ela só passa em `_esgrimir()`, já na pose certa.
	if not sim:
		_nas_costas.show()
		_na_espada.hide()


func fio() -> Array[Vector3]:
	if _na_espada == null or not _na_espada.visible:
		return []
	var t := _na_espada.global_transform
	return [t * Vector3(0, 0.4, 0), t * Vector3(0, 1.7, 0)]


## Vira a mão para os dedos darem a volta no cabo, o polegar para o lado da
## lâmina, e devolve o meio da palma, que é por onde o cabo passa.
func _fechar_no_cabo(lado: String, lamina: Vector3) -> Vector3:
	var mao: int = _ossos["Fist." + lado]
	var punho := _esqueleto.get_bone_global_pose(mao).origin
	var braco := (punho - _esqueleto.get_bone_global_pose(_ossos["LowerArm." + lado]).origin).normalized()
	var dedos := braco.slide(lamina)
	dedos = Vector3.UP.slide(lamina).normalized() if dedos.length() < 0.1 else dedos.normalized()
	_girar(mao, Basis(dedos.cross(lamina), dedos, lamina))
	return punho + dedos * MEIO_DA_PALMA


## Por cima da corrida: tronco, braços, pernas e a lâmina na mão.
func _esgrimir(dt: float) -> void:
	if not _sacado:
		_cena.position.y = 0.0
		_antes.clear()
		_emenda = 0.0
		return
	if _golpe != GolpesDeEspada.Tipo.GUARDA:
		_golpe_t += dt / _golpe_dura
		if _golpe_t >= 1.0:
			_golpe = GolpesDeEspada.Tipo.GUARDA
	var inteira := PosesDeEspada.pose(_golpe, _golpe_t)
	if not inteira.is_empty():
		_mover_o_corpo(inteira)
		_emendar(inteira.lamina, 1.0 - exp(-60.0 * dt))
		_emenda = EMENDA
		_postura.clear()
		_por_na_mao(_lamina, dt)
		return
	var alvo := GolpesDeEspada.pose(_golpe, minf(_golpe_t, 1.0))
	if _postura.is_empty():
		_postura = alvo.duplicate()
	# Passa de um golpe ao outro sem estalo; o giro não volta para trás.
	var k := 1.0 - exp(-(45.0 if _golpe != GolpesDeEspada.Tipo.GUARDA else 14.0) * dt)
	for chave: String in ["cabo", "lamina", "torce", "inclina", "agacha"]:
		_postura[chave] = lerp(_postura[chave], alvo[chave], k)
	_postura.gira = alvo.gira
	_cena.rotation += Vector3(_postura.inclina, _postura.gira, 0)
	var parado := 1.0 - _correndo
	_cena.position.y = -0.1 * _postura.agacha * parado
	for nome: String in ["Abdomen", "Torso"]:
		var osso: int = _ossos[nome]
		_girar(osso, Basis(Vector3.UP, _postura.torce * 0.5) * _esqueleto.get_bone_global_pose(osso).basis.orthonormalized())
	if parado > 0.05:
		# Base de esgrima: pé esquerdo na frente, direito atrás, joelhos dobrados.
		var bacia: int = _ossos["Body_2"]
		_esqueleto.set_bone_pose_position(bacia, _esqueleto.get_bone_pose_position(bacia) + _para_o_osso(bacia, Vector3(0, -0.3 * _postura.agacha, 0)) * parado)
		_levar_pe("L", Vector3(0.36, 0.1 * _postura.agacha, 0.4 * _postura.agacha), parado)
		_levar_pe("R", Vector3(-0.36, 0.1 * _postura.agacha, -0.42 * _postura.agacha), parado)
	_levar_mao(_postura.cabo, 1.0, "R")
	# A outra mão chega ao cabo, ou sai dele, sem estalo.
	if alvo.duas_maos != _duas_maos:
		_duas_maos = alvo.duas_maos
		_emenda = EMENDA
	if alvo.duas_maos:
		# A segunda mão pega o cabo logo abaixo da primeira.
		_levar_mao(_postura.cabo - _postura.lamina.normalized() * 0.22, 1.0, "L")
		_fechar_no_cabo("L", _postura.lamina.normalized())
	else:
		# A outra mão abre para o lado contrário e dá o equilíbrio.
		_levar_mao(Vector3(0.85, 1.35 + 0.3 * _postura.agacha, -0.3), 0.85, "L")
	_emenda = maxf(0.0, _emenda - dt)
	_emendar(_postura.lamina.normalized(), k if _emenda > 0.0 else 1.0)
	_por_na_mao(_lamina, dt)


## Golpe de corpo inteiro. Correndo, as pernas seguem correndo e só o tronco golpeia.
func _mover_o_corpo(d: Dictionary) -> void:
	var parado := 1.0 - _correndo
	_cena.position.y = 0.0
	var bacia := Quaternion.IDENTITY.slerp(d.bacia, parado)
	for par: Array in [["Hips", bacia], ["Abdomen", bacia.slerp(d.peito, 0.5)], ["Torso", d.peito], ["Head", Quaternion.IDENTITY.slerp(d.cabeca, 0.6)]]:
		var osso: int = _ossos[par[0]]
		_girar(osso, Basis(par[1]) * _esqueleto.get_bone_global_rest(osso).basis.orthonormalized())
	if parado > 0.05:
		var chao := _esqueleto.get_bone_global_rest(_ossos["Foot.R"]).origin.y
		var perna := _esqueleto.get_bone_global_rest(_ossos["UpperLeg.R"]).origin.y - chao
		var osso: int = _ossos["Body_2"]
		_esqueleto.set_bone_pose_position(osso, _esqueleto.get_bone_pose_position(osso) + _para_o_osso(osso, d.desce * perna) * parado)
		_levar_pe("L", d.pe_l * perna + Vector3(0.1, chao, 0), parado)
		_levar_pe("R", d.pe_r * perna + Vector3(-0.1, chao, 0), parado)
	for lado: String in ["L", "R"]:
		_apontar("UpperArm." + lado, "LowerArm." + lado, d["UpperArm." + lado])
		_apontar("LowerArm." + lado, "Fist." + lado, d["LowerArm." + lado])


## Vira um osso até o seguinte ficar no rumo pedido.
func _apontar(de: String, para: String, rumo: Vector3) -> void:
	var osso := _esqueleto.get_bone_global_pose(_ossos[de])
	var ponta := _esqueleto.get_bone_global_pose(_ossos[para]).origin
	_girar(_ossos[de], Basis(Quaternion((ponta - osso.origin).normalized(), rumo)) * osso.basis.orthonormalized())


## Leva o corpo e a lâmina da pose anterior para a de agora; com 1, vai de uma vez.
func _emendar(lamina: Vector3, k: float) -> void:
	for osso in _esqueleto.get_bone_count():
		var agora := _esqueleto.get_bone_pose_rotation(osso)
		if k < 1.0 and _antes.has(osso):
			agora = (_antes[osso] as Quaternion).slerp(agora, k)
			_esqueleto.set_bone_pose_rotation(osso, agora)
		_antes[osso] = agora
	# Lâminas opostas não têm caminho do meio: aí ela vira de uma vez.
	_lamina = _lamina.slerp(lamina, k) if k < 1.0 and _lamina.dot(lamina) > -0.95 else lamina


## A lâmina só desce até a ponta chegar perto do chão, mesmo com o corpo inclinado.
func _acima_do_chao(y: Vector3) -> Vector3:
	var daqui_para_ca := global_transform.affine_inverse() * _esqueleto.global_transform
	var gira := daqui_para_ca.basis.orthonormalized()
	var punho := daqui_para_ca * _esqueleto.get_bone_global_pose(_ossos["Fist.R"]).origin
	var comprida := 1.8 * 1.15 * _tamanho_da_espada * daqui_para_ca.basis.get_scale().y
	var desce := maxf((PONTA_BAIXA - punho.y) / comprida, -0.95)
	var rumo := gira * y
	if rumo.y >= desce:
		return y
	var deitada := Vector2(rumo.x, rumo.z).normalized() * sqrt(1.0 - desce * desce)
	return (gira.inverse() * Vector3(deitada.x, desce, deitada.y)).normalized()


## O gume vai na frente do corte; em guarda, aponta para a frente e para baixo.
func _virar_o_gume(y: Vector3, dt: float) -> Vector3:
	var gira := (global_transform.affine_inverse() * _esqueleto.global_transform).basis.orthonormalized()
	var lamina := (gira * y).normalized()
	var anda := lamina - _lamina_antes
	_fio = (Quaternion(_lamina_antes, lamina) * _fio).slide(lamina)
	# O gume nunca fica na linha da lâmina: sem isto, a espada sumiria.
	_fio = _fio.normalized() if _fio.length() > 0.01 else (Vector3.RIGHT if absf(lamina.x) < 0.9 else Vector3.BACK).cross(lamina).normalized()
	_lamina_antes = lamina
	var quer := _fio
	if _golpe in GUME_A_FRENTE:
		quer = (gira * Vector3.RIGHT).cross(lamina)
	elif anda.length() > CORTANDO * dt:
		quer = anda.slide(lamina)
	if quer.length() > 0.01:
		_fio = _fio.rotated(lamina, _fio.signed_angle_to(quer.normalized(), lamina) * (1.0 - exp(-60.0 * dt)))
	return (gira.inverse() * _fio).slide(y).normalized()


func _por_na_mao(y: Vector3, dt: float) -> void:
	if _golpe != GolpesDeEspada.Tipo.FINCA:
		y = _acima_do_chao(y)
	var palma := _fechar_no_cabo("R", y)
	var dorso := -_virar_o_gume(y, dt)
	_na_espada.transform = Transform3D(Basis(dorso, y, dorso.cross(y)).scaled_local(_escala_da_espada() * 1.15), palma + y * 0.04)
	_na_espada.show()
	_nas_costas.hide()


func guardando() -> bool:
	return _guarda != float(guardado)


func _guardar(dt: float) -> void:
	var antes := _guarda
	_guarda = move_toward(_guarda, float(guardado), dt / GUARDAR)
	if antes < PRENDE_EM and _guarda >= PRENDE_EM:
		_tranco = 1.0
	_tranco = maxf(0.0, _tranco - dt * 5.0)
	_solto.visible = _guarda > 0.0 and _outra == null
	_corpo.mesh = _outra if _outra != null else _malha_livre if _solto.visible else _malha
	if not _solto.visible:
		return
	var vai := smoothstep(RODA_ATE, PRENDE_EM, _guarda)
	var peso := smoothstep(0.0, 0.18, _guarda) * (1.0 - smoothstep(PRENDE_EM, 1.0, _guarda))
	if peso > 0.001:
		var mao := _esqueleto.get_bone_global_pose(_ossos["Fist.R"]).origin
		# Por cima do ombro, e não por dentro da cabeça.
		var alvo := MAO_NO_ALTO.lerp(MAO_NO_OMBRO, vai) + Vector3(-0.15, 0.4, 0) * sin(vai * PI)
		_levar_mao(mao.lerp(alvo, peso), peso, "R")
	var roda := smoothstep(0.1, RODA_ATE, _guarda) * VOLTAS * TAU
	var na_mao := _esqueleto.get_bone_global_pose(_ossos["Fist.R"]) * _na_mao
	var em_pe := Transform3D(Basis(Vector3.BACK, 0.0).scaled(Vector3.ONE * 1.35), na_mao.origin)
	na_mao = na_mao.interpolate_with(em_pe, smoothstep(0.0, 0.18, _guarda))
	na_mao.basis = na_mao.basis * Basis(Vector3.BACK, roda)
	var osso := _esqueleto.get_bone_global_pose(_ossos["Torso"]) * _esqueleto.get_bone_global_rest(_ossos["Torso"]).affine_inverse()
	var costas := osso * Transform3D(Basis(Vector3.BACK, 0.65).scaled(Vector3.ONE * 1.35 * (1.0 + 0.25 * sin(_tranco * PI))), NAS_COSTAS)
	_solto.transform = na_mao.interpolate_with(costas, vai)


## Sem sombra nem peso: piteira, papel com a emenda e a torcida, tudo em +z.
func _enrolar() -> void:
	var m := Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0, FILTRO * 0.6), 0.042, 0.048, 8, Color("d9a860"))
	m.vara(Vector3(0, 0, FILTRO * 0.6 - 0.012), Vector3(0, 0, FILTRO * 0.6 + 0.012), 0.051, 0.052, 8, Color("a87a3e"))
	m.vara(Vector3(0, 0, FILTRO * 0.6), Vector3(0, 0, BASEADO), 0.048, 0.078, 8, Color("f4e6c4"))
	# A emenda da seda, em espiral curta.
	m.vara(Vector3(0, 0.047, FILTRO * 0.7), Vector3(0.035, 0.07, BASEADO - 0.02), 0.009, 0.011, 4, Color("d6c091"))
	_papel.mesh = m.pronta()
	m = Malha.new()
	m.vara(Vector3.ZERO, Vector3(0, 0, 0.05), 0.078, 0.038, 8, Color("e6d3a6"))
	m.vara(Vector3(0, 0, 0.045), Vector3(0.022, 0.018, 0.13), 0.028, 0.006, 5, Color("d6c091"))
	_torcida.mesh = m.pronta()
	m = Malha.new()
	m.vara(Vector3(0, 0, -0.025), Vector3(0, 0, 0.005), 0.08, 0.08, 8, Color("77706a"))
	m.vara(Vector3(0, 0, 0.005), Vector3(0, 0, 0.045), 0.076, 0.045, 8, Color("ff7a2f"))
	m.bola(Vector3(0, 0, 0.042), Vector3(0.036, 0.036, 0.022), 6, 4, Color("ffc04a"))
	_brasa.mesh = m.pronta()
	m = Malha.new()
	m.caixa(Vector3(0, 0.03, 0), Vector3(0.14, 0.17, 0.08), Color("3fa9e8"))
	m.caixa(Vector3(0, 0.135, 0), Vector3(0.13, 0.05, 0.085), Color("c9d3dc"))
	m.caixa(Vector3(-0.035, BICO, 0), Vector3(0.04, 0.03, 0.06), Color("6b737c"))
	_isqueiro.mesh = m.pronta()
	_fogo.mesh = _labareda()
	var fogo := ShaderMaterial.new()
	fogo.shader = preload("res://shaders/chama.gdshader")
	fogo.set_shader_parameter("forca", 1.0)
	# Desenhada por cima da fumaça e do papel, senão a ponta a esconderia.
	fogo.render_priority = 1
	_fogo.material_override = fogo
	_montar_seda()
	_tinta_da_brasa.set_shader_parameter("cor_pisca", Color("4a3326"))
	for no: MeshInstance3D in [_papel, _torcida, _brasa, _isqueiro, _fogo]:
		if no != _fogo:
			no.material_override = _tinta_da_brasa if no == _brasa else Malha.material()
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_baseado.add_child(_papel)
	_baseado.add_child(_torcida)
	_baseado.add_child(_brasa)
	_baseado.hide()
	_esqueleto.add_child(_baseado)
	_isqueiro.hide()
	_fogo.hide()
	_seda.hide()
	for no: Node3D in [_isqueiro, _fogo, _seda]:
		_esqueleto.add_child(no)


## Uma gota em pé, no plano XY, com as medidas que o shader da chama espera.
static func _labareda() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var andares := 10
	for i in andares:
		var cantos: Array[Vector2] = []
		for par: Array in [[i, -1.0], [i, 1.0], [i + 1, 1.0], [i + 1, -1.0]]:
			cantos.append(Vector2(par[1], float(par[0]) / andares))
		for k: int in [0, 1, 2, 0, 2, 3]:
			var uv := cantos[k]
			var largura := 0.085 * sqrt(maxf(sin(PI * (0.18 + 0.82 * uv.y)), 0.0)) * (1.0 - 0.45 * uv.y)
			st.set_uv(uv)
			st.add_vertex(Vector3(uv.x * largura, uv.y * ALTURA_DA_CHAMA, 0))
	return st.commit()


## A seda aberta, com a erva no meio e a piteira numa ponta, deitada em x.
func _montar_seda() -> void:
	var m := Malha.new()
	m.caixa(Vector3.ZERO, Vector3(0.56, 0.2, 0.012), Color("f4e6c4"))
	m.caixa(Vector3(0, 0.092, 0.002), Vector3(0.56, 0.016, 0.012), Color("d6c091"))
	m.vara(Vector3(-0.31, -0.01, 0.035), Vector3(-0.2, -0.01, 0.035), 0.036, 0.036, 8, Color("d9a860"))
	var papel := MeshInstance3D.new()
	papel.mesh = m.pronta()
	m = Malha.new()
	for i in 9:
		var x := -0.16 + 0.05 * i
		m.bola(Vector3(x, -0.01 + 0.014 * sin(i * 2.4), 0.028), Vector3(0.042, 0.036, 0.03), 5, 4, Color("6fae3c") if i % 3 else Color("4c8a32"))
	_erva.mesh = m.pronta()
	for no: MeshInstance3D in [papel, _erva]:
		no.material_override = Malha.material()
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_seda.add_child(no)


## Preso ao osso da cabeça, mas nas medidas do desenho do corpo.
func _montar_rosto() -> void:
	_rosto = BoneAttachment3D.new()
	_esqueleto.add_child(_rosto)
	_rosto.bone_name = "Head"
	var cabeca := Node3D.new()
	cabeca.transform = _pele.get_bind_pose(_vinculo(_pele, "Head"))
	_rosto.add_child(cabeca)
	var olho := Malha.new()
	var resto := Malha.new()
	for lado: float in [-1.0, 1.0]:
		# Maior que o olho de sempre e para fora: tem de se ver da câmera.
		olho.bola(Vector3(lado * 0.2, 0, 0), Vector3(0.15, 0.1, 0.11), 10, 6, Oculos.BRANCO)
		resto.bola(Vector3(lado * 0.2, -0.015, 0.09), Vector3(0.045, 0.045, 0.035), 7, 4, Color("2b1d1a"))
		resto.bola(Vector3(lado * 0.2, 0.075, 0), Vector3(0.165, 0.055, 0.12), 8, 4, PELE.darkened(0.12))
	_olhos.mesh = olho.pronta()
	_palpebras.mesh = resto.pronta()
	_tinta_do_olho.set_shader_parameter("cor_pisca", Oculos.VERMELHO)
	_olhos.material_override = _tinta_do_olho
	_palpebras.material_override = Malha.material()
	_oculos.material_override = Malha.material()
	for no: MeshInstance3D in [_olhos, _palpebras, _oculos]:
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cabeca.add_child(no)
	for no: MeshInstance3D in [_olhos, _palpebras]:
		no.position = Vector3(0, 2.555, 0.49)
	avermelhar(0.0)


## De 0, o olho de sempre, a 1, todo vermelho e saltado.
func avermelhar(quanto: float) -> void:
	_olhos.visible = quanto > 0.02 and _estilo < 0
	_palpebras.visible = _olhos.visible
	_tinta_do_olho.set_shader_parameter("pisca", quanto)
	var cresce := smoothstep(0.0, 0.35, quanto)
	_olhos.scale = Vector3(1, 1, lerpf(0.6, 1.0, cresce))
	_palpebras.scale = _olhos.scale


## O estilo em `Oculos.ESTILOS`, ou -1 para tirar.
func por_oculos(estilo: int) -> void:
	if estilo == _estilo:
		return
	_estilo = estilo
	_oculos.visible = estilo >= 0
	if estilo >= 0:
		_oculos.mesh = Oculos.desenhar(estilo)
		avermelhar(0.0)


func sentar(sim: bool, ja := false, de_rua := false) -> void:
	if sim:
		_de_rua = de_rua
	sentado = sim
	tragada = 0.0
	fumada.isqueiro = 0.0
	fumada.sopra = 0.0
	fumada.bolando = 0.0
	if ja:
		_no_banco = float(sim)
		_baseado.visible = sim


func _boca() -> Vector3:
	return _esqueleto.get_bone_global_pose(_ossos["Head"]) * _pele.get_bind_pose(_vinculo(_pele, "Head")) * BOCA


func boca() -> Vector3:
	return _esqueleto.global_transform * _boca()


## Quadril no banco, pés no chão, uma mão no joelho e a outra no baseado.
func _sentar(dt: float) -> void:
	_no_banco = move_toward(_no_banco, float(sentado), dt * 2.5)
	_baseado.visible = fuma and _sono <= 0.0 and _no_banco > 0.0 and _guarda >= 1.0
	if _no_banco <= 0.0:
		_seda.hide()
		_isqueiro.hide()
		_fogo.hide()
		return
	var peso := smoothstep(0.0, 1.0, _no_banco)
	var bacia: int = _ossos["Body_2"]
	var desce := _esqueleto.get_bone_global_pose(_ossos["UpperLeg.L"]).origin.y - (QUADRIL_NO_ASSENTO if _de_rua else QUADRIL_NO_BANCO)
	_esqueleto.set_bone_pose_position(bacia, _esqueleto.get_bone_pose_position(bacia) + _para_o_osso(bacia, Vector3(0, -desce * peso, 0)))
	_deitar(brinca.deita * peso)
	if fumada.sopra > 0.0:
		for osso: String in ["Neck", "Head"]:
			_girar(_ossos[osso], Basis(Vector3.RIGHT, -0.17 * fumada.sopra) * _esqueleto.get_bone_global_pose(_ossos[osso]).basis.orthonormalized())
	var boca_agora := _boca()
	# Virado para o lado de fora, senão a câmera de cima só veria a ponta; na
	# hora de acender vai mais para a frente, ao alcance da outra mão.
	var rumo := Basis(Vector3.UP, lerpf(-0.75, 0.6, fumada.isqueiro)) * Vector3.BACK
	var ponta := boca_agora + rumo * _comprido()
	for lado: String in ["R", "L"]:
		var s := Vector3(1.0 if lado == "L" else -1.0, 1, 1)
		_levar_pe(lado, (PE_NO_ASSENTO if _de_rua else PE_SENTADO).lerp(brinca.pe, brinca.pes) * s, peso)
		if lado == "R" and _guarda < 1.0:
			continue
		var alvo := MAO_NO_JOELHO * s + (Vector3(0, -0.16, -0.04) if _de_rua else Vector3.ZERO)
		var jeito := Basis()
		if lado == "R":
			var na_boca := _mao_assim(rumo, Vector3(0.15, 1, 0))
			alvo = _na_conversa(lado, alvo).lerp(boca_agora - na_boca * (ENTRE_OS_DEDOS - Vector3(FILTRO, 0, 0)), tragada)
			if fuma:
				jeito = _mao_assim(Vector3(-0.7, 0.62, 0.3), Vector3(0.1, -0.2, 1)).slerp(na_boca, tragada)
		else:
			alvo = _na_conversa(lado, alvo)
			if fumada.isqueiro > 0.0:
				jeito = _mao_assim(Vector3(-0.2, 0, -1), Vector3(-1, 0, 0.2))
				# A mão vem por baixo do isqueiro, que `_segurar` põe sob a ponta.
				var tela := _camera()
				var pega_em := _pe_da_chama(ponta) - tela.y * (BICO + 0.22) + tela.x * 0.08 + tela.z * 0.12
				alvo = alvo.lerp(pega_em - jeito * SEGURA, fumada.isqueiro)
		var bola: float = fumada.bolando
		if bola > 0.0:
			# Os dedos vão e vêm, uma mão ao contrário da outra.
			var vai := sin(_respira * 24.0) * s.x * smoothstep(0.1, 0.3, fumada.enrolado)
			var junto := _onde_bola() + Vector3(s.x * 0.36, -0.17 + 0.03 * vai, -0.16 + 0.025 * vai)
			alvo = alvo.lerp(junto, bola)
			jeito = jeito.orthonormalized().slerp(_mao_assim(Vector3(s.x * 0.5, -0.2, 1), Vector3(-s.x * 0.7, 0.55, 0.45)), bola)
		alvo = alvo.lerp(brinca.mao * s, brinca.maos)
		var mao := _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
		_levar_mao(mao.lerp(alvo, peso), peso, lado)
		if (lado == "R" and fuma) or (lado == "L" and fumada.isqueiro > 0.0) or bola > 0.0:
			var gira := peso if lado == "R" else peso * maxf(smoothstep(0.0, 0.6, fumada.isqueiro), bola)
			var punho := _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).basis.orthonormalized()
			_girar(_ossos["Fist." + lado], punho.slerp(jeito, gira))
	_segurar()
	_conviver(dt)
	_cochilar(dt)


func _onde_bola() -> Vector3:
	return NA_BOLA + Vector3(0, QUADRIL_NO_ASSENTO - QUADRIL_NO_BANCO if _de_rua else 0.0, 0)


## Inclina as costas a partir da cintura; o pescoço devolve parte do olhar.
func _deitar(quanto: float) -> void:
	if absf(quanto) < 0.001:
		return
	for par: Array in [["Abdomen", 0.45], ["Torso", 0.55], ["Neck", -0.3], ["Head", -0.3]]:
		var osso: int = _ossos[par[0]]
		_girar(osso, Basis(Vector3.RIGHT, quanto * par[1]) * _esqueleto.get_bone_global_pose(osso).basis.orthonormalized())


## Um ponto do mundo visto pelo esqueleto, para pôr mão ou pé nele.
func daqui(onde: Vector3) -> Vector3:
	return _esqueleto.global_transform.affine_inverse() * onde


func _levar_os_dois(mao_ate: Vector3, pe_ate: Vector3, lado: String, peso: float) -> void:
	_levar_pe(lado, pe_ate, peso)
	if lado == "R" and _guarda < 1.0:
		return
	var agora := _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
	_levar_mao(agora.lerp(mao_ate, peso), peso, lado)


## No ar, pousando ou na escada: o corpo inteiro ajuda.
func _aventurar(dt: float) -> void:
	_brincou += dt
	var voa: float = smoothstep(0.0, 1.0, _pulinho.voa)
	var agacha: float = _pulinho.agacha
	var sobe: float = smoothstep(0.0, 1.0, _pulinho.sobe)
	if voa + agacha + sobe <= 0.0:
		return
	if agacha > 0.0:
		var bacia: int = _ossos["Body_2"]
		_esqueleto.set_bone_pose_position(bacia, _esqueleto.get_bone_pose_position(bacia) + _para_o_osso(bacia, Vector3(0, -0.55, -0.22) * agacha))
	_deitar(0.75 * agacha + 0.22 * voa * brinca.encolhe + 0.12 * sobe)
	for lado: String in ["R", "L"]:
		var s := 1.0 if lado == "L" else -1.0
		var ombro := _esqueleto.get_bone_global_pose(_ossos["UpperArm." + lado]).origin
		if voa > 0.0:
			# Os braços remam no ar, um atrasado do outro.
			var a := _brincou * 9.0 + s * 0.7
			_levar_os_dois(ombro + Vector3(s * 0.72, 0.42 + 0.2 * sin(a), 0.1 + 0.2 * cos(a)),
				Vector3(s * 0.24, 0.1, 0.34).lerp(Vector3(s * 0.26, 0.6, 0.36 + s * 0.08), brinca.encolhe), lado, voa)
		if agacha > 0.0:
			_levar_os_dois(ombro + Vector3(s * 0.62, -0.42, 0.42), Vector3(s * 0.3, 0.05, 0.06), lado, agacha)
		if sobe > 0.0:
			# Pé e mão trocados; quem segura desce junto com o degrau, quem solta busca o de cima.
			var parte := func(atraso: float) -> float:
				var u := fposmod(brinca.degrau + atraso, 1.0)
				return lerpf(1.0, -1.0, u / 0.6) if u < 0.6 else lerpf(-1.0, 1.0, smoothstep(0.0, 1.0, (u - 0.6) / 0.4))
			var de_la := 0.0 if lado == "L" else 0.5
			_levar_os_dois(Vector3(s * 0.42, ombro.y + 0.12 + 0.28 * parte.call(de_la), 0.5),
				Vector3(s * 0.22, 0.38 + 0.28 * parte.call(de_la + 0.5), 0.34), lado, sobe)


## Amarelinha: num pé só, o outro dobra para trás; nos dois, as pernas abrem.
## Os braços abrem para equilibrar.
func _brincar(dt: float) -> void:
	for nome: String in _pulinho:
		_pulinho[nome] = move_toward(_pulinho[nome], brinca[nome], dt * 9.0)
	_aventurar(dt)
	var um: float = _pulinho.um_pe
	var dois: float = _pulinho.abertos
	if um + dois <= 0.0:
		return
	for lado: String in ["R", "L"]:
		var s := 1.0 if lado == "L" else -1.0
		var alvo := Vector3(s * 0.46, 0.05, 0.05)
		if um > dois:
			alvo = Vector3(0.2, 0.62, -0.42) if lado == "L" else Vector3(-0.06, 0.05, 0.05)
		_levar_pe(lado, alvo, maxf(um, dois))
		if lado == "R" and _guarda < 1.0:
			continue
		var ombro := _esqueleto.get_bone_global_pose(_ossos["UpperArm." + lado]).origin
		var mao := _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
		_levar_mao(mao.lerp(ombro + Vector3(s * 0.75, 0.05 + 0.2 * um, 0.15), maxf(um, dois)), maxf(um, dois), lado)


## O quanto o baseado ainda tem, da boca à brasa.
func _comprido() -> float:
	return BASEADO * (1.0 - 0.5 * fumada.queimou)


## A mão com as costas para `costas` e os dedos o mais perto que der de `dedos`.
func _mao_assim(costas: Vector3, dedos: Vector3) -> Basis:
	var x := costas.normalized()
	var y := dedos.slide(x).normalized()
	return Basis(x, y, x.cross(y))


## Para onde ficam a direita, o alto e a frente da tela, vistos do esqueleto.
func _camera() -> Basis:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Basis()
	return _esqueleto.global_basis.orthonormalized().inverse() * camera.global_basis.orthonormalized()


## O pé da chama: logo abaixo da ponta do papel na tela, à frente das mãos.
func _pe_da_chama(ponta: Vector3) -> Vector3:
	var tela := _camera()
	return ponta - tela.y * ALTURA_DA_CHAMA * 0.6 + tela.z * 0.18


## O baseado e o isqueiro são presos às mãos, nunca ao pulso.
func _segurar() -> void:
	var direita := _esqueleto.get_bone_global_pose(_ossos["Fist.R"]).orthonormalized()
	_baseado.transform = direita * Transform3D(Basis(Vector3.UP, PI * 0.5), ENTRE_OS_DEDOS - Vector3(FILTRO, 0, 0))
	_bolar()
	_papel.scale.z = _comprido() / BASEADO
	_torcida.position.z = _comprido()
	_torcida.visible = fumada.acesa <= 0.0
	_brasa.position.z = _comprido()
	_brasa.visible = fumada.acesa > 0.0
	# Pega devagar, de escura a viva, e incha só um nada na tragada.
	_tinta_da_brasa.set_shader_parameter("pisca", 1.0 - fumada.acesa)
	_brasa.scale = Vector3.ONE * (1.0 + 0.14 * smoothstep(0.9, 1.0, tragada))
	_isqueiro.visible = _baseado.visible and fumada.isqueiro > 0.02
	var tela := _camera()
	# Sai da mão e vai parar certinho sob a ponta, sem depender do alcance do braço.
	var mao := _esqueleto.get_bone_global_pose(_ossos["Fist.L"]).orthonormalized() * SEGURA
	var ponta := _baseado.transform * Vector3(0, 0, _comprido())
	var bico := mao.lerp(_pe_da_chama(ponta) - tela.y * BICO, smoothstep(0.3, 1.0, fumada.isqueiro))
	_isqueiro.transform = Transform3D(tela.scaled_local(Vector3.ONE * smoothstep(0.0, 0.25, fumada.isqueiro)), bico)
	_fogo.visible = _isqueiro.visible and fumada.chama > 0.0
	var treme := 1.0 + 0.1 * sin(_respira * 31.0) + 0.07 * sin(_respira * 47.0)
	var cresce := maxf(0.01, fumada.chama)
	_fogo.transform = Transform3D(tela.scaled_local(Vector3(cresce, cresce * treme, 1)), bico + tela.y * BICO)


## Enquanto bola, a seda fica entre as mãos, fecha, e o pronto passa à direita.
func _bolar() -> void:
	var bola: float = fumada.bolando
	var feito: float = fumada.enrolado
	_seda.visible = _baseado.visible and bola > 0.5 and feito < 0.7
	if feito < 0.7 and fumada.acesa <= 0.0:
		_baseado.visible = false
	if bola <= 0.0:
		return
	var treme := sin(_respira * 24.0) * smoothstep(0.1, 0.3, feito)
	var onde := _onde_bola() + Vector3(0, 0.012 * treme, 0)
	var tela := _camera()
	# A seda vai fechando de baixo para cima até virar canudo.
	var aberta := 1.0 - 0.75 * smoothstep(0.25, 0.7, feito)
	_seda.transform = Transform3D(tela.scaled_local(Vector3(1, aberta, 1)), onde)
	_erva.visible = feito < 0.45
	if feito < 0.7:
		return
	var deitado := Transform3D(tela * Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.35 * treme), onde - tela.x * BASEADO * 0.55)
	_baseado.transform = _baseado.transform.interpolate_with(deitado, bola)


## Dá algo para as mãos: "croche" ou "skate", com o objeto no colo.
func ocupar(qual: String, malha: Mesh, material: Material) -> void:
	_afazer = qual
	if malha == null:
		return
	if _objeto == null:
		_objeto = MeshInstance3D.new()
		_objeto.material_override = material
		_objeto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_esqueleto.add_child(_objeto)
	_objeto.mesh = malha


func rir() -> void:
	_riso = 1.4


func mao() -> Vector3:
	return _esqueleto.global_transform * (_esqueleto.get_bone_global_pose(_ossos["Fist.L"]).origin + Vector3(0, 0.15, 0.1))


## A mão esquerda conversa e pega coisas; as duas trabalham no que houver.
func _na_conversa(lado: String, alvo: Vector3) -> Vector3:
	var s := 1.0 if lado == "L" else -1.0
	match _afazer:
		"croche":
			alvo = alvo.lerp(Vector3(s * 0.27, 1.34 + 0.05 * sin(_respira * 7.0 + s), 0.66 + 0.05 * cos(_respira * 7.0) * s), 1.0 - _sono)
		"skate":
			# Uma segura, a outra dá petelecos na rodinha.
			var gira := pow(absf(sin(_respira * 2.2)), 3.0) if lado == "R" else 0.0
			alvo = alvo.lerp(Vector3(s * 0.46, 1.3 + 0.18 * gira, 0.62 + 0.16 * gira), 1.0 - _sono)
	if lado == "R" and _afazer == "fumar":
		alvo = alvo.lerp(Vector3(-0.5, 1.42 + 0.03 * sin(_respira * 1.6), 0.66), (1.0 - tragada) * (1.0 - _sono))
	if lado == "L":
		alvo = alvo.lerp(Vector3(0.62 + 0.1 * sin(_respira * 4.1), 1.6 + 0.16 * sin(_respira * 6.3), 0.62), _falou)
		alvo = alvo.lerp(Vector3(0.5, 2.0, 0.75), _estende).lerp(_boca() + Vector3(0.12, -0.3, 0.22), _come)
	return alvo


func _conviver(dt: float) -> void:
	_respira += dt
	_falou = move_toward(_falou, float(falando), dt * 4.0)
	_estende = move_toward(_estende, float(pega == 1), dt * 5.0)
	_come = move_toward(_come, float(pega == 2), dt * 5.0)
	_olhou = lerpf(_olhou, olha, 1.0 - exp(-6.0 * dt))
	_riso = maxf(0.0, _riso - dt)
	if _objeto != null:
		_objeto.position = Vector3(0, 1.3 if _afazer == "croche" else 1.02, 0.72 if _afazer == "croche" else 0.55)
		_objeto.rotation.z = 0.07 * sin(_respira * 7.0) if _afazer == "croche" and _sono <= 0.0 else 0.0
	var ri := minf(1.0, _riso * 3.0)
	var acena := 0.09 * sin(_respira * 9.0) * _falou + ri * (0.12 * sin(_respira * 22.0) - 0.16)
	if absf(_olhou) + _falou + ri < 0.001:
		return
	var vira := Basis(Vector3.UP, _olhou * 0.36) * Basis(Vector3.RIGHT, acena * 0.5)
	for osso: String in ["Neck", "Head"]:
		var qual: int = _ossos[osso]
		_girar(qual, vira * _esqueleto.get_bone_global_pose(qual).basis.orthonormalized())


func _cochilar(dt: float) -> void:
	_sono = move_toward(_sono, float(dormindo), dt * (1.2 if dormindo else 3.0))
	if _sono <= 0.0:
		return
	var peso := smoothstep(0.0, 1.0, _sono)
	var cai := Basis(Vector3.BACK, 0.2 * peso) * Basis(Vector3.RIGHT, (0.3 + 0.07 * sin(_respira * 2.6)) * peso)
	for osso: String in ["Neck", "Head"]:
		var qual: int = _ossos[osso]
		_girar(qual, cai * _esqueleto.get_bone_global_pose(qual).basis.orthonormalized())


func comemorar() -> void:
	_salto = DURACAO_DO_SALTO


## Quanto o salto de comemorar já tirou ele do chão.
func pulo() -> float:
	return _cena.position.y


## A mão esquerda pega o elástico, puxa até o queixo e solta na hora do tiro.
## Dois ossos do modelo que não movem nada carregam o elástico e a semente.
func _puxar_elastico() -> void:
	var garfo := _esqueleto.get_bone_global_pose(_ossos["Fist.R"])
	var solto := garfo * _descanso
	var parte := smoothstep(COMECA_A_PUXAR, TERMINA_DE_PUXAR, _desde_o_tiro / _intervalo) * _mirando
	var puxado := solto.lerp(PUXADO, parte)
	# Depois de solto, o elástico passa do ponto e vibra.
	puxado += (solto - PUXADO).normalized() * 0.4 * exp(-_desde_o_tiro * 22.0) * cos(_desde_o_tiro * 75.0) * _mirando
	_esqueleto.set_bone_global_pose(_ossos["PoleTarget.R"], Transform3D(Basis.IDENTITY, puxado))
	var semente := Basis.IDENTITY.scaled(Vector3.ONE * clampf(parte * 6.0, 0.001, 1.0))
	_esqueleto.set_bone_global_pose(_ossos["PoleTarget.L"], Transform3D(semente, puxado))
	if _mirando > 0.01:
		var mao := _esqueleto.get_bone_global_pose(_ossos["Fist.L"]).origin
		_levar_mao(mao.lerp(puxado, _mirando), _mirando)


## Dobra ombro e cotovelo desse lado para a mão chegar ao ponto.
func _levar_mao(ate: Vector3, peso: float, lado := "L") -> void:
	var braco := _esqueleto.get_bone_global_pose(_ossos["UpperArm." + lado])
	var antebraco := _esqueleto.get_bone_global_pose(_ossos["LowerArm." + lado])
	var mao := _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
	var a := braco.origin.distance_to(antebraco.origin)
	var b := antebraco.origin.distance_to(mao)
	var eixo := ate - braco.origin
	var longe := clampf(eixo.length(), absf(a - b) + 0.01, a + b - 0.01)
	eixo = eixo.normalized()
	var ao_longo := (a * a - b * b + longe * longe) / (2.0 * longe)
	# O cotovelo abre para fora, que é o que a câmera de cima mostra.
	var fora := (antebraco.origin - braco.origin).slide(eixo).normalized().lerp(Vector3(1.0 if lado == "L" else -1.0, -0.25, -0.35).slide(eixo).normalized(), peso).normalized()
	var cotovelo := braco.origin + eixo * ao_longo + fora * sqrt(maxf(a * a - ao_longo * ao_longo, 0.0))
	braco.basis = Basis(Quaternion((antebraco.origin - braco.origin).normalized(), (cotovelo - braco.origin).normalized())) * braco.basis
	_girar(_ossos["UpperArm." + lado], braco.basis)
	antebraco = _esqueleto.get_bone_global_pose(_ossos["LowerArm." + lado])
	mao = _esqueleto.get_bone_global_pose(_ossos["Fist." + lado]).origin
	antebraco.basis = Basis(Quaternion((mao - antebraco.origin).normalized(), (braco.origin + eixo * longe - antebraco.origin).normalized())) * antebraco.basis
	_girar(_ossos["LowerArm." + lado], antebraco.basis)


## Só a rotação: a animação não repõe a escala dos ossos, e gravá-la a cada
## quadro acumula erro até deformar o braço em partidas longas.
func _girar(osso: int, no_esqueleto: Basis) -> void:
	var pai := _esqueleto.get_bone_global_pose(_esqueleto.get_bone_parent(osso)).basis.orthonormalized()
	_esqueleto.set_bone_pose_rotation(osso, (pai.inverse() * no_esqueleto).get_rotation_quaternion())


## Peso do corpo: deita para onde corre, inclina na curva, recua no tiro e salta.
func _balancar(dt: float, ritmo: float) -> void:
	var giro := global_rotation.y
	var virada := wrapf(giro - _giro_antes, -PI, PI) / maxf(dt, 0.001)
	_giro_antes = giro
	_curva = lerpf(_curva, clampf(virada * 0.04, -0.3, 0.3) * _correndo, 1.0 - exp(-10.0 * dt))
	_inclinado = lerpf(_inclinado, 0.14 * signf(ritmo), 1.0 - exp(-10.0 * dt))
	_cena.rotation = Vector3(_inclinado, 0, -_curva)
	_cena.position.z = -0.12 * exp(-_desde_o_tiro * 16.0) * _mirando
	_salto = maxf(0.0, _salto - dt)
	var t := 1.0 - _salto / DURACAO_DO_SALTO
	var alto := sin(t * PI) if _salto > 0.0 else 0.0
	_cena.position.y = alto * 0.7
	_cena.scale = Vector3(1.0 - alto * 0.12, 1.0 + alto * 0.18, 1.0 - alto * 0.12) * ESCALA


func cair() -> void:
	_arvore["parameters/vivo/transition_request"] = "caido"


func levantar() -> void:
	_arvore["parameters/vivo/transition_request"] = "de_pe"
	_correndo = 0.0
	_mirando = 0.0
	avancar(0.0, 0.0, false)


static func _misturas(esqueleto: NodePath) -> AnimationNodeBlendTree:
	var a := AnimationNodeBlendTree.new()
	for par: Array in [["parado", "Idle"], ["corrida", "Run"], ["tiro", "Shoot_OneHanded"], ["queda", "Death"]]:
		var n := AnimationNodeAnimation.new()
		n.animation = par[1]
		a.add_node(par[0], n)
	var mirar := AnimationNodeBlend2.new()
	mirar.filter_enabled = true
	for osso in BRACOS:
		mirar.set_filter_path(NodePath("%s:%s" % [esqueleto, osso]), true)
	var vivo := AnimationNodeTransition.new()
	vivo.xfade_time = 0.12
	vivo.add_input("de_pe")
	vivo.add_input("caido")
	a.add_node("ritmo", AnimationNodeTimeScale.new())
	a.add_node("firme", AnimationNodeTimeScale.new())
	a.add_node("correr", AnimationNodeBlend2.new())
	a.add_node("mirar", mirar)
	a.add_node("vivo", vivo)
	a.connect_node("ritmo", 0, "corrida")
	a.connect_node("firme", 0, "tiro")
	a.connect_node("correr", 0, "parado")
	a.connect_node("correr", 1, "ritmo")
	a.connect_node("mirar", 0, "correr")
	a.connect_node("mirar", 1, "firme")
	a.connect_node("vivo", 0, "mirar")
	a.connect_node("vivo", 1, "queda")
	a.connect_node("output", 0, "vivo")
	return a


## Junta corpo repintado, roupa e estilingue numa superfície só: um desenho em vez de nove.
static func _pintar(corpo: MeshInstance3D, esqueleto: Skeleton3D, tocador: AnimationPlayer, armado: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in corpo.mesh.get_surface_count():
		var parte := corpo.mesh.surface_get_material(s).resource_name
		if parte == "Hair":
			continue
		var dados := corpo.mesh.surface_get_arrays(s)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var normais: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
		var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
		var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
		for t in range(0, indices.size(), 3):
			var meio: Vector3 = (pontos[indices[t]] + pontos[indices[t + 1]] + pontos[indices[t + 2]]) / 3.0
			if parte == "Face" and meio.y < 2.66:
				continue
			st.set_color(_cor(parte, meio))
			for k in 3:
				var i := indices[t + k]
				st.set_normal(normais[i])
				st.set_bones(ossos.slice(i * 4, i * 4 + 4))
				st.set_weights(pesos.slice(i * 4, i * 4 + 4))
				st.add_vertex(pontos[i])
	_vestir(st, _roupa_da_cabeca(), corpo.skin, "Head")
	for lado: float in [-1.0, 1.0]:
		_vestir(st, _chinelo(lado), corpo.skin, "Foot.L" if lado > 0.0 else "Foot.R")
	if not armado:
		st.index()
		return st.commit()
	# O estilingue é desenhado na pose de tiro e trazido de volta para a pose de repouso da mão.
	tocador.play("Shoot_OneHanded")
	tocador.seek(0.0, true)
	var pose := esqueleto.get_bone_global_pose(esqueleto.find_bone("Fist.R"))
	tocador.stop()
	var repouso := corpo.skin.get_bind_pose(_vinculo(corpo.skin, "Fist.R")).affine_inverse()
	_vestir(st, _estilingue(_forquilha(pose.origin)), corpo.skin, "Fist.R", repouso * pose.affine_inverse())
	var forquilha := _forquilha(pose.origin)
	_na_mao = pose.affine_inverse() * forquilha
	_descanso = pose.affine_inverse() * (forquilha * Vector3(0, PONTA.y, -0.1))
	var bolsa := corpo.skin.get_bind_pose(_vinculo(corpo.skin, "PoleTarget.R")).affine_inverse()
	for lado: float in [-1.0, 1.0]:
		_elastico(st, corpo.skin, repouso * pose.affine_inverse() * (forquilha * Vector3(lado * PONTA.x, PONTA.y, 0)), bolsa * Vector3(lado * 0.07, 0, 0))
	var couro := Malha.new()
	couro.caixa(Vector3(0, 0, -0.03), Vector3(0.2, 0.15, 0.08), Color("7a4a2a"))
	_vestir(st, couro, corpo.skin, "PoleTarget.R", bolsa)
	var semente := Malha.new()
	semente.bola(Vector3(0, 0, 0.08), Vector3(0.1, 0.1, 0.13), 6, 4, Color("e8cf94"))
	_vestir(st, semente, corpo.skin, "PoleTarget.L", corpo.skin.get_bind_pose(_vinculo(corpo.skin, "PoleTarget.L")).affine_inverse())
	st.index()
	return st.commit()


static func _cor(parte: String, p: Vector3) -> Color:
	match parte:
		"Shirt":
			return MOLETOM
		"Pants":
			return Color("3d4f8a")
		"Belt":
			return Color("2a9485")
		"Face":
			return BARBA
	if p.y < 0.42:
		return Color("f4efe2")
	if absf(p.x) > 0.5 and absf(p.x) < 1.2 and p.y > 1.5 and p.y < 2.1:
		return MOLETOM
	return PELE


static func _vinculo(pele: Skin, osso: String) -> int:
	for i in pele.get_bind_count():
		if pele.get_bind_name(i) == osso:
			return i
	push_error("Osso sem vínculo: " + osso)
	return 0


static func _vestir(st: SurfaceTool, peca: Malha, pele: Skin, osso: String, para := Transform3D.IDENTITY) -> void:
	var dados := peca.pronta().surface_get_arrays(0)
	var ossos := PackedInt32Array([_vinculo(pele, osso), 0, 0, 0])
	var base := para.basis.orthonormalized()
	for i in dados[Mesh.ARRAY_VERTEX].size():
		st.set_color(dados[Mesh.ARRAY_COLOR][i])
		st.set_normal(base * dados[Mesh.ARRAY_NORMAL][i])
		st.set_bones(ossos)
		st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
		st.add_vertex(para * dados[Mesh.ARRAY_VERTEX][i])


static func _anel(m: Malha, centro: Vector3, y0: float, r0: Vector2, y1: float, r1: Vector2, cor: Color, lados := 10) -> void:
	for i in lados:
		var a := TAU * i / lados
		var b := TAU * (i + 1) / lados
		var fora := Vector3(cos((a + b) * 0.5), 0.3 if r1.x < r0.x else 0.0, sin((a + b) * 0.5))
		m.quadro(
			centro + Vector3(cos(a) * r0.x, y0, sin(a) * r0.y), centro + Vector3(cos(b) * r0.x, y0, sin(b) * r0.y),
			centro + Vector3(cos(b) * r1.x, y1, sin(b) * r1.y), centro + Vector3(cos(a) * r1.x, y1, sin(a) * r1.y), fora, cor)


static func _roupa_da_cabeca() -> Malha:
	var m := Malha.new()
	var c := Vector3(0, 2.78, 0)
	_anel(m, c, 0.0, Vector2(0.60, 0.60), 0.2, Vector2(0.60, 0.60), Color("f6c95c"))
	_anel(m, c, 0.2, Vector2(0.60, 0.60), 0.21, Vector2(0.55, 0.55), Color("f6c95c"))
	_anel(m, c, 0.2, Vector2(0.55, 0.55), 0.42, Vector2(0.44, 0.44), GORRO)
	_anel(m, c, 0.42, Vector2(0.44, 0.44), 0.56, Vector2(0.2, 0.2), GORRO)
	m.caixa(c + Vector3(0, 0.62, 0), Vector3(0.24, 0.2, 0.24), Color("fff4ec"))
	m.caixa(Vector3(0, 2.3, 0.2), Vector3(0.92, 0.26, 0.66), BARBA)
	m.caixa(Vector3(0, 2.14, 0.24), Vector3(0.6, 0.2, 0.5), BARBA)
	m.caixa(Vector3(0, 2.35, 0.54), Vector3(0.24, 0.06, 0.04), Color("d9766a"))
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.2, 2.57, 0.47), Vector3(0.24, 0.15, 0.06), Color("fff4ec"))
		m.caixa(Vector3(lado * 0.2, 2.545, 0.5), Vector3(0.1, 0.1, 0.05), Color("2b1d1a"))
		m.caixa(Vector3(lado * 0.2, 2.65, 0.48), Vector3(0.26, 0.07, 0.1), Color("c98660"))
	return m


static func _chinelo(lado: float) -> Malha:
	var m := Malha.new()
	m.caixa(Vector3(lado * 0.264, 0.0, 0.03), Vector3(0.3, 0.07, 0.56), Color("f6c95c"))
	m.caixa(Vector3(lado * 0.264, 0.13, 0.12), Vector3(0.3, 0.06, 0.1), GORRO)
	return m


static func _forquilha(mao: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, 0.4).scaled(Vector3.ONE * 1.35), mao + Vector3(0, 0, 0.1))


## Fora da mão, com o elástico frouxo entre as pontas.
static func _estilingue_solto() -> ArrayMesh:
	var m := _estilingue(Transform3D.IDENTITY)
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(lado * PONTA.x, PONTA.y, 0), Vector3(lado * 0.07, 0.24, -0.08), 0.03, 0.03, 4, Color("ffd9a0"))
	m.caixa(Vector3(0, 0.23, -0.08), Vector3(0.17, 0.12, 0.05), Color("7a4a2a"))
	return m.pronta()


static func _estilingue(onde: Transform3D) -> Malha:
	var m := Malha.new()
	var madeira := Color("b87440")
	var casca := Color("8a5530")
	m.transformacao = onde
	m.vara(Vector3(0, -0.3, 0), Vector3(0, 0.08, 0), 0.075, 0.085, 6, madeira)
	m.vara(Vector3(0, -0.16, 0), Vector3(0, 0.02, 0), 0.095, 0.095, 6, Color("e8505b"))
	for lado: float in [-1.0, 1.0]:
		m.vara(Vector3(0, 0.05, 0), Vector3(lado * 0.23, 0.22, 0), 0.085, 0.07, 6, madeira)
		m.vara(Vector3(lado * 0.23, 0.2, 0), Vector3(lado * PONTA.x, PONTA.y + 0.05, 0), 0.07, 0.06, 6, madeira)
		m.vara(Vector3(lado * PONTA.x, PONTA.y - 0.05, 0), Vector3(lado * PONTA.x, PONTA.y + 0.03, 0), 0.085, 0.085, 6, casca)
	return m


## Tira entre a forquilha e a bolsa: cada ponta segue um osso, então ela estica.
static func _elastico(st: SurfaceTool, pele: Skin, na_ponta: Vector3, na_bolsa: Vector3) -> void:
	var ponta := _vinculo(pele, "Fist.R")
	var bolsa := _vinculo(pele, "PoleTarget.R")
	const MEIA := 0.045
	for eixo: Vector3 in [Vector3.UP, Vector3.RIGHT]:
		for frente: bool in [true, false]:
			for k: int in ([0, 1, 2, 1, 3, 2] if frente else [0, 2, 1, 1, 2, 3]):
				var desvio := eixo * (MEIA if k % 2 else -MEIA)
				st.set_color(Color("ffd9a0"))
				st.set_normal(Vector3.UP)
				st.set_bones(PackedInt32Array([ponta if k < 2 else bolsa, 0, 0, 0]))
				st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
				st.add_vertex((na_ponta if k < 2 else na_bolsa) + desvio)
