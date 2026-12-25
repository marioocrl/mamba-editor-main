# Mamba Editor - window of the installer (language, port and dependencies), of the uninstaller (port and what else to delete) and of the settings.
# Installing and uninstalling is done by install.ps1 or uninstall.ps1, in another process so that the window does not freeze. The settings are
# saved from here. If the window cannot be opened, the script of each one takes over in a console.
#   -Uninstall  window of the uninstaller
#   -Configure  window of the settings
#   -NoShow     prepares the window without showing it (to check it)
param([switch]$Uninstall, [switch]$Configure, [switch]$NoShow)
$ErrorActionPreference = 'Stop'
$console = Join-Path $PSScriptRoot $(if ($Uninstall) { 'uninstall.ps1' } elseif ($Configure) { 'configure.ps1' } else { 'install.ps1' })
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
    <Style x:Key="Row" TargetType="Button">
      <Setter Property="Foreground" Value="{StaticResource Light}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Height" Value="32"/><Setter Property="Margin" Value="0,0,0,2"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="B" Background="{StaticResource Panel}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="5">
          <DockPanel Margin="12,0" VerticalAlignment="Center">
            <TextBlock DockPanel.Dock="Right" Text="{TemplateBinding Tag}" FontSize="12" Foreground="{StaticResource Pink}" VerticalAlignment="Center" Margin="10,0,0,0"/>
            <ContentPresenter VerticalAlignment="Center"/>
          </DockPanel>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="{StaticResource Hover}"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="{StaticResource Pink}"/></Trigger>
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
          <StackPanel x:Name="Settings" Visibility="Collapsed">
            <TextBlock x:Name="TVideos" Style="{StaticResource Heading}"/>
            <DockPanel><Button x:Name="VideosReset" DockPanel.Dock="Right" Style="{StaticResource Row}" Content="&#x21BA;" Margin="2,0,0,2"/><Button x:Name="Videos" Style="{StaticResource Row}"/></DockPanel>
            <TextBlock x:Name="TClips" Style="{StaticResource Heading}"/>
            <DockPanel><Button x:Name="ClipsReset" DockPanel.Dock="Right" Style="{StaticResource Row}" Content="&#x21BA;" Margin="2,0,0,2"/><Button x:Name="Clips" Style="{StaticResource Row}"/></DockPanel>
            <TextBlock x:Name="TKeys" Style="{StaticResource Heading}"/>
            <UniformGrid x:Name="Keys" Columns="2"/>
            <TextBlock x:Name="TReplay" Style="{StaticResource Heading}"/>
            <UniformGrid x:Name="Replay" Columns="4"/>
            <CheckBox x:Name="Sound" Margin="0,10,0,2"/>
            <TextBlock x:Name="TLimit" Style="{StaticResource Heading}"/>
            <UniformGrid x:Name="Limit" Columns="6"/>
            <TextBlock x:Name="TUpdates" Style="{StaticResource Heading}"/>
            <CheckBox x:Name="AutoUpdate"/>
            <Button x:Name="Find" Style="{StaticResource Row}"/>
          </StackPanel>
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
foreach ($n in 'Frame', 'Logo', 'Version', 'Options', 'TLanguage', 'Languages', 'Es', 'En', 'TPort', 'Ports', 'TDep', 'Hook', 'Ff', 'Settings', 'TVideos', 'Videos', 'VideosReset', 'TClips', 'Clips', 'ClipsReset', 'TKeys', 'Keys', 'TReplay', 'Replay', 'Sound', 'TLimit', 'Limit', 'TUpdates', 'AutoUpdate', 'Find', 'Status', 'Bar', 'Install', 'Close') { $ui[$n] = $win.FindName($n) }
function Get-Image([string]$name) {
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.StreamSource = New-Object IO.MemoryStream (, (Get-MenuImage $name)); $b.EndInit()
    $b
}
$back = New-Object Windows.Media.ImageBrush (Get-Image 'background')
$back.Stretch = 'UniformToFill'
$ui.Frame.Background = $back
$ui.Logo.Source = Get-Image 'logo'
$ui.Version.Text = if ($Uninstall) { 'Mamba Studios' } else { "$version  ·  Mamba Studios" }
if ($Uninstall) { $ui.TLanguage.Visibility = 'Collapsed'; $ui.Languages.Visibility = 'Collapsed' }
if ($Configure) { foreach ($n in 'TDep', 'Hook', 'Ff') { $ui[$n].Visibility = 'Collapsed' }; $ui.Settings.Visibility = 'Visible'; $ui.Logo.Width = 150 }

