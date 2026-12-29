shader_type spatial;
// A mesma luz falsa por vértice das figuras, com a textura do pacote de cidade.
render_mode unshaded, cull_back, shadows_disabled;

uniform sampler2D textura : source_color, filter_linear_mipmap;
varying float luz;

void vertex() {
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	luz = 0.6 + 0.4 * max(dot(n, normalize(vec3(-0.35, 0.85, 0.4))), 0.0);
}

void fragment() {
	ALBEDO = texture(textura, UV).rgb * luz;
}
