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
# The user decides what to do with the antivirus: here it is only said where to look
function Get-MissingText([string]$f) {
    T "Falta $f. Descomprime la carpeta completa. Si ya lo está, mira el historial de protección de tu antivirus: puede haberlo apartado (README.txt, ANTIVIRUS)." "$f is missing. Extract the whole folder. If it is already extracted, look at the protection history of your antivirus: it may have set it aside (README.txt, ANTIVIRUS)."
}
# Keeps only the most recent files that match the pattern (the date is in the name)
function Limit-Files([string]$dir, [string]$pattern, [int]$max) {
    Get-ChildItem -LiteralPath $dir -File | Where-Object Name -match $pattern |
        Sort-Object Name -Descending | Select-Object -Skip $max | Remove-Item -Force
}

foreach ($f in 'MambaEditor.asi', 'ViceHook.dll', 'data\anims.dat', 'data\cutscenes.tsv', 'data\events.tsv', 'data\props.tsv', 'data\states.tsv', 'data\clothes.tsv', 'data\vehicles.tsv', 'data\wardrobe.tsv', 'data\peds.tsv', 'data\peds.dat', 'data\accounts.dat', 'data\language_es.tsv') {
    if (-not (Test-Path -LiteralPath (Join-Path $src $f))) { Stop-Here (Get-MissingText $f) }
}
$version = (Get-Item -LiteralPath (Join-Path $src 'MambaEditor.asi')).VersionInfo.FileVersion

Show-Title $version
$ask = -not $Port -and -not $Exe
if ($ask) {
    if (-not $Language) {
        Write-Host '  Idioma / Language:  1. Español   2. English'
        do { $answer = Read-Host '  1 / 2' } until ($answer -match '^\s*[12]\s*$')
        $Language = if ([int]$answer -eq 2) { 'en' } else { 'es' }
        $lang = $Language
        Write-Host ''
    }
    $Port = Read-Port (T '¿Qué port usas?' 'Which port do you use?') { Test-Port $args[0] } (T 'encontrado en este PC' 'found on this PC')
}
if ($Port -eq 6 -and -not $Exe) { $Exe = Select-Exe }
$mods = Resolve-Mods $Port $Exe
Assert-GameClosed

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
    # A MambaEditor folder without our data or settings is not from this editor. After uninstalling, the settings may be there: they are kept.
    if ((Test-Path -LiteralPath $data) -and -not ('ui', 'mambaeditor.ini', 'language_es.tsv' | Where-Object { Test-Path -LiteralPath (Join-Path $data $_) })) { Move-Aside $data ".old-$stamp" }
    New-Item -ItemType Directory -Force -Path $logs, $versions | Out-Null
    # Up to 0.9.1 the names were in Spanish. The editor renames the user's own files when it starts; here, the rest.
    $before = Join-Path $data 'versiones'
    if (Test-Path -LiteralPath $before) {
        Get-ChildItem -LiteralPath $before -File | Where-Object { -not (Test-Path -LiteralPath (Join-Path $versions $_.Name)) } | Move-Item -Destination $versions
        if (-not (Get-ChildItem -LiteralPath $before -Force)) { Remove-Item -LiteralPath $before }
    }
    foreach ($n in $oldDataFiles + @('reopen.ps1', 'logs\juego.log', 'logs\juego.log.err')) { Remove-Item -LiteralPath (Join-Path $data $n) -Force -ErrorAction SilentlyContinue }
    # Up to 0.9.4 the images were loose files. Now they are inside MambaEditor.asi.
    $ui = Join-Path $data 'ui'
    if (Test-Path -LiteralPath $ui) {
        Get-ChildItem -LiteralPath $ui -File | Where-Object Name -match $imagePattern | Remove-Item -Force
        if (-not (Get-ChildItem -LiteralPath $ui -Force)) { Remove-Item -LiteralPath $ui }
    }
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
    Copy-Item -Path (Join-Path $src 'data\*') -Destination $data -Force
    # Language: only that line of the settings is changed. Without a file, the editor fills in the rest when it starts.
    if ($Language) { Set-EditorSettings $mods @{ language = $Language } }
    if (Test-Path -LiteralPath $asi) { Move-Aside $asi ".$stamp" $versions; $old = $script:aside }
    Copy-Item -LiteralPath $newAsi -Destination $asi
    foreach ($f in $asi, $hook) { if (-not (Test-Path -LiteralPath $f)) { throw (Get-MissingText (Split-Path $f -Leaf)) } }
    if ((Get-Sha $asi) -ne (Get-Sha $newAsi)) { throw (T 'La copia no coincide con el original.' 'The copy does not match the original.') }
    Limit-Files $versions '^MambaEditor\.asi\.\d{8}-\d{6}' 3
} catch {
    if ($old -and (Test-Path -LiteralPath $old)) {
        if (Test-Path -LiteralPath $asi) { Move-Item -LiteralPath $asi -Destination (Join-Path $versions "MambaEditor.asi.failed-$stamp") }
        Move-Item -LiteralPath $old -Destination $asi
        Say 'warn' (T 'Se ha dejado la versión anterior.' 'The previous version has been restored.')
    }
    Stop-Here "Error: $($_.Exception.Message)"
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
    # Automatic updates, if they are on in the settings. window.ps1 does it by itself.
    if ((Get-EditorSettings $mods).auto_update -eq '1') {
        $where = if ($Exe) { @{ Exe = $Exe } } else { @{ Port = $Port } }
        & (Join-Path $src 'update.ps1') @where -Language $lang
    }
}
exit $code
