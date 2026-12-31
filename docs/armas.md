# Armas

As armas atacam a horda durante a partida, quase todas sozinhas. Cada uma é um script que estende `Arma`; `principal.gd` guarda as equipadas em `armas` e avança todas a cada quadro. Cabem `MAXIMO_DE_ARMAS` (6): com a mochila cheia, `cabe_arma()` tira as cartas de arma nova e a Folha fica no chão. No passeio pela cidade não há arma nenhuma. O que cada uma faz no jogo, com os números, está no `REGRAS.md`.

## Arquivos

Todos em `scripts/`. "Lê" quer dizer: consulta a outra arma ou o jogo para aplicar o seu lado do combo.

| Arquivo | O que tem de particular | Quem cria ou chama |
|---|---|---|
| `arma.gd` | Classe base `Arma`: textos da carta, `ganhos()`, `melhora()`, `jeito()`, `tem_jeito()`, `no_maximo()`, `estourar()` e o voo do aparelho (`acompanhar()`, `boiar()`, `inclinar()`) | Todas as armas |
| `rastro.gd` | Marcas no chão: broto, brasa, farelo. `preparar()`, `deixar()`, `vivas()` e `envelhecer()`; o efeito na horda fica na arma | Estilingue, Isqueiro, Dichavador |
| `combos.gd` | `lista()` (nomes e pares), `fusoes()`, `contas_de_fusao()` (ícones da carta), `que_completam()`. Só texto e tabela: nenhum efeito mora aqui | `principal.gd` |
| `estilingue.gd` | Única que depende do clique: sem `jogo.tiro_automatico`, atira só com `controle.atirando`. Vira o personagem com `jogador.mirar()`. `semente()` é a malha do tiro `SEMENTE` | `reiniciar()`, sempre a primeira de `armas` |
| `bingo.gd` | Guardada: era a arma principal da Dona Cida, que não joga mais. Reserva `MAXIMO` de bolinhas; lê a Gambiarra (Bola elétrica) | `reiniciar()`, por `Predio.TURMA` |
| `shape.gd` | Guardada: era a arma principal do Ralado, que não joga mais. vai e volta; lê o Isqueiro (Skate em brasa) | `reiniciar()`, por `Predio.TURMA` |
| `fininho.gd` | Arma principal do Seda: combo, avanço (`Jogador.arrancar()`), dois especiais com botão na tela (`pedir()`, ligados em `principal._cuidar_dos_golpes()`) e Mil Cortes; lê Isqueiro e Ventilador. O golpe largo e o Redemoinho são armados com `_armar()` e só ferem quando a lâmina chega; um gesto novo cancela o que estava armado. `TAMANHOS` é o comprimento da espada por nível; `_descansar()` faz o sopro de quem está parado. `malha()` também vai nas costas do boneco (`Boneco._vestir_de_seda()`); ela é desenhada por código, com o corte da lâmina em `_fatia()` e o gume para -x (o modelo `seda_espada.glb` ficou sem uso). `Boneco._embainhar()` a põe nas costas, de cabo e gume para cima, e `Boneco._por_na_mao()` vira o gume para o lado do corte | `reiniciar()`, por `Predio.TURMA` |
| `golpes_de_espada.gd` | As poses do Seda em cada golpe (cabo, lâmina, tronco, pernas). Golpe novo: um `Tipo` e uma pose aqui, chamado por `Fininho._gesto()`; `Boneco._esgrimir()` aplica e é quem passa a espada das costas para a mão. A espera entre golpes é `CABO_EM_GUARDA` e `LAMINA_EM_GUARDA`: a lâmina sempre sai para a frente da mão, nunca para trás. `Boneco._virar_o_gume()` põe o gume na frente do corte e, nos golpes de `GUME_A_FRENTE`, para a frente e para baixo. `Boneco._acima_do_chao()` não deixa a ponta entrar no chão, menos no `FINCA`. Golpe que segura o jogo com `congelar()` precisa ferir no quadro do impacto, não no começo | `boneco.gd` |
| `poses_de_espada.gd` | Os dois cortes e o avanço do Seda em corpo inteiro: tabelas geradas a partir da Universal Animation Library 2, da Quaternius (CC0). Quando há tabela para o `Tipo`, `Boneco._mover_o_corpo()` usa ela no lugar da pose de `golpes_de_espada.gd`; `Boneco._emendar()` suaviza a passagem entre golpes | `boneco.gd` |
| `cortes.gd` | Rastro de fumaça da lâmina, `tufo()` (bafo solto, reserva `TUFOS`), riscos em quem é atingido e as metades de quem cai | `fininho.gd` |
| `folha.gd` | O corte é feito no C++ (`definir_folha()`). Nível muda por `definir_nivel()`. `desequipar()` desliga o corte. `distancia_ate()` serve ao Vaso | `reiniciar()` põe no chão, em `LUGAR_DA_FOLHA` |
| `isqueiro.gd` | Chama com `chama.gdshader`; `evoluir()` refaz a malha `_leque()`. `chama_em()` serve ao Cachimbo. `labareda()` é a malha do tiro `FOGO` | `por_achar` |
| `cachimbo.gd` | Classe `Nuvem` (usada também pelo Pólen), reserva `MAXIMO`, `fumaca.gdshader`. Lê Isqueiro e tiros `FOGO` (Nuvem explosiva) e Ventilador (Fumacê). `nuvens_vivas()` serve a outras armas | `por_achar` |
| `vaso.gd` | Classe `Plantado`; reserva do tamanho de `NIVEIS[-1].vasos`. Lê `jogo.regando()` (Vaso regado) e Folha (Vaso adubado) | `por_achar` |
| `ventilador.gd` | Publica a rajada em `rajada_numero` e `rajada_em()`; não aplica combo | `por_achar` |
| `bastao.gd` | Lê Isqueiro ou `FolhaEmChamas` em `em_brasa()` (Bastão em brasa). `_desenhar()` também é usado por `item_chao.gd` e `socorro.gd` | `por_achar` |
| `dichavador.gd` | Classe `Moedor`, que anda sozinho e desvia de obstáculo com `horda.afastar()`; reserva de `NIVEIS[-1].unidades` | `por_achar` |
| `gambiarra.gd` | Usa `horda.raio()` e redesenha a malha do raio a cada quadro. Lê Cachimbo em `_carregar_nuvens()` (Nuvem carregada) | `por_achar` |
| `regador.gd` | Classe `Poca`, reserva `POCAS`. Usa `horda.molhar()`. A malha também serve a `cuidado.gd` | `por_achar` |
| `tesoura.gd` | Duas metades em `_metades`. Guardada, fica nas costas; no golpe, `_animar()` a põe inteira à frente do Bud. Lê Trepadeira com `podar()` (Poda explosiva) | `por_achar` |
| `vaporizador.gd` | Lê Isqueiro ou `FolhaEmChamas` em `_soprar()` (Lança-chamas) | `por_achar` |
| `trepadeira.gd` | Classe `Galho`, reserva `MAXIMO`. Usa `horda.enredar()`. Lê Cachimbo em `_apertar()` (Selva de fumaça) | `por_achar` |
| `sementes.gd` | Classe `Muda`, reserva `MAXIMO`. Lê `jogo.regando()` (Adubação) | `por_achar` |
| `bandeja.gd` | Chama `jogo.proteger()`, que barra a mordida. Lê Pólen (Bandeja empoeirada) | `por_achar` |
| `polen.gd` | Usa `Cachimbo.Nuvem`, mas `rumo` aqui é o ponto de chegada, não a direção. Lê Quantum Board em `aceso()` (Pólen fluorescente) e Ventilador em `_nova()` (Primavera) | `por_achar` |
| `quantum_board.gd` | `dano_da_loja()` lê o progresso. Lê Regador em `_iluminar()` (Estufa portátil). `desenhar()` também é usado por `vitrine.gd` | `_equipar_da_loja()` |
| `folha_em_chamas.gd` | Fusão, estende `Folha` com a tabela `FUSAO`; solta tiros `FOGO` | `_conferir_fusoes()` |
| `trituradora.gd` | Fusão, estende `Folha` com `FUSAO`; reaproveita os desenhos do `Dichavador` | `_conferir_fusoes()` |

