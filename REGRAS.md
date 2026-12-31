# Regras do Bud Brawl em detalhe

Tudo aqui foi tirado do código em `4e3440e`. Se um número mudar no código, vale o código. Distâncias estão em unidades do jogo; Bud começa com 100 de vida.

## Cartas ao subir de nível

- O jogo para e mostra até 3 cartas, sorteadas com a mesma chance entre tudo o que está disponível. Experiência para subir: 6 + 5 x o nível atual.
- **Evoluir uma arma** que Bud já tem. A carta mostra os números que mudam e, na última, o bônus máximo.
- **Arma nova**, entre 14: Isqueiro, Cachimbo, Vaso, Ventilador, Bastão, Dichavador, Gambiarra, Regador, Tesoura, Vaporizador, Trepadeira, Sementes, Bandeja e Pólen. A carta avisa o combo que ela completa.
- **Clima na carta:** toda carta de arma diz, no alto à direita, em que clima ela fica mais rápida.
- **Chinelo**: +8% de velocidade ao andar.
- **Casca grossa**: +15 de vida máxima e cura tudo.
- **Café coado**: todas as armas 6% mais rápidas.
- **Adubo especial**: +8% de dano.
- **Molas no pé**: a esquiva recarrega 10% mais rápido.
- O Chinelo e cada bônus podem sair até 5 vezes.
- **Trocar as cartas:** um botão ao lado de "Subiu de nível!" (tecla R) sorteia outras três, sem repetir as que saíram enquanto houver outras. É 1 troca grátis por partida, e a Carta na manga, da loja, soma até 4. O que não se usa não passa para a partida seguinte. Sem outra carta possível, o botão não aparece.
- **Limite de armas:** Bud carrega até 6, contando a inicial, a Folha e a Quantum Board. Com 6, não saem mais cartas de arma nova e a Folha fica no chão. Uma fusão junta duas armas numa e libera um lugar. A Quantum Board comprada na loja no meio da partida entra mesmo assim.
- **O que não existe:** recusar as três cartas ou descartar uma arma.

## Loja: melhorias permanentes

Compradas com ouro no térreo do dispensário, uma vez, e valem para sempre. O preço de cada nível é o do 1º vezes o número do nível: o Café da manhã custa 60, 120, 180, 240 e 300. Comprada com a loja aberta pela pausa, já vale na mesma partida. Levar todas ao máximo custa 12.170 de ouro.

| Melhoria | Cada nível dá | Níveis | Preço do 1º | Todos os níveis | No máximo |
|---|---|---|---|---|---|
| Café da manhã | +10 de vida máxima | 5 | 60 | 900 | +50 de vida |
| Muque | +5% de dano em todas as armas | 5 | 80 | 1.200 | +25% de dano |
| Tênis novo | Anda 3% mais rápido | 5 | 60 | 900 | 15% mais rápido |
| Cadarço firme | Libera a esquiva; cada nível recarrega antes e arranca mais longe | 5 | 200 | 3.000 | Recarga de 1,8 s e arrancada inteira |
| Freguesia fiel | +15% de ouro por entrega | 5 | 80 | 1.200 | +75% de ouro |
| Mais um vaso | Mais uma planta na sala quente da estufa | 3 | 120 | 720 | De 2 para 5 vasos |
| Segunda chance | Bud levanta uma vez por partida | 1 | 500 | 500 | Uma vez por partida |
| Quantum Board | Plantas crescem 15% mais rápido | 5 | 150 | 2.250 | 75% mais rápido |
| Carta na manga | +1 troca de cartas por partida | 4 | 150 | 1.500 | 5 trocas, com a grátis |

**No último nível, cada uma ganha um efeito especial,** escrito em dourado na loja quando falta um nível. Só valem na rua, menos o do vaso.

| Melhoria | Especial do último nível |
|---|---|
| Café da manhã | Subir de nível cura 10 de vida |
| Muque | A cada 100 abates, Bud pula e bate no chão: empurra quem está a até 4,5 e tira metade da vida de um inimigo comum daquela hora, mais os bônus de dano |
| Tênis novo | Depois de 3 s andando sem parar, +10% de velocidade até parar ou levar mordida |
| Cadarço firme | Guarda duas esquivas. Elas voltam uma de cada vez, cada uma com a recarga inteira |
| Freguesia fiel | A 4ª entrega da partida, a 8ª e assim por diante pagam o dobro |
| Mais um vaso | Uma colheita em cada quatro dá 6 flores em vez de 3. A conta segue de uma partida para outra |
| Quantum Board | A arma já começa a partida no nível 2 |
| Carta na manga | Toda troca traz pelo menos uma evolução de arma, se houver alguma que não estava nas cartas trocadas |

- **Segunda chance:** ao cair, Bud volta com metade da vida, empurra a horda em volta e fica 2 s sem levar mordida.
- **Quantum Board:** o primeiro nível também põe a arma na partida; cada um dos outros quatro dá +15% de dano a ela, até +60%.
- **O que soma:** vida, dano, passo, ouro por entrega e crescimento das plantas somam com o aquário e com as melhorias do prédio. Na esquiva, os descontos se multiplicam.

## Aquário: bônus que valem na partida

Cada espécie de peixe colocada no aquário da loja vale para sempre, uma vez só. Somam com as melhorias da loja.

| Peixe | Bônus |
|---|---|
| Lambari | +2 de vida |
| Tilápia | +3% de ouro por entrega |
| Traíra | +1% de dano |
| Carpa | Estufa 2% mais rápida |
| Bagre | +3 de vida |
| Piau | +2% de ouro por entrega |
| Tucunaré | Anda 1% mais rápido |
| Dourado (raro) | +10% de ouro por entrega |
| Carpa Kush (raro) | Estufa 10% mais rápida |
| Bagre Chapado (raro) | Dash recarrega 6% antes |
| Carpa Colorida (raro) | Anda 3% mais rápido |
| Pirarucu Ancião (lendário) | +6% de dano |
| Tilápia Gigante (lendário) | +20 de vida |

