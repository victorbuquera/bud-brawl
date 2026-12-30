# Exportar o jogo (PC e Android)

Como gerar o `BudBrawl.exe` e o `BudBrawl.apk`. Feito para o computador em que o jogo nasceu, com tudo já instalado em `G:\godot-dev`. Em outro computador, veja antes o [README.md](../README.md).

## Onde ficam os arquivos

| Versão | Pasta | O que levar |
|---|---|---|
| PC | `exportado/pc/` | Os três arquivos juntos: `BudBrawl.exe`, `BudBrawl.pck` e a `.dll`. Só o `.exe` não abre |
| Android | `exportado/android/` | Só o `BudBrawl.apk`. O `.idsig` pode ser ignorado |

Exporte sempre nessas pastas. `pc-novo`, `pc-proxima` e `windows` são versões velhas. A pasta `exportado/` não vai para o GitHub.

## Só a versão de PC, com dois cliques

Feche o jogo e abra `Gerar versao de PC.bat`, na pasta do projeto. Ele chama o `exportar.ps1`, que compila o C++ e gera `exportado/pc/`; a janela fica aberta no fim com o resultado. Leva a pasta como está, com o que ainda não foi salvo no Git.

## Só o APK, com dois cliques

Abra `Gerar APK.bat`, na pasta do projeto. Ele chama `exportar.ps1 -SoApk`, que confere se falta algo no computador, compila o C++ e gera `exportado/android/BudBrawl.apk`, sem mexer na versão de PC. O jogo pode ficar aberto. O APK antigo só é trocado depois que a assinatura do novo é conferida. Leva a pasta como está, igual ao da versão de PC.

## Chave de assinatura

`Criar chave.bat` (`criar_chave.ps1`) cria, uma vez só, a chave que assina o APK: `G:\godot-dev\chaves\bud-brawl.keystore`, nome `budbrawl`. A senha é digitada por quem é dono do jogo e não fica gravada. Se a chave já existe, ele não mexe nela.

Com a chave no lugar, `exportar.ps1` pede a senha antes de compilar o APK; três erros e ele para sem gerar nada. Sem ela, usa a de teste e avisa. A chave e a senha nunca entram no Git: `*.keystore` e `*.jks` estão no `.gitignore`.

O roteiro completo, abaixo, ainda usa a chave de teste.

## Número da versão

Mora só em `config/version`, no `project.godot`. O menu Opções, a versão de PC e o APK (`version/name` vazio no `export_presets.cfg`) leem dali. Sobe um a cada leva de novidades (0.1, 0.2...), e a 1.0 é o lançamento. A 0.1 é a versão antiga que o Victor mandou para os amigos, sem número na tela; a 0.2 é a primeira que mostra.

## Antes de começar

1. **Escolha a versão.** O normal é a última salva no Git (`HEAD`). O roteiro abaixo exporta uma cópia limpa dela, então mudanças pela metade na pasta não entram no jogo.
2. **Feche o jogo.** Com o `BudBrawl.exe` aberto, a troca falha ou deixa sobras `.TMP` de 100 MB. Se quem abriu foi outra pessoa, espere; não feche por ela.
3. **O C++ mudou?** Se algo em `native/` mudou depois da última compilação, compile antes (veja "Quando o C++ muda"). Se não mudou, use os arquivos que já estão em `bin/`.

## Roteiro completo

No Git Bash, dentro da pasta do projeto. Leva cerca de dois minutos.

```bash
set -e
VERSAO=HEAD
G=/g/godot-dev/godot/Godot_v4.8-stable_win64_console.exe
M=exportado/montagem

# Para se o jogo estiver aberto
if tasklist | grep -qi budbrawl; then echo "Feche o jogo antes"; exit 1; fi

# Cópia limpa, com o C++ já compilado
rm -rf "$M"
mkdir -p "$M/jogo" "$M/pc" "$M/android" exportado/pc exportado/android
git archive "$VERSAO" | tar -x -C "$M/jogo"
cp bin/*.dll bin/*.so "$M/jogo/bin/"

# Importa e exporta
"$G" --headless --path "$M/jogo" --import
"$G" --headless --path "$M/jogo" --export-release Windows ../pc/BudBrawl.exe
"$G" --headless --path "$M/jogo" --export-debug Android ../android/BudBrawl.apk

# Só troca a versão antiga se as duas saíram
test -s "$M/pc/BudBrawl.pck"
test -s "$M/android/BudBrawl.apk"
cp "$M"/pc/* exportado/pc/
cp "$M"/android/* exportado/android/
rm -rf "$M"
git log -1 --format='Exportado: %h %s' "$VERSAO"
ls -la exportado/pc exportado/android
```

Salve como arquivo `.sh` ou rode com `bash`: colado direto no terminal, o `set -e` fecha a janela no primeiro erro.

Para testar mudanças que ainda não foram salvas no Git, use os comandos simples do [AGENTS.md](../AGENTS.md). Eles exportam a pasta como está.

## Conferir

PC, no mesmo Git Bash. Precisa abrir, mostrar quatro linhas `MEDIDA` e fechar sozinho:

```bash
exportado/pc/BudBrawl.exe --audio-driver Dummy -- --medir
```

APK. Precisa mostrar `Verifies`:

```bash
F=/g/godot-dev/android-sdk/build-tools/36.1.0/lib/apksigner.jar
/g/godot-dev/jdk-17/bin/java -jar "$(cygpath -m $F)" verify --verbose exportado/android/BudBrawl.apk
```

Isso prova que o APK está inteiro e assinado, não que roda bem. Isso só um celular mostra.

## Pôr no celular

1. Passe o `BudBrawl.apk` por cabo ou pelo Drive.
2. Toque nele no celular e autorize a instalação quando o Android pedir.
3. Já tem o jogo? Instale por cima, sem desinstalar: desinstalar apaga o progresso.

O APK é só para celulares de 64 bits (arm64), com Android 7 ou mais novo.

## Quando o C++ muda

No PowerShell, dentro da pasta do projeto:

```powershell
.\exportar.ps1 -Android
```

Ele compila o C++ para PC e Android e também exporta, mas a partir da pasta como está, com as mudanças não salvas. Por isso, para entregar uma versão, rode o roteiro completo depois.

## Cuidados

- **Não perca a chave de assinatura nem a senha** (veja "Chave de assinatura"). Com outra, o celular recusa instalar por cima, e é preciso desinstalar e perder o progresso. Os APKs até a versão 0.1 usam a de teste, `G:\godot-dev\godot\editor_data\keystores\debug.keystore`, e o identificador antigo: ficam no celular como outro aplicativo.
- **Não embuta os dados no `.exe` nem troque o ícone dele.** O antivírus já acusou algo na pasta, e assim o programa fica idêntico ao modelo do Godot.
- O APK atual é para teste, não para a Play Store. Publicar pede assinatura própria e outro formato.

## Se der errado

| O que aparece | O que fazer |
|---|---|
| `Identifier "Horda" not declared` | Faltam os arquivos compilados em `bin/`. Copie ou compile |
| Som, ícone ou modelo novo não aparece | Faltou o passo `--import` |
| O jogo abre sem uma mudança recente | Ela não estava salva no Git. O roteiro só leva o que está |
| O celular recusa instalar por cima | A assinatura é outra. Veja "Cuidados" |