# ---- state ----
$st = @{ Mods = ''; Exe = ''; Port = 0; Hook = ''; Ffmpeg = $false; Winget = (Test-Winget); Others = @(); Proc = $null; Read = $null; Done = $false; Step = ''; Warn = @(); Error = ''; Cfg = $null; Wait = ''; Job = ''; Lock = $false; Latest = ''; Had = ''; Auto = $false }
$rows = @(); $found = @()
foreach ($p in $ports) {
    $r = New-Object Windows.Controls.RadioButton
    $r.Style = $win.FindResource('Option'); $r.GroupName = 'port'; $r.Content = $p.Name; $r.IsEnabled = (Test-Port $p) -and (-not ($Uninstall -or $Configure) -or (Get-EditorState (Join-Path $local $p.Mods))); $found += $r.IsEnabled
    if ($Configure -and -not $r.IsEnabled) { $r.Visibility = 'Collapsed' }  # that window is long: only where it is installed
    [void]$ui.Ports.Children.Add($r); $rows += $r
}
$other = New-Object Windows.Controls.RadioButton
$other.Style = $win.FindResource('Option'); $other.GroupName = 'port'; $other.Margin = '0'
[void]$ui.Ports.Children.Add($other)

function Show-Status([string]$text, [string]$color = '#F9F9F9') {
    $ui.Status.Text = $text
    $ui.Status.Foreground = (New-Object Windows.Media.BrushConverter).ConvertFromString($color)
}
function Update-Button { $ui.Install.Content = if ($st.Done) { T 'Cerrar' 'Close' } elseif ($Uninstall) { T 'Desinstalar' 'Uninstall' } elseif ($Configure) { T 'Guardar' 'Save' } else { T 'Instalar' 'Install' } }
function Update-Texts {
    $ui.TLanguage.Text = T 'Idioma' 'Language'
    for ($i = 0; $i -lt $rows.Count; $i++) {
        $rows[$i].Tag = if (-not (Test-Port $ports[$i])) { T 'No está en este PC' 'Not on this PC' } elseif (-not $Uninstall -and -not $Configure) { T 'Encontrado' 'Found' } else {
            switch (Get-EditorState (Join-Path $local $ports[$i].Mods)) { 'full' { T 'Instalado' 'Installed' } 'settings' { T 'Solo quedan los ajustes' 'Only the settings are left' } default { T 'No instalado' 'Not installed' } }
        }
    }
    $other.Content = T 'Otra carpeta...' 'Another folder...'
    $other.Tag = if ($st.Exe) { $e = $st.Exe; if ($e.Length -gt 38) { '...' + $e.Substring($e.Length - 38) } else { $e } } else { T 'Elegir su .exe' 'Choose its .exe' }
    if ($Uninstall) { Update-UninstallTexts; return }
    if ($Configure) { Update-ConfigureTexts; return }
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
    $ui.Ff.Content = T 'Ajustes, favoritos y todo lo guardado' 'Settings, favorites and everything saved'
    $ui.Hook.Tag = if (-not $st.Hook) { T 'No está instalado' 'Not installed' } elseif ($st.Others) { T 'Lo pueden usar otros mods' 'Other mods may use it' } elseif ($st.Hook -eq 'other') { T 'Es otra versión, no la incluida' 'Another version, not the included one' } else { T 'Ningún otro mod lo usa' 'No other mod uses it' }
    $ui.Hook.ToolTip = if ($st.Others) { $st.Others -join ', ' }
    Update-Button
    if ($st.Proc -or $st.Done) { return }
    if (-not $st.Mods) { Show-Status (T 'Elige el port del que quieres quitar el menú.' 'Choose the port you want to remove the menu from.') '#C8C8D0' }
    elseif (-not (Get-EditorState $st.Mods)) { Show-Status (T "Mamba Editor no está instalado en $($st.Mods)" "Mamba Editor is not installed in $($st.Mods)") '#FFD98A' }
    else { Show-Status ($st.Mods + "`n" + (T 'Tus clips y vídeos no se borran.' 'Your clips and videos are not deleted.')) '#C8C8D0' }
}
# ---- settings ----
# Only the function keys: the others are used by the game or by the editor itself
$keyNames = [ordered]@{ key_menu = @('Abrir el menú', 'Open the menu'); key_record = @('Grabar y guardar', 'Record and save'); key_discard = @('Descartar', 'Discard'); key_noclip = @('Noclip', 'Noclip'); key_save_replay = @('Guardar repetición', 'Save replay') }
function Format-Path([string]$p) { if ($p.Length -gt 46) { $p.Substring(0, 3) + '...' + $p.Substring($p.Length - 40) } else { $p } }
function Get-SettingFolder([string]$key) { if ($st.Cfg -and $st.Cfg[$key]) { $st.Cfg[$key] } else { Join-Path $env:USERPROFILE $(if ($key -eq 'clips') { 'Desktop\Mamba Editor\clips' } else { 'Videos\Mamba Editor' }) } }
function Update-ConfigureTexts {
    $ui.TPort.Text = T 'Port que se configura' 'Port to configure'
    $ui.TVideos.Text = T 'Carpeta de los vídeos exportados' 'Folder for exported videos'
    $ui.TClips.Text = T 'Carpeta de los clips grabados' 'Folder for recorded clips'
    foreach ($p in @('Videos', 'export_folder'), @('Clips', 'clips')) {
        $ui[$p[0]].Content = Format-Path (Get-SettingFolder $p[1]); $ui[$p[0]].ToolTip = Get-SettingFolder $p[1]; $ui[$p[0]].Tag = T 'Cambiar' 'Change'
        $ui[$p[0] + 'Reset'].ToolTip = T 'Volver a la de siempre' 'Back to the usual one'
    }
    $ui.TKeys.Text = T 'Teclas' 'Keys'
    foreach ($b in $keyRows) {
        $k = $b.Name; $b.Content = T $keyNames[$k][0] $keyNames[$k][1]
        $v = if ($st.Cfg) { [int]$st.Cfg[$k] } else { 0 }
        $b.Tag = if ($st.Wait -eq $k) { T 'Pulsa F1-F12' 'Press F1-F12' } elseif ($v -ge 112 -and $v -le 123) { "F$($v - 111)" } else { "$v" }
    }
    $ui.TReplay.Text = T 'Repetición instantánea: segundos que se guardan' 'Instant replay: seconds that are saved'
    $replayRows[0].Content = T 'Apagada' 'Off'
    $ui.TReplay.ToolTip = T 'Graba sin parar mientras juegas y gasta memoria' 'It records all the time while you play and uses memory'
    $ui.Sound.Content = T 'Grabar el sonido del juego con el clip' 'Record the game sound with the clip'
    $ui.TLimit.Text = T 'Límite de una grabación: se guarda y empieza otra' 'Recording limit: it is saved and another one starts'
    for ($i = 0; $i -lt $limitRows.Count; $i++) { $limitRows[$i].Content = T $limits[$i][1] $limits[$i][2] }
    $ui.TUpdates.Text = T 'Actualizaciones' 'Updates'
    $ui.AutoUpdate.Content = T 'Actualización automática' 'Automatic updates'
    $ui.AutoUpdate.Tag = T 'Al abrir esta ventana o instalar' 'When opening this window or installing'
    $ui.Find.Content = if ($st.Latest) { T "Actualizar a la $($st.Latest)" "Update to $($st.Latest)" } else { T 'Buscar actualización' 'Look for updates' }
    $ui.Find.Tag = if ($st.Had) { T "Instalada: $($st.Had)" "Installed: $($st.Had)" } else { '' }
    Update-Button
    if ($st.Done -or $st.Proc) { return }
    if (-not $st.Mods) { Show-Status (T 'Elige el port que quieres configurar.' 'Choose the port you want to configure.') '#C8C8D0' }
    elseif (-not (Get-EditorState $st.Mods)) { Show-Status (T "Mamba Editor no está instalado en $($st.Mods)" "Mamba Editor is not installed in $($st.Mods)") '#FFD98A' }
    else { Show-Status (T 'Los cambios valen desde la próxima vez que abras el juego.' 'Changes apply the next time you open the game.') '#C8C8D0' }
}
function Set-Setting([string]$key, [string]$value) { if (-not $st.Cfg) { return }; $st.Cfg[$key] = $value; $st.Done = $false; Update-ConfigureTexts }
# The folder window of Explorer, with its address bar: the one of .NET is the old tree. $null if cancelled
function Show-FolderPicker([string]$title, [string]$start, [IntPtr]$owner) {
    if (-not ('MambaFolder' -as [type])) {
        Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
[ComImport, Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMambaItem {
    void BindToHandler(IntPtr bc, ref Guid h, ref Guid iid, out IntPtr o); void GetParent(out IMambaItem p);
    void GetDisplayName(uint kind, [MarshalAs(UnmanagedType.LPWStr)] out string name);
    void GetAttributes(uint mask, out uint attributes); void Compare(IMambaItem other, uint hint, out int order);
}
[ComImport, Guid("42F85136-DB7E-439C-85F1-E4075D135FC8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMambaDialog {
    [PreserveSig] int Show(IntPtr owner);
    void SetFileTypes(uint n, IntPtr types); void SetFileTypeIndex(uint i); void GetFileTypeIndex(out uint i);
    void Advise(IntPtr events, out uint cookie); void Unadvise(uint cookie);
    void SetOptions(uint o); void GetOptions(out uint o);
    void SetDefaultFolder(IMambaItem i); void SetFolder(IMambaItem i); void GetFolder(out IMambaItem i); void GetCurrentSelection(out IMambaItem i);
    void SetFileName([MarshalAs(UnmanagedType.LPWStr)] string s); void GetFileName([MarshalAs(UnmanagedType.LPWStr)] out string s);
    void SetTitle([MarshalAs(UnmanagedType.LPWStr)] string s); void SetOkButtonLabel([MarshalAs(UnmanagedType.LPWStr)] string s);
    void SetFileNameLabel([MarshalAs(UnmanagedType.LPWStr)] string s); void GetResult(out IMambaItem i);
}
public static class MambaFolder {
    [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = false)]
    static extern void SHCreateItemFromParsingName(string path, IntPtr bc, ref Guid iid, out IMambaItem item);
    public static string Pick(IntPtr owner, string title, string start) {
        var d = (IMambaDialog)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("DC1C5A9C-E88A-4DDE-A5A1-60F82A20AEF7")));
        try {
            uint o; d.GetOptions(out o); d.SetOptions(o | 0x20 | 0x40 | 0x800);  // folders, only real ones, that exist
            d.SetTitle(title);
            if (!string.IsNullOrEmpty(start)) { Guid g = typeof(IMambaItem).GUID; IMambaItem i; SHCreateItemFromParsingName(start, IntPtr.Zero, ref g, out i); d.SetFolder(i); }
            int hr = d.Show(owner);
            if (hr == unchecked((int)0x800704C7)) return null;  // cancelled
            Marshal.ThrowExceptionForHR(hr);
            IMambaItem r; string path; d.GetResult(out r); r.GetDisplayName(0x80058000, out path); return path;
        } finally { Marshal.ReleaseComObject(d); }
    }
}
"@
    }
    while ($start -and -not (Test-Path -LiteralPath $start -PathType Container)) { $start = Split-Path $start }  # not created yet: the nearest one that exists
    return [MambaFolder]::Pick($owner, $title, $start)
}
function Select-Folder([string]$key, [string]$title) {
    $path = Show-FolderPicker $title (Get-SettingFolder $key) (New-Object Windows.Interop.WindowInteropHelper $win).Handle
    if ($path) { Set-Setting $key $path }
}
function Select-Key([int]$vk) {
    $key = $st.Wait; $st.Wait = ''
    if ($vk -lt 112 -or $vk -gt 123) { Update-ConfigureTexts; return }
    # If another action had it, they swap
    foreach ($k in $keyNames.Keys) { if ($k -ne $key -and [int]$st.Cfg[$k] -eq $vk) { $st.Cfg[$k] = $st.Cfg[$key] } }
    Set-Setting $key "$vk"
}
function Read-Settings {
    $st.Done = $false; $st.Wait = ''
    $st.Cfg = if ($st.Mods -and (Get-EditorState $st.Mods)) { Get-EditorSettings $st.Mods }
    foreach ($n in 'Languages', 'Settings') { $ui[$n].IsEnabled = [bool]$st.Cfg }
    $ui.Install.IsEnabled = [bool]$st.Cfg
    if ($st.Cfg) {
        $now = $st.Cfg.Clone()  # marking the controls below runs their events
        if ($now.language -eq 'en') { $ui.En.IsChecked = $true } elseif ($now.language -eq 'es') { $ui.Es.IsChecked = $true }
        foreach ($r in $replayRows) { $r.IsChecked = $r.Tag2 -eq [string][int]$now.replay_seconds }
        $ui.Sound.IsChecked = $now.record_sound -ne '0'
        for ($i = 0; $i -lt $limitRows.Count; $i++) { $limitRows[$i].IsChecked = $limits[$i][0] -eq [string][int]$now.record_limit }
        $ui.AutoUpdate.IsChecked = $now.auto_update -eq '1'
        $st.Cfg = $now
    }
    $st.Latest = ''; $st.Had = Get-InstalledVersion
    $ui.Find.IsEnabled = [bool]$st.Had
    Update-Texts
    if ($win.IsVisible) { Start-Auto }
}
# Automatic updates: looks for a new version without getting in the way and, if there is one and the game is closed, installs it
function Start-Auto { if ($st.Had -and $st.Cfg.auto_update -eq '1' -and -not $st.Proc) { $st.Auto = $true; Start-Update $false } }
function Get-InstalledVersion { if (-not $st.Cfg) { return '' }; $f = Join-Path $st.Mods 'MambaEditor.asi'; if (Test-Path -LiteralPath $f) { (Get-Item -LiteralPath $f).VersionInfo.FileVersion } else { '' } }
function Save-Settings {
    try {
        $st.Cfg.language = $lang
        foreach ($k in 'export_folder', 'clips') { if ($st.Cfg[$k]) { New-Item -ItemType Directory -Force -Path $st.Cfg[$k] | Out-Null } }
        Set-EditorSettings $st.Mods $st.Cfg
        $st.Done = $true
        Update-Texts
        Show-Status $(if (Test-GameOpen) { T 'Guardado. Cierra el juego y vuelve a abrirlo para que valga.' 'Saved. Close the game and open it again to apply it.' } else { T 'Guardado.' 'Saved.' }) '#9BE8A8'
    } catch { Show-Status (T "No se ha podido guardar: $($_.Exception.Message)" "Could not save: $($_.Exception.Message)") '#FF9A9A' }
}
$keyRows = @(); $replayRows = @(); $limitRows = @()
$limits = @('30', '30 s', '30 s'), @('60', '1 min', '1 min'), @('120', '2 min', '2 min'), @('180', '3 min', '3 min'), @('300', '5 min', '5 min'), @('0', 'Sin', 'None')
if ($Configure) {
    $n = 0
    foreach ($k in $keyNames.Keys) {
        $b = New-Object Windows.Controls.Button
        $b.Name = $k; $b.Style = $win.FindResource('Row'); $b.Margin = if ($n++ % 2) { '1,0,0,2' } else { '0,0,1,2' }
        $b.Add_Click({ $st.Wait = $this.Name; Update-ConfigureTexts })
        [void]$ui.Keys.Children.Add($b); $keyRows += $b
    }
    foreach ($s in '0', '15', '30', '60') {
        $r = New-Object Windows.Controls.RadioButton
        $r.Style = $win.FindResource('Option'); $r.GroupName = 'replay'; $r.Content = "$s s"; $r.HorizontalContentAlignment = 'Center'; $r.Margin = '1,0,1,2'
        $r | Add-Member -NotePropertyName Tag2 -NotePropertyValue $s
        $r.Add_Checked({ Set-Setting 'replay_seconds' (@('0', '15', '30', '60')[$ui.Replay.Children.IndexOf($this)]) })
        [void]$ui.Replay.Children.Add($r); $replayRows += $r
    }
    foreach ($l in $limits) {
        $r = New-Object Windows.Controls.RadioButton
        $r.Style = $win.FindResource('Option'); $r.GroupName = 'limit'; $r.HorizontalContentAlignment = 'Center'; $r.Margin = '1,0,1,2'
        if ($l[0] -eq '0') { $r.ToolTip = 'Sin límite / No limit' }
        $r.Add_Checked({ Set-Setting 'record_limit' ($limits[$ui.Limit.Children.IndexOf($this)][0]) })
        [void]$ui.Limit.Children.Add($r); $limitRows += $r
    }
    $ui.AutoUpdate.Add_Click({ Set-Setting 'auto_update' $(if ($ui.AutoUpdate.IsChecked) { '1' } else { '0' }) })
    $ui.Find.Add_Click({ Start-Update ([bool]$st.Latest) })
    $ui.Videos.Add_Click({ Select-Folder 'export_folder' (T 'Dónde se guardan los vídeos exportados' 'Where exported videos are saved') })
    $ui.Clips.Add_Click({ Select-Folder 'clips' (T 'Dónde se guardan los clips. Los que ya tienes no se mueven.' 'Where clips are saved. The ones you already have are not moved.') })
    $ui.VideosReset.Add_Click({ Set-Setting 'export_folder' '' })
    $ui.ClipsReset.Add_Click({ Set-Setting 'clips' '' })
    $ui.Sound.Add_Click({ Set-Setting 'record_sound' $(if ($ui.Sound.IsChecked) { '1' } else { '0' }) })
    $win.Add_PreviewKeyDown({
        if (-not $st.Wait) { return }
        $_.Handled = $true
        Select-Key ([Windows.Input.KeyInterop]::VirtualKeyFromKey($(if ($_.Key -eq 'System') { $_.SystemKey } else { $_.Key })))
    })
}

