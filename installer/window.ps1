# Mamba Editor - window of the installer (language, port and dependencies) and of the uninstaller (port and what else to delete).
# The work is done by install.ps1 or uninstall.ps1, in another process so that the window does not freeze. If it cannot be opened,
# the same script takes over in a console.
#   -Uninstall  window of the uninstaller
#   -NoShow     prepares the window without showing it (to check it)
param([switch]$Uninstall, [switch]$NoShow)
$ErrorActionPreference = 'Stop'
$console = Join-Path $PSScriptRoot $(if ($Uninstall) { 'uninstall.ps1' } else { 'install.ps1' })
try {
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
. (Join-Path $PSScriptRoot 'common.ps1')
$lang = Get-WindowsLanguage
$version = (Get-Item -LiteralPath (Join-Path $PSScriptRoot 'MambaEditor.asi')).VersionInfo.FileVersion

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Mamba Editor" Width="500" SizeToContent="Height" WindowStyle="None" ResizeMode="CanMinimize" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen" FontFamily="Segoe UI Semibold" FontSize="14" Foreground="#F9F9F9" UseLayoutRounding="True">
  <Window.Resources>
    <SolidColorBrush x:Key="Panel" Color="#D920202C"/>
    <SolidColorBrush x:Key="Hover" Color="#FF3A3448"/>
    <SolidColorBrush x:Key="Light" Color="#F9F9F9"/>
    <SolidColorBrush x:Key="Dark" Color="#111111"/>
    <SolidColorBrush x:Key="Pink" Color="#FD8AB4"/>
    <Style x:Key="Heading" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Pink}"/><Setter Property="FontSize" Value="12.5"/><Setter Property="Margin" Value="2,14,0,6"/>
    </Style>
    <Style x:Key="Option" TargetType="RadioButton">
      <Setter Property="Foreground" Value="{StaticResource Light}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Height" Value="32"/><Setter Property="Margin" Value="0,0,0,2"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
        <Border x:Name="B" Background="{StaticResource Panel}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="5">
          <DockPanel Margin="12,0" VerticalAlignment="Center">
            <TextBlock x:Name="R" DockPanel.Dock="Right" Text="{TemplateBinding Tag}" FontSize="12" Foreground="#C8C8D0" VerticalAlignment="Center"/>
            <ContentPresenter VerticalAlignment="Center" HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"/>
          </DockPanel>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="{StaticResource Hover}"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="{StaticResource Pink}"/></Trigger>
          <Trigger Property="IsChecked" Value="True">
            <Setter TargetName="B" Property="Background" Value="{StaticResource Light}"/><Setter TargetName="R" Property="Foreground" Value="#444444"/>
            <Setter Property="Foreground" Value="{StaticResource Dark}"/>
          </Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.5"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="{StaticResource Light}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Height" Value="32"/><Setter Property="Margin" Value="0,0,0,2"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
        <Border x:Name="B" Background="{StaticResource Panel}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="5">
          <DockPanel Margin="12,0" VerticalAlignment="Center">
            <Border x:Name="C" Width="17" Height="17" CornerRadius="3" BorderBrush="#C8C8D0" BorderThickness="1.5" Margin="0,0,10,0">
              <Path x:Name="V" Data="M 2.5,7 L 5.6,10.2 L 11.5,3.6" Stroke="{StaticResource Dark}" StrokeThickness="2.2" Visibility="Hidden"/>
            </Border>
            <TextBlock DockPanel.Dock="Right" Text="{TemplateBinding Tag}" FontSize="12" Foreground="#C8C8D0" VerticalAlignment="Center"/>
            <ContentPresenter VerticalAlignment="Center"/>
          </DockPanel>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="{StaticResource Hover}"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="{StaticResource Pink}"/></Trigger>
          <Trigger Property="IsChecked" Value="True">
            <Setter TargetName="C" Property="Background" Value="{StaticResource Pink}"/><Setter TargetName="C" Property="BorderBrush" Value="{StaticResource Pink}"/>
            <Setter TargetName="V" Property="Visibility" Value="Visible"/>
          </Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="C" Property="Opacity" Value="0.55"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="PinkButton" TargetType="Button">
      <Setter Property="Foreground" Value="{StaticResource Dark}"/><Setter Property="Background" Value="{StaticResource Pink}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="B" Background="{TemplateBinding Background}" CornerRadius="5" BorderBrush="Transparent" BorderThickness="1.5"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Opacity" Value="0.85"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="{StaticResource Light}"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="B" Property="Opacity" Value="0.4"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Border x:Name="Frame" CornerRadius="12" Background="#FF20202C" BorderBrush="#40FFFFFF" BorderThickness="1">
    <Grid Margin="26,16,26,22">
      <StackPanel>
        <Image x:Name="Logo" Width="196" Margin="0,8,0,0" RenderOptions.BitmapScalingMode="HighQuality"/>
        <TextBlock x:Name="Version" HorizontalAlignment="Center" FontSize="12" Foreground="#C8C8D0" Margin="0,6,0,0"/>
        <StackPanel x:Name="Options">
          <TextBlock x:Name="TLanguage" Style="{StaticResource Heading}" Margin="2,6,0,6"/>
          <UniformGrid x:Name="Languages" Columns="2">
            <RadioButton x:Name="Es" GroupName="language" Style="{StaticResource Option}" Content="Español" HorizontalContentAlignment="Center" Margin="0,0,1,0"/>
            <RadioButton x:Name="En" GroupName="language" Style="{StaticResource Option}" Content="English" HorizontalContentAlignment="Center" Margin="1,0,0,0"/>
          </UniformGrid>
          <TextBlock x:Name="TPort" Style="{StaticResource Heading}"/>
          <StackPanel x:Name="Ports"/>
          <TextBlock x:Name="TDep" Style="{StaticResource Heading}"/>
          <CheckBox x:Name="Hook" Content="ViceHook"/>
          <CheckBox x:Name="Ff" Content="ffmpeg"/>
        </StackPanel>
        <TextBlock x:Name="Status" TextWrapping="Wrap" FontSize="13" MinHeight="36" Margin="2,12,2,8"/>
        <ProgressBar x:Name="Bar" Height="4" IsIndeterminate="False" Visibility="Hidden" Foreground="{StaticResource Pink}" Background="#40FFFFFF" BorderThickness="0" Margin="0,0,0,10"/>
        <Button x:Name="Install" Style="{StaticResource PinkButton}" Height="40" FontSize="16" IsDefault="True"/>
      </StackPanel>
      <Button x:Name="Close" Style="{StaticResource PinkButton}" Width="28" Height="28" Background="#66000000" Foreground="#F9F9F9" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,-4,-14,0" Content="&#x2715;" IsCancel="True"/>
    </Grid>
  </Border>
