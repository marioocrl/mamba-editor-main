# Mamba Editor - updates: compares the installed version with the last one published on GitHub and installs it.
#   -Port, -Exe   where it is installed: port number, or the .exe of one that is in another folder
#   -Check        only looks: installs nothing
#   -Language     es | en: language of these messages; without it, the one of the editor
#   -Window       used by window.ps1: every message is printed with its kind in front
# The zip is only used if it comes from the public repository and its SHA256 is the one GitHub gives for it. It is installed by its own
# install.ps1, with the game closed. If anything fails, what was installed stays as it was.
# Exit code: 0 up to date or updated, 1 failed, 2 there is a new version and it was not installed (-Check, or the game is running)
param([int]$Port = 0, [string]$Exe = '', [switch]$Check, [ValidateSet('', 'es', 'en')][string]$Language = '', [switch]$Window)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'  # its bar makes the download much slower
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$src = $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $src 'common.ps1'))) { Write-Host 'Falta common.ps1. Descomprime la carpeta completa. / common.ps1 is missing. Extract the whole folder.' -ForegroundColor Red; exit 1 }
. (Join-Path $src 'common.ps1')
$repo = 'marioocrl/mamba-editor-main'
$lang = if ($Language) { $Language } else { Get-WindowsLanguage }

function Get-Version3([string]$v) { $x = [version]$v; New-Object Version $x.Major, $x.Minor, ([math]::Max(0, $x.Build)) }
# Files to keep a copy of, and how to put them back if something fails
function Save-Copies($files, [string]$dir) {
    $n = 0
    foreach ($f in $files) {
        $c = Join-Path $dir "$n"; $n++
        $had = Test-Path -LiteralPath $f
        if ($had) { Copy-Item -LiteralPath $f -Destination $c }
        @{ File = $f; Copy = $c; Had = $had }
    }
}
function Restore-Copies($copies) {
    foreach ($c in $copies) {
        if (-not $c.Had) { Remove-Item -LiteralPath $c.File -Force -ErrorAction SilentlyContinue }
        elseif (-not (Test-Path -LiteralPath $c.File) -or (Get-Sha $c.File) -ne (Get-Sha $c.Copy)) { Copy-Item -LiteralPath $c.Copy -Destination $c.File -Force }
    }
}

$mods = Resolve-Mods $Port $Exe
$saved = Get-EditorLanguage $mods
if (-not $Language -and $saved) { $lang = $saved }
$asi = Join-Path $mods 'MambaEditor.asi'
if (-not (Test-Path -LiteralPath $asi)) { Stop-Here (T "Mamba Editor no está instalado en $mods" "Mamba Editor is not installed in $mods") }

