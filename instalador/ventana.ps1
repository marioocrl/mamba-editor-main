# Mamba Editor - ventana del instalador: idioma, port y dependencias. Instala con instalar.ps1, en otro proceso para que
# la ventana no se congele. Si no se puede abrir, sigue el instalador de consola.
#   -NoMostrar  prepara la ventana sin enseñarla (para revisarla)
param([switch]$NoMostrar)
$ErrorActionPreference = 'Stop'
$console = Join-Path $PSScriptRoot 'instalar.ps1'
try {
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
. (Join-Path $PSScriptRoot 'comun.ps1')
$lang = Get-WindowsLanguage
$version = (Get-Item -LiteralPath (Join-Path $PSScriptRoot 'MambaEditor.asi')).VersionInfo.FileVersion

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Mamba Editor" Width="500" SizeToContent="Height" WindowStyle="None" ResizeMode="CanMinimize" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen" FontFamily="Segoe UI Semibold" FontSize="14" Foreground="#F9F9F9" UseLayoutRounding="True">
  <Window.Resources>
    <SolidColorBrush x:Key="Panel" Color="#D920202C"/>
    <SolidColorBrush x:Key="Sobre" Color="#FF3A3448"/>
    <SolidColorBrush x:Key="Claro" Color="#F9F9F9"/>
    <SolidColorBrush x:Key="Oscuro" Color="#111111"/>
    <SolidColorBrush x:Key="Rosa" Color="#FD8AB4"/>
    <Style x:Key="Titulo" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Rosa}"/><Setter Property="FontSize" Value="12.5"/><Setter Property="Margin" Value="2,14,0,6"/>
    </Style>
    <Style x:Key="Opcion" TargetType="RadioButton">
      <Setter Property="Foreground" Value="{StaticResource Claro}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Height" Value="32"/><Setter Property="Margin" Value="0,0,0,2"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
        <Border x:Name="B" Background="{StaticResource Panel}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="5">
          <DockPanel Margin="12,0" VerticalAlignment="Center">
            <TextBlock x:Name="R" DockPanel.Dock="Right" Text="{TemplateBinding Tag}" FontSize="12" Foreground="#C8C8D0" VerticalAlignment="Center"/>
            <ContentPresenter VerticalAlignment="Center" HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"/>
          </DockPanel>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="{StaticResource Sobre}"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="{StaticResource Rosa}"/></Trigger>
          <Trigger Property="IsChecked" Value="True">
            <Setter TargetName="B" Property="Background" Value="{StaticResource Claro}"/><Setter TargetName="R" Property="Foreground" Value="#444444"/>
            <Setter Property="Foreground" Value="{StaticResource Oscuro}"/>
          </Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.5"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="{StaticResource Claro}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Height" Value="32"/><Setter Property="Margin" Value="0,0,0,2"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
        <Border x:Name="B" Background="{StaticResource Panel}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="5">
          <DockPanel Margin="12,0" VerticalAlignment="Center">
            <Border x:Name="C" Width="17" Height="17" CornerRadius="3" BorderBrush="#C8C8D0" BorderThickness="1.5" Margin="0,0,10,0">
              <Path x:Name="V" Data="M 2.5,7 L 5.6,10.2 L 11.5,3.6" Stroke="{StaticResource Oscuro}" StrokeThickness="2.2" Visibility="Hidden"/>
            </Border>
            <TextBlock DockPanel.Dock="Right" Text="{TemplateBinding Tag}" FontSize="12" Foreground="#C8C8D0" VerticalAlignment="Center"/>
            <ContentPresenter VerticalAlignment="Center"/>
          </DockPanel>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="{StaticResource Sobre}"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="{StaticResource Rosa}"/></Trigger>
          <Trigger Property="IsChecked" Value="True">
            <Setter TargetName="C" Property="Background" Value="{StaticResource Rosa}"/><Setter TargetName="C" Property="BorderBrush" Value="{StaticResource Rosa}"/>
            <Setter TargetName="V" Property="Visibility" Value="Visible"/>
          </Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="C" Property="Opacity" Value="0.55"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="Boton" TargetType="Button">
      <Setter Property="Foreground" Value="{StaticResource Oscuro}"/><Setter Property="Background" Value="{StaticResource Rosa}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="B" Background="{TemplateBinding Background}" CornerRadius="5" BorderBrush="Transparent" BorderThickness="1.5"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Opacity" Value="0.85"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="{StaticResource Claro}"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="B" Property="Opacity" Value="0.4"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Border x:Name="Marco" CornerRadius="12" Background="#FF20202C" BorderBrush="#40FFFFFF" BorderThickness="1">
    <Grid Margin="26,16,26,22">
      <StackPanel>
        <Image x:Name="Logo" Width="196" Margin="0,8,0,0" RenderOptions.BitmapScalingMode="HighQuality"/>
        <TextBlock x:Name="Version" HorizontalAlignment="Center" FontSize="12" Foreground="#C8C8D0" Margin="0,6,0,0"/>
        <StackPanel x:Name="Opciones">
          <TextBlock x:Name="TIdioma" Style="{StaticResource Titulo}" Margin="2,6,0,6"/>
          <UniformGrid Columns="2">
            <RadioButton x:Name="Es" GroupName="idioma" Style="{StaticResource Opcion}" Content="Español" HorizontalContentAlignment="Center" Margin="0,0,1,0"/>
            <RadioButton x:Name="En" GroupName="idioma" Style="{StaticResource Opcion}" Content="English" HorizontalContentAlignment="Center" Margin="1,0,0,0"/>
          </UniformGrid>
          <TextBlock x:Name="TPort" Style="{StaticResource Titulo}"/>
          <StackPanel x:Name="Ports"/>
          <TextBlock x:Name="TDep" Style="{StaticResource Titulo}"/>
          <CheckBox x:Name="Hook" Content="ViceHook"/>
          <CheckBox x:Name="Ff" Content="ffmpeg"/>
        </StackPanel>
        <TextBlock x:Name="Estado" TextWrapping="Wrap" FontSize="13" MinHeight="36" Margin="2,12,2,8"/>
        <ProgressBar x:Name="Barra" Height="4" IsIndeterminate="False" Visibility="Hidden" Foreground="{StaticResource Rosa}" Background="#40FFFFFF" BorderThickness="0" Margin="0,0,0,10"/>
        <Button x:Name="Instalar" Style="{StaticResource Boton}" Height="40" FontSize="16" IsDefault="True"/>
      </StackPanel>
      <Button x:Name="Cerrar" Style="{StaticResource Boton}" Width="28" Height="28" Background="#66000000" Foreground="#F9F9F9" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,-4,-14,0" Content="&#x2715;" IsCancel="True"/>
    </Grid>
  </Border>
