# M5Stack Unit C6L — MeshCore Firmware & Tools

[English](#english) | [Polski](#polski)

[![Hardware](https://img.shields.io/badge/Hardware-M5Stack%20Unit%20C6L-orange.svg)](https://m5stack.com)
[![MCU](https://img.shields.io/badge/MCU-ESP32--C6%20(RISC--V)-blue.svg)](https://espressif.com)
[![Radio](https://img.shields.io/badge/LoRa-Semtech%20SX1262%20(+22dBm)-green.svg)](https://semtech.com)
[![MeshCore](https://img.shields.io/badge/MeshCore-v1.19.0-purple.svg)](https://github.com/meshcore-dev/MeshCore)

---

<a id="english"></a>
## English

Project repository containing precompiled **MeshCore 1.18 & 1.19** firmware, flashing tools, hardware configurations, and deployment guides for the **M5Stack Unit C6L**.

### Directory Organization

```
m5stack-unit-c6l/
├── firmware/
│   ├── 01-companion-radio-ble/          # Bluetooth Companion Radio (v1.18, Phone App)
│   │   ├── firmware.bin                 # Main application image (~1,472 KB)
│   │   ├── bootloader.bin               # ESP32-C6 bootloader
│   │   ├── partitions.bin               # Partition table (min_spiffs.csv)
│   │   └── README.md                    # Bilingual companion documentation
│   ├── 02-repeater/                     # Standalone Relay / Repeater (v1.18)
│   │   ├── firmware.bin                 # Main repeater image (~544 KB)
│   │   ├── bootloader.bin               # ESP32-C6 bootloader
│   │   ├── partitions.bin               # Partition table
│   │   └── README.md                    # Bilingual repeater documentation
│   ├── 03-repeater-observer/            # Standalone Relay + 4x MQTT Observer (v1.18, Wi-Fi 6)
│   │   ├── firmware.bin                 # Repeater+Observer image (~1,276 KB)
│   │   ├── bootloader.bin               # ESP32-C6 bootloader
│   │   ├── partitions.bin               # Partition table
│   │   └── README.md                    # Bilingual observer & CLI documentation
│   └── 04-companion-usb-mqtt/           # USB + Wi-Fi Companion + 4x MQTT Observer (v1.19.0)
│       ├── firmware-merged.bin          # Merged single-file image (0x0) for Web Flasher
│       ├── firmware.bin                 # Companion USB+MQTT image (1,359,504 bytes)
│       ├── bootloader.bin               # ESP32-C6 bootloader
│       ├── partitions.bin               # Partition table (min_spiffs.csv)
│       └── README.md                    # Bilingual v1.19 companion & CLI documentation
├── scripts/
│   ├── flash-companion.bat / .ps1       # Standard flash Companion Radio (BLE)
│   ├── flash-companion-clean.bat        # Clean flash Companion (BLE)
│   ├── flash-companion-mqtt.bat / .ps1  # Standard flash Companion v1.19 (USB + 4x MQTT)
│   ├── flash-companion-mqtt-clean.bat   # Clean flash Companion v1.19 (USB + 4x MQTT)
│   ├── flash-repeater.bat / .ps1        # Standard flash Repeater
│   ├── flash-repeater-clean.bat         # Clean flash Repeater (wipes SPIFFS & old data)
│   ├── flash-observer.bat / .ps1        # Standard flash Repeater+Observer
│   ├── flash-observer-clean.bat         # Clean flash Repeater+Observer (wipes SPIFFS & old data)
│   ├── erase-flash.bat / .ps1           # Full chip flash erase tool
│   ├── monitor-serial.bat               # 115200 baud serial log monitor
│   ├── package-release.bat / .ps1       # Package standalone ZIP release bundles
│   └── publish-github-release.ps1       # Automated GitHub Release publisher
├── config/
│   ├── platformio.ini                   # Build environment configuration
│   ├── target.h                         # Target definition & radio driver bindings
│   ├── UnitC6LBoard.cpp                 # Expander & peripheral initialization
│   ├── UnitC6LBoard.h                   # Board class header
│   ├── UnitC6LDisplay.h                 # OLED driver (rotation & drawXBitmap)
│   ├── MqttObserverManager.h            # Multi-broker MQTT observer manager header
│   └── MqttObserverManager.cpp          # Multi-broker MQTT observer manager implementation
├── patches/
│   ├── 01-meshcore-uitask-and-ble-pin.patch      # v1.18 UI & dynamic PIN patch
│   ├── 02-meshcore-repeater-mqtt-observer.patch  # v1.18 Repeater MQTT observer patch
│   └── 03-meshcore-1.19-c6l-companion-usb-mqtt.patch # v1.19 Companion USB+Wi-Fi+4x MQTT patch
└── docs/
    ├── hardware-pinout.md               # Complete GPIO & schematic pinout
    ├── dual-boot-ota.md                 # Dual-boot slot switching guide
    └── TROUBLESHOOTING.md               # Diagnostics, antenna, brownout & release guide
```

### Firmware Roles

#### 1. Companion Radio (BLE — v1.18)
- **Folder**: [`firmware/01-companion-radio-ble`](firmware/01-companion-radio-ble)
- **Role**: Connects to the MeshCore mobile application via Bluetooth Low Energy or USB Web Serial with dynamic random PIN pairing.
- **Display**: 64x48 OLED with scrolling status bar, message counter, real-time connection status (BLE/USB), and RF telemetry.
- **Memory**: 50.4% RAM (165 KB / 328 KB), 74.9% Flash (1,472 KB / 1,966 KB with `min_spiffs.csv`).
- **Wi-Fi Architecture**: The ESP32-C6 has 320 KB internal SRAM and no external PSRAM. Running both the complete BLE stack and Wi-Fi 6 TCP stack simultaneously causes heap exhaustion. For BLE + USB usage, Wi-Fi remains disabled in this role.

#### 2. Repeater (Relay — v1.18)
- **Folder**: [`firmware/02-repeater`](firmware/02-repeater)
- **Role**: Autonomous solar or USB powered packet relay. Extends mesh range without phone connection.
- **Mode**: Headless (Zero-UI overhead), reserving maximal RAM for routing tables and packet buffering.
- **Memory**: 9.1% RAM (29.7 KB / 328 KB), 27.7% Flash (544 KB / 1,966 KB).
- **Default Advert**: `"Unit C6L Repeater"` / Admin Pass: `"password"`

#### 3. Repeater + Observer (4x MQTT — v1.18)
- **Folder**: [`firmware/03-repeater-observer`](firmware/03-repeater-observer)
- **Role**: Hybrid packet relay and internet-connected observer node. Retransmits packets across the mesh while streaming overheard packets, telemetry, and link metrics (SNR/RSSI) to up to **4 concurrent MQTT brokers** over Wi-Fi 6 (port 1883).
- **CLI Configuration**: Fully configurable via Serial / Web Serial (`set wifi.*`, `set mqtt.*`, `set mqtt1..4.*`).
- **Memory**: 19.5% RAM (63.9 KB / 328 KB, >263 KB free heap), 63.6% Flash (1,250 KB / 1,966 KB).
- **Default Advert**: `"Unit C6L Observer"` / Default IATA: `"WAW"`

#### 4. Companion Radio (USB + Wi-Fi + 4x MQTT — v1.19.0)
- **Folder**: [`firmware/04-companion-usb-mqtt`](firmware/04-companion-usb-mqtt)
- **Role**: Companion Radio built on **MeshCore v1.19.0** designed for **USB-C host integration** (e.g., Raspberry Pi chatbot) plus **Wi-Fi 6 TCP (port 5000)** and simultaneous **4-broker MQTT Observer** streaming (`mqtt1`–`mqtt4`, port 1883). BLE is disabled to guarantee ample free SRAM (~154 KB) alongside full 350-contact / 256-offline-queue capacity.
- **CLI Configuration**: Runtime control via `CMD_RUN_CLI_COMMAND` (USB/TCP) or Serial Rescue CLI (`set wifi.*`, `set mqtt.*`, `set mqtt1..4.*`).
- **Memory**: 53.0% static RAM (173,624 / 327,680 bytes), 65.8% Flash (1,294,205 / 1,966,080 bytes with `min_spiffs.csv`).

### Quick Start — Flashing

#### Flash Companion v1.19 (USB + Wi-Fi + 4x MQTT)
- **MeshCore Web Flasher (`Custom device`)**: Upload the **`*-merged.bin`** file directly (do **not** select the `.zip` archive, as Web Flasher treats `.zip` as an nRF52 DFU package).
- **Clean Flash (Recommended)**: Double-click `scripts\flash-companion-mqtt-clean.bat` or run:
  ```powershell
  .\scripts\flash-companion-mqtt.ps1 -Erase
  ```
- **Standard Flash (Preserves settings)**: Double-click `scripts\flash-companion-mqtt.bat` or run:
  ```powershell
  .\scripts\flash-companion-mqtt.ps1
  ```

#### Flash Companion Radio (BLE)
- **Clean Flash (Recommended)**: Double-click `scripts\flash-companion-clean.bat` or run:
  ```powershell
  .\scripts\flash-companion.ps1 -Erase
  ```
- **Standard Flash (Preserves settings)**: Double-click `scripts\flash-companion.bat` or run:
  ```powershell
  .\scripts\flash-companion.ps1
  ```

#### Flash Repeater
- **Clean Flash (Recommended)**: Double-click `scripts\flash-repeater-clean.bat` or run:
  ```powershell
  .\scripts\flash-repeater.ps1 -Erase
  ```
- **Standard Flash**: Double-click `scripts\flash-repeater.bat` or run:
  ```powershell
  .\scripts\flash-repeater.ps1
  ```

#### Flash Repeater + Observer (4x MQTT)
- **Clean Flash (Recommended)**: Double-click `scripts\flash-observer-clean.bat` or run:
  ```powershell
  .\scripts\flash-observer.ps1 -Erase
  ```
- **Standard Flash**: Double-click `scripts\flash-observer.bat` or run:
  ```powershell
  .\scripts\flash-observer.ps1
  ```

#### Full Chip Erase
To wipe all flash partitions completely, double-click `scripts\erase-flash.bat` or run:
```powershell
.\scripts\erase-flash.ps1
```

### Key Hardware & UI Enhancements
- **v1.19 Companion USB + Wi-Fi + 4x MQTT**: Headless-friendly Companion firmware for Raspberry Pi / bot USB-C hosts with clean binary CDC output, immediate Wi-Fi CLI setup, and 4 parallel MQTT observer queues (`mqtt1`–`mqtt4`).
- **4x Concurrent MQTT Broker Observer**: Native uplink streaming to MeshMapper, CoreScope, regional analyzers, and personal custom servers via Wi-Fi 6 with non-blocking single-serialization architecture.
- **Dynamic CLI Configuration**: Full runtime control over Wi-Fi (`set wifi.ssid`, `set wifi.pwd`, `set wifi.enabled`) and MQTT broker parameters (`set mqtt.iata`, `set mqtt1..4.server`, `set mqtt1..4.preset`).
- **Phantom GPS Screen Eliminated (`-UENV_INCLUDE_GPS`)**: Removed inherited GPS configuration that produced scrambled text on the GPS-less Unit C6L.
- **Prominent Random BLE PIN**: The 6-digit session PIN (`PIN:%06d`) is generated via `StdRNG` and displayed directly on line 2 of the main screen upon boot (in BLE builds).
- **SX1262 LDO Regulator Mode**: Configured `-D SX126X_USE_REGULATOR_LDO=true` matching the Stamp C6LoRa power topology.

---

<a id="polski"></a>
## Polski

Repozytorium projektu zawierające skompilowane oprogramowanie **MeshCore 1.18 i 1.19**, narzędzia do wgrywania, konfiguracje sprzętowe oraz instrukcje wdrożeniowe dla **M5Stack Unit C6L**.

### Struktura Katalogów

```
m5stack-unit-c6l/
├── firmware/
│   ├── 01-companion-radio-ble/          # Radio towarzyszące Bluetooth (v1.18, aplikacja na telefon)
│   │   ├── firmware.bin                 # Obraz aplikacji (~1 472 KB)
│   │   ├── bootloader.bin               # Bootloader ESP32-C6
│   │   ├── partitions.bin               # Tabela partycji (min_spiffs.csv)
│   │   └── README.md                    # Dwujęzyczna dokumentacja radia towarzyszącego
│   ├── 02-repeater/                     # Autonomiczny przekaźnik / repeater (v1.18)
│   │   ├── firmware.bin                 # Obraz aplikacji przekaźnika (~544 KB)
│   │   ├── bootloader.bin               # Bootloader ESP32-C6
│   │   ├── partitions.bin               # Tabela partycji
│   │   └── README.md                    # Dwujęzyczna dokumentacja repeatera
│   ├── 03-repeater-observer/            # Przekaźnik + 4x MQTT Observer (v1.18, Wi-Fi 6)
│   │   ├── firmware.bin                 # Obraz aplikacji Repeater+Observer (~1 276 KB)
│   │   ├── bootloader.bin               # Bootloader ESP32-C6
│   │   ├── partitions.bin               # Tabela partycji
│   │   └── README.md                    # Dwujęzyczna dokumentacja observera i komend CLI
│   └── 04-companion-usb-mqtt/           # Companion USB + Wi-Fi + 4x MQTT Observer (v1.19.0)
│       ├── firmware-merged.bin          # Scalony obraz (0x0) do MeshCore Web Flasher
│       ├── firmware.bin                 # Obraz aplikacji Companion USB+MQTT (1 359 504 B)
│       ├── bootloader.bin               # Bootloader ESP32-C6
│       ├── partitions.bin               # Tabela partycji (min_spiffs.csv)
│       └── README.md                    # Dwujęzyczna dokumentacja Companion v1.19 i CLI
├── scripts/
│   ├── flash-companion.bat / .ps1       # Standardowe wgrywanie radia towarzyszącego (BLE)
│   ├── flash-companion-clean.bat        # Czyste wgrywanie radia (BLE)
│   ├── flash-companion-mqtt.bat / .ps1  # Standardowe wgrywanie Companion v1.19 (USB + 4x MQTT)
│   ├── flash-companion-mqtt-clean.bat   # Czyste wgrywanie Companion v1.19 (USB + 4x MQTT)
│   ├── flash-repeater.bat / .ps1        # Standardowe wgrywanie przekaźnika
│   ├── flash-repeater-clean.bat         # Czyste wgrywanie przekaźnika (usuwa stary SPIFFS)
│   ├── flash-observer.bat / .ps1        # Standardowe wgrywanie przekaźnika z MQTT Observerem
│   ├── flash-observer-clean.bat         # Czyste wgrywanie przekaźnika z MQTT Observerem
│   ├── erase-flash.bat / .ps1           # Narzędzie pełnego czyszczenia pamięci Flash
│   ├── monitor-serial.bat               # Monitor logów szeregowych (115200 baud)
│   ├── package-release.bat / .ps1       # Tworzenie paczek wydań ZIP do pobrania
│   └── publish-github-release.ps1       # Automatyczna publikacja wydań na GitHubie
├── config/
│   ├── platformio.ini                   # Konfiguracja środowiska kompilacji
│   ├── target.h                         # Definicje sprzętowe i sterownik radia
│   ├── UnitC6LBoard.cpp                 # Inicjalizacja ekspandera i peryferiów
│   ├── UnitC6LBoard.h                   # Nagłówek klasy płytki
│   ├── UnitC6LDisplay.h                 # Sterownik OLED (obrót i funkcja drawXBitmap)
│   ├── MqttObserverManager.h            # Nagłówek menedżera multi-broker MQTT
│   └── MqttObserverManager.cpp          # Implementacja menedżera multi-broker MQTT
├── patches/
│   ├── 01-meshcore-uitask-and-ble-pin.patch      # Łatka v1.18 interfejsu i dynamicznego PINu
│   ├── 02-meshcore-repeater-mqtt-observer.patch  # Łatka v1.18 dodająca MQTT Observera
│   └── 03-meshcore-1.19-c6l-companion-usb-mqtt.patch # Łatka v1.19 Companion USB+Wi-Fi+4x MQTT
└── docs/
    ├── hardware-pinout.md               # Pełna rozpiska wyprowadzeń GPIO i schematów
    ├── dual-boot-ota.md                 # Poradnik konfiguracji Dual-Boot
    └── TROUBLESHOOTING.md               # Diagnostyka restartów, anteny i wersjonowanie
```

### Role Oprogramowania

#### 1. Radio Towarzyszące — Companion Radio (BLE — v1.18)
- **Katalog**: [`firmware/01-companion-radio-ble`](firmware/01-companion-radio-ble)
- **Rola**: Łączy się z aplikacją mobilną MeshCore przez Bluetooth Low Energy lub port szeregowy USB z wykorzystaniem dynamicznie generowanego kodu PIN dla BLE.
- **Wyświetlacz**: Ekran 64x48 OLED ze statusem, licznikiem wiadomości i telemetrią radiową.
- **Pamięć**: 50.4% RAM (165 KB / 328 KB), 74.9% Flash (1 472 KB / 1 966 KB z `min_spiffs.csv`).

#### 2. Przekaźnik — Repeater (Relay — v1.18)
- **Katalog**: [`firmware/02-repeater`](firmware/02-repeater)
- **Rola**: Autonomiczny przekaźnik pakietów zasilany z portu USB lub panelu słonecznego. Rozszerza zasięg sieci mesh bez potrzeby połączenia z telefonem.
- **Tryb**: Headless (brak narzutu interfejsu graficznego), co zapewnia maksymalną ilość wolnego RAM-u na tablice routingu.
- **Pamięć**: 9.1% RAM (29.7 KB / 328 KB), 27.7% Flash (544 KB / 1 966 KB).
- **Domyślna nazwa Advert**: `"Unit C6L Repeater"` / Hasło administratora: `"password"`

#### 3. Przekaźnik + Observer — Repeater + Observer (4x MQTT — v1.18)
- **Katalog**: [`firmware/03-repeater-observer`](firmware/03-repeater-observer)
- **Rola**: Hybrydowy węzeł łączący retransmisję pakietów w sieci mesh z jednoczesnym wysyłaniem przechwyconych ramek radiowych, telemetrii i jakości łącza (SNR/RSSI) do maksymalnie **4 równoległych brokerów MQTT** przez sieć Wi-Fi 6 (port 1883).
- **Konfiguracja CLI**: Pełne zarządzanie przez port szeregowy (`set wifi.*`, `set mqtt.*`, `set mqtt1..4.*`).
- **Pamięć**: 19.5% RAM (63.9 KB / 328 KB, >263 KB wolnego RAM-u), 63.6% Flash (1 250 KB / 1 966 KB).
- **Domyślna nazwa Advert**: `"Unit C6L Observer"` / Domyślny IATA: `"WAW"`

#### 4. Radio Towarzyszące — Companion Radio (USB + Wi-Fi + 4x MQTT — v1.19.0)
- **Katalog**: [`firmware/04-companion-usb-mqtt`](firmware/04-companion-usb-mqtt)
- **Rola**: Oprogramowanie Companion na bazie **MeshCore v1.19.0** przygotowane do stałego połączenia po **USB-C** (np. z Raspberry Pi i chatbotem) wraz z obsługą **Wi-Fi 6 TCP (port 5000)** oraz równoległym przesyłaniem pakietów do **4 brokerów MQTT** (`mqtt1`–`mqtt4`, port 1883). Brak BLE gwarantuje duży zapas wolnej pamięci RAM (~154 KB) przy pełnych limitach 350 kontaktów i kolejki 256 ramek.
- **Konfiguracja CLI**: Zarządzanie w locie przez `CMD_RUN_CLI_COMMAND` (USB/TCP) lub Serial Rescue CLI (`set wifi.*`, `set mqtt.*`, `set mqtt1..4.*`).
- **Pamięć**: 53.0% statycznego RAM (173 624 / 327 680 B), 65.8% Flash (1 294 205 / 1 966 080 B w `min_spiffs.csv`).

### Szybki Start — Wgrywanie Oprogramowania

#### Wgrywanie Companion v1.19 (USB + Wi-Fi + 4x MQTT)
- **MeshCore Web Flasher (*Custom device*)**: Wgraj bezpośrednio plik **`*-merged.bin`** (**NIE wybieraj archiwum `.zip`**, ponieważ Web Flasher traktuje `.zip` jako paczkę nRF52 DFU).
- **Czyste Wgrywanie (Zalecane)**: Kliknij dwukrotnie `scripts\flash-companion-mqtt-clean.bat` lub uruchom w PowerShell:
  ```powershell
  .\scripts\flash-companion-mqtt.ps1 -Erase
  ```
- **Standardowe Wgrywanie (Zachowuje dane)**: Kliknij dwukrotnie `scripts\flash-companion-mqtt.bat` lub uruchom:
  ```powershell
  .\scripts\flash-companion-mqtt.ps1
  ```

#### Wgrywanie Radia Towarzyszącego (BLE)
- **Czyste Wgrywanie (Zalecane)**: Kliknij dwukrotnie `scripts\flash-companion-clean.bat` lub uruchom w PowerShell:
  ```powershell
  .\scripts\flash-companion.ps1 -Erase
  ```
- **Standardowe Wgrywanie (Zachowuje dane)**: Kliknij dwukrotnie `scripts\flash-companion.bat` lub uruchom:
  ```powershell
  .\scripts\flash-companion.ps1
  ```

#### Wgrywanie Przekaźnika (Repeater)
- **Czyste Wgrywanie (Zalecane)**: Kliknij dwukrotnie `scripts\flash-repeater-clean.bat` lub uruchom:
  ```powershell
  .\scripts\flash-repeater.ps1 -Erase
  ```
- **Standardowe Wgrywanie**: Kliknij dwukrotnie `scripts\flash-repeater.bat` lub uruchom:
  ```powershell
  .\scripts\flash-repeater.ps1
  ```

#### Wgrywanie Przekaźnika z Observerem (Repeater + 4x MQTT)
- **Czyste Wgrywanie (Zalecane)**: Kliknij dwukrotnie `scripts\flash-observer-clean.bat` lub uruchom:
  ```powershell
  .\scripts\flash-observer.ps1 -Erase
  ```
- **Standardowe Wgrywanie**: Kliknij dwukrotnie `scripts\flash-observer.bat` lub uruchom:
  ```powershell
  .\scripts\flash-observer.ps1
  ```

#### Pełne Czyszczenie Pamięci Urządzenia
Aby całkowicie wymazać wszystkie partycje pamięci Flash, kliknij dwukrotnie `scripts\erase-flash.bat` lub uruchom:
```powershell
.\scripts\erase-flash.ps1
```

### Kluczowe Usprawnienia i Nowości
- **Companion v1.19 (USB + Wi-Fi + 4x MQTT)**: Wariant zaprojektowany pod Raspberry Pi / chatbota na USB-C — czysty binarny strumień CDC bez logów tekstowych, natychmiastowe łączenie Wi-Fi przez CLI oraz 4 równoległe kolejki MQTT Observera (`mqtt1`–`mqtt4`).
- **4 Równoległe Połączenia MQTT Observer**: Natywne strumieniowanie danych do MeshMapper, CoreScope, serwerów regionalnych oraz własnego serwera testowego przez Wi-Fi 6 z asynchronicznym kolejkowaniem pakietów.
- **Dynamiczna Konfiguracja CLI**: Pełna edycja parametrów Wi-Fi (`set wifi.ssid`, `set wifi.pwd`, `set wifi.enabled`) oraz slotów brokerów MQTT (`set mqtt.iata`, `set mqtt1..4.server`, `set mqtt1..4.preset`).
- **Tryb Regulatora LDO SX1262**: Włączono `-D SX126X_USE_REGULATOR_LDO=true`, co eliminuje zawieszanie się modułu radiowego na starcie.
