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
constexpr float INTERVALO_DANO = 0.25f;
constexpr float TAMANHO_CELULA = 0.8f;
constexpr float RAIO_TIRO = 0.14f;
constexpr float DURACAO_FOGO = 2.5f;
constexpr float DANO_FOGO = 0.7f;
constexpr float INTERVALO_BRASA = 0.5f;
constexpr float PORTE_CHEFE = 2.8f;
constexpr float VELOCIDADE_CHEFE = 2.3f;
// O chefe quase não recua: empurrado como os outros, nunca chegaria perto.
constexpr float RECUO_CHEFE = 0.15f;
constexpr float PORTE_ESPECIAL = 1.7f;
constexpr float VELOCIDADE_ESPECIAL = 1.9f;
constexpr float RECUO_ESPECIAL = 0.4f;
constexpr float RAIO_ESCUDO = 4.0f;
constexpr float DURACAO_ESCUDO = 0.3f;
constexpr float DANO_COM_ESCUDO = 0.2f;
// O Cozinheiro para a esta distância do jogador e fica fritando.
constexpr float DISTANCIA_COZINHEIRO = 6.0f;
constexpr float ENTRE_FRITURAS = 4.5f;
constexpr int POR_FRITURA = 5;
constexpr float PRAZO_BOLETO = 14.0f;
constexpr float ENTRE_JUROS = 8.0f;
constexpr float PRESSA_JUROS = 0.7f;
constexpr float VELOCIDADE_VENCIDO = 3.6f;
// Molhada, a Boca Seca amolece.
constexpr float DANO_BOCA_MOLHADA = 2.0f;
// O sofá é lento e quase não sai do lugar com pancada.
constexpr float VELOCIDADE_PREGUICA = 1.2f;
constexpr float RECUO_PREGUICA = 0.1f;
// A Paranoia encara de longe: foge de quem chega perto e só dispara com o jogador à vista.
constexpr float PERTO_DEMAIS = 5.0f;
constexpr float DISTANCIA_PARANOIA = 7.0f;
constexpr float ALCANCE_OLHAR = 7.7f;
constexpr float ENTRE_OLHARES = 2.6f;
constexpr float VOLTA_TONTO = 5.0f;
constexpr float LERDEZA_TONTO = 0.6f;
constexpr float DURACAO_MOLHADO = 4.0f;
constexpr float SALTO_RAIO = 3.4f;
constexpr float CHANCE_OURO = 0.2f;
constexpr float DURACAO_NASCER = 0.35f;
constexpr float DURACAO_TOMBO = 0.45f;
constexpr float DURACAO_TOMBO_CHEFE = 1.0f;
constexpr float RECUO_TIRO = 4.0f;
// A semente que atravessa perde força.
constexpr float DANO_DEPOIS_DE_FURAR = 0.6f;
// O fogo só passa enquanto está forte, e chega mais fraco no vizinho: assim ele sempre acaba.
constexpr float FOGO_PARA_PASSAR = 0.9f;
constexpr float FOGO_QUE_PASSA = 0.75f;
constexpr float ALCANCE_CONTAGIO = 1.0f;
// Uma gema colada ao obstáculo ficaria escondida atrás dele na tela.
constexpr float RAIO_GEMA = 0.9f;
constexpr float RAIO_ATRACAO = 2.4f;
constexpr float RAIO_COLETA = 0.55f;
// Limita o custo quando muitos inimigos se espremem no mesmo canto.
constexpr int MAX_VIZINHOS = 32;
} // namespace

void HordaNucleo::configurar(int nova_capacidade, float nova_meia_arena) {
	capacidade = std::max(0, nova_capacidade);
	meia_arena = nova_meia_arena;
	lado = (int)std::ceil(meia_arena * 2 / TAMANHO_CELULA) + 1;
	inicio.assign((size_t)lado * lado + 1, 0);
	obstaculos.clear();
	obstaculos_da_celula.assign((size_t)lado * lado, {});
	for (auto *v : { &x, &z, &dir_x, &dir_z, &recuo_x, &recuo_z, &vida, &brilho, &espera, &fase, &velocidade, &fogo, &brasa, &nascendo, &lento, &molhado, &escudo, &papel, &relogio, &preso, &tonto, &numero })
		v->reserve(capacidade);
	tipo.reserve(capacidade);
	limpar();
}

void HordaNucleo::definir_anel(float minimo, float maximo) {
	anel_min = minimo;
	anel_max = std::max(minimo, maximo);
}

void HordaNucleo::definir_alvo(int novo) {
	const int antes = alvo;
	alvo = std::clamp(novo, 0, capacidade);
	// Quem veio num cerco passa do alvo de propósito e só sai quando o alvo encolhe.
	while ((alvo < antes || alvo == 0) && total() > alvo)
		remover(total() - 1);
}

void HordaNucleo::limpar() {
	for (auto *v : { &x, &z, &dir_x, &dir_z, &recuo_x, &recuo_z, &vida, &brilho, &espera, &fase, &velocidade, &fogo, &brasa, &nascendo, &lento, &molhado, &escudo, &papel, &relogio, &preso, &tonto, &numero })
		v->clear();
	tipo.clear();
	projeteis.clear();
	chao.clear();
	tombados.clear();
	mortes.clear();
	golpes.clear();
	frituras.clear();
	quedas_especiais.clear();
	vencidos.clear();
	olhares.clear();
	chuva = false;
	total_experiencia = 0;
	total_ouro = 0;
	indice_chefe = -1;
	chefe_caiu = false;
	std::fill(por_tipo, por_tipo + TIPOS, 0);
	alvo = 0;
	total_abates = 0;
	proximo_numero = 0;
}

float HordaNucleo::sortear() {
	semente ^= semente << 13;
	semente ^= semente >> 17;
	semente ^= semente << 5;
	return (semente >> 8) * (1.0f / 16777216.0f);
}

float HordaNucleo::raio_de(int i) const {
	return RAIO_INIMIGO * porte_de(i);
}

