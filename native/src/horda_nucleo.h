#pragma once
#include <cstdint>
#include <vector>

namespace bud {

constexpr int TIPOS = 3;
constexpr int MAX_PONTAS = 7;
constexpr int MAX_TIROS = 256;
constexpr int FLOATS_POR_INSTANCIA = 20;

struct Folha {
	float x = 0, z = 0, angulo = 0;
	float meia_largura = 0, dano = 0, alcance = 0;
	int pontas = 0;
	float ponta_x[MAX_PONTAS] = {}, ponta_z[MAX_PONTAS] = {};
};

struct Projetil {
	float x, z, dx, dz, rapidez, dano, resta;
};

class HordaNucleo {
public:
	void configurar(int capacidade, float meia_arena);
	void definir_anel(float minimo, float maximo);
	void definir_alvo(int alvo);
	void limpar();
	int avancar(float dt, float jogador_x, float jogador_z);
	int escrever(int tipo, float *saida) const;

	void atirar(float px, float pz, float dx, float dz, float rapidez, float dano);
	int escrever_tiros(float *saida) const;
	int tiros() const { return (int)projeteis.size(); }
	int mais_proximo(float px, float pz, float raio) const;

	int total() const { return (int)x.size(); }
	int abates() const { return total_abates; }
	int capacidade_por_tipo() const { return (capacidade + TIPOS - 1) / TIPOS; }
	float pos_x(int i) const { return x[i]; }
	float pos_z(int i) const { return z[i]; }
	void adicionar(float px, float pz);

	Folha folha;

private:
	float sortear();
	void nascer(float jogador_x, float jogador_z);
	void remover(int i);
	void montar_grade();
	int celula(float v) const;
	void avancar_tiros(float dt);
	bool folha_acerta(float px, float pz) const;

	std::vector<float> x, z, dir_x, dir_z, recuo_x, recuo_z, vida, brilho, espera, fase, velocidade;
	std::vector<Projetil> projeteis;
	std::vector<uint8_t> tipo;
	std::vector<int> inicio, ordem, celula_de;
	std::vector<float> ordenado_x, ordenado_z;
	float ponta_mundo_x[MAX_PONTAS] = {}, ponta_mundo_z[MAX_PONTAS] = {};
	int por_tipo[TIPOS] = {};
	int capacidade = 0, alvo = 0, total_abates = 0, lado = 0;
	float meia_arena = 35, anel_min = 14, anel_max = 18;
	uint32_t semente = 0x9E3779B9u;
};

} // namespace bud
