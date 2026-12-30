// A luz falsa do jogo, igual para todo shader do mundo. As cores vêm de `luz.gd`.
global uniform vec3 luz_sol;
global uniform vec3 luz_sombra;
global uniform vec3 luz_rumo;
global uniform vec4 luz_poste_a;
global uniform vec4 luz_poste_b;
global uniform vec4 luz_poste_c;
global uniform vec4 luz_poste_d;

const vec3 COR_DO_POSTE = vec3(1.0, 0.66, 0.3);
const float ALCANCE_DO_POSTE = 5.5;

// Dentro da loja e na foto do mapa: sem hora do dia.
float luz_de_estudio(vec3 n) {
	return 0.6 + 0.4 * max(dot(n, normalize(vec3(-0.35, 0.85, 0.4))), 0.0);
}

// Só a câmera do jogo vê todas as camadas; a da vitrine e a do mapa, não.
bool em_estudio(uint camadas) {
	return camadas != 0xFFFFFu;
}

vec3 luz_de_um_poste(vec4 poste, vec3 n, vec3 p) {
	vec3 ate = poste.xyz - p;
	float perto = max(1.0 - dot(ate, ate) / (ALCANCE_DO_POSTE * ALCANCE_DO_POSTE), 0.0);
	return COR_DO_POSTE * (poste.w * perto * (0.45 + 0.55 * max(dot(n, normalize(ate)), 0.0)));
}

vec3 luz_da_rua(vec3 n, vec3 p) {
	vec3 luz = mix(luz_sombra, luz_sol, max(dot(n, luz_rumo), 0.0));
	// O chão já tem a poça de luz desenhada: o poste clareia o que está de pé.
	if (luz_poste_a.w > 0.0 && p.y > 0.12) {
		luz += luz_de_um_poste(luz_poste_a, n, p) + luz_de_um_poste(luz_poste_b, n, p) + luz_de_um_poste(luz_poste_c, n, p) + luz_de_um_poste(luz_poste_d, n, p);
	}
	return luz;
}
