param(
    [string]$Tag = "",
    [string]$Title = "",
    [string]$Notes = "",
    [switch]$OnlyCompanionMqtt
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path "$PSScriptRoot\..").Path

if (-not $Tag) {
    $dateStamp = Get-Date -Format "yyyyMMdd"
    $Tag = "v1.19.0-$dateStamp"
}

if (-not $Title) {
    $Title = if ($OnlyCompanionMqtt) { "MeshCore 1.19 Companion (USB + 4x MQTT) — Release $Tag" } else { "MeshCore 1.19 — Release $Tag" }
}

# Run packaging script first
if ($OnlyCompanionMqtt) {
    & "$PSScriptRoot\package-release.ps1" -Tag $Tag -OnlyCompanionMqtt
} else {
    & "$PSScriptRoot\package-release.ps1" -Tag $Tag
}

$releasesDir = Join-Path $repoRoot "releases"
$companionZip = Join-Path $releasesDir "m5stack-unit-c6l-companion-$Tag.zip"
$repeaterZip = Join-Path $releasesDir "m5stack-unit-c6l-repeater-$Tag.zip"
$observerZip = Join-Path $releasesDir "m5stack-unit-c6l-observer-$Tag.zip"
$companionMqttZip = Join-Path $releasesDir "m5stack-unit-c6l-companion-mqtt-$Tag.zip"
$companionMqttMerged = Join-Path $releasesDir "m5stack-unit-c6l-companion-mqtt-$Tag-merged.bin"

$assets = @()
if ($OnlyCompanionMqtt) {
    if (-not (Test-Path $companionMqttZip) -or -not (Test-Path $companionMqttMerged)) {
        Write-Error "Companion MQTT release archives could not be found."
    }
    $assets = @($companionMqttZip, $companionMqttMerged)
} else {
    if (-not (Test-Path $companionZip) -or -not (Test-Path $repeaterZip) -or -not (Test-Path $observerZip) -or -not (Test-Path $companionMqttZip)) {
        Write-Error "Release archives could not be found."
    }
    $assets = @($companionZip, $repeaterZip, $observerZip, $companionMqttZip)
    if (Test-Path $companionMqttMerged) { $assets += $companionMqttMerged }
}

$notesFile = Join-Path $env:TEMP "release_notes_$Tag.md"
if (-not $Notes) {
    if ($OnlyCompanionMqtt) {
        @"
## MeshCore 1.19.0 Companion (USB + Wi-Fi + 4x MQTT) Release ($Tag)

Precompiled binaries and standalone flashing package for **M5Stack Unit C6L** (ESP32-C6 + SX1262 LoRa), built on **MeshCore v1.19.0**.

> **Note / Uwaga**: Previous v1.18.0 releases remain available in GitHub Releases so users can choose between v1.18.0 (BLE / Repeater / Repeater+Observer) and v1.19.0 (Companion USB + 4x MQTT).

### Included Bundle / Dołączona Paczka
**Companion Radio (USB + Wi-Fi + 4x MQTT)**:
- **USB-C Host Mode**: Built without BLE overhead to reserve SRAM for Wi-Fi 6 and 4 concurrent MQTT streams — ideal for connecting to a Raspberry Pi chatbot over USB-C (or MeshCore app over Wi-Fi TCP port `5000`).
- **4 Concurrent MQTT Queues (`mqtt1`–`mqtt4`)**: Stream intercepted RF packets and telemetry to up to 4 brokers simultaneously (e.g., MeshMapper, CoreScope, regional analyzers, and a custom server).
- **Full Companion Limits**: Keeps `MAX_CONTACTS=350`, `MAX_GROUP_CHANNELS=40`, `OFFLINE_QUEUE_SIZE=256`, and `min_spiffs.csv` partition layout.
- **Memory Footprint**: 53.0% static RAM (~173.6 KB / 327.6 KB, ~154 KB free heap), 65.8% Flash.
- **64x48 OLED Display**: Shows message count, active MQTT brokers (`MQTT:X/4`), Wi-Fi status/IP, and 15s auto-off burn-in protection.

### Quick Start / Szybki Start
- **MeshCore Web Flasher (`Custom device`)**: Download `m5stack-unit-c6l-companion-mqtt-$Tag-merged.bin` and select it directly as a `.bin` file (do **not** upload `.zip` to Web Flasher, as Web Flasher treats `.zip` files as nRF52 DFU packages).
- **Windows One-Click Script**: Download and unzip `m5stack-unit-c6l-companion-mqtt-$Tag.zip`, then double-click `flash-companion-mqtt-clean.bat` (recommended for new installs) or `flash-companion-mqtt.bat` (keeps settings).
- **CLI Configuration** (`CMD_RUN_CLI_COMMAND` or Serial Rescue CLI at 115200 baud):
  - `set wifi.ssid <SSID>`, `set wifi.pwd <PASSWORD>`, `set wifi.enabled 1`
  - `set mqtt.iata WAW`, `set mqtt.enabled 1`
  - `set mqtt1.preset meshmapper`, `set mqtt2.preset corescope`, `set mqtt3.server ...`, `set mqtt4.server ...`
"@ | Set-Content -Path $notesFile -Encoding UTF8
    } else {
        @"
## MeshCore 1.19 Firmware Release ($Tag)

Precompiled binaries and standalone flashing packages for **M5Stack Unit C6L** (ESP32-C6 + SX1262 LoRa).

### Included Bundles / Dołączone Paczki
1. **Companion Radio (USB + Wi-Fi + 4x MQTT)** — MeshCore v1.19.0
2. **Companion Radio (BLE)**
3. **Repeater (Relay)**
4. **Repeater + Observer (4x MQTT)**

### Quick Start / Szybki Start
Download the ZIP corresponding to your role, unzip, and double-click the corresponding `.bat` flashing script. No PlatformIO or Python installation required!
"@ | Set-Content -Path $notesFile -Encoding UTF8
    }
} else {
    $Notes | Set-Content -Path $notesFile -Encoding UTF8
}

Write-Host "Publishing GitHub Release: $Tag..." -ForegroundColor Cyan
gh release create $Tag @assets --title "$Title" --notes-file "$notesFile"

if (Test-Path $notesFile) { Remove-Item -Force $notesFile }

Write-Host "[SUCCESS] GitHub Release published successfully: $Tag" -ForegroundColor Green