## Clima: quais armas ele ajuda

O primeiro clima vem aos 50 s. Depois que um acaba, o próximo demora 35 s. Os quatro saem em ordem sorteada, sem repetir até todos terem passado. As armas em alta ficam destacadas na tela.

**O bônus acelera o relógio da arma, não aumenta o dano.** Com +40%, ela ataca mais vezes, mas o que ela põe no chão (vaso, nuvem, muda) também acaba mais cedo: o dano total sobe, a área coberta não. A sativa e o Café coado funcionam do mesmo jeito e multiplicam com o clima.

| Clima | Dura | Armas que ficam mais rápidas | O que mais acontece |
|---|---|---|---|
| Chuva | 22 s | Regador +50%, Trepadeira +40%, Sementes +30%, Vaso +30%, Gambiarra +15% | Plantas ficam regadas mesmo sem Regador. A Gambiarra dá o dobro em todos. Ninguém continua queimando. Mata a sede da Boca Seca. |
| Ventania | 14 s | Ventilador +60%, Pólen +40%, Folha +35%, Cachimbo +35%, Skate Bumerangue +35%, Fininho +35%, Tesoura +30%, Folha em chamas +25% | Uma rajada a cada 1,7 s empurra a horda inteira por perto, sempre para o mesmo lado. |
| Chuva de moedas | 10 s | Estilingue, Bastão, Dichavador, Bandeja e Globo do Bingo +40%, Trituradora +25% | Cai uma moeda perto de Bud a cada 0,3 s. |
| Solzão | 18 s | Isqueiro +50%, Vaporizador +40%, Quantum Board +40%, Folha em chamas +25% | Só a luz da tela muda. |

**O que o clima não faz:** não fere Bud, não deixa arma nenhuma mais lenta e não dá bônus às armas fora da linha dele. A única perda é o fogo na chuva: Isqueiro, Folha em chamas e combos de fogo ainda dão o golpe, mas sem a queimadura depois.

## As armas, uma por uma

São 18 em jogo: o Estilingue do Bud, o Fininho do Seda (cada pessoa começa com a sua), a Folha no chão, as 14 das cartas e a Quantum Board da loja. Todas têm 5 níveis. "Ritmo +20%" quer dizer que a espera entre os ataques ficou menor. O número antes do parêntese é o nível a que a carta leva.

**Estilingue**
- Faz: Arma inicial. Atira sozinho no inimigo mais próximo, até 11 de distância (ou na mira, com o tiro automático desligado).
- Não faz: Sem alvo ao alcance, não atira.
- Do nível 1 ao 5: dano 1 → 2; um tiro a cada 0,28 → 0,17 s.
- Cada carta: 2) Rapidez +17%; 3) Sementes 1 → 2, Rapidez +14%; 4) Dano +60%; 5) Sementes 2 → 3, Rapidez +24%, Dano +25%.
- Jeito do nível 2: a semente atravessa o primeiro e acerta quem vem atrás, com 60% do dano. Do nível 4: onde alguém cai, 20% de chance de nascer um broto (até 8, por 6 s) que espeta uma vez, com 2,5x o dano da semente.
- Bônus máximo: a cada 5 disparos, 10 sementes em roda.

**Globo do Bingo** (guardada: era da Dona Cida, que não sai mais para a rua)
- Faz: Solta bolinhas no inimigo mais próximo, até 9 de distância, que quicam de um para outro a até 4,5.
- Não faz: Não aparece nas cartas. Sem ninguém ao alcance, não solta.
- Do nível 1 ao 5: dano 1,4 → 2,9; bolinhas 1 → 3; alvos por bolinha 3 → 7; espera 0,75 → 0,45 s.
- Bônus máximo: a cada 6 rodadas, BINGO: estoura em volta.

**Skate Bumerangue** (guardada: era do Ralado, que não sai mais para a rua)
- Faz: O skate vai em linha e volta para a mão, atropelando nos dois sentidos.
- Não faz: Não aparece nas cartas. Não sai de novo antes de voltar.
- Do nível 1 ao 5: dano 1,6 → 4; alcance 5,5 → 8; largura 0,85 → 1,25; espera depois da volta 0,75 → 0,28 s.
- Bônus máximo: um segundo skate vai para trás.

**Fininho** (Seda)
- Faz: Três cortes em sequência na direção do mouse (clique segurado) ou, no celular, segurando o botão de ataque, no inimigo mais perto (sem ninguém perto, para a frente). O terceiro é largo, bate o dobro e empurra; acerta quando a espada passa pela frente (perto de 0,1 s depois de começar) e se perde se outro golpe começar antes.
- Não faz: Não aparece nas cartas. Sem alvo, não corta.
- Do nível 1 ao 5: dano 1,5 → 3,5; alcance 2,2 → 3,2; combo inteiro 0,95 → 0,6 s.
- Nível 2: Passo de Fumaça, um avanço de 4 que corta no caminho (1,6x o dano), sem levar mordida. No PC é o terceiro golpe; no celular sai num tranco do dedo, para o lado do tranco, uma vez a cada 2,5 s, e o terceiro golpe é largo e parado.
- Nível 3: botão do Redemoinho (botão direito no PC), 2,5x o dano em toda a volta, até 1,5x o alcance, 0,12 s depois do toque; recarga de 6 s.
- Nível 4: botão da Queda da Brasa (tecla E no PC), salto de até 7, 4x o dano em raio 3,2, põe fogo e deixa brasa por 1,5 s; recarga de 10 s.
- Bônus máximo: os cortes que acertam enchem uma barra (60 cortes); cheia, o botão acende e os Mil Cortes, até 6 avanços seguidos, saem no próximo toque no botão de ataque (celular) ou no próximo clique (PC).
- No corpo: a espada cresce a cada nível, até 1,5x (só o desenho; o alcance é o de cima). Parado 4 s sem atacar, ele sopra a brasa da ponta, e de novo a cada 9 s. Depois dos Mil Cortes, gira a espada e guarda nas costas, se você não continuar atacando.
- Na tela: os cortes somam num contador (aparece a partir de 3 e zera com 2 s sem acertar); o golpe largo e a Queda da Brasa, quando acertam, seguram o jogo um instante e sacodem a câmera; quem cai logo depois de um corte sai partido em dois.