# Choosing a port checks which dependencies it is missing
function Set-Target([int]$port, [string]$exe) {
    $st.Port = $port; $st.Exe = $exe
    $st.Mods = if ($exe) { Get-ModsFromExe $exe } elseif ($port) { Join-Path $local $ports[$port - 1].Mods } else { '' }
    if ($Configure) { Read-Settings; return }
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
    $a = "-NoProfile -File `"$console`" -Window -Language $lang -ViceHook "
    $a += if (-not $ui.Hook.IsChecked) { 'keep' } elseif ($Uninstall) { 'delete' } else { 'included' }
    if ($Uninstall) { $a += " -Settings $(if ($ui.Ff.IsChecked) { 'delete' } else { 'keep' })" }
    $a += if ($st.Exe) { " -Exe `"$($st.Exe)`"" } else { " -Port $($st.Port)" }
    if (-not $Uninstall -and $ui.Ff.IsChecked -and -not $st.Ffmpeg) { $a += ' -Ffmpeg' }
    Start-Script 'install' $a $(if ($Uninstall) { T 'Desinstalando...' 'Uninstalling...' } else { T 'Instalando...' 'Installing...' })
}
# Looks for a new version and, with $install, installs it (update.ps1)
function Start-Update([bool]$install) {
    if ($st.Proc) { return }
    $a = "-NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot 'update.ps1')`" -Window -Language $lang"
    if (-not $install) { $a += ' -Check' }
    $a += if ($st.Exe) { " -Exe `"$($st.Exe)`"" } else { " -Port $($st.Port)" }
    $st.Done = $false; $st.Latest = ''
    Start-Script $(if ($install) { 'update' } else { 'check' }) $a (T 'Buscando actualización...' 'Looking for updates...')
}
function Start-Script([string]$job, [string]$a, [string]$text) {
    $st.Job = $job; $st.Lock = $job -eq 'install'
    $i = New-Object Diagnostics.ProcessStartInfo (Join-Path $PSHOME 'powershell.exe'), $a
    $i.UseShellExecute = $false; $i.RedirectStandardOutput = $true; $i.StandardOutputEncoding = [Text.Encoding]::UTF8
    $st.Step = ''; $st.Info = ''; $st.Error = ''; $st.Warn = @()
    $st.Proc = [Diagnostics.Process]::Start($i)
    $st.Read = $st.Proc.StandardOutput.ReadLineAsync()
    if ($job -eq 'check') { $ui.Ports.IsEnabled = $false; $ui.Find.IsEnabled = $false }  # the rest can be changed meanwhile
    else { $ui.Options.IsEnabled = $false; $ui.Install.IsEnabled = $false }
    $ui.Bar.Visibility = 'Visible'; $ui.Bar.IsIndeterminate = $true
    Show-Status $text
    $timer.Start()
}
function Complete-Update([int]$code) {
    if ($Configure) { $ui.Options.IsEnabled = $true; $ui.Ports.IsEnabled = $true; $ui.Find.IsEnabled = $true; $st.Had = Get-InstalledVersion }
    if ($code -ne 2) { $st.Latest = '' }
    $go = $st.Auto -and $code -eq 2; $st.Auto = $false
    if ($go) { Start-Update $true; return }  # with the game running it only says so
    Update-Texts
    $warn = if ($st.Warn) { $st.Warn -join "`n" } else { '' }
    if ($code -eq 0) { Show-Status ($st.Info + $(if ($warn) { "`n$warn" })) $(if ($warn) { '#FFD98A' } else { '#9BE8A8' }) }
    elseif ($code -eq 2) { Show-Status $(if ($warn) { $warn } else { $st.Info }) $(if ($warn) { '#FFD98A' } else { '#F9F9F9' }) }
    else { Show-Status $(if ($st.Error) { $st.Error } else { T "No se ha podido terminar (código $code)." "Could not finish (code $code)." }) '#FF9A9A' }
}
function Complete-Install([int]$code) {
    $timer.Stop()
    $st.Proc.Dispose(); $st.Proc = $null
    $ui.Bar.IsIndeterminate = $false; $ui.Bar.Visibility = 'Hidden'
    $ui.Install.IsEnabled = $true
    if ($st.Job -ne 'install') { Complete-Update $code; return }
    $warn = if ($st.Warn) { "`n" + ($st.Warn -join "`n") } else { '' }
    if ($code -eq 0 -or $code -eq 3) {
        $st.Done = $true
        $st.Hook = Get-HookState $st.Mods; $st.Ffmpeg = [bool](Find-Ffmpeg $st.Mods)
        Update-Texts
        if ($Uninstall) { $good = (T 'Desinstalado. Tus clips y vídeos no se han tocado.' 'Uninstalled. Your clips and videos have not been touched.') }
        else { $good = (T 'Instalado. Abre el juego con tu launcher y pulsa F4 para ver el menú.' 'Installed. Open the game with your launcher and press F4 to see the menu.') }
        Show-Status ($good + $warn) $(if ($warn) { '#FFD98A' } else { '#9BE8A8' })
        if (-not $Uninstall -and (Get-EditorSettings $st.Mods).auto_update -eq '1') { Start-Update $true; $st.Done = $true }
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
            switch ($Matches[1]) { 'step' { $st.Step = $text; Show-Status $text } 'warn' { $st.Warn += $text } 'error' { $st.Error = $text } 'latest' { $st.Latest = $text } 'lock' { $st.Lock = $true } { $_ -in 'info', 'done' } { $st.Info = $text } }
        }
        $st.Read = $st.Proc.StandardOutput.ReadLineAsync()
    }
    if (-not $st.Read -and $st.Proc.HasExited) { Complete-Install $st.Proc.ExitCode }
})

