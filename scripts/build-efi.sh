#!/usr/bin/env bash
# Assemble the full EFI from pinned upstream releases + this repo's config.
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="$(cat VERSION)"
OUT="dist"
EFI="$OUT/EFI"
rm -rf "$OUT" .cache
mkdir -p "$EFI/BOOT" "$EFI/OC"/{ACPI,Drivers,Kexts,Tools} .cache
dl() { curl -fsSL -o ".cache/$1" "$2"; }
unzip_q() { unzip -qo ".cache/$1" -d ".cache/$2"; }

# --- OpenCore 1.0.8 -------------------------------------------------------
dl oc.zip https://github.com/acidanthera/OpenCorePkg/releases/download/1.0.8/OpenCore-1.0.8-RELEASE.zip
unzip_q oc.zip oc
cp .cache/oc/X64/EFI/BOOT/BOOTx64.efi "$EFI/BOOT/"
cp .cache/oc/X64/EFI/OC/OpenCore.efi "$EFI/OC/"
for d in OpenHfsPlus OpenRuntime OpenCanopy ResetNvramEntry ToggleSipEntry; do
  cp ".cache/oc/X64/EFI/OC/Drivers/$d.efi" "$EFI/OC/Drivers/"
done
cp .cache/oc/X64/EFI/OC/Tools/OpenShell.efi "$EFI/OC/Tools/"
cp -R .cache/oc/X64/EFI/OC/Resources "$EFI/OC/"
dl ocbinary.zip https://github.com/acidanthera/OcBinaryData/archive/refs/heads/master.zip
unzip_q ocbinary.zip ocbinary
cp -R .cache/ocbinary/OcBinaryData-master/Resources/. "$EFI/OC/Resources/"
rm -rf "$EFI/OC/Resources/Audio"

# --- Acidanthera kexts ----------------------------------------------------
grab() { # name url
  dl "$1.zip" "$2"; unzip_q "$1.zip" "$1"
}
grab Lilu        https://github.com/acidanthera/Lilu/releases/download/1.7.2/Lilu-1.7.2-RELEASE.zip
grab WhateverGreen https://github.com/acidanthera/WhateverGreen/releases/download/1.7.1/WhateverGreen-1.7.1-RELEASE.zip
grab AppleALC    https://github.com/acidanthera/AppleALC/releases/download/1.9.8/AppleALC-1.9.8-RELEASE.zip
grab VirtualSMC  https://github.com/acidanthera/VirtualSMC/releases/download/1.3.8/VirtualSMC-1.3.8-RELEASE.zip
grab CPUFriend   https://github.com/acidanthera/CPUFriend/releases/download/1.2.9/CPUFriend-1.2.9-RELEASE.zip
grab CpuTscSync  https://github.com/acidanthera/CpuTscSync/releases/download/1.1.2/CpuTscSync-1.1.2-RELEASE.zip
grab BrcmPatchRAM https://github.com/acidanthera/BrcmPatchRAM/releases/download/2.7.2/BrcmPatchRAM-2.7.2-RELEASE.zip
grab VoodooPS2   https://github.com/acidanthera/VoodooPS2/releases/download/2.3.7/VoodooPS2Controller-2.3.7-RELEASE.zip
grab VoodooI2C   https://github.com/VoodooI2C/VoodooI2C/releases/download/v2.9.1/VoodooI2C-2.9.1-RELEASE.zip
grab USBToolBox  https://github.com/USBToolBox/kext/releases/download/1.2.0/USBToolBox-1.2.0-RELEASE.zip
grab IntelBT     https://github.com/lshbluesky/IntelBluetoothFirmware/releases/download/v2.5.3/IntelBluetooth-2.5.3-RELEASE.zip
grab ForbiddenItlwm https://github.com/retropineaple/ForbiddenItlwm/releases/download/v0.7.0-beta.4/ForbiddenItlwm-0.7.0-beta.4-Sonoma.zip
grab BTLEAdvFixup   https://github.com/retropineaple/ForbiddenItlwm/releases/download/v0.7.0-beta.4/BTLEAdvFixup-0.9.13-Sonoma.zip
dl SHA256SUMS.txt https://github.com/retropineaple/ForbiddenItlwm/releases/download/v0.7.0-beta.4/SHA256SUMS.txt
cp .cache/ForbiddenItlwm.zip .cache/ForbiddenItlwm-0.7.0-beta.4-Sonoma.zip
cp .cache/BTLEAdvFixup.zip .cache/BTLEAdvFixup-0.9.13-Sonoma.zip
(cd .cache && grep Sonoma SHA256SUMS.txt | sha256sum -c -)