**Folha**
- Faz: Fica no chão no começo da partida. Gira em volta de Bud e corta quem encosta. O mesmo inimigo só leva um corte dela a cada 0,25 s.
- Não faz: Não persegue ninguém: só corta onde passa. Não aparece nas cartas enquanto não for pega no chão.
- Do nível 1 ao 5: dano 1 → 2; distância de Bud 1,7 → 2,9.
- Cada carta: 2) Tamanho +24%, Distância +9%; 3) Folhas 1 → 2, Pontas 3 → 5, Tamanho +29%, Distância +19%; 4) Tamanho +11%, Distância +9%, Dano +60%; 5) Folhas 2 → 3, Pontas 5 → 7, Tamanho +27%, Distância +21%, Dano +25%.
- Jeito do nível 2: resina, quem é cortado fica lento por 1,3 s. Do nível 4: a roda abre e fecha, 32% para mais e para menos. As duas fusões guardam os dois jeitos.
- Bônus máximo: cada folha solta uma lâmina a cada 0,35 s.

**Isqueiro**
- Faz: Chama em cone, para onde Bud olha, por 0,55 s. Quem é atingido continua queimando por 2,5 s (0,7 de dano por segundo).
- Não faz: Não mira sozinho nem acerta atrás. Na chuva, o golpe da chama vale, mas ninguém continua queimando.
- Do nível 1 ao 5: dano por golpe 0,6 → 1,5; alcance 2,5 → 5; espera 1,5 → 1 s.
- Cada carta: 2) Alcance +12%, Largura +10%, Rapidez +7%; 3) Alcance +29%, Largura +18%, Rapidez +12%, Dano +33%; 4) Alcance +11%, Largura +10%, Rapidez +9%, Dano +25%; 5) Alcance +25%, Largura +16%, Rapidez +15%, Dano +50%.
- Jeito do nível 2: a chama deixa brasas no chão por 2,4 s, que queimam quem pisa com metade do dano a cada 0,45 s; na chuva, apagam. Do nível 4: quem queima acende o vizinho a até 1 de distância; o fogo chega 25% mais curto a cada passagem e sempre acaba. A Folha em chamas também passa o fogo.
- Bônus máximo: cada chama termina numa explosão de raio 2,2 com o dobro do dano.

**Cachimbo**
- Faz: Sopra nuvens em direção à horda. Elas ficam 3,8 s, ferem a cada 0,45 s e deixam lento quem está dentro (40% da velocidade; o chefe, 75%).
- Não faz: Não empurra e não segura ninguém parado.
- Do nível 1 ao 5: dano 0,5 → 1,6; raio 1,6 → 2,8; espera 2,8 → 2,1 s.
- Cada carta: 2) Rapidez +12%, Tamanho +25%, Dano +40%; 3) Nuvens 1 → 2, Dano +14%; 4) Rapidez +9%, Tamanho +20%, Dano +63%; 5) Nuvens 2 → 3, Rapidez +10%, Tamanho +17%, Dano +23%.
- Bônus máximo: as nuvens duram 60% mais.

**Vaso**
- Faz: Planta fixa que atira no mais próximo, até 8 de distância, por 10 s. Bud planta onde está.
- Não faz: Não anda e não bloqueia o caminho.
- Do nível 1 ao 5: dano 1 → 2; um tiro a cada 0,55 → 0,28 s.
- Cada carta: 2) Rapidez +45%; 3) Vasos 1 → 2; 4) Dano +100%; 5) Vasos 2 → 3, Rapidez +36%.
- Bônus máximo: ao murchar, 12 sementes em roda com o dobro do dano.

**Ventilador**
- Faz: Rajada que empurra a horda para longe, na direção do mais próximo, e machuca um pouco.
- Não faz: Não mata depressa: até o nível 4 o dano é pequeno. Serve para ganhar tempo e ajudar outras armas.
- Do nível 1 ao 5: dano 0,4 → 3; empurrão 18 → 34; alcance 4 → 7; espera 2,6 → 1,7 s.
- Cada carta: 2) Alcance +20%, Empurrão +22%, Dano +50%, Largura +20%; 3) Alcance +15%, Empurrão +18%, Dano +67%, Largura +33%, Rapidez +18%; 4) Alcance +13%, Empurrão +15%, Dano +60%, Largura +31%, Rapidez +16%; 5) Alcance +13%, Empurrão +13%, Dano +88%, Acerta em toda a volta, Rapidez +12%.
- Bônus máximo: vira furacão: sopra em toda a volta, com 3 de dano por rajada.

**Bastão baseado**
- Faz: Golpe corpo a corpo em arco para onde Bud olha, com empurrão.
- Não faz: Não acerta atrás antes do nível 5. Não queima sozinho: precisa do Isqueiro.
- Do nível 1 ao 5: dano 2 → 4; alcance 2,2 → 3,8; espera 1,3 → 1 s.
- Cada carta: 2) Alcance +18%, Largura +27%, Rapidez +8%, Empurrão +11%; 3) Alcance +12%, Largura +21%, Batidas 1 → 2; 4) Alcance +14%, Largura +22%, Rapidez +9%, Dano +75%, Empurrão +30%; 5) Alcance +15%, Acerta em toda a volta, Rapidez +10%, Dano +14%, Empurrão +15%.
- Bônus máximo: volta inteira, mais uma onda até 1,5x o alcance com metade do dano.

