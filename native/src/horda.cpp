#include "horda.h"

#include <algorithm>
#include <chrono>

using namespace godot;

void Horda::configurar(const TypedArray<MultiMesh> &novas, const TypedArray<MultiMesh> &novas_tiros, const TypedArray<MultiMesh> &novas_gemas, int capacidade, float meia_arena) {
	ERR_FAIL_COND(novas.size() != bud::TIPOS || novas_tiros.size() != bud::TIPOS_TIRO || novas_gemas.size() != bud::TIPOS_GEMA);
	for (int t = 0; t < bud::TIPOS_GEMA; t++) {
		malhas_gemas[t] = novas_gemas[t];
		ERR_FAIL_COND(malhas_gemas[t].is_null());
		malhas_gemas[t]->set_instance_count(bud::MAX_GEMAS);
		malhas_gemas[t]->set_visible_instance_count(0);
		buffers_gemas[t].resize((int64_t)bud::MAX_GEMAS * bud::FLOATS_POR_INSTANCIA);
		buffers_gemas[t].fill(0);
	}
	for (int t = 0; t < bud::TIPOS_TIRO; t++) {
		malhas_tiros[t] = novas_tiros[t];
		ERR_FAIL_COND(malhas_tiros[t].is_null());
		malhas_tiros[t]->set_instance_count(bud::MAX_TIROS);
		malhas_tiros[t]->set_visible_instance_count(0);
		buffers_tiros[t].resize((int64_t)bud::MAX_TIROS * bud::FLOATS_POR_INSTANCIA);
		buffers_tiros[t].fill(0);
	}
	nucleo.configurar(capacidade, meia_arena);
	for (int t = 0; t < bud::TIPOS; t++) {
		malhas[t] = novas[t];
		ERR_FAIL_COND(malhas[t].is_null());
		malhas[t]->set_instance_count(nucleo.capacidade_por_tipo(t));
		malhas[t]->set_visible_instance_count(0);
		buffers[t].resize((int64_t)nucleo.capacidade_por_tipo(t) * bud::FLOATS_POR_INSTANCIA);
		buffers[t].fill(0);
	}
}

void Horda::definir_folha(const PackedVector2Array &pontas, Vector2 base, float meia_largura, float dano, bool fogo, int copias, float grude) {
	bud::Folha &f = nucleo.folha;
	f.fogo = fogo;
	f.grude = grude;
	f.copias = std::clamp(copias, 1, bud::MAX_FOLHAS);
	f.pontas = std::min((int)pontas.size(), bud::MAX_PONTAS);
	f.meia_largura = meia_largura;
	f.dano = dano;
	f.base_x = base.x;
	f.base_z = base.y;
	f.alcance = (float)base.length() + meia_largura;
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
		if (visiveis > 0)
			malhas[t]->set_buffer(buffers[t]);
		malhas[t]->set_visible_instance_count(visiveis);
	}
	for (int t = 0; t < bud::TIPOS_TIRO; t++) {
		if (malhas_tiros[t].is_null())
			continue;
		const int visiveis = nucleo.escrever_tiros(t, buffers_tiros[t].ptrw());
		if (visiveis > 0)
			malhas_tiros[t]->set_buffer(buffers_tiros[t]);
		malhas_tiros[t]->set_visible_instance_count(visiveis);
	}
	for (int t = 0; t < bud::TIPOS_GEMA; t++) {
		if (malhas_gemas[t].is_null())
			continue;
		const int visiveis = nucleo.escrever_gemas(t, buffers_gemas[t].ptrw());
		if (visiveis > 0)
			malhas_gemas[t]->set_buffer(buffers_gemas[t]);
		malhas_gemas[t]->set_visible_instance_count(visiveis);
	}
	ultimo_usec = (int)std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - antes).count();
	return contatos;
}

Variant Horda::mais_proximo(Vector2 centro, float raio) const {
	const int i = nucleo.mais_proximo(centro.x, centro.y, raio);
	return i < 0 ? Variant() : Variant(Vector2(nucleo.pos_x(i), nucleo.pos_z(i)));
}

void Horda::definir_obstaculos(const Array &retangulos) {
	std::vector<bud::Obstaculo> lista;
	for (int i = 0; i < retangulos.size(); i++) {
		const Rect2 r = retangulos[i];
		const Vector2 meio = r.size * 0.5f, centro = r.position + meio;
		lista.push_back({ (float)centro.x, (float)centro.y, (float)meio.x, (float)meio.y });
	}
	nucleo.definir_obstaculos(lista);
}

Vector2 Horda::afastar(Vector2 onde, float raio) const {
	float px = onde.x, pz = onde.y;
	nucleo.afastar(px, pz, raio);
	return Vector2(px, pz);
}

