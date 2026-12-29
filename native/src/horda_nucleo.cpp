#include "horda_nucleo.h"

#include <algorithm>
#include <cmath>

namespace bud {

namespace {
constexpr float RAIO_INIMIGO = 0.32f;
constexpr float RAIO_JOGADOR = 0.42f;
constexpr float ESPACO = 0.62f;
constexpr float FORCA_SEPARACAO = 7.0f;
constexpr float SEPARACAO_MAX = 5.0f;
constexpr float VIDA = 2.0f;
constexpr float INTERVALO_DANO = 0.25f;
constexpr float TAMANHO_CELULA = 0.8f;
constexpr float RAIO_TIRO = 0.14f;
constexpr float DURACAO_TIRO = 1.1f;
constexpr float RECUO_TIRO = 4.0f;
// Limita o custo quando muitos inimigos se espremem no mesmo canto.
constexpr int MAX_VIZINHOS = 32;
} // namespace

void HordaNucleo::configurar(int nova_capacidade, float nova_meia_arena) {
	capacidade = std::max(0, nova_capacidade);
	meia_arena = nova_meia_arena;
	lado = (int)std::ceil(meia_arena * 2 / TAMANHO_CELULA) + 1;
	inicio.assign((size_t)lado * lado + 1, 0);
	for (auto *v : { &x, &z, &dir_x, &dir_z, &recuo_x, &recuo_z, &vida, &brilho, &espera, &fase, &velocidade })
		v->reserve(capacidade);
	tipo.reserve(capacidade);
	limpar();
}

void HordaNucleo::definir_anel(float minimo, float maximo) {
	anel_min = minimo;
	anel_max = std::max(minimo, maximo);
}

void HordaNucleo::definir_alvo(int novo) {
	alvo = std::clamp(novo, 0, capacidade);
	while (total() > alvo)
		remover(total() - 1);
}

void HordaNucleo::limpar() {
	for (auto *v : { &x, &z, &dir_x, &dir_z, &recuo_x, &recuo_z, &vida, &brilho, &espera, &fase, &velocidade })
		v->clear();
	tipo.clear();
	projeteis.clear();
	std::fill(por_tipo, por_tipo + TIPOS, 0);
	alvo = 0;
	total_abates = 0;
}

float HordaNucleo::sortear() {
	semente ^= semente << 13;
	semente ^= semente >> 17;
	semente ^= semente << 5;
	return (semente >> 8) * (1.0f / 16777216.0f);
}

void HordaNucleo::adicionar(float px, float pz) {
	if (total() >= capacidade)
		return;
	const int t = (int)(std::min_element(por_tipo, por_tipo + TIPOS) - por_tipo);
	por_tipo[t]++;
	tipo.push_back((uint8_t)t);
	x.push_back(px);
	z.push_back(pz);
	dir_x.push_back(0);
	dir_z.push_back(1);
	recuo_x.push_back(0);
	recuo_z.push_back(0);
	vida.push_back(VIDA);
	brilho.push_back(0);
	espera.push_back(0);
	fase.push_back(sortear());
	velocidade.push_back(1.7f + 0.9f * sortear());
}

void HordaNucleo::nascer(float jogador_x, float jogador_z) {
	float px = 0, pz = 0;
	for (int tentativa = 0; tentativa < 12; tentativa++) {
		const float a = sortear() * 6.2831853f;
		const float r = std::sqrt(anel_min * anel_min + (anel_max * anel_max - anel_min * anel_min) * sortear());
		px = jogador_x + std::cos(a) * r;
		pz = jogador_z + std::sin(a) * r;
		if (std::fabs(px) < meia_arena && std::fabs(pz) < meia_arena)
			break;
	}
	adicionar(std::clamp(px, -meia_arena, meia_arena), std::clamp(pz, -meia_arena, meia_arena));
}

void HordaNucleo::remover(int i) {
	por_tipo[tipo[i]]--;
	for (auto *v : { &x, &z, &dir_x, &dir_z, &recuo_x, &recuo_z, &vida, &brilho, &espera, &fase, &velocidade }) {
		(*v)[i] = v->back();
		v->pop_back();
	}
	tipo[i] = tipo.back();
	tipo.pop_back();
}

int HordaNucleo::celula(float v) const {
	return std::clamp((int)((v + meia_arena) / TAMANHO_CELULA), 0, lado - 1);
}

void HordaNucleo::montar_grade() {
	const int n = total();
	std::fill(inicio.begin(), inicio.end(), 0);
	celula_de.resize(n);
	ordem.resize(n);
	ordenado_x.resize(n);
	ordenado_z.resize(n);
	for (int i = 0; i < n; i++) {
		celula_de[i] = celula(z[i]) * lado + celula(x[i]);
		inicio[celula_de[i] + 1]++;
	}
	for (size_t c = 1; c < inicio.size(); c++)
		inicio[c] += inicio[c - 1];
	// Preencher de trás para frente deixa inicio[c + 1] apontando para o começo da célula c.
	for (int i = n - 1; i >= 0; i--) {
		const int p = --inicio[celula_de[i] + 1];
		ordem[p] = i;
		ordenado_x[p] = x[i];
		ordenado_z[p] = z[i];
	}
}

bool HordaNucleo::folha_acerta(float px, float pz) const {
	const float rx = px - folha.x, rz = pz - folha.z;
	const float limite = folha.alcance + RAIO_INIMIGO;
	const float d2 = rx * rx + rz * rz;
	if (d2 > limite * limite)
		return false;
	const float toque = folha.meia_largura + RAIO_INIMIGO;
	for (int k = 0; k < folha.pontas; k++) {
		const float bx = ponta_mundo_x[k], bz = ponta_mundo_z[k];
		const float t = std::clamp((rx * bx + rz * bz) / (bx * bx + bz * bz + 1e-9f), 0.0f, 1.0f);
		const float ex = rx - bx * t, ez = rz - bz * t;
		if (ex * ex + ez * ez <= toque * toque)
			return true;
	}
	return false;
}

int HordaNucleo::avancar(float dt, float jogador_x, float jogador_z) {
	while (total() < alvo)
		nascer(jogador_x, jogador_z);

	const float c = std::cos(folha.angulo), s = std::sin(folha.angulo);
	for (int k = 0; k < folha.pontas; k++) {
		ponta_mundo_x[k] = folha.ponta_x[k] * c + folha.ponta_z[k] * s;
		ponta_mundo_z[k] = -folha.ponta_x[k] * s + folha.ponta_z[k] * c;
	}

	montar_grade();
	const int n = total();
	const float freio = std::exp(-8.0f * dt);
	int contatos = 0;

	for (int o = 0; o < n; o++) {
		const int i = ordem[o];
		const float xi = ordenado_x[o], zi = ordenado_z[o];

		float dx = jogador_x - xi, dz = jogador_z - zi;
		const float d = std::sqrt(dx * dx + dz * dz);
		if (d > 1e-4f) {
			dir_x[i] = dx / d;
			dir_z[i] = dz / d;
		}

		float ex = 0, ez = 0, bloqueio = 0;
		int vistos = 0;
		const int cx = celula(xi), cz = celula(zi);
		for (int gz = std::max(0, cz - 1); gz <= std::min(lado - 1, cz + 1) && vistos < MAX_VIZINHOS; gz++) {
			// inicio[c + 1] é o começo de c, então a faixa das 3 células é contígua.
			const int primeira = gz * lado + std::max(0, cx - 1);
			const int ultima = gz * lado + std::min(lado - 1, cx + 1);
			const int de = inicio[primeira + 1];
			const int ate = (size_t)ultima + 2 < inicio.size() ? inicio[ultima + 2] : n;
			for (int p = de; p < ate && vistos < MAX_VIZINHOS; p++) {
				if (p == o)
					continue;
				float vx = xi - ordenado_x[p], vz = zi - ordenado_z[p];
				float v2 = vx * vx + vz * vz;
				if (v2 >= ESPACO * ESPACO)
					continue;
				vistos++;
				if (v2 < 1e-8f) {
					const float a = (float)i * 2.399963f;
					vx = std::cos(a) * 1e-3f;
					vz = std::sin(a) * 1e-3f;
					v2 = 1e-6f;
				}
				const float v = std::sqrt(v2);
				const float peso = (ESPACO - v) / (ESPACO * v);
				ex += vx * peso;
				ez += vz * peso;
				bloqueio = std::max(bloqueio, -(vx * dir_x[i] + vz * dir_z[i]) * peso);
			}
		}
		ex *= FORCA_SEPARACAO;
		ez *= FORCA_SEPARACAO;
		const float e = std::sqrt(ex * ex + ez * ez);
		if (e > SEPARACAO_MAX) {
			ex *= SEPARACAO_MAX / e;
			ez *= SEPARACAO_MAX / e;
		}

		// Sem isto a pressão das fileiras de trás se acumula e esmaga as da frente.
		const float avanco = velocidade[i] * std::max(0.0f, 1.0f - 4.0f * bloqueio);
		float nx = xi + (dir_x[i] * avanco + ex + recuo_x[i]) * dt;
		float nz = zi + (dir_z[i] * avanco + ez + recuo_z[i]) * dt;
		recuo_x[i] *= freio;
		recuo_z[i] *= freio;

		constexpr float limite = RAIO_INIMIGO + RAIO_JOGADOR;
		dx = nx - jogador_x;
		dz = nz - jogador_z;
		const float d2 = dx * dx + dz * dz;
		if (d2 < limite * limite) {
			contatos++;
			const float dj = std::sqrt(d2);
			if (dj > 1e-4f) {
				nx = jogador_x + dx / dj * limite;
				nz = jogador_z + dz / dj * limite;
			} else {
				nx = jogador_x + limite;
			}
		}
		x[i] = std::clamp(nx, -meia_arena, meia_arena);
		z[i] = std::clamp(nz, -meia_arena, meia_arena);

		brilho[i] = std::max(0.0f, brilho[i] - dt * 6.0f);
		espera[i] = std::max(0.0f, espera[i] - dt);
		if (espera[i] <= 0 && folha.pontas > 0 && folha_acerta(x[i], z[i])) {
			vida[i] -= folha.dano;
			brilho[i] = 1;
			espera[i] = INTERVALO_DANO;
			recuo_x[i] = -dir_x[i] * 7.0f;
			recuo_z[i] = -dir_z[i] * 7.0f;
		}
	}

	avancar_tiros(dt);

	for (int i = n - 1; i >= 0; i--) {
		if (vida[i] <= 0) {
			remover(i);
			total_abates++;
		}
	}
	return contatos;
}

void HordaNucleo::atirar(float px, float pz, float dx, float dz, float rapidez, float dano) {
	const float d = std::sqrt(dx * dx + dz * dz);
	if (d < 1e-5f || tiros() >= MAX_TIROS)
		return;
	projeteis.push_back({ px, pz, dx / d, dz / d, rapidez, dano, DURACAO_TIRO });
}

void HordaNucleo::avancar_tiros(float dt) {
	constexpr float toque = RAIO_INIMIGO + RAIO_TIRO;
	for (int k = tiros() - 1; k >= 0; k--) {
		Projetil &p = projeteis[k];
		const float passo = p.rapidez * dt;
		const float fx = p.x + p.dx * passo, fz = p.z + p.dz * passo;
		// Testa o trecho inteiro percorrido para a semente não atravessar ninguém com FPS baixo.
		const int cx0 = celula(std::min(p.x, fx) - toque), cx1 = celula(std::max(p.x, fx) + toque);
		const int cz0 = celula(std::min(p.z, fz) - toque), cz1 = celula(std::max(p.z, fz) + toque);
		int alvo_atingido = -1;
		float menor = 1e9f;
		for (int gz = cz0; gz <= cz1; gz++) {
			for (int c = gz * lado + cx0; c <= gz * lado + cx1; c++) {
				const int ate = (size_t)c + 2 < inicio.size() ? inicio[c + 2] : (int)ordem.size();
				for (int o = inicio[c + 1]; o < ate; o++) {
					const int i = ordem[o];
					if (vida[i] <= 0)
						continue;
					const float rx = ordenado_x[o] - p.x, rz = ordenado_z[o] - p.z;
					const float t = std::clamp(rx * p.dx + rz * p.dz, 0.0f, passo);
					const float ex = rx - p.dx * t, ez = rz - p.dz * t;
					if (ex * ex + ez * ez <= toque * toque && t < menor) {
						menor = t;
						alvo_atingido = i;
					}
				}
			}
		}
		p.x = fx;
		p.z = fz;
		p.resta -= dt;
		if (alvo_atingido >= 0) {
			vida[alvo_atingido] -= p.dano;
			brilho[alvo_atingido] = 1;
			recuo_x[alvo_atingido] = p.dx * RECUO_TIRO;
			recuo_z[alvo_atingido] = p.dz * RECUO_TIRO;
		}
		if (alvo_atingido >= 0 || p.resta <= 0 || std::fabs(fx) > meia_arena || std::fabs(fz) > meia_arena) {
			p = projeteis.back();
			projeteis.pop_back();
		}
	}
}

int HordaNucleo::mais_proximo(float px, float pz, float raio) const {
	int melhor = -1;
	float menor = raio * raio;
	for (int i = 0; i < total(); i++) {
		const float dx = x[i] - px, dz = z[i] - pz;
		const float d2 = dx * dx + dz * dz;
		if (d2 < menor) {
			menor = d2;
			melhor = i;
		}
	}
	return melhor;
}

int HordaNucleo::escrever_tiros(float *b) const {
	for (const Projetil &p : projeteis) {
		const float instancia[FLOATS_POR_INSTANCIA] = {
			p.dz, 0, p.dx, p.x,
			0, 1, 0, 0.6f,
			-p.dx, 0, p.dz, p.z,
			1, 1, 1, 1,
			0, 0, 0, 0
		};
		std::copy(instancia, instancia + FLOATS_POR_INSTANCIA, b);
		b += FLOATS_POR_INSTANCIA;
	}
	return tiros();
}

int HordaNucleo::escrever(int t, float *b) const {
	int escritos = 0;
	const int n = total();
	for (int i = 0; i < n; i++) {
		if (tipo[i] != t)
			continue;
		const float sn = dir_x[i], cs = dir_z[i];
		const float instancia[FLOATS_POR_INSTANCIA] = {
			cs, 0, sn, x[i],
			0, 1, 0, 0,
			-sn, 0, cs, z[i],
			1, 1, 1, 1,
			brilho[i], fase[i], 0, 0
		};
		std::copy(instancia, instancia + FLOATS_POR_INSTANCIA, b);
		b += FLOATS_POR_INSTANCIA;
		escritos++;
	}
	return escritos;
}

} // namespace bud
