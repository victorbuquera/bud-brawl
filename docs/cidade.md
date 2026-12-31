# Cidade (o passeio)

A cidade é o que se faz entre as partidas: o Bud anda sem horda, conversa com vizinhos, pesca, joga basquete, anda de skate e volta para o dispensário. Só roda quando `Principal.passeando` é verdadeiro. Usa o mesmo mundo da partida (jogador, câmera, `horda`, `clima`), mas troca as praças da partida pelo `Bairro`.

## Arquivos

Tudo em `scripts/`.

| Arquivo | O que faz | Quem cria ou chama |
|---|---|---|
| `passeio.gd` | Centro da parte: vizinhos, conversas, botões, avisos, setas e a ordem de tudo a cada quadro | `Principal` cria; `_passear()` chama `avancar()` |
| `bairro.gd` | As 20 quadras, a rua a mais ao sul, `obstaculos`, `bancos`, luz dos postes, tipo de chão | `Passeio._montar_bairro()`, só no primeiro passeio |
| `pecas.gd` | Base de `Bairro`: junta modelos e desenhos em poucas malhas e guarda o que bloqueia | `Bairro` herda; `Mapa` usa duas (`_fixas` e `partida`) |
| `mapinha.gd` | Minimapa e mapa inteiro, sobre uma foto do cenário | `Passeio` (`_mini` e `_grande`) |
| `bar.gd` | Bar do Arlindo: telhado que fica transparente, mesas para sentar, conversas, café e pastel, e o temporal (abrigo, peças caídas, baldes) | `Passeio._montar_tela()` (`bar`) |
| `equipe_do_bar.gd` | Beto, o barman, e Rose, a garçonete: o que fazem parados, por onde andam e a entrega do pedido | `Bar` (`equipe`) |
| `lida.gd` | O trabalho em pé do Beto e da Rose: passar o pano, mexer nas garrafas e pôr o pedido na mesa. As pernas seguem a animação de parado e as mãos vão até o alvo | `EquipeDoBar` |
| `vizinho.gd` | Morador com conversa; `vestir()` repinta qualquer modelo de pessoa. Em `_pintar()`, `roupa` cobre a pele por osso; hoje só o Seda usa, por `Predio.TURMA` | `Passeio._ready()`; `vestir()` também nos figurantes |
| `amigos.gd` | Seu Tonho, Lila, Jurema e Tião (morador): assuntos, missões em sequência e segredos | `Passeio` e `Progresso` (`cidade.amigos`) |
| `moradores.gd` | Ficha dos seis moradores combinados (rotina, gostos, relações e aparência); rotina pela hora (`PONTOS`) e uma fala cada um | `Passeio._seguir_rotina()` |
| `caminhada.gd` | Quem muda de lugar quando a hora vira vai andando, desviando das coisas. A pé (`Vizinho.caminhando`), só ela vira o corpo; mudou `PASSO`, a animação acompanha por `Vizinho.PASSADA` | `Passeio._seguir_rotina(true)` |
| `figurante.gd` | Base de quem se mexe sozinho: percurso, freio, sombra (`Luz.projetar()`), braços e pernas dobrados por código | Herdada por `cachorro.gd`, `ciclista.gd`, `sorveteiro.gd`, `viatura.gd`, `bola.gd` e `fumante.gd` |
| `cachorro.gd` | Segue o Bud, corre atrás da bola, cava a semente rara, late para a polícia | `_montar_bairro()`, `figurantes[0]` |
| `ciclista.gd` | Dá voltas nas ruas do meio; desenha também as bicicletas paradas | `figurantes[1]` |
| `sorveteiro.gd` | Roda o chafariz; perto dele se compra picolé | `figurantes[2]` |
| `viatura.gd` | Ronda da polícia por uma rua de `RUAS` e a blitz (sinal `parou`) | `figurantes[3]` |
| `bola.gd` | Bola do campinho (sinal `gol`) e a de basquete solta | `_montar_bairro()`: `bola` e `quicada` |
| `fumante.gd` | Uma pessoa sentada do piquenique | `Passeio._chamar_a_turma()`, lista `turma` |
| `piquenique.gd` | Conversas da turma e eventos (violão, risada, formigas) | `_chamar_a_turma()` |
| `banquinho.gd` | Sentar no banco, bolar, acender, fumar e passar o tempo (a bolada dura `BOLA`; o desenho fica em `boneco.gd`) | `Passeio._montar_tela()` |
| `visita.gd` | O sorteio do banco: vizinho que chega, pede para salvar, comenta a flor, conta segredo e ganha coração; falas em `GENTE` | `Banquinho` |
| `disco_voador.gd` | Easter egg: no 5º baseado seguido (`SEGUIDOS`), sem levantar, escurece e passa um disco de coxinha | `Banquinho` |
| `parquinho.gd` | Escorregador, balanço, gangorra e amarelinha: as partes que se mexem, as brincadeiras e o salto que chama o Mestre | `Passeio._montar_tela()`; as malhas em `_montar_bairro()` |
| `ritmo.gd` | Pista de notas: o jogo de ritmo da gangorra e a hora do impulso no balanço | `Parquinho.montar()`; as notas são `MUSICA` e `ACORDES`; o som é `Ritmo.cancao`, de `cancao.gd` |
| `mestre.gd` | Mestre da Brisa: figura, símbolo da Ordem (`simbolo()`), falas e cena. Guarda em `cidade.ordem` | `Parquinho.montar()`; a hora dele é de `Parquinho._encontrar_o_mestre()` |
| `oculos.gd` | Óculos escuros: estilos, desenho no rosto e o olho no alto da tela | `Passeio._montar_tela()` (`_olho`); `desenhar()` em `Boneco.por_oculos()` |
| `highphone.gd` | O Highphone, celular do Bud: aparelho, tela inicial, Missões, Coleção, Mensagens, Personalizar e Bolador. Guarda em `cidade.celular` | `Passeio._montar_celular()` (`celular`) |
| `bolador.gd` | Planejador de builds: poderes, combos do plano, peso no sorteio das cartas e o texto de cada combo | `Highphone` (`_montar_bolador()`, `_montar_ficha()`), `Progresso.planejar()` e `Principal` |
| `pescaria.gd` | Minigame da pesca, o ímã do Tião (`METAIS`, `de_ima`) e as tabelas de peixes, varas e iscas | `_montar_tela()` |
| `cesta.gd` | Minigame do basquete | `_montar_tela()` |
| `skate.gd` | Peças, preços e desenho do skate | `Jogador.skate` |
| `pista.gd` | Física do skate: rampas, corrimão, ollie e manobras | `Passeio.comecar()` cria e põe em `Jogador.pista` |