# 1. The last version published
Say 'step' (T 'Buscando actualización...' 'Looking for updates...')
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $now = Get-Version3 (Get-Item -LiteralPath $asi).VersionInfo.FileVersion
    $r = (Invoke-WebRequest -Uri "https://api.github.com/repos/$repo/releases/latest" -UserAgent 'MambaEditor' -UseBasicParsing -TimeoutSec 20).Content | ConvertFrom-Json
    if ($r.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw $r.tag_name }
    $new = $Matches[1]
} catch { Stop-Here (T "No se ha podido consultar GitHub. Comprueba la conexión o prueba más tarde. ($($_.Exception.Message))" "Could not reach GitHub. Check the connection or try again later. ($($_.Exception.Message))") }
if ($Window) { Say 'latest' $new }
if ((Get-Version3 $new) -le $now) {
    Say 'done' (T "Tienes la última versión. Instalada: $now. Publicada: $new." "You have the latest version. Installed: $now. Published: $new.")
    exit 0
}
if ($Check) { Say 'info' (T "Hay una versión nueva: $new. Tienes la $now." "There is a new version: $new. You have $now."); exit 2 }
if (Test-GameOpen) { Say 'warn' (T "Hay una versión nueva ($new), pero el juego está abierto. Ciérralo y vuelve a intentarlo." "There is a new version ($new), but the game is running. Close it and try again."); exit 2 }

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('MambaEditor-update-' + [guid]::NewGuid().ToString('N'))
$installed = $false; $code = 1
$copies = @()
try {
    # What an update that was cut short left behind
    Get-ChildItem -LiteralPath ([IO.Path]::GetTempPath()) -Directory -Filter 'MambaEditor-update-*' | Where-Object LastWriteTime -lt (Get-Date).AddDays(-1) | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Path $tmp, "$tmp\new", "$tmp\old", "$tmp\folder" | Out-Null

    # 2. Its zip: from that repository, and with the SHA256 GitHub has for it
    $name = "Mamba-Editor-$new.zip"
    $a = @($r.assets | Where-Object name -eq $name)
    if ($a.Count -ne 1 -or $a[0].browser_download_url -ne "https://github.com/$repo/releases/download/v$new/$name" -or $a[0].digest -notmatch '^sha256:([0-9a-f]{64})$') {
        throw (T "La versión $new no trae el archivo esperado." "Version $new does not have the expected file.")
    }
    $sha = $Matches[1]
    Say 'step' (T "Descargando la versión $new..." "Downloading version $new...")
    $zip = Join-Path $tmp $name
    Invoke-WebRequest -Uri $a[0].browser_download_url -OutFile $zip -UserAgent 'MambaEditor' -UseBasicParsing -TimeoutSec 300
    if ((Get-Sha $zip) -ne $sha) { throw (T 'El archivo descargado no coincide con el de GitHub.' 'The downloaded file does not match the one on GitHub.') }

    # 3. Everything inside its own folder, and no file missing
    Say 'step' (T 'Comprobando los archivos...' 'Checking the files...')
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $z = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $names = foreach ($e in $z.Entries) {
            if ($e.FullName.EndsWith('/')) { continue }
            if ($e.FullName -notmatch '^Mamba Editor/((?:[A-Za-z0-9_-][A-Za-z0-9_. -]*/)*[A-Za-z0-9_-][A-Za-z0-9_. -]*)$') { throw (T "Archivo inesperado: $($e.FullName)" "Unexpected file: $($e.FullName)") }
            $f = $Matches[1].Replace('/', '\')
            $to = Join-Path "$tmp\new" $f
            New-Item -ItemType Directory -Force -Path (Split-Path $to -Parent) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $to)
            $f
        }
    } finally { $z.Dispose() }
    foreach ($f in 'Install Mamba Editor.bat', 'Configure Mamba Editor.bat', 'Uninstall Mamba Editor.bat', 'installer\install.ps1', 'installer\common.ps1', 'installer\window.ps1', 'installer\MambaEditor.asi', 'installer\ViceHook.dll', 'installer\data\anims.dat') {
        if ($names -notcontains $f) { throw (T "Falta $f en la versión $new." "$f is missing in version $new.") }
    }
    if ((Get-Version3 (Get-Item -LiteralPath "$tmp\new\installer\MambaEditor.asi").VersionInfo.FileVersion) -ne (Get-Version3 $new)) { throw (T "El menú descargado no es la versión $new." "The downloaded menu is not version $new.") }

    # 4. Its own installer, for the same port. ViceHook is only changed if it is the one that came with the editor.
    if (Test-GameOpen) { throw (T 'El juego está abierto. Ciérralo y vuelve a intentarlo.' 'The game is running. Close it and try again.') }
    if ($Window) { Say 'lock' '' }  # from here the window does not close
    Say 'step' (T "Instalando la versión $new..." "Installing version $new...")
    $data = Join-Path $mods 'MambaEditor'
    $copies = @(Save-Copies (@($asi, (Join-Path $mods 'ViceHook.dll'), (Join-Path $data 'mambaeditor.ini')) + @($names -like 'installer\data\*' | ForEach-Object { Join-Path $data (Split-Path $_ -Leaf) })) "$tmp\old")
    $arg = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$tmp\new\installer\install.ps1", '-Window', '-ViceHook', $(if ((Get-HookState $mods) -eq 'other') { 'keep' } else { 'included' }))
    $arg += if ($Exe) { '-Exe', $Exe } else { '-Port', $Port }
    if ($saved) { $arg += '-Language', $saved }
    $why = ''
    & (Join-Path $PSHOME 'powershell.exe') $arg | ForEach-Object {
        if ($_ -match '^@(warn|error) (.*)$') { if ($Matches[1] -eq 'error') { $why = $Matches[2] } else { Say 'warn' $Matches[2] } }
    }
    if ($LASTEXITCODE -notin 0, 3) { throw $(if ($why) { $why } else { T "No se ha podido instalar (código $LASTEXITCODE)." "Could not install (code $LASTEXITCODE)." }) }
    if ((Get-Sha $asi) -ne (Get-Sha "$tmp\new\installer\MambaEditor.asi")) { throw (T 'La copia no coincide con el original.' 'The copy does not match the original.') }
    $installed = $true; $code = 0

    # 5. This folder too, so that installing from it later does not bring the old version back. The one of the source code is left alone.
    $root = Split-Path $src -Parent
    if ((Split-Path $src -Leaf) -ne 'installer' -or (Test-Path -LiteralPath (Join-Path $root 'source')) -or (Test-Path -LiteralPath (Join-Path $root '.git'))) {
        Say 'warn' (T 'Esta carpeta no se ha actualizado: es la del código.' 'This folder was not updated: it is the one with the source code.')
    } else {
        $copies = @(Save-Copies ($names | ForEach-Object { Join-Path $root $_ }) "$tmp\folder")
        foreach ($f in $names) {
            $to = Join-Path $root $f
            if ((Test-Path -LiteralPath $to) -and (Get-Sha $to) -eq (Get-Sha "$tmp\new\$f")) { continue }
            # A .bat that is running cannot change: cmd reads it line by line
            if (-not $Window -and $f -eq 'Configure Mamba Editor.bat') { Say 'warn' (T "$f no se ha cambiado porque está en uso." "$f was not changed because it is in use."); continue }
            New-Item -ItemType Directory -Force -Path (Split-Path $to -Parent) | Out-Null
            Copy-Item -LiteralPath "$tmp\new\$f" -Destination $to -Force
        }
    }
} catch {
    $what = $_.Exception.Message
    try { Restore-Copies $copies } catch { $what += " $($_.Exception.Message)" }
    if (-not $installed) { Say 'error' (T "No se ha actualizado: $what Sigue la versión $now." "Not updated: $what Version $now is still installed.") }
    else { Say 'warn' (T "Esta carpeta sigue siendo la anterior ($what). Descarga la nueva de github.com/$repo" "This folder is still the previous one ($what). Download the new one from github.com/$repo") }
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
if ($installed) { Say 'done' (T "Actualizado de la $now a la $new. Tus ajustes y clips siguen igual." "Updated from $now to $new. Your settings and clips are kept.") }
exit $code
