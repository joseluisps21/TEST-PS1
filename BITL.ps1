# Ejecutar como Administrador

$Drive = "C:"

try {

    $BLV = Get-BitLockerVolume -MountPoint $Drive

    # Si BitLocker no está habilitado, activarlo
    if ($BLV.ProtectionStatus -eq "Off") {

        Write-Host "BitLocker no está activo. Activándolo..."

        Enable-BitLocker `
            -MountPoint $Drive `
            -EncryptionMethod XtsAes256 `
            -UsedSpaceOnly `
            -TpmProtector `
            -RecoveryPasswordProtector

        Start-Sleep -Seconds 15

        $BLV = Get-BitLockerVolume -MountPoint $Drive
    }
    else {
        Write-Host "BitLocker ya está activo."
    }

    # Buscar Recovery Password Protector
    $RecoveryProtector = $BLV.KeyProtector |
        Where-Object {$_.KeyProtectorType -eq "RecoveryPassword"} |
        Select-Object -First 1

    # Si no existe, crearlo
    if (-not $RecoveryProtector) {

        Write-Host "Creando Recovery Password Protector..."

        Add-BitLockerKeyProtector `
            -MountPoint $Drive `
            -RecoveryPasswordProtector

        $BLV = Get-BitLockerVolume -MountPoint $Drive

        $RecoveryProtector = $BLV.KeyProtector |
            Where-Object {$_.KeyProtectorType -eq "RecoveryPassword"} |
            Select-Object -First 1
    }

    # Subir la clave a Entra ID
    Write-Host "Guardando clave de recuperación en Microsoft Entra ID..."

    BackupToAAD-BitLockerKeyProtector `
        -MountPoint $Drive `
        -KeyProtectorId $RecoveryProtector.KeyProtectorId

    Write-Host "Proceso completado correctamente." -ForegroundColor Green
}
catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}