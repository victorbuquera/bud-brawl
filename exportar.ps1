# Compila o C++ e gera o executável do Windows em exportado/. Com -Android, gera também o APK.
# Com -SoApk, gera só o APK e não mexe em exportado/pc.
param([switch]$Android, [switch]$SoApk)
if ($SoApk) { $Android = $true }
$raiz = $PSScriptRoot
$dev = 'G:\godot-dev'
$env:ANDROID_HOME = "$dev\android-sdk"
$env:JAVA_HOME = "$dev\jdk-17"
# Com a chave do dono (Criar chave.bat), a senha é pedida mais abaixo. Sem ela, vale a de teste.
$chave = "$dev\chaves\bud-brawl.keystore"
$chaveDoDono = Test-Path -LiteralPath $chave
if ($chaveDoDono) {
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = $chave
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = 'budbrawl'
} else {
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "$dev\godot\editor_data\keystores\debug.keystore"
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = 'androiddebugkey'
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = 'android'
}
$scons = "$dev\venv\Scripts\scons.exe"
$godot = "$dev\godot\Godot_v4.8-stable_win64_console.exe"

if ($Android) {
    $modelos = "$dev\godot\editor_data\export_templates\4.8.stable"
    $faltam = @()
    foreach ($peca in @(
        @('Godot 4.8', $godot),
        @('compilador do C++ (scons)', $scons),
        @('Java 17', "$env:JAVA_HOME\bin\java.exe"),
        @('SDK do Android', $env:ANDROID_HOME),
        @('ferramentas do SDK do Android (build-tools 36.1.0)', "$env:ANDROID_HOME\build-tools\36.1.0\lib\apksigner.jar"),
        @('NDK do Android 29.0.14206865', "$env:ANDROID_HOME\ndk\29.0.14206865"),
        @('modelo do Android para o Godot 4.8', "$modelos\android_release.apk"),
        @('chave de assinatura do APK (não crie outra: o celular recusaria instalar por cima)', $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH)
    )) {
        if (-not (Test-Path -LiteralPath $peca[1])) { $faltam += "  - $($peca[0]): $($peca[1])" }
    }
    if ($faltam) {
        Write-Host 'Não dá para gerar o APK. Falta no computador:'
        $faltam | ForEach-Object { Write-Host $_ }
        exit 2
    }
    if ($chaveDoDono) {
        # Confere antes de compilar, para não descobrir a senha errada só no fim.
        for ($vez = 1; ; $vez++) {
            $s = Read-Host 'Senha da chave do jogo' -AsSecureString
            $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = (New-Object System.Management.Automation.PSCredential 'x', $s).GetNetworkCredential().Password
            & "$env:JAVA_HOME\bin\keytool.exe" -list -keystore $chave -alias budbrawl -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD *> $null
            if (-not $LASTEXITCODE) { break }
            if ($vez -ge 3) { Write-Host 'Senha errada três vezes. Nada foi gerado.'; exit 3 }
            Write-Host 'Senha errada. Tente de novo.'
        }
    } else {
        Write-Host 'Aviso: este APK sai com a chave de teste. Para usar a sua, abra antes o "Criar chave.bat".'
    }
}

Push-Location $raiz
try {
    foreach ($alvo in 'template_debug', 'template_release') {
        & $scons platform=windows arch=x86_64 target=$alvo -j10
        if ($LASTEXITCODE) { throw "C++ do Windows falhou ($alvo)" }
        if (-not $Android) { continue }
        & $scons platform=android arch=arm64 target=$alvo ndk_version=29.0.14206865 -j10
        if ($LASTEXITCODE) { throw "C++ do Android falhou ($alvo)" }
    }
    New-Item -ItemType Directory -Force exportado\pc, exportado\android | Out-Null
    & $godot --headless --path . --import
    if ($LASTEXITCODE) { throw 'importação falhou' }
    if (-not $SoApk) {
        & $godot --headless --path . --export-release Windows exportado/pc/BudBrawl.exe
        if ($LASTEXITCODE) { throw 'exportação do Windows falhou' }
    }
    if (-not $Android) { return }
    # Sai com outro nome e só troca o APK antigo depois de conferir a assinatura.
    $novo = 'exportado\android\BudBrawl-novo.apk'
    Remove-Item $novo, "$novo.idsig" -ErrorAction SilentlyContinue
    & $godot --headless --path . --export-release Android exportado/android/BudBrawl-novo.apk
    if ($LASTEXITCODE -or -not (Test-Path $novo)) { throw 'exportação do Android falhou' }
    & "$env:JAVA_HOME\bin\java.exe" -jar "$env:ANDROID_HOME\build-tools\36.1.0\lib\apksigner.jar" verify $novo
    if ($LASTEXITCODE) { throw 'o APK saiu sem assinatura válida' }
    Move-Item -Force $novo exportado\android\BudBrawl.apk -ErrorAction Stop
    if (Test-Path "$novo.idsig") { Move-Item -Force "$novo.idsig" exportado\android\BudBrawl.apk.idsig }
} finally {
    Pop-Location
}