**Dichavador**
- Faz: Moedor que corre sozinho atrás dos inimigos, morde a cada 0,16 s e volta para recarregar.
- Não faz: Não se afasta mais de 7,5 de Bud. Durante a recarga não causa dano.
- Do nível 1 ao 5: dano por mordida 0,7 → 1,8; solto por 4 → 7 s; recarga 3 → 1,6 s.
- Cada carta: 2) Tamanho +13%, Velocidade +17%, Dano +14%, Duração +15%, Rapidez +11%; 3) Moedores 1 → 2, Tamanho +11%, Velocidade +7%, Duração +9%, Rapidez +4%; 4) Tamanho +15%, Velocidade +13%, Dano +63%, Duração +12%, Rapidez +13%; 5) Moedores 2 → 3, Tamanho +22%, Velocidade +12%, Dano +38%, Duração +25%, Rapidez +44%.
- Jeito do nível 2: deixa farelo no chão por 3,5 s, e quem passa fica lento. Do nível 4: a cada 20 que caem perto dele, a gaveta solta uma nuvem de pólen de raio 2,4 por 2,8 s, com o dano de uma mordida a cada 0,4 s. O metal vai ficando dourado conforme ela enche.
- Bônus máximo: ao triturar, 35% de chance de cuspir 3 lâminas.

**Gambiarra**
- Faz: Raio que começa no mais próximo e pula para outros a até 3,4 de distância. Dá o dobro em quem está molhado e em todos durante a chuva.
- Não faz: Não molha ninguém e não atinge o mesmo alvo duas vezes no mesmo raio.
- Do nível 1 ao 5: dano 1,2 → 3; alcance 5,5 → 7,5; espera 1,9 → 1,2 s.
- Cada carta: 2) Alvos 3 → 4, Rapidez +12%, Dano +25%, Alcance +9%; 3) Alvos 4 → 6, Rapidez +6%, Dano +7%, Alcance +8%; 4) Rapidez +7%, Dano +63%, Alcance +8%; 5) Alvos 6 → 9, Rapidez +25%, Dano +15%, Alcance +7%.
- Bônus máximo: o último alvo explode num raio de 2.

**Regador de adubo**
- Faz: Jato de 0,7 s na direção do mais próximo: fere, empurra, apaga o fogo e molha por 4 s. Deixa uma poça que fere por 4,5 s. Só de estar equipado, melhora as plantas (ver combos).
- Não faz: Fere pouco sozinho, e apaga o fogo das suas próprias armas.
- Do nível 1 ao 5: dano por golpe 0,4 → 1,3; alcance 3,4 → 6; espera 2,3 → 1,4 s.
- Cada carta: 2) Alcance +18%, Largura +19%, Rapidez +10%, Dano +25%; 3) Alcance +15%, Largura +24%, Rapidez +11%, Dano +40%; 4) Alcance +13%, Largura +21%, Rapidez +12%, Dano +43%; 5) Alcance +15%, Largura +27%, Rapidez +21%, Dano +30%.
- Bônus máximo: banho em toda a volta, até 75% do alcance, com o triplo do dano.

**Tesoura de poda**
- Faz: Corte forte em cone na direção do mais próximo: ela mira sozinha.
- Não faz: Não acerta em toda a volta em nenhum nível.
- Do nível 1 ao 5: dano 2,5 → 5,5; alcance 2,6 → 4,4; espera 1,2 → 0,85 s.
- Cada carta: 2) Alcance +12%, Largura +8%, Rapidez +9%, Dano +12%; 3) Alcance +14%, Largura +11%, Rapidez +5%, Dano +14%, Cortes 1 → 2; 4) Alcance +12%, Largura +8%, Rapidez +5%, Dano +25%; 5) Alcance +19%, Largura +15%, Rapidez +18%, Dano +38%, Cortes 2 → 3.
- Jeito do nível 2: derruba na hora quem ficou com até 35% da vida de um inimigo comum; não vale para chefe nem para quem está com escudo. Do nível 4: cada um que cai adianta o próximo corte em 0,12 s, até o mínimo de 0,3 s.
- Bônus máximo: cada corte lança 3 lâminas com 60% do dano.

**Vaporizador**
- Faz: Vários jatos curtos seguidos, mirando sozinho no mais próximo.
- Não faz: Não deixa lento e não queima sem o Isqueiro. O vapor some na hora, ao contrário da nuvem do Cachimbo.
- Do nível 1 ao 5: dano por jato 0,7 → 1,6; alcance 2,8 → 4,6; espera 1,7 → 1,2 s.
- Cada carta: 2) Alcance +14%, Largura +8%, Rapidez +6%, Dano +14%, Jatos 2 → 3; 3) Alcance +13%, Largura +15%, Rapidez +7%, Dano +25%; 4) Alcance +11%, Largura +13%, Rapidez +7%, Dano +30%, Jatos 3 → 4; 5) Alcance +15%, Largura +18%, Rapidez +17%, Dano +23%, Jatos 4 → 5.
- Bônus máximo: o último jato sopra em toda a volta.

**Trepadeira**
- Faz: Galhos brotam embaixo de um inimigo sorteado a até 7,5 de Bud, prendem e ferem a cada 0,4 s, por 2,8 s.
- Não faz: Não escolhe o mais próximo: o alvo é sorteado.
- Do nível 1 ao 5: dano 0,6 → 1,8; raio 1,5 → 2,4; espera 3,6 → 2,5 s.
- Cada carta: 2) Rapidez +13%, Tamanho +20%, Dano +33%; 3) Galhos 1 → 2, Dano +13%; 4) Rapidez +14%, Tamanho +17%, Dano +56%; 5) Galhos 2 → 3, Rapidez +12%, Tamanho +14%, Dano +29%.
- Bônus máximo: ao murchar, 8 espinhos em roda. Galho cortado pela Tesoura não solta os espinhos, solta as folhas do combo.

