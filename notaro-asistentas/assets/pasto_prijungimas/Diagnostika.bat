@echo off
rem Pasto konektoriaus patikra: sukuria diagnostika.txt darbalaukyje ir ji atidaro.
echo Tikrinama, palaukite iki minutes...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Diagnostika.ps1"