</Window>
"@
$win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
$ui = @{}
foreach ($n in 'Frame', 'Logo', 'Version', 'Options', 'TLanguage', 'Languages', 'Es', 'En', 'TPort', 'Ports', 'TDep', 'Hook', 'Ff', 'Status', 'Bar', 'Install', 'Close') { $ui[$n] = $win.FindName($n) }
function Get-Image([string]$name) {
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = New-Object Uri (Join-Path $PSScriptRoot "ui\$name.png"); $b.EndInit()
    $b
}
$back = New-Object Windows.Media.ImageBrush (Get-Image 'background')
$back.Stretch = 'UniformToFill'
$ui.Frame.Background = $back
$ui.Logo.Source = Get-Image 'logo'
$ui.Version.Text = if ($Uninstall) { 'Mamba Studios' } else { "$version  ·  Mamba Studios" }
if ($Uninstall) { $ui.TLanguage.Visibility = 'Collapsed'; $ui.Languages.Visibility = 'Collapsed' }

# ---- state ----
$st = @{ Mods = ''; Exe = ''; Port = 0; Hook = ''; Ffmpeg = $false; Winget = (Test-Winget); Others = @(); Proc = $null; Read = $null; Done = $false; Step = ''; Warn = @(); Error = '' }
$rows = @(); $found = @()
foreach ($p in $ports) {
    $r = New-Object Windows.Controls.RadioButton
    $r.Style = $win.FindResource('Option'); $r.GroupName = 'port'; $r.Content = $p.Name; $r.IsEnabled = (Test-Port $p) -and (-not $Uninstall -or (Get-EditorState (Join-Path $local $p.Mods))); $found += $r.IsEnabled
    [void]$ui.Ports.Children.Add($r); $rows += $r
}
$other = New-Object Windows.Controls.RadioButton
$other.Style = $win.FindResource('Option'); $other.GroupName = 'port'; $other.Margin = '0'
[void]$ui.Ports.Children.Add($other)