Também importam: `item_arma.gd` (a arma no chão), `clima.gd` (`_ajuda`), `especiais.gd` (`rega()`), `planta.gd` (`lamina()`, malha do tiro `LAMINA`) e `native/src/horda.h` (o que se pode pedir à horda).

## Como funciona

### Vida de uma arma
1. `reiniciar()` chama `_recolher_armas()`: `desequipar()` e `queue_free()` em cada arma. Depois equipa o Estilingue, a Quantum Board se foi comprada, põe a Folha no chão e refaz `por_achar`. Nada passa de uma partida para outra, a não ser os níveis da loja em `progresso`.
2. A arma chega por três caminhos: encostar no `ItemArma` (`pegar_item()`), carta (`ganhar_arma()`, que tira o tipo de `por_achar`) ou loja (`_equipar_da_loja()`).
3. Todos passam por `equipar()`: preenche `nova.jogo`, põe em `armas`, adiciona à cena e só então chama `nova.equipar()`.
4. A carta ou o baú chama `evoluir_arma()`, que chama `evoluir()` da arma e depois `_conferir_fusoes()`.

### O que implementar de `Arma`
- **Preciso:** `nome()`, `icone()`, `apresentacao()`, `proxima_evolucao()`, `bonus_maximo()`, `evoluir()`, `avancar()` e a tabela `const NIVEIS`. Sem `proxima_evolucao()` a arma nunca aparece nas cartas para subir.
- **Quase sempre:** `equipar()`, que monta malhas e reservas.
- **Só se for ao chão como `ItemArma`:** `malha_item()`. Hoje só a Folha vai, mas várias armas usam a mesma malha no próprio aparelho.
- **Só se deixar algo ligado na horda:** `desequipar()`.
- **Só se não tiver cinco níveis:** `maximo()`, que conta a partir de zero.
- **Não refazer:** `ganhos()` lê `NIVEIS` e monta as fichas da carta; `melhora()` é a mesma lista em texto, para o baú. Nome de cada chave: `CONTAGENS`, `MEDIDAS` e `ESPERAS`; desenho: `ICONE_DO_GANHO`.