PackedVector2Array Horda::pontos(const std::vector<float> &lista) {
	PackedVector2Array r;
	for (size_t i = 0; i + 1 < lista.size(); i += 2)
		r.push_back(Vector2(lista[i], lista[i + 1]));
	return r;
}

PackedVector2Array Horda::tirar(std::vector<float> &lista) {
	const PackedVector2Array r = pontos(lista);
	lista.clear();
	return r;
}

PackedVector2Array Horda::tirar_mortes() {
	return tirar(nucleo.mortes);
}

PackedVector3Array Horda::especiais() const {
	PackedVector3Array r;
	for (int i = 0; i < nucleo.total(); i++)
		if (nucleo.papel_de(i) != bud::COMUM)
			r.push_back(Vector3(nucleo.pos_x(i), nucleo.pos_z(i), nucleo.papel_de(i)));
	return r;
}

PackedVector3Array Horda::tirar_quedas_especiais() {
	PackedVector3Array r;
	for (size_t i = 0; i + 2 < nucleo.quedas_especiais.size(); i += 3)
		r.push_back(Vector3(nucleo.quedas_especiais[i], nucleo.quedas_especiais[i + 1], nucleo.quedas_especiais[i + 2]));
	nucleo.quedas_especiais.clear();
	return r;
}

PackedFloat32Array Horda::relogios_especiais() const {
	PackedFloat32Array r;
	for (int i = 0; i < nucleo.total(); i++)
		if (nucleo.papel_de(i) != bud::COMUM)
			r.push_back(nucleo.relogio_de(i));
	return r;
}

Variant Horda::chefe() const {
	const int i = nucleo.chefe();
	return i < 0 ? Variant() : Variant(Vector3(nucleo.pos_x(i), nucleo.pos_z(i), nucleo.vida_de(i) / nucleo.vida_total_do_chefe()));
}

Variant Horda::tirar_queda_do_chefe() {
	if (!nucleo.chefe_caiu)
		return Variant();
	nucleo.chefe_caiu = false;
	return Vector2(nucleo.queda_x, nucleo.queda_z);
}

PackedFloat32Array Horda::tirar_golpes() {
	PackedFloat32Array r;
	r.resize((int64_t)nucleo.golpes.size());
	std::copy(nucleo.golpes.begin(), nucleo.golpes.end(), r.ptrw());
	nucleo.golpes.clear();
	return r;
}

PackedVector2Array Horda::posicoes() const {
	PackedVector2Array r;
	r.resize(nucleo.total());
	for (int i = 0; i < nucleo.total(); i++)
		r.set(i, Vector2(nucleo.pos_x(i), nucleo.pos_z(i)));
	return r;
}

