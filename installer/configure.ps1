# Mamba Editor - settings: language, folders, keys, instant replay, sound, recording limit and updates. Only the lines given are changed in mambaeditor.ini.
#   no arguments  asks in the console (the window is window.ps1 -Configure)
#   -Port, -Exe   where it is installed: port number, or the .exe of one that is in another folder
#   -Language     es | en
#   -Videos       folder for exported videos; "default" = Videos\Mamba Editor
#   -Clips        folder for recorded clips; "default" = Desktop\Mamba Editor\clips. The ones already there are not moved
#   -Replay       seconds of the instant replay; 0 = off
#   -Sound        on | off: record the game sound with the clip
#   -Limit        seconds of a recording: it is saved and another one starts by itself. 60 by default; 0 = no limit
#   -AutoUpdate   on | off: look for a new version and install it when opening the settings or after installing
#   -Update       check | install: look for a new version now (update.ps1), and install it
# Exit code: 0 saved, 1 not saved. With -Update, the one of update.ps1
param([int]$Port = 0, [string]$Exe = '', [ValidateSet('', 'es', 'en')][string]$Language = '', [string]$Videos = '', [string]$Clips = '', [ValidateRange(-1, 600)][int]$Replay = -1, [ValidateSet('', 'on', 'off')][string]$Sound = '',
    [ValidateRange(-1, 3600)][int]$Limit = -1, [ValidateSet('', 'on', 'off')][string]$AutoUpdate = '', [ValidateSet('', 'check', 'install')][string]$Update = '')
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$src = $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $src 'common.ps1'))) { Write-Host 'Falta common.ps1. Descomprime la carpeta completa. / common.ps1 is missing. Extract the whole folder.' -ForegroundColor Red; exit 1 }
. (Join-Path $src 'common.ps1')
$Window = $false
$lang = Get-WindowsLanguage

Show-Title ''
$ask = -not $Port -and -not $Exe
if ($ask) { $Port = Read-Port (T '¿Qué port quieres configurar?' 'Which port do you want to configure?') { (Test-Port $args[0]) -and (Get-EditorState (Join-Path $local $args[0].Mods)) } (T 'instalado' 'installed') }
if ($Port -eq 6 -and -not $Exe) { $Exe = Select-Exe }
$mods = Resolve-Mods $Port $Exe
if (-not (Get-EditorState $mods)) { Stop-Here (T "Mamba Editor no está instalado en $mods" "Mamba Editor is not installed in $mods") }
$now = Get-EditorSettings $mods
if ($now.language -in 'es', 'en') { $lang = $now.language }
if ($Language) { $lang = $Language }
if ($ask) {
    Write-Host (T '  Pulsa Enter para dejar lo que hay.' '  Press Enter to keep what is there.')
    do { $a = (Read-Host "  Idioma / Language: es, en [$($now.language)]").Trim() } until ($a -in '', 'es', 'en')
    if ($a) { $Language = $a; $lang = $a }
    $Videos = (Read-Host (T "  Carpeta de los vídeos ('default' = la de siempre) [$($now.export_folder)]" "  Folder for videos ('default' = the usual one) [$($now.export_folder)]")).Trim(' "')
    $Clips = (Read-Host (T "  Carpeta de los clips ('default' = la de siempre) [$($now.clips)]" "  Folder for clips ('default' = the usual one) [$($now.clips)]")).Trim(' "')
    do { $a = (Read-Host (T "  Límite de una grabación en segundos, 0 = sin límite [$($now.record_limit)]" "  Recording limit in seconds, 0 = no limit [$($now.record_limit)]")).Trim() } until ($a -match '^\d{0,4}$' -and ($a -eq '' -or [int]$a -le 3600))
    if ($a) { $Limit = [int]$a }
    $a = (Read-Host (T "  Actualización automática (S/N) [$(if ($now.auto_update -eq '1') { 'S' } else { 'N' })]" "  Automatic updates (Y/N) [$(if ($now.auto_update -eq '1') { 'Y' } else { 'N' })]")).Trim()
    if ($a) { $AutoUpdate = if ($a -match '^[sSyY]') { 'on' } else { 'off' } }
}
$new = @{}
if ($Language) { $new.language = $Language }
if ($Replay -ge 0) { $new.replay_seconds = $Replay }
if ($Sound) { $new.record_sound = [int]($Sound -eq 'on') }
if ($Limit -ge 0) { $new.record_limit = if ($Limit) { [math]::Max(10, $Limit) } else { 0 } }
if ($AutoUpdate) { $new.auto_update = [int]($AutoUpdate -eq 'on') }
try {
    foreach ($p in @('export_folder', $Videos), @('clips', $Clips)) {
        if (-not $p[1]) { continue }
        if ($p[1] -eq 'default') { $new[$p[0]] = ''; continue }
        if ($p[1] -notmatch '^([A-Za-z]:\\|\\\\)') { Stop-Here (T "Escribe la ruta completa: $($p[1])" "Write the full path: $($p[1])") }
        New-Item -ItemType Directory -Force -Path $p[1] | Out-Null
        $new[$p[0]] = $p[1]
    }
    if ($new.Count) { Set-EditorSettings $mods $new }
} catch { Stop-Here "Error: $($_.Exception.Message)" }
if ($new.Count) { Say 'done' (T 'Guardado. Vale desde la próxima vez que abras el juego.' 'Saved. It applies the next time you open the game.') }
elseif (-not $Update) { Say 'done' (T 'No se ha cambiado nada.' 'Nothing was changed.') }
# A new version: if asked for, or by itself if it is on
$auto = (Get-EditorSettings $mods).auto_update -eq '1' -and (Get-EditorState $mods) -eq 'full'
if ($ask -and -not $auto -and (Get-EditorState $mods) -eq 'full' -and (Read-Host (T '  ¿Buscar actualización ahora? (S/N)' '  Look for updates now? (Y/N)')) -match '^\s*[sSyY]') { $Update = 'check' }
if (-not $Update -and -not $auto) { exit 0 }
$where = if ($Exe) { @{ Exe = $Exe } } else { @{ Port = $Port } }
& (Join-Path $src 'update.ps1') @where -Language $lang -Check:($Update -eq 'check')
$code = $LASTEXITCODE
if ($ask -and $Update -eq 'check' -and $code -eq 2 -and (Read-Host (T '  ¿Actualizar ahora? (S/N)' '  Update now? (Y/N)')) -match '^\s*[sSyY]') {
    & (Join-Path $src 'update.ps1') @where -Language $lang
    $code = $LASTEXITCODE
}
exit $(if ($Update) { $code } else { 0 })
