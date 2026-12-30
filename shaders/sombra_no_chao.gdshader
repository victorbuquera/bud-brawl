shader_type spatial;
// A própria peça, achatada no chão para o lado contrário ao do sol. O estêncil
// deixa escurecer uma vez só onde as sombras se cruzam.
render_mode unshaded, blend_mul, depth_draw_never, cull_back, shadows_disabled;
stencil_mode read, write, compare_not_equal, 1;

global uniform vec3 luz_rumo_da_sombra;
global uniform vec3 luz_chao;
// Altura do chão embaixo da peça.
uniform float piso = 0.0;
// Prédio alto não cobre a rua inteira.
uniform float teto = 5.0;
// Altura do chão num pedaço do mundo que não é plano, a pista de skate:
// canto e tamanho em x e z. Sem tamanho, vale só o `piso`.
uniform sampler2D relevo : filter_linear, repeat_disable;
uniform vec4 onde_relevo = vec4(0.0);
varying float altura;
varying vec3 caiu;

float chao_em(vec2 p) {
	if (onde_relevo.z <= 0.0) {
		return piso;
	}
	vec2 uv = (p - onde_relevo.xy) / onde_relevo.zw;
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		return 0.0;
	}
	return textureLod(relevo, uv, 0.0).r;
}

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	altura = p.y - chao_em(p.xz);
	vec2 anda = luz_rumo_da_sombra.xz / luz_rumo_da_sombra.y;
	vec2 pe = p.xz - anda * clamp(altura, 0.0, teto);
	// Na rampa, o ponto em que o raio toca o chão se acha chegando perto aos poucos.
	if (onde_relevo.z > 0.0) {
		for (int i = 0; i < 5; i++) {
			pe = mix(pe, p.xz - anda * clamp(p.y - chao_em(pe), 0.0, teto), 0.7);
		}
	}
	float sobe = chao_em(pe);
	p = vec3(pe.x, sobe + (sobe > 0.05 ? 0.1 : 0.06), pe.y);
	caiu = p;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
}

void fragment() {
	// O que ficou esticado entre a borda da rampa e o chão lá embaixo não é sombra.
	if (altura < 0.1 || (onde_relevo.z > 0.0 && abs(caiu.y - chao_em(caiu.xz)) > 0.3)) {
		discard;
	}
	ALBEDO = luz_chao;
}
