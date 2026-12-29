shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

uniform float acesa = 0.0;

void vertex() {
	// Cada bolha tem posição própria, o que basta para não tremerem juntas.
	float t = TIME * 5.0 + MODEL_MATRIX[3].x * 3.0 + MODEL_MATRIX[3].z * 2.0;
	float aperto = sin(t) * 0.07;
	VERTEX *= vec3(1.0 + aperto, 1.0 - aperto, 1.0 + aperto);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float borda = 1.0 - max(dot(n, VIEW), 0.0);
	float brilho = smoothstep(0.93, 0.97, dot(n, normalize(vec3(-0.45, 0.55, 0.7))));
	vec3 arco = 0.75 + 0.25 * cos(borda * 7.0 + n.x * 3.0 + vec3(0.0, 2.1, 4.2));
	ALBEDO = mix(mix(arco, vec3(1.0, 0.42, 0.08), acesa * 0.85), vec3(1.0), brilho);
	ALPHA = max(0.16 + 0.3 * acesa + 0.75 * borda * borda, brilho * 0.95);
}