**Pacote de sementes**
- Faz: Joga sementes em volta. Cada uma leva 1 s para crescer e atira até 5,5 de distância; dura 7 s.
- Não faz: A muda não anda e não atira enquanto cresce. No máximo 12 ao mesmo tempo.
- Do nível 1 ao 5: dano 0,8 → 1,9; joga a cada 5 → 3,6 s; muda atira a cada 0,8 → 0,45 s.
- Cada carta: 2) Mudas 2 → 3, Tiro das mudas +7%, Dano +13%; 3) Rapidez +19%, Tiro das mudas +25%, Dano +22%; 4) Mudas 3 → 4, Rapidez +5%, Tiro das mudas +9%, Dano +45%; 5) Mudas 4 → 6, Rapidez +11%, Tiro das mudas +22%, Dano +19%.
- Bônus máximo: ao murchar, explode num raio de 1,8 com o dobro do dano.

**Bandeja**
- Faz: Escudo automático: quando alguém chega a 1,35 de Bud, bate, empurra e impede qualquer mordida por 0,8 s.
- Não faz: Não ataca de longe. Recarregando, não protege.
- Do nível 1 ao 5: dano 1,5 → 4,2; alcance 2,1 → 3,2; espera 3,4 → 1,7 s.
- Cada carta: 2) Rapidez +13%, Dano +33%, Alcance +10%, Largura +20%, Empurrão +14%; 3) Rapidez +15%, Dano +30%, Alcance +13%, Largura +25%, Empurrão +13%; 4) Rapidez +18%, Dano +31%, Alcance +8%, Largura +27%, Empurrão +17%; 5) Rapidez +29%, Dano +24%, Alcance +14%, Acerta em toda a volta, Empurrão +14%.
- Bônus máximo: volta inteira e 8 cristais com metade do dano.

**Pólen**
- Faz: Nuvem de 3,6 s que deixa tonto: o inimigo roda sem rumo, a 60% da velocidade, e não morde.
- Não faz: Fere pouco: serve para defender.
- Do nível 1 ao 5: dano 0,35 → 1; tontura 1,2 → 2,5 s; raio 1,5 → 2,5; espera 3,4 → 2,4 s.
- Cada carta: 2) Rapidez +13%, Tamanho +20%, Dano +29%, Tontura +25%; 3) Nuvens 1 → 2, Tamanho +6%, Dano +22%, Tontura +13%; 4) Rapidez +15%, Tamanho +16%, Dano +45%, Tontura +18%; 5) Nuvens 2 → 3, Rapidez +8%, Tamanho +14%, Dano +25%, Tontura +25%.
- Bônus máximo: ao sumir, 7 sementes em roda com o dobro do dano.

**Quantum Board**
- Faz: Comprada na loja; depois disso vai junto em toda partida, no nível 1, e sobe pelas cartas. A luz voa até o inimigo, persegue devagar e fere a cada 0,25 s. Cada nível da loja depois do primeiro dá +15% de dano.
- Não faz: Não aparece como arma nova nas cartas e não cura sozinha: precisa do Regador.
- Do nível 1 ao 5: dano 0,45 → 1,2; raio 1,6 → 3; acesa por 1,5 → 2,6 s; espera 2,4 → 1,5 s.
- Cada carta: 2) Tamanho +19%, Rapidez +9%, Dano +22%, Duração +13%; 3) Tamanho +16%, Rapidez +10%, Dano +36%, Duração +12%; 4) Tamanho +14%, Rapidez +11%, Dano +27%, Duração +16%; 5) Tamanho +20%, Rapidez +20%, Dano +26%, Duração +18%.
- Bônus máximo: ao apagar, explode em fogo (4 de dano, mais o bônus da loja).

## Combos: ter as duas armas já basta

| Combo | Armas | Efeito |
|---|---|---|
| Nuvem explosiva | Cachimbo + Isqueiro | A chama explode a nuvem: 6x o dano dela, com fogo. |
| Fumacê | Cachimbo + Ventilador | A rajada aumenta a nuvem em 30%, empurra e a divide em três. |
| Bastão em brasa | Bastão + Isqueiro | O golpe queima e solta 3 labaredas. |
| Choque molhado | Gambiarra + Regador | O raio dá o dobro em quem foi molhado. |
| Nuvem carregada | Gambiarra + Cachimbo | Cada nuvem solta um raio em até 3 inimigos, com 70% do dano. |
| Vaso regado | Vaso + Regador | O vaso atira 40% mais rápido. |
| Adubação | Sementes + Regador | As mudas crescem em cerca de um terço do tempo e atiram duas sementes. |
| Poda explosiva | Tesoura + Trepadeira | Cortar um galho solta 10 folhas afiadas, com 2 de dano. |
| Lança-chamas | Vaporizador + Isqueiro | Alcance +35%, dano +80% e queima. |
| Selva de fumaça | Trepadeira + Cachimbo | Galho na fumaça dura mais que o dobro e fere 60% mais. |
| Vaso adubado | Vaso + Folha | Com a Folha a até 3,2 do vaso, ele atira no dobro da velocidade. Soma com o Vaso regado. |
| Pólen fluorescente | Pólen + Quantum Board | O pólen fere 2,2x mais. |
| Estufa portátil | Quantum Board + Regador | Bud recupera 2,5 de vida por segundo dentro da luz. |
| Primavera | Pólen + Ventilador | A nuvem de pólen fica 35% maior. |
| Bola elétrica | Globo do Bingo + Gambiarra | A bolinha solta um raio onde bate. |
| Skate em brasa | Skate Bumerangue + Isqueiro | O skate queima quem atropela. |
| Bandeja empoeirada | Bandeja + Pólen | A bandejada deixa tonto por 2 s quem está em volta. |
| Fininho aceso | Fininho + Isqueiro | Os cortes do Fininho põem fogo. |
| Onda de corte | Fininho + Ventilador | O terceiro golpe manda um corte fino para a frente, até 2,4x o alcance. |

