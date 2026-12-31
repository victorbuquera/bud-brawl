# Tela e som

A tela é tudo o que é 2D por cima da partida: placar, armas, poderes, avisos, cartas, pausa, fim, vida e números de dano. O som reúne efeitos, passos, música, chuva, vento, rodas do skate e o menu de volume. Quase nada vem de cena pronta: interface e sons são montados por código, a partir de `principal.gd`. A cidade tem a própria tela em `passeio.gd`, com as mesmas peças; a loja está em `loja-e-estufa.md`.

## Arquivos

| Arquivo | O que faz | Quem cria ou chama |
|---|---|---|
| `tela.gd` | Classe `Tela`: tema, placar, cartas, fim, pausa, painel de teste. Cria `Marcas` e `Loja`. Tem os ajudantes `caixa()`, `_texto()`, `_botao()`, `_imagem()`, `_solta()` | `Principal.tela` |
| `marcas.gd` | O que se desenha preso ao mundo: vida em cima do Bud, números de dano, ouro ganho, seta da entrega | `Tela.marcas`; `Principal` atualiza a cada quadro |
| `casa.gd` | Quadradinho com ícone e uma bolinha por nível; com `falta`, a silhueta tracejada do que está no plano do Bolador | `Tela` (armas e cartas) e `Loja` |
| `botao_esquiva.gd` | Botão redondo com anel de recarga; só desenha, não recebe toque | `Tela`, `Passeio`, `Cesta` |
| `menu_som.gd` | Volume de música, efeitos e passos, e o liga e desliga | `Principal.menu_som` |
| `titulo.gd` | Tela de título: logo (`icones/logo.svg`), Bud e Caramelo na frente da loja, fumaça e os botões Jogar, Opções e Jogos salvos | `Principal.na_abertura`, só até apertar Jogar |
| `medidor.gd` | Média de FPS e do 1% pior, em janela fixa | `Principal.medidor`; aparece no modo teste |
| `sons.gd` | Classe `Sons`: `TABELA`, `tocar()`, canais e opções de volume | `Principal.sons` |
| `musica.gd` | Duas faixas juntas: calma sempre, tensa por cima no aperto | `Principal.musica` |
| `cancao.gd` | Música da gangorra: quatro faixas que entram com o embalo, abafa no erro e puxa a pista de notas para o que se ouve | `Ritmo.cancao` |
| `rolagem.gd` | Roda do skate: um som contínuo por chão | `Passeio.rolagem` |
| `chuvarada.gd` | Chuva: chiado, pancada e gotas | `Clima.chuvarada` |
| `ventania.gd` | Vento contínuo com rajadas sorteadas | `Clima.ventania` |
| `sons/gerar.py` | Gera os efeitos por conta matemática | À mão |
| `sons/misturar.gd` | Troca alguns por gravações de um pacote externo | À mão |
| `sons/musica.py` | Gera `musica_calma.wav` e `musica_tensa.wav` | À mão |
| `sons/musica.py gangorra` | Gera as quatro faixas `gangorra_*.wav` | À mão |
| `icones/*.svg` e `.svg.import` | Ícones e como o Godot os converte | `preload` nos scripts |

O violão do piquenique tem tocador próprio em `piquenique.gd`.

## Como funciona

### Montagem e camadas

`Tela` é um `CanvasLayer`. `_ready()` monta, de trás para a frente: `marcas`, `_margem` (a coluna do jogo), `_escolha` (cartas), `_fim`, `_pausa` e `loja`. O que é adicionado depois fica na frente: por isso a loja cobre a pausa. `Passeio` tem outra camada, criada depois, `MenuSom` usa `layer = 20`, e `MenuSaves`, `layer = 21`, acima de tudo.

A coluna de `_margem`, de cima para baixo: experiência, topo (ouro, abates, relógio, botões), `_armas`, `_poderes`, chefe, aviso, espaço livre, `esquiva`, painel de teste.

### Tela de título

`Principal._ready()` monta tudo e chama `abrir_titulo()`. Enquanto `na_abertura` existe, `_process()` só anima o título: o relógio da partida não anda e `pausar()` não vale. Jogar chama `_sair_do_titulo()` e depois `_comecar()`: jogo novo cai na partida, quem já jogou vai para a loja. Testes, robô e `--medir` não passam por ela, e trocar de jogo salvo também vai direto. O letreiro da fachada fica escondido ali, para não brigar com o logo.

