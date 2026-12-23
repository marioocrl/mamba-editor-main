# Mamba Editor - shared by the installer (install.ps1), the uninstaller (uninstall.ps1) and their window (window.ps1).
$local = $env:LOCALAPPDATA

# Language of the texts: Spanish if Windows is in Spanish, English otherwise
function Get-WindowsLanguage { if ((Get-UICulture).TwoLetterISOLanguageName -eq 'es') { 'es' } else { 'en' } }
function T([string]$es, [string]$en) { if ($script:lang -eq 'en') { $en } else { $es } }

# Test = file or folder that shows the port is on this PC
$ports = @(
    @{ Name = 'LarpCity (Community)'; Test = 'CNF-Larp-Community\bin\larp.exe'; Mods = 'CNF-Larp-Community\mods' },
    @{ Name = 'Vodka';                Test = 'AmericasLauncher\sources\vodka\target\release\vodka.exe'; Mods = 'AmericasLauncher\sources\vodka\target\release\mods' },
    @{ Name = 'Vodka-RDNA';           Test = 'AmericasLauncher\sources\vodka-rdna\target\release\vodka.exe'; Mods = 'AmericasLauncher\sources\vodka-rdna\target\release\mods' },
    @{ Name = 'Larp More Better';     Test = 'larp-more-better'; Mods = 'larp-more-better\mods' },
    @{ Name = 'Darner';               Test = 'darner'; Mods = 'darner\mods' }
)
function Test-Port($p) { Test-Path -LiteralPath (Join-Path $local $p.Test) }