</Window>
"@
$win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
$ui = @{}
foreach ($n in 'Marco', 'Logo', 'Version', 'Opciones', 'TIdioma', 'Es', 'En', 'TPort', 'Ports', 'TDep', 'Hook', 'Ff', 'Estado', 'Barra', 'Instalar', 'Cerrar') { $ui[$n] = $win.FindName($n) }
function Get-Image([string]$name) {
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = New-Object Uri (Join-Path $PSScriptRoot "ui\$name.png"); $b.EndInit()
    $b
}
$back = New-Object Windows.Media.ImageBrush (Get-Image 'fondo')
$back.Stretch = 'UniformToFill'
$ui.Marco.Background = $back
$ui.Logo.Source = Get-Image 'logo'
$ui.Version.Text = "$version  ·  Mamba Studios"

# ---- estado ----
$st = @{ Mods = ''; Exe = ''; Port = 0; Hook = ''; Ffmpeg = $false; Winget = (Test-Winget); Proc = $null; Read = $null; Done = $false; Step = ''; Warn = @(); Error = '' }
$rows = @(); $found = @()
foreach ($p in $ports) {
    $r = New-Object Windows.Controls.RadioButton
    $r.Style = $win.FindResource('Opcion'); $r.GroupName = 'port'; $r.Content = $p.Name; $r.IsEnabled = Test-Port $p; $found += $r.IsEnabled
    [void]$ui.Ports.Children.Add($r); $rows += $r
}
$other = New-Object Windows.Controls.RadioButton
$other.Style = $win.FindResource('Opcion'); $other.GroupName = 'port'; $other.Margin = '0'
[void]$ui.Ports.Children.Add($other)