float HordaNucleo::porte_de(int i) const {
	return i == indice_chefe ? PORTE_CHEFE : papel[i] > 0 ? PORTE_ESPECIAL : 1.0f;
}

void HordaNucleo::ferir(int i, float dano, bool com_fogo) {
	dano *= fator_dano;
	if (escudo[i] > 0)
		dano *= DANO_COM_ESCUDO;
	if (papel[i] == BOCA_SECA && molhado[i] > 0)
		dano *= DANO_BOCA_MOLHADA;
	vida[i] -= dano;
	brilho[i] = 1;
	if (golpes.size() < (size_t)MAX_GOLPES * FLOATS_POR_GOLPE)
		golpes.insert(golpes.end(), { x[i], z[i], dano, com_fogo ? 1.0f : 0.0f });
}

void HordaNucleo::adicionar(float px, float pz, int tipo_pedido) {
	if (total() >= capacidade)
		return;
	const bool cabe = tipo_pedido >= 0 && tipo_pedido < TIPOS && por_tipo[tipo_pedido] < capacidade_por_tipo(tipo_pedido);
	const int t = cabe ? tipo_pedido : (int)(std::min_element(por_tipo, por_tipo + TIPOS_COMUNS) - por_tipo);
	por_tipo[t]++;
	tipo.push_back((uint8_t)t);
	x.push_back(px);
	z.push_back(pz);
	dir_x.push_back(0);
	dir_z.push_back(1);
	recuo_x.push_back(0);
	recuo_z.push_back(0);
	vida.push_back(vida_inicial);
	fogo.push_back(0);
	brasa.push_back(0);
	nascendo.push_back(1);
	lento.push_back(0);
	molhado.push_back(0);
	escudo.push_back(0);
	papel.push_back(COMUM);
	relogio.push_back(0);
	preso.push_back(0);
	tonto.push_back(0);
	numero.push_back(proximo_numero++);
	brilho.push_back(0);
	espera.push_back(0);
	fase.push_back(sortear());
	velocidade.push_back((1.7f + 0.9f * sortear()) * pressa);
}

void HordaNucleo::nascer(float jogador_x, float jogador_z) {
	const float a = sortear() * 6.2831853f;
	const float r = std::sqrt(anel_min * anel_min + (anel_max * anel_max - anel_min * anel_min) * sortear());
	const float dx = std::cos(a) * r, dz = std::sin(a) * r;
	// Espelhar para dentro da arena mantém a distância; prender à borda poria gente em cima do jogador.
	const float px = std::fabs(jogador_x + dx) < meia_arena ? jogador_x + dx : jogador_x - dx;
	const float pz = std::fabs(jogador_z + dz) < meia_arena ? jogador_z + dz : jogador_z - dz;
	adicionar(std::clamp(px, -meia_arena, meia_arena), std::clamp(pz, -meia_arena, meia_arena));
}

int HordaNucleo::cercar(float px, float pz, float raio, int quantos) {
	const int t = (int)(sortear() * TIPOS_COMUNS) % TIPOS_COMUNS;
	const int antes = total();
	for (int k = 0; k < quantos; k++) {
		const float a = 6.2831853f * k / quantos;
		float ex = px + std::cos(a) * raio, ez = pz + std::sin(a) * raio;
		// Trazer para dentro quem ficou fora da arena o poria em cima do jogador.
		if (std::fabs(ex) > meia_arena || std::fabs(ez) > meia_arena)
			continue;
		afastar(ex, ez, RAIO_INIMIGO);
		adicionar(ex, ez, t);
	}
	return total() - antes;
}

void HordaNucleo::soltar_chefe(float px, float pz, float vida_total) {
	if (indice_chefe >= 0 || total() >= capacidade)
		return;
	afastar(px, pz, RAIO_INIMIGO * PORTE_CHEFE);
	adicionar(px, pz);
	indice_chefe = total() - 1;
	vida[indice_chefe] = vida_chefe = vida_total;
	velocidade[indice_chefe] = VELOCIDADE_CHEFE;
}

void HordaNucleo::soltar_especial(float px, float pz, int papel_novo, float vida_total) {
	const bool proprio = papel_novo >= TIPOS_COMUNS;
	if (total() >= capacidade || papel_novo >= TIPOS || (proprio && por_tipo[papel_novo] >= MAX_PROPRIOS))
		return;
	afastar(px, pz, RAIO_INIMIGO * PORTE_ESPECIAL);
	adicionar(px, pz, proprio ? papel_novo : -1);
	vida.back() = vida_total;
	papel.back() = (float)papel_novo;
	velocidade.back() = papel_novo == PREGUICA ? VELOCIDADE_PREGUICA : VELOCIDADE_ESPECIAL;
	relogio.back() = papel_novo == BOLETO ? PRAZO_BOLETO : papel_novo == PARANOIA ? ENTRE_OLHARES : ENTRE_FRITURAS * 0.5f;
}

// O Escudeiro não se protege: ele é a brecha.
void HordaNucleo::proteger() {
	for (int e = 0; e < total(); e++) {
		if (papel[e] != ESCUDEIRO || vida[e] <= 0)
			continue;
		for (int i = 0; i < total(); i++) {
			const float dx = x[i] - x[e], dz = z[i] - z[e];
			if (papel[i] != ESCUDEIRO && i != indice_chefe && dx * dx + dz * dz < RAIO_ESCUDO * RAIO_ESCUDO)
				escudo[i] = DURACAO_ESCUDO;
		}
	}
}

int HordaNucleo::protegidos() const {
	return (int)std::count_if(escudo.begin(), escudo.end(), [](float s) { return s > 0; });
}

void HordaNucleo::cozinhar(int i, float dt) {
	relogio[i] -= dt;
	if (relogio[i] > 0 || vida[i] <= 0)
		return;
	relogio[i] = ENTRE_FRITURAS;
	frituras.push_back(x[i]);
	frituras.push_back(z[i]);
}

