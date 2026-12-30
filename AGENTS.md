# Bud Brawl: mapa do projeto

Comece por aqui, seja você uma pessoa ou um agente de IA. Esta página diz qual guia ler para cada tarefa, para ninguém precisar ler o código inteiro.

Bud Brawl é um jogo de celular (Android primeiro; roda também no PC) no estilo Vampire Survivors. O Bud anda por um bairro, as armas atacam quase sozinhas e uma horda de salgadinhos aperta. Entre as partidas há o dispensário, com loja e estufa, e a cidade para passear. Godot 4.8 com GDScript; a horda é C++.

## O que ler

Se a pasta tiver um `PASSAGEM.md`, leia primeiro: ele diz onde o trabalho parou e o que está pela metade. Ele e o `IDEIAS.md` ficam só no computador do dono do projeto, fora do GitHub.

Depois, só o guia da parte em que você vai mexer:

| Vai mexer em | Leia |
|---|---|
| Bud, controles, câmera, inimigos, chefes, clima, entregas, itens do chão, cartas, C++ da horda | [docs/partida.md](docs/partida.md) |
| Armas, níveis, combos e fusões | [docs/armas.md](docs/armas.md) |
| Passeio: bairro, vizinhos, figurantes, pesca, skate, basquete, piquenique, polícia, mapa | [docs/cidade.md](docs/cidade.md) |
| Dispensário: melhorias, estufa, minigame de cuidar, aquário e tudo o que fica gravado | [docs/loja-e-estufa.md](docs/loja-e-estufa.md) |
| Placar, cartões, avisos, menus, ícones, sons e música | [docs/tela-e-som.md](docs/tela-e-som.md) |
| O que cada arma, clima, item e combo faz, com os números | [REGRAS.md](REGRAS.md) |
| Gerar a versão de PC e o APK para entregar | [docs/exportar.md](docs/exportar.md) |
| Montar o projeto em um computador novo | [README.md](README.md) |

Cada guia traz a lista de arquivos, como a parte funciona, receitas para as mudanças comuns, cuidados e testes.

## Como tudo se encaixa

- A única cena é `cenas/principal.tscn`, que carrega `scripts/principal.gd`. A classe `Principal` cria todo o resto por código. Não há autoloads.
- `Principal` é a partida e também a porta para os outros lugares: a cidade (`passeio.gd`), o dispensário (`loja.gd`) e o que fica gravado (`progresso.gd`).
- **Há um relógio só.** `Principal._process()` chama `avancar(dt)` de cada parte, sempre na mesma ordem. Em pausa, com a loja aberta ou na escolha de carta, ele volta antes e a partida para inteira. Regra de jogo vai em `avancar(dt)`; `_process()` próprio, só para enfeite, som contínuo e as telas da loja.
- Quem precisa do resto do jogo recebe `jogo`, que é a `Principal`: `jogo.jogador`, `jogo.horda`, `jogo.tela`, `jogo.sons`, `jogo.fagulhas`, `jogo.progresso`.
- `Principal.reiniciar()` devolve tudo ao começo. Quem guarda estado durante a partida tem um `limpar()` chamado ali.
- A horda (inimigos, tiros, gemas e ouro) é a classe `Horda`, em C++. O GDScript só faz pedidos a ela, com posições em `Vector2(x, z)`.
- Peças usadas por todo lado: `malha.gd` (desenhos 3D feitos por código), `fagulhas.gd` (partículas), `sons.gd` (efeitos sonoros) e `tela.gd` (avisos, cores e estilo dos textos).

## Vale para o projeto inteiro

- Nomes, comentários e textos em português. Um `class_name` por arquivo; no topo, um comentário `##` diz o que o script faz.
- Números de equilíbrio ficam em constantes e tabelas no topo do script, não no meio do código.
- **O que é gravado não muda de ordem.** Listas e `enum` que o progresso guarda por posição só crescem no fim. Quem já joga não pode perder nada.
- Arquivo novo (script, som, ícone, modelo) só existe para o jogo depois de importar. Ícone SVG pede ainda `mipmaps/generate=true` no `.import`.
- A física do Godot está desligada. O que bloqueia a passagem são retângulos, no máximo 255, conferidos por `horda.afastar()`.
- `testes/teste_jogo.gd`, `principal.gd`, `loja.gd`, `tela.gd`, `progresso.gd` e, na cidade, `passeio.gd` recebem mudança de quase todo lado. Se houver mais gente trabalhando, combine antes de mexer neles.