### Sinais

A `Tela` não decide nada: emite sinais que `Principal._ready()` liga.

| Sinal | Vai para |
|---|---|
| `pausa_pedida`, `volta_pedida`, `encerrar_pedido` | `pausar()`, `continuar()`, `encerrar()` |
| `evolucao_escolhida(i)` | `escolher()` |
| `troca_pedida` | `trocar_cartas()` |
| `recomeco_pedido` | `recomecar()` |
| `loja_pedida`, `loja_na_pausa_pedida` | `tela.loja.abrir()`, `_abrir_loja_na_pausa()` |
| `som_pedido` (da tela e da loja) | `abrir_menu_som()` |
| `teste_pedido`, `quantidade_pedida`, `nivel_pedido`, `medicao_pedida` | Modo teste. O botão "Teste" só aparece rodando pelo Godot ou em versão de teste (`OS.is_debug_build()`) |

`abrir_menu_som()` pausa a partida e lembra que foi ele, em `_pausou_pelo_som`; `MenuSom.fechou` só continua o jogo nesse caso.

### A cada quadro da partida

1. `Principal._process()` ajusta `musica.baixinho`, inclusive com o jogo parado.
2. `tela.esquiva.parte` recebe a recarga, e `controle.area_esquiva` recebe o retângulo do botão.
3. `marcas.golpear()` recebe os golpes da horda; `musica.tensa` é decidida.
4. `marcas.atualizar()` recebe câmera, posição, vida e alvo da entrega.
5. `_atualizar_textos()` apaga aviso vencido e, cinco vezes por segundo, chama `placar()`, `mostrar_armas()`, `mostrar_poderes()` e `numeros()`.

Com cartas, pausa, loja ou fim, `Principal._process()` sai antes disso e a tela fica como estava. Os nós de som continuam rodando.

A carta (`_cartao()`) tem a cor do tipo (`_cor_da_carta()`: ouro para arma nova e nível máximo, verde para melhoria, azul para bônus), uma frase só (`_frase_da_carta()`), os ganhos em fichas (`_ficha_de_ganho()`) e, no pé, clima, combo e fusão em ícones (`_pe_da_carta()`). Deitado, ela usa `LARGURA_DEITADO`.

`reiniciar()` limpa `marcas`, esconde a barra do chefe e fecha cartas e fim. Volumes e mudo não são da partida: ficam em `user://opcoes.cfg`, gravados por `Sons.guardar_opcoes()`.

### Como um efeito toca

`sons.tocar(nome, tom, ganho)` procura `nome` em `TABELA`: volume em dB, descanso mínimo em milissegundos e variação de tom. Dentro do descanso, o pedido é ignorado. Todos saem de um tocador polifônico só; nomes que começam com `pisada_` vão para outro, com volume próprio. `croc()` sorteia entre três sons e `gema()` sobe uma escala.

Canais: `Sons.canal(nome)` cria o canal na primeira vez. São `Musica`, `Efeitos` e `Passos`, mais dois com filtro próprio: `Vento`, que desemboca em `Efeitos`, e o da gangorra (`cancao.gd`), que desemboca em `Musica`. O mudo age no canal principal, então vale para tudo.

### Sons contínuos

`Rolagem`, `Chuvarada` e `Ventania` funcionam por pedido: quem quer o som chama `rolar()`, `chover()` ou `soprar()` a cada quadro. Parou de pedir, o som some aos poucos sozinho. Não há função de parar.

A repetição é ligada no código (`loop_mode` e `loop_end`), sobre uma cópia do som, e não no `.import`.

## Para mudar ou criar

