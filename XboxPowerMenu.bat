<# :
@echo off
title Xbox Power Menu
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression ([System.IO.File]::ReadAllText('%~f0'))"
if %errorlevel% neq 0 pause
exit /b
#>

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# Detect the XInput DLL available on this Windows 11 PC
$dllName = "xinput1_4.dll"
if (-not (Test-Path "$env:WINDIR\System32\xinput1_4.dll")) {
    if (Test-Path "$env:WINDIR\System32\xinput9_1_0.dll") { $dllName = "xinput9_1_0.dll" }
    elseif (Test-Path "$env:WINDIR\System32\xinput1_3.dll") { $dllName = "xinput1_3.dll" }
}

$cs = @"
using System;
using System.Runtime.InteropServices;

public class XInputHelper {
    [StructLayout(LayoutKind.Sequential)]
    public struct XINPUT_GAMEPAD {
        public ushort wButtons;
        public byte bLeftTrigger;
        public byte bRightTrigger;
        public short sThumbLX;
        public short sThumbLY;
        public short sThumbRX;
        public short sThumbRY;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct XINPUT_STATE {
        public uint dwPacketNumber;
        public XINPUT_GAMEPAD Gamepad;
    }

    [DllImport("$dllName")]
    public static extern uint XInputGetState(uint dwUserIndex, ref XINPUT_STATE pState);

    public static ushort GetButtons() {
        XINPUT_STATE state = new XINPUT_STATE();
        for (uint i = 0; i < 4; i++) {
            if (XInputGetState(i, ref state) == 0) {
                ushort b = state.Gamepad.wButtons;
                if (state.Gamepad.sThumbLY > 16000) b |= 0x0001;
                if (state.Gamepad.sThumbLY < -16000) b |= 0x0002;
                return b;
            }
        }
        return 0;
    }
}
"@
Add-Type -TypeDefinition $cs -Language CSharp

# Check which power states are enabled on this PC
$powerCfg = (powercfg /a) -join "`n"
$hasSleep = ($powerCfg -match "Standby \(S") -and ($powerCfg -notmatch "Standby \(S[1-3]\)\s+The system firmware does not support")
$hasHibernate = (Test-Path "$env:SystemDrive\hiberfil.sys") -or (($powerCfg -match "Hibernate") -and ($powerCfg -notmatch "Hibernate has not been enabled"))

$options = @()
if ($hasSleep) {
    $options += [PSCustomObject]@{ Label = "Sleep PC"; Desc = "Put your Windows 11 PC into low-power sleep mode"; Action = "Sleep" }
}
if ($hasHibernate) {
    $options += [PSCustomObject]@{ Label = "Hibernate PC"; Desc = "Save your session to disk and power off completely"; Action = "Hibernate" }
}
$options += [PSCustomObject]@{ Label = "Turn off PC"; Desc = "Close all apps and completely shut down Windows"; Action = "Shutdown" }
$options += [PSCustomObject]@{ Label = "Restart PC"; Desc = "Shut down and start Windows 11 again"; Action = "Restart" }
$options += [PSCustomObject]@{ Label = "Cancel"; Desc = "Close this menu and return to Windows"; Action = "Cancel" }

# Build Xbox One Dark Overlay Window
$bc = New-Object System.Windows.Media.BrushConverter
$window = New-Object System.Windows.Window
$window.WindowStyle = "None"
$window.AllowsTransparency = $true
$window.Background = $bc.ConvertFromString("#CC0D0D0D")
$window.WindowState = "Maximized"
$window.Topmost = $true
$window.ShowInTaskbar = $false

$grid = New-Object System.Windows.Controls.Grid
$window.Content = $grid

$card = New-Object System.Windows.Controls.Border
$card.Background = $bc.ConvertFromString("#1F1F1F")
$card.BorderBrush = $bc.ConvertFromString("#107C10")
$card.BorderThickness = New-Object System.Windows.Thickness(2)
$card.CornerRadius = New-Object System.Windows.CornerRadius(12)
$card.Width = 460
$card.VerticalAlignment = "Center"
$card.HorizontalAlignment = "Center"
$card.Padding = New-Object System.Windows.Thickness(28)
$grid.Children.Add($card) | Out-Null

$mainStack = New-Object System.Windows.Controls.StackPanel
$card.Child = $mainStack

$titleBlock = New-Object System.Windows.Controls.TextBlock
$titleBlock.Text = "What do you want to do?"
$titleBlock.Foreground = [System.Windows.Media.Brushes]::White
$titleBlock.FontSize = 26
$titleBlock.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI Semibold")
$titleBlock.HorizontalAlignment = "Center"
$titleBlock.Margin = New-Object System.Windows.Thickness(0,0,0,6)
$mainStack.Children.Add($titleBlock) | Out-Null

$subText = New-Object System.Windows.Controls.TextBlock
$subText.Text = "Use D-Pad or Left Stick to choose"
$subText.Foreground = $bc.ConvertFromString("#A0A0A0")
$subText.FontSize = 14
$subText.HorizontalAlignment = "Center"
$subText.Margin = New-Object System.Windows.Thickness(0,0,0,22)
$mainStack.Children.Add($subText) | Out-Null

$container = New-Object System.Windows.Controls.StackPanel
$mainStack.Children.Add($container) | Out-Null

# Bottom A / B Button Legend
$legendPanel = New-Object System.Windows.Controls.StackPanel
$legendPanel.Orientation = "Horizontal"
$legendPanel.HorizontalAlignment = "Center"
$legendPanel.Margin = New-Object System.Windows.Thickness(0,20,0,0)
$mainStack.Children.Add($legendPanel) | Out-Null

$aBadge = New-Object System.Windows.Controls.Border
$aBadge.Background = $bc.ConvertFromString("#107C10")
$aBadge.CornerRadius = New-Object System.Windows.CornerRadius(10)
$aBadge.Width = 20
$aBadge.Height = 20
$aBadge.Margin = New-Object System.Windows.Thickness(0,0,6,0)
$aText = New-Object System.Windows.Controls.TextBlock
$aText.Text = "A"
$aText.Foreground = [System.Windows.Media.Brushes]::White
$aText.FontWeight = "Bold"
$aText.FontSize = 12
$aText.HorizontalAlignment = "Center"
$aText.VerticalAlignment = "Center"
$aBadge.Child = $aText
$legendPanel.Children.Add($aBadge) | Out-Null

$selectLbl = New-Object System.Windows.Controls.TextBlock
$selectLbl.Text = "Select"
$selectLbl.Foreground = $bc.ConvertFromString("#CCCCCC")
$selectLbl.FontSize = 13
$selectLbl.Margin = New-Object System.Windows.Thickness(0,0,20,0)
$selectLbl.VerticalAlignment = "Center"
$legendPanel.Children.Add($selectLbl) | Out-Null

$bBadge = New-Object System.Windows.Controls.Border
$bBadge.Background = $bc.ConvertFromString("#C92A2A")
$bBadge.CornerRadius = New-Object System.Windows.CornerRadius(10)
$bBadge.Width = 20
$bBadge.Height = 20
$bBadge.Margin = New-Object System.Windows.Thickness(0,0,6,0)
$bText = New-Object System.Windows.Controls.TextBlock
$bText.Text = "B"
$bText.Foreground = [System.Windows.Media.Brushes]::White
$bText.FontWeight = "Bold"
$bText.FontSize = 12
$bText.HorizontalAlignment = "Center"
$bText.VerticalAlignment = "Center"
$bBadge.Child = $bText
$legendPanel.Children.Add($bBadge) | Out-Null

$cancelLbl = New-Object System.Windows.Controls.TextBlock
$cancelLbl.Text = "Cancel"
$cancelLbl.Foreground = $bc.ConvertFromString("#CCCCCC")
$cancelLbl.FontSize = 13
$cancelLbl.VerticalAlignment = "Center"
$legendPanel.Children.Add($cancelLbl) | Out-Null

# Menu Buttons
$uiButtons = @()
for ($i = 0; $i -lt $options.Count; $i++) {
    $btn = New-Object System.Windows.Controls.Button
    $btn.Content = $options[$i].Label
    $btn.Height = 52
    $btn.Margin = New-Object System.Windows.Thickness(0,5,0,5)
    $btn.FontSize = 18
    $btn.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI Semibold")
    $btn.Foreground = [System.Windows.Media.Brushes]::White
    $btn.Background = $bc.ConvertFromString("#2D2D2D")
    $btn.BorderThickness = New-Object System.Windows.Thickness(2)
    $btn.BorderBrush = [System.Windows.Media.Brushes]::Transparent
    $btn.Tag = $i

    $btn.Add_Click({
        $idx = [int]$this.Tag
        $choice = $options[$idx].Action
        $window.Close()
        switch ($choice) {
            "Sleep"     { Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.Application]::SetSuspendState("Suspend", $false, $false) }
            "Hibernate" { shutdown.exe /h }
            "Shutdown"  { shutdown.exe /s /t 0 }
            "Restart"   { shutdown.exe /r /t 0 }
            "Cancel"    { }
        }
    })
    $container.Children.Add($btn) | Out-Null
    $uiButtons += $btn
}

