shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 cor_a : source_color = vec3(0.36, 0.29, 0.53);
uniform vec3 cor_b : source_color = vec3(0.40, 0.33, 0.58);
varying vec2 plano;

void vertex() {
	plano = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 q = floor(plano * 0.5);
	ALBEDO = mix(cor_a, cor_b, mod(q.x + q.y, 2.0));
}