### O tempo
Em `_process()`, com a partida rodando, a ordem é: fagulhas, personagem, itens, eventos, entregas, clima, socorro, desafio, especiais, poderes, **armas**, `horda.avancar()`, números na tela e cartas.

Cada arma recebe `avancar(dt)` com o tempo do quadro multiplicado por `jogador.pressa` (sativa), `clima.ajuda()`, `especiais.rega()` (a Boca Seca murcha Sementes, Vaso, Trepadeira, Regador e Pólen) e o bônus do café. Ou seja, `dt` é o tempo **da arma**: ritmo, duração do que ela solta e velocidade do que ela move aceleram juntos. Já o voo dos tiros, a queimadura, a lerdeza, a tontura, o tempo preso ou molhado, o descanso do corte da Folha e a proteção da Bandeja correm no tempo normal. Por isso clima, sativa e café fazem a Folha girar mais rápido, mas não cortar mais vezes o inimigo encostado nela.

Na pausa, na loja e na escolha de carta, `avancar()` não é chamado. Por isso regra de arma não vai em `_process()`.

### Os jeitos novos
A constante `JEITOS` de uma arma diz o comportamento que ela ganha e em que nível, contando do zero: 1 é o nível 2, 3 é o nível 4. O texto sai na carta como "Novo" e no baú como "Jeito novo". O efeito pergunta `tem_jeito(nível)`; numa fusão a resposta é sempre sim, para ela não perder o que a Folha já fazia. Hoje têm jeitos o Estilingue, a Folha, o Isqueiro, o Dichavador e a Tesoura.

Quem reage a quedas lê `jogo.quedas`, os pontos em que a horda caiu no quadro anterior.

### O dano
A arma chama a horda (C++) na hora. Posições são `Vector2(x, z)`; a do personagem é `jogo.jogador.plano()`.

