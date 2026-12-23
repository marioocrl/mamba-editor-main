# Mamba Editor - installer. What it replaces is kept in MambaEditor\versions and the logs in MambaEditor\logs.
#   no arguments  asks in the console (the window is window.ps1)
#   -Port, -Exe   where to install: port number, or the .exe of one that is in another folder
#   -Language     es | en: language of the editor and of these messages; without it, the current one is kept
#   -ViceHook     included | keep: what to do if the port already has another version; without it, asks
#   -Ffmpeg       installs ffmpeg with winget if it is missing
#   -Window       used by window.ps1: every message is printed with its kind in front
# Exit code: 0 installed, 1 not installed, 3 installed but without ffmpeg
param([int]$Port = 0, [string]$Exe = '', [ValidateSet('', 'es', 'en')][string]$Language = '', [ValidateSet('', 'included', 'keep')][string]$ViceHook = '', [switch]$Ffmpeg, [switch]$Window)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$src = $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $src 'common.ps1'))) { Write-Host 'Falta common.ps1. Descomprime la carpeta completa. / common.ps1 is missing. Extract the whole folder.' -ForegroundColor Red; exit 1 }
. (Join-Path $src 'common.ps1')
$lang = if ($Language) { $Language } else { Get-WindowsLanguage }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

# kind: step, info, warn, error, done
function Say([string]$kind, [string]$text) {
    if ($Window) { [Console]::WriteLine("@$kind $text"); return }
    $color = @{ step = 'Gray'; info = 'DarkGray'; warn = 'Yellow'; error = 'Red'; done = 'Green' }[$kind]
    Write-Host "  $text" -ForegroundColor $color
}
function Stop-Install([string]$text) { Say 'error' $text; if (-not $Window) { Write-Host (T '  Instalación detenida.' '  Installation stopped.') }; exit 1 }
function Move-Aside([string]$p, [string]$suffix, [string]$dir = '') {
    if (Test-Path -LiteralPath $p) {
        $base = (Split-Path $p -Leaf) + $suffix
        if (-not $dir) { $dir = Split-Path $p -Parent }
        $n = $base; $k = 2
        while (Test-Path -LiteralPath (Join-Path $dir $n)) { $n = "$base-$k"; $k++ }
        Move-Item -LiteralPath $p -Destination (Join-Path $dir $n)
        Say 'info' (T "Apartado: $n" "Set aside: $n")
        $script:aside = Join-Path $dir $n
    }
}
# Keeps only the most recent files that match the pattern (the date is in the name)
function Limit-Files([string]$dir, [string]$pattern, [int]$max) {
    Get-ChildItem -LiteralPath $dir -File | Where-Object Name -match $pattern |
        Sort-Object Name -Descending | Select-Object -Skip $max | Remove-Item -Force
}
function Select-Exe {
    Add-Type -AssemblyName System.Windows.Forms
    $d = New-Object System.Windows.Forms.OpenFileDialog
    $d.Title = T 'Elige el .exe de tu port (larp.exe, vodka.exe, darner.exe u otro)' 'Choose the .exe of your port (larp.exe, vodka.exe, darner.exe or another)'
    $d.Filter = T 'Port de GTA VI|larp.exe;vodka.exe;darner.exe|Otro port|*.exe' 'GTA VI port|larp.exe;vodka.exe;darner.exe|Another port|*.exe'
    if ($d.ShowDialog() -ne 'OK') { Stop-Install (T 'No has elegido ningún archivo.' 'No file was chosen.') }
    return $d.FileName
}

foreach ($f in 'MambaEditor.asi', 'ViceHook.dll', 'ui', 'data\anims.dat', 'data\cutscenes.tsv', 'data\events.tsv', 'data\props.tsv', 'data\states.tsv', 'data\clothes.tsv', 'data\vehicles.tsv', 'data\wardrobe.tsv', 'data\language_es.tsv') {
    if (-not (Test-Path -LiteralPath (Join-Path $src $f))) { Stop-Install (T "Falta $f. Descomprime la carpeta completa antes de instalar." "$f is missing. Extract the whole folder before installing.") }
}
$version = (Get-Item -LiteralPath (Join-Path $src 'MambaEditor.asi')).VersionInfo.FileVersion