function Show-Status([string]$text, [string]$color = '#F9F9F9') {
    $ui.Estado.Text = $text
    $ui.Estado.Foreground = (New-Object Windows.Media.BrushConverter).ConvertFromString($color)
}
function Update-Texts {
    $ui.TIdioma.Text = T 'Idioma' 'Language'
    $ui.TPort.Text = T 'Port donde se instala' 'Port to install to'
    $ui.TDep.Text = T 'Dependencias' 'Dependencies'
    for ($i = 0; $i -lt $rows.Count; $i++) { $rows[$i].Tag = if ($found[$i]) { T 'Encontrado' 'Found' } else { T 'No está en este PC' 'Not on this PC' } }
    $other.Content = T 'Otra carpeta...' 'Another folder...'
    $other.Tag = if ($st.Exe) { $e = $st.Exe; if ($e.Length -gt 38) { '...' + $e.Substring($e.Length - 38) } else { $e } } else { T 'Elegir su .exe' 'Choose its .exe' }
    $ui.Hook.Tag = switch ($st.Hook) { 'igual' { T 'Ya instalado' 'Already installed' } 'otra' { T 'Hay otra versión: cambiarla' 'Another version found: replace it' } default { T 'Incluido' 'Included' } }
    $ui.Hook.ToolTip = if ($st.Hook -eq 'otra') { T 'La tuya se guarda en MambaEditor\versiones' 'Yours is kept in MambaEditor\versiones' }
    $ui.Ff.Tag = if ($st.Ffmpeg) { T 'Ya instalado' 'Already installed' } elseif ($st.Winget) { T 'Para exportar vídeo · descarga unos 260 MB' 'To export video · downloads about 260 MB' } else { T 'Para exportar vídeo · instálalo desde ffmpeg.org' 'To export video · install it from ffmpeg.org' }
    $ui.Instalar.Content = if ($st.Done) { T 'Cerrar' 'Close' } else { T 'Instalar' 'Install' }
    if (-not $st.Proc -and -not $st.Done) {
        if ($st.Mods) { Show-Status $st.Mods '#C8C8D0' } else { Show-Status (T 'Elige tu port para continuar.' 'Choose your port to continue.') '#C8C8D0' }
    }
}
# Al elegir port se mira qué dependencias le faltan
function Set-Target([int]$port, [string]$exe) {
    $st.Port = $port; $st.Exe = $exe
    $st.Mods = if ($exe) { Get-ModsFromExe $exe } elseif ($port) { Join-Path $local $ports[$port - 1].Mods } else { '' }
    $st.Hook = if ($st.Mods) { Get-HookState $st.Mods } else { '' }
    $had = $st.Ffmpeg
    $st.Ffmpeg = [bool](Find-Ffmpeg $st.Mods)
    $ui.Hook.IsChecked = $true; $ui.Hook.IsEnabled = $st.Hook -eq 'otra'
    $ui.Ff.IsEnabled = -not $st.Ffmpeg -and $st.Winget
    if ($st.Ffmpeg -or $had -or $null -eq $ui.Ff.Tag) { $ui.Ff.IsChecked = $st.Ffmpeg -or $st.Winget }
    $ui.Instalar.IsEnabled = [bool]$st.Mods
    Update-Texts
}
function Select-Other {
    $d = New-Object Microsoft.Win32.OpenFileDialog
    $d.Title = T 'Elige el .exe de tu port (larp.exe, vodka.exe, darner.exe u otro)' 'Choose the .exe of your port (larp.exe, vodka.exe, darner.exe or another)'
    $d.Filter = T 'Port de GTA VI|larp.exe;vodka.exe;darner.exe|Otro port|*.exe' 'GTA VI port|larp.exe;vodka.exe;darner.exe|Another port|*.exe'
    if ($d.ShowDialog($win)) { Set-Target 0 $d.FileName }
    elseif (-not $st.Exe) {  # sin elegir nada, vuelve el port de antes
        if ($st.Port) { $rows[$st.Port - 1].IsChecked = $true } else { $other.IsChecked = $false }
    }
}

