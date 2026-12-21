
REM In some environments, the system may treat the current script as cmd execution instead of batch execution.
REM So just delete all REM in this script on those systems
REM Run the following command as an administrator in Windows cmd to register the default opening program for the asciio file suffix.
REM assoc .asciio=asciio
REM ftype asciio="D:\msys64\ucrt64_bash.bat" %1

@echo off
rem ====== Configuration area (modify according to your installation path) ======
set "MSYS2_ROOT=D:\msys64"
set "DEBUG=0"    rem Set to 1 to output debugging information
rem ============================================

rem === 强行开启 Windows 当前主机的控制台虚拟终端颜色解析(VT100 兼容模式) ===
reg add "HKCU\Console" /v "VirtualTerminalLevel" /t REG_DWORD /d 1 /f >nul 2>&1

rem Preserves the current Windows working directory at the time of the call（%CD% not modified）
rem Key environment variables (to be set before starting bash)
set "MSYSTEM=UCRT64"
set "CHERE_INVOKING=1"
set "MSYS2_PATH_TYPE=inherit"
set "PATH=%MSYS2_ROOT%\ucrt64\bin;%MSYS2_ROOT%\usr\bin;%PATH%"

rem Force Windows console to use UTF-8 (conhost)
chcp 65001 >nul

rem Explicitly require the use of UTF-8 locale to avoid some programs falling back to ANSI/GBK
set "LANG=zh_CN.UTF-8"
rem === LC_ALL这里不要覆盖，不然后面设置的所有locale变量都会失效 ===
REM set "LC_ALL=zh_CN.UTF-8"

if "%DEBUG%"=="1" (
  echo [wrapper] MSYS2_ROOT=%MSYS2_ROOT%
  echo [wrapper] CWD=%CD%
  echo [wrapper] MSYSTEM=%MSYSTEM%
  echo [wrapper] PATH=%PATH%
  echo [wrapper] LANG=%LANG% LC_ALL=%LC_ALL%
)

rem === Interactive modes ===
rem No parameters: open mintty and also keep this terminal as interactive bash.
rem --mintty: open mintty only.
rem --console: use only the old interactive bash in the current terminal.
if "%~1"=="" goto :run_both
if /I "%~1"=="--mintty" goto :run_mintty
if /I "%~1"=="--console" goto :run_console

rem === With parameters: execute asciio to open the file ===
set "APP=asciio"
set "WIN_FILE=%~1"
set "MSYS_FILE=%WIN_FILE:\=/%"

if "%DEBUG%"=="1" (
    echo [wrapper] WIN_FILE=%WIN_FILE%
    echo [wrapper] MSYS_FILE=%MSYS_FILE%
    echo [wrapper] APP=%APP%
)

rem Enter the MSYS2 login environment, execute the command once and exit
start "" "%MSYS2_ROOT%\usr\bin\bash.exe" --login -c "%APP% \"%MSYS_FILE%\""
exit /b %ERRORLEVEL%

:run_mintty
if exist "%MSYS2_ROOT%\usr\bin\mintty.exe" (
    start "" "%MSYS2_ROOT%\usr\bin\mintty.exe" -i "/ucrt64.ico" -t "UCRT64" "/usr/bin/bash.exe" -l -i
    exit /b 0
)

rem Fallback when mintty is not installed
"%MSYS2_ROOT%\usr\bin\bash.exe" --login -i
exit /b %ERRORLEVEL%

:run_console
"%MSYS2_ROOT%\usr\bin\bash.exe" --login -i
exit /b %ERRORLEVEL%

:run_both
if exist "%MSYS2_ROOT%\usr\bin\mintty.exe" (
    start "" "%MSYS2_ROOT%\usr\bin\mintty.exe" -i "/ucrt64.ico" -t "UCRT64" "/usr/bin/bash.exe" -l -i
)
"%MSYS2_ROOT%\usr\bin\bash.exe" --login -i
exit /b %ERRORLEVEL%

