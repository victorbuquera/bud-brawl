shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 cor : source_color = vec4(1.0);
uniform float idade = 0.0;
uniform float meia_abertura = 3.2;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	// O leque aponta para +Z do plano, que é +V na textura.
	float dentro = step(d, idade) * step(abs(atan(p.x, p.y)), meia_abertura);
	ALBEDO = cor.rgb;
	ALPHA = cor.a * dentro * (0.35 + 0.65 * smoothstep(idade - 0.3, idade, d)) * (1.0 - idade * 0.8);
}
