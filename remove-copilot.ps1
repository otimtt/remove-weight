#Requires -RunAsAdministrator

function Write-Banner {
    $logo = @"

   ████████╗██╗███╗   ███╗████████╗
   ╚══██╔══╝██║████╗ ████║╚══██╔══╝
      ██║   ██║██╔████╔██║   ██║
      ██║   ██║██║╚██╔╝██║   ██║
      ██║   ██║██║ ╚═╝ ██║   ██║
      ╚═╝   ╚═╝╚═╝     ╚═╝   ╚═╝

"@
    Write-Host $logo -ForegroundColor Magenta
    Write-Host "        Copilot Remover Tool" -ForegroundColor White
    Write-Host "        Developed by Timoteo  |  Timt`n" -ForegroundColor DarkGray
    Write-Host ("═" * 50) -ForegroundColor DarkMagenta
}

function Write-Step {
    param([string]$Text, [int]$Current, [int]$Total)
    Write-Host ""
    Write-Host "[$Current/$Total] " -ForegroundColor Magenta -NoNewline
    Write-Host $Text -ForegroundColor White
    Write-Host ("─" * 50) -ForegroundColor DarkGray
}

function Write-Ok    { param([string]$Text) Write-Host "   ✔ " -ForegroundColor Green -NoNewline; Write-Host $Text -ForegroundColor Gray }
function Write-Fail  { param([string]$Text) Write-Host "   ✘ " -ForegroundColor Red -NoNewline; Write-Host $Text -ForegroundColor DarkYellow }
function Write-Info  { param([string]$Text) Write-Host "   • " -ForegroundColor Cyan -NoNewline; Write-Host $Text -ForegroundColor Gray }

Clear-Host
Write-Banner

Write-Host "`nThis script will:`n" -ForegroundColor White
Write-Host "   1. Uninstall the Copilot app" -ForegroundColor Gray
Write-Host "   2. Apply a policy to prevent it from returning" -ForegroundColor Gray
Write-Host "   3. Remove the taskbar icon" -ForegroundColor Gray
Write-Host "   4. Attempt removal via winget" -ForegroundColor Gray
Write-Host "   5. Restart Explorer`n" -ForegroundColor Gray

Write-Host ("═" * 50) -ForegroundColor DarkMagenta
Write-Host ""
Write-Host "Continue with Copilot removal? " -ForegroundColor Yellow -NoNewline
$response = Read-Host "(Y/N)"

if ($response -notmatch '^(y|yes|s|sim)$') {
    Write-Host "`n   Operation cancelled. No changes were made.`n" -ForegroundColor Red
    exit
}

Write-Host "`n   Starting removal...`n" -ForegroundColor Green
Write-Host ("═" * 50) -ForegroundColor DarkMagenta

Write-Step -Text "Removing Copilot AppX package" -Current 1 -Total 5

$copilotPackages = Get-AppxPackage -AllUsers | Where-Object { $_.Name -like "*Copilot*" -or $_.Name -like "*Microsoft.Windows.Ai.Copilot*" }

if ($copilotPackages.Count -eq 0) {
    Write-Info "No Copilot package found for the current user."
}

foreach ($pkg in $copilotPackages) {
    try {
        Remove-AppxPackage -Package $pkg.PackageFullName -AllUsers -ErrorAction Stop
        Write-Ok "Removed: $($pkg.PackageFullName)"
    } catch {
        Write-Fail "Failed to remove $($pkg.PackageFullName)"
    }
}

$provisioned = Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like "*Copilot*" }
foreach ($prov in $provisioned) {
    try {
        Remove-AppxProvisionedPackage -Online -PackageName $prov.PackageName -ErrorAction Stop
        Write-Ok "Provisioned package removed: $($prov.DisplayName)"
    } catch {
        Write-Fail "Failed to remove provisioned package $($prov.DisplayName)"
    }
}

Write-Step -Text "Applying policy to disable Copilot" -Current 2 -Total 5

$policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"
if (-not (Test-Path $policyPath)) {
    New-Item -Path $policyPath -Force | Out-Null
}
Set-ItemProperty -Path $policyPath -Name "TurnOffWindowsCopilot" -Value 1 -Type DWord -Force
Write-Ok "Policy applied successfully."

Write-Step -Text "Removing Copilot taskbar icon" -Current 3 -Total 5

$explorerAdvanced = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
if (Test-Path $explorerAdvanced) {
    Set-ItemProperty -Path $explorerAdvanced -Name "ShowCopilotButton" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Write-Ok "Taskbar icon removed."
} else {
    Write-Fail "Registry key not found."
}

Write-Step -Text "Attempting removal via winget" -Current 4 -Total 5

if (Get-Command winget -ErrorAction SilentlyContinue) {
    try {
        winget uninstall --id "Microsoft.Copilot" --silent --accept-source-agreements 2>$null
        Write-Ok "winget command executed."
    } catch {
        Write-Info "winget did not find Copilot (expected on some versions)."
    }
} else {
    Write-Info "winget not found on this system, step skipped."
}

Write-Step -Text "Restarting Explorer" -Current 5 -Total 5
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
Start-Process explorer.exe
Write-Ok "Explorer restarted."

Write-Host "`n$('═' * 50)" -ForegroundColor DarkMagenta
Write-Host "`n   ✔ Done!`n" -ForegroundColor Green
Write-Host "   A reboot is recommended to ensure all changes take effect." -ForegroundColor Gray
Write-Host "`   Windows Update may reinstall Copilot in future updates." -ForegroundColor DarkYellow
Write-Host "   If that happens, just run this script again." -ForegroundColor DarkYellow
Write-Host "`n$('═' * 50)" -ForegroundColor DarkMagenta
Write-Host "   Timóteo © $(Get-Date -Format yyyy)`n" -ForegroundColor DarkGray
