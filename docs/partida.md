# Partida

A partida é o jogo de ação: o Bud anda por uma arena de quadras, a horda corre atrás dele, as armas atiram sozinhas ou pela mira, e o relógio solta cercos, chefes, climas, entregas e itens até a vida acabar. `principal.gd` é o dono de tudo: cria os nós, guarda o estado e decide o que roda a cada quadro. Ele também existe fora da partida (loja, passeio, pausa), porque o jogo inteiro é uma cena só. Armas, cidade, loja e tela têm guias próprios. Os números do jogo estão nas constantes de cada script e no `REGRAS.md`.

## Arquivos

| Arquivo | O que faz | Quem cria ou chama |
|---|---|---|
| `cenas/principal.tscn` | Só um nó com `principal.gd` | `project.godot` |
| `principal.gd` | Classe `Principal`: relógio, modos, vida, nível, cartas, itens, eventos, câmera | A cena |
| `jogador.gd` | Posição, velocidade, esquiva, pulo e skate do Bud | `Principal.jogador` |
| `boneco.gd` | Corpo do Bud: malha repintada, mistura de animações, mãos e pés por conta | `Jogador`; a `Vitrine` da loja usa outro |
| `controle.gd` | Toque, mouse e teclado viram `direcao`, `mira`, `atirando`, `esquivar`, `gesto`. No skate da cidade, o primeiro dedo só guia e o tranco é do segundo (ou do botão esquerdo); com o Seda (`com_ataque`), o próprio dedo que guia pede o avanço. O tranco nunca muda o rumo. O dedo no botão de ataque atravessa `soltar()` | `Principal._andar()` |
| `clima.gd` | Climas da partida e, por `passear()`, o clima e a hora da cidade | `Principal._process()`; `Passeio` |
| `desafio.gd` | Baú trancado: ficar na zona até abrir | `Principal._process()` |
| `entregas.gd` | Buscar o pedido e levar ao cliente; paga ouro e, com flor da estufa, dá poder | `Principal._process()` |
| `especiais.gd` | Cozinheiro, Escudeiro, Boleto, Boca Seca, Preguiça e Paranoia: quando vêm, enfeites, sede, cobrança, os olhares e o tremor da tela | `Principal._process()` |
| `socorro.gd` | Avião e bomba de fumaça | `Principal._process()` e `usar_item()` |
| `item_chao.gd` | Item que se pega andando: `Tipo`, desenho e base. Também desenha gema e moeda da horda | `Principal.soltar_item()` |
| `item_arma.gd` | Arma no chão (hoje só a Folha inicial) | `Principal.colocar_item()` |
| `salgadinhos.gd` | Desenho dos inimigos e da coroa do chefe | `Principal._criar_horda()` |
| `efeitos.gd` | Ondas e leques no chão | `jogo.efeitos`, de qualquer script |
| `fagulhas.gd` | Todas as partículas, num desenho só | `jogo.fagulhas`, de qualquer script |
| `nevoa.gd` | Nuvens macias | `Socorro` e `Passeio` |
| `luz.gd` | A cor da luz do mundo por hora e clima (`MANHA`, `TARDE`, `NOITE`, `CHUVA`, `SOLZAO`: lado do sol, lado escuro, rumo e força da sombra), o sol que anda com a hora só na cidade (`_andar_com_a_hora()`; na partida `pintar()` recebe hora negativa e a luz fica parada), os 4 postes mais perto e a sombra no chão (`projetar()`) | `Clima._escurecer()` e `_mostrar()`, `Passeio`, `Pecas`, `Jogador`, `Vizinho`, `Figurante` |
| `malha.gd` | Constrói malhas por código e dá o material padrão, `Malha.material()` | Quase todo desenho do jogo |
| `mapa.gd` | Chão, prédios, praças, carros e a lista `obstaculos` | `Principal.mapa`; usa `pecas.gd` |
| `native/src/horda_nucleo.h`, `.cpp` | Regras da horda em C++ puro, sem Godot | `Horda` |
| `native/src/horda.h`, `.cpp` | Classe `Horda`: ponte com o GDScript e envio para os `MultiMesh` | `Principal.horda` |
| `native/src/registro.cpp` | Registra a classe no Godot | `bin/bud_brawl.gdextension` |
| `native/testes/teste_nucleo.cpp`, `rodar.cmd` | Testes do núcleo, sem abrir o jogo | À mão |
| `SConstruct`, `native/perfil.json` | Compilação e lista de classes do Godot usadas no C++ | `scons` |
| `exportar.ps1` | Compila o C++ e exporta; com `-Android`, gera também o APK | À mão |

