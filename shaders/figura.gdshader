shader_type spatial;
// Luz falsa por vértice: dispensa luzes e sombras em tempo real.
render_mode unshaded, cull_back, shadows_disabled;
#include "luz.gdshaderinc"

uniform float animado = 0.0;
uniform vec3 cor_pisca : source_color = vec3(1.0);
uniform float pisca = 0.0;
varying vec3 cor;

void vertex() {
	// Bicho maior pisa mais devagar.
	float t = TIME * 9.0 / sqrt(length(MODEL_MATRIX[1].xyz)) + INSTANCE_CUSTOM.y * 6.2831;
	// INSTANCE_CUSTOM.w: de -1 a 0 está nascendo; de 0 a 1, tombando.
	float vida = INSTANCE_CUSTOM.w;
	float tombo = max(vida, 0.0);
	// UV.x: 1 é a mandíbula; -1 e -2, as pernas; -3 e -4, os braços.
	if (UV.x < -2.5) {
		VERTEX.y += sin(t * 2.0 + UV.x * 3.1416) * 0.07 * animado;
	} else if (UV.x < -0.5) {
		float passo = t + UV.x * 3.1416;
		VERTEX.z += cos(passo) * 0.13 * animado;
		VERTEX.y += max(sin(passo), 0.0) * 0.1 * animado;
	}
	VERTEX.y -= max(UV.x, 0.0) * (0.5 + 0.5 * sin(t * 1.7)) * 0.1 * animado;
	float pulo = abs(sin(t)) * (1.0 - step(0.0001, tombo));
	if (UV.y > 0.9 && animado > 0.0) {
		float amassa = 0.16 * (1.0 - smoothstep(0.0, 0.45, pulo)) * (1.0 - step(0.0001, tombo)) + 0.25 * INSTANCE_CUSTOM.x;
		VERTEX.y *= 1.0 - amassa;
		VERTEX.xz *= 1.0 + amassa * 0.6;
		float ginga = cos(t) * 0.16 * (1.0 - step(0.0001, tombo));
		VERTEX.xy = mat2(vec2(cos(ginga), sin(ginga)), vec2(-sin(ginga), cos(ginga))) * VERTEX.xy;
		float cai = -tombo * 2.2;
		VERTEX.yz = mat2(vec2(cos(cai), sin(cai)), vec2(-sin(cai), cos(cai))) * VERTEX.yz;
		VERTEX.y += sin(tombo * 3.1416) * 0.8;
	}
	VERTEX.y += UV.y * pulo * 0.2 * animado;
	float cresce = 1.0 + min(vida, 0.0);
	VERTEX *= cresce * (1.0 + 0.5 * sin(cresce * 3.1416)) * (1.0 - tombo * tombo * tombo);
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 luz = vec3(luz_de_estudio(n));
	if (!em_estudio(CAMERA_VISIBLE_LAYERS)) {
		vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		luz = luz_da_rua(n, p);
		// Um fio de luz na beirada separa a figura do asfalto.
		float beira = 1.0 - max(dot(n, normalize(CAMERA_POSITION_WORLD - p)), 0.0);
		luz += luz_sol * (beira * beira * 0.22);
	}
	vec3 base = mix(COLOR.rgb, vec3(1.0, 0.35 + 0.2 * sin(t * 2.3), 0.05), INSTANCE_CUSTOM.z * 0.65);
	cor = mix(base * luz, cor_pisca, max(pisca, smoothstep(0.25, 0.55, INSTANCE_CUSTOM.x)));
}

void fragment() {
	ALBEDO = cor;
}
