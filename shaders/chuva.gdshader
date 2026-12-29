shader_type spatial;
// Um desenho só para a chuva toda: cada pingo cai em laço, com a fase na UV.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec2 centro;
uniform float forca = 0.0;
const float LADO = 26.0;

void vertex() {
	// Os pingos ficam presos ao mundo, embora o desenho siga o personagem.
	vec2 canto = mod(UV2 - centro, LADO) - LADO * 0.5;
	VERTEX.xz += canto;
	VERTEX.y += (1.0 - fract(TIME * 1.7 + UV.x)) * 11.0;
}

void fragment() {
	ALBEDO = vec3(0.72, 0.88, 1.0);
	ALPHA = 0.55 * forca;
}