Shaders: `figura` (tudo que vem de `Malha.material()`, inclusive a horda), `onda` (`Efeitos`), `fagulha`, `nevoa`, `chuva` (`Clima`) e `cidade` (peças do cenário). Não há luz nem sombra em tempo real. A luz é conta por vértice em `luz.gdshaderinc`, com as variáveis globais do `project.godot` que `luz.gd` preenche; câmera que só vê a camada 1 (loja e foto do mapa) fica com a luz fixa de dentro. A sombra é a própria peça achatada no chão por `sombra_no_chao.gdshader`: peça nova que se mexe chama `Luz.projetar()`. Ela só cai no chão e nas rampas da pista de skate (`seguir_a_pista()`, só o Bud); inimigos e itens seguem com a mancha roxa.

## Como funciona

**Criação.** `Principal._ready()` adiciona mapa, jogador, controle, efeitos, sons, os módulos do relógio, tela e passeio; depois chama `_criar_horda()`, liga os sinais da `Tela` e da `Loja`, chama `reiniciar()` e, se já houver progresso, abre a loja. Os módulos recebem `jogo = self` antes do `add_child()`.

**Modos.** Não há máquina de estados: são variáveis, conferidas nesta ordem em `_process()`.

| Modo | Como se reconhece | O que roda |
|---|---|---|
| Loja aberta | `tela.loja.visible` | Nada da partida |
| Pausa | `pausado` | Nada; `pausar()` recusa durante passeio, carta, fim, medição e loja |
| Escolha de carta | `opcoes` não vazio | Nada; `escolher(i)` aplica e fecha, `trocar_cartas()` sorteia outras e gasta uma de `trocas` |
| Fim | `acabou` | Só `jogador.avancar_queda()` |
| Passeio | `passeando` | `_passear()`: anda, avança a horda vazia, fagulhas e `passeio.avancar()` |
| Partida | nenhum dos anteriores | O quadro completo, abaixo |
| Teste | `modo_teste` (junto com a partida); o botão só aparece ao rodar pelo Godot, não no jogo exportado | Sem eventos, módulos, mordida nem nível; horda de tamanho fixo |
| Medição | `medindo` (junto com o teste) | `medir_tudo()` percorre `Tela.QUANTIDADES`; também por `-- --medir` na linha de comando |

A loja pode abrir com a partida pausada (`_abrir_loja_na_pausa()`): o ouro é depositado na hora, `_ouro_guardado` evita contar duas vezes e `_voltar_da_loja()` aplica as compras. Fora da pausa, sair da loja chama `reiniciar()`.

Ao ir para segundo plano, `_notification()` pausa e `_anotar_partida()` grava os ganhos até ali, para o caso de o celular encerrar o jogo (veja "O que é gravado" em `loja-e-estufa.md`).

**Ordem do quadro da partida** (`dt` limitado a 0,05):
1. `_tempo`, `_protegido` e `fagulhas.avancar()`.
2. `_andar()`: controle, esquiva, `jogador.avancar()` e `horda.afastar()` para sair dos obstáculos.
3. Armas no chão e `_cuidar_dos_itens()`: pega itens e lê as mortes do quadro anterior.
4. Fora do teste: `_cuidar_dos_eventos()`, `entregas`, `clima`, `socorro`, `desafio`, `especiais`.
5. `_cuidar_dos_poderes()`.
6. Cada arma: `avancar(dt * pressa * clima.ajuda(a) * especiais.rega(a) * café)`. Os bônus de ritmo são tempo acelerado, não dano.
7. `horda.definir_alvo()` com a curva do tempo e `horda.avancar()`, que devolve quantos encostam no Bud.
8. `tirar_golpes()` vira números, sons e fagulhas; `_mostrar_chefe()`; `especiais.mostrar()`.
9. `morder(contatos)`, `_conferir_nivel()`, câmera, `tela.marcas` e `_atualizar_textos()`.

