# Mamba Editor - shared by the installer (install.ps1), the uninstaller (uninstall.ps1), the settings (configure.ps1), the updates (update.ps1) and their window (window.ps1).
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

# ---- settings of the editor (mambaeditor.ini) ----
# The ones that can be changed from outside, with their default value and the name they had up to 0.9.1
$settingDefaults = [ordered]@{ language = ''; export_folder = ''; clips = ''; key_menu = '115'; key_record = '113'; key_discard = '114'; key_noclip = '112'; key_save_replay = '116'; replay_seconds = '0'; record_sound = '1'; record_limit = '60'; auto_update = '0' }
$settingOld = @{ language = 'idioma'; export_folder = 'carpeta_exportar'; key_menu = 'tecla_menu'; key_record = 'tecla_grabar'; key_discard = 'tecla_descartar'; key_noclip = 'tecla_noclip'; key_save_replay = 'tecla_guardar_repeticion'; replay_seconds = 'repeticion_segundos'; record_sound = 'grabar_sonido' }
$bytes = [Text.Encoding]::GetEncoding(28591)  # one letter per byte: what is not changed in the file stays as it was
function Get-SettingLine([string]$key) { [regex]("(?m)^[ \t]*(?:$key$(if ($settingOld[$key]) { '|' + $settingOld[$key] }))[ \t]*=[ \t]*([^\r\n]*)") }
function Get-EditorSettings([string]$mods) {
    $ini = Join-Path $mods 'MambaEditor\mambaeditor.ini'
    $text = if (Test-Path -LiteralPath $ini) { [IO.File]::ReadAllText($ini) } else { '' }
    $r = @{}
    foreach ($k in $settingDefaults.Keys) {
        $m = (Get-SettingLine $k).Match($text)
        $r[$k] = if ($m.Success -and $m.Groups[1].Value.Trim()) { $m.Groups[1].Value.Trim() } else { $settingDefaults[$k] }
    }
    return $r
}
# Changes only those lines. Without a file, the editor fills in the rest when it starts.
function Set-EditorSettings([string]$mods, $values) {
    $dir = Join-Path $mods 'MambaEditor'
    $ini = Join-Path $dir 'mambaeditor.ini'
    $text = ''; $bom = ''
    if (Test-Path -LiteralPath $ini) { $text = $bytes.GetString([IO.File]::ReadAllBytes($ini)) } else { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    if ($text.StartsWith("$([char]0xEF)$([char]0xBB)$([char]0xBF)", 'Ordinal')) { $bom = $text.Substring(0, 3); $text = $text.Substring(3) }
    foreach ($k in $values.Keys) {
        $new = "$k=" + $bytes.GetString([Text.Encoding]::UTF8.GetBytes([string]$values[$k]))
        $line = Get-SettingLine $k
        if ($line.IsMatch($text)) { $text = $line.Replace($text, $new.Replace('$', '$$'), 1) }
        else { if ($text -and -not $text.EndsWith("`n")) { $text += "`r`n" }; $text += "$new`r`n" }
    }
    [IO.File]::WriteAllBytes($ini, $bytes.GetBytes($bom + $text))
}
# Language saved in the editor settings of that port ('' if none)
function Get-EditorLanguage([string]$mods) { $l = (Get-EditorSettings $mods).language; if ($l -in 'es', 'en') { $l } else { '' } }

# An image of the menu, from inside MambaEditor.asi (source\tools\pack_ui.ps1 explains the format)
function Get-MenuImage([string]$name) {
    if (-not $script:pak) { $script:pak = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'MambaEditor.asi')); $script:pakAt = $bytes.GetString($script:pak).IndexOf('MAMBAPAK', [StringComparison]::Ordinal) }
    if ($script:pakAt -lt 0) { throw 'No images' }
    for ($i = 0; $i -lt [BitConverter]::ToUInt32($script:pak, $script:pakAt + 8); $i++) {
        $e = $script:pakAt + 12 + 40 * $i
        if ([Text.Encoding]::ASCII.GetString($script:pak, $e, 32).TrimEnd([char]0) -ne $name) { continue }
        $b = New-Object byte[] ([BitConverter]::ToUInt32($script:pak, $e + 36))
        [Array]::Copy($script:pak, $script:pakAt + [BitConverter]::ToUInt32($script:pak, $e + 32), $b, 0, $b.Length)
        return , $b
    }
    throw "No image $name"
}

# ---- what the editor leaves in the mods folder ----
# Inside MambaEditor: files of the program and files of the user. Up to 0.9.1 their names were in Spanish.
$oldDataFiles = 'eventos.tsv', 'estados.tsv', 'ropa.tsv', 'vehiculos.tsv', 'vestuario.tsv', 'idioma_es.tsv', 'reabrir.ps1'
$programFiles = $oldDataFiles + @('anims.dat', 'cutscenes.tsv', 'events.tsv', 'props.tsv', 'states.tsv', 'clothes.tsv', 'vehicles.tsv', 'wardrobe.tsv', 'peds.tsv', 'peds.dat', 'accounts.dat', 'language_es.tsv', 'licenses.md',
    'export_pending.txt', 'export_done.txt', 'export.wav', 'light.tmp', 'reopen.ps1',
    'console\request.txt', 'console\response.txt', 'console\response.tmp', 'consola\request.txt', 'consola\response.txt', 'consola\response.tmp')
$userFiles = 'mambaeditor.ini', 'mambaeditor.ini.old', 'mambaeditor.ini.tmp', 'favorites.txt', 'options.txt', 'seen_doors.txt', 'saved_vehicles.tsv', 'saved_clothes.tsv', 'saved_characters.tsv', 'vehicle_versions.tsv', 'muted',
    'favoritos.txt', 'opciones.txt', 'puertas_vistas.txt', 'vehiculos_guardados.tsv', 'vestuario_guardado.tsv', 'versiones_coche.tsv', 'silenciado'
$logPattern = '^(MambaEditor|ffmpeg|game|juego)\.log'
$asiPattern = '^MambaEditor\.asi\.'
# Images that were loose in MambaEditor\ui up to 0.9.4, also with their Spanish names
$imagePattern = '^(key_\w+|loading_\d\d|background|camera|cursor|divider_(light|pink)|logo|tab(_active)?|veil|vignette|tecla_\w+|carga_\d\d|camara|divisor_(claro|rosa)|fondo|pestana(_activa)?|velo|vineta)\.png$'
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
function Test-GameOpen { [bool](Get-Process -Name larp, vodka, darner, game_scarlett_master -ErrorAction SilentlyContinue) }
function Assert-GameClosed {
    if (Test-GameOpen) { Stop-Here (T 'El juego está abierto. Ciérralo y vuelve a intentarlo.' 'The game is running. Close it and try again.') }
}
