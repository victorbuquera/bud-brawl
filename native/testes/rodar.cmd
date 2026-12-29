@echo off
call G:\BuildTools\2022\VC\Auxiliary\Build\vcvars64.bat >nul
if not exist "%TEMP%\bud-brawl-testes" mkdir "%TEMP%\bud-brawl-testes"
cl /nologo /std:c++17 /O2 /EHsc /W4 /utf-8 "%~dp0teste_nucleo.cpp" "%~dp0..\src\horda_nucleo.cpp" /Fo"%TEMP%\bud-brawl-testes\\" /Fe"%TEMP%\bud-brawl-testes\teste.exe" || exit /b 1
"%TEMP%\bud-brawl-testes\teste.exe"