function Show-Status([string]$text, [string]$color = '#F9F9F9') {
    $ui.Status.Text = $text
    $ui.Status.Foreground = (New-Object Windows.Media.BrushConverter).ConvertFromString($color)
}
function Update-Button { $ui.Install.Content = if ($st.Done) { T 'Cerrar' 'Close' } elseif ($Uninstall) { T 'Desinstalar' 'Uninstall' } else { T 'Instalar' 'Install' } }
function Update-Texts {
    $ui.TLanguage.Text = T 'Idioma' 'Language'
    for ($i = 0; $i -lt $rows.Count; $i++) {
        $rows[$i].Tag = if (-not (Test-Port $ports[$i])) { T 'No está en este PC' 'Not on this PC' } elseif (-not $Uninstall) { T 'Encontrado' 'Found' } else {
            switch (Get-EditorState (Join-Path $local $ports[$i].Mods)) { 'full' { T 'Instalado' 'Installed' } 'settings' { T 'Solo quedan los ajustes' 'Only the settings are left' } default { T 'No instalado' 'Not installed' } }
        }
    }
    $other.Content = T 'Otra carpeta...' 'Another folder...'
    $other.Tag = if ($st.Exe) { $e = $st.Exe; if ($e.Length -gt 38) { '...' + $e.Substring($e.Length - 38) } else { $e } } else { T 'Elegir su .exe' 'Choose its .exe' }
    if ($Uninstall) { Update-UninstallTexts; return }
    $ui.TPort.Text = T 'Port donde se instala' 'Port to install to'
    $ui.TDep.Text = T 'Dependencias' 'Dependencies'
    $ui.Hook.Tag = switch ($st.Hook) { 'same' { T 'Ya instalado' 'Already installed' } 'other' { T 'Hay otra versión: cambiarla' 'Another version found: replace it' } default { T 'Incluido' 'Included' } }
    $ui.Hook.ToolTip = if ($st.Hook -eq 'other') { T 'La tuya se guarda en MambaEditor\versions' 'Yours is kept in MambaEditor\versions' }
    $ui.Ff.Tag = if ($st.Ffmpeg) { T 'Ya instalado' 'Already installed' } elseif ($st.Winget) { T 'Para exportar vídeo · descarga unos 260 MB' 'To export video · downloads about 260 MB' } else { T 'Para exportar vídeo · instálalo desde ffmpeg.org' 'To export video · install it from ffmpeg.org' }
    Update-Button
    if (-not $st.Proc -and -not $st.Done) {
        if ($st.Mods) { Show-Status $st.Mods '#C8C8D0' } else { Show-Status (T 'Elige tu port para continuar.' 'Choose your port to continue.') '#C8C8D0' }
    }
}
function Update-UninstallTexts {
    $ui.TPort.Text = T 'Port del que se quita' 'Port to remove it from'
    $ui.TDep.Text = T 'Borrar también' 'Also delete'
    $ui.Ff.Content = T 'Ajustes, favoritos, ropa y vehículos guardados' 'Settings, favorites, saved clothes and vehicles'
    $ui.Hook.Tag = if (-not $st.Hook) { T 'No está instalado' 'Not installed' } elseif ($st.Others) { T 'Lo pueden usar otros mods' 'Other mods may use it' } elseif ($st.Hook -eq 'other') { T 'Es otra versión, no la incluida' 'Another version, not the included one' } else { T 'Ningún otro mod lo usa' 'No other mod uses it' }
    $ui.Hook.ToolTip = if ($st.Others) { $st.Others -join ', ' }
    Update-Button
    if ($st.Proc -or $st.Done) { return }
    if (-not $st.Mods) { Show-Status (T 'Elige el port del que quieres quitar el menú.' 'Choose the port you want to remove the menu from.') '#C8C8D0' }
    elseif (-not (Get-EditorState $st.Mods)) { Show-Status (T "Mamba Editor no está instalado en $($st.Mods)" "Mamba Editor is not installed in $($st.Mods)") '#FFD98A' }
    else { Show-Status ($st.Mods + "`n" + (T 'Tus clips y vídeos no se borran.' 'Your clips and videos are not deleted.')) '#C8C8D0' }
}
# Choosing a port checks which dependencies it is missing
function Set-Target([int]$port, [string]$exe) {
    $st.Port = $port; $st.Exe = $exe
    $st.Mods = if ($exe) { Get-ModsFromExe $exe } elseif ($port) { Join-Path $local $ports[$port - 1].Mods } else { '' }
    $st.Hook = if ($st.Mods) { Get-HookState $st.Mods } else { '' }
    if ($Uninstall) {
        # Same rule as uninstall.ps1: ViceHook only goes if it is the included one and no other mod can need it
        $st.Others = @(if ($st.Mods) { Get-OtherMods $st.Mods })
        $ui.Hook.IsEnabled = [bool]$st.Hook
        $ui.Hook.IsChecked = $st.Hook -eq 'same' -and -not $st.Others
        $ui.Install.IsEnabled = $st.Mods -and (Get-EditorState $st.Mods)
        Update-Texts
        return
    }
    $had = $st.Ffmpeg
    $st.Ffmpeg = [bool](Find-Ffmpeg $st.Mods)
    $ui.Hook.IsChecked = $true; $ui.Hook.IsEnabled = $st.Hook -eq 'other'
    $ui.Ff.IsEnabled = -not $st.Ffmpeg -and $st.Winget
    if ($st.Ffmpeg -or $had -or $null -eq $ui.Ff.Tag) { $ui.Ff.IsChecked = $st.Ffmpeg -or $st.Winget }
    $ui.Install.IsEnabled = [bool]$st.Mods
    Update-Texts
}
function Select-Other {
    $d = New-Object Microsoft.Win32.OpenFileDialog
    $d.Title = T 'Elige el .exe de tu port (larp.exe, vodka.exe, darner.exe u otro)' 'Choose the .exe of your port (larp.exe, vodka.exe, darner.exe or another)'
    $d.Filter = T 'Port de GTA VI|larp.exe;vodka.exe;darner.exe|Otro port|*.exe' 'GTA VI port|larp.exe;vodka.exe;darner.exe|Another port|*.exe'
    if ($d.ShowDialog($win)) { Set-Target 0 $d.FileName }
    elseif (-not $st.Exe) {  # nothing chosen: back to the previous port
        if ($st.Port) { $rows[$st.Port - 1].IsChecked = $true } else { $other.IsChecked = $false }
    }
}

