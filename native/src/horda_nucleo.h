#pragma once
#include <cstdint>
#include <vector>

namespace bud {

// Os três primeiros são a horda; os outros, desenhos só dos especiais.
constexpr int TIPOS_COMUNS = 3;
constexpr int TIPOS = 7;
constexpr int MAX_PROPRIOS = 8;
constexpr int MAX_PONTAS = 8;
constexpr int MAX_TIROS = 256;
constexpr int TIPOS_TIRO = 3;
constexpr int MAX_GEMAS = 512;
constexpr int MAX_TOMBADOS = 128;
constexpr int MAX_GOLPES = 64;
constexpr int FLOATS_POR_GOLPE = 4;
enum TipoGema { EXPERIENCIA = 0, OURO = 1 };
constexpr int TIPOS_GEMA = 2;
enum TipoTiro { SEMENTE = 0, FOGO = 1, LAMINA = 2 };
constexpr int FLOATS_POR_INSTANCIA = 20;

constexpr int MAX_FOLHAS = 4;

struct Folha {
	float x = 0, z = 0, angulo = 0;
	float meia_largura = 0, dano = 0, alcance = 0;
	int pontas = 0;
	// Folhas iguais, espalhadas por igual na volta em torno do jogador.
	int copias = 1;
	bool fogo = false;
	// Segundos que a resina deixa lento quem foi cortado.
	float grude = 0;
	// Onde as pontas se juntam, em relação ao eixo de giro.
	float base_x = 0, base_z = 0;
	float ponta_x[MAX_PONTAS] = {}, ponta_z[MAX_PONTAS] = {};
};

struct Obstaculo {
	float x, z, meio_x, meio_z;
};

struct Projetil {
	float x, z, dx, dz, rapidez, dano, resta;
	int tipo;
	// Quantos ainda atravessa, e o número de quem acabou de atravessar.
	int fura = 0;
	float ignora = -1;
	float idade = 0;
};

// Quem acabou de cair continua desenhado até tombar por inteiro.
struct Tombado {
	float x, z, dir_x, dir_z, vel_x, vel_z, porte, fase;
	int tipo;
	float idade = 0;
};

struct Gema {
	float x, z, rapidez;
	int valor;
	int tipo;
};

// Do Boleto em diante cada um tem desenho próprio: o papel é também o tipo.
enum Papel { COMUM = 0, COZINHEIRO = 1, ESCUDEIRO = 2, BOLETO = 3, BOCA_SECA = 4, PREGUICA = 5, PARANOIA = 6 };

class HordaNucleo {
public:
	void configurar(int capacidade, float meia_arena);
	void definir_anel(float minimo, float maximo);
	void definir_alvo(int alvo);
	void definir_obstaculos(const std::vector<Obstaculo> &novos);
	// Tira um círculo de dentro dos obstáculos; devolve o último que ele tocou, ou -1.
	int afastar(float &px, float &pz, float raio) const;
	void limpar();
	int avancar(float dt, float jogador_x, float jogador_z);
	int escrever(int tipo, float *saida) const;

