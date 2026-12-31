class_name Amigos
extends RefCounted
## Os vizinhos de conversa comprida: cada um tem assuntos, quatro missões em
## sequência e segredos que só conta na hora certa. O que já se fez com cada um
## fica em `Progresso.cidade.amigos`, pela chave.

## Missão, `tipo`: "achar" (uma peça em cada uma das `quadras`), "recado" (falar
## com `alvo`, de Passeio.Quem ou do piquenique), "flor" e "pastel" (entregar),
## "gol", "peixe", "metal", "manobra", "entrega" (contar) e "aguentar" (`segundos`).
## Quem tem `morador` já anda pela cidade em `Moradores`: aqui só ficam as missões.
## Segredo, `quando`: "noite", "chuva", "sem_estilingue" ou "todos" (amigo dos
## três). `desde` é quantas missões já se fez com a pessoa.
static var GENTE: Array[Dictionary] = [
	{ "chave": "tonho", "nome": "Seu Tonho", "icone": preload("res://icones/domino.svg"), "lugar": Vector3(-29.8, 0, -27.6),
		"modelo": preload("res://modelos/personagem/engravatado.gltf"),
		"cores": { "Skin": "b97850", "Black": "8a5a3c", "Belt": "3a2a20", "Shirt": "f4ead2", "Details": "3f7d4a", "Face": Vizinho.OLHOS, "Hair": "d9d4e0" },
		"depois": "Puxa uma cadeira, meu filho.\nNesta mesa tem sempre um lugar seu.",
		"papos": [
			{ "desde": 0, "titulo": "Dominó", "fala": "Dominó é igual à vida: quem bate a pedra na mesa com força geralmente está perdendo." },
			{ "desde": 0, "titulo": "Quem é o senhor?", "fala": "Antônio, mas só o banco me chama assim. Dirigi ônibus por trinta e um anos.\nConheço cada buraco desta cidade pelo nome." },
			{ "desde": 1, "titulo": "O ônibus", "fala": "Teve um cachorro que pegava meu ônibus todo dia, sozinho. Descia no açougue.\nNunca pagou uma passagem, o danado." },
			{ "desde": 2, "titulo": "Dona Cida", "fala": "A Cida? É... boa jogadora de bingo.\nPor que você está me olhando assim? À noite eu fico mais falador, agora não." },
			{ "desde": 3, "titulo": "Seu estilingue", "fala": "Esse troço na mão me deixa nervoso, sabia?\nTem história que eu só conto para quem vem desarmado." },
		],
		"missoes": [
			{ "nome": "A pedra perdida", "tipo": "achar", "quadras": [11], "quanto": 1, "resumo": "Ache o duplo seis no Parquinho",
				"pede": "Rapaz, me ajuda! Sumiu o meu duplo seis.\nMeu neto brincou com as pedras lá no parquinho... Deve ter ficado no chão.",
				"andando": "Sem o duplo seis eu só jogo paciência. Dá uma olhada no parquinho, meu filho.",
				"fim": "Olha ela aí! Trinta anos comigo, essa pedra.\nVocê é dos bons.", "premio": { "ouro": 40 } },
			{ "nome": "Barriga vazia", "tipo": "pastel", "quanto": 1, "resumo": "Leve um pastel para o Seu Tonho",
				"pede": "Partida longa dá fome, e se eu levantar roubam meu lugar.\nMe traz um pastel da barraca?",
				"andando": "Estou sentindo o cheiro daqui. A barraca é no Pastel, no lado leste.",
				"fim": "Hmmm! De queijo! Como você sabia?\nSó tinha de queijo, né?", "premio": { "ouro": 50 } },
			{ "nome": "Recado enrolado", "tipo": "recado", "alvo": 0, "quanto": 1, "resumo": "Leve o recado para a Dona Cida",
				"pede": "Você conhece a Cida, do bingo? Diz para ela que... que...\nDiz que o Tonho perguntou se sábado tem bingo. Só isso!",
				"resposta": "O Tonho mandou perguntar isso? Mas ele sabe que todo sábado tem bingo!\nEle vem toda semana, meu bem... Diz para ele que eu guardo a cadeira do meu lado.",
				"andando": "Falou com ela? Não? Então fala, homem! Digo... quando der.",
				"fim": "Ela... guarda a cadeira? Do lado dela?\nCalma. Eu estou calmo. Toma, achei isto no meu paletó de missa.", "premio": { "raras": 1 } },
			{ "nome": "Coisa de velho", "tipo": "aguentar", "segundos": 240, "quanto": 1, "resumo": "Aguente 4 minutos numa partida",
				"pede": "No meu tempo se aguentava o trânsito das seis sem reclamar.\nQuero ver você aguentar quatro minutos lá fora.",
				"andando": "Quatro minutos, meu filho. Eu já peguei sinal vermelho maior que isso.",
				"fim": "Quatro minutos! Dava um belo motorista.\nDaqui para a frente você é da mesa.", "premio": { "ouro": 120, "colheita": 10, "toque": 4 } },
		],
		"segredos": [
			{ "titulo": "O bingo", "quando": "noite", "desde": 2, "fala": "Já que é de noite... Eu perco no bingo de propósito.\nEu canto errado, deixo passar. É que a Cida ri tão bonito quando ganha.\nSe você contar para alguém, eu nego.", "premio": { "ouro": 60 } },
			{ "titulo": "A linha 420", "quando": "sem_estilingue", "desde": 3, "fala": "Veio de mãos vazias. Então senta.\nA minha linha era a 420. Ela nunca teve ponto final: o pessoal entrava, dava a volta inteira e descia no mesmo lugar, feliz da vida.\nUm passageiro esqueceu isto no banco. Acho que era para você.", "premio": { "raras": 1 } },
		] },
	{ "chave": "lila", "nome": "Lila", "icone": preload("res://icones/jornal.svg"), "lugar": Vector3(29.4, 0, -29.7),
		"modelo": preload("res://modelos/personagem/freguesa.gltf"),
		"cores": { "Skin": "f0bf9a", "Pants": "2b2636", "Shirt": "5fd0ff", "Detail": "fff4ec", "Belt": "2b2636", "Face": Vizinho.OLHOS, "Hair": "7a3fb5" },
		"depois": "Minha melhor fonte chegou!\nSenta aí, me conta tudo. Tudo mesmo.",
		"papos": [
			{ "desde": 0, "titulo": "As notícias", "fala": "Manchete de hoje: \"Pato do lago encara ciclista e vence\".\nJornalismo sério, meu bem." },
			{ "desde": 0, "titulo": "Quem é você?", "fala": "Lila, da banca. Vendo jornal, chiclete e informação.\nO chiclete é o mais caro." },
			{ "desde": 1, "titulo": "O Caio Gourmet", "fala": "Lista de espera? Eu fiquei contando: em um mês, a fila teve uma pessoa.\nEra o próprio Caio." },
			{ "desde": 1, "titulo": "Meu horóscopo", "fala": "Seu signo hoje: \"um novelo de fumaça cruza seu caminho\".\nQuem escreve? Ah... isso é conversa para depois que eu fecho a banca, à noite." },
			{ "desde": 2, "titulo": "Coruja da Madrugada", "fala": "Ninguém sabe quem assina essas notas anônimas.\nDizem que a Coruja só abre o bico quando chove e a rua esvazia." },
		],
		"missoes": [
			{ "nome": "Caderno de esportes", "tipo": "gol", "quanto": 3, "resumo": "Marque 3 gols no Campinho",
				"pede": "Preciso encher o caderno de esportes e ninguém faz um gol nesta cidade!\nMarca três lá no campinho, que eu ponho seu nome na capa.",
				"andando": "Minha manchete já está pronta, só falta o fato. É no campinho!",
				"fim": "\"BUD FAZ TRÊS E NINGUÉM DEFENDE\"!\nNão tinha goleiro, mas isso eu deixei para a página oito.", "premio": { "ouro": 50 } },
			{ "nome": "Páginas ao vento", "tipo": "achar", "quadras": [5, 8, 17], "quanto": 3, "resumo": "Ache as páginas no Bar, na Feira e no Pastel",
				"pede": "Bateu um vento e levou três páginas da edição de amanhã!\nVi uma voar para o bar, outra para a feira e a última para o lado do pastel.",
				"andando": "Se alguém ler amanhã hoje, eu perco o emprego! Bar, feira e pastel.",
				"fim": "Todas aqui! Esta está com mancha de pastel... vai para o caderno de culinária.", "premio": { "ouro": 70 } },
			{ "nome": "Entrevista exclusiva", "tipo": "recado", "alvo": 2, "quanto": 1, "resumo": "Faça a pergunta da Lila ao Caio Gourmet",
				"pede": "O Caio não fala comigo desde a matéria do \"brigadeiro desconstruído\".\nPergunta por mim: qual é o segredo da erva gourmet dele?",
				"resposta": "O segredo? É uma experiência sensorial de terroir urbano.\n...Está bem. É a mesma da feira, numa caixinha dourada. Isto é em off, ouviu? EM OFF!",
				"andando": "Ele respondeu? Repete palavra por palavra, sem pressa.",
				"fim": "Na caixinha DOURADA? Hahaha!\n\"Em off\" é o nome da minha coluna, coitado.", "premio": { "raras": 1 } },
			{ "nome": "Radicais do bairro", "tipo": "manobra", "quanto": 8, "resumo": "Acerte 8 manobras de skate",
				"pede": "Edição especial de domingo: \"Radicais do Bairro\"!\nMe faz oito manobras que eu fico de olho daqui.",
				"andando": "Estou contando, hein? Tombo não vale, mas rende foto.",
				"fim": "Esgotou em dez minutos! Está bem, eu comprei sete.\nVocê é minha melhor fonte.", "premio": { "ouro": 120, "colheita": 10, "toque": 5 } },
		],
		"segredos": [
			{ "titulo": "O horóscopo", "quando": "noite", "desde": 1, "fala": "Banca fechada? Então eu conto: o horóscopo sou eu que invento.\nTodos! Menos o seu. O seu eu sonho, e acontece.\nEsta noite sonhei que você ganhava isto.", "premio": { "ouro": 60 } },
			{ "titulo": "A Coruja", "quando": "chuva", "desde": 2, "fala": "Rua vazia, chuva caindo... Uh-uh.\nIsso mesmo: a Coruja da Madrugada sou eu.\nFui eu que avisei o bairro quando quiseram derrubar a praça. Agora você guarda este segredo comigo.", "premio": { "colheita": 12 } },
			{ "titulo": "O Clube", "quando": "todos", "desde": 4, "fala": "Pronto, agora posso falar. Eu, o Tonho e a Jurema temos um clube.\nO Clube do Banco Vazio: a gente cuida de quem senta sozinho.\nO banco era para o próximo amigo. É seu, Bud.", "premio": { "raras": 1, "ouro": 100 } },
		] },
	{ "chave": "jurema", "nome": "Jurema", "icone": preload("res://icones/chapeu.svg"), "lugar": Vector3(28.7, 0, -10.5),
		"modelo": preload("res://modelos/personagem/freguesa.gltf"),
		"cores": { "Skin": "7a4e34", "Pants": "5b7a3a", "Shirt": "ffb52e", "Detail": "8a5530", "Belt": "5b3a29", "Face": Vizinho.OLHOS, "Hair": "2b1d1a" },
		"depois": "A horta ficou mais bonita depois que você apareceu.\nElas também acham.",
		"papos": [
			{ "desde": 0, "titulo": "A horta", "fala": "Aqui cada um planta um pouco e todo mundo leva um pouco.\nSó não pode ter pressa. Planta sente pressa." },
			{ "desde": 0, "titulo": "Quem é você?", "fala": "Jurema. Cuido desta terra desde que isto aqui era só entulho.\nO bairro jogava fora, eu plantava em cima." },
			{ "desde": 1, "titulo": "Falar com planta", "fala": "Claro que eu falo com elas. O estranho seria não responder quando chamam.\nQuer ouvir também? Volta num dia de chuva." },
			{ "desde": 2, "titulo": "O Nando", "fala": "O Nando me ajuda às quartas. Quer dizer, ele acha que toda quarta é domingo.\nMas rega direitinho." },
			{ "desde": 3, "titulo": "O espantalho", "fala": "Bonito, né? Fui eu que fiz.\nDe dia ele é um espantalho comum." },
		],
		"missoes": [
			{ "nome": "Adubo de rio", "tipo": "peixe", "quanto": 2, "resumo": "Pesque 2 peixes no Lago",
				"pede": "Sabe o que a terra gosta? Água de lavar peixe.\nPesca dois no lago para mim? Os peixes são seus, eu só quero a água.",
				"andando": "O lago fica lá no sul. Leva a vara e a paciência.",
				"fim": "Sente esse cheiro! Não? Que bom, então está no ponto.", "premio": { "ouro": 50 } },
			{ "nome": "Mudas novas", "tipo": "flor", "flor": 0, "quanto": 3, "resumo": "Entregue 3 Flores da casa",
				"pede": "Quero um canteiro igual ao seu, para o pessoal aprender a cuidar.\nMe arruma três flores da casa para eu tirar semente?",
				"andando": "Sem correria. Quando a sua estufa der, você traz as três.",
				"fim": "Que lindas! Vou pôr uma plaquinha: \"doação do Bud\".", "premio": { "ouro": 130 } },
			{ "nome": "Quarta não é domingo", "tipo": "recado", "alvo": 12, "quanto": 1, "resumo": "Avise o Nando, no Piquenique",
				"pede": "Hoje é dia de regar e o Nando não veio.\nAvisa lá no piquenique que hoje NÃO é domingo?",
				"resposta": "Não é domingo?! Rapaz... então o almoço da minha mãe foi ontem.\nFala para a Jurema que eu já estou indo. Assim que eu achar meu outro chinelo.",
				"andando": "Achou o Nando? Procura onde tiver sombra e comida.",
				"fim": "\"Assim que achar o chinelo\"... Então vem na semana que vem.\nToma, isto estava no chinelo que ele esqueceu aqui.", "premio": { "raras": 1 } },
			{ "nome": "Mão boa", "tipo": "entrega", "quanto": 3, "resumo": "Faça 3 entregas nas partidas",
				"pede": "Flor boa é flor que chega em quem precisa.\nFaz três entregas lá fora. Pode ser em mais de uma partida.",
				"andando": "Uma de cada vez, como quem rega.",
				"fim": "Três casas mais felizes. Isso também é plantar.\nA horta é sua, vem quando quiser.", "premio": { "ouro": 120, "colheita": 10, "toque": 3 } },
		],
		"segredos": [
			{ "titulo": "O canto da chuva", "quando": "chuva", "desde": 1, "fala": "Shhh... Fica quietinho. Ouviu?\nQuando chove, elas cantam. A do canto é desafinada, mas ninguém tem coragem de falar.\nEla pediu para eu te dar uma filha dela.", "premio": { "raras": 1 } },
			{ "titulo": "O vigia da noite", "quando": "noite", "desde": 3, "fala": "Fala baixo. Olha o espantalho.\nToda noite ele aparece um passo mais perto do portão. Não sou eu que mexo.\nEu deixo uma moeda no bolso dele, e de manhã tem duas. Hoje ele mandou para você.", "premio": { "ouro": 77 } },
		] },
	{ "chave": "tiao", "nome": "Tião", "icone": preload("res://icones/vara.svg"), "morador": true,
		"depois": "Peixe não tem pressa. Eu também não.\nMas ouro, com esse ímã, vem ligeiro.",
		"papos": [],
		"missoes": [
			{ "nome": "Pesca de ferro", "tipo": "metal", "quanto": 3, "resumo": "Pesque 3 peças de metal no Lago",
				"pede": "Este lago engole tudo: panela, ferradura, placa de ônibus.\nAmarrei um ímã na linha. Tira três ferros do fundo para mim?",
				"andando": "Joga o ímã no lago e espera. Ferro também não tem pressa.",
				"fim": "Três! O lago até respirou.\nFica com o ímã. No bolso, ele chama ouro de mais longe.", "premio": { "ima": 1 } },
		],
		"segredos": [] },
]