# ---- install ----
function Start-Install {
    $a = "-NoProfile -ExecutionPolicy Bypass -File `"$console`" -Window -Language $lang -ViceHook "
    $a += if (-not $ui.Hook.IsChecked) { 'keep' } elseif ($Uninstall) { 'delete' } else { 'included' }
    if ($Uninstall) { $a += " -Settings $(if ($ui.Ff.IsChecked) { 'delete' } else { 'keep' })" }
    $a += if ($st.Exe) { " -Exe `"$($st.Exe)`"" } else { " -Port $($st.Port)" }
    if (-not $Uninstall -and $ui.Ff.IsChecked -and -not $st.Ffmpeg) { $a += ' -Ffmpeg' }
    $i = New-Object Diagnostics.ProcessStartInfo (Join-Path $PSHOME 'powershell.exe'), $a
    $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardOutput = $true; $i.StandardOutputEncoding = [Text.Encoding]::UTF8
    $st.Step = ''; $st.Error = ''; $st.Warn = @()
    $st.Proc = [Diagnostics.Process]::Start($i)
    $st.Read = $st.Proc.StandardOutput.ReadLineAsync()
    $ui.Options.IsEnabled = $false; $ui.Install.IsEnabled = $false
    $ui.Bar.Visibility = 'Visible'; $ui.Bar.IsIndeterminate = $true
    Show-Status $(if ($Uninstall) { T 'Desinstalando...' 'Uninstalling...' } else { T 'Instalando...' 'Installing...' })
    $timer.Start()
}
function Complete-Install([int]$code) {
    $timer.Stop()
    $st.Proc.Dispose(); $st.Proc = $null
    $ui.Bar.IsIndeterminate = $false; $ui.Bar.Visibility = 'Hidden'
    $ui.Install.IsEnabled = $true
    $warn = if ($st.Warn) { "`n" + ($st.Warn -join "`n") } else { '' }
    if ($code -eq 0 -or $code -eq 3) {
        $st.Done = $true
        $st.Hook = Get-HookState $st.Mods; $st.Ffmpeg = [bool](Find-Ffmpeg $st.Mods)
        Update-Texts
        if ($Uninstall) { $good = (T 'Desinstalado. Tus clips y vídeos no se han tocado.' 'Uninstalled. Your clips and videos have not been touched.') }
        else { $good = (T 'Instalado. Abre el juego con tu launcher y pulsa F4 para ver el menú.' 'Installed. Open the game with your launcher and press F4 to see the menu.') }
        Show-Status ($good + $warn) $(if ($warn) { '#FFD98A' } else { '#9BE8A8' })
    } else {
        $ui.Options.IsEnabled = $true
        $why = if ($st.Error) { $st.Error } else { T "No se ha podido terminar (código $code)." "Could not finish (code $code)." }
        Show-Status ($why + $warn) '#FF9A9A'
    }
    Update-Button
}
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(80)
$timer.Add_Tick({
    while ($st.Read -and $st.Read.IsCompleted) {
        $l = $st.Read.Result
        if ($null -eq $l) { $st.Read = $null; break }
        if ($l -match '^@(\w+) (.*)$') {
            $text = $Matches[2]
            switch ($Matches[1]) { 'step' { $st.Step = $text; Show-Status $text } 'warn' { $st.Warn += $text } 'error' { $st.Error = $text } }
        }
        $st.Read = $st.Proc.StandardOutput.ReadLineAsync()
    }
    if (-not $st.Read -and $st.Proc.HasExited) { Complete-Install $st.Proc.ExitCode }
})

