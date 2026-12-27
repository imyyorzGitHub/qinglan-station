@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Local ZIP parts only. No downloads, installation, or changes to the system.
rem Run from an extracted folder. Does not start the game or overwrite a ZIP.
pushd "%~dp0" || exit /b 1
set "archive=Windbell-0.1.0-Windows.zip"
if exist "%archive%" goto exists
if exist "Windbell-Windows" goto exists
for %%i in (01 02 03 04 05 06) do if not exist "data\%%i.part" goto fail
echo Unpacking Windbell for Windows...
copy /b "data\01.part"+"data\02.part"+"data\03.part"+"data\04.part"+"data\05.part"+"data\06.part" "%archive%" >nul
if errorlevel 1 goto fail
for %%i in ("%archive%") do if not "%%~zi"=="224623635" goto fail
if not exist "%SystemRoot%\System32\tar.exe" goto zip
"%SystemRoot%\System32\tar.exe" -xf "%archive%"
if errorlevel 1 goto zip
if not exist "Windbell-Windows\Windbell.exe" goto fail
if not exist "Windbell-Windows\Windbell.pck" goto fail
echo Ready. Open Windbell-Windows and double-click Windbell.exe.
goto done
:zip
echo Ready. Extract "%archive%", then open Windbell-Windows and double-click Windbell.exe.
goto done
:exists
echo Existing files found. To unpack again, use a fresh folder.
goto failcode
:fail
echo Could not create the ZIP. Extract the complete download to a fresh folder and retry.
:failcode
popd
if /i not "%~1"=="--check" pause
exit /b 1
:done
popd
if /i not "%~1"=="--check" pause
exit /b 0
