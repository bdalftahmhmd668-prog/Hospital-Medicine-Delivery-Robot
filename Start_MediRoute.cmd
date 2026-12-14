@echo off
cd /d "%~dp0"
set "SWI=swipl.exe"
if exist "%ProgramFiles%\swipl\bin\swipl.exe" set "SWI=%ProgramFiles%\swipl\bin\swipl.exe"
"%SWI%" -q -s server.pl -g start -t halt
if errorlevel 1 pause
