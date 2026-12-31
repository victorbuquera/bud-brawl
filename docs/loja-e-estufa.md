# Loja e estufa

O dispensário é a tela entre as partidas: melhorias permanentes, estufa (plantar, cuidar, colher, cruzar) e aquário. Abre ao apertar Jogar na tela de título, quando já há progresso, no fim da partida, na volta do passeio e pela pausa. `progresso.gd` guarda tudo o que passa de uma partida para outra, inclusive o que é da cidade. O dispensário é um prédio de quatro andares, cada um com salas e uma árvore de melhorias.

## Arquivos

| Arquivo | O que faz | Quem cria ou chama |
|---|---|---|
| `progresso.gd` | Classe `Progresso`: tabelas de flores e melhorias, estado, regras, leitura e gravação | `Principal._ready()`; os testes criam outros |
| `predio.gd` | Classe `Predio`: só tabelas e funções estáticas (andares, árvore, turma, segredos) | `Progresso`, `Loja`, `Salas`, `Principal` |
| `saves.gd` | Classe `Saves`: os três jogos salvos, qual deles vale e a cópia que fica ao apagar | `Principal`, `MenuSaves` |
| `arquivo.gd` | Classe `Arquivo`: lê e grava os arquivos do jogador, só com dados, e guarda a cópia de segurança | `Progresso`, `Saves`, `Sons` |
| `menu_saves.gd` | A lista dos jogos salvos: continuar, começar outro ou apagar | `Principal`; abre em Opções e na tela de título |
| `loja.gd` | Classe `Loja`: andares, salas, árvores, nomes, botões e linhas. Também tem ajudantes de tela usados fora daqui | `Tela._ready()`, como `tela.loja` |
| `vitrine.gd` | O 3D no alto da loja: a câmera que anda pelas salas, a loja e a sala quente | `Loja`; `placa()` também é usada por `mapa.gd` |
| `salas.gd` | Desenho das outras salas e do objeto de cada melhoria das árvores | `Vitrine`; `peca_da_antena()` também em `passeio.gd` |
| `janela.gd` | A hora do dia no quartinho: céu da janela (`ceu.gdshader`), luz que entra e abajur (`quarto.gdshader`) | `Vitrine` |
| `moveis.gd` | A malha de cada melhoria em cada nível | `Vitrine.atualizar()` |
| `cuidado.gd` | Minigame: regar, podar, pragas; dá de 1 a 3 estrelas | `Loja._cuidar()` |
| `extracao.gd` | Haxixe e rosin: tabela, códigos, desenho dos produtos e a prensa animada | `Vitrine` cria (`prensa`); tabela usada por `Loja`, `Progresso` e `Salas` |
| `prensagem.gd` | Minigame da prensa: peneirar no ritmo ou segurar na faixa; dá de 1 a 3 estrelas | `Loja` (`_prensagem`) |
| `turma.gd` | Bud e Seda juntos no quartinho, conversando. Toda dupla que pode ficar ali precisa de conversa em `CONVERSAS`, senão `_sortear()` dá erro. As falas e os cantos da Dona Cida e do Ralado estão guardados | `Vitrine` cria (`turma`) |
| `planta.gd` | Desenho de folhas, flores e pés de cada espécie | `Vitrine`, `Cuidado`, ruas e várias armas |
| `aquario.gd` | Desenho 2D animado dos peixes que moram na loja | `Loja` |
| `peixario.gd` | Lista da coleção e `desenhar()`, o peixe em 2D | `Loja` e `Passeio` |

Os peixes e os bônus deles ficam em `pescaria.gd` (`PEIXES`, `BONUS`, `ORDEM`), que é da cidade.

## Como funciona

### Abrir, mexer e sair