Também participam: `principal.gd` (`passear()`, `voltar_do_passeio()`, `_passear()`, `_andar()`), `progresso.gd` (dicionário `cidade` e regras), `clima.gd` (`passear()`), `controle.gd` (botões e gesto), `jogador.gd` e `boneco.gd` (corpo no skate, no banco e guardando o estilingue), `rolagem.gd` (som das rodas), `nevoa.gd` (fumaça). `peixario.gd` e `aquario.gd` mostram os peixes.

## Como funciona

**Entrar e sair**
1. O botão "Passear" da loja emite `passeio_pedido` e o `Principal` chama `passear()`: `reiniciar()`, recolhe as armas, zera o alvo da horda, liga `passeando`, esconde a tela da partida e chama `Passeio.comecar()`.
2. O botão aparece depois da primeira partida (`Progresso.ja_saiu()`).
3. `comecar()` chama `Progresso.visitar()` (sorteia pedido, troca, larica e ronda que faltarem), monta o bairro se for a primeira vez, esconde `mapa.partida`, troca os obstáculos da `horda` pelos do bairro, aumenta `limite_sul` e põe o Bud em `CHEGADA`.
4. `voltar_do_passeio()` ou `reiniciar()` levam a `terminar()`, que desfaz tudo isso. O que `comecar()` mudar fora de `Passeio` precisa voltar em `terminar()`.

