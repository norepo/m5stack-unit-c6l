# MeshCore 1.19 — Companion Radio (USB + Wi-Fi + 4x MQTT)

[English](#english) | [Polski](#polski)

---

<a id="english"></a>
## English

Dedicated **Companion Radio** firmware (based on **MeshCore v1.19.0**) for the **M5Stack Unit C6L** (ESP32-C6 + SX1262 LoRa), tailored for headless / bot / Raspberry Pi USB-C operation with simultaneous **4-broker MQTT Observer** streaming over Wi-Fi 6.

### Architecture & Why BLE Is Disabled
The M5Stack Unit C6L uses an ESP32-C6 with **320 KB internal SRAM** and no PSRAM. Running Bluedroid BLE alongside Wi-Fi 6 + lwIP TCP exhausts heap during boot. By disabling BLE and communicating with the host (e.g., a Raspberry Pi chatbot) over **USB-C Serial** (or optionally Wi-Fi TCP port `5000`), this build keeps:
- Full **350 contacts** (`MAX_CONTACTS=350`), **40 group channels**, and **256-packet offline queue**
- **4 concurrent MQTT broker queues** (`mqtt1`–`mqtt4`, TCP port `1883`)
- Clean USB CDC binary protocol stream (no debug text pollution on `Serial` by default)
- **64x48 OLED status display** showing message count, active MQTT brokers (`MQTT:X/4`), Wi-Fi status/IP, and 15s auto-off burn-in protection

### Binary Details
- **MeshCore Version**: `v1.19.0`
- **Build Target**: `M5Stack_Unit_C6L_companion_usb_mqtt`
- **Firmware Image**: `firmware.bin` (1,359,504 bytes)
- **RAM Usage**: 53.0% (173,624 / 327,680 bytes) — **~154 KB free heap** without BLE overhead
- **Flash Usage**: 65.8% (1,294,205 / 1,966,080 bytes with `min_spiffs.csv`)
- **Interfaces**: USB Serial (`115200` baud) + Wi-Fi TCP (`5000`) + 4x MQTT (`1883`)
- **Flash Mode**: `DIO` (80 MHz)

### Files
- `firmware-merged.bin` — Combined single-file image (`0x0` offset: bootloader + partitions + boot_app0 + app) for **MeshCore Web Flasher** (`Custom device`) or `esptool.py`
- `firmware.bin` — Main Companion USB+MQTT application image (flash offset `0x10000`)
- `bootloader.bin` — ESP32-C6 bootloader (flash offset `0x0`)
- `partitions.bin` — Partition table (flash offset `0x8000`)

### Flashing Instructions

#### Option 1: MeshCore Web Flasher (`Custom device`)
1. Download `m5stack-unit-c6l-companion-mqtt-v1.19.0-20261216-merged.bin` (or extract `firmware-merged.bin` from the ZIP).
2. Open the MeshCore Web Flasher -> **Custom device**, select the **`.bin`** file (`*-merged.bin`) — **do NOT select the `.zip` file** (Web Flasher treats `.zip` files as nRF52 DFU packages requiring `manifest.json`).

#### Option 2: Windows One-Click Scripts (ZIP)
- **Clean Flash (Recommended — Erases old SPIFFS / NVS settings first)**:
  Double-click `flash-companion-mqtt-clean.bat` or run in PowerShell:
  ```powershell
  .\flash-companion-mqtt.ps1 -Erase
  ```
- **Standard Flash (Preserves existing settings)**:
  Double-click `flash-companion-mqtt.bat` or run:
  ```powershell
  .\flash-companion-mqtt.ps1
  ```

---

### CLI Configuration Guide

Send commands either via:
1. **MeshCore CLI / Web App / Python client** (`CMD_RUN_CLI_COMMAND`) over USB-C or Wi-Fi TCP `5000`, **OR**
2. **USB Serial Rescue CLI** (`115200` baud — hold the user button for ~1.2s within the first 8 seconds after boot).

#### 1. Wi-Fi Configuration (Immediate Apply)
```text
set wifi.ssid YourSSID
set wifi.pwd YourPassword
set wifi.enabled 1
get wifi.status
get wifi.ip
```

#### 2. Global MQTT Settings
```text
set mqtt.iata WAW
set mqtt.status 1
set mqtt.packets 1
set mqtt.interval 60
set mqtt.enabled 1
get mqtt.status
```

#### 3. Configure 4 Concurrent MQTT Queues (`mqtt1`–`mqtt4`)
```text
# Slot 1: MeshMapper Analyzer (preset)
set mqtt1.preset meshmapper
set mqtt1.enabled 1

# Slot 2: CoreScope Analyzer (preset)
set mqtt2.preset corescope
set mqtt2.enabled 1

# Slot 3: Regional Analyzer (custom credentials)
set mqtt3.server mqtt.regionalmesh.org
set mqtt3.port 1883
set mqtt3.user myuser
set mqtt3.pass mypass
set mqtt3.enabled 1

# Slot 4: Personal Custom Server (e.g., local Mosquitto on Raspberry Pi / LAN)
set mqtt4.server 192.168.1.150
set mqtt4.port 1883
set mqtt4.topic mylab
set mqtt4.enabled 1
```

#### 4. Status & Verification
```text
get mqtt.status
get mqtt.config
get mqtt1
get mqtt2
get mqtt3
get mqtt4
```

---

<a id="polski"></a>
## Polski

Dedykowane oprogramowanie **Companion Radio** (oparte na **MeshCore v1.19.0**) dla modułu **M5Stack Unit C6L** (ESP32-C6 + SX1262 LoRa), zaprojektowane do współpracy po porcie **USB-C** (np. z Raspberry Pi i chatbotem) przy jednoczesnym przesyłaniu przechwyconych pakietów przez **Wi-Fi 6** do **4 równoległych brokerów MQTT**.

### Architektura i Brak BLE
Układ ESP32-C6 posiada **320 KB wewnętrznej pamięci SRAM** bez zewnętrznego PSRAM. Jednoczesne uruchomienie stosu BLE oraz Wi-Fi 6 powodowało wyczerpanie pamięci sterty (bootloop). Wyłączenie BLE na rzecz komunikacji po **USB-C** (oraz opcjonalnie TCP:5000 przez Wi-Fi) gwarantuje:
- Pełne limity: **350 kontaktów**, **40 kanałów grupowych** oraz **kolejkę offline 256 ramek**
- Obsługę **4 niezależnych kolejek MQTT** (`mqtt1`–`mqtt4`, port TCP `1883`)
- Czysty strumień binarny USB CDC dla bota na Raspberry Pi (brak zaśmiecania portu szeregowego logami tekstowymi)
- Ekran **OLED 64x48** z licznikiem wiadomości, liczbą aktywnych brokerów (`MQTT:X/4`), statusem/IP Wi-Fi oraz wygaszaniem po 15 s chroniącym przed wypaleniem

### Szczegóły Oprogramowania
- **Wersja MeshCore**: `v1.19.0`
- **Środowisko kompilacji**: `M5Stack_Unit_C6L_companion_usb_mqtt`
- **Obraz firmware**: `firmware.bin` (1 359 504 bajtów)
- **Użycie pamięci RAM**: 53.0% (173 624 / 327 680 bajtów) — **~154 KB wolnej pamięci** bez narzutu BLE
- **Użycie pamięci Flash**: 65.8% (1 294 205 / 1 966 080 bajtów w `min_spiffs.csv`)
- **Interfejsy**: USB Serial (`115200` baud) + Wi-Fi TCP (`5000`) + 4x MQTT (`1883`)
- **Tryb pamięci Flash**: `DIO` (80 MHz)

### Pliki
- `firmware-merged.bin` — Scalony pojedynczy obraz od adresu `0x0` (bootloader + partycje + boot_app0 + aplikacja) do **MeshCore Web Flasher** (*Custom device*) lub `esptool.py`
- `firmware.bin` — Główny obraz aplikacji Companion USB+MQTT (adres flash `0x10000`)
- `bootloader.bin` — Bootloader ESP32-C6 (adres flash `0x0`)
- `partitions.bin` — Tabela partycji (adres flash `0x8000`)

### Instrukcja Wgrywania (Flashing)

#### Opcja 1: MeshCore Web Flasher (*Custom device*)
1. Pobierz plik `m5stack-unit-c6l-companion-mqtt-v1.19.0-20261216-merged.bin` (lub wypakuj `firmware-merged.bin` z archiwum ZIP).
2. W MeshCore Web Flasher wybierz **Custom device** i wskaż plik **`.bin`** (`*-merged.bin`) — **NIE wybieraj pliku `.zip`** (Web Flasher traktuje pliki `.zip` jako paczki DFU dla nRF52 wymagające `manifest.json`).

#### Opcja 2: Skrypty Windows (archiwum ZIP)
- **Czyste Wgrywanie (Zalecane — czyści poprzedni SPIFFS / NVS)**:
  Kliknij dwukrotnie `flash-companion-mqtt-clean.bat` lub uruchom w PowerShell:
  ```powershell
  .\flash-companion-mqtt.ps1 -Erase
  ```
- **Standardowe Wgrywanie (Zachowuje zapisane ustawienia)**:
  Kliknij dwukrotnie `flash-companion-mqtt.bat` lub uruchom:
  ```powershell
  .\flash-companion-mqtt.ps1
  ```

---

### Przewodnik po Komendach CLI

Komendy można wydawać na dwa sposoby:
1. Przez **klienta MeshCore / Web App / skrypt Pythona** (`CMD_RUN_CLI_COMMAND`) po USB-C lub Wi-Fi TCP `5000`, **LUB**
2. W trybie **Serial Rescue CLI** (`115200` baud — przytrzymaj przycisk na urządzeniu przez ~1.2 s w ciągu pierwszych 8 sekund po restarcie).

#### 1. Konfiguracja Wi-Fi (Działa natychmiast bez restartu)
```text
set wifi.ssid TwojaNazwaWiFi
set wifi.pwd TwojeHasloWiFi
set wifi.enabled 1
get wifi.status
get wifi.ip
```

#### 2. Konfiguracja Globalna MQTT
```text
set mqtt.iata WAW
set mqtt.status 1
set mqtt.packets 1
set mqtt.interval 60
set mqtt.enabled 1
get mqtt.status
```

#### 3. Konfiguracja 4 Równoległych Kolejek MQTT (`mqtt1`–`mqtt4`)
```text
# Slot 1: MeshMapper Analyzer (preset)
set mqtt1.preset meshmapper
set mqtt1.enabled 1

# Slot 2: CoreScope Analyzer (preset)
set mqtt2.preset corescope
set mqtt2.enabled 1

# Slot 3: Analyzer Regionalny (z autoryzacją)
set mqtt3.server mqtt.regionalmesh.org
set mqtt3.port 1883
set mqtt3.user myuser
set mqtt3.pass mypass
set mqtt3.enabled 1

# Slot 4: Własny Serwer (np. lokalny Mosquitto na Raspberry Pi / w sieci LAN)
set mqtt4.server 192.168.1.150
set mqtt4.port 1883
set mqtt4.topic mylab
set mqtt4.enabled 1
```

#### 4. Diagnostyka i Podgląd Stanu
```text
get mqtt.status
get mqtt.config
get mqtt1
get mqtt2
get mqtt3
get mqtt4
```
