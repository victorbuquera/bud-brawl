@echo off
rem Dois cliques criam a chave de assinatura do jogo. So precisa uma vez.
title Criar a chave de assinatura do Bud Brawl
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0criar_chave.ps1"
echo.
pause
