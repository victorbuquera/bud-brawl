shader_type spatial;
// Luz falsa por vértice: dispensa luzes e sombras em tempo real.
render_mode unshaded, cull_back, shadows_disabled;

uniform float animado = 0.0;
uniform vec3 cor_pisca : source_color = vec3(1.0);
uniform float pisca = 0.0;
varying vec3 cor;

void vertex() {
	float t = TIME * 9.0 + INSTANCE_CUSTOM.y * 6.2831;
	VERTEX.y += UV.y * abs(sin(t)) * 0.16 * animado;
	VERTEX.y -= UV.x * (0.5 + 0.5 * sin(t * 1.7)) * 0.1 * animado;
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float luz = 0.6 + 0.4 * max(dot(n, normalize(vec3(-0.35, 0.85, 0.4))), 0.0);
	vec3 base = mix(COLOR.rgb, vec3(1.0, 0.35 + 0.2 * sin(t * 2.3), 0.05), INSTANCE_CUSTOM.z * 0.65);
	cor = mix(base * luz, cor_pisca, max(pisca, smoothstep(0.25, 0.55, INSTANCE_CUSTOM.x)));
}

void fragment() {
	ALBEDO = cor;
}
