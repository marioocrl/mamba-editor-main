# Mamba Editor - instalador. Lo que sustituye se guarda en MambaEditor\versiones y los registros, en MambaEditor\logs.
param([int]$Port = 0, [string]$Exe = '')
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$src = $PSScriptRoot
$local = $env:LOCALAPPDATA
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

function Stop-Install([string]$text) { Write-Host ''; Write-Host $text -ForegroundColor Red; Write-Host 'Instalación detenida.'; exit 1 }
function Get-Sha([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
function Move-Aside([string]$p, [string]$suffix, [string]$dir = '') {
    if (Test-Path -LiteralPath $p) {
        $base = (Split-Path $p -Leaf) + $suffix
        if (-not $dir) { $dir = Split-Path $p -Parent }
        $n = $base; $k = 2
        while (Test-Path -LiteralPath (Join-Path $dir $n)) { $n = "$base-$k"; $k++ }
        Move-Item -LiteralPath $p -Destination (Join-Path $dir $n)
        Write-Host "  Apartado: $n"
        $script:aside = Join-Path $dir $n
    }
}
# Deja solo los archivos más recientes de los que cumplen el patrón (la fecha va en el nombre)
function Limit-Files([string]$dir, [string]$pattern, [int]$max) {
    Get-ChildItem -LiteralPath $dir -File | Where-Object Name -match $pattern |
        Sort-Object Name -Descending | Select-Object -Skip $max | Remove-Item -Force
}
# Carpeta de mods que corresponde al .exe de un port
function Get-ModsFromExe([string]$file) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { Stop-Install "No existe: $file" }
    $name = (Split-Path $file -Leaf).ToLower()
    $dir = Split-Path $file -Parent
    switch ($name) {
        'larp.exe'   { if ((Split-Path $dir -Leaf) -eq 'bin') { return Join-Path (Split-Path $dir -Parent) 'mods' }; return Join-Path $dir 'mods' }
        'vodka.exe'  { return Join-Path $dir 'mods' }
        'darner.exe' { return Join-Path $local 'darner\mods' }
        # Un port nuevo: su carpeta mods, junto al .exe o un nivel por encima si está en bin
        default      { if ((Split-Path $dir -Leaf) -eq 'bin') { return Join-Path (Split-Path $dir -Parent) 'mods' }; return Join-Path $dir 'mods' }
    }
}
function Select-Exe {
    Add-Type -AssemblyName System.Windows.Forms
    $d = New-Object System.Windows.Forms.OpenFileDialog
    $d.Title = 'Elige el .exe de tu port (larp.exe, vodka.exe, darner.exe u otro)'
    $d.Filter = 'Port de GTA VI|larp.exe;vodka.exe;darner.exe|Otro port|*.exe'
    if ($d.ShowDialog() -ne 'OK') { Stop-Install 'No has elegido ningún archivo.' }
    return $d.FileName
}

foreach ($f in 'MambaEditor.asi', 'ViceHook.dll', 'ui', 'datos\anims.dat', 'datos\cutscenes.tsv', 'datos\eventos.tsv', 'datos\props.tsv', 'datos\estados.tsv', 'datos\ropa.tsv', 'datos\vehiculos.tsv', 'datos\vestuario.tsv') {
    if (-not (Test-Path -LiteralPath (Join-Path $src $f))) { Stop-Install "Falta $f. Descomprime la carpeta completa antes de instalar." }
}
$version = (Get-Item -LiteralPath (Join-Path $src 'MambaEditor.asi')).VersionInfo.FileVersion

# Prueba = archivo o carpeta que indica que el port está en este PC
$ports = @(
    @{ Name = 'LarpCity (Community)'; Test = 'CNF-Larp-Community\bin\larp.exe'; Mods = 'CNF-Larp-Community\mods' },
    @{ Name = 'Vodka';                Test = 'AmericasLauncher\sources\vodka\target\release\vodka.exe'; Mods = 'AmericasLauncher\sources\vodka\target\release\mods' },
    @{ Name = 'Vodka-RDNA';           Test = 'AmericasLauncher\sources\vodka-rdna\target\release\vodka.exe'; Mods = 'AmericasLauncher\sources\vodka-rdna\target\release\mods' },
    @{ Name = 'Larp More Better';     Test = 'larp-more-better'; Mods = 'larp-more-better\mods' },
    @{ Name = 'Darner';               Test = 'darner'; Mods = 'darner\mods' }
)

Write-Host ''
Write-Host "  MAMBA EDITOR $version" -ForegroundColor Magenta
Write-Host '  Mamba Studios'
Write-Host ''
if (-not $Port -and -not $Exe) {
    Write-Host '  ¿Qué port usas?'
    Write-Host ''
    for ($i = 0; $i -lt $ports.Count; $i++) {
        $found = Test-Path -LiteralPath (Join-Path $local $ports[$i].Test)
        $color = 'DarkGray'; $mark = ''
        if ($found) { $color = 'Green'; $mark = '  (encontrado en este PC)' }
        Write-Host ("  {0}. {1}{2}" -f ($i + 1), $ports[$i].Name, $mark) -ForegroundColor $color
    }
    Write-Host '  6. Está en otra carpeta: elegir su .exe'
    Write-Host '  0. Salir'
    Write-Host ''
    do { $answer = Read-Host '  Número' } until ($answer -match '^\s*[0-6]\s*$')
    $Port = [int]$answer
    if ($Port -eq 0) { exit 0 }
}
if ($Port -eq 6 -and -not $Exe) { $Exe = Select-Exe }
if ($Exe) { $mods = Get-ModsFromExe $Exe }
else {
    if ($Port -lt 1 -or $Port -gt $ports.Count) { Stop-Install 'Ese port no está en la lista.' }
    $p = $ports[$Port - 1]
    if (-not (Test-Path -LiteralPath (Join-Path $local $p.Test))) {
        Stop-Install "No encuentro $($p.Name) en su carpeta habitual. Vuelve a abrir el instalador y usa la opción 6 para elegir su .exe."
    }
    $mods = Join-Path $local $p.Mods
}

if (Get-Process -Name larp, vodka, darner, game_scarlett_master -ErrorAction SilentlyContinue) { Stop-Install 'El juego está abierto. Ciérralo y vuelve a intentarlo.' }

Write-Host ''
Write-Host "  Instalando en $mods"
$asi = Join-Path $mods 'MambaEditor.asi'
$data = Join-Path $mods 'MambaEditor'
$logs = Join-Path $data 'logs'
$versions = Join-Path $data 'versiones'
$hook = Join-Path $mods 'ViceHook.dll'
$newAsi = Join-Path $src 'MambaEditor.asi'
$newHook = Join-Path $src 'ViceHook.dll'
$old = ''
try {
    New-Item -ItemType Directory -Force -Path $mods | Out-Null
    if ((Test-Path -LiteralPath $data) -and -not (Test-Path -LiteralPath (Join-Path $data 'ui'))) { Move-Aside $data ".antiguo-$stamp" }
    New-Item -ItemType Directory -Force -Path (Join-Path $data 'ui'), $logs, $versions | Out-Null
    # ViceHook carga el editor. Si ya hay otra versión, decide el usuario.
    if ((Test-Path -LiteralPath $hook) -and (Get-Sha $hook) -ne (Get-Sha $newHook)) {
        Write-Host '  Este port ya tiene otra versión de ViceHook. Mamba Editor está hecho con la incluida aquí.' -ForegroundColor Yellow
        if ((Read-Host '  ¿Cambiarla por la incluida? La tuya se conserva renombrada (S/N)') -match '^\s*[sS]') { Move-Aside $hook ".$stamp" $versions }
    }
    if (-not (Test-Path -LiteralPath $hook)) { Copy-Item -LiteralPath $newHook -Destination $hook }

    # Los editores anteriores usan las mismas teclas
    foreach ($n in 'Mamba.asi', 'EditorVI.asi') { Move-Aside (Join-Path $mods $n) ".desactivado-$stamp" $versions }
    foreach ($n in 'MARIO.asi', 'Kerosene.asi') {
        if (Test-Path -LiteralPath (Join-Path $mods $n)) { Write-Host "  Aviso: también está instalado $n y puede usar las mismas teclas." -ForegroundColor Yellow }
    }

    # Los registros de versiones anteriores estaban sueltos: se recogen en logs. El último queda guardado con la fecha.
    foreach ($n in 'MambaEditor.log', 'ffmpeg.log', 'juego.log', 'juego.log.err') {
        if (Test-Path -LiteralPath (Join-Path $data $n)) { Move-Item -LiteralPath (Join-Path $data $n) -Destination $logs -Force }
    }
    Get-ChildItem -LiteralPath $data -File | Where-Object Name -match '^MambaEditor\.log\.\d{8}-\d{6}' | Move-Item -Destination $logs -Force
    Get-ChildItem -LiteralPath $mods -File | Where-Object Name -match '^MambaEditor\.asi\.\d{8}-\d{6}' | Move-Item -Destination $versions -Force
    Move-Aside (Join-Path $logs 'MambaEditor.log') ".$stamp"
    Limit-Files $logs '^MambaEditor\.log\.\d{8}-\d{6}' 10
    Copy-Item -Path (Join-Path $src 'ui\*.png') -Destination (Join-Path $data 'ui') -Force
    Copy-Item -Path (Join-Path $src 'datos\*') -Destination $data -Force
    if (Test-Path -LiteralPath $asi) { Move-Aside $asi ".$stamp" $versions; $old = $script:aside }
    Copy-Item -LiteralPath $newAsi -Destination $asi
    Get-ChildItem -LiteralPath $data -Recurse -File | Unblock-File
    Unblock-File -LiteralPath $asi, $hook
    if ((Get-Sha $asi) -ne (Get-Sha $newAsi)) { throw 'La copia no coincide con el original.' }
    Limit-Files $versions '^MambaEditor\.asi\.\d{8}-\d{6}' 3
} catch {
    if ($old -and (Test-Path -LiteralPath $old)) {
        if (Test-Path -LiteralPath $asi) { Move-Item -LiteralPath $asi -Destination (Join-Path $versions "MambaEditor.asi.fallida-$stamp") }
        Move-Item -LiteralPath $old -Destination $asi
        Write-Host '  Se ha dejado la versión anterior.'
    }
    Stop-Install "Error: $($_.Exception.Message)"
}
Write-Host ''
Write-Host "  Mamba Editor $version instalado." -ForegroundColor Green
Write-Host '  Abre el juego con tu launcher. F4: menú. F2: grabar. F1: noclip.'
Write-Host ''
exit 0
