## HP EliteBook x360 1040 G7 — Sonoma AirDrop EFI v1.0.0

First public release. OpenCore 1.0.8 EFI for macOS Sonoma 14.8.9 with
AirDrop + Continuity on the stock Intel AX201 via ForbiddenItlwm.

### Highlights
- **ForbiddenItlwm 0.7.0-beta.4 + BTLEAdvFixup 0.9.13** (Sonoma builds,
  SHA-256 verified against the upstream release): Bluetooth off/on no longer
  restarts `bluetoothd`, short guard interval on 80 MHz AirDrop sends, and a
  failed AirDrop queue setup now cleans up after itself.
- Full USBToolBox map including USB-C SuperSpeed on the TXHC controller.
- CPUFriend power profile, AppleALC `alcid=66`, MacBookPro16,2 SMBIOS.

### Before you boot
- **Generate your own SMBIOS** (MacBookPro16,2) — the shipped config has
  `GENERATE-YOUR-OWN` placeholders.
- **Dual-booting Windows?** Replace only `EFI/OC` and `EFI/BOOT`. Never
  delete `EFI/Microsoft`.
- AirDrop needs a 5 GHz beacon after boot to unlock channel 149 (router
  5 GHz, or the ~30-second iPhone hotspot trick).

### Verified on the reference machine
Wi-Fi, Bluetooth, AirDrop iPhone → Mac, audio, USB-C/USB-A, camera,
battery/CPU power. Mac → iPhone AirDrop and Universal Clipboard retest
pending on beta.4. Internal HDMI port and fingerprint reader do not work
(see README).
