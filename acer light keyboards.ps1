
# ==========================================
# ACER ALG RGB CONTROLLER
# Windows Background Service Version
# ==========================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$exe = "C:\ClevoKB\Service\CLEVO_KeyboardColour.exe"
$cmdFile = "C:\ClevoKB\StartClevoKB.cmd"
$serviceName = "CLEVO Keyboard Colours"

# ------------------------------------------
# ADMINISTRATOR CHECK
# ------------------------------------------

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)

if (!$principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList @(
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", "`"$PSCommandPath`""
    )
    exit
}

# ------------------------------------------
# CHECK FILES AND SERVICE
# ------------------------------------------

if (!(Test-Path $exe)) {
    [System.Windows.Forms.MessageBox]::Show(
        "Keyboard utility not found:`n$exe"
    )
    exit
}

if (!(Get-Service -Name $serviceName -ErrorAction SilentlyContinue)) {
    [System.Windows.Forms.MessageBox]::Show(
        "CLEVO Keyboard Colours service not found."
    )
    exit
}

# ------------------------------------------
# STOP CURRENT EFFECT AND SERVICE
# ------------------------------------------

function Stop-KeyboardService {

    # Kill old keyboard utility process first
    Get-CimInstance Win32_Process |
        Where-Object {
            $_.Name -eq "CLEVO_KeyboardColour.exe" -and
            $_.ExecutablePath -eq $exe
        } |
        ForEach-Object {
            Stop-Process -Id $_.ProcessId -Force `
                -ErrorAction SilentlyContinue
        }

    Start-Sleep -Seconds 2

    # Stop the Windows service
    $service = Get-Service -Name $serviceName

    if ($service.Status -ne "Stopped") {

        Stop-Service -Name $serviceName -Force `
            -ErrorAction SilentlyContinue

        try {
            (Get-Service -Name $serviceName).WaitForStatus(
                [System.ServiceProcess.ServiceControllerStatus]::Stopped,
                [TimeSpan]::FromSeconds(20)
            )
        }
        catch {
            throw "Service could not stop. Current state: $((Get-Service $serviceName).Status)"
        }
    }

    Start-Sleep -Milliseconds 700
}

# ------------------------------------------
# APPLY SELECTED EFFECT
# ------------------------------------------

function Apply-KeyboardEffect {

    param(
        [string]$Effect,
        [int]$Speed
    )

    Stop-KeyboardService

    # Update service startup command
    $content = @"
@echo off
cd /d C:\ClevoKB\Service
CLEVO_KeyboardColour.exe theme $Effect --speed $Speed --hide
"@

    Set-Content -Path $cmdFile -Value $content -Encoding ASCII

    # Enable automatic startup
    Set-Service -Name $serviceName -StartupType Automatic

    # Start background service
    Start-Service -Name $serviceName

    (Get-Service -Name $serviceName).WaitForStatus(
        [System.ServiceProcess.ServiceControllerStatus]::Running,
        [TimeSpan]::FromSeconds(20)
    )
}

# ------------------------------------------
# TURN OFF RGB
# ------------------------------------------

function Turn-KeyboardOff {

    Stop-KeyboardService

    Set-Service -Name $serviceName -StartupType Manual

    # Set keyboard to black
    Start-Process -FilePath $exe `
        -ArgumentList "colour 0x000000 --hide" `
        -WindowStyle Hidden
}

# ==========================================
# GUI DESIGN
# ==========================================

$form = New-Object System.Windows.Forms.Form
$form.Text = "Acer ALG RGB Controller"
$form.Size = New-Object System.Drawing.Size(430,390)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(28,28,32)
$form.ForeColor = [System.Drawing.Color]::White

# Title
$title = New-Object System.Windows.Forms.Label
$title.Text = "ACER RGB CONTROLLER"
$title.Font = New-Object System.Drawing.Font(
    "Segoe UI",17,[System.Drawing.FontStyle]::Bold
)
$title.Location = New-Object System.Drawing.Point(25,20)
$title.Size = New-Object System.Drawing.Size(370,40)
$form.Controls.Add($title)

# Effect label
$label = New-Object System.Windows.Forms.Label
$label.Text = "Select keyboard effect"
$label.Location = New-Object System.Drawing.Point(30,85)
$label.Size = New-Object System.Drawing.Size(300,25)
$form.Controls.Add($label)

