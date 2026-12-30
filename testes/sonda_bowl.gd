extends SceneTree
var jogo
func _initialize(): _r.call_deferred()
func _r():
	jogo = load("res://cenas/principal.tscn").instantiate()
	root.add_child(jogo)
	for i in 5: await process_frame
	jogo.passear()
	await create_timer(0.5).timeout
	jogo.set_process(false)
	var j = jogo.jogador
	var lados = {"oeste": [Vector2(-1.5,-2), Vector2.LEFT], "leste": [Vector2(1.5,-2), Vector2.RIGHT], "norte": [Vector2(0,-2), Vector2.UP], "canto": [Vector2(1,-2.5), Vector2(1,-1).normalized()]}
	for modo in ["nada", "gesto", "dash"]:
		var fora := 0; var total := 0; var ex := ""; var presos := 0
		for nome in lados:
			for vel in [4.0, 7.0, 10.0]:
				for quando in [2, 6, 10, 14, 18, 24, 30, 40]:
					for segura in [true, false]:
						j.montar_no_skate(true)
						var ini = lados[nome][0] + Pista.MEIO
						j.position = Vector3(ini.x, 0, ini.y)
						j.embalo = lados[nome][1] * vel
						j.rotation.y = atan2(lados[nome][1].x, lados[nome][1].y)
						j.recarga = 0.0; j.esquivando = 0.0; j.pulando = false
						var saiu := false
						for q in 90:
							j.direcao = lados[nome][1] if segura and q < 60 else Vector2.ZERO
							if q == quando:
								if modo == "gesto": j.pista.manobrar(Vector2.UP)
								elif modo == "dash" and j.esquivar(): j.pista.ollie()
							j.avancar(1.0 / 60.0)
							var p = j.plano() - Pista.MEIO
							if p.y <= 0.0 and Pista._no_bowl(p).length() > Pista.LARGO + 0.001: saiu = true
						total += 1
						if saiu:
							fora += 1
							if ex == "": ex = "%s vel %s quadro %d" % [nome, vel, quando]
						if j.pista.no_ar and not saiu: presos += 1
		print("%s: saiu do bowl %d de %d (%s); ainda no ar %d" % [modo, fora, total, ex, presos])
	quit()