1. `loja.abrir(progresso, no_meio)` mostra a loja no térreo. Enquanto ela está visível, `Principal._process()` não avança o jogo e a janela principal fica com `disable_3d`. A janela sobrevive à troca de jogo salvo, por isso a loja acerta esse valor também ao nascer. A `Vitrine` continua porque tem um `SubViewport` com mundo próprio.
2. `_ir()` escolhe o andar e a sala. `_refazer()` apaga `_lista` e monta tudo de novo a partir do `Progresso`. A loja não guarda cópia dos dados.
3. Um botão chama uma função do `Progresso` que devolve `bool` e já grava. O resultado passa por `_tentar(deu, som, chave, vaso)`: toca o som pelo sinal `mexeu`, refaz a lista e faz o móvel ou o vaso pular em `Vitrine.festejar()`.
4. `_sair()` emite `porta_aberta`. Em `Principal`, isso leva a `reiniciar()` ou, se o jogo está pausado, a `_voltar_da_loja()`. "Passear" emite `passeio_pedido`.

### Loja aberta pela pausa

`Principal._abrir_loja_na_pausa()` deposita o ouro da partida com `progresso.guardar()` e anota a soma em `_ouro_guardado`, para o fim não pagar de novo. Guarda também a vida máxima e as segundas chances em `_antes_da_loja`. Na volta, `_voltar_da_loja()` chama `_aplicar_melhorias()`, soma a diferença de vida e de chances e equipa a Quantum Board se foi comprada agora. O jogo volta para o painel de pausa.

### Onde cada melhoria faz efeito

| `chave` | Lugar |
|---|---|
| `vida` | `Principal.vida_maxima()` |
| `dano`, `passo`, `esquiva` | `Principal._aplicar_melhorias()` |
| `entrega` | `Entregas.premio()` |
| `chance` | `Principal.reiniciar()`, `_voltar_da_loja()` e `morder()` |
| `troca` | `Principal.reiniciar()`, `_voltar_da_loja()` e `trocar_cartas()` |
| `vaso` | `Progresso._completar_vasos()` |
| `quantum` | `Principal._equipar_da_loja()`, `QuantumBoard.dano_da_loja()` e o crescimento em `fechar_partida()` |

**O efeito especial do último nível** é o texto `especial` de `MELHORIAS`; `Loja._especial()` o mostra quando falta um nível e depois. Quem aplica pergunta a `progresso.no_maximo(chave)`:

| Chave | Quem aplica |
|---|---|
| `vida` | `Principal._conferir_nivel()` |
| `dano` | `Principal._cuidar_da_pancada()` |
| `passo`, `esquiva` | `Principal._aplicar_melhorias()` liga `tenis_embala` e `cabem` no `Jogador`; na cidade ficam desligados |
| `entrega` | `Entregas.em_dobro()` |
| `vaso` | `Progresso.rende()`, com a conta em `marcos.colheitas` |
| `quantum` | `Principal._equipar_da_loja()` |
| `troca` | `Principal._montar_opcoes()`, com `com_evolucao` |

Os bônus do aquário entram nos mesmos lugares por `progresso.do_aquario(chave)`; a chave `estufa` vale em `fechar_partida()`.

### Estufa

- Plantar põe `falta` = `FLORES[flor].tempo`. A planta só cresce em `fechar_partida()`, com os segundos jogados, nunca com o relógio do aparelho.
- `Loja._cuidar()` chama `Cuidado.comecar()`, que pega a câmera da vitrine com `Vitrine.aproximar()`. No fim, `afastar()` devolve a câmera e o sinal `acabou(estrelas)` leva a `progresso.cuidar()`. Zero estrelas é quem saiu antes de começar: não gasta o cuidado.
- `cuidar()` vale uma vez por vaso até a próxima partida, guarda o melhor resultado e adianta o crescimento.
- `colher()` guarda flores em `estoque` (total) e `_finas` (as de 2 e 3 estrelas). As de 1 estrela não são gravadas: são a conta de `quantas()`.
- `marcos` controla as dicas de `Loja._novidade()`: `partida`, `plantou`, `cuidou`, `exposicao` (primeira colheita de 3 estrelas, que ensina a cruzar).
- Na partida, `Entregas` usa `sortear_flor()`, `melhor()` e `entregar_flor()`.

