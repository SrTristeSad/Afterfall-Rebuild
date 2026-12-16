@echo off
setlocal
cd /d "%~dp0"
where git >nul 2>&1 || (echo Instale Git para atualizar. & exit /b 1)
git rev-parse --is-inside-work-tree >nul 2>&1 || (echo Execute na pasta clonada do Afterfall-Rebuild. & exit /b 1)
git diff --quiet || (echo Existem alteracoes locais. Salve-as antes de atualizar. & exit /b 1)
git diff --cached --quiet || (echo Existem alteracoes preparadas para commit. Atualizacao cancelada. & exit /b 1)
git pull --ff-only
exit /b %errorlevel%