# ---- controls ----
$ui.Es.Add_Checked({ $script:lang = 'es'; Update-Texts })
$ui.En.Add_Checked({ $script:lang = 'en'; Update-Texts })
foreach ($r in $rows) { $r.Add_Checked({ Set-Target ($rows.IndexOf($this) + 1) '' }) }
$other.Add_Click({ Select-Other })
$ui.Install.Add_Click({ if ($st.Done) { $win.Close() } else { Start-Install } })
$ui.Close.Add_Click({ $win.Close() })
$ui.Frame.Add_MouseLeftButtonDown({ $win.DragMove() })
# It does not close while copying. If only ffmpeg is left it does: the editor is installed and the download goes on by itself.
$win.Add_Closing({ if ($st.Proc -and $st.Step -notmatch 'ffmpeg') { $_.Cancel = $true } })

$first = 0
for ($i = 0; $i -lt $ports.Count -and -not $first; $i++) { if ($found[$i]) { $first = $i + 1 } }
if ($first) { $saved = Get-EditorLanguage (Join-Path $local $ports[$first - 1].Mods); if ($saved) { $lang = $saved } }
Set-Target 0 ''
if ($first) { $rows[$first - 1].IsChecked = $true }
if ($lang -eq 'en') { $ui.En.IsChecked = $true } else { $ui.Es.IsChecked = $true }
if ($NoShow) { return }
[void]$win.ShowDialog()
} catch {
    if ($NoShow) { throw }
    # No window: the same script, in a visible console
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -NoExit -File `"$console`""
}