**Onde fica o estado.** Vida, nível, bônus, poderes e relógios: `Principal`. Inimigos, tiros, gemas, ouro, experiência e abates: C++, lidos por `horda.ouro()`, `horda.experiencia()` e `horda.abates()`. O que passa de uma partida para outra: `progresso.gd`.

**O aperto.** Depois de `APERTO_COMECA`, `Principal._apertar()` aumenta a vida e o passo de quem nasce, e `morder()` aumenta o dano, pelos minutos passados. Vida de inimigo novo sai sempre de `vida_da_horda()`, não de `vida_do_inimigo()`, que só conta o nível. Os números de hoje vieram de cálculo, para o jogo ficar mais difícil, e ainda não foram medidos jogando. A horda comum anda `PASSO_DA_HORDA` vezes o passo do C++, e a esquiva da partida vem do Cadarço firme (`RECARGA_POR_NIVEL`, `ARRANCADA_POR_NIVEL`).

**Fim da partida.** `morder()` ou `encerrar()` chamam `_acabar()`, que chama `progresso.fechar_partida()` com o ouro e o tempo. Passa também a experiência colhida e as entregas, que viram colheita para o prédio, e a tela do fim mostra quanto foi guardado.

**Limpeza.** `reiniciar()` zera tudo e chama `limpar()` em `entregas`, `clima`, `socorro`, `desafio`, `especiais`, `efeitos`, `fagulhas`, `horda` e `tela.marcas`. Ficam: `progresso`, `modo_teste`, `tiro_automatico` e a hora da cidade (`clima.hora`).

### O que o GDScript pede à `Horda`

Posições são `Vector2(x, z)`, com estas exceções: `especiais()` e `tirar_quedas_especiais()` devolvem `Vector3(x, z, papel)`; `chefe()` devolve `Vector3(x, z, parte da vida que resta)`, ou nulo; `tirar_golpes()` devolve uma lista corrida de quatro números por golpe: x, z, dano e se foi fogo. Nesses `Vector3`, o `.y` é o z do mundo. O dano passa por `definir_fator_dano()`, escudo e fraquezas dentro de `ferir()`: mande sempre o dano base.

| Para quê | Métodos |
|---|---|
| Montar | `configurar`, `definir_obstaculos`, `definir_vista` (até onde a Paranoia fica para os lados), `limpar` |
| Povoar | `definir_alvo`, `definir_anel`, `definir_vida`, `definir_pressa`, `cercar`, `soltar_chefe`, `soltar_especial` |
| Rodar e medir | `avancar`, `tempo_usec` |
| Ferir | `atirar`, `explodir`, `golpear_cone`, `raio` (devolve os pontos), `enfumacar` (lento), `enredar` (preso), `entontecer` (tonto), `molhar`, `definir_folha`, `definir_fator_dano` |
| Mover e ambiente | `definir_ima` (de quanto mais longe vem o ouro; as gemas não mudam), `empurrar` (sem dano), `definir_chuva`, `apagar_fogo_em` (consome um tiro de fogo) |
| Procurar | `mais_proximo` (ponto ou nulo), `posicoes`, `afastar` (tira um círculo de dentro dos obstáculos) |
| Chão | `soltar_ouro`, `soltar_gema`, `atrair_gemas`, `gastar_ouro` |
| Ler uma vez e esvaziar | `tirar_golpes`, `tirar_mortes`, `tirar_queda_do_chefe`, `tirar_quedas_especiais`, `tirar_frituras`, `tirar_vencidos`, `tirar_olhares` |
| Consultar | `total`, `abates`, `ouro`, `experiencia`, `chefe`, `especiais`, `relogios_especiais` (mesma ordem de `especiais`) |
| Usados só nos testes | `tiros`, `gemas`, `queimando`, `molhados`, `lentos`, `presos`, `tontos`; `protegidos` não é chamado por nenhum script |

