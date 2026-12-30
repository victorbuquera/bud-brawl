@echo off
rem Dois cliques geram o APK em exportado\android. Nao mexe na versao de PC.
title Gerar o APK do Bud Brawl
cd /d "%~dp0"
echo Gerando o APK para o celular. Leva alguns minutos, deixe esta janela aberta.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0exportar.ps1" -SoApk
set SAIDA=%errorlevel%
echo.
if "%SAIDA%"=="0" (
  echo PRONTO. O APK esta aqui:
  for %%A in ("%~dp0exportado\android\BudBrawl.apk") do echo   %%~fA  [%%~tA]
  echo Passe para o celular e instale por cima, sem desinstalar, para nao perder o progresso.
) else (
  echo DEU ERRO. O APK novo nao foi gerado. Copie o texto acima e mande para o Claude.
)
echo.
pause