### O que é gravado

São três jogos salvos, cada um num arquivo no formato do `ConfigFile`: `user://progresso.cfg` (o primeiro, de sempre), `progresso_2.cfg` e `progresso_3.cfg`. `scripts/saves.gd` diz qual vale (`user://saves.cfg`); a lista é `scripts/menu_saves.gd`, aberta em Opções. Trocar anota a partida e recarrega a cena inteira (`Principal.trocar_de_save()`). Apagar deixa uma cópia `.apagado`. Teste: `testes/teste_saves.gd`, numa pasta própria. Cada arquivo tem:

| Seção / chave | Variável | Guardado por |
|---|---|---|
| `loja` / `ouro`, `niveis` | `ouro`, `niveis` | `niveis`: dicionário pela `chave` da melhoria |
| `estufa` / `estoque`, `finas` | `estoque`, `_finas` | Posição da flor em `Flor` |
| `estufa` / `vasos` | `vasos` | Lista de `{ flor, falta, regado, estrelas, sala }`; `flor` -1 é vazio |
| `estufa` / `hibridas`, `marcos` | iguais | Número da flor; nome do marco |
| `cidade` / `vizinhos` | `cidade` | Dicionário pelo nome do campo |
| `predio` / `dados` | `predio` | Dicionário pelo nome do campo |
| `partida` / `em_andamento` | `_em_andamento` | `{ ganho, segundos, colhido, entregas }`; só existe com uma partida no meio |

**Nunca leia arquivo do jogador com `ConfigFile.load()`, `str_to_var()` ou `load()`.** Eles aceitam objetos, e um jogo salvo baixado de um estranho rodaria código ao abrir. Use `Arquivo.ler()` e `Arquivo.valor()`, que devolve o padrão se o tipo não bater. Só entram número, texto, sim ou não, nulo, lista e dicionário. **Tipo novo no progresso (`Vector2`, `Color`, dicionário com tipo) faz `gravar()` falhar** com erro no console e o arquivo antigo fica: converta antes para um dos aceitos.

**Arquivo estragado.** `Arquivo.gravar()` escreve em `.novo`, confere, copia o atual para `.copia` e só então troca. Se o atual não abre, `Arquivo.recuperar()` guarda ele como `.estragado` e põe a cópia no lugar. Apagar só o arquivo principal começa do zero: a cópia não volta sozinha.

**Quando grava.** Toda função que muda algo chama `gravar()`, que reescreve o arquivo inteiro na hora. Durante a partida, o ouro só entra em `fechar_partida()` ou ao abrir a loja pela pausa.

**Jogo encerrado no meio da partida.** Quando o jogo sai da frente, `Principal._anotar_partida()` chama `progresso.anotar_partida()`, que grava os números da partida sem pagar nada. Quem volta e termina recebe por `fechar_partida()`, que apaga a anotação. Se o arquivo ainda tem a anotação ao abrir, o celular encerrou o jogo: `_pagar_interrompida()` chama `fechar_partida()` com ela, uma vez só. A partida conta como encerrada e não continua de onde parou. `guardar()` zera o ouro anotado, porque ele acabou de ser depositado. Perde-se só o que veio depois da última saída.

**Sem arquivo.** Com `_arquivo == ""`, `gravar()` e `_ler()` não fazem nada. É assim nos testes e com `--medir`.