$script:selectedIndex = 0
$greenFill = $bc.ConvertFromString("#107C10")
$greenBorder = $bc.ConvertFromString("#52E052")
$darkFill = $bc.ConvertFromString("#2D2D2D")

function Update-Selection {
    for ($i = 0; $i -lt $uiButtons.Count; $i++) {
        if ($i -eq $script:selectedIndex) {
            $uiButtons[$i].Background = $greenFill
            $uiButtons[$i].BorderBrush = $greenBorder
            $subText.Text = $options[$i].Desc
        } else {
            $uiButtons[$i].Background = $darkFill
            $uiButtons[$i].BorderBrush = [System.Windows.Media.Brushes]::Transparent
        }
    }
}
Update-Selection

$window.Add_KeyDown({
    param($s, $e)
    if ($e.Key -eq "Up") {
        $script:selectedIndex = ($script:selectedIndex - 1 + $uiButtons.Count) % $uiButtons.Count
        Update-Selection
    } elseif ($e.Key -eq "Down") {
        $script:selectedIndex = ($script:selectedIndex + 1) % $uiButtons.Count
        Update-Selection
    } elseif ($e.Key -eq "Return" -or $e.Key -eq "Space") {
        $uiButtons[$script:selectedIndex].RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Button]::ClickEvent)))
    } elseif ($e.Key -eq "Escape") {
        $window.Close()
    }
})

$script:lastButtons = [XInputHelper]::GetButtons()
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(60)
$timer.Add_Tick({
    $btns = [XInputHelper]::GetButtons()
    $pressed = $btns -band (-bnot $script:lastButtons)
    $script:lastButtons = $btns

    if ($pressed -band 0x0001) {
        $script:selectedIndex = ($script:selectedIndex - 1 + $uiButtons.Count) % $uiButtons.Count
        Update-Selection
    }
    if ($pressed -band 0x0002) {
        $script:selectedIndex = ($script:selectedIndex + 1) % $uiButtons.Count
        Update-Selection
    }
    if ($pressed -band 0x1000) {
        $uiButtons[$script:selectedIndex].RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Button]::ClickEvent)))
    }
    if ($pressed -band 0x2000) {
        $window.Close()
    }
})
       $timer.Start()
       $window.Add_Activated({ $window.Focus() })
       $window.ShowDialog() | Out-Null