static func novo() -> Dictionary:
	return { "feitas": 0, "aceita": false, "conta": 0, "achados": [], "descansa": false, "lidos": [], "segredos": [] }


## O que veio do arquivo, sem confiar em nada.
static func conferir(lido: Variant) -> Dictionary:
	var todos := {}
	for g in GENTE:
		var a := novo()
		var de: Variant = lido.get(g.chave) if lido is Dictionary else null
		if de is Dictionary:
			for chave: String in a:
				if typeof(de.get(chave)) == typeof(a[chave]):
					a[chave] = de[chave]
			a.feitas = clampi(a.feitas, 0, g.missoes.size())
			a.aceita = a.aceita and a.feitas < g.missoes.size()
			a.conta = maxi(0, a.conta)
			for par: Array in [["lidos", g.papos.size() + g.segredos.size()], ["segredos", g.segredos.size()], ["achados", 9]]:
				a[par[0]] = a[par[0]].filter(func(i: Variant) -> bool: return i is int and i >= 0 and i < par[1])
		todos[g.chave] = a
	return todos


static func enfeite(chave: String) -> ArrayMesh:
	var m := Malha.new()
	match chave:
		"tonho":
			# Boina e bigode.
			m.bola(Vector3(0, 0.98, 0.02), Vector3(0.74, 0.24, 0.78), 12, 5, Color("5b6b4a"))
			m.caixa(Vector3(0, 0.88, 0.7), Vector3(0.8, 0.07, 0.34), Color("48563a"))
			for lado: float in [-1.0, 1.0]:
				m.bola(Vector3(lado * 0.15, 0.24, 0.62), Vector3(0.2, 0.09, 0.1), 8, 5, Color("e6e2ea"))
		"lila":
			# Óculos redondos e o lápis atrás da orelha.
			for lado: float in [-1.0, 1.0]:
				for i in 10:
					var a := TAU * i / 10.0
					var b := TAU * (i + 1) / 10.0
					m.vara(Vector3(lado * 0.27 + cos(a) * 0.19, 0.5 + sin(a) * 0.19, 0.68), Vector3(lado * 0.27 + cos(b) * 0.19, 0.5 + sin(b) * 0.19, 0.68), 0.032, 0.032, 5, Color("e8505b"))
			m.vara(Vector3(-0.08, 0.52, 0.68), Vector3(0.08, 0.52, 0.68), 0.03, 0.03, 5, Color("e8505b"))
			m.vara(Vector3(0.66, 0.55, -0.35), Vector3(0.66, 0.78, 0.5), 0.05, 0.05, 6, Tela.OURO)
			m.vara(Vector3(0.66, 0.78, 0.5), Vector3(0.66, 0.82, 0.62), 0.05, 0.01, 6, Color("2b2636"))
		"jurema":
			m.vara(Vector3(0, 0.86, 0), Vector3(0, 0.93, 0), 1.15, 1.1, 16, Color("e3b04b"))
			m.vara(Vector3(0, 0.93, 0), Vector3(0, 1.38, 0), 0.68, 0.5, 14, Color("f2c968"))
			m.vara(Vector3(0, 0.94, 0), Vector3(0, 1.08, 0), 0.71, 0.67, 14, Color("4fb84a"))
	return m.pronta()