**Leitura de um progresso antigo.** `_ler()` parte dos valores padrão e só troca o que consegue aproveitar:
- `niveis`: só chaves que existem em `MELHORIAS`, limitadas ao `maximo`.
- `estoque` e `finas`: lista mais curta preenche o começo; o resto fica em zero.
- `vasos`: campo ausente ganha padrão; flor desconhecida vira vaso vazio. Depois `_completar_vasos()` cria os que faltam em cada sala.
- `cidade` e `predio`: um campo só é aceito se existe hoje e tem o **mesmo tipo**. Campo novo fica com o padrão.
- `predio`: lista de tamanho diferente é ignorada, menos `recados` e `codigo`.
- Sem `marcos`: quem já tinha algo ganha `partida`; quem tem flor de 3 estrelas ganha `exposicao`.
- Sem a seção `predio` (`_ler_predio()`): quem já jogou recebe 2 andares, ou 3 se já colheu 3 estrelas ou cruzou. Assim não perde a estufa nem a bancada.

### Listas que guardam posição

O arquivo guarda o número da posição. **Item novo entra sempre no fim; nada sai nem muda de lugar.**

| Lista | O que aponta para ela | Listas paralelas, na mesma ordem |
|---|---|---|
| `Progresso.Flor` | `estoque`, `finas`, `vasos`, `hibridas`, `pedido`, `troca`, `nando_quer`, `vitrine`, `festa` | `Progresso.FLORES`, `Loja.FLORES`, `Planta.JEITOS`, `Planta.FLORES` |
| `Pescaria.PEIXES` | `cidade.peixes`, `cidade.aquario` | `Pescaria.BONUS` e a lista `corpo` em `Peixario.desenhar()` |
| `Pescaria.ISCAS` | `cidade.isca`, `cidade.iscas` | `PRECO_ISCA`, `ICONES_ISCA`, `SORTE_DA_ISCA` |
| `Skate.PINTURAS` | `cidade.pintura`, `cidade.pinturas` (quantas já foram compradas, em ordem) | — |
| `Viatura.RUAS` | `cidade.ronda` | — |
| `Oculos.ESTILOS` | `cidade.estilo`, `cidade.oculos` (quantos já são do Bud, em ordem) | — |
| `Predio.Sala`, `ANDARES`, `PRECOS`, `PISTAS`, `PECAS`, `TURMA`, `CONVIDADOS` | `vasos[].sala`, `andares`, `precos`, `pistas`, `pecas`, `quem`, `festa.quem` | — |

São gravados pelo nome: a `chave` das melhorias, a `chave` da árvore do prédio e as peças do skate. Renomear uma delas apaga o que a pessoa comprou.

### Prédio

