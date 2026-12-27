@echo off
REM Compilation script for PriceScraper-XP. 
REM This script downloads: 
REM - R-YaTian's CPython3.8.20WinXP (Python 3.8.20 modified for XP compatibility)
REM - R-YaTian's CPython3.8.20WinXP's Pillow (modified PIL for XP support)
REM - Downloads and compiles Greenlet 1.1.3
REM - Downloads and extracts Alex313031's node-legacy (modern Node.js for XP). Replaces Playwright's JavaScript driver
REM - Installs a modified Nuitka 4.3.4 with XP compatibility (its bootloader wasn't compatible with XP)
REM - Copies x86 XP UCRT DLLs from the Windows SDK
REM - Once compiled, copies DLLs, and swaps Node.js
REM
REM The final EXE will be under the PriceScraperGUI.dist\[gui/main].dist\[gui/main].exe
REM For the EXE to work every other file and folder has to be copied. 

choice /c yn /m "Type y to install all modules, or n to compile directly (if you already have modules installed): "
if errorlevel 2 goto askfile
if errorlevel 1 goto installmodules

:installmodules
if not exist ".venv" (
    echo Cleaning up, warning messages are normal if there are no previous build folders. 
    rmdir /s /q .venv
    mkdir wheels
    echo Creating venv... 
    py -3.8 -m venv .venv
)
call .venv\Scripts\activate.bat
echo Installing pure Python dependencies... 
python -m pip install -r PriceScraper\requirements.txt
if not exist "wheels\pillow-11.0.38-cp38-cp38-win32.whl" (
    echo Downloading Pillow... 
    curl "https://github.com/R-YaTian/CPython3.8.20WinXP/releases/download/v3.8.20_final/pillow-11.0.38-cp38-cp38-win32.whl" -o wheels\pillow-11.0.38-cp38-cp38-win32.whl -L
)
echo Installing Pillow... 
python -m pip install "wheels\pillow-11.0.38-cp38-cp38-win32.whl"

if not exist "wheels\greenlet-1.1.3-cp38-cp38-win32.whl" (
    echo Downloading, compiling and installing greenlet...
    set _CL_=/D_USING_V110_SDK71_ /Zc:threadSafeInit-
    set "_LINK_=/SUBSYSTEM:WINDOWS,5.01 /OSVERSION:5.01"
    python -m pip wheel --no-binary greenlet -w wheels "greenlet==1.1.3"
)
python -m pip install --force-reinstall --no-deps "wheels\pillow-11.0.38-cp38-cp38-win32.whl" "wheels\greenlet-1.1.3-cp38-cp38-win32.whl"
python -m pip install --force-reinstall chardet

python -m pip uninstall -y agentmail pydantic pydantic-core
set _CL_=
set _LINK_=
echo Installing patched Nuitka...
python -m pip install "nuitka-4.3.4-xp.tar.gz"
if not exist "wheels\nodejs-xp.zip" (
    echo Downloading XP Node.js...
    curl -L -o wheels\nodejs-xp.zip "https://github.com/Alex313031/node-legacy/releases/download/v24.24.0/node-v24.24.0-win-x86.zip"
)
echo Extracting XP Node.js...
tar -xf wheels\nodejs-xp.zip -C wheels
copy /Y "wheels\node-v24.24.0-win-x86\node.exe" ".\wheels\node.exe"
rmdir /s /q "wheels\node-v24.24.0-win-x86"

echo Copying XP UCRT DLLs from the Windows SDK...
mkdir wheels\ucrt

if exist "C:\Program Files (x86)\Windows Kits\10\Redist\ucrt\DLLs\x86\ucrtbase.dll" (
    copy /Y "C:\Program Files (x86)\Windows Kits\10\Redist\ucrt\DLLs\x86\*.dll" "wheels\ucrt\"
) else (
    for /d %%d in ("C:\Program Files (x86)\Windows Kits\10\Redist\10.*") do (
        if exist "%%d\ucrt\DLLs\x86\ucrtbase.dll" copy /Y "%%d\ucrt\DLLs\x86\*.dll" "wheels\ucrt\"
    )
)

if not exist "wheels\python-embed.zip" (
    echo Downloading and extracting vcruntime140.dll...
    curl -L -o wheels\python-embed.zip "https://github.com/R-YaTian/CPython3.8.20WinXP/releases/download/v3.8.20_final/python-3.8.20-embed-win32.zip"
)
tar -xf wheels\python-embed.zip -C wheels\ucrt vcruntime140.dll
deactivate
goto askfile

:askfile
call .venv\Scripts\activate.bat
set "_CL_=/MD /D_USING_V110_SDK71_ /D_WIN32_WINNT=0x0502 /Zc:threadSafeInit-"
set "_LINK_=/SUBSYSTEM:CONSOLE,5.01 /OSVERSION:5.01"
set "PYTHONPATH=PriceScraper"


choice /c yn /m "Type y to compile the GUI, or n to compile the CLI: "
if errorlevel 2 goto cli
if errorlevel 1 goto gui

:gui
set "FILE=gui"
goto compile
:cli
set "FILE=main"
goto compile

:compile
python -c "from PIL import Image; img = Image.open('PriceScraper/icon.png').convert('RGBA'); img.save('PriceScraper/xp_icon.ico', format='ICO', bitmap_format='bmp', sizes=[(16,16), (24,24), (32,32), (48,48), (64,64), (128,128), (256,256)])"
python -m nuitka --standalone --lto=no --no-prefer-source-code --windows-icon-from-ico=PriceScraper\xp_icon.ico --enable-plugin=tk-inter --include-data-files=PriceScraper\message_template.html=message_template.html --include-data-files=PriceScraper\icon.png=icon.png --playwright-include-browser=none --no-deployment-flag=excluded-module-usage --include-package=customtkinter --include-package-data=playwright_stealth --include-package=gui_components --output-dir=PriceScraperGUI.dist --nofollow-import-to=agentmail --nofollow-import-to=pystray --nofollow-import-to=charset_normalizer --include-data-dir=PriceScraper\backend=backend --msvc=14.1 "PriceScraper\%FILE%.py"

echo Copying DLLs...
for /f "delims=" %%i in ('python -c "import sys; print(sys.base_prefix)"') do set "PY_BASE=%%i"
copy /Y "%VCToolsRedistDir%x86\Microsoft.VC141.CRT\msvcp140.dll" "PriceScraperGUI.dist\%FILE%.dist\"
copy /Y "%VCToolsRedistDir%x86\Microsoft.VC141.CRT\msvcp140.dll" "wheels\ucrt\"
copy /Y "wheels\ucrt\*.dll" "PriceScraperGUI.dist\%FILE%.dist\"
copy /Y "wheels\node.exe" "PriceScraperGUI.dist\%FILE%.dist\"

echo Swapping Node.js drivers... 
if exist "PriceScraperGUI.dist\%FILE%.dist\node.exe" del /Q "PriceScraperGUI.dist\%FILE%.dist\node.exe"
copy /Y "wheels\node.exe" "PriceScraperGUI.dist\%FILE%.dist\playwright\driver\node.exe"


deactivate
set PYTHONPATH=
set FILE=
set _CL_=
set _LINK_=