| Chamada de `jogo.horda` | Efeito |
|---|---|
| `atirar(origem, direcao, rapidez, dano, duracao, tipo, fura = 0)` | Projétil que para no primeiro alvo ou atravessa `fura` deles, perdendo força. Tipos: `Principal.SEMENTE`, `FOGO` (queima), `LAMINA` |
| `golpear_cone(centro, direcao, alcance, meia_abertura, dano, fogo, recuo)` | Cone; `PI` é a volta toda. Devolve quantos acertou |
| `explodir(centro, raio, dano, fogo)` | Círculo, com empurrão fixo |
| `enfumacar(centro, raio, dano, segundos)` | Círculo sem empurrão, que deixa lento. Com zero segundos, só fere |
| `enredar(...)` / `entontecer(...)` | Mesmos argumentos: prende / deixa tonto, sem morder. O chefe não fica preso e, tonto, só fica lento |
| `molhar(centro, direcao, alcance, meia_abertura, dano, recuo)` | Cone que molha e apaga o fogo |
| `raio(centro, alcance, saltos, dano)` | Pula de alvo em alvo; dobra em molhado ou na chuva. Devolve o caminho |
| `empurrar(centro, direcao, alcance, meia_abertura, forca)` | Só empurra |
| `definir_folha(...)` | Lâmina que fica ligada até ser trocada |
| `mais_proximo(centro, raio)` | `Vector2`, ou `null` se não há ninguém |
| `afastar(onde, raio)` | O ponto fora dos obstáculos |
| `atrasar(centro, raio, segundos)` | Só deixa lento, sem ferir |
| `podar(centro, direcao, alcance, meia_abertura, parte)` | Derruba no cone quem tem até `parte` da vida de um comum, menos chefe e quem está com escudo. Devolve onde estão todos os caídos dali |
| `definir_contagio(sim)` | Quem queima acende o vizinho. Quem liga desliga em `desequipar()` |
| `apagar_fogo_em(centro, raio)` | Gasta um tiro `FOGO` dali e devolve se havia |

Todo dano passa por `ferir()` em `horda_nucleo.cpp`, que aplica o fator da loja, do aquário e do adubo (`definir_fator_dano()`), o escudo do Escudeiro e a Boca Seca molhada. A arma **não** multiplica esses bônus. Quem morre só sai da lista no `horda.avancar()` do mesmo quadro.

A Folha é diferente: `definir_folha()` só descreve a forma. Depois das armas, `principal.gd` passa a posição e o giro dela a `horda.avancar()`, que corta. O descanso entre cortes no mesmo inimigo é `INTERVALO_DANO`, no C++.

### Combos, fusões e nível máximo
- **Combo:** não há evento. Cada arma pergunta a cada uso com `jogo.tem(Tipo)`, `jogo.arma(Tipo)` ou `jogo.regando()` (Regador **ou** chuva) e aplica o seu lado. O Choque molhado está no C++: `molhar()` marca e `raio()` confere.
- **Fusão:** quando todas as partes estão no último nível, `_conferir_fusoes()` desequipa e apaga as partes e equipa `vira`. A fusão tem `maximo()` zero, não aparece nas cartas e `no_maximo()` é falso nela. Se duas servirem, vale a primeira de `fusoes()`.
- **Bônus máximo:** cada arma confere `no_maximo()` no próprio código; `bonus_maximo()` é só o texto.

## Para mudar ou criar