- **Andares e salas.** `Loja._ir(andar, sala)` é a única porta: escolhe a sala, manda a `Vitrine` até lá e refaz a lista. `_salas_do()` diz o que já aparece. Andar fechado cai na sala `obra`, que tem o botão de comprar. `_trocar()` é só atalho para loja, sala quente e aquário.
- **Uma função por sala:** `_mostrar_vitrine()`, `_mostrar_alcapao()`, `_mostrar_prensa()` e as outras, escolhidas no `match` de `_refazer()`.
- **Vitrine 3D.** Cada sala é um nó num lugar próprio (`Salas.LUGARES`), montado na primeira visita. A câmera desliza até a sala; as outras somem quando ela chega. `Salas.fixo()` desenha o que não muda, `Salas.vivo()` o que depende do progresso (refeito quando `Salas.estado()` muda) e `Salas.objeto()` a peça de cada melhoria. `Salas.FOLGA` afasta a câmera quando a vitrine é baixa, com o celular em pé.
- **Árvores.** `Predio.ARVORES`; a moeda é `predio.colheita`. `arvore()`, `no_aberto()`, `pode_crescer()`, `crescer()`.
- **Fim da partida.** `fechar_partida(ganho, segundos, colhido, entregas)` recebe a experiência e as entregas, guarda a colheita, vende a vitrine, faz a vistoria marcada e sorteia a próxima (`predio.vistoria`). O que aconteceu fica em `predio.recados`.
- **Extrações.** `Extracao.TIPOS` tem flores gastas, valor e demora. Na vitrine, tudo é um código só: tipo x 20 + flor (`Extracao.codigo()`), e a flor pura continua com o número dela. `Progresso.tem(cod)`, `valor()`, `extrair()`; o que está pronto fica em `predio.extratos`, uma lista por tipo com uma casa por flor. O minigame é `Prensagem`, que manda na prensa animada (`Extracao`, nó da sala) por `forca`, `pingando` e `queimando`; as flores só são gastas em `Loja._saiu_da_prensa()`.
- **Uma partida só:** `cochilou` volta a falso em `fechar_partida()`.
- **Pessoas.** `quem_vai()` devolve a linha de `Predio.TURMA`: arma, vida, passo, modelo e cores. `Boneco.vestir()` troca só a malha; vale para qualquer modelo com os mesmos 23 ossos.
- **Quartinho.** A `Turma` tem um `Boneco` para cada pessoa de `Predio.TURMA`, na mesma ordem: `LUGARES`, `CORES`, `OLAS`, `BORA` e as falas em `CONVERSAS`, sorteadas entre as que só têm gente presente. O que cada um faz com as mãos é `Boneco.ocupar()`. `Vitrine.tocou(quem)` escolhe quem sai (`Loja._tocar_em()`). No cochilo a hora muda na hora e `Vitrine.cochilar()` é só a imagem; ao terminar emite `acordou`. Trocar de sala ou fechar a loja cancela. O quarto cresce com quem se libera: `Salas.LADO_DE`, `FECHADO` e `ABERTO`, com `_canto_da_cida()` e `_canto_do_ralado()`; pessoa nova precisa de um lugar ali. `Janela.pintar(instante)` aceita qualquer ponto entre 0 e 3.
- **Modo de desenvolvedor.** Três toques seguidos no quadro da folha, na parede do térreo, ligam o ouro e a colheita sem fim (`Vitrine.tocou_no_quadro`, `Loja._tocar_no_quadro()`, `Progresso.alternar_sem_fim()`). As duas moedas aparecem como ∞. Outros três toques desligam e voltam as de antes; o que foi comprado fica. Não é gravado: fechar o jogo desliga. Vale também no jogo exportado.
- **Nomes.** `batizar()` limpa e grava. O nome da loja vai para o título, a vitrine, a fachada (`Mapa.letreiro`) e o mapa; o do cachorro, para a placa em cima dele e os avisos.

| Melhoria | Onde faz efeito |
|---|---|
| `troco` | `Entregas.premio()` |
| `raiz` | `Principal.vida_maxima()` |
| `cha` | `Principal._cuidar_dos_poderes()` |
| `prensa`, `vento` | `Principal._aplicar_melhorias()` |
| `chapa` | ritmo das armas, em `Principal._process()` |
| `ferramenta`, `cida`, `ralado` | `Principal.reiniciar()` |
| as outras | dentro de `progresso.gd` |

## Para mudar ou criar

### Melhoria permanente nova (modelo: `esquiva`, "Cadarço firme")
1. `progresso.gd`: entrada no **fim** de `MELHORIAS`, com `chave`, `nome`, `texto`, `custo`, `maximo`. Preço por nível, compra e gravação já funcionam.
2. `loja.gd`: ícone em `ICONES`, com a mesma chave. Sem ele, a aba da loja dá erro ao abrir.
3. O efeito: use `progresso.nivel("<chave>")` em `Principal._aplicar_melhorias()`, `vida_maxima()` ou onde a conta é feita.
4. Se o efeito é lido só em `reiniciar()`, trate a compra pela pausa em `_abrir_loja_na_pausa()` e `_voltar_da_loja()`, como `chance`.
5. O móvel, na receita abaixo. O teste da loja exige um para toda chave, menos `vaso`.
6. `testes/teste_jogo.gd`: verifique o efeito em `_testar_loja()`. Some a melhoria à tabela "Loja: melhorias permanentes" do `REGRAS.md` e refaça a conta do total.

