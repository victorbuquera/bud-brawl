#pragma once
#include "horda_nucleo.h"

#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/packed_vector3_array.hpp>
#include <godot_cpp/variant/variant.hpp>
#include <godot_cpp/variant/typed_array.hpp>

class Horda : public godot::RefCounted {
	GDCLASS(Horda, godot::RefCounted)

public:
	void configurar(const godot::TypedArray<godot::MultiMesh> &malhas, const godot::TypedArray<godot::MultiMesh> &malhas_tiros, const godot::TypedArray<godot::MultiMesh> &malhas_gemas, int capacidade, float meia_arena);
	void definir_anel(float minimo, float maximo) { nucleo.definir_anel(minimo, maximo); }
	void definir_alvo(int alvo) { nucleo.definir_alvo(alvo); }
	void definir_folha(const godot::PackedVector2Array &pontas, godot::Vector2 base, float meia_largura, float dano, bool fogo, int copias, float grude);
	int avancar(float dt, godot::Vector2 jogador, godot::Vector2 folha, float angulo);
	void atirar(godot::Vector2 origem, godot::Vector2 direcao, float rapidez, float dano, float duracao, int tipo, int fura) { nucleo.atirar(origem.x, origem.y, direcao.x, direcao.y, rapidez, dano, duracao, tipo, fura); }
	int explodir(godot::Vector2 centro, float raio, float dano, bool fogo) { return nucleo.explodir(centro.x, centro.y, raio, dano, fogo); }
	int enfumacar(godot::Vector2 centro, float raio, float dano, float segundos) { return nucleo.enfumacar(centro.x, centro.y, raio, dano, segundos); }
	int molhar(godot::Vector2 centro, godot::Vector2 direcao, float alcance, float meia_abertura, float dano, float recuo) { return nucleo.molhar(centro.x, centro.y, direcao.x, direcao.y, alcance, meia_abertura, dano, recuo); }
	int molhados() const { return nucleo.molhados(); }
	int protegidos() const { return nucleo.protegidos(); }
	void definir_fator_dano(float f) { nucleo.definir_fator_dano(f); }
	void definir_ima(float f) { nucleo.definir_ima(f); }
	void definir_vista(float lado) { nucleo.definir_vista(lado); }
	void definir_chuva(bool sim) { nucleo.definir_chuva(sim); }
	godot::PackedVector2Array raio(godot::Vector2 centro, float alcance, int saltos, float dano) { return pontos(nucleo.raio(centro.x, centro.y, alcance, saltos, dano)); }
	void soltar_especial(godot::Vector2 onde, int papel, float vida) { nucleo.soltar_especial(onde.x, onde.y, papel, vida); }
	// x, z e o papel de cada um.
	godot::PackedVector3Array especiais() const;
	godot::PackedVector2Array tirar_frituras() { return tirar(nucleo.frituras); }
	godot::PackedVector2Array tirar_vencidos() { return tirar(nucleo.vencidos); }
	godot::PackedVector2Array tirar_olhares() { return tirar(nucleo.olhares); }
	// x, z e o papel de quem caiu.
	godot::PackedVector3Array tirar_quedas_especiais();
	// Na mesma ordem de especiais().
	godot::PackedFloat32Array relogios_especiais() const;
	void gastar_ouro(int quanto) { nucleo.gastar_ouro(quanto); }
	int entontecer(godot::Vector2 centro, float raio, float dano, float segundos) { return nucleo.entontecer(centro.x, centro.y, raio, dano, segundos); }
	int tontos() const { return nucleo.tontos(); }
	int enredar(godot::Vector2 centro, float raio, float dano, float segundos) { return nucleo.enredar(centro.x, centro.y, raio, dano, segundos); }
	int presos() const { return nucleo.presos(); }
	int atrasar(godot::Vector2 centro, float raio, float segundos) { return nucleo.atrasar(centro.x, centro.y, raio, segundos); }
	godot::PackedVector2Array podar(godot::Vector2 centro, godot::Vector2 direcao, float alcance, float meia_abertura, float parte) { return pontos(nucleo.podar(centro.x, centro.y, direcao.x, direcao.y, alcance, meia_abertura, parte)); }
	void definir_contagio(bool sim) { nucleo.definir_contagio(sim); }
	int lentos() const { return nucleo.lentos(); }
	void empurrar(godot::Vector2 centro, godot::Vector2 direcao, float alcance, float meia_abertura, float forca) { nucleo.empurrar(centro.x, centro.y, direcao.x, direcao.y, alcance, meia_abertura, forca); }
	int golpear_cone(godot::Vector2 centro, godot::Vector2 direcao, float alcance, float meia_abertura, float dano, bool fogo, float recuo) { return nucleo.golpear_cone(centro.x, centro.y, direcao.x, direcao.y, alcance, meia_abertura, dano, fogo, recuo); }
	int cercar(godot::Vector2 centro, float raio, int quantos) { return nucleo.cercar(centro.x, centro.y, raio, quantos); }
	void soltar_chefe(godot::Vector2 onde, float vida) { nucleo.soltar_chefe(onde.x, onde.y, vida); }
	// x, z e a parte da vida que resta; nulo sem chefe.
	godot::Variant chefe() const;
	// Onde o chefe caiu, uma única vez; nulo se ele não caiu.
	godot::Variant tirar_queda_do_chefe();
	godot::PackedFloat32Array tirar_golpes();
	int ouro() const { return nucleo.ouro(); }
	void soltar_ouro(godot::Vector2 onde, int valor) { nucleo.soltar_gema(onde.x, onde.y, valor, bud::OURO); }
	bool apagar_fogo_em(godot::Vector2 centro, float raio) { return nucleo.apagar_fogo_em(centro.x, centro.y, raio); }
	void definir_pressa(float f) { nucleo.definir_pressa(f); }
	void definir_vida(float vida) { nucleo.definir_vida(vida); }
	int experiencia() const { return nucleo.experiencia(); }
	int gemas() const { return nucleo.gemas(); }
	void soltar_gema(godot::Vector2 onde, int valor) { nucleo.soltar_gema(onde.x, onde.y, valor); }
	void atrair_gemas() { nucleo.atrair_gemas(); }
	godot::PackedVector2Array tirar_mortes();
	void definir_obstaculos(const godot::Array &retangulos);
	godot::Vector2 afastar(godot::Vector2 onde, float raio) const;
	int queimando() const { return nucleo.queimando(); }
	int tiros() const { return nucleo.tiros(); }
	godot::Variant mais_proximo(godot::Vector2 centro, float raio) const;
	void limpar() { nucleo.limpar(); }
	int total() const { return nucleo.total(); }
	int abates() const { return nucleo.abates(); }
	int tempo_usec() const { return ultimo_usec; }
	godot::PackedVector2Array posicoes() const;

protected:
	static void _bind_methods();

private:
	static godot::PackedVector2Array pontos(const std::vector<float> &lista);
	static godot::PackedVector2Array tirar(std::vector<float> &lista);
	bud::HordaNucleo nucleo;
	godot::Ref<godot::MultiMesh> malhas[bud::TIPOS];
	godot::PackedFloat32Array buffers[bud::TIPOS];
	godot::Ref<godot::MultiMesh> malhas_tiros[bud::TIPOS_TIRO];
	godot::PackedFloat32Array buffers_tiros[bud::TIPOS_TIRO];
	godot::Ref<godot::MultiMesh> malhas_gemas[bud::TIPOS_GEMA];
	godot::PackedFloat32Array buffers_gemas[bud::TIPOS_GEMA];
	int ultimo_usec = 0;
};