// Vence uma vez e depois cobra juros de tempos em tempos, cada vez mais apressado.
void HordaNucleo::vencer(int i, float dt) {
	const float antes = relogio[i];
	relogio[i] -= dt;
	const bool agora = antes > 0 ? relogio[i] <= 0 : (int)(-antes / ENTRE_JUROS) != (int)(-relogio[i] / ENTRE_JUROS);
	if (!agora || vida[i] <= 0)
		return;
	velocidade[i] = std::min(VELOCIDADE_VENCIDO, velocidade[i] + PRESSA_JUROS);
	vencidos.push_back(x[i]);
	vencidos.push_back(z[i]);
}

// Longe demais ou tonta, ela perde a mira e recomeça a contar.
void HordaNucleo::encarar(int i, float distancia, float dt) {
	if (distancia > ALCANCE_OLHAR || tonto[i] > 0) {
		relogio[i] = ENTRE_OLHARES;
		return;
	}
	relogio[i] -= dt;
	if (relogio[i] > 0 || vida[i] <= 0)
		return;
	relogio[i] = ENTRE_OLHARES;
	olhares.push_back(x[i]);
	olhares.push_back(z[i]);
}

// Um golpe fraco não pode cancelar um empurrão forte que ainda está em curso.
void HordaNucleo::recuar(int i, float rx, float rz) {
	if (i == indice_chefe) {
		rx *= RECUO_CHEFE;
		rz *= RECUO_CHEFE;
	} else if (papel[i] > 0) {
		const float r = papel[i] == PREGUICA ? RECUO_PREGUICA : RECUO_ESPECIAL;
		rx *= r;
		rz *= r;
	}
	if (rx * rx + rz * rz < recuo_x[i] * recuo_x[i] + recuo_z[i] * recuo_z[i])
		return;
	recuo_x[i] = rx;
	recuo_z[i] = rz;
}

void HordaNucleo::remover(int i) {
	por_tipo[tipo[i]]--;
	for (auto *v : { &x, &z, &dir_x, &dir_z, &recuo_x, &recuo_z, &vida, &brilho, &espera, &fase, &velocidade, &fogo, &brasa, &nascendo, &lento, &molhado, &escudo, &papel, &relogio, &preso, &tonto, &numero }) {
		(*v)[i] = v->back();
		v->pop_back();
	}
	tipo[i] = tipo.back();
	tipo.pop_back();
	if (indice_chefe == i)
		indice_chefe = -1;
	else if (indice_chefe == total())
		indice_chefe = i;
}

int HordaNucleo::celula(float v) const {
	return std::clamp((int)((v + meia_arena) / TAMANHO_CELULA), 0, lado - 1);
}

void HordaNucleo::definir_obstaculos(const std::vector<Obstaculo> &novos) {
	obstaculos.assign(novos.begin(), novos.begin() + std::min<size_t>(novos.size(), 255));
	for (auto &c : obstaculos_da_celula)
		c.clear();
	for (size_t k = 0; k < obstaculos.size(); k++) {
		const Obstaculo &o = obstaculos[k];
		constexpr float folga = std::max(RAIO_JOGADOR + 0.1f, RAIO_GEMA);
		for (int gz = celula(o.z - o.meio_z - folga); gz <= celula(o.z + o.meio_z + folga); gz++)
			for (int gx = celula(o.x - o.meio_x - folga); gx <= celula(o.x + o.meio_x + folga); gx++)
				obstaculos_da_celula[(size_t)gz * lado + gx].push_back((uint8_t)k);
	}
}

int HordaNucleo::afastar(float &px, float &pz, float raio) const {
	int tocado = -1;
	for (const uint8_t k : obstaculos_da_celula[(size_t)celula(pz) * lado + celula(px)]) {
		const Obstaculo &o = obstaculos[k];
		const float rx = px - o.x, rz = pz - o.z;
		const float fora_x = std::fabs(rx) - o.meio_x, fora_z = std::fabs(rz) - o.meio_z;
		if (fora_x >= raio || fora_z >= raio)
			continue;
		const float sx = rx < 0 ? -1.0f : 1.0f, sz = rz < 0 ? -1.0f : 1.0f;
		if (fora_x > 0 && fora_z > 0) {
			const float d = std::sqrt(fora_x * fora_x + fora_z * fora_z);
			if (d >= raio)
				continue;
			px = o.x + sx * (o.meio_x + fora_x / d * raio);
			pz = o.z + sz * (o.meio_z + fora_z / d * raio);
		} else if (fora_x > fora_z) {
			px = o.x + sx * (o.meio_x + raio);
		} else {
			pz = o.z + sz * (o.meio_z + raio);
		}
		tocado = k;
	}
	return tocado;
}

static bool cruza(const Obstaculo &o, float folga, float ax, float az, float bx, float bz) {
	float entra = 0, sai = 1;
	const float eixos[2][4] = { { ax - o.x, bx - ax, o.meio_x + folga }, { az - o.z, bz - az, o.meio_z + folga } };
	for (const auto &e : eixos) {
		if (std::fabs(e[1]) < 1e-6f) {
			if (std::fabs(e[0]) >= e[2])
				return false;
			continue;
		}
		const float t1 = (-e[2] - e[0]) / e[1], t2 = (e[2] - e[0]) / e[1];
		entra = std::max(entra, std::min(t1, t2));
		sai = std::min(sai, std::max(t1, t2));
	}
	return entra < sai;
}

// Anda rente ao obstáculo até a quina que dá o caminho mais curto. Só escorregar
// deixaria a horda presa atrás de um carro com o jogador bem do outro lado.
void HordaNucleo::contornar(int i, const Obstaculo &o, float raio, float jogador_x, float jogador_z, float dt) {
	const float folga = raio + 0.05f;
	const float fora_x = std::fabs(x[i] - o.x) - o.meio_x, fora_z = std::fabs(z[i] - o.z) - o.meio_z;
	const bool na_face_x = fora_x > fora_z;
	const float normal = na_face_x ? (x[i] < o.x ? -1.0f : 1.0f) : (z[i] < o.z ? -1.0f : 1.0f);
	if ((na_face_x ? dir_x[i] : dir_z[i]) * normal >= 0)
		return;
	float melhor = 1e9f, sentido = 0;
	for (const float s : { -1.0f, 1.0f }) {
		float lx = na_face_x ? normal : s, lz = na_face_x ? s : normal;
		float qx = o.x + lx * (o.meio_x + folga), qz = o.z + lz * (o.meio_z + folga);
		float caminho = std::hypot(qx - x[i], qz - z[i]);
		// Se da quina ainda não se vê o jogador, segue para a próxima. Medir a reta por
		// dentro do obstáculo faria as duas faces de uma quina discordarem e prenderia o inimigo.
		bool anda_em_x = na_face_x;
		for (int k = 0; k < 2 && cruza(o, raio, qx, qz, jogador_x, jogador_z); k++) {
			(anda_em_x ? lx : lz) *= -1;
			anda_em_x = !anda_em_x;
			const float nx = o.x + lx * (o.meio_x + folga), nz = o.z + lz * (o.meio_z + folga);
			caminho += std::hypot(nx - qx, nz - qz);
			qx = nx;
			qz = nz;
		}
		caminho += std::hypot(jogador_x - qx, jogador_z - qz);
		if (caminho < melhor) {
			melhor = caminho;
			sentido = s;
		}
	}
	(na_face_x ? z[i] : x[i]) += sentido * velocidade[i] * dt;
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

bool HordaNucleo::folha_acerta(float px, float pz, float raio) const {
	const float limite = folha.alcance + raio;
	const float toque = folha.meia_largura + raio;
	for (int f = 0; f < folha.copias; f++) {
		const float rx = px - copia_x[f], rz = pz - copia_z[f];
		if (rx * rx + rz * rz > limite * limite)
			continue;
		for (int k = 0; k < folha.pontas; k++) {
			const float bx = ponta_mundo_x[k] - base_mundo_x, bz = ponta_mundo_z[k] - base_mundo_z;
			const float qx = rx - base_mundo_x, qz = rz - base_mundo_z;
			const float t = std::clamp((qx * bx + qz * bz) / (bx * bx + bz * bz + 1e-9f), 0.0f, 1.0f);
			const float ex = qx - bx * t, ez = qz - bz * t;
			if (ex * ex + ez * ez <= toque * toque)
				return true;
		}
	}
	return false;
}

int HordaNucleo::avancar(float dt, float jogador_x, float jogador_z) {
	while (total() < alvo)
		nascer(jogador_x, jogador_z);

	const float c = std::cos(folha.angulo), s = std::sin(folha.angulo);
	base_mundo_x = folha.base_x * c + folha.base_z * s;
	base_mundo_z = -folha.base_x * s + folha.base_z * c;
	for (int k = 0; k < folha.pontas; k++) {
		ponta_mundo_x[k] = folha.ponta_x[k] * c + folha.ponta_z[k] * s;
		ponta_mundo_z[k] = -folha.ponta_x[k] * s + folha.ponta_z[k] * c;
	}
	const float longe_x = folha.x - jogador_x, longe_z = folha.z - jogador_z;
	for (int f = 0; f < folha.copias; f++) {
		const float a = 6.2831853f * f / folha.copias;
		copia_x[f] = jogador_x + longe_x * std::cos(a) + longe_z * std::sin(a);
		copia_z[f] = jogador_z - longe_x * std::sin(a) + longe_z * std::cos(a);
	}

	proteger();
	montar_grade();
	const int n = total();
	const size_t frituras_antes = frituras.size();
	const float freio = std::exp(-8.0f * dt);
	int contatos = 0;
	const bool tem_chefe = indice_chefe >= 0;
	const float chefe_x = tem_chefe ? x[indice_chefe] : 0, chefe_z = tem_chefe ? z[indice_chefe] : 0;

	for (int o = 0; o < n; o++) {
		const int i = ordem[o];
		const float xi = ordenado_x[o], zi = ordenado_z[o];

		float dx = jogador_x - xi, dz = jogador_z - zi;
		const float d = std::sqrt(dx * dx + dz * dz);
		if (d > 1e-4f) {
			dir_x[i] = dx / d;
			dir_z[i] = dz / d;
		}
		if (tonto[i] > 0) {
			const float a = tonto[i] * VOLTA_TONTO + fase[i] * 6.2831853f;
			dir_x[i] = std::cos(a);
			dir_z[i] = std::sin(a);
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
		// Parado, o Cozinheiro também não se deixa empurrar por quem acabou de fritar.
		if (i == indice_chefe || (papel[i] == COZINHEIRO && d < DISTANCIA_COZINHEIRO))
			ex = ez = bloqueio = 0;
		ex *= FORCA_SEPARACAO;
		ez *= FORCA_SEPARACAO;
		const float e = std::sqrt(ex * ex + ez * ez);
		if (e > SEPARACAO_MAX) {
			ex *= SEPARACAO_MAX / e;
			ez *= SEPARACAO_MAX / e;
		}

		// Sem isto a pressão das fileiras de trás se acumula e esmaga as da frente.
		const float lerdeza = (lento[i] <= 0 ? 1.0f : i == indice_chefe ? 0.75f : 0.4f) * (tonto[i] > 0 ? LERDEZA_TONTO : 1.0f);
		const float na_tela = papel[i] == PARANOIA ? std::hypot((jogador_x - xi) * DISTANCIA_PARANOIA / vista, jogador_z - zi) : d;
		const bool recua = papel[i] == PARANOIA && na_tela < PERTO_DEMAIS && tonto[i] <= 0;
		const bool parado = (papel[i] == COZINHEIRO && d < DISTANCIA_COZINHEIRO) || (papel[i] == PARANOIA && na_tela < DISTANCIA_PARANOIA && !recua && tonto[i] <= 0);
		if (papel[i] == COZINHEIRO)
			cozinhar(i, dt);
		else if (papel[i] == BOLETO)
			vencer(i, dt);
		else if (papel[i] == PARANOIA)
			encarar(i, na_tela, dt);
		const float avanco = parado || (preso[i] > 0 && i != indice_chefe) ? 0.0f : velocidade[i] * lerdeza * (recua ? -1.0f : std::max(0.0f, 1.0f - 4.0f * bloqueio));
		float nx = xi + (dir_x[i] * avanco + ex + recuo_x[i]) * dt;
		float nz = zi + (dir_z[i] * avanco + ez + recuo_z[i]) * dt;
		recuo_x[i] *= freio;
		recuo_z[i] *= freio;

		if (tem_chefe && i != indice_chefe) {
			const float fx = nx - chefe_x, fz = nz - chefe_z;
			constexpr float longe = RAIO_INIMIGO * (PORTE_CHEFE + 1);
			const float f = std::sqrt(fx * fx + fz * fz);
			if (f < longe && f > 1e-4f) {
				nx += fx / f * std::min(longe - f, 6 * dt);
				nz += fz / f * std::min(longe - f, 6 * dt);
			}
		}

		const float raio = raio_de(i);
		const float limite = raio + RAIO_JOGADOR;
		dx = nx - jogador_x;
		dz = nz - jogador_z;
		const float d2 = dx * dx + dz * dz;
		if (d2 < limite * limite) {
			contatos += tonto[i] > 0 ? 0 : i == indice_chefe ? 4 : 1;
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
		const int tocado = afastar(x[i], z[i], raio);
		if (tocado >= 0 && !recua)
			contornar(i, obstaculos[tocado], raio, jogador_x, jogador_z, dt);

		brilho[i] = std::max(0.0f, brilho[i] - dt * 6.0f);
		lento[i] = std::max(0.0f, lento[i] - dt);
		nascendo[i] = std::max(0.0f, nascendo[i] - dt / DURACAO_NASCER);
		molhado[i] = std::max(0.0f, molhado[i] - dt);
		preso[i] = std::max(0.0f, preso[i] - dt);
		tonto[i] = std::max(0.0f, tonto[i] - dt);
		escudo[i] = std::max(0.0f, escudo[i] - dt);
		if (chuva)
			fogo[i] = 0;
		if (fogo[i] > 0) {
			fogo[i] = std::max(0.0f, fogo[i] - dt);
			brasa[i] += dt;
			if (brasa[i] >= INTERVALO_BRASA) {
				brasa[i] -= INTERVALO_BRASA;
				ferir(i, DANO_FOGO * INTERVALO_BRASA, true);
				if (contagio && fogo[i] > FOGO_PARA_PASSAR)
					contagiar(i);
			}
		}
		espera[i] = std::max(0.0f, espera[i] - dt);
		if (espera[i] <= 0 && folha.pontas > 0 && folha_acerta(x[i], z[i], raio)) {
			ferir(i, folha.dano, folha.fogo);
			if (folha.fogo)
				fogo[i] = DURACAO_FOGO;
			lento[i] = std::max(lento[i], folha.grude);
			espera[i] = INTERVALO_DANO;
			recuar(i, -dir_x[i] * 7.0f, -dir_z[i] * 7.0f);
		}
	}

	avancar_tiros(dt);
	avancar_tombados(dt);
	const size_t frituras_novas = frituras.size();
	for (size_t k = frituras_antes; k + 1 < frituras_novas; k += 2) {
		for (int q = 0; q < POR_FRITURA; q++) {
			const float a = 6.2831853f * q / POR_FRITURA;
			float px = std::clamp(frituras[k] + std::cos(a) * 1.3f, -meia_arena, meia_arena);
			float pz = std::clamp(frituras[k + 1] + std::sin(a) * 1.3f, -meia_arena, meia_arena);
			afastar(px, pz, RAIO_INIMIGO);
			adicionar(px, pz);
		}
	}

	for (int i = n - 1; i >= 0; i--) {
		if (vida[i] <= 0) {
			tombar(i);
			mortes.push_back(x[i]);
			mortes.push_back(z[i]);
			if (i == indice_chefe) {
				chefe_caiu = true;
				queda_x = x[i];
				queda_z = z[i];
				soltar_gema(x[i], z[i], 8);
				for (int k = 0; k < 8; k++)
					soltar_gema(x[i] + std::cos(k * 0.7854f) * 1.4f, z[i] + std::sin(k * 0.7854f) * 1.4f, 2, OURO);
			} else {
				soltar_gema(x[i], z[i], papel[i] > 0 ? 6 : 1);
				if (papel[i] > 0) {
					quedas_especiais.push_back(x[i]);
					quedas_especiais.push_back(z[i]);
					quedas_especiais.push_back(papel[i]);
					for (int k = 0; k < 5; k++)
						soltar_gema(x[i] + std::cos(k * 1.2566f), z[i] + std::sin(k * 1.2566f), 1, OURO);
				}
				if (sortear() < CHANCE_OURO)
					soltar_gema(x[i] + 0.35f, z[i] + 0.2f, 1, OURO);
			}
			remover(i);
			total_abates++;
		}
	}
	avancar_gemas(dt, jogador_x, jogador_z);
	return contatos;
}

void HordaNucleo::tombar(int i) {
	if (tombados.size() >= MAX_TOMBADOS)
		return;
	// Sem empurrão (morreu queimado), cai para longe do jogador.
	const bool empurrado = std::hypot(recuo_x[i], recuo_z[i]) > 1;
	const float vx = empurrado ? recuo_x[i] : -dir_x[i] * 3, vz = empurrado ? recuo_z[i] : -dir_z[i] * 3;
	tombados.push_back({ x[i], z[i], dir_x[i], dir_z[i], vx, vz, porte_de(i), fase[i], tipo[i] });
}

void HordaNucleo::avancar_tombados(float dt) {
	for (int k = caindo() - 1; k >= 0; k--) {
		Tombado &t = tombados[k];
		t.x += t.vel_x * dt;
		t.z += t.vel_z * dt;
		t.idade += dt / (t.porte >= PORTE_CHEFE ? DURACAO_TOMBO_CHEFE : DURACAO_TOMBO);
		if (t.idade >= 1) {
			t = tombados.back();
			tombados.pop_back();
		}
	}
}

void HordaNucleo::atirar(float px, float pz, float dx, float dz, float rapidez, float dano, float duracao, int tipo_tiro, int fura) {
	const float d = std::sqrt(dx * dx + dz * dz);
	if (d < 1e-5f || tiros() >= MAX_TIROS)
		return;
	projeteis.push_back({ px, pz, dx / d, dz / d, rapidez, dano, duracao, tipo_tiro, fura });
}

void HordaNucleo::avancar_tiros(float dt) {
	constexpr float toque = RAIO_INIMIGO * PORTE_ESPECIAL + RAIO_TIRO;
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
					if (vida[i] <= 0 || numero[i] == p.ignora)
						continue;
					const float limite = (papel[i] > 0 ? RAIO_INIMIGO * PORTE_ESPECIAL : RAIO_INIMIGO) + RAIO_TIRO;
					const float rx = ordenado_x[o] - p.x, rz = ordenado_z[o] - p.z;
					const float t = std::clamp(rx * p.dx + rz * p.dz, 0.0f, passo);
					const float ex = rx - p.dx * t, ez = rz - p.dz * t;
					if (ex * ex + ez * ez <= limite * limite && t < menor) {
						menor = t;
						alvo_atingido = i;
					}
				}
			}
		}
		// O chefe é maior que as células olhadas acima.
		if (indice_chefe >= 0 && vida[indice_chefe] > 0 && numero[indice_chefe] != p.ignora) {
			const float rx = x[indice_chefe] - p.x, rz = z[indice_chefe] - p.z;
			const float t = std::clamp(rx * p.dx + rz * p.dz, 0.0f, passo);
			if (std::hypot(rx - p.dx * t, rz - p.dz * t) <= raio_de(indice_chefe) + RAIO_TIRO && t < menor) {
				menor = t;
				alvo_atingido = indice_chefe;
			}
		}
		p.x = fx;
		p.z = fz;
		p.resta -= dt;
		p.idade += dt;
		if (alvo_atingido >= 0) {
			ferir(alvo_atingido, p.dano, p.tipo == FOGO);
			if (p.tipo == FOGO)
				fogo[alvo_atingido] = DURACAO_FOGO;
			recuar(alvo_atingido, p.dx * RECUO_TIRO, p.dz * RECUO_TIRO);
			if (p.fura > 0 && p.resta > 0) {
				// Continua de onde acertou, para não pular quem está logo atrás.
				p.fura--;
				p.ignora = numero[alvo_atingido];
				p.dano *= DANO_DEPOIS_DE_FURAR;
				p.x += p.dx * (menor - passo);
				p.z += p.dz * (menor - passo);
				continue;
			}
		}
		if (alvo_atingido >= 0 || p.resta <= 0 || std::fabs(fx) > meia_arena || std::fabs(fz) > meia_arena) {
			p = projeteis.back();
			projeteis.pop_back();
		}
	}
}

// Quem morrer aqui só sai da lista no próximo avancar().
int HordaNucleo::explodir(float px, float pz, float raio, float dano, bool com_fogo) {
	int atingidos = 0;
	for (int i = 0; i < total(); i++) {
		const float limite = raio + raio_de(i);
		const float dx = x[i] - px, dz = z[i] - pz;
		const float d2 = dx * dx + dz * dz;
		if (d2 > limite * limite || vida[i] <= 0)
			continue;
		const float d = std::sqrt(d2) + 1e-4f;
		ferir(i, dano, com_fogo);
		recuar(i, dx / d * 8.0f, dz / d * 8.0f);
		if (com_fogo)
			fogo[i] = DURACAO_FOGO;
		atingidos++;
	}
	return atingidos;
}

int HordaNucleo::enfumacar(float px, float pz, float raio, float dano, float segundos) {
	int atingidos = 0;
	for (int i = 0; i < total(); i++) {
		const float limite = raio + raio_de(i);
		const float dx = x[i] - px, dz = z[i] - pz;
		if (dx * dx + dz * dz > limite * limite || vida[i] <= 0)
			continue;
		ferir(i, dano, false);
		lento[i] = std::max(lento[i], segundos);
		atingidos++;
	}
	return atingidos;
}

int HordaNucleo::atrasar(float px, float pz, float raio, float segundos) {
	int atingidos = 0;
	for (int i = 0; i < total(); i++) {
		const float limite = raio + raio_de(i);
		const float dx = x[i] - px, dz = z[i] - pz;
		if (dx * dx + dz * dz > limite * limite || vida[i] <= 0)
			continue;
		lento[i] = std::max(lento[i], segundos);
		atingidos++;
	}
	return atingidos;
}

int HordaNucleo::enredar(float px, float pz, float raio, float dano, float segundos) {
	int atingidos = 0;
	for (int i = 0; i < total(); i++) {
		const float limite = raio + raio_de(i);
		const float dx = x[i] - px, dz = z[i] - pz;
		if (dx * dx + dz * dz > limite * limite || vida[i] <= 0)
			continue;
		ferir(i, dano, false);
		preso[i] = std::max(preso[i], segundos);
		atingidos++;
	}
	return atingidos;
}

int HordaNucleo::entontecer(float px, float pz, float raio, float dano, float segundos) {
	int atingidos = 0;
	for (int i = 0; i < total(); i++) {
		const float limite = raio + raio_de(i);
		const float dx = x[i] - px, dz = z[i] - pz;
		if (dx * dx + dz * dz > limite * limite || vida[i] <= 0)
			continue;
		ferir(i, dano, false);
		// O chefe só perde o passo: rodando, deixaria de ser ameaça.
		std::vector<float> &efeito = i == indice_chefe ? lento : tonto;
		efeito[i] = std::max(efeito[i], segundos);
		atingidos++;
	}
	return atingidos;
}

int HordaNucleo::tontos() const {
	return (int)std::count_if(tonto.begin(), tonto.end(), [](float s) { return s > 0; });
}

int HordaNucleo::presos() const {
	return (int)std::count_if(preso.begin(), preso.end(), [](float s) { return s > 0; });
}

int HordaNucleo::lentos() const {
	return (int)std::count_if(lento.begin(), lento.end(), [](float s) { return s > 0; });
}

int HordaNucleo::golpear_cone(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float dano, bool com_fogo, float recuo) {
	int atingidos = 0;
	for (int i = 0; i < total(); i++) {
		const float rx = x[i] - px, rz = z[i] - pz;
		const float raio = raio_de(i);
		const float d = std::sqrt(rx * rx + rz * rz) + 1e-4f;
		if (d > alcance + raio || vida[i] <= 0)
			continue;
		const float angulo = std::acos(std::clamp((rx * dx + rz * dz) / d, -1.0f, 1.0f));
		if (angulo > meia_abertura + std::asin(std::min(1.0f, raio / d)))
			continue;
		ferir(i, dano, com_fogo);
		if (com_fogo)
			fogo[i] = DURACAO_FOGO;
		recuar(i, rx / d * recuo, rz / d * recuo);
		atingidos++;
	}
	return atingidos;
}

std::vector<float> HordaNucleo::podar(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float parte) {
	std::vector<float> caidos;
	const float pouca = vida_inicial * parte;
	for (int i = 0; i < total(); i++) {
		const float rx = x[i] - px, rz = z[i] - pz;
		const float raio = raio_de(i);
		const float d = std::sqrt(rx * rx + rz * rz) + 1e-4f;
		if (d > alcance + raio || i == indice_chefe)
			continue;
		const float angulo = std::acos(std::clamp((rx * dx + rz * dz) / d, -1.0f, 1.0f));
		if (angulo > meia_abertura + std::asin(std::min(1.0f, raio / d)))
			continue;
		if (vida[i] > 0) {
			if (vida[i] > pouca || escudo[i] > 0)
				continue;
			vida[i] = 0;
			brilho[i] = 1;
		}
		caidos.push_back(x[i]);
		caidos.push_back(z[i]);
	}
	return caidos;
}

// Acende o vizinho apagado mais próximo, um por vez.
void HordaNucleo::contagiar(int i) {
	int melhor = -1;
	float menor = ALCANCE_CONTAGIO * ALCANCE_CONTAGIO;
	for (int j = 0; j < total(); j++) {
		const float dx = x[j] - x[i], dz = z[j] - z[i];
		const float d2 = dx * dx + dz * dz;
		if (j != i && fogo[j] <= 0 && vida[j] > 0 && d2 < menor) {
			menor = d2;
			melhor = j;
		}
	}
	if (melhor < 0)
		return;
	fogo[melhor] = fogo[i] * FOGO_QUE_PASSA;
	brasa[melhor] = 0;
}

int HordaNucleo::molhar(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float dano, float recuo) {
	int atingidos = 0;
	for (int i = 0; i < total(); i++) {
		const float rx = x[i] - px, rz = z[i] - pz;
		const float raio_i = raio_de(i);
		const float d = std::sqrt(rx * rx + rz * rz) + 1e-4f;
		if (d > alcance + raio_i || vida[i] <= 0)
			continue;
		const float angulo = std::acos(std::clamp((rx * dx + rz * dz) / d, -1.0f, 1.0f));
		if (angulo > meia_abertura + std::asin(std::min(1.0f, raio_i / d)))
			continue;
		ferir(i, dano, false);
		fogo[i] = 0;
		molhado[i] = DURACAO_MOLHADO;
		recuar(i, rx / d * recuo, rz / d * recuo);
		atingidos++;
	}
	return atingidos;
}

int HordaNucleo::molhados() const {
	return (int)std::count_if(molhado.begin(), molhado.end(), [](float s) { return s > 0; });
}

std::vector<float> HordaNucleo::raio(float px, float pz, float alcance, int saltos, float dano) {
	std::vector<float> caminho;
	std::vector<int> atingidos;
	float limite = alcance;
	for (int k = 0; k < saltos; k++) {
		int melhor = -1;
		float menor = limite;
		for (int i = 0; i < total(); i++) {
			const float d = std::hypot(x[i] - px, z[i] - pz);
			if (d < menor && vida[i] > 0 && std::find(atingidos.begin(), atingidos.end(), i) == atingidos.end()) {
				menor = d;
				melhor = i;
			}
		}
		if (melhor < 0)
			break;
		ferir(melhor, dano * (chuva || molhado[melhor] > 0 ? 2.0f : 1.0f), false);
		atingidos.push_back(melhor);
		px = x[melhor];
		pz = z[melhor];
		caminho.push_back(px);
		caminho.push_back(pz);
		limite = SALTO_RAIO;
	}
	return caminho;
}

void HordaNucleo::empurrar(float px, float pz, float dx, float dz, float alcance, float meia_abertura, float forca) {
	const float minimo = std::cos(std::min(meia_abertura, 3.14159265f));
	for (int i = 0; i < total(); i++) {
		const float rx = x[i] - px, rz = z[i] - pz;
		const float d = std::sqrt(rx * rx + rz * rz) + 1e-4f;
		if (d > alcance || (rx * dx + rz * dz) / d < minimo)
			continue;
		const float f = forca * (1.0f - 0.5f * d / alcance);
		recuar(i, rx / d * f, rz / d * f);
	}
}

bool HordaNucleo::apagar_fogo_em(float px, float pz, float raio) {
	for (Projetil &p : projeteis) {
		const float dx = p.x - px, dz = p.z - pz;
		if (p.tipo == FOGO && dx * dx + dz * dz < raio * raio) {
			p = projeteis.back();
			projeteis.pop_back();
			return true;
		}
	}
	return false;
}

