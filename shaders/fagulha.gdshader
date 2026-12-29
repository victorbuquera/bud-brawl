shader_type spatial;
// Cada partícula é escrita uma vez, ao nascer, e o voo inteiro sai daqui.
// A matriz da instância não é uma matriz: guarda a receita do voo.
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform;

uniform float agora = 0.0;
varying vec3 cor;

void vertex() {
	vec3 velocidade = MODEL_MATRIX[0].xyz;
	vec3 tempo = MODEL_MATRIX[1].xyz; // nascimento, duração, tamanho
	vec3 jeito = MODEL_MATRIX[2].xyz; // gravidade, ângulo, largura
	float t = agora - tempo.x;
	float fim = t / max(tempo.y, 0.001);
	float viva = step(0.0, t) * step(fim, 1.0) * step(0.001, tempo.y);
	vec3 p = MODEL_MATRIX[3].xyz + velocidade * t * (1.0 - 0.4 * fim);
	p.y = max(p.y - 0.5 * jeito.x * t * t, 0.06);
	float a = jeito.y + t * 7.0;
	vec2 v = vec2(VERTEX.x * jeito.z, VERTEX.y) * tempo.z * (1.0 - fim * fim) * viva;
	v = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz + vec3(v, 0.0);
	cor = COLOR.rgb;
}

void fragment() {
	ALBEDO = cor;
}
