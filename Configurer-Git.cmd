@echo off
setlocal
cd /d "%~dp0"
git rev-parse --show-toplevel || goto erreur
git config --local core.hooksPath .githooks || goto erreur
git config --local pull.ff only || goto erreur
echo Protection locale de main activee pour ce depot.
pause
exit /b 0
:erreur
echo Verifier l'installation de Git et ouvrir ce fichier depuis le clone du depot.
pause
exit /b 1
