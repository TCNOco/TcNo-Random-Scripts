@echo off
setlocal enabledelayedexpansion

REM =============================================
REM  Cwebp Windows Context Menu (Right-Click)
REM  Converts images to WebP in-place, quality 95
REM
REM  Usage:
REM    Double-click to install context menu
REM    Add_Cwebp_Context_Menu.cmd /install
REM    Add_Cwebp_Context_Menu.cmd /remove
REM
REM  Created by Wesley Pyburn (TroubleChute)
REM  https://github.com/TcNoco/TcNo-Random-Scripts
REM =============================================

set "quality=95"
set "log=%TEMP%\cwebp_convert.log"

REM --- Check for cwebp in PATH ---
where cwebp >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] cwebp not found in PATH.
    echo Download: https://developers.google.com/speed/webp/download
    echo Place cwebp.exe in a folder that is in your PATH, or add its folder to PATH.
    pause
    exit /b 1
)

REM --- Route based on argument ---
if /i "%~1"=="/install" goto :install
if /i "%~1"=="/remove"  goto :remove
if /i "%~1"=="/uninstall" goto :remove
if not "%~1"=="" (
    if exist "%~1" goto :convert
)

REM Default: show menu / install
echo ======================================
echo  Cwebp Context Menu Installer
echo ======================================
echo.
echo   [1] Install context menu
echo   [2] Remove context menu
echo   [3] Exit
echo.
choice /c 123 /n /m "Choose: "
if errorlevel 3 exit /b
if errorlevel 2 goto :remove
if errorlevel 1 goto :install
exit /b

REM =============================================
REM  Convert a single file
REM =============================================
:convert
set "infile=%~1"
set "outfile=%~dpn1.webp"

REM Write log header
> "%log%" (
    echo =============================================
    echo  Cwebp Convert Log %date% %time%
    echo =============================================
    echo Script: %~dpnx0
    echo Arg 1 : %~1
    echo InFile: !infile!
    echo OutFile: !outfile!
    echo Quality: %quality%
    echo.
)

REM Log and check cwebp location
>>"%log%" echo --- cwebp location ---
>>"%log%" where cwebp
>>"%log%" echo.

REM Show on screen
echo =============================================
echo  Cwebp Converter
echo =============================================
echo Input : %~nx1
echo Output: %~n1.webp
echo.

REM Run cwebp - output to both screen and log
>>"%log%" echo --- cwebp command ---
>>"%log%" echo cwebp -q %quality% "!infile!" -o "!outfile!"
>>"%log%" echo.

echo Running cwebp...
cwebp -q %quality% "!infile!" -o "!outfile!" 1>>"%log%" 2>>&1

REM Check result
if !errorlevel! equ 0 (
    >>"%log%" echo.
    >>"%log%" echo [OK] Conversion complete.
    >>"%log%" echo Output file size: 
    >>"%log%" if exist "!outfile!" (for %%A in ("!outfile!") do echo     %%~zA bytes) else (echo     File not created!)
    echo.
    echo [OK] Conversion complete.
) else (
    >>"%log%" echo.
    >>"%log%" echo [FAIL] cwebp exited with code !errorlevel!
    echo.
    echo [FAIL] cwebp exited with code !errorlevel!
)

echo.
echo Log: %log%
timeout /t 5 /nobreak >nul
goto :eof

REM =============================================
REM  Install context menu entries
REM =============================================
:install
echo Installing Cwebp context menu...

set "scriptPath=%~dpnx0"

for %%e in (.png .jpg .jpeg) do (
    echo   Registering %%e...

    REM Label and icon
    reg add "HKCU\Software\Classes\SystemFileAssociations\%%e\shell\ConvertToWebP" /ve /t REG_SZ /d "Convert to WebP (%quality%%%)" /f >nul 2>&1
    reg add "HKCU\Software\Classes\SystemFileAssociations\%%e\shell\ConvertToWebP" /v "Icon" /t REG_SZ /d "imageres.dll,-5314" /f >nul 2>&1

    REM Command - "" inside quoted /d value = literal double-quote
    reg add "HKCU\Software\Classes\SystemFileAssociations\%%e\shell\ConvertToWebP\command" /ve /t REG_SZ /d "cmd /c ""!scriptPath!"" ""%%1""" /f >nul 2>&1

    if !errorlevel! equ 0 (
        echo     [OK]
    ) else (
        echo     [FAIL]
    )
)

echo.
echo Done. Right-click a PNG/JPG/JPEG file and select "Convert to WebP (%quality%%%)"
pause
goto :eof

REM =============================================
REM  Remove context menu entries
REM =============================================
:remove
echo Removing Cwebp context menu...

for %%e in (.png .jpg .jpeg) do (
    reg delete "HKCU\Software\Classes\SystemFileAssociations\%%e\shell\ConvertToWebP" /f >nul 2>&1
    if !errorlevel! equ 0 (
        echo   [OK] Removed %%e
    ) else (
        echo   [OK] %%e was not registered (or already removed)
    )
)

echo.
echo Done. Context menu entries removed.
pause
goto :eof
