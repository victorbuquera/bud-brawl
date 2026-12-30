shader_type spatial;
// Uma placa deitada por nuvem: os tufos são círculos somados na conta do pixel,
// então a nuvem inteira custa uma camada só de transparência.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec3 cor : source_color = vec3(0.93, 0.95, 0.9);
uniform vec3 sombra : source_color = vec3(0.6, 0.66, 0.68);
uniform float forca = 1.0;
uniform float semente = 0.0;
// O quanto a beirada desmancha: pequena, é nuvem de desenho; grande, é bafo.
uniform float beirada = 0.15;

float tufos(vec2 p, float t) {
	float soma = 0.0;
	for (int i = 0; i < 6; i++) {
		float a = float(i) * 1.0472 + t * 0.35;
		vec2 c = vec2(cos(a), sin(a)) * (0.5 + 0.07 * sin(t * 1.7 + float(i) * 2.1));
		vec2 d = p - c;
		soma += 0.085 / (dot(d, d) + 0.02);
	}
	return soma + 0.16 / (dot(p, p) + 0.05);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float t = TIME + semente;
	float cheio = tufos(p, t);
	float luz = tufos(p + vec2(0.1, 0.14), t);
	float dentro = smoothstep(1.25, 1.25 + beirada, cheio) * smoothstep(1.0, 0.92, length(p));
	ALBEDO = mix(sombra, cor, smoothstep(1.45, 1.45 + beirada, luz));
	ALPHA = dentro * forca * 0.62;
}
