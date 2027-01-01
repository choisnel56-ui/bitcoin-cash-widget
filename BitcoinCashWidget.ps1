# Widget de bureau : cours du Bitcoin Cash, BCH (CoinGecko), toujours au premier plan, déplaçable.
# Clic droit : devise, premier plan, actualiser, quitter.
param([string]$Snapshot)   # -Snapshot fichier.png : capture du widget après 10 s puis fermeture (test)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$cfgDir  = Join-Path $env:APPDATA 'BitcoinCashWidget'
$cfgFile = Join-Path $cfgDir 'settings.json'
$cfg = [pscustomobject]@{ cur = 'eur'; left = -1; top = -1; topmost = $true; width = 0 }
if (Test-Path $cfgFile) { try { $s = Get-Content $cfgFile -Raw | ConvertFrom-Json; foreach ($p in $s.PSObject.Properties) { $cfg.$($p.Name) = $p.Value } } catch {} }
function Save-Cfg { if (-not (Test-Path $cfgDir)) { New-Item -ItemType Directory $cfgDir | Out-Null }; $cfg | ConvertTo-Json | Set-Content $cfgFile -Encoding UTF8 }

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Bitcoin Cash" Width="280" Height="211" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ResizeMode="NoResize" ShowInTaskbar="False" Topmost="True">
  <Border CornerRadius="6" Background="#B80A0C0B" BorderBrush="#990AC18E" BorderThickness="1" Padding="14,10,14,10" Margin="8">
    <Border.Effect><DropShadowEffect BlurRadius="18" ShadowDepth="0" Opacity="0.55" Color="#0AC18E"/></Border.Effect>
    <Border.ContextMenu>
      <ContextMenu Foreground="#F3EDED" FontFamily="Segoe UI" FontSize="13" HasDropShadow="False">
        <ContextMenu.Template><ControlTemplate TargetType="ContextMenu">
          <Border Background="#FF151214" BorderBrush="#990AC18E" BorderThickness="1" CornerRadius="6" Padding="4"><ItemsPresenter/></Border>
        </ControlTemplate></ContextMenu.Template>
        <ContextMenu.Resources>
          <Style x:Key="{x:Static MenuItem.SeparatorStyleKey}" TargetType="Separator">
            <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Separator"><Border Height="1" Margin="6,4" Background="#33FFFFFF"/></ControlTemplate></Setter.Value></Setter>
          </Style>
          <Style TargetType="MenuItem">
            <Setter Property="Foreground" Value="#F3EDED"/>
            <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="MenuItem">
              <Border Name="fond" Background="Transparent" CornerRadius="4" Padding="6,6,10,6">
                <DockPanel>
                  <TextBlock Name="coche" Text="&#xE73E;" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" FontSize="11" Foreground="#0AC18E" Width="22" VerticalAlignment="Center" Visibility="Hidden"/>
                  <TextBlock Name="fleche" DockPanel.Dock="Right" Text="&#xE76C;" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" FontSize="9" Margin="14,0,0,0" VerticalAlignment="Center" Visibility="Collapsed"/>
                  <Popup Name="PART_Popup" Placement="Right" HorizontalOffset="4" AllowsTransparency="True" Focusable="False" IsOpen="{Binding IsSubmenuOpen, RelativeSource={RelativeSource TemplatedParent}}">
                    <Border Background="#FF151214" BorderBrush="#990AC18E" BorderThickness="1" CornerRadius="6" Padding="4"><ItemsPresenter/></Border>
                  </Popup>
                  <ContentPresenter ContentSource="Header" VerticalAlignment="Center"/>
                </DockPanel>
              </Border>
              <ControlTemplate.Triggers>
                <Trigger Property="HasItems" Value="True"><Setter TargetName="fleche" Property="Visibility" Value="Visible"/></Trigger>
                <Trigger Property="IsChecked" Value="True"><Setter TargetName="coche" Property="Visibility" Value="Visible"/></Trigger>
                <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="fond" Property="Background" Value="#FF123F33"/></Trigger>
                <Trigger Property="IsEnabled" Value="False"><Setter TargetName="fond" Property="Opacity" Value="0.45"/></Trigger>
              </ControlTemplate.Triggers>
            </ControlTemplate></Setter.Value></Setter>
          </Style>
        </ContextMenu.Resources>
        <MenuItem Name="mEur" Header="Euro (EUR)" IsCheckable="True"/>
        <MenuItem Name="mUsd" Header="Dollar (USD)" IsCheckable="True"/>
        <Separator/>
        <MenuItem Name="mTop" Header="Toujours au premier plan" IsCheckable="True"/>
        <MenuItem Name="mRefresh" Header="Actualiser maintenant"/>
        <Separator/>
        <MenuItem Name="mMin" Header="Réduire"/>
        <MenuItem Name="mQuit" Header="Quitter"/>
      </ContextMenu>
    </Border.ContextMenu>
    <Grid>
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
      <StackPanel Orientation="Horizontal">
        <Grid Width="18" Height="18" Margin="0,0,7,0">
          <Ellipse Fill="#0AC18E"/>
          <TextBlock Text="&#x20BF;" Foreground="White" FontWeight="Bold" FontSize="13" HorizontalAlignment="Center" VerticalAlignment="Center" RenderTransformOrigin="0.5,0.5"><TextBlock.RenderTransform><RotateTransform Angle="-14"/></TextBlock.RenderTransform></TextBlock>
        </Grid>
        <TextBlock Text="BITCOIN CASH" Foreground="#0AC18E" FontFamily="Bahnschrift" FontStretch="SemiCondensed" FontWeight="SemiBold" FontSize="14" VerticalAlignment="Center"><TextBlock.Effect><DropShadowEffect BlurRadius="10" ShadowDepth="0" Opacity="0.9" Color="#0AC18E"/></TextBlock.Effect></TextBlock>
        <TextBlock Name="tChg" Text="" FontFamily="Segoe UI Semibold" FontSize="13" Margin="10,0,0,0" VerticalAlignment="Center"/>
      </StackPanel>
      <TextBlock Name="bMin" Text="&#xE921;" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" FontSize="11" Foreground="#9A8E90" Background="Transparent"
                 Cursor="Hand" ToolTip="Réduire" Padding="6,3,0,3" HorizontalAlignment="Right" VerticalAlignment="Center"/>
      <TextBlock Grid.Row="1" Name="tPrice" Text="…" Foreground="#F3EDED" FontFamily="Bahnschrift" FontStretch="SemiCondensed" FontWeight="SemiBold" FontSize="30" Margin="0,2,0,0"/>
      <Canvas Grid.Row="2" Name="cv" Margin="0,4,0,2" ClipToBounds="True">
        <Polygon Name="area" Fill="#330AC18E"/>
        <Polyline Name="line" Stroke="#0AC18E" StrokeThickness="1.8" StrokeLineJoin="Round"/>
      </Canvas>
      <TextBlock Grid.Row="3" Name="tUpd" Text="Connexion…" Foreground="#9A8E90" FontFamily="Segoe UI" FontSize="11"/>
    </Grid>
  </Border>