**Cada quadro**, em `Principal._passear(dt)`:
1. Se `ocupado()`, solta o controle e só anima o Bud. Senão, `_andar()`: controle, manobra ou dash, `jogador.avancar()`, `horda.afastar()` para tirá-lo das paredes. No basquete (`na_cesta()`) ele anda, sem dash, dentro de `Cesta.CHAO`.
2. `horda.avancar()` e `fagulhas.avancar()`.
3. `passeio.avancar()`, nesta ordem: bairro, aviso, banco, parquinho, olho vermelho, clima, skate, som do chão, pesca, basquete, fumaça, câmera, figurantes, piquenique, bolas; por fim calcula o que está perto e quais botões aparecem.
4. A câmera usa `passeio.desvio` e `passeio.zoom`.

Quase nada aqui tem `_process()`: quem não é chamado por `avancar()` fica parado. Exceções: `Rolagem` e os sons de chuva e vento.

**Com quem falar.** Com várias pessoas ao alcance, `Passeio._escolher_com_quem_falar()` pega a mais perto, contando a favor quem está na frente do Bud (`PESO_DA_FRENTE`), e pinta o nome dela de verde. `_testar_bar()` confere isso e os passos do Beto.

**Botões.** `_acao` (tecla E) serve para tudo o que fica perto. A prioridade é pessoa, lanche, lago, quadra, brinquedo, porta, repetida no texto (`avancar()`) e em `agir()`. `_assento` (F) e `_passar` (T) são do banco. No parquinho, `_acao` e `_assento` viram os dois botões do brinquedo, com o texto de `Parquinho.botoes()`; durante a música da gangorra os dois somem e quem lê tecla e dedo é o `Ritmo`. Na amarelinha, a casa da pedra não conta: `_proxima()` diz onde ele cai, `_marcar_a_proxima()` põe a moldura ali, por cima do Bud, e `Cachorro.assistir()` deixa o Caramelo de lado. Skate (Q), guardar o estilingue (R) e dash são `BotaoEsquiva`: só desenho; quem lê o toque é o `Controle`, pelas `area_*`, para funcionar com o outro dedo andando.

**Highphone.** O botão no alto, à esquerda, ou a tecla C chama `abrir_celular()` (o relógio, `Clima.relogio()`, fica na borda de baixo do minimapa; as marcas sobem `Mapinha.RELOGIO`); aberto, conta em `ocupado()`. Esc e o botão de voltar chamam `Highphone.voltar()`, que sobe um nível por vez. Mensagem é a missão seguinte de um `Amigos.GENTE` que já fez a primeira (`Progresso.mensagem_nova()`), com a mesma fala da conversa; aceitar por ali é o mesmo que aceitar ao vivo, e a entrega continua pessoal. Dois segundos depois de chegar na cidade, `_cuidar_do_celular()` toca o toque escolhido se houver mensagem por ler. A quarta missão de cada vizinho traz `toque` no prêmio (`Amigos.GENTE`), a posição em `TOQUES`: `Progresso._liberar_toque()` abre o item e a tela Personalizar mostra de quem ele vem.

**Conversas.** `falar(quem)` guarda `falando` e chama `_mostrar()`, que desenha o dicionário de `_assunto(quem)`. O botão do negócio chama `_fechar_negocio()`: executa `acao`, toca `som`, comemora e redesenha. De `TURMA` para cima, `quem` é alguém do piquenique e o assunto vem de `Piquenique.assunto()`. Chaves do dicionário:
- `fala`: obrigatória.
- `ganha`: `[ícone, valor]`; `da`: `[ícone, quantidade]`, que só aparece junto de `ganha` e exige `tem` e `pode`.
- `acao`, `botao`, `pode` e `som` vêm juntas; `falta` é o texto do botão apagado (sem ela, "Falta flor").
- `itens`: lista de vendas, cada uma com `icone`, `titulo`, `texto`, `preco`, `botao` (vazio mostra o preço), `pode`, `acao` e `som` opcional.

