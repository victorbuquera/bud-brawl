class_name GolpesDeEspada
extends RefCounted
## Como o corpo do Seda dá cada golpe. Ângulos em radianos no plano do chão, com
## zero para a frente e negativo para o lado da mão direita.

## Em guarda, as duas mãos no cabo e a lâmina para a frente e para o alto. Para trás
## ou para baixo da mão, parece pegada de faca ou bengala.
const CABO_EM_GUARDA := Vector3(-0.3, 1.15, 0.5)
const LAMINA_EM_GUARDA := Vector3(-0.1, 0.55, 0.83)

enum Tipo { GUARDA, DIREITO, REVES, PESADO, AVANCO, GIRO, ERGUE, FINCA, SOPRA, FLOREIO }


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
			# Varrida larga com as duas mãos: do alto, atrás, até o outro lado.
			var a := lerpf(lerpf(0.9, 2.7, arma), -2.5, bate)
			return _em_volta(a, lerpf(1.95, 1.15, bate), lerpf(0.55, -0.12, bate), 1.1 * signf(a) * minf(absf(a) / 2.0, 1.0),
				lerpf(-0.15 * arma, 0.3, bate), 0.0, 0.8 * bate, true)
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
		Tipo.SOPRA:
			# Traz a brasa para perto da boca, enche o peito e sopra.
			var traz := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(0.85, 1.0, t))
			var sopra := smoothstep(0.42, 0.52, t) * (1.0 - smoothstep(0.7, 0.85, t))
			return { "cabo": CABO_EM_GUARDA.lerp(Vector3(-1.05, 1.05, 0.55), traz),
				"lamina": LAMINA_EM_GUARDA.lerp(Vector3(0.68, 0.72, 0.14), traz), "torce": -0.2 * (1.0 - traz),
				"inclina": lerpf(0.05, -0.1, traz) + 0.22 * sopra, "gira": 0.0, "agacha": 0.1, "duas_maos": false }
		Tipo.FLOREIO:
			# Duas voltas ao lado do corpo e por cima do ombro, para as costas.
			var a := smoothstep(0.0, 0.72, t) * TAU * 2.0
			var guarda := smoothstep(0.72, 1.0, t)
			return { "cabo": Vector3(-0.8, 1.45, 0.4).lerp(Vector3(-0.42, 2.25, -0.05), guarda),
				"lamina": Vector3(-0.2, sin(a), cos(a)).lerp(Vector3(0.45, -0.75, -0.5), guarda), "torce": -0.25 * (1.0 - guarda),
				"inclina": -0.06, "gira": 0.0, "agacha": 0.1, "duas_maos": false }
	return { "cabo": CABO_EM_GUARDA, "lamina": LAMINA_EM_GUARDA, "torce": -0.2,
		"inclina": 0.05, "gira": 0.0, "agacha": 0.15, "duas_maos": true }


static func _em_volta(a: float, altura: float, sobe: float, torce: float, inclina: float, gira: float, agacha: float, duas: bool) -> Dictionary:
	var rumo := Vector3(sin(a), 0, cos(a))
	return { "cabo": Vector3(-0.15, altura, 0.05) + rumo * 0.62, "lamina": Vector3(rumo.x, sobe, rumo.z),
		"torce": torce, "inclina": inclina, "gira": gira, "agacha": agacha, "duas_maos": duas }
