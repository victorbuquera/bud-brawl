shader_type spatial;
// O lado de fora da janela do quartinho, na hora que `janela.gd` mandar.
render_mode unshaded, shadows_disabled;

uniform vec3 alto;
uniform vec3 baixo;
uniform vec3 predios;
uniform vec2 sol;
uniform vec2 lua;
uniform float noite = 0.0;
// Corre junto com a hora, para as nuvens passarem depressa no cochilo.
uniform float passou = 0.0;
const vec2 MEIO = vec2(1.5, 1.3);

float acaso(float n) {
	return fract(sin(n * 91.7) * 4375.5);
}

float bola(vec2 p, vec2 onde, float raio) {
	return 1.0 - smoothstep(raio - 0.02, raio + 0.02, distance(p, onde));
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * MEIO * vec2(1.0, -1.0);
	vec3 cor = mix(baixo, alto, smoothstep(-0.9, 1.1, p.y));
	for (int i = 0; i < 12; i++) {
		vec2 onde = (vec2(acaso(float(i) + 1.0), acaso(float(i) + 40.0)) * 2.0 - 1.0) * MEIO;
		cor = mix(cor, vec3(1.0), bola(p, vec2(onde.x, abs(onde.y)), 0.035) * noite);
	}
	cor += vec3(1.0, 0.7, 0.3) * 0.35 * (1.0 - smoothstep(0.3, 1.2, distance(p, sol)));
	cor = mix(cor, vec3(1.0, 0.94, 0.63), bola(p, sol, 0.42));
	cor = mix(cor, vec3(1.0, 0.96, 0.82), bola(p, lua, 0.38) * (1.0 - bola(p, lua + vec2(0.17, 0.1), 0.33)));
	for (int i = 0; i < 3; i++) {
		float f = float(i);
		vec2 onde = vec2(mod(f * 1.7 + passou * (2.4 + f * 0.7) + TIME * 0.03, 5.0) - 2.5, 0.95 - f * 0.38);
		float nuvem = max(bola(p, onde, 0.2), max(bola(p, onde + vec2(0.24, -0.05), 0.16), bola(p, onde - vec2(0.25, 0.06), 0.15)));
		cor = mix(cor, mix(vec3(1.0), alto, 0.25 + 0.5 * noite), nuvem * 0.85);
	}
	float coluna = floor((p.x + 1.5) / 0.6);
	float teto = -1.0 + 0.13 * mod(coluna * 3.0, 4.0) + 0.25 + 0.13 * mod(coluna * 3.0, 4.0);
	if (p.y < teto) {
		cor = predios * (0.9 + 0.1 * mod(coluna, 2.0));
		vec2 casa = vec2(fract((p.x + 1.5) / 0.2), fract((p.y + 1.3) / 0.22));
		float qual = floor((p.x + 1.5) / 0.2) + 17.0 * floor((p.y + 1.3) / 0.22);
		float acesa = step(0.3, casa.x) * step(casa.x, 0.7) * step(0.3, casa.y) * step(casa.y, 0.75) * step(0.5, acaso(qual + 3.0));
		cor = mix(cor, vec3(1.0, 0.8, 0.4), acesa * noite);
	}
	ALBEDO = cor;
}
