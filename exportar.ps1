# Compila o C++ e gera o executável do Windows em exportado/. Com -Android, gera também o APK.
param([switch]$Android)
$raiz = $PSScriptRoot
$dev = 'G:\godot-dev'
$env:ANDROID_HOME = "$dev\android-sdk"
$env:JAVA_HOME = "$dev\jdk-17"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "$dev\godot\editor_data\keystores\debug.keystore"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = 'androiddebugkey'
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = 'android'
$scons = "$dev\venv\Scripts\scons.exe"
$godot = "$dev\godot\Godot_v4.8-stable_win64_console.exe"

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
    & $godot --headless --path . --export-release Windows exportado/pc/BudBrawl.exe
    if ($LASTEXITCODE) { throw 'exportação do Windows falhou' }
    if (-not $Android) { return }
    & $godot --headless --path . --export-release Android exportado/android/BudBrawl.apk
    if ($LASTEXITCODE) { throw 'exportação do Android falhou' }
} finally {
    Pop-Location
}
