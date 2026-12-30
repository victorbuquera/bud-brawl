# Cria a chave que assina o APK, fora da pasta do projeto. A senha é digitada aqui
# e não fica gravada em lugar nenhum. Nunca troca uma chave que já existe.
param([string]$Arquivo = 'G:\godot-dev\chaves\bud-brawl.keystore')
$keytool = 'G:\godot-dev\jdk-17\bin\keytool.exe'

function Read-Senha([string]$texto) {
    $s = Read-Host $texto -AsSecureString
    return (New-Object System.Management.Automation.PSCredential 'x', $s).GetNetworkCredential().Password
}

if (Test-Path -LiteralPath $Arquivo) {
    Write-Host "A chave já existe e não foi mexida: $Arquivo"
    exit 0
}
if (-not (Test-Path -LiteralPath $keytool)) {
    Write-Host "Não dá para criar a chave. Falta no computador: $keytool"
    exit 2
}

Write-Host 'Vamos criar a chave que prova que o jogo é seu.'
Write-Host 'Invente uma senha com 10 letras ou mais. Use só letras sem acento, números, ponto e traço.'
Write-Host 'Enquanto você digita, aparecem asteriscos ou nada. É assim mesmo.'
Write-Host 'Não mande essa senha para ninguém, nem para o Claude.'
Write-Host ''
while ($true) {
    $senha = Read-Senha 'Senha nova'
    if ($senha -cnotmatch '^[A-Za-z0-9._-]{10,}$') {
        Write-Host 'Essa não serve: são 10 ou mais, só letras sem acento, números, ponto e traço.'
        continue
    }
    if ($senha -cne (Read-Senha 'Digite de novo')) {
        Write-Host 'As duas ficaram diferentes. Vamos de novo.'
        continue
    }
    break
}

New-Item -ItemType Directory -Force (Split-Path $Arquivo) | Out-Null
$env:BUD_SENHA = $senha
try {
    # O nome fica visível dentro do APK, por isso não leva nada pessoal.
    & $keytool -genkeypair -keystore $Arquivo -storetype PKCS12 -alias budbrawl -keyalg RSA -keysize 4096 -validity 18250 -dname 'CN=Bud Brawl' -storepass:env BUD_SENHA -keypass:env BUD_SENHA
    if ($LASTEXITCODE) { Write-Host 'DEU ERRO. A chave não foi criada. Copie o texto acima e mande para o Claude.'; exit 1 }
    & $keytool -list -keystore $Arquivo -alias budbrawl -storepass:env BUD_SENHA | Out-Null
    if ($LASTEXITCODE) { Write-Host 'DEU ERRO. A chave foi criada, mas não abriu com a senha.'; exit 1 }
} finally {
    Remove-Item Env:BUD_SENHA -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host 'PRONTO. A sua chave está aqui:'
Write-Host "  $Arquivo"
Write-Host ''
Write-Host 'Faça agora, antes de fechar:'
Write-Host '  1. Copie esse arquivo para um pendrive ou outro lugar só seu.'
Write-Host '  2. Guarde a senha em um lugar seguro, separado do arquivo.'
Write-Host 'Sem os dois, não dá para atualizar o jogo no celular de quem já instalou.'
