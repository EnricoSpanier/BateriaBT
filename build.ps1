# Gera dist\BateriaBT\BateriaBT.exe (PyInstaller) e o instalador dist\BateriaBT-Setup.exe (Inno Setup).
# Requisitos: python -m pip install -r requirements.txt pyinstaller; winget install JRSoftware.InnoSetup
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

python -m PyInstaller --noconfirm --clean --windowed --onedir --name BateriaBT `
    --hidden-import hid --collect-submodules vendors --exclude-module numpy bateria_bt.py
if ($LASTEXITCODE) { exit $LASTEXITCODE }

# Partes do Qt que o PyInstaller leva e o app não usa (~metade do pacote): renderização OpenGL por software,
# QML/Quick (só servem ao teclado virtual), PDF, traduções (o app não instala QTranslator) e o OpenSSL do Qt
# (o HTTPS do Qt usa o schannel do Windows; o libssl/libcrypto do Python ficam).
$qt = "dist\BateriaBT\_internal\PySide6"
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue "$qt\opengl32sw.dll", "$qt\translations",
    "$qt\Qt6Pdf.dll", "$qt\Qt6Qml*.dll", "$qt\Qt6Quick*.dll", "$qt\Qt6VirtualKeyboard.dll",
    "$qt\plugins\imageformats\qpdf.dll", "$qt\plugins\platforminputcontexts\qtvirtualkeyboardplugin.dll",
    "$qt\plugins\tls\qopensslbackend.dll", "dist\BateriaBT\_internal\libcrypto-3-x64.dll",
    "dist\BateriaBT\_internal\libssl-3-x64.dll"

$iscc = @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe", "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { Write-Warning "Inno Setup 6 não encontrado: só a pasta dist\BateriaBT foi gerada."; exit 0 }
$version = (Select-String -Path updater.py -Pattern '^VERSION = "(.+)"').Matches[0].Groups[1].Value
& $iscc /Qp "/DAppVersion=$version" installer.iss
exit $LASTEXITCODE