Na chuva, Vaso regado e Adubação valem mesmo sem o Regador, e o choque dobrado vale para todos.
## Fusões: as duas armas no nível 5

- **Folha + Isqueiro = Folha em chamas:** 3 folhas maiores, 3 de dano, queimam e soltam uma labareda a cada 0,22 s. Bastão em brasa e Lança-chamas continuam valendo.
- **Folha + Dichavador = Trituradora de folhas:** 3 folhas, 4 de dano, dão a volta em Bud 2x mais rápido e giram 2,4x mais rápido.
- As duas armas somem e viram uma, que não evolui mais. A Folha só serve para uma das fusões em cada partida.

## Itens, inimigos e eventos

- **Comida:** +20 de vida. **Água:** +8 de vida e tira a sede. **Ímã:** puxa tudo o que está no chão.
- **Indica**, 12 s: só entram 40% do dano das mordidas. **Sativa**, 10 s: pés e armas 30% mais rápidos. **Baseado**, 6 s: invencível.
- **Avião de baseados:** bombas que matam inimigo comum; o chefe só sente. **Bomba de fumaça:** trava a horda por perto durante 5 s. O primeiro especial vem aos 60 s, depois um a cada 70 s.
- **Cozinheiro:** frita mais inimigos. **Escudeiro:** protege quem está em volta, que passa a levar só 20% do dano. **Boleto:** se vencer, leva 20% do ouro da partida (até 40); derrubado, devolve e dá mais 15. **Boca Seca:** perto dela, Bud fica com sede e anda a 68%; enquanto ela vive, Sementes, Vaso, Trepadeira, Regador e Pólen trabalham a 60%. Molhada, ela leva o dobro. **Preguiça:** sofá lento que aguenta 2,2 vezes mais que os outros e quase não recua; a até 4,4 dela, Bud anda a 60%. **Paranoia:** fica a uns 7 de distância (menos pelos lados com a tela em pé, para nunca atirar escondida), recua se Bud chega perto e atira um olhar a cada 2,6 s, com um anel avisando antes; cada um tira 10 de vida e treme a tela, mas dá para sair da frente ou passar na esquiva.
- **Ordem deles:** o primeiro aos 40 s, depois um a cada 26 s, até 3 vivos: Cozinheiro, Paranoia, Boca Seca, Preguiça, Boleto, Escudeiro, e recomeça.
- **Nome e seta:** cada especial tem o nome escrito embaixo dele; fora da tela, uma seta vermelha com a carinha dele aparece na borda.
- **Passo da horda:** os salgadinhos comuns andam de 2,1 a 3,3 (Bud anda 4,6). Chefes e especiais têm o passo deles.
- **Mordida:** uma boca tira 10 de vida, duas tiram 13, três 16, quatro ou mais 19, no máximo uma vez a cada 0,6 s. O chefe vale por quatro.
- **O aperto:** a partir de 1 min 30 s a horda endurece com o tempo. Com m minutos passados dali, a vida dela multiplica por 1 + 0,2m + 0,15m², a mordida e o olhar da Paranoia por 1 + 0,2m, e quem nasce anda 7% mais rápido por minuto, até 30%. A vida maior vale também para especiais e chefes.
- **Cercos:** aos 30 s e depois a cada 45 s. **Chefes:** aos 60 s e depois a cada 90 s (Dom Nachão, Batatona, Palitossauro); deixam um baú.
- **Desafio do baú:** aos 75 s e depois a cada 80 s. Ficar na zona 12 s, mais 4 s por baú já ganho, até 28 s. Sair por até 3 s não perde. Dá 30 de ouro e o baú.
- **Baú:** sobe uma arma sorteada em um nível. Com tudo no máximo, dá 50 de ouro.
- **Entregas:** a primeira aos 10 s, prazo de 40 s. Mais estrelas na flor dão mais ouro (1x, 1,5x, 2x) e poder mais longo (1x, 1,35x, 1,7x).
- **Esquiva:** só existe com o Cadarço firme. 0,18 s sem levar mordida. Parado, vira um pulo no lugar, com 0,3 s sem levar mordida. Do nível 1 ao 5: recarrega em 5, 4,2, 3,4, 2,6 e 1,8 s, e arranca 60%, 70%, 80%, 90% e 100% da distância. Sem a melhoria, a carta Molas no pé não aparece. Na cidade o dash é sempre inteiro e recarrega em 3 s ou menos.

## Prédio do dispensário

**Andares**, um de cada vez, depois da primeira partida: 1º por 80 de ouro, 2º por 600, terraço por 1500. Quem já jogava abre com dois; quem já cruzava plantas, com três.

**Colheita.** Toda partida, mesmo perdida, guarda 10% da experiência colhida e 2 por entrega. Só serve para as melhorias do prédio, e o preço cresce com o nível. Todas juntas custam 6.161.

**Valor das flores do prédio** (a Flor da casa vale 1,5 e a Indica, 2): Geada 2,75, Roxinha 3 e Herança 3,5. Vale para entrega, vitrine e festa.

| Andar | Melhorias |
|---|---|
| Térreo | +5% de ouro por entrega (5 níveis); mais uma flor na vitrine (2). +10% de colheita (5); escondido, ainda vende metade (1) |
| 1º | +8 de vida (8); plantas 10% mais rápidas (3); recupera 0,2 de vida por segundo por nível (3). +4% de dano (8); armas 4% mais rápidas (3); começa com uma arma sorteada a mais (1) |
| 2º | Seda (320 de colheita). Semente roxa; mais um vaso na sala fria (2); semente Geada |
| Terraço | Anda 2% mais rápido (5); mais um vaso no sol (2). A festa paga 15% a mais (4); +1 de colheita por entrega (3) |