### Limites do C++ (`horda_nucleo.h`)

- `Principal.CAPACIDADE` inimigos ao todo; `MAX_PROPRIOS` (8) de cada especial com desenho próprio.
- `MAX_TIROS` (256): tiro a mais some calado. `MAX_GEMAS` (512): o valor se junta a outra peça.
- `MAX_GOLPES` (64) por leitura: o dano do excesso vale, mas o golpe não chega ao GDScript. A tela mostra menos ainda: 10 números (`Marcas.POR_QUADRO`) e fagulhas de 14 golpes por quadro.
- `MAX_PONTAS` (8) e `MAX_FOLHAS` (4): a Folha no nível máximo já usa as 8 (sete pontas e o talo).
- 255 obstáculos, porque o índice é `uint8_t`; o resto é ignorado.
- `afastar()` só é confiável até raio 0,9 (`RAIO_GEMA`), a folga da grade. O chefe usa quase tudo: aumentar `PORTE_CHEFE` ou passar raio maior faz atravessar obstáculo.

## Para mudar ou criar

**Ícone novo, em qualquer receita:** ponha o `.svg` em `icones/`, importe (`--headless --path . --import`), troque para `mipmaps/generate=true` no `.svg.import` e importe de novo. Faça isso antes de escrever o `preload()`: sem o arquivo importado, o script inteiro não carrega.

**Inimigo especial novo** (siga a `BOCA_SECA`)
1. `horda_nucleo.h`: em `Papel`, dê ao novo o valor atual de `TIPOS` e some 1 em `TIPOS`. O papel é também o índice do desenho.
2. `horda_nucleo.cpp`: comportamento em `avancar()` (como `cozinhar()` e `vencer()`), fraqueza em `ferir()`, relógio inicial em `soltar_especial()`. A queda já sai em `quedas_especiais`.
3. Se ele precisa avisar o GDScript: um vetor como `vencidos`, limpo em `limpar()`, e um `tirar_...` em `horda.h` com `bind_method` em `horda.cpp`.
4. Um bloco em `native/testes/teste_nucleo.cpp`.
5. `salgadinhos.gd`: a função do desenho, no fim da lista de `malhas()`. `_criar_horda()` cria o lote sozinho.
6. `especiais.gd`: constante com o mesmo número do C++, `ORDEM`, aviso em `chamar()`, chave em `usados` e desenho em `mostrar()`; o efeito no Bud vai em `avancar()`, e o que ele zera, em `limpar()`. Em `mostrar()`, desenhe antes do `if papel >= BOLETO`, que pula o resto para quem tem desenho próprio, e acrescente no fim o laço que esconde as peças que sobraram, como o de `_aneis_secos`: sem ele, o enfeite fica no chão depois da morte. Sem a chave em `usados`, dá erro a cada quadro com o inimigo vivo.
7. Ícone em `icones/`; se o efeito tem tempo, a ficha dele em `poderes`, em `Principal._atualizar_textos()`.
8. Compile (última receita), teste em `_testar_novos_inimigos()` e atualize o `REGRAS.md`.

Um quarto salgadinho comum é mais caro: `TIPOS_COMUNS` **e** `TIPOS` sobem 1, o desenho novo entra em `malhas()` logo depois dos três comuns, os desenhos próprios andam uma posição, de `BOLETO` a `PARANOIA` todos mudam de número no C++ e em `especiais.gd`, e o teste do núcleo que soma os três desenhos comuns precisa do quarto.