void Horda::_bind_methods() {
	ClassDB::bind_method(D_METHOD("configurar", "malhas", "malhas_tiros", "malhas_gemas", "capacidade", "meia_arena"), &Horda::configurar);
	ClassDB::bind_method(D_METHOD("definir_anel", "minimo", "maximo"), &Horda::definir_anel);
	ClassDB::bind_method(D_METHOD("definir_alvo", "alvo"), &Horda::definir_alvo);
	ClassDB::bind_method(D_METHOD("definir_folha", "pontas", "base", "meia_largura", "dano", "fogo", "copias", "grude"), &Horda::definir_folha, DEFVAL(0.0f));
	ClassDB::bind_method(D_METHOD("avancar", "dt", "jogador", "folha", "angulo"), &Horda::avancar);
	ClassDB::bind_method(D_METHOD("atirar", "origem", "direcao", "rapidez", "dano", "duracao", "tipo", "fura"), &Horda::atirar, DEFVAL(0));
	ClassDB::bind_method(D_METHOD("tiros"), &Horda::tiros);
	ClassDB::bind_method(D_METHOD("mais_proximo", "centro", "raio"), &Horda::mais_proximo);
	ClassDB::bind_method(D_METHOD("explodir", "centro", "raio", "dano", "fogo"), &Horda::explodir);
	ClassDB::bind_method(D_METHOD("enfumacar", "centro", "raio", "dano", "segundos"), &Horda::enfumacar);
	ClassDB::bind_method(D_METHOD("molhar", "centro", "direcao", "alcance", "meia_abertura", "dano", "recuo"), &Horda::molhar);
	ClassDB::bind_method(D_METHOD("molhados"), &Horda::molhados);
	ClassDB::bind_method(D_METHOD("protegidos"), &Horda::protegidos);
	ClassDB::bind_method(D_METHOD("definir_fator_dano", "fator"), &Horda::definir_fator_dano);
	ClassDB::bind_method(D_METHOD("definir_ima", "fator"), &Horda::definir_ima);
	ClassDB::bind_method(D_METHOD("definir_vista", "lado"), &Horda::definir_vista);
	ClassDB::bind_method(D_METHOD("definir_chuva", "sim"), &Horda::definir_chuva);
	ClassDB::bind_method(D_METHOD("raio", "centro", "alcance", "saltos", "dano"), &Horda::raio);
	ClassDB::bind_method(D_METHOD("soltar_especial", "onde", "papel", "vida"), &Horda::soltar_especial);
	ClassDB::bind_method(D_METHOD("especiais"), &Horda::especiais);
	ClassDB::bind_method(D_METHOD("tirar_frituras"), &Horda::tirar_frituras);
	ClassDB::bind_method(D_METHOD("tirar_quedas_especiais"), &Horda::tirar_quedas_especiais);
	ClassDB::bind_method(D_METHOD("enredar", "centro", "raio", "dano", "segundos"), &Horda::enredar);
	ClassDB::bind_method(D_METHOD("presos"), &Horda::presos);
	ClassDB::bind_method(D_METHOD("entontecer", "centro", "raio", "dano", "segundos"), &Horda::entontecer);
	ClassDB::bind_method(D_METHOD("tontos"), &Horda::tontos);
	ClassDB::bind_method(D_METHOD("tirar_vencidos"), &Horda::tirar_vencidos);
	ClassDB::bind_method(D_METHOD("tirar_olhares"), &Horda::tirar_olhares);
	ClassDB::bind_method(D_METHOD("relogios_especiais"), &Horda::relogios_especiais);
	ClassDB::bind_method(D_METHOD("gastar_ouro", "quanto"), &Horda::gastar_ouro);
	ClassDB::bind_method(D_METHOD("atrasar", "centro", "raio", "segundos"), &Horda::atrasar);
	ClassDB::bind_method(D_METHOD("podar", "centro", "direcao", "alcance", "meia_abertura", "parte"), &Horda::podar);
	ClassDB::bind_method(D_METHOD("definir_contagio", "sim"), &Horda::definir_contagio);
	ClassDB::bind_method(D_METHOD("lentos"), &Horda::lentos);
	ClassDB::bind_method(D_METHOD("empurrar", "centro", "direcao", "alcance", "meia_abertura", "forca"), &Horda::empurrar);
	ClassDB::bind_method(D_METHOD("golpear_cone", "centro", "direcao", "alcance", "meia_abertura", "dano", "fogo", "recuo"), &Horda::golpear_cone);
	ClassDB::bind_method(D_METHOD("cercar", "centro", "raio", "quantos"), &Horda::cercar);
	ClassDB::bind_method(D_METHOD("soltar_chefe", "onde", "vida"), &Horda::soltar_chefe);
	ClassDB::bind_method(D_METHOD("chefe"), &Horda::chefe);
	ClassDB::bind_method(D_METHOD("tirar_queda_do_chefe"), &Horda::tirar_queda_do_chefe);
	ClassDB::bind_method(D_METHOD("tirar_golpes"), &Horda::tirar_golpes);
	ClassDB::bind_method(D_METHOD("ouro"), &Horda::ouro);
	ClassDB::bind_method(D_METHOD("soltar_ouro", "onde", "valor"), &Horda::soltar_ouro);
	ClassDB::bind_method(D_METHOD("apagar_fogo_em", "centro", "raio"), &Horda::apagar_fogo_em);
	ClassDB::bind_method(D_METHOD("definir_pressa", "fator"), &Horda::definir_pressa);
	ClassDB::bind_method(D_METHOD("definir_vida", "vida"), &Horda::definir_vida);
	ClassDB::bind_method(D_METHOD("experiencia"), &Horda::experiencia);
	ClassDB::bind_method(D_METHOD("gemas"), &Horda::gemas);
	ClassDB::bind_method(D_METHOD("soltar_gema", "onde", "valor"), &Horda::soltar_gema);
	ClassDB::bind_method(D_METHOD("atrair_gemas"), &Horda::atrair_gemas);
	ClassDB::bind_method(D_METHOD("tirar_mortes"), &Horda::tirar_mortes);
	ClassDB::bind_method(D_METHOD("definir_obstaculos", "retangulos"), &Horda::definir_obstaculos);
	ClassDB::bind_method(D_METHOD("afastar", "onde", "raio"), &Horda::afastar);
	ClassDB::bind_method(D_METHOD("queimando"), &Horda::queimando);
	ClassDB::bind_method(D_METHOD("limpar"), &Horda::limpar);
	ClassDB::bind_method(D_METHOD("total"), &Horda::total);
	ClassDB::bind_method(D_METHOD("abates"), &Horda::abates);
	ClassDB::bind_method(D_METHOD("tempo_usec"), &Horda::tempo_usec);
	ClassDB::bind_method(D_METHOD("posicoes"), &Horda::posicoes);
}