- **Quem sai para a rua:** Bud; Seda, com +10 de vida e passo 6% mais rápido. A Dona Cida e o Ralado só moram na cidade; quem já tinha liberado recebe a colheita de volta (90 e 180). Na cidade quem anda é sempre o Bud. A troca é no quartinho do 1º andar: tocar na pessoa ou escolher na lista; a seta dourada mostra quem sai. O Seda, quando liberado, fica ali com o Bud, conversando.
- **Vitrine:** vende sozinha durante a partida. Barato: 70% do preço, uma flor a cada 25 s. Justo: 100%, a cada 45 s. Caro: 160%, a cada 95 s.
- **Vistoria:** 35% de chance por partida. Leva um quarto das flores à vista, no máximo 6. Com o estoque no alçapão não leva nada, mas nada se vende nem se entrega. Só a antena consertada avisa antes.
- **Prensa:** só faz produto para vender na vitrine, com o nome da planta usada. Haxixe: 3 flores, cada um vale 2,4 vezes a flor e demora 1,5 vez mais para vender. Rosin: libera em Melhorias (60 de colheita, com 2 níveis de Mão pesada), 5 flores, vale 5 vezes a flor e demora o dobro. O minigame dá de 1 a 3 estrelas, e cada estrela é uma unidade; errar tudo ainda rende 1. No haxixe, tocar no ritmo da peneira; no rosin, segurar e soltar para ficar na faixa dourada. Sair antes de começar não gasta flor; parar no meio gasta. A vistoria também leva extrações.
- **Sofá:** a turma toda dorme junto; cochilar pula para o próximo pedaço do dia na cidade e dá +10 de vida na próxima partida. Não acumula.
- **Sala fria:** só nela nascem a Roxinha e a Geada, e só elas. **Terraço:** cresce 1,4 vez mais rápido.
- **Poderes na entrega:** Roxinha, couro grosso e ímã. Geada, trava a horda a até 9 de distância por 4 s. Herança, vida, couro grosso e pé ligeiro.
- **Festa:** um convidado por partida pede 3 flores de um tipo, de 1 ou 2 estrelas para cima. Paga bem mais e dá 8 de colheita.
- **Porta trancada:** o bilhete está no alçapão; depois dele aparecem três pistas (quartinho, bancada, antena), que são os números do cadeado. Errar não custa nada. Dentro está a semente da Herança.
- **Antena:** quatro peças. Haste na Reciclagem, bobina na Caixa d'água, cabo com o Zé Bota (80 de ouro) e válvula com a Dona Cida, depois de 2 pedidos atendidos. Consertada, mostra no mapa a rua e a hora da polícia e avisa da vistoria.
- **Nomes:** o lápis, no alto da loja, troca o nome da loja e o do cachorro (até 18 letras). Só aparência.

## O que a cidade muda na partida

- **Manobras por gesto:** não mudam nada na partida. Em cima do skate, um dedo só guia, e o tranco de um **segundo dedo** faz sempre a mesma manobra: cima ollie, esquerda kickflip, direita heelflip, baixo shove-it. O segundo dedo que toca e sai sem andar dá o dash. No PC, igual, segurando o botão esquerdo e puxando. Conta como tranco andar 15% do lado menor da tela em até 0,15 s; mais devagar não faz nada. A manobra não muda o rumo nem o embalo, vale na pista e na rua, e não gasta a recarga do dash. Só na borda do bowl ela muda o rumo: o skate sobe reto, gira e desce de volta. Do bowl se sai pela abertura ou pulando a borda com o dash. Na rua, só o dash pula obstáculo.

- **Rodinha de violão:** ficar parado 8 s perto dela, no piquenique, dá +20 de vida máxima na próxima partida, uma vez por partida. O bônus some quando ela acaba.
- **Hora do dia:** só existe na cidade: 50 s de manhã, 50 s de tarde e 70 s de noite, correndo sozinhos. Num banco, o Bud bola antes de acender (1,5 s) e as opções aparecem logo; sentar e fumar não muda a hora; já sentado, "Passar o tempo" pula para o próximo pedaço do dia, de graça e sem limite. Na partida não muda nada.
- **Parquinho:** de graça, sem prêmio em ouro; só guarda três recordes.
  - **Escorregador:** dá a volta, sobe a escada e desce sozinho.
  - **Balanço:** o impulso vale quando ele passa embaixo, na ida e na volta, e só um por passagem. No ponto (até 0,13 s) soma 0,38 de velocidade; perto (até 0,26 s), 0,25; fora de hora, 0,05. O salto vai de 0,7 a 5,6 m, conforme o embalo e a hora de saltar.
  - **Segredo do balanço:** saltar 4,75 m ou mais passa por cima da gangorra e chama o Mestre da Brisa. Na primeira vez ele escolhe o Bud para a Ordem da Brisa, e isso fica guardado; nas outras, dá um ensinamento. Ainda não muda mais nada no jogo.
  - **Gangorra:** o Caramelo vem para a outra ponta, de onde estiver. "Tocar a música" abre o jogo de ritmo: duas pistas, a do Bud (metade esquerda da tela, A ou ←) e a do Caramelo (metade direita, D ou →). São 12 compassos de reggae, a 90 batidas por minuto do começo ao fim. A gangorra sobe e desce uma vez por compasso: o Bud bate no chão no primeiro tempo e o Caramelo no terceiro; as notas do meio só dão impulso. Até 0,075 s de erro é perfeito e vale a nota inteira; até 0,15 s vale 0,6. O recorde é a porcentagem; 60% é "Boa música!" e 85%, "Show da dupla!". O embalo vai de 0 a 1: cada nota perfeita soma 0,072 (14 seguidas chegam ao alto) e cada erro tira 0,3. Com ele a tábua inclina mais e os dois voam mais alto: até 1,9 m o Caramelo e 0,45 m o Bud, acima do assento. A guitarra entra na música com 0,2 de embalo, o órgão com 0,45 e a melodia com 0,7. No erro, a música abafa por cerca de um segundo e a gangorra perde altura. Tocar sem nota por perto só mostra "Fora do ritmo!".
  - **Amarelinha:** casa sozinha é um pé, casa dupla são dois. A casa da pedra é pulada, e a pedra muda a cada ida e volta. A próxima casa brilha: uma moldura é um pé, duas são dois. O tempo para escolher começa em 1,4 s e cai 0,03 s por casa, até 0,5 s. Pé errado ou demora acaba.
