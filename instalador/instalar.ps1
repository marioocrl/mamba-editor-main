# Mamba Editor - instalador. Lo que sustituye se guarda en MambaEditor\versiones y los registros, en MambaEditor\logs.
#   sin nada     pregunta en la consola (la ventana es ventana.ps1)
#   -Port, -Exe  dónde se instala: número de port o .exe de uno que está en otra carpeta
#   -Idioma      es | en: idioma del editor y de estos mensajes; sin él se conserva el que haya
#   -ViceHook    incluida | mantener: qué hacer si el port ya tiene otra versión; sin él, pregunta
#   -Ffmpeg      instala ffmpeg con winget si falta
#   -Ventana     lo usa ventana.ps1: cada mensaje sale con su clase delante
# Salida: 0 instalado, 1 sin instalar, 3 instalado pero sin ffmpeg
param([int]$Port = 0, [string]$Exe = '', [ValidateSet('', 'es', 'en')][string]$Idioma = '', [ValidateSet('', 'incluida', 'mantener')][string]$ViceHook = '', [switch]$Ffmpeg, [switch]$Ventana)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$src = $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $src 'comun.ps1'))) { Write-Host 'Falta comun.ps1. Descomprime la carpeta completa. / comun.ps1 is missing. Extract the whole folder.' -ForegroundColor Red; exit 1 }
. (Join-Path $src 'comun.ps1')
$lang = if ($Idioma) { $Idioma } else { Get-WindowsLanguage }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

# clase: paso, info, aviso, error, fin
function Say([string]$kind, [string]$text) {
    if ($Ventana) { [Console]::WriteLine("@$kind $text"); return }
    $color = @{ paso = 'Gray'; info = 'DarkGray'; aviso = 'Yellow'; error = 'Red'; fin = 'Green' }[$kind]
    Write-Host "  $text" -ForegroundColor $color
}
function Stop-Install([string]$text) { Say 'error' $text; if (-not $Ventana) { Write-Host (T '  Instalación detenida.' '  Installation stopped.') }; exit 1 }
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
# Deja solo los archivos más recientes de los que cumplen el patrón (la fecha va en el nombre)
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

foreach ($f in 'MambaEditor.asi', 'ViceHook.dll', 'ui', 'datos\anims.dat', 'datos\cutscenes.tsv', 'datos\eventos.tsv', 'datos\props.tsv', 'datos\estados.tsv', 'datos\ropa.tsv', 'datos\vehiculos.tsv', 'datos\vestuario.tsv', 'datos\idioma_es.tsv') {
    if (-not (Test-Path -LiteralPath (Join-Path $src $f))) { Stop-Install (T "Falta $f. Descomprime la carpeta completa antes de instalar." "$f is missing. Extract the whole folder before installing.") }
}
$version = (Get-Item -LiteralPath (Join-Path $src 'MambaEditor.asi')).VersionInfo.FileVersion