### Som novo (modelo: `latido`)
1. `sons/gerar.py`: entrada em `SONS` com os blocos `tom()`, `ruido()`, `juntar()`, `notas()`, `croc()`. O volume final é igualado sozinho.
2. Gere **só ele**: `py -3 -I sons/gerar.py latido`. Sem nome, o script refaz todos (veja Cuidados).
3. Importe: `Godot --headless --path . --import`. O `.wav.import` padrão serve. Guarde o `.wav` e o `.import` no git.
4. `sons.gd`: linha em `TABELA` com o mesmo nome do arquivo. `Sons._ready()` carrega sozinho.
5. Toque: `jogo.sons.tocar("latido")`. Na loja, `mexeu.emit("...")`; no cuidado, `som.emit("...")`; nas conversas da cidade, o campo `som`.
6. Teste: `jogo.sons.tocados` conta por nome, mesmo no mudo. Limpe com `.clear()` antes.

**Som contínuo:** gere com `emendar()` ou `rolar()`, não ponha em `TABELA`, crie um `AudioStreamPlayer` com `bus = Sons.canal("Efeitos")` e copie o preparo de `chuvarada.gd`.

**Chão novo:** o nome sai de `Bairro.chao_em()` ou `passo_em()`. Precisa de `pisada_<nome>` em `TABELA` e, se o skate passa ali, de `rolar_<nome>.wav` e da chave em `Rolagem.VOLUME`.

**Música:** mude `sons/musica.py`, que gera as duas faixas. Elas precisam ter a mesma duração (`TOTAL`), porque tocam sincronizadas.

**Música da gangorra:** `gangorra()` em `sons/musica.py`. O andamento (90), a contagem, os 12 compassos e os acordes têm de bater com `COMPASSO`, `CONTAGEM`, `MUSICA` e `ACORDES` de `ritmo.gd`. Enquanto ela toca, `musica.calada` some com a música do jogo.

### Ícone novo (modelo: `folha.svg`)
1. `icones/<nome>.svg` com `width`, `height` e `viewBox` de 128. Contorno `#21182f`, formas grandes, sem texto.
2. Importe uma vez: `Godot --headless --path . --import`. Isso cria o `<nome>.svg.import`.
3. No `.import`, troque `mipmaps/generate=false` por `mipmaps/generate=true`. É a diferença para o padrão: sem ela, o ícone fica serrilhado quando aparece pequeno. Não copie o `.import` de outro ícone, por causa do `uid` e dos caminhos.
4. Importe de novo.
5. Use `preload("res://icones/<nome>.svg")`. Para mostrar, `Tela._imagem(textura, lado)`, que já liga o filtro certo.
6. Guarde o `.svg` e o `.import` no git.

### Aviso na tela (modelo: Boca Seca, em `especiais.gd`)
1. Na partida: `jogo.avisar(texto, segundos, icone, cor)`. Cores prontas: `Tela.PERIGO`, `Tela.OURO`, `Tela.AZUL`, `Tela.VERDE`. Quebre a linha com `\n`: o texto não quebra sozinho.
2. Na cidade: `passeio.avisar(texto, icone, segundos)`. A ordem é outra, e o aviso da partida fica escondido lá.
3. Só existe um aviso por vez: o novo apaga o anterior.
4. Não chame `tela.avisar()` direto: ela não tem prazo. Quem apaga é `Principal._atualizar_textos()`, por `_aviso_ate`.

### Botão novo no topo (modelo: `_botao_pausa`)
1. `tela.gd`: um `signal`, a variável do botão e a montagem em `_montar_topo()`. Chame `_botao(b, texto)` **antes** de definir `custom_minimum_size`, porque ela escreve um tamanho.
2. No `pressed`, só emita o sinal. Ligue-o em `Principal._ready()`.
3. Atalho de teclado: `Tela._unhandled_key_input()`, respeitando a ordem loja, pausa, fim, cartas.
4. Confira em pé (540 x 960) e deitado (1280 x 720).

Botão para usar **enquanto se anda** no celular não pode ser `Button`, que só responde ao primeiro dedo. Use `BotaoEsquiva` com `icone` e `legenda`, e um retângulo lido por `Controle`, como `area_skate`.

### Painel novo que cobre o jogo (modelo: `_pausa`)
1. Um `ColorRect` e um `_montar_...()` que chama `_cobrir(fundo)`: ele aplica o tema, escurece, esconde e devolve o centro onde pôr o quadro.
2. Chame a montagem em `Tela._ready()`, antes da loja se ela deve cobrir o painel.
3. O jogo não para sozinho: crie o estado em `Principal` e saia cedo em `_process()`. Chame `controle.soltar()` ao abrir e ao fechar.
4. Trate Esc em `_unhandled_key_input()` e o botão voltar do Android em `Principal._notification()`.
5. Se pode aparecer com o dedo na tela, espere um instante antes de aceitar toque, como `_aceita_recomeco_em`.
6. Feche em `reiniciar()`, como `fechar_fim()`.