**Quadras.** `NOMES`, `CHAOS` e a lista `lugares` de `Bairro._init()` andam juntas. O índice conta de norte a sul e depois de oeste a leste, cinco por coluna; `Bairro.meio_da_quadra(n)` dá o centro. `chao_em()` escolhe o som das rodas e `passo_em()` o dos pés.

**Dash e skate.** `Jogador.esquivar()` começa a arrancada (parado e fora da pista, é um pulo no lugar, na partida e na cidade); `Pista.ollie()` a transforma em manobra se a pista estiver no comando; senão `Passeio.saltar()` procura um lugar livre do outro lado e chama `Jogador.pular()`. O gesto (tranco de um segundo dedo ou do botão esquerdo; o primeiro dedo só guia) só é lido em cima do skate, vai para `Pista.manobrar()` e vale em qualquer rua. A pista comanda dentro de `Pista.AREA`, no ar e no corrimão; a pé, rampa é parede. Do bowl, de skate, sai-se pela boca, ao sul, ou pulando o lábio com o dash (`Pista._no_dash`). A manobra por gesto que passaria do lábio vira o voo da borda, que sobe reto, gira e desce de volta (`Pista._voltar_do_labio()`). A pose da prancha e do corpo fica em `Jogador._posar_no_skate()`; pernas e braços, em `Boneco._andar_de_skate()`.

**Bar e temporal.** `Clima.passear()` arma o temporal (`temporal`, `CHANCE_DE_TEMPORAL`) e `Bar.avancar()` percebe a virada: chama `Passeio._seguir_rotina()`, que no fim chama `Bar.abrigar()`. Mesas, cadeiras e esteios são medidas do `Bar` que o `bairro.gd` desenha. Conversa nova entra em `Bar.CONVERSAS`; só toca se todos que falam estão no bar. Para ver o temporal na hora: `jogo.clima.armar_temporal(Clima.Tipo.VENTANIA)`.

**Sorteio do banco.** A cada fumada acesa, `Visita.sortear()` (chance `CHANCE`) traz alguém de `GENTE` sem repetir antes de todos. "Salvar" conta em `cidade.salvos` (os corações) e a fala sobre a flor muda pelas estrelas da melhor flor guardada (`qualidade()`), sem gastar nada. Vizinho novo entra em `GENTE` e em `_pessoa()`. O banco leva os dois: o Bud chega pro lado (`CHEGA_PRA_LA`, lido pelo `Banquinho` em `aperto()`) e o vizinho senta em `AO_LADO` do meio.

**Olho vermelho.** `cidade.olho` vai de 0 a 1: `Banquinho` sobe com `Progresso.avermelhar()` e `Passeio._cuidar_do_olho()` baixa, mostra no rosto (`Boneco.avermelhar()`) e diz à `Viatura` o quanto ela desconfia (`alcance()`). A taxa é `Progresso.taxa_da_blitz()`. De óculos, `desconfianca()` é zero.

**Tempo.** `Clima.passear()` cuida da hora (`hora`, `parte()`) e do tempo, sem moedas e sem efeito na horda. A hora continua de um passeio para o outro enquanto o jogo está aberto, mas não é gravada. O tempo recomeça a cada passeio, e o primeiro quadro já sorteia chuva, vento ou sol.

**Onde fica o estado**
- `Progresso.cidade`: tudo o que é gravado (pedidos, skate, peixes, lanches, prêmios já recebidos).
- `Progresso.fechar_partida()`: libera de novo o que é "uma vez por partida jogada". Entrar e sair da cidade não libera nada.
- `Passeio.comecar()`: zera gols, bolas, cachorro, viatura, eventos, minigames e skate montado. Ciclista e sorveteiro continuam de onde estavam.

## Para mudar ou criar

