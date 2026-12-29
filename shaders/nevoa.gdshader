shader_type spatial;
// Nuvem redonda e macia. Como na fagulha, a matriz guarda a receita do voo.
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, skip_vertex_transform, depth_draw_never, depth_test_disabled;

uniform float agora = 0.0;
varying vec4 cor;
varying vec2 lugar;

void vertex() {
	vec3 velocidade = MODEL_MATRIX[0].xyz;
	vec3 tempo = MODEL_MATRIX[1].xyz; // nascimento, duração, tamanho
	float t = agora - tempo.x;
	float fim = t / max(tempo.y, 0.001);
	float viva = step(0.0, t) * step(fim, 1.0) * step(0.001, tempo.y);
	// Sai depressa e freia no ar.
	vec3 p = MODEL_MATRIX[3].xyz + velocidade * (1.0 - exp(-1.8 * t)) / 1.8;
	float cresce = 1.0 - pow(1.0 - clamp(fim, 0.0, 1.0), 3.0);
	lugar = VERTEX.xy;
	vec2 v = VERTEX.xy * tempo.z * (0.35 + 0.65 * cresce) * viva;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz + vec3(v, 0.0);
	cor = COLOR;
	cor.a *= smoothstep(0.0, 0.1, fim) * (1.0 - smoothstep(0.5, 1.0, fim));
}

void fragment() {
	float r = length(lugar);
	ALBEDO = cor.rgb * (0.9 + 0.12 * lugar.y);
	ALPHA = cor.a * (1.0 - smoothstep(0.15, 1.0, r));
}
