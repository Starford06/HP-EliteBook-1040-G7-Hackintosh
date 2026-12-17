<div align="center">

<img src="assets/social-preview.png" alt="HP EliteBook x360 1040 G7 Hackintosh EFI" width="100%">

# HP EliteBook x360 1040 G7 — Hackintosh EFI

### macOS Sonoma 14.8.9 · OpenCore 1.0.8 · AirDrop + Continuity on Intel AX201

[![macOS](https://img.shields.io/badge/macOS-Sonoma%2014.8.9-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![OpenCore](https://img.shields.io/badge/OpenCore-1.0.8-2ea44f)](https://github.com/acidanthera/OpenCorePkg)
[![AirDrop](https://img.shields.io/badge/AirDrop-ForbiddenItlwm%200.7.0--beta.4-1f6feb)](https://github.com/retropineaple/ForbiddenItlwm)
[![Build](https://img.shields.io/github/actions/workflow/status/Starford06/HP-EliteBook-1040-G7-Hackintosh/release.yml?label=EFI%20build)](https://github.com/Starford06/HP-EliteBook-1040-G7-Hackintosh/actions)
[![Latest release](https://img.shields.io/github/v/release/Starford06/HP-EliteBook-1040-G7-Hackintosh?cacheSeconds=1800)](https://github.com/Starford06/HP-EliteBook-1040-G7-Hackintosh/releases)
[![Stars](https://img.shields.io/github/stars/Starford06/HP-EliteBook-1040-G7-Hackintosh?style=social)](https://github.com/Starford06/HP-EliteBook-1040-G7-Hackintosh/stargazers)

A tested OpenCore EFI for the **HP EliteBook x360 1040 G7** running macOS Sonoma,
with working **AirDrop and Continuity over the stock Intel Wi-Fi 6 AX201** —
no Broadcom card, no root patches, no OCLP.

**[⬇ Download the latest EFI](https://github.com/Starford06/HP-EliteBook-1040-G7-Hackintosh/releases/latest)** ·
[📸 Screenshots](#-screenshots) ·
[✅ What works](#-what-works) ·
[📡 AirDrop & Continuity](#-airdrop--continuity) ·
[🛠 Installation](#-installation) ·
[🪟 Dual-boot warning](#-dual-booting-with-windows--read-this) ·
[🔄 Updating](#-updating)

</div>

---

## ✨ Highlights

| | |
|---|---|
| 📡 **Real AirDrop on Intel Wi-Fi** | AWDL implemented by ForbiddenItlwm — iPhone → Mac verified, Handoff/Clipboard ride the same path |
| 🛡️ **No root patches** | Pure OpenCore + kexts. SIP stays at `0x803`, nothing written to the system volume |
| 🔌 **USB-C actually mapped** | SuperSpeed on the separate TXHC controller found and mapped — iPhones enumerate, not just charge |
| 🪟 **Windows-safe updates** | The update procedure preserves `EFI/Microsoft` — dual-boot survives every EFI swap |
| 🤖 **Releases build themselves** | Every version bump triggers CI: pinned kexts downloaded, config verified, EFI zipped and released |
| 🧩 **Sanitized & reproducible** | No serials in git. Build the exact release EFI from [`scripts/build-efi.sh`](scripts/build-efi.sh) |

## 📸 Screenshots

![System at a glance](assets/specs-card.png)

![Desktop — macOS Sonoma running on the 1040 G7](assets/desktop.jpg)

## 🖥️ Hardware

| Component | Detail |
|---|---|
| 💻 Laptop | HP EliteBook x360 1040 G7 |
| 🧠 CPU | Intel Core i7-10610U (Comet Lake-U) |
| 🎮 GPU | Intel UHD Graphics `0x9BCC`, spoofed to `0x9B3E`, platform-id `00009b3e` |
| 🖼️ Display | 2560×1440 QHD internal panel, full acceleration |
| 🗄️ RAM | 16 GB |
| 📶 Wi-Fi / Bluetooth | Intel Wi-Fi 6 AX201 (`8087:0026` BT) — CNVi slot, **no Broadcom card can be fitted** |
| 🔊 Audio | AppleALC, `alcid=66` |
| 🍏 SMBIOS | MacBookPro16,2 |
| 💾 Storage | NVMe (reference install dual-boots Windows 10) |

## ✅ What works

> **Legend:** ✅ working · ⚠️ partial / needs a note · ❌ not working

| Feature | Status | Notes |
|---|---|---|
| Wi-Fi | ✅ | ForbiddenItlwm 0.7.0-beta.4 (Sonoma build) |
| Bluetooth | ✅ | IntelBluetoothFirmware 2.5.3 + BTLEAdvFixup 0.9.13 + BlueToolFixup |
| AirDrop iPhone → Mac | ✅ | Verified on the reference machine |
| AirDrop Mac → iPhone | ✅ | Verified working both ways on beta.4 (2026-12-17) — the queue-cleanup fix did its job |
| Handoff / Universal Clipboard / Auto Unlock | ⚠️ | Require the **same Apple ID** on both devices — untested on the reference machine (different IDs). The AWDL path they need is verified working via AirDrop, and macOS reports Auto Unlock supported |
| Graphics acceleration | ✅ | UHD spoof, no connector patches |
| Audio (speakers/headphones) | ✅ | AppleALC `alcid=66`. If sound ever breaks: full shutdown, wait ~10 s, power on — a plain reboot may not fix it |
| Microphone | ⚠️ | Needs the separate [LatSOF](https://github.com/pokipoi/LatSOF-Audio) kext in `/Library/Extensions` (not part of this EFI) |
| Keyboard / trackpad / touchscreen | ✅ | VoodooPS2 + VoodooI2C. Touch gestures need the user-space `xe-toque` app |
| USB-A / USB-C | ✅ | Full USBToolBox map incl. USB-C SuperSpeed on the TXHC controller (see below). Device detection verified on both port types, 2026-12-17 |
| Camera | ✅ | Mapped internal (type 255) |
| Battery / CPU power | ✅ | VirtualSMC + CPUFriend (LFM 1200 MHz, EPP `0x00`) |
| Fingerprint reader | ❌ | Synaptics reader is mapped on USB but has no macOS driver — no Touch ID |
| HDMI port | ❌ | Framebuffer bus-id patches break graphics on this unit; use a USB-C→HDMI adapter or AirPlay |
| Sleep | ⚠️ | Reference install runs with sleep disabled (`pmset disablesleep 1`); treat sleep as untested |
| Sidecar / AirPlay to Mac | ❌ | Not expected on this hardware |

## 📡 AirDrop & Continuity

Stock Intel Wi-Fi has no AWDL, so stock AirportItlwm can never do AirDrop.
This EFI uses [**ForbiddenItlwm**](https://github.com/retropineaple/ForbiddenItlwm),
an AirportItlwm fork that implements AWDL itself, plus **BTLEAdvFixup** for the
Bluetooth LE advertising side. No root patches, SIP stays at `0x803`.

```mermaid
flowchart LR
    A[📱 iPhone] -->|BLE advertising| B[BTLEAdvFixup]
    B --> C[ForbiddenItlwm<br/>AWDL on awdl0]
    C -->|5 GHz ch 149/44| D[📡 AirDrop]
    C --> E[🔗 Handoff · Clipboard · Auto Unlock]
    A -.->|5 GHz beacon unlocks ch 149| C
```

Boot-args include `-btleadv -btleadvnodupfilter`. Before a macOS update,
boot once **without** the `-btleadv*` flags or an incremental update can fail.

### 🌐 The 5 GHz rule (read this before reporting "AirDrop doesn't work")

AirDrop runs on 5 GHz channel **149** (or 44). Intel cards learn their country
from nearby Wi-Fi beacons (LAR). Until the card hears a 5 GHz network after
boot, the AWDL listener falls back to channel 6 and discovery fails.

| Situation | What to do |
|---|---|
| ✅ 5 GHz network in range | Nothing — AirDrop just works, every boot |
| 📱 No 5 GHz router | iPhone Personal Hotspot (Maximize Compatibility **off**) for ~30 s after boot, then off. The beacon unlocks channel 149 until the next reboot |
| ⚠️ 2.4 GHz-only network | The radio time-shares between your Wi-Fi channel and the AirDrop listener, which can drop Wi-Fi. Hardware constraint, not a config bug |

Check your state any time:

```sh
ioreg -l -w0 | grep '"ITLAWDLCoexChannel"'   # want 149 (or 44)
```

## 🔌 USB map

Mapped in Windows with USBToolBox on the reference machine. The key finding:
**USB-C SuperSpeed lives on the separate TXHC controller** — maps that leave
TXHC empty give charge-but-no-data on USB-C.

| Controller | Ports |
|---|---|
| **XHC** (9) | HS01/HS03 USB-A (type 3) · HS02 camera (255) · HS04/HS05 USB-C 2.0 companions (9) · HS06 fingerprint (255) · HS07 Bluetooth (255) · SS01/SS02 USB-A SS (3) |
| **TXHC** (2) | SS01/SS02 USB-C SuperSpeed (9) |
| **PXSX** (4) | PRT1/PRT4 (3) · PRT2/PRT3 (0) |

All controllers are within the 15-port limit; `XhciPortLimit` is off.

## 🛠 Installation

> [!WARNING]
> Hackintoshing can leave a machine unbootable. Back up your current EFI
> first, and test from a USB stick before touching the internal drive.

1. **⬇ Download** the EFI zip from [Releases](https://github.com/Starford06/HP-EliteBook-1040-G7-Hackintosh/releases/latest).
2. **🍏 Generate your own SMBIOS.** The shipped `config.plist` contains
   `GENERATE-YOUR-OWN` placeholders — it will not boot to a usable identity
   as-is. Use [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) to create a
   **MacBookPro16,2** serial/MLB/UUID, check the serial on Apple's coverage
   site (it should come back invalid/unregistered), and fill in
   `PlatformInfo → Generic` (set ROM to your Wi-Fi MAC).
3. **🧪 Test from USB:** copy the `EFI` folder to a FAT32 USB stick, boot from
   it, and verify Wi-Fi, Bluetooth, audio and USB before going further.
4. **💾 Install:** mount your internal EFI partition and copy `EFI/OC` and
   `EFI/BOOT` into place (see the Windows warning below).
5. **🔁 First boot:** Reset NVRAM from the OpenCore picker once.
6. **📡 AirDrop:** join a 5 GHz network (or do the hotspot trick), wait a
   minute, then test AirDrop both ways.

<details>
<summary><b>⚙️ BIOS settings (reference machine)</b></summary>

- Secure Boot: **off**
- Fast Boot: **off**
- TPM / firmware defaults otherwise; UEFI boot mode

</details>

## 🪟 Dual-booting with Windows — read this

> [!CAUTION]
> **Never replace the whole `EFI` folder.** On a dual-boot install it
> contains `BOOT`, `OC` **and `Microsoft`** (Windows Boot Manager).
> Replacing the whole folder deletes your Windows boot entry.
>
> An EFI update replaces **only `EFI/OC` and `EFI/BOOT`**, leaves
> `EFI/Microsoft` untouched, and verifies
> `EFI/Microsoft/Boot/bootmgfw.efi` still exists afterward.
> (Learned the hard way on 2026-12-12; Windows was restored from backup.)

## 🔄 Updating

Every release is built by GitHub Actions from pinned upstream kext versions —
see [`scripts/build-efi.sh`](scripts/build-efi.sh).

```mermaid
flowchart LR
    A[📝 Bump VERSION] --> B[🚀 Push to main]
    B --> C[🤖 CI downloads pinned kexts]
    C --> D[✅ Config verified · SMBIOS sanitized]
    D --> E[📦 EFI zip built]
    E --> F[🏷️ Release vX.Y.Z published]
```

To update your machine:

1. Download the new release zip.
2. Re-apply your SMBIOS values to the new `config.plist`.
3. Replace only `EFI/OC` and `EFI/BOOT` on your EFI partition.
4. Verify `EFI/Microsoft/Boot/bootmgfw.efi` still exists. Reboot.

<details>
<summary><b>📁 Repository layout</b></summary>

```
EFI/OC/config.plist        Sanitized OpenCore config (generate your own SMBIOS)
EFI/OC/Kexts/              Codeless kexts owned by this repo (UTBMap, CPUFriendDataProvider)
acpi/                      SSDTs (base64-encoded .aml, decoded at build time)
assets/                    README banner, screenshots and preview images
scripts/build-efi.sh       Downloads pinned kexts/OpenCore and assembles the EFI
.github/workflows/         Builds + publishes a release on every version bump
VERSION                    Release version; bump it to publish a new release
```

The full binary EFI is **not** committed to git — it is assembled in CI from
the pinned upstream releases and attached to each GitHub Release.

</details>

<details>
<summary><b>🧩 Kext versions (v1.0.0)</b></summary>

| Kext | Version | Source |
|---|---|---|
| OpenCore | 1.0.8 | acidanthera/OpenCorePkg |
| Lilu | 1.7.2 | acidanthera |
| WhateverGreen | 1.7.1 | acidanthera |
| AppleALC | 1.9.8 | acidanthera |
| VirtualSMC + SMCProcessor/SuperIO/BatteryManager | 1.3.8 | acidanthera |
| CPUFriend (+ data provider) | 1.2.9 | acidanthera |
| CpuTscSync | 1.1.2 | acidanthera |
| BlueToolFixup | 2.7.2 | acidanthera/BrcmPatchRAM |
| VoodooPS2Controller | 2.3.7 | acidanthera |
| VoodooI2C + VoodooI2CHID | 2.9.1 | VoodooI2C |
| USBToolBox (+ UTBMap) | 1.2.0 | USBToolBox |
| IntelBluetoothFirmware + IntelBTPatcher | 2.5.3 | lshbluesky fork |
| **ForbiddenItlwm** | **0.7.0-beta.4** | retropineaple |
| **BTLEAdvFixup** | **0.9.13** | retropineaple |

</details>

## 🙏 Credits

- [ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) — AWDL/AirDrop on Intel Wi-Fi
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu and the kext ecosystem
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — Intel Wi-Fi/Bluetooth drivers
- [Dortania](https://dortania.github.io/OpenCore-Install-Guide/) — the OpenCore Install Guide
- [USBToolBox](https://github.com/USBToolBox/kext) — USB mapping

## ⚠️ Disclaimer

This is a community Hackintosh EFI for one specific laptop model, provided
as-is with no warranty. ForbiddenItlwm is experimental beta kernel code.
macOS is a trademark of Apple Inc.; this project is not affiliated with
Apple or HP. Use at your own risk — and keep a backup EFI on a USB stick.

---

<div align="center">

**Built and tested on a real 1040 G7 · Nairobi 🇰🇪**

⭐ Star the repo if this EFI saved you a Broadcom card hunt

</div>