**Item do chão novo** (siga `AGUA`)
1. `item_chao.gd`: `Tipo` no fim do `enum`; na mesma posição, a cor em `DESTAQUES` e o desenho na lista de `_preparar()`.
2. `Principal.usar_item()`: o efeito, com som, fagulha e `avisar()`.
3. Quem solta: `soltar_item(tipo, onde)`. Por sorteio na morte, em `_cuidar_dos_itens()`; por tempo, como `_oferecer_poder()` ou `Socorro.avancar()`; por acontecimento, como `Especiais._dar_sede()`. Confira antes se já há um igual em `itens_chao`.
4. Se o efeito dura: variável em `Principal`, zerada em `reiniciar()`, descontada em `_cuidar_dos_poderes()` e mostrada em `_atualizar_textos()`.
5. `REGRAS.md`. `_testar_armas_e_itens()` já confere se todo tipo tem desenho.

**Clima novo** (siga `SOL`)
1. `clima.gd`: `Tipo` no fim; `DURACAO`, `QUANDO` (a frase da carta) e `icone_de()` na mesma posição; armas em `_ajuda`; aviso e som em `comecar()`; o novo na lista de `_fila` em `avancar()`.
2. Efeito repetido em `_bater()`; efeito visual em `_mostrar()`. Se mexe na horda, desfaça quando acaba e em `limpar()`.
3. Para existir também na cidade: a lista `outros` de `passear()`, o aviso por tipo em `_virar_tempo()`, de `passeio.gd`, mais um número em `tempo` de cada peixe de `Pescaria.PEIXES` e mais um nome em `Peixario.TEMPOS`. Os dois são lidos pela posição do clima. Em `_testar_tempo_da_cidade()`, suba o `vistos.size() == 4`.
4. Some-o à lista de `_testar_eventos_novos()` e ao `REGRAS.md`.

**Carta de bônus nova** (siga `cafe`)
1. `Principal.BONUS`: entrada nova no fim (um teste usa a posição do Café), com `chave`, `titulo`, `texto` e `icone`. Sorteio, limite e etiqueta já funcionam.
2. Use `bonus.get("chave", 0)` onde ela vale: `vida_maxima()`, `_aplicar_melhorias()` (velocidade, esquiva, dano) ou o ritmo das armas em `_process()`. Se tem efeito na hora, trate em `ganhar_bonus()`.
3. `REGRAS.md` e um teste perto de "os bônus valem na hora", em `_testar_loja()`.

Carta que não é bônus, como o Chinelo, entra direto em `_montar_opcoes()`; `Tela._cartao()` exige `titulo`, `texto`, `icone`, `nivel`, `maximo` e `nova`, e `escolher()` exige `aplicar`. Com `etiqueta`, a carta é azul, de bônus. Carta de arma leva também `climas` (`clima.que_ajudam()`) e `fusoes` (`Combos.contas_de_fusao()`); a de evolução, `ganhos`, `jeito` e `premio`; a de arma nova, `combos`. Ela precisa de um limite, de ser zerada em `reiniciar()` (como `jogador.chinelo`) e de ser posta no máximo em `_testar_cartas()`, antes de "tudo no máximo não oferece cartão".

**Evento novo no relógio**
- Simples (siga o ímã): constantes de início e intervalo, um `_proximo_...` em `Principal` ajustado em `reiniciar()`, e o `if _tempo >= ...` em `_cuidar_dos_eventos()`.
- Com estado ou desenho (siga `desafio.gd`): script com `var jogo: Principal`, `limpar()` e `avancar(dt)`. Em `principal.gd`: a variável, `jogo = self` e `add_child()` em `_ready()`, `limpar()` em `reiniciar()` e `avancar(dt)` dentro do `if not modo_teste` de `_process()`. No `_ready()` do módulo, `jogo.horda` ainda é nulo, porque `_criar_horda()` vem depois: se o `limpar()` dele mexe na horda, não o chame ali (como em `especiais.gd`) ou confira antes com `if jogo and jogo.horda` (como em `clima.gd`).
- Se aperta o jogador, some à conta de `musica.tensa`. Se tem destino, a seta sai de `tela.marcas.atualizar()`, onde a entrega tem prioridade. Lugar livre: `ponto_livre(perto, longe)`.