### Móvel de uma melhoria (modelo: `_cadarcos()`)
1. `moveis.gd`: entrada em `LUGARES`: `"<chave>": [posição, giro]`. A `Vitrine` cria o nó sozinha.
2. Um ramo no `match` de `montar()` chamando `_nome(m, nivel)`, desenhado com `Malha`.
3. Cada nível precisa **acrescentar** peças: o teste compara a quantidade de vértices com a do nível anterior. O último traz a peça dourada (`OURO`).
4. `_testar_loja()` põe todo móvel de `LUGARES` no `maximo` da melhoria: nada a ajustar ali.
5. Objeto que fica na estufa não passa por `Moveis`: veja `quantum` em `Vitrine._montar_estufa()`, `_acender()` e `atualizar()`. Confira as fotos `loja_nivel_1`, `loja_nivel_3` e `loja_deitada`, em `user://capturas`.

### Flor ou semente nova (modelo: `MEIO_A_MEIO`)
1. Ícone novo em `icones/` (receita em `tela-e-som.md`).
2. `progresso.gd`: nome no fim de `Flor`, dados no fim de `FLORES` e mais uma casa em `estoque` e em `_finas`.
3. Como se consegue a semente: híbrida entra em `RECEITAS`, com `pais` e `efeito`; outra forma pede um ramo em `liberada()`. Sem nenhum dos dois, ela já nasce liberada.
4. Vizinhos: `visitar()` sorteia em `range(COMUNS)`. Flor nova fica depois das do prédio, então aumentar `COMUNS` incluiria as três; se os vizinhos devem pedi-la, troque a conta por uma lista. Flor da sala fria entra em `DO_FRIO`.
5. `planta.gd`: cores e forma no fim de `JEITOS`, cor no fim de `FLORES` e um ramo em `florada()`. Sem o ramo, sai a flor comum com a cor dela.
6. `loja.gd`: textura no fim de `FLORES`. `Entregas`, `Passeio` e `Piquenique` usam essa lista.
7. `entregas.gd`: o poder em `_dar_poder()`. Se está em `RECEITAS`, o texto em `RESUMOS` é obrigatório.
8. `testes/teste_jogo.gd`: há listas escritas com uma casa por flor em `_testar_loja()` e `_testar_cruzamento()`. Atualize-as e teste o poder no laço de casos do cruzamento.

### Melhoria nova na árvore do prédio (modelo: `raiz`)
1. `predio.gd`: uma linha em `nos`, no galho certo. `pede` é o nível exigido da que vem antes.
2. O efeito: `progresso.arvore("<chave>")` onde a conta é feita.
3. `salas.gd`: lugar em `OBJETOS` e um ramo em `objeto()`. Todo nível precisa acrescentar peças: `testes/teste_predio.gd` confere. Se o objeto já é outra coisa da sala, use `SEM_OBJETO`.
4. `REGRAS.md`.

### Pessoa nova para sair na rua (modelo: Seda)
1. Arma principal inédita, fora de `por_achar` (receita em `armas.md`).
2. `predio.gd`: linha no fim de `TURMA` e a melhoria que a libera em `ARVORES`, com a mesma `chave`.
3. `salas.gd`: a arma num pedestal, em `objeto()`. `loja.gd`: ícone em `_pessoa()`, que aparece na lista do quartinho. `turma.gd`: lugar, cor e conversas.
4. Para alguém deixar de sair: `so_mora` na linha de `TURMA` (não apague a linha, o progresso guarda a posição) e o preço em `Predio.DEVOLVE`.

### Campo novo no progresso (modelo: `dicas`)
1. Declare em `cidade` (ou `predio`) com um padrão do tipo definitivo. Quem já joga recebe esse padrão; não é preciso mudar `gravar()`.
2. Se é "uma vez por partida", volte ao padrão em `fechar_partida()`. Se precisa ser sorteado, faça em `visitar()`.
3. Valide em `_ler()` (ou `_ler_predio()`): limite números, confira tamanho de listas e índices.
4. Crie a função da regra: `pode_...()` para a tela e uma ação que devolve `bool` e termina em `gravar()`.
5. Fora desses dicionários, o campo precisa de `set_value` em `gravar()` e de `get_value` **com padrão** em `_ler()`.
6. Se o padrão tiraria algo de quem já joga, dê o valor certo quando a chave faltar, como `_ler_predio()` faz.
7. Teste ida e volta com `user://teste_progresso.cfg` e monte um arquivo antigo à mão, como no fim de `_testar_cruzamento()`.