# Effect dropdown
$effectBox = New-Object System.Windows.Forms.ComboBox
$effectBox.Location = New-Object System.Drawing.Point(30,115)
$effectBox.Size = New-Object System.Drawing.Size(350,30)
$effectBox.DropDownStyle = "DropDownList"

$effects = @(
    "breathe",
    "freshbreathe",
    "pinkbreathe",
    "sunsetbreathe",
    "sakuratransform",
    "sakurasunset",
    "blink",
    "heartbeat",
    "colourshift",
    "colourtransform"
)

foreach ($effect in $effects) {
    [void]$effectBox.Items.Add($effect)
}

$effectBox.SelectedIndex = 0
$form.Controls.Add($effectBox)

# Speed label
$speedLabel = New-Object System.Windows.Forms.Label
$speedLabel.Text = "Animation speed"
$speedLabel.Location = New-Object System.Drawing.Point(30,170)
$speedLabel.Size = New-Object System.Drawing.Size(200,25)
$form.Controls.Add($speedLabel)

# Speed slider
$speedSlider = New-Object System.Windows.Forms.TrackBar
$speedSlider.Location = New-Object System.Drawing.Point(25,195)
$speedSlider.Size = New-Object System.Drawing.Size(300,45)
$speedSlider.Minimum = 1
$speedSlider.Maximum = 100
$speedSlider.Value = 5
$speedSlider.TickFrequency = 1
$form.Controls.Add($speedSlider)

# Speed value
$speedValue = New-Object System.Windows.Forms.Label
$speedValue.Text = "5"
$speedValue.Location = New-Object System.Drawing.Point(340,200)
$speedValue.Size = New-Object System.Drawing.Size(40,25)
$form.Controls.Add($speedValue)

$speedSlider.Add_ValueChanged({
    $speedValue.Text = $speedSlider.Value.ToString()
})

# APPLY BUTTON
$applyButton = New-Object System.Windows.Forms.Button
$applyButton.Text = "APPLY EFFECT"
$applyButton.Location = New-Object System.Drawing.Point(30,265)
$applyButton.Size = New-Object System.Drawing.Size(165,45)
$applyButton.BackColor = [System.Drawing.Color]::FromArgb(35,115,220)
$applyButton.ForeColor = [System.Drawing.Color]::White
$applyButton.FlatStyle = "Flat"

$applyButton.Add_Click({

    try {
        $applyButton.Enabled = $false

        Apply-KeyboardEffect `
            -Effect $effectBox.SelectedItem.ToString() `
            -Speed $speedSlider.Value

        [System.Windows.Forms.MessageBox]::Show(
            "Effect applied successfully!`nYou can close both windows.",
            "Acer RGB Controller"
        )
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show(
            $_.Exception.Message,
            "Service Error"
        )
    }
    finally {
        $applyButton.Enabled = $true
    }
})

$form.Controls.Add($applyButton)

# OFF BUTTON
$offButton = New-Object System.Windows.Forms.Button
$offButton.Text = "TURN OFF"
$offButton.Location = New-Object System.Drawing.Point(210,265)
$offButton.Size = New-Object System.Drawing.Size(165,45)
$offButton.BackColor = [System.Drawing.Color]::FromArgb(65,65,70)
$offButton.ForeColor = [System.Drawing.Color]::White
$offButton.FlatStyle = "Flat"

$offButton.Add_Click({

    try {
        Turn-KeyboardOff

        [System.Windows.Forms.MessageBox]::Show(
            "Keyboard lighting turned off.",
            "Acer RGB Controller"
        )
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show(
            $_.Exception.Message,
            "Service Error"
        )
    }
})

$form.Controls.Add($offButton)

# Footer
$footer = New-Object System.Windows.Forms.Label
$footer.Text = "Background service controls your keyboard lighting."
$footer.Location = New-Object System.Drawing.Point(20,330)
$footer.Size = New-Object System.Drawing.Size(390,25)
$footer.ForeColor = [System.Drawing.Color]::Silver
$form.Controls.Add($footer)

# SHOW GUI
[void]$form.ShowDialog()