</Window>
'@
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))

# Icône et identité propres : bouton à part dans la barre des tâches (pas sous PowerShell)
try {
  Add-Type -Namespace RexWidget -Name AppId -MemberDefinition '[DllImport("shell32.dll")] public static extern int SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string id);'
  [void][RexWidget.AppId]::SetCurrentProcessExplicitAppUserModelID('RexWidgets.BitcoinCash')
} catch {}
$iconPath = Join-Path $PSScriptRoot 'icon.ico'
if (Test-Path $iconPath) { try { $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconPath) } catch {} }
$n = @{}; 'mEur','mUsd','mTop','mRefresh','mQuit','tChg','tPrice','cv','area','line','tUpd' | ForEach-Object { $n[$_] = $win.FindName($_) }

$fr = [Globalization.CultureInfo]::GetCultureInfo('fr-FR')
function Fmt([double]$v) { $sym = if ($cfg.cur -eq 'usd') { '$' } else { '€' }; ($v.ToString('N2', $fr)) + ' ' + $sym }
$script:prices = @()

function Draw-Chart {
  $c = $n.cv; $W = $c.ActualWidth; $H = $c.ActualHeight
  if ($script:prices.Count -lt 2 -or $W -le 0) { return }
  $mn = ($script:prices | Measure-Object -Minimum).Minimum; $mx = ($script:prices | Measure-Object -Maximum).Maximum
  $rng = if ($mx -gt $mn) { $mx - $mn } else { 1 }
  $pts = New-Object Windows.Media.PointCollection
  for ($i = 0; $i -lt $script:prices.Count; $i++) {
    $pts.Add((New-Object Windows.Point ($i / ($script:prices.Count - 1) * $W), (2 + (1 - ($script:prices[$i] - $mn) / $rng) * ($H - 4))))
  }
  $n.line.Points = $pts
  $ap = $pts.Clone()
  $ap.Add((New-Object Windows.Point $W, $H)); $ap.Add((New-Object Windows.Point 0, $H))
  $n.area.Points = $ap
}