### Bônus de aquário (modelo: Lambari)
1. Mudar o de um peixe que existe: `quanto` e `texto` em `Pescaria.BONUS`, na posição dele. O `texto` não é calculado.
2. Peixe novo: no fim de `PEIXES` e de `BONUS`, a posição dele em `ORDEM` e uma forma no fim de `corpo`, em `Peixario.desenhar()`.
3. Chaves com efeito: `vida`, `dano`, `passo`, `esquiva`, `entrega`, `estufa`. Chave nova precisa de `do_aquario("<chave>")` onde a conta é feita.
4. Atualize a tabela do `REGRAS.md`. `_testar_aquario()` limita o bônus comum de dano e de vida e exige um bônus por peixe.

## Cuidados

- **Mudar o tipo de um campo apaga o valor de quem joga.** Trocar `int` por `float` já basta, porque `_ler()` compara `typeof`.
- **Dicionário dentro de dicionário volta inteiro do arquivo.** Um subcampo novo em `pedido` ou `troca` não existe no progresso antigo: use `.get()` ou refaça como `cidade.skate` em `_ler()`.
- **Campo retirado some do arquivo na gravação seguinte**, então abrir o progresso novo numa versão velha perde dados.
- **A posição do vaso não diz a sala.** Vaso comprado depois entra no fim da lista. Use `sala_de()` e `vasos_da()`.
- **Mexa no estoque por `guardar_flores()` e `_tirar_flores()`.** Mudar só `estoque` deixa `quantas()` negativa.
- **As ruas usam só as `Progresso.COMUNS` primeiras espécies.** Flor do prédio não aparece em canteiro.
- **Com a loja visível, nada em 3D aparece na janela principal.** O que é 3D precisa estar dentro da `Vitrine`.
- **`Vitrine` só refaz o que mudou:** móveis por `_niveis`, vasos pelo texto de `_estado`. Um visual que depende de outro dado precisa entrar nessa comparação.
- **`_refazer()` destrói os botões.** Para chamá-lo no clique de um deles, siga `_tentar()`; o aquário usa `call_deferred()`.
- **Botões e quadros dentro da lista usam `MOUSE_FILTER_PASS`.** Sem isso, arrastar o dedo em cima deles não rola.
- **`Loja._botao()`, `_rotulo()`, `_faixa()`, `_linha()` e `_por_moeda()` são usados fora da loja**: cidade, Highphone, minigames, tela de título, Opções e jogos salvos.

## Testes

Só uma parte: `teste_parte.gd -- ganhos` (comando no [AGENTS.md](../AGENTS.md)); `loja-e-estufa` roda todas.

- `_testar_loja()`: compra, plantio, ida e volta do arquivo, estrelas, melhorias na partida, móveis e tamanho da tela. Chama `_testar_cuidado()`, o minigame inteiro.
- `_testar_cruzamento()`: liberação aos poucos, receitas, poderes das híbridas e progresso antigo.
- `_testar_loja_na_pausa()`: compra no meio da partida e ouro sem pagar duas vezes.
- `_testar_fechar_no_meio()`: o que fica quando o celular encerra o jogo, sem pagar duas vezes.
- `_testar_aquario()`: bônus, peixário e aba do aquário.
- As regras da cidade no progresso são testadas por `_testar_passeio()` e pelas funções que ela chama.
- `testes/teste_predio.gd`: o prédio inteiro, tocando nos botões: andares, salas, árvores, segredos, nomes, pessoas e peças na cidade. Fotos em `user://capturas_predio`. Roda à parte: `-s testes/teste_predio.gd`.
