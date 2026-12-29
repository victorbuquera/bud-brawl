#pragma once
#include "horda_nucleo.h"

#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/variant.hpp>
#include <godot_cpp/variant/typed_array.hpp>

class Horda : public godot::RefCounted {
	GDCLASS(Horda, godot::RefCounted)

public:
	void configurar(const godot::TypedArray<godot::MultiMesh> &malhas, const godot::Ref<godot::MultiMesh> &malha_tiros, int capacidade, float meia_arena);
	void definir_anel(float minimo, float maximo) { nucleo.definir_anel(minimo, maximo); }
	void definir_alvo(int alvo) { nucleo.definir_alvo(alvo); }
	void definir_folha(const godot::PackedVector2Array &pontas, float meia_largura, float dano);
	int avancar(float dt, godot::Vector2 jogador, godot::Vector2 folha, float angulo);
	void atirar(godot::Vector2 origem, godot::Vector2 direcao, float rapidez, float dano) { nucleo.atirar(origem.x, origem.y, direcao.x, direcao.y, rapidez, dano); }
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
	bud::HordaNucleo nucleo;
	godot::Ref<godot::MultiMesh> malhas[bud::TIPOS];
	godot::PackedFloat32Array buffers[bud::TIPOS];
	godot::Ref<godot::MultiMesh> malha_tiros;
	godot::PackedFloat32Array buffer_tiros;
	int ultimo_usec = 0;
};
