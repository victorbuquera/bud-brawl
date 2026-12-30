shader_type spatial;
// A mesma luz falsa por vértice das figuras, com a textura do pacote de cidade.
render_mode unshaded, cull_back, shadows_disabled;
#include "luz.gdshaderinc"

uniform sampler2D textura : source_color, filter_linear_mipmap;
varying vec3 luz;
varying float pe;

void vertex() {
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	luz = vec3(luz_de_estudio(n));
	pe = 1.0;
	if (!em_estudio(CAMERA_VISIBLE_LAYERS)) {
		vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		luz = luz_da_rua(n, p);
		// Parede e lataria escurecem perto do chão.
		pe = abs(n.y) < 0.7 ? p.y / 1.3 : 1.0;
	}
}

void fragment() {
	ALBEDO = texture(textura, UV).rgb * luz * (0.76 + 0.24 * clamp(pe, 0.0, 1.0));
}