if (-not $Window) {
    Write-Host ''
    Write-Host "  MAMBA EDITOR $version" -ForegroundColor Magenta
    Write-Host '  Mamba Studios'
    Write-Host ''
}
$ask = -not $Port -and -not $Exe
if ($ask) {
    if (-not $Language) {
        Write-Host '  Idioma / Language:  1. Español   2. English'
        do { $answer = Read-Host '  1 / 2' } until ($answer -match '^\s*[12]\s*$')
        $Language = if ([int]$answer -eq 2) { 'en' } else { 'es' }
        $lang = $Language
        Write-Host ''
    }
    Write-Host (T '  ¿Qué port usas?' '  Which port do you use?')
    Write-Host ''
    for ($i = 0; $i -lt $ports.Count; $i++) {
        $color = 'DarkGray'; $mark = ''
        if (Test-Port $ports[$i]) { $color = 'Green'; $mark = T '  (encontrado en este PC)' '  (found on this PC)' }
        Write-Host ("  {0}. {1}{2}" -f ($i + 1), $ports[$i].Name, $mark) -ForegroundColor $color
    }
    Write-Host (T '  6. Está en otra carpeta: elegir su .exe' '  6. It is in another folder: choose its .exe')
    Write-Host (T '  0. Salir' '  0. Exit')
    Write-Host ''
    do { $answer = Read-Host (T '  Número' '  Number') } until ($answer -match '^\s*[0-6]\s*$')
    $Port = [int]$answer
    if ($Port -eq 0) { exit 0 }
}
if ($Port -eq 6 -and -not $Exe) { $Exe = Select-Exe }
if ($Exe) {
    if (-not (Test-Path -LiteralPath $Exe -PathType Leaf)) { Stop-Install (T "No existe: $Exe" "It does not exist: $Exe") }
    $mods = Get-ModsFromExe $Exe
} else {
    if ($Port -lt 1 -or $Port -gt $ports.Count) { Stop-Install (T 'Ese port no está en la lista.' 'That port is not in the list.') }
    $p = $ports[$Port - 1]
    if (-not (Test-Port $p)) {
        Stop-Install (T "No encuentro $($p.Name) en su carpeta habitual. Elige su .exe con la opción 6." "$($p.Name) is not in its usual folder. Choose its .exe with option 6.")
    }
    $mods = Join-Path $local $p.Mods
}

if (Get-Process -Name larp, vodka, darner, game_scarlett_master -ErrorAction SilentlyContinue) { Stop-Install (T 'El juego está abierto. Ciérralo y vuelve a intentarlo.' 'The game is running. Close it and try again.') }

