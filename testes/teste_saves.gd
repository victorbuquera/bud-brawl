extends SceneTree
## Começar outro jogo, voltar ao primeiro e apagar, com a troca de cena de
## verdade, numa pasta só do teste. Fotos em user://capturas_saves.

const PASTA := "user://teste_saves/"
const FOTOS := "user://capturas_saves"

var falhas := 0


func _initialize() -> void:
	_rodar.call_deferred()


func verificar(nome: String, passou: bool) -> void:
	print(("ok    " if passou else "FALHA ") + nome)
	falhas += int(not passou)


func esperar(s: float) -> void:
	await create_timer(s).timeout


func foto(nome: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [FOTOS, nome])


func _limpar() -> void:
	for arquivo in DirAccess.get_files_at(PASTA):
		DirAccess.remove_absolute(PASTA + arquivo)


func _botao(menu: MenuSaves, texto: String, vez := 0) -> Button:
	var iguais := menu._lista.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == texto and not b.is_queued_for_deletion())
	return iguais[vez] if vez < iguais.size() else null


## Aperta e espera a cena nova ficar pronta.
func _trocar(b: Button) -> Principal:
	var antes := current_scene
	b.pressed.emit()
	for i in 600:
		await process_frame
		if current_scene != null and current_scene != antes and current_scene.is_node_ready():
			break
	await esperar(0.5)
	return current_scene as Principal


func _rodar() -> void:
	root.mouse_passthrough = true
	root.unfocusable = true
	DirAccess.make_dir_recursive_absolute(PASTA)
	DirAccess.make_dir_recursive_absolute(FOTOS)
	_limpar()
	Saves.pasta = PASTA
	verificar("sem nada guardado, vale o primeiro lugar, que é o arquivo de sempre", Saves.atual() == 0 and Saves.caminho(0) == PASTA + "progresso.cfg" and Saves.resumo(0).is_empty())
	var p := Progresso.new(Saves.caminho(0))
	p.ouro = 777
	p.predio.andares = 3
	p.predio.nome_loja = "Folha Feliz"
	p.marcos.partida = true
	p.gravar()
	root.size = Vector2i(540, 960)
	change_scene_to_file("res://cenas/principal.tscn")
	await esperar(1.5)
	var jogo := current_scene as Principal
	verificar("o jogo antigo abre sozinho no primeiro lugar", jogo.progresso.ouro == 777 and jogo.tela.loja.visible)
	jogo.abrir_menu_som()
	await foto("opcoes")
	jogo.menu_som.saves_pedidos.emit()
	await foto("lista")
	verificar("a lista mostra o jogo de agora e dois vazios", jogo.menu_saves.visible and _botao(jogo.menu_saves, "Começar", 1) != null and _botao(jogo.menu_saves, "Começar", 2) == null and _botao(jogo.menu_saves, "Apagar") == null)
	jogo = await _trocar(_botao(jogo.menu_saves, "Começar"))
	verificar("começar um novo abre do zero", Saves.atual() == 1 and jogo.progresso.ouro == 0 and jogo.progresso.predio.andares == 1 and not jogo.progresso.ja_saiu() and not jogo.tela.loja.visible)
	verificar("e a cidade aparece, mesmo vindo de dentro da loja", not root.disable_3d)
	verificar("e o antigo continua inteiro", Saves.resumo(0).ouro == 777 and Saves.resumo(0).nome == "Folha Feliz")
	await esperar(1.5)
	verificar("o jogo novo já anda", jogo._tempo > 0.0 and not jogo.pausado)
	jogo._tempo = 40.0
	jogo.progresso.ouro = 5
	jogo.abrir_menu_som()
	jogo.menu_som.saves_pedidos.emit()
	verificar("no meio da partida ele avisa que ela acaba", jogo.menu_saves._aviso.visible)
	await foto("lista_partida")
	jogo = await _trocar(_botao(jogo.menu_saves, "Jogar"))
	verificar("dá para voltar ao primeiro jogo", Saves.atual() == 0 and jogo.progresso.ouro == 777 and jogo.progresso.predio.andares == 3 and jogo.tela.loja.visible)
	jogo.abrir_menu_som()
	jogo.menu_som.saves_pedidos.emit()
	root.size = Vector2i(1280, 720)
	await foto("lista_deitada")
	verificar("deitado a lista cabe na tela", root.get_visible_rect().encloses(jogo.menu_saves._quadro.get_global_rect()))
	verificar("o jogo aberto não se apaga", not Saves.apagar(0))
	_botao(jogo.menu_saves, "Apagar").pressed.emit()
	verificar("apagar pergunta antes", not Saves.resumo(1).is_empty() and _botao(jogo.menu_saves, "Apagar mesmo?") != null)
	await foto("apagar")
	_botao(jogo.menu_saves, "Apagar mesmo?").pressed.emit()
	verificar("e some da lista, com uma cópia guardada", Saves.resumo(1).is_empty() and FileAccess.file_exists(Saves.caminho(1) + ".apagado"))
	jogo.menu_saves.fechar()
	verificar("fechar volta para as opções", jogo.menu_som.visible)
	var torto := ConfigFile.new()
	torto.set_value("saves", "atual", "x")
	torto.save(PASTA + "saves.cfg")
	verificar("arquivo estragado volta ao primeiro jogo", Saves.atual() == 0)
	# A partida interrompida do segundo jogo é paga quando ele volta.
	DirAccess.rename_absolute(Saves.caminho(1) + ".apagado", Saves.caminho(1))
	verificar("a partida largada conta quando o jogo é reaberto", Progresso.new(Saves.caminho(1)).ja_saiu())
	_testar_arquivo()
	_limpar()
	DirAccess.remove_absolute(PASTA)
	print("%d falha(s)" % falhas)
	quit(mini(falhas, 1))


func _escrever(arquivo: String, texto: String) -> void:
	var f := FileAccess.open(arquivo, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


## Jogo salvo de estranho e arquivo cortado no meio.
func _testar_arquivo() -> void:
	const ARQUIVO := PASTA + "seguro.cfg"
	var p := Progresso.new(ARQUIVO)
	p.ouro = 300
	p.predio.nome_loja = "A \"Boa\" \\ [x]"
	p.gravar()
	p.ouro = 350
	p.gravar()
	var lido := Progresso.new(ARQUIVO)
	verificar("o que foi gravado volta igual", lido.ouro == 350 and lido.predio == p.predio and lido.cidade == p.cidade and lido.vasos == p.vasos and lido.marcos == p.marcos)
	var bom := FileAccess.get_file_as_string(ARQUIVO)
	_escrever(ARQUIVO, bom.left(bom.length() / 2))
	verificar("arquivo cortado volta pela cópia", Saves.resumo(0) is Dictionary and Progresso.new(ARQUIVO).ouro == 300)
	verificar("e o estragado fica guardado", FileAccess.file_exists(ARQUIVO + Arquivo.ESTRAGADO) and Progresso.new(ARQUIVO).ouro == 300)
	for mau: String in ["Object(RefCounted)", "Object(GDScript,\"script/source\":\"\")", "Resource(\"res://icone.svg\")", "ExtResource(\"1\")", "SubResource(\"1\")", "[1, Object(Node)]", "{ \"a\": Resource(\"res://icone.svg\") }", "Array[Resource(\"res://icone.svg\")]([])", "1 ; Object(Node)"]:
		verificar("não aceita %s" % mau, Arquivo.interpretar("[loja]\n\nouro=%s\n" % mau) == null)