# ---- controls ----
$ui.Es.Add_Checked({ $script:lang = 'es'; $st.Done = $false; Update-Texts })
$ui.En.Add_Checked({ $script:lang = 'en'; $st.Done = $false; Update-Texts })
foreach ($r in $rows) { $r.Add_Checked({ Set-Target ($rows.IndexOf($this) + 1) '' }) }
$other.Add_Click({ Select-Other })
$ui.Install.Add_Click({ if ($st.Done) { $win.Close() } elseif ($Configure) { Save-Settings } else { Start-Install } })
$ui.Close.Add_Click({ $win.Close() })
$ui.Frame.Add_MouseLeftButtonDown({ $win.DragMove() })
# It does not close while copying. If only ffmpeg is left it does: the editor is installed and the download goes on by itself.
# While it looks for a new version or downloads it, closing cancels it: nothing has been installed yet.
$win.Add_Closing({
    if (-not $st.Proc) { return }
    if ($st.Lock) { if ($st.Step -notmatch 'ffmpeg') { $_.Cancel = $true } }
    else { $timer.Stop(); try { $st.Proc.Kill() } catch {} }
})
if ($Configure) { $win.Add_ContentRendered({ Start-Auto }) }

$first = 0
for ($i = 0; $i -lt $ports.Count -and -not $first; $i++) { if ($found[$i]) { $first = $i + 1 } }
if ($first) { $saved = Get-EditorLanguage (Join-Path $local $ports[$first - 1].Mods); if ($saved) { $lang = $saved } }
Set-Target 0 ''
if ($first) { $rows[$first - 1].IsChecked = $true }
if ($lang -eq 'en') { $ui.En.IsChecked = $true } else { $ui.Es.IsChecked = $true }
# On a small screen, or with a high Windows scale, the whole window shrinks to fit
$ui.Frame.Measure((New-Object Windows.Size $win.Width, 4000))
$fit = [Windows.SystemParameters]::WorkArea.Height / ($ui.Frame.DesiredSize.Height + 12)
if ($fit -lt 1) { $ui.Frame.LayoutTransform = New-Object Windows.Media.ScaleTransform $fit, $fit; $win.Width *= $fit }
if ($NoShow) { return }
[void]$win.ShowDialog()
} catch {
    if ($NoShow) { throw }
    # No window: the same script, in a visible console
    Start-Process powershell.exe -ArgumentList "-NoProfile -NoExit -File `"$console`""
}