Say 'step' (T "Instalando en $mods" "Installing in $mods")
$asi = Join-Path $mods 'MambaEditor.asi'
$data = Join-Path $mods 'MambaEditor'
$logs = Join-Path $data 'logs'
$versions = Join-Path $data 'versions'
$hook = Join-Path $mods 'ViceHook.dll'
$newAsi = Join-Path $src 'MambaEditor.asi'
$newHook = Join-Path $src 'ViceHook.dll'
$old = ''
try {
    New-Item -ItemType Directory -Force -Path $mods | Out-Null
    if ((Test-Path -LiteralPath $data) -and -not (Test-Path -LiteralPath (Join-Path $data 'ui'))) { Move-Aside $data ".old-$stamp" }
    New-Item -ItemType Directory -Force -Path (Join-Path $data 'ui'), $logs, $versions | Out-Null
    # Up to 0.9.1 the names were in Spanish. The editor renames the user's own files when it starts; here, the rest.
    $before = Join-Path $data 'versiones'
    if (Test-Path -LiteralPath $before) {
        Get-ChildItem -LiteralPath $before -File | Where-Object { -not (Test-Path -LiteralPath (Join-Path $versions $_.Name)) } | Move-Item -Destination $versions
        if (-not (Get-ChildItem -LiteralPath $before -Force)) { Remove-Item -LiteralPath $before }
    }
    foreach ($n in 'eventos.tsv', 'estados.tsv', 'ropa.tsv', 'vehiculos.tsv', 'vestuario.tsv', 'idioma_es.tsv', 'reabrir.ps1', 'logs\juego.log', 'logs\juego.log.err') { Remove-Item -LiteralPath (Join-Path $data $n) -Force -ErrorAction SilentlyContinue }
    Get-ChildItem -LiteralPath (Join-Path $data 'ui') -File | Where-Object Name -match '^(tecla_\w+|carga_\d\d|camara|divisor_(claro|rosa)|fondo|pestana(_activa)?|velo|vineta)\.png$' | Remove-Item -Force
    # ViceHook loads the editor. If there is already another version, the user decides.
    if ((Get-HookState $mods) -eq 'other') {
        if (-not $ViceHook) {
            Say 'warn' (T 'Este port ya tiene otra versión de ViceHook. Mamba Editor está hecho con la incluida aquí.' 'This port already has another version of ViceHook. Mamba Editor is made with the one included here.')
            $ViceHook = if ((Read-Host (T '  ¿Cambiarla por la incluida? La tuya se conserva renombrada (S/N)' '  Replace it with the included one? Yours is kept, renamed (Y/N)')) -match '^\s*[sSyY]') { 'included' } else { 'keep' }
        }
        if ($ViceHook -eq 'included') { Move-Aside $hook ".$stamp" $versions }
    }
    if (-not (Test-Path -LiteralPath $hook)) { Copy-Item -LiteralPath $newHook -Destination $hook }

    # Earlier editors use the same keys
    foreach ($n in 'Mamba.asi', 'EditorVI.asi') { Move-Aside (Join-Path $mods $n) ".disabled-$stamp" $versions }
    foreach ($n in 'MARIO.asi', 'Kerosene.asi') {
        if (Test-Path -LiteralPath (Join-Path $mods $n)) { Say 'warn' (T "También está instalado $n y puede usar las mismas teclas." "$n is also installed and may use the same keys.") }
    }

    # Logs of earlier versions were loose: they are collected in logs. The last one is kept with its date.
    foreach ($n in 'MambaEditor.log', 'ffmpeg.log', 'game.log', 'game.log.err') {
        if (Test-Path -LiteralPath (Join-Path $data $n)) { Move-Item -LiteralPath (Join-Path $data $n) -Destination $logs -Force }
    }
    Get-ChildItem -LiteralPath $data -File | Where-Object Name -match '^MambaEditor\.log\.\d{8}-\d{6}' | Move-Item -Destination $logs -Force
    Get-ChildItem -LiteralPath $mods -File | Where-Object Name -match '^MambaEditor\.asi\.\d{8}-\d{6}' | Move-Item -Destination $versions -Force
    Move-Aside (Join-Path $logs 'MambaEditor.log') ".$stamp"
    Limit-Files $logs '^MambaEditor\.log\.\d{8}-\d{6}' 10
    Copy-Item -Path (Join-Path $src 'ui\*.png') -Destination (Join-Path $data 'ui') -Force
    Copy-Item -Path (Join-Path $src 'data\*') -Destination $data -Force
    # Language: only that line of the settings is changed. Without a file, the editor fills in the rest when it starts.
    if ($Language) {
        $ini = Join-Path $data 'mambaeditor.ini'
        $enc = [Text.Encoding]::GetEncoding(28591)  # byte by byte: the rest of the file stays as it is
        $text = ''; $bom = ''
        if (Test-Path -LiteralPath $ini) { $text = $enc.GetString([IO.File]::ReadAllBytes($ini)) }
        if ($text.StartsWith("$([char]0xEF)$([char]0xBB)$([char]0xBF)", 'Ordinal')) { $bom = $text.Substring(0, 3); $text = $text.Substring(3) }
        $line = [regex]'(?m)^[ \t]*(?:language|idioma)[ \t]*=[^\r\n]*'
        if ($line.IsMatch($text)) { $text = $line.Replace($text, "language=$Language", 1) } else { $text = "language=$Language`r`n" + $text }
        [IO.File]::WriteAllBytes($ini, $enc.GetBytes($bom + $text))
    }
    if (Test-Path -LiteralPath $asi) { Move-Aside $asi ".$stamp" $versions; $old = $script:aside }
    Copy-Item -LiteralPath $newAsi -Destination $asi
    Get-ChildItem -LiteralPath $data -Recurse -File | Unblock-File
    Unblock-File -LiteralPath $asi, $hook
    if ((Get-Sha $asi) -ne (Get-Sha $newAsi)) { throw (T 'La copia no coincide con el original.' 'The copy does not match the original.') }
    Limit-Files $versions '^MambaEditor\.asi\.\d{8}-\d{6}' 3
} catch {
    if ($old -and (Test-Path -LiteralPath $old)) {
        if (Test-Path -LiteralPath $asi) { Move-Item -LiteralPath $asi -Destination (Join-Path $versions "MambaEditor.asi.failed-$stamp") }
        Move-Item -LiteralPath $old -Destination $asi
        Say 'warn' (T 'Se ha dejado la versión anterior.' 'The previous version has been restored.')
    }
    Stop-Install "Error: $($_.Exception.Message)"
}

# ffmpeg is only needed to export video: if it cannot be installed, the editor is installed anyway
$code = 0
$need = -not (Find-Ffmpeg $mods)
if ($need -and $ask -and -not $Ffmpeg -and (Test-Winget)) {
    $Ffmpeg = (Read-Host (T '  Para exportar vídeo hace falta ffmpeg. ¿Instalarlo ahora? (S/N)' '  Exporting video needs ffmpeg. Install it now? (Y/N)')) -match '^\s*[sSyY]'
}
if ($need -and $Ffmpeg) {
    Say 'step' (T 'Descargando ffmpeg. Puede tardar unos minutos...' 'Downloading ffmpeg. This can take a few minutes...')
    $why = T 'este PC no tiene winget' 'this PC does not have winget'
    if (Test-Winget) {
        $ErrorActionPreference = 'Continue'
        winget install --id Gyan.FFmpeg --exact --source winget --silent --disable-interactivity --accept-source-agreements --accept-package-agreements | Out-Null
        $why = "winget: 0x{0:X8}" -f $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
    }
    if (-not (Find-Ffmpeg $mods)) { $code = 3; Say 'warn' (T "No se ha podido instalar ffmpeg ($why). Sin él no se puede exportar vídeo." "Could not install ffmpeg ($why). Video export does not work without it.") }
}
Say 'done' (T "Mamba Editor $version instalado." "Mamba Editor $version installed.")
if (-not $Window) {
    Write-Host (T '  Abre el juego con tu launcher. F4: menú. F2: grabar. F1: noclip.' '  Open the game with your launcher. F4: menu. F2: record. F1: noclip.')
    Write-Host ''
}
exit $code
