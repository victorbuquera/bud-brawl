shader_type spatial;
// O quartinho: a mesma luz falsa de figura.gdshader, mais a cor da hora do dia,
// o sol que entra pela janela e anda pelo chão, e o abajur.
render_mode unshaded, cull_back, shadows_disabled;

uniform vec3 origem;
uniform vec3 ambiente = vec3(1.0);
// Para onde o feixe vai a partir da janela, e a sua cor já com a força.
uniform vec3 rumo = vec3(-0.5, -1.0, 1.0);
uniform vec3 feixe = vec3(0.0);
uniform float abajur = 0.0;
const vec3 JANELA = vec3(2.9, 3.95, -2.75);
const vec3 LAMPADA = vec3(-4.7, 3.7, -1.2);
varying vec3 cor;
varying vec3 aqui;
varying vec3 normal_da_sala;

void vertex() {
	normal_da_sala = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	aqui = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origem;
	cor = COLOR.rgb * (0.6 + 0.4 * max(dot(normal_da_sala, normalize(vec3(-0.35, 0.85, 0.4))), 0.0));
}

void fragment() {
	// Volta pelo feixe até o plano da janela: se cai no vidro, é sol.
	float volta = (aqui.z - JANELA.z) / rumo.z;
	vec2 no_vidro = abs((aqui - rumo * volta - JANELA).xy);
	vec2 dentro = smoothstep(vec2(1.62, 1.42), vec2(1.42, 1.22), no_vidro) * smoothstep(vec2(0.03), vec2(0.13), no_vidro);
	float sol = dentro.x * dentro.y * step(0.05, volta) * smoothstep(0.0, 0.3, dot(normalize(normal_da_sala), -normalize(rumo)));
	float perto = 1.0 - smoothstep(0.6, 5.5, distance(aqui, LAMPADA));
	ALBEDO = cor * (ambiente + feixe * sol + vec3(1.0, 0.72, 0.38) * abajur * perto * perto);
}
