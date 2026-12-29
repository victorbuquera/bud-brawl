extends SceneTree
## Troca parte dos sons de gerar.py por gravações do pacote CC0 "100 CC0 SFX":
## godot --headless --path . -s sons/misturar.gd -- <pasta com os .ogg>

const TAXA := 32000
## Cada som junta gravações: arquivo, volume, quando entra e tom.
const RECEITAS := {
	"bastao": [["wooden_01", 1.0, 0.0, 0.9]],
	"pancada": [["slam_03", 1.0, 0.0, 0.8], ["hit_03", 0.6, 0.0, 1.0]],
	"acerto": [["hit_01", 1.0, 0.0, 1.0]],
	"tesoura": [["metal_02", 1.0, 0.0, 1.1], ["metal_02", 0.7, 0.07, 1.3]],
	"plantar": [["plop_01", 1.0, 0.0, 0.8], ["paper_01", 0.5, 0.02, 0.8]],
	"agua": [["splash_01", 1.0, 0.0, 1.0]],
	"triturar": [["tools_05", 1.0, 0.0, 0.9]],
	"porta": [["door_open", 0.8, 0.0, 1.0], ["bell_03", 0.6, 0.18, 1.0]],
	"caixa": [["bell_02", 1.0, 0.0, 1.0], ["metal_11", 0.5, 0.1, 1.2]],
}


func _initialize() -> void:
	var pasta := OS.get_cmdline_user_args()[0]
	for nome: String in RECEITAS:
		var saida := PackedFloat32Array()
		for camada: Array in RECEITAS[nome]:
			_somar(saida, _ler("%s/%s.ogg" % [pasta, camada[0]], camada[3]), camada[1], int(camada[2] * TAXA))
		_gravar(nome, saida)
	quit()


## Som mono na taxa do jogo, sem o silêncio das pontas.
func _ler(arquivo: String, tom: float) -> PackedFloat32Array:
	var ogg := AudioStreamOggVorbis.load_from_file(arquivo)
	var toca := ogg.instantiate_playback()
	toca.start()
	var bruto := toca.mix_audio(tom * AudioServer.get_mix_rate() / TAXA, int(ogg.get_length() * TAXA / tom))
	var s := PackedFloat32Array()
	var pico := 0.0
	for q in bruto:
		s.append((q.x + q.y) * 0.5)
		pico = maxf(pico, absf(s[-1]))
	var de := 0
	while absf(s[de]) < pico * 0.03:
		de += 1
	var ate := s.size() - 1
	while absf(s[ate]) < pico * 0.01:
		ate -= 1
	s = s.slice(de, ate + 1)
	for i in s.size():
		s[i] /= pico
	return s


func _somar(saida: PackedFloat32Array, s: PackedFloat32Array, volume: float, em: int) -> void:
	if saida.size() < em + s.size():
		saida.resize(em + s.size())
	for i in s.size():
		saida[em + i] += s[i] * volume


func _gravar(nome: String, s: PackedFloat32Array) -> void:
	var pico := 0.0
	for v in s:
		pico = maxf(pico, absf(v))
	var dados := PackedByteArray()
	dados.resize(s.size() * 2)
	var soma := 0.0
	for i in s.size():
		var fim := minf(1.0, (s.size() - i) / (0.01 * TAXA))
		var v := s[i] / pico * 0.89 * fim
		soma += v * v
		dados.encode_s16(i * 2, int(v * 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = TAXA
	wav.data = dados
	wav.save_to_wav("res://sons/%s.wav" % nome)
	print("%-10s %.2f s  %5.1f dB" % [nome, s.size() / float(TAXA), linear_to_db(sqrt(soma / s.size()))])
