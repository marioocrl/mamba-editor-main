# Mamba Editor - uninstaller. It only deletes the files of the editor that it knows: anything else is left where it is.
# Clips, videos and ffmpeg are never touched.
#   no arguments  asks in the console (the window is window.ps1 -Uninstall)
#   -Port, -Exe   where it is installed: port number, or the .exe of one that is in another folder
#   -Settings     delete | keep: settings, favorites and saved clothes, characters and vehicles; without it, keep (or asks)
#   -ViceHook     delete | keep: without it, it is only deleted if it is the included one and there are no other mods
#   -Language     es | en: language of the messages; without it, the one of the editor
#   -Window       used by window.ps1: every message is printed with its kind in front
# Exit code: 0 uninstalled, 1 not uninstalled
param([int]$Port = 0, [string]$Exe = '', [ValidateSet('', 'delete', 'keep')][string]$Settings = '', [ValidateSet('', 'delete', 'keep')][string]$ViceHook = '', [ValidateSet('', 'es', 'en')][string]$Language = '', [switch]$Window)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$src = $PSScriptRoot
foreach ($f in 'common.ps1', 'ViceHook.dll') {
    if (-not (Test-Path -LiteralPath (Join-Path $src $f))) { Write-Host "Falta $f. Descomprime la carpeta completa. / $f is missing. Extract the whole folder." -ForegroundColor Red; exit 1 }
}
. (Join-Path $src 'common.ps1')
$lang = if ($Language) { $Language } else { Get-WindowsLanguage }

Show-Title ''
$ask = -not $Port -and -not $Exe
if ($ask) {
    $Port = Read-Port (T '¿De qué port quieres quitarlo?' 'Which port do you want to remove it from?') { (Test-Port $args[0]) -and (Get-EditorState (Join-Path $local $args[0].Mods)) } (T 'instalado' 'installed')
}
$mods = Resolve-Mods $Port $Exe
if (-not $Language) { $saved = Get-EditorLanguage $mods; if ($saved) { $lang = $saved } }
if (-not (Get-EditorState $mods)) { Stop-Here (T "Mamba Editor no está instalado en $mods" "Mamba Editor is not installed in $mods") }
Assert-GameClosed

$data = Join-Path $mods 'MambaEditor'
$hook = Join-Path $mods 'ViceHook.dll'
$others = @(Get-OtherMods $mods)
if ($ask) {
    Say 'step' $mods
    if ((Read-Host (T '  ¿Desinstalar Mamba Editor? (S/N)' '  Uninstall Mamba Editor? (Y/N)')) -notmatch '^\s*[sSyY]') { exit 0 }
    if (-not $Settings) {
        $Settings = if ((Read-Host (T '  ¿Borrar también tus ajustes, favoritos, ropa, personajes y vehículos guardados? (S/N)' '  Delete your settings, favorites and saved clothes, characters and vehicles too? (Y/N)')) -match '^\s*[sSyY]') { 'delete' } else { 'keep' }
    }
}
if (-not $ViceHook) { $ViceHook = if ((Get-HookState $mods) -eq 'same' -and -not $others) { 'delete' } else { 'keep' } }

function Remove-Known([string]$dir, [string]$pattern) {
    if (Test-Path -LiteralPath $dir) { Get-ChildItem -LiteralPath $dir -File -Force | Where-Object Name -match $pattern | Remove-Item -Force }
}
function Remove-IfEmpty([string]$dir) {
    if ((Test-Path -LiteralPath $dir) -and -not (Get-ChildItem -LiteralPath $dir -Force)) { Remove-Item -LiteralPath $dir -Force }
}
Say 'step' (T "Desinstalando de $mods" "Uninstalling from $mods")
try {
    # The menu first: if it cannot be deleted, nothing else is touched
    $asi = Join-Path $mods 'MambaEditor.asi'
    if (Test-Path -LiteralPath $asi) { Remove-Item -LiteralPath $asi -Force }
    # Windows remembers that the game was muted while a clip was open
    if ('muted', 'silenciado' | Where-Object { Test-Path -LiteralPath (Join-Path $data $_) }) {
        Say 'warn' (T 'El juego se cerró silenciado por el editor. Si no se oye, actívalo en el Mezclador de volumen de Windows.' 'The game was closed while muted by the editor. If there is no sound, turn it on in the Windows Volume mixer.')
    }
    foreach ($n in $programFiles + @(if ($Settings -eq 'delete') { $userFiles })) {
        $f = Join-Path $data $n
        if (Test-Path -LiteralPath $f -PathType Leaf) { Remove-Item -LiteralPath $f -Force }
    }
    Remove-Known $mods $asiPattern
    Remove-Known $data $logPattern
    Remove-Known (Join-Path $data 'logs') $logPattern
    Remove-Known (Join-Path $data 'ui') $imagePattern
    Remove-Known (Join-Path $data 'cache') '^\d+\.tmp$'
    foreach ($n in 'versions', 'versiones') { Remove-Known (Join-Path $data $n) $asiPattern }

    if ($ViceHook -eq 'delete' -and (Test-Path -LiteralPath $hook)) {
        Remove-Item -LiteralPath $hook -Force
        foreach ($n in 'ViceHook.log', 'ViceHookLoader.log', 'ViceConsole.log') { $f = Join-Path $mods $n; if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force } }
        # If the installer replaced another ViceHook, the first one goes back to its place
        $mine = 'versions', 'versiones' | ForEach-Object { Join-Path $data $_ } | Where-Object { Test-Path -LiteralPath $_ } |
            ForEach-Object { Get-ChildItem -LiteralPath $_ -File } | Where-Object Name -match '^ViceHook\.dll\.\d{8}-\d{6}' | Sort-Object Name | Select-Object -First 1
        if ($mine) { Move-Item -LiteralPath $mine.FullName -Destination $hook; Say 'info' (T 'Se ha dejado el ViceHook que tenías antes.' 'The ViceHook you had before has been restored.') }
    }
    foreach ($n in 'logs', 'ui', 'cache', 'versions', 'versiones', 'console', 'consola') { Remove-IfEmpty (Join-Path $data $n) }
    Remove-IfEmpty $data
} catch {
    Stop-Here "Error: $($_.Exception.Message)"
}

if (Test-Path -LiteralPath $data) {
    $left = @(Get-ChildItem -LiteralPath $data -Recurse -File -Force | ForEach-Object { $_.FullName.Substring($data.Length + 1) })
    if ($left | Where-Object { $_ -in $userFiles }) { Say 'info' (T "Tus ajustes siguen en $data" "Your settings are still in $data") }
    if ($left | Where-Object { $_ -notin $userFiles }) { Say 'warn' (T "En $data quedan archivos que no son del editor." "Some files that are not from the editor are still in $data") }
}
if ($ViceHook -eq 'keep' -and (Test-Path -LiteralPath $hook)) { Say 'info' (T "ViceHook se conserva$(if ($others) { ': puede usarlo ' + ($others -join ', ') })." "ViceHook is kept$(if ($others) { ': it may be used by ' + ($others -join ', ') }).") }
Say 'done' (T 'Mamba Editor desinstalado. Tus clips y vídeos no se han tocado.' 'Mamba Editor uninstalled. Your clips and videos have not been touched.')
if (-not $Window) { Write-Host '' }
exit 0