**Som ou partícula num golpe**
1. O número sai em `Marcas.golpear()` (até 10 por quadro) e as fagulhas em `_soltar_fagulhas()` (até 14 golpes por quadro). Golpe comum toca `acerto` e solta migalhas; **golpe de fogo solta fagulhas de fogo e não toca som nenhum**: arma de fogo precisa do próprio som. Crie só o que é próprio da arma ou do evento, uma vez por ataque e não por inimigo.
2. Partícula: `jogo.fagulhas.estourar()` (para todo lado), `jorrar()` (em cone) ou `soltar()` (uma só), com as paletas de `Fagulhas`. Área no chão: `jogo.efeitos.onda()` ou `leque()`, com o mesmo raio do golpe.
3. Som que já existe: `jogo.sons.tocar("nome", tom)`. Som novo: receita em `SONS`, de `sons/gerar.py`, gerada com `py -3 -I sons/gerar.py nome`, e a linha em `Sons.TABELA` (volume, descanso mínimo, variação do tom).
4. Importe no Godot (`--headless --path . --import`) e guarde o `.import` junto do arquivo.

**Mexer no C++**
1. Regra em `horda_nucleo.*`; em `horda.*`, só a ponte. Método novo só existe no GDScript depois do `ClassDB::bind_method`. Classe nova do Godot usada ali entra em `native/perfil.json`.
2. Teste o núcleo com `native/testes/rodar.cmd`: compila em `%TEMP%\bud-brawl-testes`, sem tocar no jogo. Ele não cobre a ponte `horda.cpp`.
3. Compile da raiz do projeto: `G:\godot-dev\venv\Scripts\scons.exe platform=windows arch=x86_64 target=template_debug -j10`, e de novo com `target=template_release`. Android: os dois alvos com `platform=android arch=arm64 ndk_version=29.0.14206865`, com `ANDROID_HOME` e `JAVA_HOME` como em `exportar.ps1`, que faz tudo isso e ainda exporta.
4. O resultado vai para `bin/libbud_brawl.<plataforma>.<alvo>.<arquitetura>`. Rodar pelo Godot, inclusive os testes, usa a `template_debug`; a exportação final usa a `template_release`. Compilar só uma deixa teste e jogo com regras diferentes.
5. Rode `testes/teste_parte.gd -- partida armas` e meça com `-- --medir` se mexeu em `avancar()`.

## Cuidados