# Mods folder for the .exe of a port
function Get-ModsFromExe([string]$file) {
    if ((Split-Path $file -Leaf) -eq 'darner.exe') { return Join-Path $local 'darner\mods' }
    # In the others, next to the .exe, or one level up if it is in bin
    $dir = Split-Path $file -Parent
    if ((Split-Path $dir -Leaf) -eq 'bin' -and (Split-Path $file -Leaf) -ne 'vodka.exe') { $dir = Split-Path $dir -Parent }
    return Join-Path $dir 'mods'
}
function Get-Sha([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
# '' = no ViceHook, 'same' = the included one, 'other' = another version
function Get-HookState([string]$mods) {
    $hook = Join-Path $mods 'ViceHook.dll'
    if (-not (Test-Path -LiteralPath $hook)) { return '' }
    if ((Get-Sha $hook) -eq (Get-Sha (Join-Path $PSScriptRoot 'ViceHook.dll'))) { return 'same' }
    return 'other'
}

# The editor looks for ffmpeg in the same places: its setting, PATH and the winget packages
function Find-Ffmpeg([string]$mods = '') {
    $ini = if ($mods) { Join-Path $mods 'MambaEditor\mambaeditor.ini' }
    if ($ini -and (Test-Path -LiteralPath $ini)) {
        $m = [regex]::Match([IO.File]::ReadAllText($ini), '(?m)^\s*ffmpeg\s*=\s*(.*?)\s*$')
        if ($m.Success -and $m.Groups[1].Value -and (Test-Path -LiteralPath $m.Groups[1].Value)) { return $m.Groups[1].Value }
    }
    $c = Get-Command ffmpeg.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c) { return $c.Source }
    Get-Item -Path (Join-Path $local 'Microsoft\WinGet\Packages\*FFmpeg*\*\bin\ffmpeg.exe') -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
}
function Test-Winget { [bool](Get-Command winget -CommandType Application -ErrorAction SilentlyContinue) }

# Language saved in the editor settings of that port ('' if none). Up to 0.9.1 the key was idioma
function Get-EditorLanguage([string]$mods) {
    $ini = Join-Path $mods 'MambaEditor\mambaeditor.ini'
    if (-not (Test-Path -LiteralPath $ini)) { return '' }
    $m = [regex]::Match([IO.File]::ReadAllText($ini), '(?m)^\s*(?:language|idioma)\s*=\s*(es|en)\s*$')
    if ($m.Success) { $m.Groups[1].Value } else { '' }
}

# ---- what the editor leaves in the mods folder ----
# Inside MambaEditor: files of the program and files of the user. Up to 0.9.1 their names were in Spanish.
$oldDataFiles = 'eventos.tsv', 'estados.tsv', 'ropa.tsv', 'vehiculos.tsv', 'vestuario.tsv', 'idioma_es.tsv', 'reabrir.ps1'
$programFiles = $oldDataFiles + @('anims.dat', 'cutscenes.tsv', 'events.tsv', 'props.tsv', 'states.tsv', 'clothes.tsv', 'vehicles.tsv', 'wardrobe.tsv', 'language_es.tsv', 'licenses.md',
    'export_pending.txt', 'export_done.txt', 'export.wav', 'light.tmp', 'reopen.ps1',
    'console\request.txt', 'console\response.txt', 'console\response.tmp', 'consola\request.txt', 'consola\response.txt', 'consola\response.tmp')
$userFiles = 'mambaeditor.ini', 'mambaeditor.ini.old', 'mambaeditor.ini.tmp', 'favorites.txt', 'options.txt', 'seen_doors.txt', 'saved_vehicles.tsv', 'saved_clothes.tsv', 'vehicle_versions.tsv', 'muted',
    'favoritos.txt', 'opciones.txt', 'puertas_vistas.txt', 'vehiculos_guardados.tsv', 'vestuario_guardado.tsv', 'versiones_coche.tsv', 'silenciado'
$logPattern = '^(MambaEditor|ffmpeg|game|juego)\.log'
$asiPattern = '^MambaEditor\.asi\.'
# 'full' = the editor is installed, 'settings' = only the MambaEditor folder is left, '' = nothing
function Get-EditorState([string]$mods) {
    if (Test-Path -LiteralPath (Join-Path $mods 'MambaEditor.asi')) { return 'full' }
    if (Test-Path -LiteralPath (Join-Path $mods 'MambaEditor')) { return 'settings' }
    return ''
}
# Other mods in that folder, which may need ViceHook
function Get-OtherMods([string]$mods) {
    if (-not (Test-Path -LiteralPath $mods)) { return }
    Get-ChildItem -LiteralPath $mods -File | Where-Object { $_.Extension -in '.asi', '.dll' -and $_.Name -notin 'MambaEditor.asi', 'ViceHook.dll' } | ForEach-Object Name
}

# ---- messages and questions of install.ps1 and uninstall.ps1 ----
# kind: step, info, warn, error, done. With -Window every message is printed with its kind in front, for window.ps1
function Say([string]$kind, [string]$text) {
    if ($Window) { [Console]::WriteLine("@$kind $text"); return }
    $color = @{ step = 'Gray'; info = 'DarkGray'; warn = 'Yellow'; error = 'Red'; done = 'Green' }[$kind]
    Write-Host "  $text" -ForegroundColor $color
}
function Stop-Here([string]$text) { Say 'error' $text; exit 1 }
function Show-Title([string]$version) {
    if ($Window) { return }
    Write-Host ''
    Write-Host "  MAMBA EDITOR $version" -ForegroundColor Magenta
    Write-Host '  Mamba Studios'
    Write-Host ''
}
function Select-Exe {
    Add-Type -AssemblyName System.Windows.Forms
    $d = New-Object System.Windows.Forms.OpenFileDialog
    $d.Title = T 'Elige el .exe de tu port (larp.exe, vodka.exe, darner.exe u otro)' 'Choose the .exe of your port (larp.exe, vodka.exe, darner.exe or another)'
    $d.Filter = T 'Port de GTA VI|larp.exe;vodka.exe;darner.exe|Otro port|*.exe' 'GTA VI port|larp.exe;vodka.exe;darner.exe|Another port|*.exe'
    if ($d.ShowDialog() -ne 'OK') { Stop-Here (T 'No has elegido ningún archivo.' 'No file was chosen.') }
    return $d.FileName
}
# Asks for the port number. $test says which ones are marked with $mark
function Read-Port([string]$question, [scriptblock]$test, [string]$mark) {
    Write-Host "  $question"
    Write-Host ''
    for ($i = 0; $i -lt $ports.Count; $i++) {
        $yes = & $test $ports[$i]
        Write-Host ("  {0}. {1}{2}" -f ($i + 1), $ports[$i].Name, $(if ($yes) { "  ($mark)" })) -ForegroundColor $(if ($yes) { 'Green' } else { 'DarkGray' })
    }
    Write-Host (T '  6. Está en otra carpeta: elegir su .exe' '  6. It is in another folder: choose its .exe')
    Write-Host (T '  0. Salir' '  0. Exit')
    Write-Host ''
    do { $answer = Read-Host (T '  Número' '  Number') } until ($answer -match '^\s*[0-6]\s*$')
    if ([int]$answer -eq 0) { exit 0 }
    return [int]$answer
}
# Mods folder from the port number or its .exe
function Resolve-Mods([int]$port, [string]$exe) {
    if ($port -eq 6 -and -not $exe) { $exe = Select-Exe }
    if ($exe) {
        if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { Stop-Here (T "No existe: $exe" "It does not exist: $exe") }
        return Get-ModsFromExe $exe
    }
    if ($port -lt 1 -or $port -gt $ports.Count) { Stop-Here (T 'Ese port no está en la lista.' 'That port is not in the list.') }
    $p = $ports[$port - 1]
    if (-not (Test-Port $p)) { Stop-Here (T "No encuentro $($p.Name) en su carpeta habitual. Elige su .exe con la opción 6." "$($p.Name) is not in its usual folder. Choose its .exe with option 6.") }
    return Join-Path $local $p.Mods
}
function Assert-GameClosed {
    if (Get-Process -Name larp, vodka, darner, game_scarlett_master -ErrorAction SilentlyContinue) { Stop-Here (T 'El juego está abierto. Ciérralo y vuelve a intentarlo.' 'The game is running. Close it and try again.') }
}