- **Sorteio do banco:** a cada baseado aceso, 1 chance em 3 de um vizinho sentar ao lado e pedir para salvar. Salvando, ele comenta a flor (pela melhor que há no estoque, sem gastar), conta um segredo e ganha um coração (até 5). O Caramelo só sobe no banco e dorme.
- **Segredo do banco:** no 5º baseado seguido, sem levantar, escurece, passa um disco voador de coxinha e o Bud pergunta "Cê viu isso?". Uma vez por sentada.
- **Olho vermelho:** cada baseado inteiro no banco sobe 35% do vermelho; o vermelho todo some em 150 s de cidade ou depois de uma partida. Na partida não muda nada.
- **Blitz:** uma vez por partida jogada, para quem estiver perto da viatura. De olho limpo ela para a 4,8 de distância e a taxa é de 10 de ouro. Quanto mais vermelho, de mais longe ela para (até 9) e mais cobra (até 25). De óculos escuros, só para a 3,6 e cobra 5, com qualquer olho.
- **Óculos escuros:** o Ralado dá os primeiros a quem já caiu numa blitz com 30% de vermelho ou mais; antes disso, eles nem aparecem na lista dele. Os outros dois estilos custam 60 de ouro cada, só mudam a aparência e depois se trocam de graça. Põe e tira no olho do alto da tela, ou na tecla G.
- **Passos:** na partida há três pisos com som próprio (rua, calçada e grama); não muda nada no jogo.

## Bar do Arlindo e temporal

- **Telhado:** cobre o balcão e as mesas e fica quase transparente quando Bud chega perto. Debaixo dele não chove.
- **Mesas:** três, com cadeiras. Sentado, Bud ouve a conversa de quem está no bar. Café: 5 de ouro, só pelo gosto. Pastel: 8 de ouro, o mesmo lanche da barraca.
- **À noite** estão no bar o Seu Tonho, o Professor Osvaldo, o Zé Bota, o Tião e o Arlindo.
- **Equipe:** Beto, o barman, limpa o balcão e arruma as garrafas. Rose, a garçonete, anda pelo salão, atende, limpa mesas e leva o café ou o pastel até o Bud.
- **Seu Arlindo:** no começo da manhã está na banca comprando o jornal; no resto do tempo lê sentado na poltrona.
- **Temporal:** a cada virada do tempo na cidade, 1 chance em 10 de vir chuva ou vento muito fortes, por 60 segundos. Quem está na rua corre para o bar.
- **No vento:** guarda-sóis e copo voam e seis peças de xadrez caem. Catar todas rende 20 de ouro.
- **Na chuva:** a luz pisca e há três goteiras. Passar em cada uma põe o balde; as três rendem 20 de ouro.
- Cada ajuda paga uma vez por partida jogada.

## Amigos da cidade: missões e segredos

- **Quem são:** Seu Tonho (Dominó), Lila (Banca), Jurema (Horta) e o Tião, que tem uma missão só. Cada missão feita acende um dos quatro corações e abre assuntos novos. Depois de entregar uma, a próxima só vem após uma partida.
- **Seu Tonho:** achar o duplo seis no Parquinho (40 de ouro); levar um pastel (50); dar um recado à Dona Cida (1 semente rara); aguentar 4 minutos numa partida (120 de ouro e 10 de colheita).
- **Lila:** 3 gols no Campinho (50 de ouro); achar 3 páginas no Bar, na Feira e no Pastel (70); uma pergunta ao Caio Gourmet (1 semente rara); 8 manobras de skate (120 de ouro e 10 de colheita).
- **Jurema:** pescar 2 peixes, que ficam com o Bud (50 de ouro); entregar 3 Flores da casa (130); um recado ao Nando (1 semente rara); 3 entregas nas partidas (120 de ouro e 10 de colheita).
- **Tião:** pescar 3 peças de metal no Lago com o ímã na linha, que não gasta as pescarias da partida. Prêmio: Ímã de Pescador, para sempre; o ouro vem de 30% mais longe (2,4 → 3,1). As gemas não mudam.
- **Bolador (Highphone):** plano de até 5 poderes. Tocar põe ou tira; segurar mostra o que o poder faz e com quem combina. Na partida, a carta do plano brilha, com "No seu plano", e o que falta aparece tracejado na fila. A chance maior de achar o que está no plano (10%, 20% ou 30% a mais de peso) já está pronta, mas nenhuma missão a libera ainda.
- **Toques do Highphone:** a quarta missão libera também um toque de mensagem: Latido (Seu Tonho), Flauta (Lila) e Reggae (Jurema).
- **Segredos:** são sete, e o jogo não avisa que existem. Cada um sai uma vez, com um presente, ao falar com a pessoa na hora certa:
  - Seu Tonho: à noite, com 2 missões feitas (60 de ouro); com o estilingue guardado, com 3 (1 semente rara).
  - Lila: à noite, com 1 (60 de ouro); na chuva, com 2 (12 de colheita); com as missões dos três completas (1 semente rara e 100 de ouro).
  - Jurema: na chuva, com 1 (1 semente rara); à noite, com 3 (77 de ouro).
