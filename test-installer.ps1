# Testa o instalador: instala em silêncio, confere versão, pasta, atalho e app aberto, desinstala e confere a limpeza.
# O app pelo Python e o atalho de inicialização dele são guardados antes e voltam no fim.
# Uso: powershell -ExecutionPolicy Bypass -File .\test-installer.ps1 [caminho\BateriaBT-Setup.exe]
param([string]$Setup = "$PSScriptRoot\dist\BateriaBT-Setup.exe")
$ErrorActionPreference = "Stop"
$version = (Select-String -Path "$PSScriptRoot\updater.py" -Pattern '^VERSION = "(.+)"').Matches[0].Groups[1].Value
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\{6C1E2B7A-5F3D-4B8E-9A21-BA7E21A0B7B7}_is1'
$dir = "$env:LOCALAPPDATA\Programs\BateriaBT"
$lnk = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\BateriaBT.lnk"
$bak = "$env:TEMP\BateriaBT.lnk.bak"
$failed = 0
function Test-Step($ok, $text) {
    if ($ok) { "  ok    $text" } else { "  FALHA $text"; $script:failed++ }
}
function Get-PyApp { Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" | ? { $_.CommandLine -match 'bateria_bt' } }

if (Test-Path $key) { throw "O Bateria BT já está instalado: desinstale antes do teste." }
$hadLnk = Test-Path $lnk
if ($hadLnk) { Copy-Item $lnk $bak -Force }
$py = Get-PyApp
$py | % { Stop-Process -Id $_.ProcessId -Force }

try {
    "Instalando $Setup"
    # WaitForExit, não Start-Process -Wait: este espera também o app que o instalador abre no fim
    (Start-Process $Setup -ArgumentList '/SILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -PassThru).WaitForExit()
    for ($i = 0; $i -lt 30 -and -not (Get-Process BateriaBT -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 500 }
    $reg = Get-ItemProperty $key -ErrorAction SilentlyContinue
    Test-Step ($reg.DisplayVersion -eq $version) "versão registrada: $($reg.DisplayVersion) (esperada $version)"
    $mb = (Get-ChildItem $dir -Recurse -File | Measure-Object Length -Sum).Sum / 1MB
    Test-Step ($mb -gt 30 -and $mb -lt 120) ("pasta: {0:N1} MB" -f $mb)
    Test-Step (Test-Path $lnk) "atalho de inicialização criado"
    $p = Get-Process BateriaBT -ErrorAction SilentlyContinue
    Test-Step $p ("app aberto pelo instalador ({0} MB)" -f [int]($p.PrivateMemorySize64 / 1MB))

    "Desinstalando"
    (Start-Process "$dir\unins000.exe" -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -PassThru).WaitForExit()
    Start-Sleep 3  # o desinstalador copia a si mesmo para o TEMP e termina depois
    Test-Step (-not (Test-Path $dir)) "pasta apagada"
    Test-Step (-not (Test-Path $key)) "registro apagado"
    Test-Step (-not (Get-Process BateriaBT -ErrorAction SilentlyContinue)) "app fechado"
} finally {
    if ($hadLnk) { Copy-Item $bak $lnk -Force }
    if ($py) {
        Start-Process pythonw -ArgumentList "`"$PSScriptRoot\bateria_bt.py`"" -WorkingDirectory $PSScriptRoot
        "App pelo Python reaberto"
    }
}
if ($failed) { "$failed verificação(ões) falharam"; exit 1 }
"Instalador $version aprovado"
