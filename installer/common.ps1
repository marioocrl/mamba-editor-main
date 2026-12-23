# Mamba Editor - shared by the installer (install.ps1) and its window (window.ps1): texts, ports and dependencies.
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
