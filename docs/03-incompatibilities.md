# 3. Incompatibilities and risks

Severity: 🔴 prevents use, 🟠 lost feature, 🟡 caution.

## Models

| | Problem | Handling |
|---|---|---|
| 🔴 | The SM-M105F has another board description and no grip sensor | Separate kernel, in `lineage_m10ltedd`. Do not flash the boot image of one build on the other |
| 🔴 | The device is always `m10lte`, so the usual check of the installer is not enough | `releasetools.py` adds a check of the bootloader version. It does not cover images flashed by hand |
| 🟠 | Each variant has its own modem library | Four builds, each with the files of its firmware |
| 🟠 | The SM-M105Y firmware could not be examined | Treated like the SM-M105G (**hypothesis**). Check with `tools/identify_firmware.py` |

## Partitions

| | Problem | Handling |
|---|---|---|
| 🔴 | VENDOR is 240 MiB. The a6lte vendor takes ~299 MB | The recovery copy is left out (`build/make` patch). 18.9 MB were left in the simulation |
| 🟡 | SYSTEM is 2.57 GB. The a6lte system takes ~2.10 GB | Fits with ~460 MB free. **Full GApps do not fit**; only a minimal package |
| 🟡 | If the vendor overflows | Untested options: an EROFS vendor (the kernel has the driver, but the DT must change) or the Repartitioner, which wipes everything |
| 🟡 | No dynamic partitions and no A/B | Supported by LOS as a legacy device |

## Kernel and init

| | Problem | Handling |
|---|---|---|
| 🔴 | Android 15 requires eBPF; the stock 3.18 does not have it | Community kernel with a backport + the `common-patches`. The stock kernel does **not** work |
| 🟡 | Kernel 3.18 has had no security fixes since 2023 | No solution. The Android patch level does not reflect the kernel's |
| 🟡 | ReSukiSU changes `exec`, `stat`, `faccessat` and `reboot` in the kernel, and the SELinux policy at boot | It can be left out, see [02-building.md](02-building.md#resukisu). If the ROM does not boot, try that first |
| 🟡 | `fsmgr_flags = "wait,verify"` in the DT | Same as the a6lte |
| 🟡 | The stock ODM is mounted at `/odm` with Samsung apps | Same as the a6lte. Its `init.rc` only mounts the OMR partition and calls Samsung services that do not exist in LOS; it should not prevent booting (**hypothesis**) |

## HALs, Binder and VNDK

| | Problem | Handling |
|---|---|---|
| 🟡 | The stock vendor is 32-bit; LOS uses 64-bit | Rebuilt HALs or 64-bit blobs from the family |
| 🟡 | Old HIDL HALs (keymaster 3.0, radio 1.4, camera 2.x) | Level 5 manifest and the common tree's own matrix |
| 🟡 | The inherited manifest declares `tetheroffload` with no implementation | Kept as in the a6lte build. Investigate it if tethering hangs |
| 🟡 | Software gatekeeper and keymaster | Keys have no hardware protection |

## Features

| | Area | Status |
|---|---|---|
| 🔴/🟠 | **Modem** | Stock 32-bit files of each model, see below. **Never tested on a phone.** This is the biggest functional risk |
| 🟠 | VoLTE / VoWiFi | Samsung's IMS does not exist in AOSP. **Do not expect it to work.** Calls depend on 2G/3G, which some carriers are shutting down |
| 🟠 | Camera | M105M HAL with replaced dependencies. The symbols resolve; that it works is not proven |
| 🟠 | Ultrawide camera | The stock device tree declares it with camera ID 52, not a consecutive number. Its driver config and tuning file are included, but AOSP camera apps may not list it (**hypothesis**) |
| 🟠 | FM radio | Published specifications list it. Not included in this tree |
| 🟠 | Single SIM | The device is always treated as dual SIM. The kernel does not report the count |
| 🟡 | GPU | Mali r28 driver from the family, against the stock r29 |
| 🟡 | Audio | M105M HAL. `libaudior7870` and `libalsa7870` are rebuilt from source |
| 🟡 | GPS | Stock files of each model, see below. Never tested on a phone |
| 🟡 | aptX | `libaptX_encoder` is in the modem files of the common tree, which are not used. Bluetooth audio falls back to other codecs |
| 🟡 | Bluetooth | SCO over I2S follows the A6 (**hypothesis**). Affects voice on Bluetooth headsets |
| 🟠 | Netflix HD, banking apps, Google Pay | Probably Widevine L3, and an unlocked bootloader (**hypothesis**) |

## Modem and GPS

The modem and GPS files are the ones of each stock firmware, not the ones of the common tree. What had to be adapted:

| Problem | Solution |
|---|---|
| The common tree installs a `rild` and `cbd` with the same names | The M10 ones are `rild_m10lte` and `cbd_m10lte`. `init.m10lte.radio.rc` replaces the services with `override` |
| The stock files are 32-bit, the common RIL is 64-bit | They run as 32-bit processes. They talk to Android through HIDL, which does not depend on it |
| Seven symbols are missing in LineageOS | `libcutils_shim_vendor.so` has them, or a library of the same firmware |
| `libril.so` has the name of the LineageOS one | Renamed to `libril-samsung.so`, as in the common tree |
| `libsec-ril*.so` passes a bad pointer to `libril` when Android asks for the SMS centre number (**hypothesis**: the common tree has this fix for the 64-bit file of the J7 Duo, and the code is the same) | One instruction is changed: `mov r3, r8` to `movs r3, #0` |
| `gps.cfg` asks for an old hash in assisted GPS | `Agnss_ShaVariant=256`, as in the common tree |
| `hardware/samsung` builds a `secril_config_svc` from source, and Soong stops with "found in multiple namespaces" | The module of the M10 file has the suffix `_m10lte`. The installed name does not change |
| The common tree always builds `libaudio-ril` and `libvndsecril-client` of the J7 Duo | Patch in `patches/vendor_samsung_universal7870-common` |

The `libril` of the M10 offers the same HAL versions as the one of the J7 Duo, so the HAL manifest did not change.

## SELinux

The stock kernel gets `androidboot.selinux=permissive` in the header. The policy comes from the common tree,
plus the local rules in `sepolicy/`. A round of collecting `avc: denied` on the device is still needed.

## Boot, AVB and Knox

- Unlocking the bootloader **wipes the data** and permanently trips Knox (0x1).
- The boot image is header v0 + Samsung DTBH. A plain `mkbootimg` makes an image that does not boot.
- One UI's `/data` uses FDE: it must be formatted when changing ROMs. On LOS, **`/data` is not encrypted**.
