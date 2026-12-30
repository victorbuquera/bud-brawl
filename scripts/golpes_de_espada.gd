class_name GolpesDeEspada
extends RefCounted
## Como o corpo do Seda dá cada golpe. Ângulos em radianos no plano do chão, com
## zero para a frente e negativo para o lado da mão direita.

enum Tipo { GUARDA, DIREITO, REVES, PESADO, AVANCO, GIRO, ERGUE, FINCA }


## A pose no ponto `t` do golpe, de 0 a 1: onde vai o cabo, para onde aponta a
## lâmina, quanto o tronco torce, o corpo inclina, gira e agacha.
static func pose(tipo: int, t: float) -> Dictionary:
	# Arma o golpe, desce de uma vez e segura um instante no fim.
	var arma := smoothstep(0.0, 0.22, t)
	var bate := 1.0 - pow(1.0 - clampf((t - 0.18) / 0.45, 0.0, 1.0), 3.0)
	match tipo:
		Tipo.DIREITO:
			var a := lerpf(lerpf(-0.6, -2.3, arma), 2.0, bate)
			return _em_volta(a, 1.55 - 0.25 * bate, -0.1, 0.9 * signf(a) * minf(absf(a) / 2.0, 1.0), 0.12, 0.0, 0.3 * bate, false)
		Tipo.REVES:
			var a := lerpf(lerpf(0.6, 2.1, arma), -2.2, bate)
			return _em_volta(a, 1.15 + 0.65 * bate, -0.25 + 0.55 * bate, 0.9 * signf(a) * minf(absf(a) / 2.0, 1.0), 0.08, 0.0, 0.25 * bate, false)
		Tipo.PESADO:
			# Das costas, por cima da cabeça, até o chão.
			var p := lerpf(lerpf(0.8, 2.5, arma), -0.55, bate)
			return { "cabo": Vector3(-0.12, 1.75 + 0.6 * sin(clampf(p, 0.0, PI)), 0.25 + 0.4 * cos(p)),
				"lamina": Vector3(-0.05, sin(p), cos(p)), "torce": 0.0, "inclina": lerpf(-0.22 * arma, 0.45, bate),
				"gira": 0.0, "agacha": 0.6 * bate, "duas_maos": true }
		Tipo.AVANCO:
			var a := lerpf(-2.7, 1.7, smoothstep(0.25, 0.85, t))
			return _em_volta(a, 1.25, -0.05, 0.8 * clampf(a, -1.0, 1.0), 0.5, 0.0, 0.7, false)
		Tipo.GIRO:
			var volta := smoothstep(0.0, 1.0, t) * TAU * 2.0
			return _em_volta(-1.4, 1.45, 0.0, 0.0, 0.1, volta, 0.35, false)
		Tipo.ERGUE:
			var p := lerpf(0.6, 2.4, smoothstep(0.0, 0.7, t))
			return { "cabo": Vector3(-0.1, 2.1, 0.15), "lamina": Vector3(0, sin(p), cos(p)), "torce": 0.0,
				"inclina": -0.3, "gira": t * TAU, "agacha": 0.0, "duas_maos": true }
		Tipo.FINCA:
			var p := lerpf(1.2, -1.35, 1.0 - pow(1.0 - minf(t / 0.2, 1.0), 3.0))
			return { "cabo": Vector3(-0.08, lerpf(2.0, 1.2, minf(t / 0.2, 1.0)), 0.55),
				"lamina": Vector3(0, sin(p), cos(p)), "torce": 0.0, "inclina": 0.5, "gira": 0.0, "agacha": 1.0, "duas_maos": true }
	# Em guarda: ponta baixa, à direita, pronta para subir.
	return { "cabo": Vector3(-0.62, 1.25, 0.32), "lamina": Vector3(-0.55, -0.3, 0.75), "torce": -0.2,
		"inclina": 0.05, "gira": 0.0, "agacha": 0.15, "duas_maos": false }


static func _em_volta(a: float, altura: float, sobe: float, torce: float, inclina: float, gira: float, agacha: float, duas: bool) -> Dictionary:
	var rumo := Vector3(sin(a), 0, cos(a))
	return { "cabo": Vector3(-0.15, altura, 0.05) + rumo * 0.62, "lamina": Vector3(rumo.x, sobe, rumo.z),
		"torce": torce, "inclina": inclina, "gira": gira, "agacha": agacha, "duas_maos": duas }