if (-not $Ventana) {
    Write-Host ''
    Write-Host "  MAMBA EDITOR $version" -ForegroundColor Magenta
    Write-Host '  Mamba Studios'
    Write-Host ''
}
$ask = -not $Port -and -not $Exe
if ($ask) {
    if (-not $Idioma) {
        Write-Host '  Idioma / Language:  1. Español   2. English'
        do { $answer = Read-Host '  1 / 2' } until ($answer -match '^\s*[12]\s*$')
        $Idioma = if ([int]$answer -eq 2) { 'en' } else { 'es' }
        $lang = $Idioma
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

Say 'paso' (T "Instalando en $mods" "Installing in $mods")
$asi = Join-Path $mods 'MambaEditor.asi'
$data = Join-Path $mods 'MambaEditor'
$logs = Join-Path $data 'logs'
$versions = Join-Path $data 'versiones'
$hook = Join-Path $mods 'ViceHook.dll'
$newAsi = Join-Path $src 'MambaEditor.asi'
$newHook = Join-Path $src 'ViceHook.dll'
$old = ''
try {
    New-Item -ItemType Directory -Force -Path $mods | Out-Null
    if ((Test-Path -LiteralPath $data) -and -not (Test-Path -LiteralPath (Join-Path $data 'ui'))) { Move-Aside $data ".antiguo-$stamp" }
    New-Item -ItemType Directory -Force -Path (Join-Path $data 'ui'), $logs, $versions | Out-Null
    # ViceHook carga el editor. Si ya hay otra versión, decide el usuario.
    if ((Get-HookState $mods) -eq 'otra') {
        if (-not $ViceHook) {
            Say 'aviso' (T 'Este port ya tiene otra versión de ViceHook. Mamba Editor está hecho con la incluida aquí.' 'This port already has another version of ViceHook. Mamba Editor is made with the one included here.')
            $ViceHook = if ((Read-Host (T '  ¿Cambiarla por la incluida? La tuya se conserva renombrada (S/N)' '  Replace it with the included one? Yours is kept, renamed (Y/N)')) -match '^\s*[sSyY]') { 'incluida' } else { 'mantener' }
        }
        if ($ViceHook -eq 'incluida') { Move-Aside $hook ".$stamp" $versions }
    }
    if (-not (Test-Path -LiteralPath $hook)) { Copy-Item -LiteralPath $newHook -Destination $hook }

    # Los editores anteriores usan las mismas teclas
    foreach ($n in 'Mamba.asi', 'EditorVI.asi') { Move-Aside (Join-Path $mods $n) ".desactivado-$stamp" $versions }
    foreach ($n in 'MARIO.asi', 'Kerosene.asi') {
        if (Test-Path -LiteralPath (Join-Path $mods $n)) { Say 'aviso' (T "También está instalado $n y puede usar las mismas teclas." "$n is also installed and may use the same keys.") }
    }

    # Los registros de versiones anteriores estaban sueltos: se recogen en logs. El último queda guardado con la fecha.
    foreach ($n in 'MambaEditor.log', 'ffmpeg.log', 'juego.log', 'juego.log.err') {
        if (Test-Path -LiteralPath (Join-Path $data $n)) { Move-Item -LiteralPath (Join-Path $data $n) -Destination $logs -Force }
    }
    Get-ChildItem -LiteralPath $data -File | Where-Object Name -match '^MambaEditor\.log\.\d{8}-\d{6}' | Move-Item -Destination $logs -Force
    Get-ChildItem -LiteralPath $mods -File | Where-Object Name -match '^MambaEditor\.asi\.\d{8}-\d{6}' | Move-Item -Destination $versions -Force
    Move-Aside (Join-Path $logs 'MambaEditor.log') ".$stamp"
    Limit-Files $logs '^MambaEditor\.log\.\d{8}-\d{6}' 10
    Copy-Item -Path (Join-Path $src 'ui\*.png') -Destination (Join-Path $data 'ui') -Force
    Copy-Item -Path (Join-Path $src 'datos\*') -Destination $data -Force
    # Idioma: se cambia solo esa línea de los ajustes. Si no hay archivo, el editor completa lo demás al abrirse.
    if ($Idioma) {
        $ini = Join-Path $data 'mambaeditor.ini'
        $enc = [Text.Encoding]::GetEncoding(28591)  # byte a byte: lo demás del archivo queda como esté
        $text = ''; $bom = ''
        if (Test-Path -LiteralPath $ini) { $text = $enc.GetString([IO.File]::ReadAllBytes($ini)) }
        if ($text.StartsWith("$([char]0xEF)$([char]0xBB)$([char]0xBF)", 'Ordinal')) { $bom = $text.Substring(0, 3); $text = $text.Substring(3) }
        $line = [regex]'(?m)^[ \t]*idioma[ \t]*=[^\r\n]*'
        if ($line.IsMatch($text)) { $text = $line.Replace($text, "idioma=$Idioma", 1) } else { $text = "idioma=$Idioma`r`n" + $text }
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
        if (Test-Path -LiteralPath $asi) { Move-Item -LiteralPath $asi -Destination (Join-Path $versions "MambaEditor.asi.fallida-$stamp") }
        Move-Item -LiteralPath $old -Destination $asi
        Say 'aviso' (T 'Se ha dejado la versión anterior.' 'The previous version has been restored.')
    }
    Stop-Install "Error: $($_.Exception.Message)"
}

# ffmpeg solo hace falta para exportar vídeo: si no se puede instalar, el editor queda instalado igual
$code = 0
$need = -not (Find-Ffmpeg $mods)
if ($need -and $ask -and -not $Ffmpeg -and (Test-Winget)) {
    $Ffmpeg = (Read-Host (T '  Para exportar vídeo hace falta ffmpeg. ¿Instalarlo ahora? (S/N)' '  Exporting video needs ffmpeg. Install it now? (Y/N)')) -match '^\s*[sSyY]'
}
if ($need -and $Ffmpeg) {
    Say 'paso' (T 'Descargando ffmpeg. Puede tardar unos minutos...' 'Downloading ffmpeg. This can take a few minutes...')
    $why = T 'este PC no tiene winget' 'this PC does not have winget'
    if (Test-Winget) {
        $ErrorActionPreference = 'Continue'
        winget install --id Gyan.FFmpeg --exact --source winget --silent --disable-interactivity --accept-source-agreements --accept-package-agreements | Out-Null
        $why = "winget: 0x{0:X8}" -f $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
    }
    if (-not (Find-Ffmpeg $mods)) { $code = 3; Say 'aviso' (T "No se ha podido instalar ffmpeg ($why). Sin él no se puede exportar vídeo." "Could not install ffmpeg ($why). Video export does not work without it.") }
}
Say 'fin' (T "Mamba Editor $version instalado." "Mamba Editor $version installed.")
if (-not $Ventana) {
    Write-Host (T '  Abre el juego con tu launcher. F4: menú. F2: grabar. F1: noclip.' '  Open the game with your launcher. F4: menu. F2: record. F1: noclip.')
    Write-Host ''
}
exit $code