- **`bin/*.dll` e `bin/*.so` estão no `.gitignore`.** Num clone novo a classe `Horda` não existe e o jogo não abre até compilar. Os caminhos `G:\...` de `exportar.ps1`, `SConstruct` e `rodar.cmd` são fixos; o do godot-cpp aceita a variável `GODOT_CPP`.
- **A física do Godot está desligada** (`3d/physics_engine="Dummy"`). Colisão é só `horda.afastar()` com os retângulos de `Mapa.obstaculos`, sempre alinhados aos eixos. `Pecas.objeto()` bloqueia; `Pecas.enfeite()` não.
- **Pausa não é `get_tree().paused`.** `Principal._process()` só volta mais cedo. Quem tem `_process()` próprio (`Efeitos`, `ItemChao`, `ItemArma`) continua; regra de jogo vai em `avancar(dt)`.
- **As listas `tirar_...` têm um leitor só.** Outro script que leia `tirar_golpes()` ou `tirar_mortes()` rouba o que `Principal` ia mostrar.
- **Quem morre por uma arma só sai da lista no `horda.avancar()` seguinte.** Até lá aparece em `total()` e `posicoes()`.
- **Atributo novo por inimigo no núcleo** entra em quatro lugares: as listas de `configurar()`, `limpar()` e `remover()`, e um `push_back` em `adicionar()`. Esquecer um embaralha os inimigos ou lê memória errada. Índice também não é identidade: `remover()` troca o último de lugar.
- **Tiros procuram alvo até o tamanho de um especial.** Inimigo maior que `PORTE_ESPECIAL` precisa do tratamento à parte que o chefe tem em `avancar_tiros()`.
- **Números repetidos dos dois lados**, a mudar juntos: `Jogador.RAIO` e `RAIO_JOGADOR`; `Especiais.RAIO_ESCUDO` e o do C++; `SEMENTE`, `FOGO` e `LAMINA`; os papéis.
- **`configurar()` exige quantidades exatas de malhas.** Se `Salgadinhos.malhas()` não tiver `TIPOS` itens, ele registra o erro e volta sem montar nada; em seguida `definir_obstaculos()` escreve numa grade vazia e o jogo tende a fechar ao abrir. Se isso acontecer depois de mexer nos desenhos ou em `TIPOS`, procure o erro de `configurar` no console e confira se o C++ foi recompilado.
- **O lote da horda precisa de cor e dado por instância** (`_novo_lote()`): o C++ escreve 20 números por inimigo. A caixa fixa vai só até 40 do centro.
- **Na malha dos inimigos a UV é animação, não textura** (constantes no topo de `salgadinhos.gd`, lidas em `figura.gdshader`). Desenho sem ela fica parado.
- **Em `Fagulhas` e `Nevoa` a matriz da instância é a receita do voo.** O nó e os pais dele têm de ficar na origem, sem giro nem escala. Partícula tem cota (`Fagulhas.POR_QUADRO` e `MAXIMO`): aviso importante não pode depender só dela.
- **`horda.limpar()` não zera** vida inicial, fator de dano, anel, folha nem obstáculos. Quem cuida disso é `reiniciar()` e `Folha.desequipar()`.
- **`Mapa` usa sorteio de semente fixa.** Um sorteio a mais no meio muda todas as praças e carros seguintes; `passo_em()` depende da ordem das praças para o som do pé.
- **Em `Boneco.avancar()` a ordem importa:** a animação primeiro, depois skate, elástico, guardar e sentar corrigem os ossos. Gire osso só por `_girar()`; gravar a pose inteira a cada quadro deforma o braço com o tempo.
- **`py sons/gerar.py` sem nome refaz todos os sons**, inclusive os trocados por gravações em `sons/misturar.gd`. Passe sempre o nome.

## Testes

`testes/teste_jogo.gd` abre uma janela e roda com `Godot --path . --audio-driver Dummy -s testes/teste_jogo.gd`; não usa o progresso real. Arquivo novo pede `--import` antes. Para montar uma horda à mão, use antes `jogo.set_process(false)`: `definir_alvo()` roda a cada quadro.

Só uma parte: `teste_parte.gd -- inimigos` (comando no [AGENTS.md](../AGENTS.md)); `partida` roda todas.

- `_testar_controles()`: controles e tiro. `_testar_cartas()`: subir de nível, cartas, reinício. `_testar_troca()`: trocar as cartas. `_testar_especiais()`: o último nível de cada melhoria da loja. `_testar_horda()`: inimigos e modo de teste.
- `_testar_heroi_e_cidade()`, `_testar_animacoes()`: corpo, queda, obstáculos, estilingue, fagulhas. `_testar_novidades()`: cerco, chefe, baú, ímã, entregas, `ponto_livre()`.
- `_testar_poderes_e_fusoes()`: indica, sativa, baseado. `_testar_eventos_novos()`: esquiva, desafio, climas, Cozinheiro e Escudeiro.
- `_testar_novos_inimigos()`: Boleto, Boca Seca e água, Preguiça e Paranoia. `_testar_socorro()`: avião e fumaça.
- `_testar_pausa()`, `_testar_loja_na_pausa()`: modos e ouro. `_testar_loja()`: flor na entrega e bônus.
- `_testar_sons()`: todo som pedido existe na tabela. `_testar_armas_e_itens()`: comida, baú, morte, desenho dos itens.
- `native/testes/teste_nucleo.cpp`: regras do C++ e tempo por quadro com até 4000 inimigos.