### Arma nova nas cartas (siga `bandeja.gd`)
1. `icones/<nome>.svg`. Importe o projeto (`--headless --path . --import`), ponha `mipmaps/generate=true` no `.svg.import` e importe de novo.
2. `scripts/<nome>.gd` com `class_name`, `extends Arma`, `NIVEIS` de cinco linhas com as mesmas chaves e `"texto"` no formato `"Resumo.\nPiada."` (a carta mostra só a segunda linha).
3. Chave nova em `NIVEIS`: dê nome a ela em `CONTAGENS`, `MEDIDAS` ou `ESPERAS`, em `arma.gd`.
4. `principal.gd`: some a classe à lista `por_achar.assign([...])` em `reiniciar()`.
5. `clima.gd`: ponha a classe em um tempo de `_ajuda` e ajuste o aviso daquele tempo em `comecar()`. A carta mostra esse tempo sozinha (`que_ajudam()`).
6. `combos.gd`: pelo menos um par em `lista()`, com o efeito no código (receita abaixo).
7. Se for planta: some a classe em `rega()`, em `especiais.gd`.
8. Som novo: `sons/<nome>.wav` e uma linha em `Sons.TABELA` (`sons.gd`). Os sons feitos por código saem de `sons/gerar.py`: ponha a receita em `SONS` e rode `py -3 -I sons/gerar.py <nome>`. Sem o nome, ele regrava todos os outros sons e pode mudá-los.
9. `testes/teste_jogo.gd`: some a classe às listas de `_icones_diferentes()` (e ao total), `_testar_eventos_novos()` e `_testar_melhorias()`; suba o total de armas da rua em `_testar_armas_e_itens()`; crie o teste dela em `_testar_novas_armas()`, com `_preparar_arma()` e `_passar()`.
10. `REGRAS.md`: lista de cartas, total de armas, tabela do clima, seção da arma e combo.
11. Importe de novo antes de testar: sem isso o `class_name` não é reconhecido.

### Mudar o equilíbrio de uma arma
1. Mude `NIVEIS` no script dela. O que não muda por nível está nas constantes logo abaixo.
2. Ritmo no clima: `_ajuda`, em `clima.gd`. Ritmo com a Boca Seca: `MURCHA`, em `especiais.gd`.
3. Fogo, tempo molhado, distância do pulo do raio, empurrão do tiro e descanso do corte da Folha são constantes no topo de `native/src/horda_nucleo.cpp` e valem para todas as armas. Mudou o C++: recompile (veja "Compilar o C++" no `README.md`; os testes usam `template_debug`, e o jogo exportado usa `template_release`) e rode `native/testes/rodar.cmd`.
4. Se subiu quantidade ou duração, confira a reserva da arma (`MAXIMO`, `POCAS`).
5. A carta se atualiza sozinha. Atualize à mão os números e as porcentagens de "Cada carta" no `REGRAS.md`.
6. Testes que travam a tabela: todo nível tem de melhorar algum número e nada pode piorar; a chama do Isqueiro e a Folha têm de crescer em todo nível; a Folha tem pontas (3, 3, 5, 5, 7) e quantidade (1, 1, 2, 2, 3) fixas por nível; o Estilingue termina com três sementes; o Bastão bate só na frente no nível 1 e, no nível 5, dá duas batidas em toda a volta, cada uma com a onda, em até 0,75 s (o teste conta 48 golpes); a Quantum Board vale 1,6x com a loja no nível 5.

### Combo novo (siga Bandeja + Pólen)
1. `combos.gd`: `{ "nome": ..., "armas": [A, B] }` em `lista()`. Isso já liga a dica da carta e o anúncio.
2. Aplique o efeito na arma que age, como em `Bandeja._bater()`: `if jogo.tem(Polen):`.
3. Se precisar do estado da outra, crie nela uma função de consulta, como `nuvens_vivas()`, `chama_em()` ou `podar()`, e chame com `var x := jogo.arma(Tipo) as Tipo`, conferindo `null`.
4. Se for reagir a um instante da outra, siga `rajada_numero`: quem dispara conta, quem reage guarda o último número visto e o acerta em `equipar()`.
5. Se uma das armas pode se fundir, decida se a fusão mantém o combo: `Bastao.em_brasa()` aceita `Isqueiro` ou `FolhaEmChamas`.
6. Teste junto dos outros combos (`_testar_jardinagem()`, `_testar_armas_e_itens()`) e linha na tabela de combos do `REGRAS.md`.