# ---- instalar ----
function Start-Install {
    $a = "-NoProfile -ExecutionPolicy Bypass -File `"$console`" -Ventana -Idioma $lang -ViceHook $(if ($ui.Hook.IsChecked) { 'incluida' } else { 'mantener' })"
    $a += if ($st.Exe) { " -Exe `"$($st.Exe)`"" } else { " -Port $($st.Port)" }
    if ($ui.Ff.IsChecked -and -not $st.Ffmpeg) { $a += ' -Ffmpeg' }
    $i = New-Object Diagnostics.ProcessStartInfo (Join-Path $PSHOME 'powershell.exe'), $a
    $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardOutput = $true; $i.StandardOutputEncoding = [Text.Encoding]::UTF8
    $st.Step = ''; $st.Error = ''; $st.Warn = @()
    $st.Proc = [Diagnostics.Process]::Start($i)
    $st.Read = $st.Proc.StandardOutput.ReadLineAsync()
    $ui.Opciones.IsEnabled = $false; $ui.Instalar.IsEnabled = $false
    $ui.Barra.Visibility = 'Visible'; $ui.Barra.IsIndeterminate = $true
    Show-Status (T 'Instalando...' 'Installing...')
    $timer.Start()
}
function Complete-Install([int]$code) {
    $timer.Stop()
    $st.Proc.Dispose(); $st.Proc = $null
    $ui.Barra.IsIndeterminate = $false; $ui.Barra.Visibility = 'Hidden'
    $ui.Instalar.IsEnabled = $true
    $warn = if ($st.Warn) { "`n" + ($st.Warn -join "`n") } else { '' }
    if ($code -eq 0 -or $code -eq 3) {
        $st.Done = $true
        $st.Hook = Get-HookState $st.Mods; $st.Ffmpeg = [bool](Find-Ffmpeg $st.Mods)
        Update-Texts
        Show-Status ((T 'Instalado. Abre el juego con tu launcher y pulsa F4 para ver el menú.' 'Installed. Open the game with your launcher and press F4 to see the menu.') + $warn) $(if ($warn) { '#FFD98A' } else { '#9BE8A8' })
    } else {
        $ui.Opciones.IsEnabled = $true
        $why = if ($st.Error) { $st.Error } else { T "No se ha podido instalar (código $code)." "Could not install (code $code)." }
        Show-Status ($why + $warn) '#FF9A9A'
    }
    $ui.Instalar.Content = if ($st.Done) { T 'Cerrar' 'Close' } else { T 'Instalar' 'Install' }
}
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(80)
$timer.Add_Tick({
    while ($st.Read -and $st.Read.IsCompleted) {
        $l = $st.Read.Result
        if ($null -eq $l) { $st.Read = $null; break }
        if ($l -match '^@(\w+) (.*)$') {
            $text = $Matches[2]
            switch ($Matches[1]) { 'paso' { $st.Step = $text; Show-Status $text } 'aviso' { $st.Warn += $text } 'error' { $st.Error = $text } }
        }
        $st.Read = $st.Proc.StandardOutput.ReadLineAsync()
    }
    if (-not $st.Read -and $st.Proc.HasExited) { Complete-Install $st.Proc.ExitCode }
})

# ---- mandos ----
$ui.Es.Add_Checked({ $script:lang = 'es'; Update-Texts })
$ui.En.Add_Checked({ $script:lang = 'en'; Update-Texts })
foreach ($r in $rows) { $r.Add_Checked({ Set-Target ($rows.IndexOf($this) + 1) '' }) }
$other.Add_Click({ Select-Other })
$ui.Instalar.Add_Click({ if ($st.Done) { $win.Close() } else { Start-Install } })
$ui.Cerrar.Add_Click({ $win.Close() })
$ui.Marco.Add_MouseLeftButtonDown({ $win.DragMove() })
# Mientras copia no se cierra. Si solo queda ffmpeg, sí: el editor ya está y la descarga sigue sola.
$win.Add_Closing({ if ($st.Proc -and $st.Step -notmatch 'ffmpeg') { $_.Cancel = $true } })

$first = 0
for ($i = 0; $i -lt $ports.Count -and -not $first; $i++) { if ($found[$i]) { $first = $i + 1 } }
if ($first) { $saved = Get-EditorLanguage (Join-Path $local $ports[$first - 1].Mods); if ($saved) { $lang = $saved } }
Set-Target 0 ''
if ($first) { $rows[$first - 1].IsChecked = $true }
if ($lang -eq 'en') { $ui.En.IsChecked = $true } else { $ui.Es.IsChecked = $true }
if ($NoMostrar) { return }
[void]$win.ShowDialog()
} catch {
    if ($NoMostrar) { throw }
    # Sin ventana: el mismo instalador, en una consola a la vista
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -NoExit -File `"$console`""
}