### Indicador de poder (modelo: sede, `boca_seca.svg`)
1. Guarde os segundos que restam numa variável de quem manda no poder (`especiais.sede`). Diminua a cada quadro e zere em `limpar()` ou em `reiniciar()`.
2. `Principal._atualizar_textos()`: acrescente `preload("res://icones/<nome>.svg"): <segundos>` ao dicionário `poderes`. Valor zero esconde.
3. O ícone é a chave: dois poderes com o mesmo ícone viram um só. O clima usa `clima.icone()`, e o desafio usa `bau.svg`.
4. Teste como em `_testar_poderes_e_fusoes()`: zere `_proximo_texto`, chame `_atualizar_textos()` e conte os filhos de `tela._poderes`. O número esperado ali é fixo.

## Cuidados

- **`gerar.py` sem nome apaga gravações.** `bastao`, `pancada`, `acerto`, `tesoura`, `plantar`, `agua` e `triturar` estão nele, mas `misturar.gd` grava outra versão por cima. `porta` e `caixa` só existem em `misturar.gd`, que pede os `.ogg` do pacote "100 CC0 SFX".
- **O sorteio de `gerar.py` tem semente fixa, mas é um só para o arquivo.** Gerar um som sozinho ou junto com todos dá ruídos diferentes.
- **Som fora de `TABELA` derruba quem chamou.** O teste só acha `sons.tocar("nome")` escrito por extenso. Nome montado, escolhido por `if` ou passado por sinal não é conferido.
- **Ícone sem importar impede o script de carregar,** porque `preload` é resolvido na compilação. Classe nova também precisa de `--import` antes dos testes.
- **`mostrar_armas()` e `mostrar_poderes()` só redesenham quando um texto-resumo muda.** Informação nova na casa ou na ficha precisa entrar em `agora`, senão nunca aparece.
- **Contêiner por cima do jogo rouba o toque.** Passe todo `Control` da coluna por `_solta()`; só os botões devem parar o toque.
- **Os botões não aceitam foco.** `_botao()` desliga; um `Button` sem isso captura espaço e Enter, que são do jogo.
- **`Casa` conta do zero:** `nivel` e `maximo` são a última posição, não a quantidade. A `Loja` passa os dois com menos um.
- **`Marcas` agrupa o desenho de propósito:** todos os contornos, depois todos os números. Alternar os dois multiplica os desenhos por quadro. O mesmo vale para `bolinha.svg` em `Casa`.
- **O dano mostrado é multiplicado por `Marcas.ESCALA_DANO`.** Não é o número do `REGRAS.md`.
- **`_ajustar_margens()` cuida da área segura do celular.** Tela nova fora de `_margem` precisa copiar o topo, como `Passeio` e `Loja.folga_do_topo()`.
- **`MenuSom._input()` engole todas as teclas enquanto está aberto.**

## Testes

Só uma parte: `teste_parte.gd -- sons` (comando no [AGENTS.md](../AGENTS.md)); `tela-e-som` roda todas.

- `_testar_sons()`: todo som da tabela carrega, descanso, pico, menu, canais separados e chuva.
- `_testar_vento()`, `_testar_chao()` e `_testar_latido()`: vento, passos, rodas e latido.
- `_testar_jardinagem()`: música no aperto e arma em alta. `_testar_poderes_e_fusoes()`: fichas de poder.
- `_testar_pausa()`: Esc, encerrar em dois toques, sair do jogo e botão voltar.
- `_testar_ouro_visivel()`: ouro somado em cima do Bud. `_testar_novidades()`: números de dano, barra do chefe e ícone próprio de 16 armas.
- `_testar_melhorias()`: cartas cheias cabem na tela. `_testar_cartas()`: escolha das cartas. `_testar_troca()`: o botão de trocar. `_testar_horda()`: modo teste.
- As fotos vão para `user://capturas`. Nenhum teste julga se um som é agradável: isso pede ouvir.