	void atirar(float px, float pz, float dx, float dz, float rapidez, float dano, float duracao = 1.1f, int tipo = SEMENTE, int fura = 0);
	int escrever_tiros(int tipo, float *saida) const;
	int explodir(float px, float pz, float raio, float dano, bool fogo);
	// Machuca e deixa lento quem está na nuvem.
	int enfumacar(float px, float pz, float raio, float dano, float segundos);
	// Só deixa lento, sem ferir.
	int atrasar(float px, float pz, float raio, float segundos);
	int lentos() const;
	// Machuca e segura no lugar quem está no emaranhado.
	int enredar(float px, float pz, float raio, float dano, float segundos);
	int presos() const;
	// Machuca de leve e deixa rodando sem rumo; tonto não morde.
	int entontecer(float px, float pz, float raio, float dano, float segundos);
	int tontos() const;
	void gastar_ouro(int quanto) { total_ouro = quanto < total_ouro ? total_ouro - quanto : 0; }
	// Como golpear_cone, mas apaga o fogo e deixa molhado.
	int molhar(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float dano, float recuo);
	int molhados() const;
	void definir_fator_dano(float f) { fator_dano = f; }
	// De quantas vezes mais longe o ouro vem até o jogador; a experiência fica como está.
	void definir_ima(float f) { ima = f; }
	// Até onde a Paranoia fica para os lados: em pé, a tela é estreita e ela atiraria escondida.
	void definir_vista(float lado_da_tela) { vista = lado_da_tela; }
	void definir_chuva(bool sim) { chuva = sim; }
	// Pula de inimigo em inimigo; devolve x, z de cada um atingido.
	std::vector<float> raio(float px, float pz, float alcance, int saltos, float dano);
	void soltar_especial(float px, float pz, int papel_novo, float vida_total);
	int papel_de(int i) const { return (int)papel[i]; }
	int protegidos() const;
	// Segundos até o boleto vencer; negativo depois de vencido.
	float relogio_de(int i) const { return relogio[i]; }
	// Onde um Cozinheiro fritou gente e onde um boleto venceu: x, z.
	std::vector<float> frituras, vencidos;
	// De onde uma Paranoia disparou um olhar: x, z.
	std::vector<float> olhares;
	// Onde um especial caiu: x, z e o papel dele.
	std::vector<float> quedas_especiais;
	void empurrar(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float forca);
	int golpear_cone(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float dano, bool com_fogo = true, float recuo = 3);
	// Derruba quem está no cone com pouca vida: até `parte` da vida de um comum. Devolve x, z
	// de todos os que já caíram ali, pela poda ou pelo golpe de antes.
	std::vector<float> podar(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float parte);
	// Ligado, quem queima acende o vizinho.
	void definir_contagio(bool sim) { contagio = sim; }
	// Fecha um anel de inimigos do mesmo tipo em volta do ponto; devolve quantos couberam.
	int cercar(float px, float pz, float raio, int quantos);
	void soltar_chefe(float px, float pz, float vida_total);
	int chefe() const { return indice_chefe; }
	float vida_de(int i) const { return vida[i]; }
	float vida_total_do_chefe() const { return vida_chefe; }
	bool chefe_caiu = false;
	float queda_x = 0, queda_z = 0;
	bool apagar_fogo_em(float px, float pz, float raio);
	void definir_vida(float v) { vida_inicial = v; }
	// Quanto anda mais rápido quem nascer daqui em diante.
	void definir_pressa(float f) { pressa = f; }
	int queimando() const;
	int experiencia() const { return total_experiencia; }
	int ouro() const { return total_ouro; }
	int gemas() const { return (int)chao.size(); }
	void soltar_gema(float px, float pz, int valor, int tipo = EXPERIENCIA);
	void atrair_gemas();
	int escrever_gemas(int tipo, float *saida) const;
	std::vector<float> mortes;
	// x, z, dano e se foi fogo, para a tela mostrar os números.
	std::vector<float> golpes;
	int tiros() const { return (int)projeteis.size(); }
	int mais_proximo(float px, float pz, float raio) const;

	int caindo() const { return (int)tombados.size(); }
	int total() const { return (int)x.size(); }
	int abates() const { return total_abates; }
	// Os desenhos próprios guardam lugar também para os que estão tombando.
	int capacidade_por_tipo(int t = 0) const { return t < TIPOS_COMUNS ? (capacidade + TIPOS_COMUNS - 1) / TIPOS_COMUNS : MAX_PROPRIOS * 2; }
	float pos_x(int i) const { return x[i]; }
	float pos_z(int i) const { return z[i]; }
	void adicionar(float px, float pz, int tipo_pedido = -1);

	Folha folha;

private:
	float sortear();
	void nascer(float jogador_x, float jogador_z);
	float porte_de(int i) const;
	float raio_de(int i) const;
	void proteger();
	void cozinhar(int i, float dt);
	void vencer(int i, float dt);
	void encarar(int i, float distancia, float dt);
	void ferir(int i, float dano, bool com_fogo);
	void recuar(int i, float rx, float rz);
	void remover(int i);
	void montar_grade();
	int celula(float v) const;
	void contagiar(int i);
	void contornar(int i, const Obstaculo &o, float raio, float jogador_x, float jogador_z, float dt);
	void tombar(int i);
	void avancar_tombados(float dt);
	void avancar_tiros(float dt);
	void avancar_gemas(float dt, float jogador_x, float jogador_z);
	bool folha_acerta(float px, float pz, float raio) const;

	std::vector<float> x, z, dir_x, dir_z, recuo_x, recuo_z, vida, brilho, espera, fase, velocidade, fogo, brasa, nascendo, lento, molhado, escudo, papel, relogio, preso, tonto, numero;
	std::vector<Tombado> tombados;
	std::vector<Projetil> projeteis;
	std::vector<Gema> chao;
	std::vector<Obstaculo> obstaculos;
	std::vector<std::vector<uint8_t>> obstaculos_da_celula;
	int total_experiencia = 0, total_ouro = 0;
	float ima = 1;
	int indice_chefe = -1;
	float vida_chefe = 0;
	std::vector<uint8_t> tipo;
	std::vector<int> inicio, ordem, celula_de;
	std::vector<float> ordenado_x, ordenado_z;
	float base_mundo_x = 0, base_mundo_z = 0;
	float copia_x[MAX_FOLHAS] = {}, copia_z[MAX_FOLHAS] = {};
	float ponta_mundo_x[MAX_PONTAS] = {}, ponta_mundo_z[MAX_PONTAS] = {};
	bool chuva = false, contagio = false;
	float proximo_numero = 0;
	float vista = 7;
	float fator_dano = 1;
	int por_tipo[TIPOS] = {};
	float vida_inicial = 2, pressa = 1;
	int capacidade = 0, alvo = 0, total_abates = 0, lado = 0;
	float meia_arena = 35, anel_min = 14, anel_max = 18;
	uint32_t semente = 0x9E3779B9u;
};

} // namespace bud