**Vizinho novo com conversa** (exemplo: Ralado)
1. `progresso.gd`: chaves novas em `cidade` e as funções da regra: um `pode_...()` e uma ação que devolve `bool` e chama `gravar()`. Se o assunto se renova, limpe em `fechar_partida()` e sorteie em `visitar()`. Valide a leitura em `_ler()`.
2. `passeio.gd`: no fim de `enum Quem`, de `LUGARES` e da lista de `_ready()`, na mesma ordem, e some 1 em `AMIGOS`, que é onde a lista passa para `Amigos.GENTE`. O construtor é `Vizinho.new(nome, ícone, modelo, cores)`. `_barraca()` é opcional e fica atrás do dono.
3. `tem_novidade()` e `_assunto()`: um ramo do `match` para ele. Sem ramo, ele responde como o Caio, que é o caso final das duas funções.
4. Nome no mapa e espaço livre na quadra: `bairro.gd`. Seta, minimapa e bloqueio saem sozinhos da lista. A seta na beira da tela é uma só, a do vizinho mais perto com `tem_novidade()`; no minimapa, quem está fora do pedaço só aparece com novidade.
5. Ícone SVG novo precisa de `mipmaps/generate=true` no `.import`.
6. Teste em `_testar_passeio()` ou numa função como `_testar_skate_shop()`; o caminho livre até `LUGARES` já é conferido.

**Amigo novo com missões e segredos** (exemplo: Seu Tonho, em `scripts/amigos.gd`)
1. Um item no fim de `Amigos.GENTE`: chave, nome, ícone, lugar, modelo, cores, `papos`, `missoes` e `segredos`. O resto (vizinho, mapa, corações, painel, gravação) sai da lista. Os amigos vão de `Passeio.AMIGOS` (4) até antes de `TURMA` (10): cabem 6.
2. Enfeite da cabeça em `Amigos.enfeite()`; o que se procura na rua, em `Amigos.achado()`.
3. Tipo de missão novo: uma chamada de `passeio.anotar("tipo")` onde a coisa acontece. Se for na partida, em `Progresso.fechar_partida()`.
4. Segredo novo: `quando` precisa ser algo que `Passeio._em_volta()` devolve. Só entram no fim da lista: o índice é gravado.
5. `_testar_amigos()` percorre todas as missões e segredos da lista.

**Missão para um morador que já existe** (exemplo: Tião)
1. No fim de `Amigos.GENTE`, um item com a mesma `chave` de `Moradores` e `"morador": true`: ele não cria outra pessoa. `Passeio.amigo_de()` e `quem_e()` fazem a ponte entre quem fala e a missão.
2. Prêmio permanente: chave no `premio` e uma função em `Progresso` que soma os prêmios já ganhos, como `ima()`. Nada novo é gravado.

**Bolador**
- O plano fica em `cidade.celular.plano`, pela chave do poder, e `Bolador.conferir()` limpa o que não vale. Poder novo entra em `poderes()`; combo novo, em `EFEITOS`.
- O nível vem de `Progresso.bolador()`, que soma o prêmio `bolador` das missões. Nenhuma missão dá esse prêmio ainda.

**Aplicativo novo no Highphone** (exemplo: Coleção)
1. `highphone.gd`: no fim de `enum App` e de `APPS`, na mesma ordem. O ícone na tela inicial sai sozinho.
2. Um ramo em `_refazer()` que enche `lista`. O que rola precisa de `MOUSE_FILTER_PASS`.
3. Toque ou papel de parede novo: no fim de `TOQUES` ou `FUNDOS`, porque o progresso guarda a posição. Com `preso`, só abre quando `"toque_<i>"` ou `"fundo_<i>"` entra em `cidade.celular.livres`. Toque se libera com `toque` no prêmio de uma missão; para papel de parede ainda não há nada no jogo que libere.
4. Som de toque: `sons/gerar.py` e `Sons.TABELA`.

**Pessoa nova no piquenique:** `Piquenique.Gente`, `NOMES`, `LUGARES`, `assunto()` e `tem_novidade()`; o `Fumante` e o giro dele em `_chamar_a_turma()`; e o `range(3)` de `Mapinha._draw()`. `larica` e `dicas`, no progresso, têm tamanho fixo de dois.

