# Mamba Editor - settings: language, folders, keys, instant replay and sound. Only the lines given are changed in mambaeditor.ini.
#   no arguments  asks in the console (the window is window.ps1 -Configure)
#   -Port, -Exe   where it is installed: port number, or the .exe of one that is in another folder
#   -Language     es | en
#   -Videos       folder for exported videos; "default" = Videos\Mamba Editor
#   -Clips        folder for recorded clips; "default" = Desktop\Mamba Editor\clips. The ones already there are not moved
#   -Replay       seconds of the instant replay; 0 = off
#   -Sound        on | off: record the game sound with the clip
# Exit code: 0 saved, 1 not saved
param([int]$Port = 0, [string]$Exe = '', [ValidateSet('', 'es', 'en')][string]$Language = '', [string]$Videos = '', [string]$Clips = '', [ValidateRange(-1, 600)][int]$Replay = -1, [ValidateSet('', 'on', 'off')][string]$Sound = '')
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
}
$new = @{}
if ($Language) { $new.language = $Language }
if ($Replay -ge 0) { $new.replay_seconds = $Replay }
if ($Sound) { $new.record_sound = [int]($Sound -eq 'on') }
try {
    foreach ($p in @('export_folder', $Videos), @('clips', $Clips)) {
        if (-not $p[1]) { continue }
        if ($p[1] -eq 'default') { $new[$p[0]] = ''; continue }
        if ($p[1] -notmatch '^([A-Za-z]:\\|\\\\)') { Stop-Here (T "Escribe la ruta completa: $($p[1])" "Write the full path: $($p[1])") }
        New-Item -ItemType Directory -Force -Path $p[1] | Out-Null
        $new[$p[0]] = $p[1]
    }
    if (-not $new.Count) { Say 'done' (T 'No se ha cambiado nada.' 'Nothing was changed.'); exit 0 }
    Set-EditorSettings $mods $new
} catch { Stop-Here "Error: $($_.Exception.Message)" }
Say 'done' (T 'Guardado. Vale desde la próxima vez que abras el juego.' 'Saved. It applies the next time you open the game.')
exit 0