### Fusão nova (siga `trituradora.gd`)
1. Script com a tabela `FUSAO`. Se estender `Folha`, troque `_dados()` e, se quiser, `_rapidez_orbita()`, `_rapidez_giro()`, `_queima()` e `_cores()`.
2. Refaça `nome()`, `icone()`, `descricao()` (só o nome), `maximo()` devolvendo zero, `proxima_evolucao()` vazio e `evoluir()` com `pass`.
3. `combos.gd`: entrada em `fusoes()`. A carta monta a conta de ícones sozinha.
4. `clima.gd`: linha própria em `_ajuda`. A busca é pelo script exato; a fusão não herda a ajuda das partes.
5. Confira os combos das armas gastas (passo 5 da receita anterior) e o que mais depende delas:
   - Planta: se a fusão não estende a classe dela, some a fusão em `rega()`, em `especiais.gd`.
   - Regador: some a fusão em `regando()`, em `principal.gd`, e em `QuantumBoard._iluminar()`. Senão Vaso regado, Adubação e Estufa portátil param de valer.
   - Arma da loja: confira também a fusão em `_equipar_da_loja()`. Senão, abrir e fechar a loja na pausa devolve a arma gasta.
   - Som: `_testar_sons()` evolui tudo até o fim, com as fusões, e ainda exige `estilingue`, `croc_1`, `vento`, `baforada`, `plantar`, `cuspe`, `bastao`, `pancada`, `acerto` e `triturar`. Se a fusão gastar a única arma que toca um deles, faça a fusão tocar o mesmo som ou ajuste a lista.
6. Ícone como na arma nova. Testes: listas de `_icones_diferentes()` e `_testar_eventos_novos()`, e a fusão em `_testar_poderes_e_fusoes()`. `REGRAS.md`: fusões e clima.

### Arma que vem da loja (siga `quantum_board.gd`)
1. `progresso.gd`: entrada no **fim** de `MELHORIAS` (os testes usam alguns itens pela posição). Gravar e ler já funcionam pela `chave`.
2. `loja.gd`: a mesma `chave` em `ICONES`; sem ela a loja quebra ao abrir.
3. O objeto na vitrine: `LUGARES` e `montar()` em `moveis.gd`, ou um caso próprio em `vitrine.gd`, como `_acender()`. `_testar_loja()` exige que cada nível acrescente desenho.
4. `principal.gd`: equipe em `_equipar_da_loja()`, conferindo o nível comprado e `tem()`. Hoje ela só conhece a Quantum Board e sai na primeira linha se essa não foi comprada ou já está equipada: refaça para conferir cada arma por si e devolver `true` se equipou alguma, porque `_voltar_da_loja()` usa a resposta. Essa função roda ao começar a partida e ao voltar da loja aberta na pausa. Some a arma também em `_pegar_tudo()`.
5. **Não** ponha em `por_achar`. As cartas de evolução aparecem sozinhas, porque ela está em `armas`.
6. O que a loja melhora vem de `jogo.progresso.nivel("<chave>")`, como em `dano_da_loja()`.
7. Clima, combos, testes e `REGRAS.md` como na arma nova, menos o total de armas da rua.

### Arma principal de uma pessoa (siga `bingo.gd`)
Como a arma nova das cartas, mas **fora** de `por_achar`: ela entra em `Predio.TURMA` e `reiniciar()` a equipa no lugar do Estilingue. Não soma no total de armas da rua. A melhoria `ferramenta` do prédio sorteia uma de `por_achar` para começar junto.

## Cuidados

