# Bud Brawl

Protótipo de jogo de celular no estilo Vampire Survivors, com humor sobre maconha sem promover o uso. Feito em Godot 4.8 com GDScript; a horda de inimigos é C++.

**Para mexer no jogo, comece pelo [AGENTS.md](AGENTS.md).** Ele diz qual guia ler para cada parte, e vale para pessoas e para agentes de IA.

## Montar em um computador novo

1. Instale o **Godot 4.8 estável**, na versão padrão (sem .NET).
2. Consiga os **arquivos compilados do C++**. O repositório não leva esses arquivos, e sem eles o jogo não abre: aparece `Identifier "Horda" not declared`.
   - Se você só vai mexer em GDScript, peça o `libbud_brawl.windows.template_debug.x86_64.dll` a quem já compilou e ponha na pasta `bin/`.
   - Se vai mexer em `native/`, compile (veja abaixo).
3. Importe os arquivos uma vez: abra o projeto no editor ou rode `godot --headless --path . --import`.
4. Jogue: aperte F5 no editor ou rode `godot --path .`.

Aqui e no AGENTS.md, `godot` é o programa do Godot 4.8. No Windows, use o que termina em `_console.exe`, que mostra os erros no terminal.

## Compilar o C++

Precisa das Build Tools do Visual Studio 2022 (com C++), de Python com SCons (`pip install scons`) e do [godot-cpp](https://github.com/godotengine/godot-cpp) na versão `10.0.1-stable`.

```powershell
$env:GODOT_CPP = 'C:/caminho/do/godot-cpp'
scons platform=windows arch=x86_64 target=template_debug
```

O resultado vai para `bin/`. Para exportar o jogo, compile também com `target=template_release`.

O Android pede ainda o Android SDK, o NDK 29.0.14206865 e o JDK 17. O `exportar.ps1` compila e exporta tudo de uma vez, mas os caminhos dentro dele são do computador em que o jogo nasceu: ajuste `$dev` antes de usar. O mesmo vale para o caminho do Visual Studio em `native/testes/rodar.cmd`.

## Testar

Só a parte que mudou, em segundos (sem nome, mostra a lista de partes):

```
godot --path . --audio-driver Dummy -s testes/teste_parte.gd -- skate pesca
```

Tudo, antes de gerar o APK e a versão de PC:

```
godot --path . --audio-driver Dummy -s testes/teste_jogo.gd
```

Abre uma janela, leva uns três minutos e termina com `0 falha(s)`.
