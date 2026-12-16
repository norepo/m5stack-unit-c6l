param(
    [string]$Tag = "",
    [switch]$OnlyCompanionMqtt
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path "$PSScriptRoot\..").Path
$releasesDir = Join-Path $repoRoot "releases"

if (-not (Test-Path $releasesDir)) {
    New-Item -ItemType Directory -Path $releasesDir | Out-Null
}

if (-not $Tag) {
    $dateStamp = Get-Date -Format "yyyyMMdd"
    $Tag = "v1.19.0-$dateStamp"
}

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " Packaging MeshCore Releases: $Tag" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$createdArchives = @()

if (-not $OnlyCompanionMqtt) {
    # Package Companion Radio (BLE)
    $companionZipName = "m5stack-unit-c6l-companion-$Tag.zip"
    $companionZipPath = Join-Path $releasesDir $companionZipName
    $companionTempDir = Join-Path $env:TEMP "meshcore-companion-$Tag"

    if (Test-Path $companionTempDir) { Remove-Item -Recurse -Force $companionTempDir }
    New-Item -ItemType Directory -Path $companionTempDir | Out-Null

    Copy-Item "$repoRoot\firmware\01-companion-radio-ble\*" $companionTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-companion.bat" $companionTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-companion.ps1" $companionTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-companion-clean.bat" $companionTempDir -Force
    Copy-Item "$repoRoot\scripts\erase-flash.bat" $companionTempDir -Force
    Copy-Item "$repoRoot\scripts\erase-flash.ps1" $companionTempDir -Force
    Copy-Item "$repoRoot\scripts\monitor-serial.bat" $companionTempDir -Force

    if (Test-Path $companionZipPath) { Remove-Item -Force $companionZipPath }
    Compress-Archive -Path "$companionTempDir\*" -DestinationPath $companionZipPath -CompressionLevel Optimal
    Remove-Item -Recurse -Force $companionTempDir

    Write-Host "[OK] Created Companion release bundle: $companionZipPath" -ForegroundColor Green
    $createdArchives += $companionZipPath

    # Package Repeater
    $repeaterZipName = "m5stack-unit-c6l-repeater-$Tag.zip"
    $repeaterZipPath = Join-Path $releasesDir $repeaterZipName
    $repeaterTempDir = Join-Path $env:TEMP "meshcore-repeater-$Tag"

    if (Test-Path $repeaterTempDir) { Remove-Item -Recurse -Force $repeaterTempDir }
    New-Item -ItemType Directory -Path $repeaterTempDir | Out-Null

    Copy-Item "$repoRoot\firmware\02-repeater\*" $repeaterTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-repeater.bat" $repeaterTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-repeater.ps1" $repeaterTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-repeater-clean.bat" $repeaterTempDir -Force
    Copy-Item "$repoRoot\scripts\erase-flash.bat" $repeaterTempDir -Force
    Copy-Item "$repoRoot\scripts\erase-flash.ps1" $repeaterTempDir -Force
    Copy-Item "$repoRoot\scripts\monitor-serial.bat" $repeaterTempDir -Force
    Copy-Item "$repoRoot\docs\TROUBLESHOOTING.md" $repeaterTempDir -Force

    if (Test-Path $repeaterZipPath) { Remove-Item -Force $repeaterZipPath }
    Compress-Archive -Path "$repeaterTempDir\*" -DestinationPath $repeaterZipPath -CompressionLevel Optimal
    Remove-Item -Recurse -Force $repeaterTempDir

    Write-Host "[OK] Created Repeater release bundle: $repeaterZipPath" -ForegroundColor Green
    $createdArchives += $repeaterZipPath

    # Package Repeater + Observer (4x MQTT)
    $observerZipName = "m5stack-unit-c6l-observer-$Tag.zip"
    $observerZipPath = Join-Path $releasesDir $observerZipName
    $observerTempDir = Join-Path $env:TEMP "meshcore-observer-$Tag"

    if (Test-Path $observerTempDir) { Remove-Item -Recurse -Force $observerTempDir }
    New-Item -ItemType Directory -Path $observerTempDir | Out-Null

    Copy-Item "$repoRoot\firmware\03-repeater-observer\*" $observerTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-observer.bat" $observerTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-observer.ps1" $observerTempDir -Force
    Copy-Item "$repoRoot\scripts\flash-observer-clean.bat" $observerTempDir -Force
    Copy-Item "$repoRoot\scripts\erase-flash.bat" $observerTempDir -Force
    Copy-Item "$repoRoot\scripts\erase-flash.ps1" $observerTempDir -Force
    Copy-Item "$repoRoot\scripts\monitor-serial.bat" $observerTempDir -Force
    Copy-Item "$repoRoot\docs\TROUBLESHOOTING.md" $observerTempDir -Force

    if (Test-Path $observerZipPath) { Remove-Item -Force $observerZipPath }
    Compress-Archive -Path "$observerTempDir\*" -DestinationPath $observerZipPath -CompressionLevel Optimal
    Remove-Item -Recurse -Force $observerTempDir

    Write-Host "[OK] Created Observer release bundle: $observerZipPath" -ForegroundColor Green
    $createdArchives += $observerZipPath
}

# Package Companion Radio (USB + Wi-Fi + 4x MQTT)
$companionMqttZipName = "m5stack-unit-c6l-companion-mqtt-$Tag.zip"
$companionMqttZipPath = Join-Path $releasesDir $companionMqttZipName
$companionMqttTempDir = Join-Path $env:TEMP "meshcore-companion-mqtt-$Tag"

if (Test-Path $companionMqttTempDir) { Remove-Item -Recurse -Force $companionMqttTempDir }
New-Item -ItemType Directory -Path $companionMqttTempDir | Out-Null

Copy-Item "$repoRoot\firmware\04-companion-usb-mqtt\*" $companionMqttTempDir -Force
Copy-Item "$repoRoot\scripts\flash-companion-mqtt.bat" $companionMqttTempDir -Force
Copy-Item "$repoRoot\scripts\flash-companion-mqtt.ps1" $companionMqttTempDir -Force
Copy-Item "$repoRoot\scripts\flash-companion-mqtt-clean.bat" $companionMqttTempDir -Force
Copy-Item "$repoRoot\scripts\erase-flash.bat" $companionMqttTempDir -Force
Copy-Item "$repoRoot\scripts\erase-flash.ps1" $companionMqttTempDir -Force
Copy-Item "$repoRoot\scripts\monitor-serial.bat" $companionMqttTempDir -Force

if (Test-Path $companionMqttZipPath) { Remove-Item -Force $companionMqttZipPath }
Compress-Archive -Path "$companionMqttTempDir\*" -DestinationPath $companionMqttZipPath -CompressionLevel Optimal
Remove-Item -Recurse -Force $companionMqttTempDir

Write-Host "[OK] Created Companion USB+MQTT release bundle: $companionMqttZipPath" -ForegroundColor Green
$createdArchives += $companionMqttZipPath

$companionMqttMergedName = "m5stack-unit-c6l-companion-mqtt-$Tag-merged.bin"
$companionMqttMergedPath = Join-Path $releasesDir $companionMqttMergedName
if (Test-Path "$repoRoot\firmware\04-companion-usb-mqtt\firmware-merged.bin") {
    Copy-Item "$repoRoot\firmware\04-companion-usb-mqtt\firmware-merged.bin" $companionMqttMergedPath -Force
    Write-Host "[OK] Created Companion USB+MQTT merged binary: $companionMqttMergedPath" -ForegroundColor Green
    $createdArchives += $companionMqttMergedPath
}

Get-Item $createdArchives | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize
