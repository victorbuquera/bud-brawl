#include "../src/horda_nucleo.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <vector>

static int falhas = 0;
#define VERIFICAR(cond) \
	do { \
		const bool ok = (cond); \
		std::printf("%s %s\n", ok ? "ok   " : "FALHA", #cond); \
		falhas += !ok; \
	} while (0)

static void folha_reta(bud::HordaNucleo &h, float x, float z, float angulo) {
	h.folha.x = x;
	h.folha.z = z;
	h.folha.angulo = angulo;
	h.folha.pontas = 1;
	h.folha.ponta_x[0] = 0;
	h.folha.ponta_z[0] = 2;
	h.folha.meia_largura = 0.1f;
	h.folha.alcance = 2.1f;
	h.folha.dano = 1;
}

int main() {
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(10, 0);
		h.definir_alvo(1);
		for (int i = 0; i < 60; i++)
			h.avancar(1 / 60.f, 0, 0);
		const float persegue = h.pos_x(0);
		VERIFICAR(persegue < 8.5f && persegue > 7.0f);
		int contatos = 0;
		for (int i = 0; i < 600; i++)
			contatos = h.avancar(1 / 60.f, 0, 0);
		const float distancia = std::hypot(h.pos_x(0), h.pos_z(0));
		VERIFICAR(contatos == 1);
		VERIFICAR(distancia > 0.7f && distancia < 0.8f);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 1.5f);
		h.definir_alvo(1);
		folha_reta(h, 5, 0, 3.14159265f);
		h.avancar(0.001f, 20, 0);
		for (int i = 0; i < 400; i++)
			h.avancar(0.001f, 20, 0);
		VERIFICAR(h.abates() == 0);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 1.5f);
		folha_reta(h, 5, 0, 0);
		h.avancar(0.001f, 20, 0);
		VERIFICAR(h.abates() == 0);
		for (int i = 0; i < 200; i++)
			h.avancar(0.001f, 20, 0);
		const int durante_intervalo = h.abates();
		VERIFICAR(durante_intervalo == 0);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 1.5f);
		folha_reta(h, 5, 0, 0);
		h.folha.dano = 2;
		h.avancar(0.001f, 20, 0);
		VERIFICAR(h.abates() == 1);
		VERIFICAR(h.total() == 0);
	}
	{
		bud::HordaNucleo h;
		h.configurar(300, 35);
		for (int i = 0; i < 300; i++)
			h.adicionar(3, 3);
		h.definir_alvo(300);
		for (int i = 0; i < 900; i++)
			h.avancar(1 / 60.f, 0, 0);
		float menor = 1e9f;
		bool finito = true;
		for (int i = 0; i < h.total(); i++) {
			finito = finito && std::isfinite(h.pos_x(i)) && std::isfinite(h.pos_z(i));
			for (int j = 0; j < i; j++)
				menor = std::fmin(menor, std::hypot(h.pos_x(i) - h.pos_x(j), h.pos_z(i) - h.pos_z(j)));
		}
		std::printf("      menor distancia entre inimigos: %.3f\n", menor);
		VERIFICAR(finito);
		VERIFICAR(menor > 0.15f);
	}
	{
		bud::HordaNucleo h;
		h.configurar(1000, 35);
		h.definir_anel(14, 18);
		h.definir_alvo(1000);
		h.avancar(0, 34, 34);
		bool dentro = true;
		for (int i = 0; i < h.total(); i++)
			dentro = dentro && std::fabs(h.pos_x(i)) <= 35 && std::fabs(h.pos_z(i)) <= 35;
		VERIFICAR(h.total() == 1000);
		VERIFICAR(dentro);
		std::vector<float> b(h.capacidade_por_tipo() * bud::FLOATS_POR_INSTANCIA);
		const int soma = h.escrever(0, b.data()) + h.escrever(1, b.data()) + h.escrever(2, b.data());
		VERIFICAR(soma == 1000);
		h.definir_alvo(100);
		VERIFICAR(h.total() == 100);
	}
	for (float dt : { 1 / 120.f, 1 / 20.f }) {
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 0);
		h.adicionar(7, 0);
		h.atirar(0, 0, 3, 0, 18, 2);
		for (float t = 0; t < 1; t += dt)
			h.avancar(dt, 0, 0);
		VERIFICAR(h.abates() == 1);
		VERIFICAR(h.total() == 1);
		VERIFICAR(h.pos_x(0) > 4);
		VERIFICAR(h.tiros() == 0);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 3);
		h.atirar(0, 0, 1, 0, 18, 2);
		h.avancar(0.1f, 0, 0);
		VERIFICAR(h.tiros() == 1);
		for (int i = 0; i < 80; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.abates() == 0);
		VERIFICAR(h.tiros() == 0);
		VERIFICAR(h.mais_proximo(0, 0, 0.1f) == -1);
		h.adicionar(20, 0);
		VERIFICAR(h.mais_proximo(19, 0, 5) == 1);
		for (int i = 0; i < 400; i++)
			h.atirar(0, 0, 1, 0, 18, 1);
		VERIFICAR(h.tiros() == bud::MAX_TIROS);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 0);
		h.adicionar(8, 0);
		VERIFICAR(h.explodir(5, 0.5f, 1, 2, false) == 1);
		h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.abates() == 1);
		VERIFICAR(h.total() == 1);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(2, 0);
		h.adicionar(-2, 0);
		h.empurrar(0, 0, 1, 0, 4, 0.6f, 24);
		for (int i = 0; i < 15; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.pos_x(0) > 3);
		VERIFICAR(h.pos_x(1) > -2);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 0);
		h.atirar(0, 0, 1, 0, 11, 1, 0.55f, bud::FOGO);
		VERIFICAR(!h.apagar_fogo_em(3, 0, 0.5f));
		for (int i = 0; i < 40; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.queimando() == 1);
		VERIFICAR(h.abates() == 0);
		for (int i = 0; i < 150; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.abates() == 1);
		h.atirar(0, 0, 1, 0, 11, 1, 0.55f, bud::SEMENTE);
		VERIFICAR(!h.apagar_fogo_em(0, 0, 0.5f));
		h.atirar(0, 0, 1, 0, 11, 1, 0.55f, bud::FOGO);
		VERIFICAR(h.apagar_fogo_em(0, 0, 0.5f));
		VERIFICAR(h.tiros() == 1);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(8, 0);
		h.explodir(8, 0, 1, 5, false);
		h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.gemas() == 1);
		VERIFICAR(h.mortes.size() == 2);
		for (int i = 0; i < 60; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.experiencia() == 0);
		h.atrair_gemas();
		for (int i = 0; i < 120; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.experiencia() == 1 && h.gemas() == 0);
		for (int i = 0; i < 700; i++)
			h.soltar_gema(20, 20, 1);
		VERIFICAR(h.gemas() == bud::MAX_GEMAS);
		h.atrair_gemas();
		for (int i = 0; i < 300; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.experiencia() == 701);
	}
	{
		// O ímã puxa o ouro de mais longe, e só o ouro.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.soltar_gema(2.8f, 0, 1, bud::OURO);
		h.soltar_gema(-2.8f, 0, 1);
		for (int i = 0; i < 90; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.ouro() == 0 && h.gemas() == 2);
		h.definir_ima(1.3f);
		for (int i = 0; i < 90; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.ouro() == 1 && h.experiencia() == 0 && h.gemas() == 1);
	}
	for (float angulo : { 0.0f, 3.14159265f }) {
		// Folha com a base deslocada: só acerta do lado para onde a ponta aponta.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 1.9f);
		folha_reta(h, 5, 0, angulo);
		h.folha.base_z = -0.5f;
		h.folha.ponta_z[0] = 1.5f;
		h.folha.dano = 5;
		h.avancar(0.001f, 20, 0);
		VERIFICAR(h.abates() == (angulo == 0 ? 1 : 0));
	}
	{
		bud::HordaNucleo h;
		h.configurar(4000, 35);
		h.definir_anel(14, 18);
		h.definir_alvo(4000);
		h.avancar(0.0001f, 35, 35);
		float menor_no_canto = 1e9f;
		for (int i = 0; i < h.total(); i++)
			menor_no_canto = std::fmin(menor_no_canto, std::hypot(h.pos_x(i) - 35, h.pos_z(i) - 35));
		VERIFICAR(menor_no_canto > 13.5f);
	}
	{
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.definir_vida(100);
		h.adicionar(3, 0);
		h.empurrar(0, 0, 1, 0, 7, 3.2f, 34);
		h.explodir(3, 0.1f, 1, 1, false);
		for (int i = 0; i < 24; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.pos_x(0) > 4.5f);
	}
	{
		// Um muro entre a horda e o jogador: ninguém entra nele e todos dão a volta.
		bud::HordaNucleo h;
		h.configurar(200, 35);
		h.definir_obstaculos({ { 0, 5, 2.4f, 1.0f } });
		for (int i = 0; i < 40; i++)
			h.adicionar(-2.0f + 0.1f * i, 9 + 0.7f * (i % 4));
		h.definir_alvo(40);
		bool entrou = false;
		for (int q = 0; q < 900; q++) {
			h.avancar(1 / 60.f, 0, 0);
			for (int i = 0; i < h.total(); i++)
				entrou = entrou || (std::fabs(h.pos_x(i)) < 2.4f && std::fabs(h.pos_z(i) - 5) < 1.0f);
		}
		int atras = 0;
		for (int i = 0; i < h.total(); i++)
			atras += h.pos_z(i) > 5;
		VERIFICAR(!entrou);
		VERIFICAR(atras == 0);
	}
	{
		// De qualquer lado do obstáculo, ninguém fica preso numa quina.
		int presos = 0;
		for (const bud::Obstaculo &o : { bud::Obstaculo{ -28.96f, 2, 2.3f, 1.05f }, { 4, 3, 1.05f, 2.3f }, { 0, 0, 1.4f, 0.9f }, { 0, 0, 0.45f, 0.45f } })
			for (int a = 0; a < 16; a++)
				for (int b = 0; b < 16; b++) {
					const float ta = a * 0.3927f, tb = b * 0.3927f + 0.05f;
					const auto borda = [](float t, float meio, float folga) { return std::clamp(1.5f * t, -1.0f, 1.0f) * (meio + folga); };
					const float jx = o.x + borda(std::cos(ta), o.meio_x, 0.43f), jz = o.z + borda(std::sin(ta), o.meio_z, 0.43f);
					bud::HordaNucleo h;
					h.configurar(1, 35);
					h.definir_obstaculos({ o });
					h.adicionar(o.x + borda(std::cos(tb), o.meio_x, 1.5f), o.z + borda(std::sin(tb), o.meio_z, 1.5f));
					h.definir_alvo(1);
					bool chegou = false;
					for (int q = 0; q < 900 && !chegou; q++) {
						h.avancar(1 / 60.f, jx, jz);
						chegou = std::hypot(h.pos_x(0) - jx, h.pos_z(0) - jz) < 1.2f;
					}
					presos += !chegou;
				}
		printf("presos em quinas: %d de 1024\n", presos);
		VERIFICAR(presos == 0);
	}
	{
		// O cone acerta só o que está na frente e dentro do alcance, e cada golpe vira um número.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.definir_vida(10);
		h.adicionar(2, 0);
		h.adicionar(-2, 0);
		h.adicionar(0, 2);
		h.adicionar(4, 0);
		VERIFICAR(h.golpear_cone(0, 0, 1, 0, 2.4f, 0.45f, 1.5f) == 1);
		VERIFICAR(h.golpes.size() == bud::FLOATS_POR_GOLPE && h.golpes[0] == 2 && h.golpes[2] == 1.5f && h.golpes[3] == 1);
		VERIFICAR(h.queimando() == 1);
		VERIFICAR(h.golpear_cone(0, 0, 1, 0, 4.8f, 0.45f, 1) == 2);
		for (int i = 0; i < 100; i++)
			h.explodir(0, 0, 9, 0.01f, false);
		VERIFICAR(h.golpes.size() == (size_t)bud::MAX_GOLPES * bud::FLOATS_POR_GOLPE);
	}
	{
		// O Escudeiro cobre os vizinhos, não a si mesmo; caído ele, a proteção acaba.
		bud::HordaNucleo h;
		h.configurar(100, 35);
		h.definir_vida(10);
		h.soltar_especial(10, 0, bud::ESCUDEIRO, 20);
		h.adicionar(11.5f, 0, 0);
		h.adicionar(-15, 0, 0);
		h.avancar(0.016f, 0, 0);
		VERIFICAR(h.protegidos() == 1);
		h.explodir(10, 0, 3, 5, false);
		VERIFICAR(h.vida_de(0) == 15 && h.vida_de(1) == 9 && h.vida_de(2) == 10);
		h.explodir(10, 0, 0.1f, 50, false);
		for (int i = 0; i < 40; i++)
			h.avancar(0.016f, 0, 0);
		VERIFICAR(h.protegidos() == 0 && h.quedas_especiais.size() == 3 && h.quedas_especiais[2] == bud::ESCUDEIRO);
	}
	{
		// O Boleto vence uma vez, depois cobra juros, e só ele usa o desenho dele.
		bud::HordaNucleo h;
		h.configurar(100, 35);
		h.soltar_especial(30, 30, bud::BOLETO, 20);
		for (int i = 0; i < 40; i++)
			h.adicionar(-20, -20 + i * 0.5f);
		std::vector<float> b(h.capacidade_por_tipo(0) * bud::FLOATS_POR_INSTANCIA);
		VERIFICAR(h.escrever(bud::BOLETO, b.data()) == 1 && h.escrever(bud::BOCA_SECA, b.data()) == 0);
		for (int i = 0; i < 60 * 13; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.vencidos.empty() && h.relogio_de(0) > 0);
		for (int i = 0; i < 60 * 2; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.vencidos.size() == 2 && h.relogio_de(0) < 0);
		for (int i = 0; i < 60 * 8; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.vencidos.size() == 4);
	}
	{
		// A Paranoia para longe, dispara de tempos em tempos e foge de quem chega perto.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.soltar_especial(14, 0, bud::PARANOIA, 20);
		h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.olhares.empty());
		for (int i = 0; i < 60 * 9; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.pos_x(0) > 6.5f && h.pos_x(0) < 7.1f && h.olhares.size() >= 4);
		const float antes = h.pos_x(0);
		for (int i = 0; i < 60; i++)
			h.avancar(1.0f / 60, antes - 3, 0);
		VERIFICAR(h.pos_x(0) > antes + 1);
		// Em tela estreita ela chega mais perto pelos lados.
		h.definir_vista(4);
		for (int i = 0; i < 60 * 6; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.pos_x(0) > 2.8f && h.pos_x(0) < 4.1f);
	}
	{
		// A Preguiça chega bem depois de um especial comum e quase não recua.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.soltar_especial(10, 0, bud::PREGUICA, 20);
		h.soltar_especial(-10, 0, bud::BOCA_SECA, 20);
		for (int i = 0; i < 120; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.pos_x(0) > -h.pos_x(1) + 1);
		const float antes = h.pos_x(0);
		h.empurrar(0, 0, 1, 0, 12, 1, 26);
		h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.pos_x(0) < antes + 0.05f);
	}
	{
		// A pressa vale para quem nasce depois dela.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.definir_pressa(3);
		h.adicionar(20, 0);
		for (int i = 0; i < 60; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.pos_x(0) < 15.0f);
	}
	{
		// Molhada, a Boca Seca leva o dobro; tonto não morde e a tontura passa.
		bud::HordaNucleo h;
		h.configurar(100, 35);
		h.soltar_especial(5, 0, bud::BOCA_SECA, 20);
		h.explodir(5, 0, 1, 2, false);
		VERIFICAR(h.vida_de(0) == 18);
		h.molhar(0, 0, 1, 0, 8, 1, 0, 0);
		h.explodir(5, 0, 1, 2, false);
		VERIFICAR(h.vida_de(0) == 14);
		h.limpar();
		h.definir_vida(10);
		h.adicionar(0.7f, 0);
		VERIFICAR(h.avancar(1.0f / 60, 0, 0) == 1);
		h.entontecer(0, 0, 2, 0.1f, 1);
		VERIFICAR(h.tontos() == 1 && h.avancar(1.0f / 60, 0, 0) == 0);
		for (int i = 0; i < 90; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.tontos() == 0);
		h.soltar_gema(0, 0, 10, bud::OURO);
		h.avancar(1.0f / 60, 0, 0);
		h.gastar_ouro(4);
		VERIFICAR(h.ouro() == 6);
		h.gastar_ouro(50);
		VERIFICAR(h.ouro() == 0);
	}
	{
		// O Cozinheiro para longe do jogador e põe mais gente em campo.
		bud::HordaNucleo h;
		h.configurar(100, 35);
		h.soltar_especial(9, 0, bud::COZINHEIRO, 20);
		for (int i = 0; i < 60 * 6; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.total() >= 6 && !h.frituras.empty());
		VERIFICAR(h.papel_de(0) == bud::COZINHEIRO && std::hypot(h.pos_x(0), h.pos_z(0)) > 4.5f);
	}
	{
		// O raio pula em cadeia sem repetir, dobra no molhado, e a água apaga o fogo.
		bud::HordaNucleo h;
		h.configurar(100, 35);
		h.definir_vida(10);
		for (int i = 0; i < 4; i++)
			h.adicionar(3.0f + 2 * i, 0, 0);
		h.adicionar(-20, 0, 0);
		h.explodir(3, 0, 0.1f, 0, true);
		VERIFICAR(h.queimando() == 1);
		VERIFICAR(h.molhar(0, 0, 1, 0, 3.2f, 0.3f, 0, 0) == 1 && h.queimando() == 0 && h.molhados() == 1);
		VERIFICAR(h.raio(0, 0, 5, 9, 1).size() == 8);
		VERIFICAR(h.vida_de(0) == 8 && h.vida_de(3) == 9 && h.vida_de(4) == 10);
		h.definir_chuva(true);
		h.explodir(9, 0, 0.1f, 0, true);
		h.avancar(0.016f, 0, 0);
		VERIFICAR(h.queimando() == 0);
	}
	{
		// Preso não anda; solto, volta a andar.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.definir_vida(10);
		h.adicionar(10, 0, 0);
		VERIFICAR(h.enredar(10, 0, 1, 1, 0.5f) == 1 && h.presos() == 1 && h.vida_de(0) == 9);
		for (int i = 0; i < 25; i++)
			h.avancar(0.016f, 0, 0);
		VERIFICAR(h.pos_x(0) == 10);
		for (int i = 0; i < 60; i++)
			h.avancar(0.016f, 0, 0);
		VERIFICAR(h.presos() == 0 && h.pos_x(0) < 9.5f);
	}
	{
		// A fumaça machuca e segura só quem está dentro dela, e o efeito passa.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.definir_vida(10);
		h.adicionar(10, 0, 0);
		h.adicionar(-10, 0, 0);
		VERIFICAR(h.enfumacar(10, 0, 1.5f, 0.5f, 1.0f) == 1);
		VERIFICAR(h.lentos() == 1 && h.vida_de(0) == 9.5f && h.vida_de(1) == 10);
		for (int i = 0; i < 48; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(10 - h.pos_x(0) < 0.7f * (10 + h.pos_x(1)));
		for (int i = 0; i < 30; i++)
			h.avancar(1.0f / 60, 0, 0);
		VERIFICAR(h.lentos() == 0);
	}
	{
		// O cerco fecha a volta toda e sobrevive ao alvo normal da horda.
		bud::HordaNucleo h;
		h.configurar(400, 35);
		VERIFICAR(h.cercar(0, 0, 8, 24) == 24);
		h.definir_alvo(5);
		h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.total() == 24);
		int quadrantes = 0;
		for (int i = 0; i < 24; i++)
			quadrantes |= 1 << ((h.pos_x(i) > 0) + 2 * (h.pos_z(i) > 0));
		VERIFICAR(quadrantes == 15);
		h.definir_alvo(0);
		VERIFICAR(h.total() == 0);
		h.cercar(35, 35, 8, 24);
		bool longe = true;
		for (int i = 0; i < h.total(); i++)
			longe = longe && std::hypot(h.pos_x(i) - 35, h.pos_z(i) - 35) > 7;
		VERIFICAR(h.total() > 0 && longe);
	}
	{
		// O chefe leva tiro pela borda, continua sendo ele quando outros somem da lista e solta ouro.
		bud::HordaNucleo h;
		h.configurar(50, 35);
		h.adicionar(20, 20);
		h.soltar_chefe(6, 0, 10);
		VERIFICAR(h.chefe() == 1);
		h.atirar(0, 0.8f, 1, 0, 18, 1);
		for (int i = 0; i < 30; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.vida_de(h.chefe()) == 9);
		h.explodir(20, 20, 3, 5, false);
		h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.total() == 1 && h.chefe() == 0 && h.vida_de(0) == 9);
		int contatos = 0;
		for (int i = 0; i < 400; i++)
			contatos = h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(contatos == 4);
		VERIFICAR(std::hypot(h.pos_x(0), h.pos_z(0)) > 1.2f);
		h.explodir(h.pos_x(0), h.pos_z(0), 1, 50, false);
		h.avancar(1 / 60.f, 30, 30);
		VERIFICAR(h.chefe() == -1 && h.chefe_caiu && h.total() == 0);
		h.atrair_gemas();
		for (int i = 0; i < 300; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.ouro() >= 16 && h.experiencia() == 9);
	}
	{
		// O chefe também não fica preso num obstáculo.
		bud::HordaNucleo h;
		h.configurar(5, 35);
		h.definir_obstaculos({ { 0, 5, 2.4f, 1.0f } });
		h.soltar_chefe(0.3f, 9, 10);
		for (int i = 0; i < 900; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(std::hypot(h.pos_x(0), h.pos_z(0)) < 1.4f);
	}
	{
		// Duas folhas: a cópia corta do outro lado do jogador, e só lá.
		for (int copias : { 1, 2 }) {
			bud::HordaNucleo h;
			h.configurar(10, 35);
			h.adicionar(-3, 3);
			folha_reta(h, 3, -2, 0);
			h.folha.copias = copias;
			h.avancar(1 / 60.f, 0, 0);
			VERIFICAR(h.golpes.size() == (copias == 2 ? 4u : 0u));
		}
	}
	{
		// Quem cai ainda é desenhado tombando, sem contar como inimigo, e depois some.
		bud::HordaNucleo h;
		h.configurar(10, 35);
		h.adicionar(5, 0);
		std::vector<float> b(h.capacidade_por_tipo() * bud::FLOATS_POR_INSTANCIA);
		h.escrever(0, b.data());
		VERIFICAR(b[19] == -1);
		h.explodir(5, 0, 1, 9, false);
		h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.total() == 0 && h.caindo() == 1);
		VERIFICAR(h.escrever(0, b.data()) == 1 && b[19] > 0);
		for (int i = 0; i < 40; i++)
			h.avancar(1 / 60.f, 0, 0);
		VERIFICAR(h.caindo() == 0 && h.escrever(0, b.data()) == 0);
	}
	for (int n : { 500, 1000, 2000, 4000 }) {
		bud::HordaNucleo h;
		h.configurar(n, 35);
		h.definir_anel(4, 24);
		h.definir_alvo(n);
		for (int i = 0; i < 600; i++)
			h.avancar(1 / 60.f, 0, 0);
		const auto antes = std::chrono::steady_clock::now();
		for (int i = 0; i < 600; i++)
			h.avancar(1 / 60.f, 0, 0);
		const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - antes).count() / 600;
		std::printf("      %d inimigos: %.3f ms por quadro\n", n, ms);
	}
	std::printf("%d falha(s)\n", falhas);
	return falhas != 0;
}
