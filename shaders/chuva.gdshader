shader_type spatial;
// Um desenho só para a chuva toda: cada pingo cai em laço, com a fase na UV.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec2 centro;
uniform float forca = 0.0;
// De garoa a pancada: na garoa, só metade dos pingos cai.
uniform float aperto = 1.0;
// Telhado: minx, minz, maxx e maxz. Debaixo dele não chove.
uniform vec4 teto;
const float LADO = 26.0;

void vertex() {
	// Os pingos ficam presos ao mundo, embora o desenho siga o personagem.
	vec2 canto = mod(UV2 - centro, LADO) - LADO * 0.5;
	VERTEX.xz += canto;
	VERTEX.y += (1.0 - fract(TIME * 1.7 + UV.x)) * 11.0;
	VERTEX *= step(fract(UV.x * 37.0), 0.45 + 0.55 * aperto);
	vec2 cai = UV2 - centro;
	cai = centro + mod(cai, LADO) - LADO * 0.5;
	if (all(greaterThan(cai, teto.xy)) && all(lessThan(cai, teto.zw))) {
		VERTEX *= 0.0;
	}
}

void fragment() {
	ALBEDO = vec3(0.72, 0.88, 1.0);
	ALPHA = 0.55 * forca;
}
