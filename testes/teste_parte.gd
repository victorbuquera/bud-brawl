extends "res://testes/teste_jogo.gd"
## Testa só a parte que mudou, em vez da rodada completa. Os testes são os de
## teste_jogo.gd; aqui fica a escolha. Sem nome, mostra a lista.
## godot --path . --audio-driver Dummy -s testes/teste_parte.gd -- skate pesca

## Os grupos têm o nome dos guias de docs/ e também valem como nome: roda tudo o que há neles.
## Função nova em teste_jogo.gd entra aqui.
const PARTES := {
	"partida": {
		"controles": ["_testar_controles"],
		"cartas": ["_testar_cartas"],
		"troca": ["_testar_troca"],
		"bolador": ["_testar_bolador"],
		"horda": ["_testar_horda"],
		"heroi": ["_testar_heroi_e_cidade", "_testar_animacoes"],
		"entregas": ["_testar_novidades"],
		"poderes": ["_testar_poderes_e_fusoes"],
		"clima": ["_testar_eventos_novos"],
		"inimigos": ["_testar_novos_inimigos"],
		"socorro": ["_testar_socorro"],
	},
	"armas": {
		"melhorias": ["_testar_melhorias"],
		"dichavador": ["_testar_dichavador"],
		"tesoura": ["_testar_tesoura"],
		"jeitos": ["_testar_jeitos"],
		"plantas": ["_testar_jardinagem"],
		"novas": ["_testar_novas_armas"],
		"seda": ["_testar_seda"],
		"combos": ["_testar_armas_e_itens"],
		"folha": ["_fotografar_folha"],
	},
	"loja-e-estufa": {
		"loja": ["_testar_loja"],
		"estufa": ["_testar_cruzamento"],
		"especiais": ["_testar_especiais"],
		"ganhos": ["_testar_loja_na_pausa", "_testar_fechar_no_meio"],
	},
	"tela-e-som": {
		"pausa": ["_testar_pausa"],
		"ouro": ["_testar_ouro_visivel"],
		"sons": ["_testar_sons"],
	},
	"cidade": {
		"conversas": ["_testar_passeio"],
		"bar": ["_testar_bar"],
		"ruas": ["_testar_ruas"],
		"amigos": ["_testar_amigos"],
		"cachorro": ["_testar_cavar", "_testar_latido"],
		"bola": ["_testar_bola"],
		"vento": ["_testar_vento"],
		"estilingue": ["_testar_guardar"],
		"noite": ["_testar_noite", "_testar_tempo_da_cidade"],
		"banquinho": ["_testar_banquinho"],
		"parquinho": ["_testar_parquinho", "_testar_brinquedos"],
		"skate": ["_testar_pista", "_testar_bowl", "_testar_skate", "_testar_skate_shop"],
		"chao": ["_testar_chao"],
		"basquete": ["_testar_basquete"],
		"piquenique": ["_testar_turma", "_testar_piquenique"],
		"ronda": ["_testar_ronda"],
		"olho": ["_testar_olho"],
		"aquario": ["_testar_aquario"],
		"pulo": ["_testar_pulo"],
		"mapa": ["_testar_mapinha"],
		"pesca": ["_testar_pesca"],
		"highphone": ["_testar_highphone"],
	},
}

var _so_conversas := false


func _rodar() -> void:
	var pedidas := OS.get_cmdline_user_args()
	var escolhidas: Array[Array] = []
	var conhecidas: Array[String] = []
	for grupo: String in PARTES:
		conhecidas.append(grupo)
		for parte: String in PARTES[grupo]:
			conhecidas.append(parte)
			if grupo in pedidas or parte in pedidas:
				escolhidas.append([grupo, parte])
	var erradas := Array(pedidas).filter(func(n: String) -> bool: return n not in conhecidas)
	if pedidas.is_empty() or not erradas.is_empty():
		for nome: String in erradas:
			print("Não existe a parte \"%s\"." % nome)
		_mostrar_lista()
		quit(1)
		return
	await _abrir_o_jogo()
	for e in escolhidas:
		await _testar_parte(e[0], e[1])
	print("%d falha(s)" % falhas)
	quit(1 if falhas else 0)


func _mostrar_lista() -> void:
	print("Escolha uma ou mais partes, ou um grupo inteiro:")
	for grupo: String in PARTES:
		print("  %s: %s" % [grupo, ", ".join(PackedStringArray(PARTES[grupo].keys()))])
	print("À parte: testes/teste_gestos.gd (manobras de skate) e testes/teste_predio.gd (prédio).")


func _testar_parte(grupo: String, parte: String) -> void:
	print("--- %s" % parte)
	_so_conversas = parte == "conversas"
	var comeco := Time.get_ticks_msec()
	jogo.progresso = Progresso.new()
	jogo.reiniciar()
	var na_rua := grupo == "cidade" and parte != "conversas"
	if na_rua:
		await _ir_para_a_cidade()
	for funcao: String in PARTES[grupo][parte]:
		var dados := []
		if na_rua:
			dados.append(jogo.passeio)
			if funcao in ["_testar_cavar", "_testar_latido", "_testar_bola"]:
				dados.append(jogo.passeio.figurantes[0])
		await callv(funcao, dados)
	jogo.set_process(true)
	print("    %s: %.1f s" % [parte, (Time.get_ticks_msec() - comeco) / 1000.0])


## Como em _testar_passeio(), sem a ronda e os eventos que vêm na sorte.
func _ir_para_a_cidade() -> void:
	jogo.progresso.fechar_partida(0, 5.0)
	jogo.passear()
	await esperar(0.5)
	jogo.passeio.viatura.falta = 9999.0
	jogo.passeio.piquenique._espera = 9999.0


## Dentro de "conversas", o resto da cidade fica de fora: cada um tem a sua parte.
func _testar_bairro(passeio: Passeio) -> void:
	passeio.viatura.falta = 9999.0
	passeio.piquenique._espera = 9999.0


func _testar_bar(passeio: Passeio) -> void:
	if not _so_conversas:
		await super(passeio)


func _testar_amigos(passeio: Passeio) -> void:
	if not _so_conversas:
		await super(passeio)