function Update-Widget([bool]$chart) {
  try {
    $m = (Invoke-RestMethod "https://api.coingecko.com/api/v3/coins/markets?vs_currency=$($cfg.cur)&ids=bitcoin-cash" -TimeoutSec 10)[0]
    if ($m.symbol -ne 'bch') { throw "Réponse inattendue de CoinGecko : '$($m.symbol)' au lieu de 'bch'" }   # jamais le cours d'une autre monnaie
    $n.tPrice.Text = Fmt $m.current_price
    $pc = [double]$m.price_change_percentage_24h
    $n.tChg.Text = ($(if ($pc -ge 0) { '▲ ' } else { '▼ ' })) + [math]::Abs($pc).ToString('0.00', $fr) + ' % 24 h'
    $n.tChg.Foreground = if ($pc -ge 0) { '#FFB347' } else { '#FF7A7F' }
    $win.ToolTip = "Haut 24 h : $(Fmt $m.high_24h)`nBas 24 h : $(Fmt $m.low_24h)"
    if ($chart) {
      $h = Invoke-RestMethod "https://api.coingecko.com/api/v3/coins/bitcoin-cash/market_chart?vs_currency=$($cfg.cur)&days=1" -TimeoutSec 10
      $script:prices = @($h.prices | ForEach-Object { [double]$_[1] })
      $win.UpdateLayout(); Draw-Chart
    }
    $n.tUpd.Text = 'Mis à jour à ' + (Get-Date -Format 'HH:mm') + ' · CoinGecko'
  } catch {
    try { if (-not (Test-Path $cfgDir)) { New-Item -ItemType Directory $cfgDir | Out-Null }; Add-Content (Join-Path $cfgDir 'error.log') ("$(Get-Date -Format s) $($_.Exception.Message) @ $($_.InvocationInfo.ScriptLineNumber)") } catch {}
    $n.tUpd.Text = 'Hors ligne · nouvel essai dans 1 min'
  }
}

function Set-Cur($c) { $cfg.cur = $c; $n.mEur.IsChecked = ($c -eq 'eur'); $n.mUsd.IsChecked = ($c -eq 'usd'); Save-Cfg; Update-Widget $true }

# Position : coin supérieur droit par défaut, sinon dernière position
$wa = [Windows.SystemParameters]::WorkArea
# Dernière position, sur n'importe quel écran (bureau virtuel complet), sinon position par défaut
$vl = [Windows.SystemParameters]::VirtualScreenLeft; $vt = [Windows.SystemParameters]::VirtualScreenTop
$vw = [Windows.SystemParameters]::VirtualScreenWidth; $vh = [Windows.SystemParameters]::VirtualScreenHeight
if (($cfg.left -ne -1 -or $cfg.top -ne -1) -and $cfg.left -gt $vl - 100 -and $cfg.left -lt $vl + $vw - 40 -and $cfg.top -gt $vt - 50 -and $cfg.top -lt $vt + $vh - 40) { $win.Left = $cfg.left; $win.Top = $cfg.top }
else { $win.Left = $wa.Right - 290; $win.Top = $wa.Top + 20 }
$win.Topmost = [bool]$cfg.topmost
$n.mTop.IsChecked = [bool]$cfg.topmost
$n.mEur.IsChecked = ($cfg.cur -eq 'eur'); $n.mUsd.IsChecked = ($cfg.cur -eq 'usd')

