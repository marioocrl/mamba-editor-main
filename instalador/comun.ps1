# Mamba Editor - lo que comparten el instalador (instalar.ps1) y su ventana (ventana.ps1): textos, ports y dependencias.
$local = $env:LOCALAPPDATA

# Idioma de los textos: español si Windows está en español; si no, inglés
function Get-WindowsLanguage { if ((Get-UICulture).TwoLetterISOLanguageName -eq 'es') { 'es' } else { 'en' } }
function T([string]$es, [string]$en) { if ($script:lang -eq 'en') { $en } else { $es } }

# Test = archivo o carpeta que indica que el port está en este PC
$ports = @(
    @{ Name = 'LarpCity (Community)'; Test = 'CNF-Larp-Community\bin\larp.exe'; Mods = 'CNF-Larp-Community\mods' },
    @{ Name = 'Vodka';                Test = 'AmericasLauncher\sources\vodka\target\release\vodka.exe'; Mods = 'AmericasLauncher\sources\vodka\target\release\mods' },
    @{ Name = 'Vodka-RDNA';           Test = 'AmericasLauncher\sources\vodka-rdna\target\release\vodka.exe'; Mods = 'AmericasLauncher\sources\vodka-rdna\target\release\mods' },
    @{ Name = 'Larp More Better';     Test = 'larp-more-better'; Mods = 'larp-more-better\mods' },
    @{ Name = 'Darner';               Test = 'darner'; Mods = 'darner\mods' }
)
function Test-Port($p) { Test-Path -LiteralPath (Join-Path $local $p.Test) }

# Carpeta de mods que corresponde al .exe de un port
function Get-ModsFromExe([string]$file) {
    if ((Split-Path $file -Leaf) -eq 'darner.exe') { return Join-Path $local 'darner\mods' }
    # En los demás, junto al .exe, o un nivel por encima si está en bin
    $dir = Split-Path $file -Parent
    if ((Split-Path $dir -Leaf) -eq 'bin' -and (Split-Path $file -Leaf) -ne 'vodka.exe') { $dir = Split-Path $dir -Parent }
    return Join-Path $dir 'mods'
}
function Get-Sha([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
# '' = no hay ViceHook, 'igual' = es el incluido, 'otra' = es otra versión
function Get-HookState([string]$mods) {
    $hook = Join-Path $mods 'ViceHook.dll'
    if (-not (Test-Path -LiteralPath $hook)) { return '' }
    if ((Get-Sha $hook) -eq (Get-Sha (Join-Path $PSScriptRoot 'ViceHook.dll'))) { return 'igual' }
    return 'otra'
}

# El editor busca ffmpeg en los mismos sitios: su ajuste, el PATH y los paquetes de winget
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

# Idioma guardado en los ajustes del editor de ese port ('' si no hay)
function Get-EditorLanguage([string]$mods) {
    $ini = Join-Path $mods 'MambaEditor\mambaeditor.ini'
    if (-not (Test-Path -LiteralPath $ini)) { return '' }
    $m = [regex]::Match([IO.File]::ReadAllText($ini), '(?m)^\s*idioma\s*=\s*(es|en)\s*$')
    if ($m.Success) { $m.Groups[1].Value } else { '' }
}
