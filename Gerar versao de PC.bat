@echo off
rem Dois cliques geram a versao de PC em exportado\pc. Nao gera o APK.
title Gerar a versao de PC do Bud Brawl
cd /d "%~dp0"
"%SystemRoot%\System32\tasklist.exe" /fi "imagename eq BudBrawl.exe" | "%SystemRoot%\System32\find.exe" /i "BudBrawl.exe" >nul
if not errorlevel 1 (
  echo O jogo esta aberto. Feche o Bud Brawl e abra este arquivo de novo.
  goto fim
)
echo Gerando a versao de PC. Leva alguns minutos, deixe esta janela aberta.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0exportar.ps1"
set SAIDA=%errorlevel%
echo.
if not "%SAIDA%"=="0" (
  echo DEU ERRO. A versao nao foi gerada direito. Copie o texto acima e mande para o Claude.
) else (
  echo PRONTO. O jogo esta em exportado\pc\BudBrawl.exe
)
:fim
echo.
pause