copy_kext() { # search-root kext-name
  local src
  src="$(find ".cache/$1" -type d -name "$2" | head -1)"
  [ -n "$src" ] || { echo "MISSING $2 in $1"; exit 1; }
  cp -R "$src" "$EFI/OC/Kexts/"
}
copy_kext Lilu Lilu.kext
copy_kext WhateverGreen WhateverGreen.kext
copy_kext AppleALC AppleALC.kext
copy_kext VirtualSMC VirtualSMC.kext
copy_kext VirtualSMC SMCProcessor.kext
copy_kext VirtualSMC SMCSuperIO.kext
copy_kext VirtualSMC SMCBatteryManager.kext
copy_kext CPUFriend CPUFriend.kext
copy_kext CpuTscSync CpuTscSync.kext
copy_kext BrcmPatchRAM BlueToolFixup.kext
copy_kext VoodooPS2 VoodooPS2Controller.kext
copy_kext VoodooI2C VoodooI2C.kext
copy_kext VoodooI2C VoodooI2CHID.kext
copy_kext USBToolBox USBToolBox.kext
copy_kext IntelBT IntelBluetoothFirmware.kext
copy_kext IntelBT IntelBTPatcher.kext
copy_kext ForbiddenItlwm ForbiddenItlwm.kext
copy_kext BTLEAdvFixup BTLEAdvFixup.kext

# --- This repo's own files -------------------------------------------------
cp -R EFI/OC/Kexts/UTBMap.kext EFI/OC/Kexts/CPUFriendDataProvider.kext "$EFI/OC/Kexts/"
cp EFI/OC/config.plist "$EFI/OC/config.plist"
for f in acpi/*.aml.b64; do
  base64 -d "$f" > "$EFI/OC/ACPI/$(basename "$f" .b64)"
done

# --- Verify every config reference exists ---------------------------------
python3 - "$EFI" <<'PY'
import plistlib, pathlib, sys
efi = pathlib.Path(sys.argv[1]); oc = efi / "OC"
c = plistlib.load(open(oc / "config.plist", "rb"))
missing = []
for a in c["ACPI"]["Add"]:
    if not (oc / "ACPI" / a["Path"]).exists(): missing.append(a["Path"])
for d in c["UEFI"]["Drivers"]:
    if not (oc / "Drivers" / d["Path"]).exists(): missing.append(d["Path"])
for t in c["Misc"]["Tools"]:
    if not (oc / "Tools" / t["Path"]).exists(): missing.append(t["Path"])
for k in c["Kernel"]["Add"]:
    p = oc / "Kexts" / k["BundlePath"]
    if not p.exists(): missing.append(k["BundlePath"]); continue
    if k.get("ExecutablePath") and not (p / k["ExecutablePath"]).exists():
        missing.append(k["BundlePath"] + "/" + k["ExecutablePath"])
    if k.get("PlistPath") and not (p / k["PlistPath"]).exists():
        missing.append(k["BundlePath"] + "/" + k["PlistPath"])
if missing:
    print("MISSING:", *missing, sep="\n"); sys.exit(1)
g = c["PlatformInfo"]["Generic"]
assert g["SystemSerialNumber"] == "GENERATE-YOUR-OWN", "serial not sanitized!"
print("config verified: all references exist, SMBIOS sanitized")
PY

ZIP="HP-EliteBook-1040-G7-Sonoma-AirDrop-EFI-v${VERSION}.zip"
(cd "$OUT" && zip -qr "../$ZIP" EFI)
shasum -a 256 "$ZIP" 2>/dev/null || sha256sum "$ZIP"
echo "BUILT $ZIP"