## O que se procura na rua: a pedra de dominó ou a página de jornal.
static func achado(chave: String) -> ArrayMesh:
	var m := Malha.new()
	if chave == "tonho":
		m.caixa(Vector3.ZERO, Vector3(0.44, 0.84, 0.14), Color("fff4ec"))
		m.caixa(Vector3.ZERO, Vector3(0.36, 0.03, 0.17), Color("2b2636"))
		for lado: float in [-1.0, 1.0]:
			for i in 6:
				m.caixa(Vector3(-0.1 + 0.2 * (i % 2), lado * (0.1 + 0.11 * (i >> 1)), 0), Vector3(0.07, 0.07, 0.17), Color("2b2636"))
	else:
		m.caixa(Vector3.ZERO, Vector3(0.66, 0.86, 0.03), Color("fff4ec"))
		m.caixa(Vector3(0, 0.3, 0), Vector3(0.52, 0.12, 0.05), Color("e8505b"))
		m.caixa(Vector3(-0.13, -0.02, 0), Vector3(0.26, 0.3, 0.05), Color("5fd0ff"))
		for i in 4:
			m.caixa(Vector3(0.15, 0.1 - 0.09 * i, 0), Vector3(0.22, 0.03, 0.05), Color("6d6780"))
		m.caixa(Vector3(0, -0.3, 0), Vector3(0.5, 0.03, 0.05), Color("6d6780"))
	return m.pronta()