## Comandos

Rode na pasta do projeto. `godot` é o Godot 4.8; no Windows, use o programa que termina em `_console.exe`. No computador em que o jogo nasceu, ele fica em `G:\godot-dev\godot\Godot_v4.8-stable_win64_console.exe`.

| Para | Comando |
|---|---|
| Importar, sempre que houver arquivo novo | `godot --headless --path . --import` |
| Testar só o que mudou, por nome (sem nome, mostra a lista) | `godot --path . --audio-driver Dummy -s testes/teste_parte.gd -- skate pesca` |
| Testar tudo, só antes de gerar o APK e a versão de PC (abre uma janela, uns 3 minutos) | `godot --path . --audio-driver Dummy -s testes/teste_jogo.gd` |
| Jogar | `godot --path .` |
| Exportar para o PC | `godot --headless --path . --export-release Windows exportado/pc/BudBrawl.exe` |
| Exportar para o Android | `godot --headless --path . --export-debug Android exportado/android/BudBrawl.apk` |
| Medir o desempenho | `exportado/pc/BudBrawl.exe --audio-driver Dummy -- --medir` |

Os testes não tocam no progresso de quem joga e gravam fotos em `user://capturas`. Compilar o C++: [README.md](README.md).

## Decisões do jogo

Já foram tomadas. Não desfaça sem perguntar.

- Toda planta do jogo é maconha e o negócio é legalizado: loja ou dispensário, nunca "boca de fumo". O jogo não promove o uso.
- O jogo começa simples e libera partes aos poucos, cada uma com uma jogabilidade própria.
- As armas combinam entre si. Personagem novo, só com arma principal inédita.
- Todo nível de arma dá um bônus, escrito na carta.
- Entregas são de flores, não de comida.
- O que se planta não trava o movimento.
- O primeiro desafio do baú é curto, e a zona mostra um contador.
- O objeto de uma melhoria da loja muda em todo nível e mostra o que a melhoria é.
- A Quantum Board fica reta e acima da planta. O minigame da estufa só começa no botão.
- Na cidade, fumar e passar o tempo são duas opções separadas: fumar não muda a hora.
- O herói continua o atual. Para gente nova, a preferência é por modelos prontos e animados.
- O tucunaré fica no lago da cidade.
- Referências de séries são discretas, com nomes e visual próprios.
- Jogo grátis no Android, com compras únicas (pacote de apoiador e expansões). Anúncio, só em vídeo opcional e se a rede aprovar o tema. Sem moeda comprada, assinatura nem caixa surpresa paga. A polícia só passa de viatura; missões com ela ficam para depois.

## Regras de trabalho

- Commit e envio ao GitHub só quando a pessoa que pediu o trabalho mandar, a cada vez.
- Escolha sua que ninguém pediu (nome, preço, taxa, tempo): conte ao entregar.
- Mudança visual: confira em foto, em pé e deitado, antes de dizer que está pronta.
- Se alguém não entende um objeto do jogo, refaça o desenho em vez de explicar melhor.

## Antes de terminar

1. Rode os testes da parte que mudou, com `testes/teste_parte.gd`. O fim certo é `0 falha(s)`. A rodada completa fica para logo antes de gerar o APK e a versão de PC. Teste novo em `teste_jogo.gd` entra também na tabela `PARTES` de `teste_parte.gd`.
2. Atualize o guia da parte em que mexeu: arquivo novo entra na tabela, e receita que mudou também muda lá. Mudou regra ou número do jogo: `REGRAS.md`.
3. Se houver `PASSAGEM.md`, anote o que ficou pela metade e o próximo passo.
4. Confira se todo script está em algum guia. Este comando (Git Bash) não pode mostrar nada:

```bash
for f in scripts/*.gd; do grep -rqF "\`$(basename "$f")\`" docs || echo "falta no guia: $f"; done
```
