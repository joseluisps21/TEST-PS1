<# 
    Enable-LAPS.ps1
    Activates Windows LAPS without using gpedit.msc.
    Configures password policy, forces policy processing,
    and rotates the local admin password immediately.
#>

Write-Host "=== Enabling Windows LAPS locally ===" -ForegroundColor Cyan

# Create LAPS config registry path
$LapsPath = "HKLM:\Software\Microsoft\Windows\CurrentVersion\LAPS\Config"
New-Item -Path $LapsPath -Force | Out-Null

# Core LAPS settings
Set-ItemProperty -Path $LapsPath -Name IsEnabled -Value 1 -Type DWord
Set-ItemProperty -Path $LapsPath -Name AdministratorAccountName -Value "Full View" -Type String
Set-ItemProperty -Path $LapsPath -Name BackupDirectory -Value 1 -Type DWord   # 1 = Active Directory
Set-ItemProperty -Path $LapsPath -Name PasswordAgeDays -Value 1 -Type DWord

# Optional password policy
Set-ItemProperty -Path $LapsPath -Name PasswordLength -Value 14 -Type DWord
Set-ItemProperty -Path $LapsPath -Name PasswordComplexity -Value 4 -Type DWord  # Full complexity
Set-ItemProperty -Path $LapsPath -Name PostAuthenticationActions -Value 1 -Type DWord
Set-ItemProperty -Path $LapsPath -Name PostAuthenticationResetDelay -Value 1 -Type DWord


Write-Host "LAPS registry configuration applied." -ForegroundColor Green

# Force LAPS to process policy immediately
Write-Host "Triggering LAPS policy processing..." -ForegroundColor Cyan
Invoke-LapsPolicyProcessing -Verbose

# Rotate password immediately
Write-Host "Rotating LAPS password..." -ForegroundColor Cyan
Reset-LapsPassword -Verbose

Write-Host "=== Windows LAPS is now active and configured ===" -ForegroundColor Green