**Figurante novo** (exemplo: `ciclista.gd`)
1. Crie o script com `extends Figurante`. Em `_init()`: `raio`, `_sombra()`, o corpo (`Vizinho.vestir()` para gente, `_peca()` para desenho) e, se tiver percurso, `volta = dar_a_volta(cantos, curva)`.
2. Em `avancar(dt, bud)`, use `_seguir()`, que já freia na frente do Bud. Quem anda livre usa `jogo.horda.afastar()` e os limites do mapa, como o cachorro.
3. Acrescente no **fim** de `figurantes.assign([...])`, em `_montar_bairro()`. `jogo` só é preenchido depois do `_init()`.
4. `raio` negativo: não empurra o Bud nem conta no pulo. Se o corpo não fica em volta da origem, sobrescreva `centro()`.
5. Se precisa recomeçar a cada passeio, crie um `vir()` e chame em `Passeio.comecar()`.
6. `_testar_bairro()` confere percurso e freio só de `figurantes.slice(1, 3)`: inclua o novo.

**Lugar novo ou mudança numa quadra**
1. Ache o índice em `Bairro.NOMES` e a função no mesmo lugar de `lugares`.
2. Desenhe com posições a partir do centro: `_em(p)` devolve a `Malha`; `_piso()`, `_banco()`, `_mesa()`, `_arvore()`, `_cerca()`, `_letreiro()` e outras já existem. O que é desenhado à mão só bloqueia com `_bloquear()`.
3. Modelo pronto: `objeto()` bloqueia e `enfeite()` não; os dois pedem `_c + p`. Peça nova em `objeto()` precisa de tamanho em `Pecas.BLOQUEIO`.
4. Assento: sempre `_banco()`, que registra em `bancos`; só assim o botão de sentar aparece.
5. Trocou de lugar: mude `NOMES` e `CHAOS` no mesmo índice e confira os pontos fixos listados em Cuidados.
6. Chão novo pede `Rolagem.VOLUME` com `sons/rolar_<chão>.wav` e `Sons.TABELA` com `sons/pisada_<chão>.wav`; ajuste `_testar_chao()`.
7. Mapa maior: `Bairro.SUL` e `FIM`, os laços de `_init()` e `_beiras()`, `Mapinha.MUNDO` e as pontas de `Viatura.RUAS`.

**Peixe novo** (exemplo: Carpa Colorida)
1. `Pescaria.PEIXES`: acrescente no **fim**. `tempo` tem cinco valores, na ordem de `Clima.Tipo`. `noite` e `dica` são opcionais.
2. `Pescaria.BONUS`: no fim, na mesma posição. `chave` tem de ser uma das já lidas por `do_aquario()`: `vida`, `dano`, `passo`, `esquiva`, `entrega`, `estufa`.
3. `Pescaria.ORDEM`: o índice novo, na posição da coleção.
4. `Peixario.desenhar()`: mais um tamanho na lista `corpo`; sem ele o índice estoura. Manchas e listras são escolhidas por índice.
5. Se quiser marca no peixe em 3D, `Pescaria.desenhar_peixe()` compara pelo nome. `aquario.gd` aumenta só o índice da Tilápia Gigante.
6. Tabela do aquário no `REGRAS.md`. `_testar_pesca()` e `_testar_aquario()` conferem `ORDEM` e `BONUS` sozinhos.

**Manobra nova de skate** (exemplo: Heelflip)
1. `pista.gd`: no fim de `enum Manobra` e de `NOMES`. Com isso ela já entra no rodízio do dash, em `ollie()`.
2. `jogador.gd`, `_posar_no_skate()`: um ramo do `match p.manobra` com `gira` (prancha), `ginga` (corpo) e `chute` (pé da frente). Sem ramo, o nome aparece e nada gira.
3. Gesto: `Pista.GESTOS` liga cada lado da tela a uma manobra, e os quatro estão ocupados. Troque um deles, ou ensine `Controle._anotar()` a reconhecer outro rumo: todo rumo que ele produzir precisa existir em `GESTOS`.
4. Atualize o texto que ensina os gestos em `Passeio.trocar_skate()`.
5. `_testar_pista()` cobre o ollie do dash; `testes/teste_gestos.gd` cobre `manobrar()` com toque e mouse, e roda à parte.