## O prêmio em ícone e texto, um par para cada coisa.
static func pagamento(premio: Dictionary) -> Array[Array]:
	var pares: Array[Array] = []
	if premio.has("ouro"):
		pares.append([preload("res://icones/ouro.svg"), str(premio.ouro)])
	if premio.has("raras"):
		pares.append([preload("res://icones/sementes.svg"), "1 rara"])
	if premio.has("colheita"):
		pares.append([preload("res://icones/colheita.svg"), str(premio.colheita)])
	if premio.has("ima"):
		pares.append([preload("res://icones/ima.svg"), "Ímã de Pescador"])
	if premio.has("toque"):
		pares.append([preload("res://icones/celular.svg"), "Toque " + Highphone.TOQUES[premio.toque].nome])
	return pares


## Quem dá o toque do Highphone como prêmio de missão, ou -1.
static func quem_da_toque(toque: int) -> int:
	return GENTE.find_custom(func(g: Dictionary) -> bool: return g.missoes.any(func(m: Dictionary) -> bool: return m.premio.get("toque", -1) == toque))


## A conversa, no formato de `Passeio._assunto()`.
static func assunto(quem: int, p: Progresso) -> Dictionary:
	var g := GENTE[quem]
	var a := p.amigo(quem)
	var conversa := { "fala": g.depois, "amizade": [a.feitas, g.missoes.size()], "papos": _papos(quem, p) }
	if a.descansa:
		conversa.fala = g.missoes[a.feitas - 1].fim + ("" if a.feitas == g.missoes.size() else "\nJogue uma partida que eu te conto mais.")
		return conversa
	if a.feitas >= g.missoes.size():
		return conversa
	var m: Dictionary = g.missoes[a.feitas]
	var pronta := p.missao_pronta(quem)
	conversa.fala = m.pede if not a.aceita else m.andando
	if a.aceita and pronta:
		conversa.fala = "Você conseguiu?!"
	conversa["missao"] = [m.nome, m.resumo + ("  (%d de %d)" % [p.andamento(quem), m.quanto] if a.aceita and m.quanto > 1 else ""), pagamento(m.premio)]
	conversa["pode"] = pronta or not a.aceita
	conversa["botao"] = "Entregar" if a.aceita else "Pode deixar!"
	conversa["falta"] = "Ainda não"
	conversa["som"] = "conquista" if a.aceita else "pedido"
	conversa["acao"] = p.entregar_missao.bind(quem) if a.aceita else p.aceitar_missao.bind(quem)
	if a.aceita:
		var par: Array = pagamento(m.premio)[0]
		conversa["ganhou"] = { "verbo": "Você ganhou", "icone": par[0], "texto": " + ".join(pagamento(m.premio).map(func(q: Array) -> String: return q[1] + (" de colheita" if q[0] == preload("res://icones/colheita.svg") else ""))) }
	return conversa


## Os assuntos que já se abriram e, no fim, os segredos já ouvidos.
static func _papos(quem: int, p: Progresso) -> Array:
	var g := GENTE[quem]
	var a := p.amigo(quem)
	var lista := []
	for i in g.papos.size():
		if a.feitas >= g.papos[i].desde:
			lista.append({ "i": i, "titulo": g.papos[i].titulo, "fala": g.papos[i].fala, "novo": i not in a.lidos })
	for i: int in a.segredos:
		lista.append({ "i": g.papos.size() + i, "titulo": g.segredos[i].titulo, "fala": g.segredos[i].fala, "novo": false, "segredo": true })
	return lista