$win.Add_MouseLeftButtonDown({ try { $win.DragMove() } catch {}; $cfg.left = $win.Left; $cfg.top = $win.Top; Save-Cfg })
$n.cv.Add_SizeChanged({ Draw-Chart })
$n.mEur.Add_Click({ Set-Cur 'eur' })
$n.mUsd.Add_Click({ Set-Cur 'usd' })
$n.mTop.Add_Click({ $cfg.topmost = $n.mTop.IsChecked; $win.Topmost = $cfg.topmost; Save-Cfg })
$n.mRefresh.Add_Click({ Update-Widget $true })
$n.mQuit.Add_Click({ $win.Close() })
# Enregistre la position à la fermeture (quelle que soit la façon de fermer)
$win.Add_Closing({ if ($win.WindowState -eq 'Normal') { $cfg.left = $win.Left; $cfg.top = $win.Top } else { $cfg.left = $win.RestoreBounds.Left; $cfg.top = $win.RestoreBounds.Top }; Save-Cfg })

# Largeur réglable : tirer le bord droit du widget (le texte garde sa taille)
$wMin = 270; $wMax = 480
if ([double]$cfg.width -ge $wMin -and [double]$cfg.width -le $wMax) { $win.Width = [double]$cfg.width }
$grip = [Windows.Markup.XamlReader]::Parse(@'
<Thumb xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="8" HorizontalAlignment="Right" Margin="0,14,4,14" Cursor="SizeWE">
  <Thumb.Template><ControlTemplate TargetType="Thumb"><Border Background="#01000000"/></ControlTemplate></Thumb.Template>
</Thumb>
'@)
$root = $win.Content; $win.Content = $null
$wrap = New-Object Windows.Controls.Grid
[void]$wrap.Children.Add($root); [void]$wrap.Children.Add($grip)
$win.Content = $wrap
$grip.Add_DragDelta({ param($s, $e) $win.Width = [math]::Min($wMax, [math]::Max($wMin, $win.Width + $e.HorizontalChange)) })
$grip.Add_DragCompleted({ $cfg.width = [math]::Round($win.Width); Save-Cfg })

# Réduire : bouton dans la barre des tâches seulement pendant que le widget est réduit
function Minimize-Widget { $win.ShowInTaskbar = $true; $win.WindowState = 'Minimized' }
$win.Add_StateChanged({ $win.ShowInTaskbar = ($win.WindowState -eq 'Minimized') })
$win.FindName('bMin').Add_MouseLeftButtonDown({ param($s, $e) $e.Handled = $true; Minimize-Widget })
$win.FindName('mMin').Add_Click({ Minimize-Widget })

$script:tick = 0
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(60)
$timer.Add_Tick({ $script:tick++; Update-Widget (($script:tick % 5 -eq 0) -or ($script:prices.Count -lt 2)) })
$win.Add_ContentRendered({ Update-Widget $true; $timer.Start() })

if ($Snapshot) {
  $snap = New-Object Windows.Threading.DispatcherTimer
  $snap.Interval = [TimeSpan]::FromSeconds(10)
  $snap.Add_Tick({
    $snap.Stop()
    $root.Background = (New-Object Windows.Media.BrushConverter).ConvertFromString('#FF0A0C0B'); $win.UpdateLayout()   # fond opaque pour l'image (le widget est translucide)
    $el = $win.Content
    $bmp = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]($el.ActualWidth * 2)), ([int]($el.ActualHeight * 2)), 192, 192, ([Windows.Media.PixelFormats]::Pbgra32)
    $bmp.Render($el)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
    $fs = [IO.File]::Create($Snapshot); $enc.Save($fs); $fs.Close()
    $win.Close()
  })
  $snap.Start()
}

[void]$win.ShowDialog()