- **`jogo` é nulo fora da partida.** As cartas criam a arma com `tipo.new()`, leem os textos e a apagam. `_init()`, `nome()`, `icone()`, `apresentacao()`, `bonus_maximo()`, `maximo()` e `malha_item()` não podem usar `jogo`.
- **Nó criado em `var` precisa de `add_child()` já no `_init()`.** Se ficar para `equipar()`, cada carta sorteada deixa um nó perdido na memória.
- **`NIVEIS` e `maximo()` são independentes.** Com outro número de linhas, sem refazer `maximo()`, o bônus máximo e a fusão chegam no nível errado.
- **Leia `NIVEIS[nivel]` a cada uso.** Os testes mudam `nivel` direto. Quem guarda algo por nível (Isqueiro, Folha) só se atualiza por `evoluir()` ou `definir_nivel()`.
- **`ganhos()` divide pelo valor do nível anterior** e lê todas as chaves nos dois níveis: nada de zero nem de chave faltando.
- **Só existe uma lâmina de Folha na horda.** `horda.limpar()` não a apaga; quem apaga é `desequipar()`. Na fusão, as partes são desequipadas antes de a nova entrar: na ordem contrária, a nova ficaria sem corte.
- **Limites da Folha:** o C++ guarda 8 pontas (`MAX_PONTAS`) e o talo gasta uma, então 7 é o máximo. Cada número de pontas precisa de uma entrada em `ANGULOS`. Mais folhas pedem `MAXIMO_DE_FOLHAS` e, acima de 4, `MAX_FOLHAS` no C++.
- **`jogo.tem(Folha)` é verdadeiro com qualquer fusão da Folha,** porque elas a estendem. Para a original, compare `get_script()`, como em `_conferir_fusoes()`.
- **Isqueiro e Bastão atacam para onde o personagem olha,** e quem o vira é o andar ou a mira do Estilingue. Das outras, a maioria mira sozinha no mais próximo. Exceções: a Trepadeira sorteia o alvo; o Vaso planta onde o personagem está, e as Sementes caem em volta dele (depois de plantados, os dois miram sozinhos); a Folha e as fusões dela só giram; o Estilingue segue a mira do jogador sem o tiro automático.
- **A ordem das armas é a de chegada.** Não conte com uma avançar antes da outra.
- **Direção tem de ter tamanho 1** em `golpear_cone()`, `molhar()` e `empurrar()`. Com o alvo em cima do centro, `direction_to()` dá zero: confira a distância antes, como em `Tesoura._abrir()`. `atirar()` normaliza e ignora direção zero.
- **Limites silenciosos:** 256 tiros no ar para todas as armas (`MAX_TIROS`); o excedente some. Reserva cheia também não solta nada nem avisa. Somem do mesmo jeito: golpes além de 64 entre duas leituras de `tirar_golpes()` (o dano entra, o número na tela e a contagem do teste não), partículas além de 90 por quadro, ondas e leques além de 24 ao mesmo tempo (o mais antigo é reaproveitado) e sons pedidos antes do fim do descanso da `Sons.TABELA`.
- **Reserva pelo último nível:** Vaso e Dichavador criam `NIVEIS[-1]` peças. O último nível tem de ser o que mais solta.
- **Procurar alvo custa a horda inteira.** `mais_proximo()` e `posicoes()` percorrem todos os inimigos. Peça que procura sozinha deve esperar entre buscas (`ESPERA_PROCURA`, `ENTRE_BUSCAS`).
- **Cadência curta soma a sobra** (`_golpe += ENTRE_GOLPES`) em vez de atribuir; senão o dano muda com o FPS.
- **Tiro `FOGO` explode nuvem do Cachimbo e é gasto nela,** venha de que arma vier.
- **Mudar `Cachimbo.Nuvem` mexe no Pólen.** Mudar os desenhos de Bastão, Regador, Quantum Board ou Dichavador mexe em quem os reaproveita (veja a tabela).
- **Tipo novo de tiro** pede `TipoTiro` e `TIPOS_TIRO` no C++, a constante e a malha, na mesma ordem, em `_criar_horda()`, e recompilar.

## Testes

Só uma parte: `teste_parte.gd -- combos` (comando no [AGENTS.md](../AGENTS.md)); `armas` roda todas.

Em `testes/teste_jogo.gd`:
- `_testar_melhorias()`: toda carta melhora algo, e as 17 armas ferem no nível máximo.
- `_testar_novidades()` e `_icones_diferentes()`: ícones, Isqueiro e fusão em chamas.
- `_testar_dichavador()`, `_testar_tesoura()`, `_testar_novas_armas()` (Quantum Board, Bandeja, Pólen).
- `_testar_poderes_e_fusoes()`: Trituradora e Bastão em brasa. `_testar_animacoes()`: batida do Bastão.
- `_testar_jardinagem()`: armas de planta, combos delas e ritmo na chuva.
- `_testar_eventos_novos()`: toda arma tem um clima, e a carta mostra qual; o dano do Ventilador por nível; Regador e Gambiarra.
- `_testar_armas_e_itens()`: combos do Cachimbo, Ventilador e todas as armas juntas.
- `_testar_novos_inimigos()`: a Boca Seca murcha as plantas. `_testar_controles()`, `_testar_cartas()` e `_testar_horda()`: Estilingue, Folha e cartas.
- Regras da horda sem o Godot: `native/testes/teste_nucleo.cpp`.