void HordaNucleo::soltar_gema(float px, float pz, int valor, int tipo_gema) {
	afastar(px, pz, RAIO_GEMA);
	if (gemas() < MAX_GEMAS) {
		chao.push_back({ px, pz, 0, valor, tipo_gema });
		return;
	}
	// Chão cheio: o valor se junta a uma peça do mesmo tipo em vez de sumir.
	for (size_t k = 0; k < chao.size(); k++) {
		Gema &g = chao[((size_t)total_abates + k) % chao.size()];
		if (g.tipo == tipo_gema) {
			g.valor += valor;
			return;
		}
	}
	(tipo_gema == OURO ? total_ouro : total_experiencia) += valor;
}

void HordaNucleo::atrair_gemas() {
	for (Gema &g : chao)
		g.rapidez = std::max(g.rapidez, 6.0f);
}

void HordaNucleo::avancar_gemas(float dt, float jogador_x, float jogador_z) {
	for (int k = gemas() - 1; k >= 0; k--) {
		Gema &g = chao[k];
		const float dx = jogador_x - g.x, dz = jogador_z - g.z;
		const float d = std::sqrt(dx * dx + dz * dz);
		if (g.rapidez <= 0 && d < RAIO_ATRACAO * (g.tipo == OURO ? ima : 1.0f))
			g.rapidez = 6;
		if (g.rapidez > 0)
			g.rapidez += 26 * dt;
		const float passo = g.rapidez * dt;
		if (d <= RAIO_COLETA + passo) {
			(g.tipo == OURO ? total_ouro : total_experiencia) += g.valor;
			g = chao.back();
			chao.pop_back();
			continue;
		}
		if (passo > 0) {
			g.x += dx / d * passo;
			g.z += dz / d * passo;
		}
	}
}

int HordaNucleo::escrever_gemas(int tipo_gema, float *b) const {
	int escritos = 0;
	for (const Gema &g : chao) {
		if (g.tipo != tipo_gema)
			continue;
		escritos++;
		const float tamanho = g.valor > 1 ? 1.5f : 1.0f;
		const float instancia[FLOATS_POR_INSTANCIA] = {
			tamanho, 0, 0, g.x,
			0, tamanho, 0, 0.3f,
			0, 0, tamanho, g.z,
			1, 1, 1, 1,
			0, 0, 0, 0
		};
		std::copy(instancia, instancia + FLOATS_POR_INSTANCIA, b);
		b += FLOATS_POR_INSTANCIA;
	}
	return escritos;
}

int HordaNucleo::queimando() const {
	return (int)std::count_if(fogo.begin(), fogo.end(), [](float f) { return f > 0; });
}

int HordaNucleo::mais_proximo(float px, float pz, float raio) const {
	int melhor = -1;
	float menor = raio;
	for (int i = 0; i < total(); i++) {
		const float dx = x[i] - px, dz = z[i] - pz;
		const float d = std::sqrt(dx * dx + dz * dz) - (raio_de(i) - RAIO_INIMIGO);
		if (d < menor) {
			menor = d;
			melhor = i;
		}
	}
	return melhor;
}

int HordaNucleo::escrever_tiros(int tipo_tiro, float *b) const {
	int escritos = 0;
	for (const Projetil &p : projeteis) {
		if (p.tipo != tipo_tiro)
			continue;
		escritos++;
		// A semente sai da altura do estilingue, desce em arco e vai cambalhotando.
		const bool gira = tipo_tiro == SEMENTE;
		const float queda = std::min(1.0f, p.idade / 0.4f);
		const float altura = gira ? 0.45f + 0.8f * (1 - queda * queda) : 0.6f;
		const float s = gira ? std::sin(p.idade * 20) : 0.0f, c = gira ? std::cos(p.idade * 20) : 1.0f;
		const float instancia[FLOATS_POR_INSTANCIA] = {
			p.dz, s * p.dx, c * p.dx, p.x,
			0, c, -s, altura,
			-p.dx, s * p.dz, c * p.dz, p.z,
			1, 1, 1, 1,
			0, 0, 0, 0
		};
		std::copy(instancia, instancia + FLOATS_POR_INSTANCIA, b);
		b += FLOATS_POR_INSTANCIA;
	}
	return escritos;
}

int HordaNucleo::escrever(int t, float *b) const {
	int escritos = 0;
	const int n = total();
	for (int i = 0; i < n; i++) {
		if (tipo[i] != t)
			continue;
		const float porte = porte_de(i);
		const bool coberto = escudo[i] > 0, fumaca = lento[i] > 0, agua = molhado[i] > 0, zonzo = tonto[i] > 0;
		const float vermelho = coberto ? 0.55f : zonzo ? 1.2f : fumaca ? 0.68f : agua ? 0.6f : 1.0f;
		const float verde = coberto || !agua || fumaca ? 1.0f : 0.8f;
		const float azul = coberto ? 1.5f : zonzo ? 0.45f : fumaca ? 0.72f : agua ? 1.25f : 1.0f;
		const float sn = dir_x[i] * porte, cs = dir_z[i] * porte;
		const float instancia[FLOATS_POR_INSTANCIA] = {
			cs, 0, sn, x[i],
			0, porte, 0, 0,
			-sn, 0, cs, z[i],
			vermelho, verde, azul, 1,
			brilho[i], fase[i], fogo[i] > 0 ? 1.0f : 0.0f, -nascendo[i]
		};
		std::copy(instancia, instancia + FLOATS_POR_INSTANCIA, b);
		b += FLOATS_POR_INSTANCIA;
		escritos++;
	}
	for (const Tombado &q : tombados) {
		if (q.tipo != t || escritos >= capacidade_por_tipo(t))
			continue;
		const float sn = q.dir_x * q.porte, cs = q.dir_z * q.porte;
		const float instancia[FLOATS_POR_INSTANCIA] = {
			cs, 0, sn, q.x,
			0, q.porte, 0, 0,
			-sn, 0, cs, q.z,
			1, 1, 1, 1,
			std::max(0.0f, 1 - q.idade * 3), q.fase, 0, std::max(q.idade, 0.001f)
		};
		std::copy(instancia, instancia + FLOATS_POR_INSTANCIA, b);
		b += FLOATS_POR_INSTANCIA;
		escritos++;
	}
	return escritos;
}

} // namespace bud
