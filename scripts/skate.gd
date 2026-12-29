class_name Skate
extends Node3D
## O skate do Bud: três peças que melhoram, cada uma num jeito de andar.

const PECAS: Array[String] = ["shape", "eixos", "rodas"]
const NOMES := {
	"shape": ["Tábua rachada", "Shape de segunda mão", "Shape de maple", "Shape de bambu", "Shape assinado"],
	"eixos": ["Eixo enferrujado", "Eixo desentortado", "Eixo de alumínio", "Eixo polido", "Eixo dourado"],
	"rodas": ["Roda lascada", "Roda de patins", "Roda macia", "Roda de rua", "Roda neon"],
}
const EFEITOS := { "shape": "O dash volta mais rápido", "eixos": "Arranca e vira melhor", "rodas": "Anda mais rápido" }
const MAXIMO := 4
const PRECOS: Array[int] = [50, 110, 190, 300]
## Peças que o skate já precisa ter ganhado para o Ralado liberar cada nível.
const PARCERIA: Array[int] = [0, 2, 5, 8]
const PINTURAS: Array[Color] = [Color("a87850"), Color("4fc24a"), Color("8e5bd6"), Color("ff7a2f"), Color("ff6bb0")]
const PRECO_PINTURA := 40
const ALTO := 0.24
const ROLAR := 2.6

var niveis := {}
var _corpo := MeshInstance3D.new()
var _idade := 0.0


func _init() -> void:
	_corpo.material_override = Malha.material()
	_corpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_corpo)
	hide()


func montar(novos: Dictionary, pintura: int) -> void:
	niveis = novos.duplicate()
	var m := Malha.new()
	desenhar(m, niveis, PINTURAS[pintura])
	_corpo.mesh = m.pronta()


func rapidez() -> float:
	return 8.4 + 1.0 * niveis.rodas


func arranque() -> float:
	return 16.0 + 4.0 * niveis.eixos


func recarga() -> float:
	return 1.0 - 0.12 * niveis.shape


## Peça ruim treme.
func rolar(dt: float, embalo: float) -> void:
	_idade += dt
	var frouxo: float = (1.0 - (niveis.eixos + niveis.rodas) / 8.0) * minf(1.0, embalo / 5.0)
	_corpo.rotation = Vector3(0.05 * sin(_idade * 31.0), 0.06 * sin(_idade * 23.0), 0.1 * sin(_idade * 27.0)) * frouxo


static func desenhar(m: Malha, n: Dictionary, pintura: Color) -> void:
	var madeira: Color = [Color("8a6a4c"), pintura, pintura, pintura, pintura.lightened(0.12)][n.shape]
	var lixa := Color("5a4636") if n.shape == 0 else Color("2b2636")
	var y := 0.2
	m.caixa(Vector3(0, y, 0), Vector3(0.42, 0.05, 1.0), madeira)
	m.caixa(Vector3(0, y + 0.03, 0), Vector3(0.36, 0.02, 0.96), lixa)
	for ponta: float in [-1.0, 1.0]:
		# A tábua do começo perdeu um pedaço do bico.
		if n.shape == 0 and ponta > 0.0:
			m.caixa(Vector3(-0.1, y + 0.02, 0.56), Vector3(0.18, 0.05, 0.16), madeira)
			continue
		var antes := m.transformacao
		m.transformacao = antes * Transform3D(Basis(Vector3.RIGHT, -0.35 * ponta), Vector3(0, y + 0.045, ponta * 0.6))
		m.caixa(Vector3.ZERO, Vector3(0.4, 0.05, 0.28), madeira)
		m.caixa(Vector3(0, 0.03, 0), Vector3(0.3, 0.02, 0.22), lixa)
		m.transformacao = antes
	if n.shape == 0:
		# Remendo de fita.
		m.caixa(Vector3(0, y + 0.045, -0.12), Vector3(0.45, 0.02, 0.12), Color("d8d2c4"))
	elif n.shape >= 3:
		m.caixa(Vector3(0, y + 0.045, 0), Vector3(0.1, 0.015, 0.8), Tela.OURO if n.shape == 4 else Color("fff4ec"))
	var ferro: Color = [Color("8a4a2a"), Color("8d8798"), Color("b9c4cc"), Color("e4ecf2"), Tela.OURO][n.eixos]
	var roda: Color = [Color("9a8f7c"), Color("e8505b"), Color("fff4ec"), Color("5fd0ff"), Color("c6ff4a")][n.rodas]
	var largo: float = 0.05 + 0.008 * n.rodas
	for z: float in [-0.34, 0.34]:
		m.vara(Vector3(-0.24, 0.09, z), Vector3(0.24, 0.09, z), 0.035, 0.035, 5, ferro)
		m.caixa(Vector3(0, 0.14, z), Vector3(0.14, 0.08, 0.1), ferro)
		for lado: float in [-1.0, 1.0]:
			m.vara(Vector3(lado * (0.27 - largo), 0.09, z), Vector3(lado * (0.27 + largo), 0.09, z), 0.09, 0.09, 8, roda)