**Prêmio que só vale uma vez por partida jogada** (exemplo: `formigas`)
1. `Progresso.cidade`: chave nova com valor `false`.
2. Função em `progresso.gd` que sai cedo se a chave já é `true`; senão marca, entrega o prêmio e chama `gravar()`. Modelo: `espantar_formigas()`.
3. `fechar_partida()`: volte a chave para `false`.
4. Quem chama atualiza o ouro com `passeio.mostrar_ouro()` e avisa com `passeio.avisar()`.
5. Se o prêmio vale na partida seguinte, como `astral`, some-o em `Principal.vida_maxima()` ou `_aplicar_melhorias()`; a limpeza em `fechar_partida()` já o encerra.
6. Teste a segunda tentativa, como em `_testar_piquenique()`, e atualize o `REGRAS.md`.

**Botão de ação novo perto de um lugar** (exemplo: "Arremessar")
1. `passeio.gd`: constante do lugar e uma variável como `_na_quadra`, calculada em `avancar()` sem valer durante `jogador.pulando`.
2. Inclua a variável em `_acao.visible`, na escolha do texto e em `agir()`, com a **mesma prioridade** nos dois últimos.
3. Se abre uma tela ou minigame: solte o controle e desça do skate em `agir()`; inclua o novo estado em `ocupado()`, `largar()`, `abrir_mapa()`, `_setas.visible`, `comecar()` e `terminar()`; chame o `avancar()` dele.
4. Botão próprio, com outra tecla: siga `_assento` (criação em `_montar_tela()`, tecla em `_unhandled_key_input()`).
5. Botão que precisa funcionar enquanto se anda no celular: siga `_botao_guardar` com `Controle.area_guardar`, incluindo a limpeza em `Controle.soltar()` e `terminar()`.

## Cuidados

