shader_type spatial;
// Chama de desenho animado: três faixas de cor e línguas que correm para a ponta.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform float forca = 0.0;
uniform float apaga = 0.0;

void vertex() {
	VERTEX.y += sin(TIME * 22.0 + UV.y * 9.0) * 0.05 * UV.y;
}

void fragment() {
	// UV.x vai de -1 a 1 na abertura do leque; UV.y, de 0 a 1 no alcance.
	float u = UV.x;
	float d = UV.y;
	float linguas = sin(u * 8.0 + TIME * 13.0) * 0.5 + sin(u * 15.0 - TIME * 19.0) * 0.32 + sin(d * 16.0 - TIME * 30.0 + u * 5.0) * 0.3;
	float limite = forca * (0.86 + 0.14 * linguas) * (1.0 - 0.22 * u * u * u * u);
	float calor = d / max(limite, 0.001) + abs(u) * 0.3 + linguas * 0.05;
	ALBEDO = calor < 0.48 ? vec3(1.0, 0.93, 0.55) : (calor < 0.86 ? vec3(1.0, 0.6, 0.1) : vec3(0.93, 0.22, 0.07));
	ALPHA = (calor < 0.86 ? 0.92 : 0.72) * step(d, limite) * step(apaga * (1.0 + 0.2 * linguas), d);
}
