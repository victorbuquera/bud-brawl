#include "horda.h"

#include <algorithm>
#include <chrono>

using namespace godot;

void Horda::configurar(const TypedArray<MultiMesh> &novas, const Ref<MultiMesh> &nova_malha_tiros, int capacidade, float meia_arena) {
	ERR_FAIL_COND(novas.size() != bud::TIPOS || nova_malha_tiros.is_null());
	malha_tiros = nova_malha_tiros;
	malha_tiros->set_instance_count(bud::MAX_TIROS);
	malha_tiros->set_visible_instance_count(0);
	buffer_tiros.resize((int64_t)bud::MAX_TIROS * bud::FLOATS_POR_INSTANCIA);
	buffer_tiros.fill(0);
	nucleo.configurar(capacidade, meia_arena);
	for (int t = 0; t < bud::TIPOS; t++) {
		malhas[t] = novas[t];
		ERR_FAIL_COND(malhas[t].is_null());
		malhas[t]->set_instance_count(nucleo.capacidade_por_tipo());
		malhas[t]->set_visible_instance_count(0);
		buffers[t].resize((int64_t)nucleo.capacidade_por_tipo() * bud::FLOATS_POR_INSTANCIA);
		buffers[t].fill(0);
	}
}

void Horda::definir_folha(const PackedVector2Array &pontas, float meia_largura, float dano) {
	bud::Folha &f = nucleo.folha;
	f.pontas = std::min((int)pontas.size(), bud::MAX_PONTAS);
	f.meia_largura = meia_largura;
	f.dano = dano;
	f.alcance = 0;
	for (int k = 0; k < f.pontas; k++) {
		f.ponta_x[k] = pontas[k].x;
		f.ponta_z[k] = pontas[k].y;
		f.alcance = std::max(f.alcance, (float)pontas[k].length() + meia_largura);
	}
}

int Horda::avancar(float dt, Vector2 jogador, Vector2 folha, float angulo) {
	const auto antes = std::chrono::steady_clock::now();
	nucleo.folha.x = folha.x;
	nucleo.folha.z = folha.y;
	nucleo.folha.angulo = angulo;
	const int contatos = nucleo.avancar(dt, jogador.x, jogador.y);
	for (int t = 0; t < bud::TIPOS; t++) {
		if (malhas[t].is_null())
			continue;
		const int visiveis = nucleo.escrever(t, buffers[t].ptrw());
		malhas[t]->set_buffer(buffers[t]);
		malhas[t]->set_visible_instance_count(visiveis);
	}
	if (malha_tiros.is_valid()) {
		const int visiveis = nucleo.escrever_tiros(buffer_tiros.ptrw());
		malha_tiros->set_buffer(buffer_tiros);
		malha_tiros->set_visible_instance_count(visiveis);
	}
	ultimo_usec = (int)std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - antes).count();
	return contatos;
}

Variant Horda::mais_proximo(Vector2 centro, float raio) const {
	const int i = nucleo.mais_proximo(centro.x, centro.y, raio);
	return i < 0 ? Variant() : Variant(Vector2(nucleo.pos_x(i), nucleo.pos_z(i)));
}

PackedVector2Array Horda::posicoes() const {
	PackedVector2Array r;
	r.resize(nucleo.total());
	for (int i = 0; i < nucleo.total(); i++)
		r.set(i, Vector2(nucleo.pos_x(i), nucleo.pos_z(i)));
	return r;
}

void Horda::_bind_methods() {
	ClassDB::bind_method(D_METHOD("configurar", "malhas", "malha_tiros", "capacidade", "meia_arena"), &Horda::configurar);
	ClassDB::bind_method(D_METHOD("definir_anel", "minimo", "maximo"), &Horda::definir_anel);
	ClassDB::bind_method(D_METHOD("definir_alvo", "alvo"), &Horda::definir_alvo);
	ClassDB::bind_method(D_METHOD("definir_folha", "pontas", "meia_largura", "dano"), &Horda::definir_folha);
	ClassDB::bind_method(D_METHOD("avancar", "dt", "jogador", "folha", "angulo"), &Horda::avancar);
	ClassDB::bind_method(D_METHOD("atirar", "origem", "direcao", "rapidez", "dano"), &Horda::atirar);
	ClassDB::bind_method(D_METHOD("tiros"), &Horda::tiros);
	ClassDB::bind_method(D_METHOD("mais_proximo", "centro", "raio"), &Horda::mais_proximo);
	ClassDB::bind_method(D_METHOD("limpar"), &Horda::limpar);
	ClassDB::bind_method(D_METHOD("total"), &Horda::total);
	ClassDB::bind_method(D_METHOD("abates"), &Horda::abates);
	ClassDB::bind_method(D_METHOD("tempo_usec"), &Horda::tempo_usec);
	ClassDB::bind_method(D_METHOD("posicoes"), &Horda::posicoes);
}