- **Limite de 255 obstáculos.** `HordaNucleo::definir_obstaculos()` descarta o resto sem avisar, e os últimos da lista são os vizinhos e as barracas. O bairro já usa boa parte do limite: `_testar_bairro()` imprime quantos há e falha se chegar a 255.
- **Obstáculos só são lidos em `comecar()`.** Mudou no meio do passeio, chame `horda.definir_obstaculos(_paredes())` de novo. São retângulos retos: `objeto()` só aceita giros de 90 graus.
- **Pontos fixos que não seguem a quadra:** `Passeio.LUGARES`, `LAGO` e `BALCAO_DO_PASTEL`; as constantes de `Cesta`; `Bola.MEIO`; `Pista.MEIO`; `Sorveteiro.MEIO`; `Ciclista.CANTOS`; `Cachorro.CASA`, `PONTOS` e `CHAO_FOFO`; `Viatura.RUAS`; os patos em `Bairro.avancar()`; e o índice 18 do piquenique em `passeio.gd`, `piquenique.gd` e `mapinha.gd`.
- **Nome de quadra também é código.** `chao_em()` e `passo_em()` procuram "Dona Cida", "Lago", "Caio Gourmet" e "Campinho". Renomear em `NOMES` muda o som do chão sem dar erro.
- **Ordem de `figurantes`.** O índice 0 é o cachorro e o 2 é o sorveteiro, no código e nos testes.
- **Peixe é gravado pela posição em `PEIXES`.** Inserir no meio troca os peixes de quem já joga.
- **`Progresso._ler()` só aceita chave que já existe em `cidade` e com o mesmo tipo.** Trocar `int` por `float`, ou `bool` por `int`, apaga o valor salvo. Lista que cresce precisa de conferência própria ali.
- **`acao` precisa devolver `true`.** Função que não devolve nada faz a compra acontecer sem som e sem redesenhar a conversa.
- **`Vizinho.vestir()` some com o material que não estiver em `cores`.** Os nomes vêm do `.gltf` e mudam de modelo para modelo. `Vizinho` também exige as animações `Idle` e `Victory`.
- **Avisos.** Na cidade use `passeio.avisar()`; `jogo.avisar()` escreve na tela da partida, que está escondida. Com `ocupado()` o aviso não aparece, mas o tempo dele corre (no banco e no parquinho, aparece).
- **`ocupado()` só para o Bud.** Polícia, clima e piquenique seguem andando durante a conversa. Não há pausa: `Principal.pausar()` ignora o passeio.
- **Altura do pulo é medida uma vez**, em outra linha de execução, ao montar o bairro, e só das malhas do bairro e das filhas diretas do `Passeio`. Malha criada depois não conta. Obstáculo com menos de 0,4 de lado conta como baixo.
- **Dentro de `Pista.AREA` o skate ignora `obstaculos`.** Objeto novo ali precisa entrar em `Pista.altura()` (e em `subida()`, se for rampa) e também em `_bloquear()`, para quem está a pé. O desenho em `bairro.gd` usa as constantes de `Pista` e de `Cesta`: mude a medida lá.
- **Só o que passa por `Pecas._mostrar()` sai no mapa.** Nó criado à parte (`_solto()`, `_letreiro()`, barracas dos vizinhos) fica fora da foto.
- **Carros parados vêm de um sorteio com semente fixa.** Um sorteio a mais em `Bairro._ruas()` muda todos os seguintes. Para tirar um carro, siga `PISTA_NA_RUA`: sorteia e depois ignora.
- **Tinta de chão é finíssima.** `_faixa()` encolhe a altura para ficar abaixo da sombra e do pé (`Jogador.chao`). Tinta mais alta cobre os dois.
- **`Sons.tocar()` com nome fora de `TABELA` dá erro**, assim como chão sem `pisada_` ou `rolar_`.
- **Antena do prédio.** As duas peças da rua nascem em `Passeio._largar_pecas()`, perto do meio de `QUADRA_DA_PECA`. O cabo e a válvula são itens das conversas (`_itens_do_ze()`, `_itens_da_cida()`). `Mapinha` pergunta a `sabe_da_ronda()`; `Piquenique` continua em `cidade.dicas`, que é só o que a turma já contou.

## Testes

Só uma parte: `teste_parte.gd -- pesca` (comando no [AGENTS.md](../AGENTS.md)); `cidade` roda todas. `conversas` é `_testar_passeio()` sem o resto da cidade.

`_testar_passeio()` é a entrada: loja, vizinhos, conversas, aposta e gravação. Ela chama `_testar_bairro()`, que chama:
- `_testar_ruas()` (obstáculos, caminhos, figurantes);
- `_testar_cavar()`, `_testar_latido()`, `_testar_bola()`, `_testar_turma()`, `_testar_piquenique()`, `_testar_ronda()`, `_testar_olho()`;
- `_testar_noite()`, `_testar_vento()`, `_testar_tempo_da_cidade()`, `_testar_banquinho()`, `_testar_guardar()`;
- `_testar_parquinho()` (brinquedos, música, amarelinha e recordes) e `_testar_brinquedos()` (balanço em várias velocidades de tela, e apertar tudo não prende ninguém);
- `_testar_pista()`, `_testar_bowl()` (do lábio só o dash passa, e quem pula não fica preso do outro lado), `_testar_skate()`, `_testar_skate_shop()`, `_testar_pulo()` (todo obstáculo tem de ser pulável), `_testar_chao()`;
- `_testar_basquete()`, `_testar_pesca()`, `_testar_aquario()`, `_testar_mapinha()`, `_testar_highphone()`.

`_testar_passeio()` chama ainda `_testar_amigos()`: missões e segredos dos três vizinhos.

`_testar_sons()` confere se todo som pedido no código existe.
