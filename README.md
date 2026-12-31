# LineageOS 22.2 for the Samsung Galaxy M10

Device tree to build LineageOS 22.2 (Android 15) for the **Samsung Galaxy M10**, codename **`m10lte`**.

| Model | Build | Support |
|---|---|---|
| SM-M105M, SM-M105M/DS | `lineage_m10lte` | Checked against the stock firmware |
| SM-M105G, SM-M105G/DS | `lineage_m10ltedx` | Checked against the stock firmware |
| SM-M105G/DS sold in Russia (`M105GPU…`) | `lineage_m10lteser` | Checked against the stock firmware |
| SM-M105F, SM-M105F/DS | `lineage_m10ltedd` | Checked against the stock firmware |
| SM-M105Y, SM-M105Y/DS | `lineage_m10ltedx` | **Assumed.** Its firmware could not be downloaded: [check yours first](#sm-m105y) |

> ⚠️ **Work in progress. Never booted on a device, and the full ROM was never built.**
> The parts were checked one by one against the stock firmware and a published LineageOS 22.2 build for
> the Galaxy A6. There is no ROM to download here. See [docs/04-validation.md](docs/04-validation.md).

**Contents:** [Specifications](#device-specifications) · [Status](#status) ·
[Supported models](#supported-models) ·
[Root](#root-resukisu--bakasu) · [Usage](#usage) ·
[Risks](#main-known-risks) · [Documentation](#documentation) · [Licence](#origin-and-licence)

## Device specifications

**Src** tells where each value comes from: **F** = read from the stock firmware or its kernel,
**P** = published specifications [1][2], not checked by me on a device.

### General

| Feature | Specification | Src |
|---|---|---|
| Codename | `m10lte` on every model | F |
| Announced | 28 January 2019 (India) [1] | P |
| Dimensions / weight | 155.6 × 75.6 × 7.7 mm / 163 g | P |
| Launch Android version | 8.1 Oreo | F, P |
| Last stock Android version | 10 (One UI) | F |

### Hardware

| Feature | Specification | Src |
|---|---|---|
| Chipset | Samsung Exynos 7870 (14 nm) | F, P |
| CPU | 8 × Arm Cortex-A53, up to 1.6 GHz | F, P |
| GPU | Arm Mali-T830 MP1 | P |
| RAM / storage | 2 GB / 16 GB or 3 GB / 32 GB, eMMC, depending on the model | P |
| microSD | Dedicated slot. 512 GB [1] or 1 TB [2] maximum: the sources disagree | P |
| Display | 6.22", 720 × 1520 (19:9), 60 Hz, LCD, waterdrop notch | F (resolution, rate), P |
| Density | 320 dpi | F |
| Battery | 3400 mAh typical, not removable | F, P |
| Charging / port | 5 W, micro USB 2.0 with OTG | P |
| Audio | Codec COD3026, speaker amplifier TFA9896, 3.5 mm jack | F, P (jack) |
| Sensors | Accelerometer, proximity, and grip except on the SM-M105F | F |
| Not present | Fingerprint reader, NFC, gyroscope, compass, light sensor | F |

### Cameras

| Camera | Specification | Src |
|---|---|---|
| Rear, main | 13 MP, f/1.9, autofocus, LED flash. Sensor S5K3L2 | F (sensor), P |
| Rear, ultrawide | 5 MP, f/2.2, 120°. Sensor S5K5E9 | F (sensor), P |
| Front | 5 MP, f/2.0. Sensor S5K5E9 | F (sensor), P |
| Video | Up to 1080p at 30 fps | P |

### Connectivity

| Feature | Specification | Src |
|---|---|---|
| SIM | Dual nano-SIM on the /DS models | P |
| 2G | GSM 850 / 900 / 1800 / 1900 | P |
| 3G and 4G | Depend on the model, see below | P |
| Wi-Fi | 802.11 b/g/n, 2.4 GHz only (BCM43436) | F, P |
| Bluetooth | 4.2 | P |
| Location | GPS, GLONASS, BeiDou | P |
| FM radio | Yes on the stock ROM. Not included in this tree | P |

### Model differences

| | SM-M105M/DS | SM-M105F/DS | SM-M105G/DS | SM-M105Y/DS | Src |
|---|---|---|---|---|---|
| Main markets | Latin America, Brazil | India, Pakistan | Middle East, Africa, South East Asia, Russia | Philippines | P |
| RAM / storage | 2/16, 3/32 GB | 2/16, 3/32 GB | 2/16 GB | 2/16 GB | P |
| 3G (UMTS) | 850, 900, 1700, 1900, 2100 | 850, 900, 2100 | 850, 900, 2100 | 850, 900, 1900, 2100 | P |
| LTE FDD bands | 1, 2, 3, 4, 5, 7, 8, 12, 17, 28 | 1, 3, 5, 8, 20 | 1, 3, 5, 7, 8, 20 | 1, 3, 5, 7, 8, 28 | P |
| LTE TDD bands | None listed | 38, 40, 41 | 38, 40, 41 | 38, 40, 41 | P |
| Grip sensor | Yes | **No** | Yes | Unknown | F |

### Partitions that limit the ROM

| Partition | Size | Effect |
|---|---|---|
| SYSTEM | 2.57 GB | ~460 MB free without Google apps, so only a minimal package fits |
| VENDOR | 240 MiB | Tight: about 19 MB free in the simulation |
| BOOT / RECOVERY | 32 MiB / 38 MiB | Enough |

These sizes are the same on the SM-M105M, SM-M105F and SM-M105G. There are no dynamic partitions and no A/B
slots.

Sources: [1] [Samsung Newsroom India](https://news.samsung.com/in/samsung-india-launches-galaxy-m-smartphones-inspired-by-millennials);
[2] Mais Celular: [M105M](https://www.maiscelular.com.br/fichas-tecnicas/samsung/galaxy-m10/sm-m105mds-32gb/),
[M105F](https://www.maiscelular.com.br/fichas-tecnicas/samsung/galaxy-m10/sm-m105fds-32gb/),
[M105G](https://www.maiscelular.com.br/fichas-tecnicas/samsung/galaxy-m10/sm-m105gds/),
[M105Y](https://www.maiscelular.com.br/fichas-tecnicas/samsung/galaxy-m10/sm-m105yds/).

## Status

Nothing has been tested on hardware, so **no feature is claimed to work**.

| Part | What was checked | What is missing |
|---|---|---|
| Kernel (3.18.140, arm64) | Both kernels compile with ReSukiSU. Their device trees match the stock ones | Booting on a phone |
| Device and vendor trees | Makefiles, overlays and blob libraries checked against LineageOS 22.2 | A full build (~300 GB of disk) |
| Partition sizes | Measured or simulated | Real images |
| Calls, mobile data, GPS | The stock files of each model. Library symbols resolve | A test with a real modem |
| Cameras | Library symbols resolve | Everything else, including access to the ultrawide |
| Display, touch, audio, Wi-Fi, Bluetooth | Configured from the firmware or the common tree | Testing on a device |

## What is in this repository

A device tree tells the Android build system what a phone looks like: its partitions, drivers, features and
settings. It is source code, **not a ROM you can flash**. Three more pieces are needed:

| Piece | Where it comes from |
|---|---|
| Code shared by Exynos 7870 devices, and the kernel | Downloaded by [`manifests/m10lte.xml`](manifests/m10lte.xml) |
| Vendor files (proprietary) | You extract them from the firmware with `extract-files.sh` |
| TWRP recovery | [Separate repository](https://github.com/zanfss0/android_device_samsung_m10lte-recovery/tree/twrp-12.1) |

Main files:

| Path | Purpose |
|---|---|
| `BoardConfig.mk` | Partition sizes, kernel, Wi-Fi, camera and audio options |
| `device.mk`, `lineage_*.mk` | Packages, features and product identity |
| `proprietary-files*.txt` | List of files taken from the firmware |
| `configs/`, `overlay/`, `rootdir/`, `sepolicy/` | HAL manifest, framework settings, init scripts, SELinux rules |
| `patches/` | Required changes to other projects |

## Supported models

One device tree covers them all, with one build per firmware variant. Each build has the modem (RIL), GPS and
sensors files of **its own** stock firmware. There are two kernels: one for the SM-M105F and one for the others.

The installer reads the bootloader version and **refuses the build of another model**. The images inside it have no
such protection if you flash them by hand.

| Compared with the SM-M105M | SM-M105G | SM-M105F |
|---|---|---|
| Hardware description (`dt.img`) | Identical | **Different:** no grip sensor |
| Kernel configuration | Identical | Two options differ |
| 42 shared vendor files of this tree | Identical | Identical |
| Sensors HAL | Identical | **Different** |
| Modem library (`libsec-ril`) | **Different**, also between its two builds | **Different** |
| `gpsd` and GPS HAL | **Different** | **Different** (same as the SM-M105G) |
| BOOT, RECOVERY, SYSTEM, VENDOR sizes | Identical | Identical |

### Modem and GPS

The common tree of the Exynos 7870 family uses the modem files of the Galaxy J7 Duo (SM-J720F), and GPS files that are
in the Galaxy A6 firmware. This tree does **not** use them. It takes from the M10 firmware:

| Part | Files |
|---|---|
| Modem | `cbd` (starts the modem), `rild`, `libsec-ril.so`, `libsec-ril-dsds.so`, `libril` and the libraries they need |
| GPS | `gpsd`, both GNSS HAL implementations, the GNSS service and its configuration |
| Sensors | `sensors.universal7870.so` |

Three changes are made to them: library names (`DT_NEEDED`), one instruction in the modem library, which may crash
when Android asks for the SMS centre number, and one option in `gps.cfg`. See
[docs/03-incompatibilities.md](docs/03-incompatibilities.md#modem-and-gps).

### SM-M105F

It needs its own build. The bootloader chooses the hardware description by board revision, and the SM-M105F
uses the same revision numbers as the others for a different board. **Do not flash the boot image of
another build on an SM-M105F, or the other way around.**

### SM-M105Y

Samsung released `M105YDXSACWA1` for it, but I found no copy that could be downloaded and examined. This tree
assumes that it is like the SM-M105G, which is **not confirmed**. If you have that firmware, check it:

```bash
python3 tools/identify_firmware.py boot.img <folder that contains vendor/>
```

If the result is not `use lineage_...`, the modem or GPS files of your firmware are different from all the examined
ones. Please open an issue with the output of the tool.

### Firmware examined

| Model | Build | Market | Notes |
|---|---|---|---|
| SM-M105M | `M105MUBSACWB1` | Latin America | A newer `M105MUBUACWC2` exists for Mexico; not examined |
| SM-M105F | `M105FDDS5CWA1` | India and neighbours | Latest |
| SM-M105G | `M105GDXSACWA1` | Asia, Middle East, Africa | Latest |
| SM-M105G | `M105GPUSACVJ1` | Russia | Latest for that market |

Links and checksums are in [docs/01-technical-report.md](docs/01-technical-report.md).

## Root (ReSukiSU / BakaSU)

Both kernels have [ReSukiSU](https://github.com/Baka-SU/BakaSU) built in. It is a fork of KernelSU that supports
kernels as old as this one, and its authors renamed it to **BakaSU**. The recovery is not affected.

| | |
|---|---|
| Version | commit `177b0144` (after v1.0.0-13), downloaded by `manifests/m10lte.xml` |
| Hooks | Manual hooks, in [`patches/kernel_samsung_exynos7870/0005`](patches/kernel_samsung_exynos7870/0005-Integrate-ReSukiSU.patch) |
| Licence | GPL-2.0 for the kernel part |
| Checked | It compiles in both kernels. The SM-M105M / SM-M105G kernel was started in QEMU, an emulator without the phone hardware: ReSukiSU initialised and answered, and an app without permission could not see `su` |
| Limits of that test | Five drivers that need Samsung hardware were skipped, and SELinux had no policy loaded |
| Not checked | Root, modules and the manager app on a phone |

- Root is off for every app until you allow it in the manager app, from the
  [releases of the project](https://github.com/Baka-SU/BakaSU/releases). The app is not included in the ROM.
- Do not use it together with Magisk or APatch.
- Banking apps and others may refuse to run.
- **To build without it:** remove `CONFIG_KSU=y` and `CONFIG_KSU_MANUAL_HOOK=y` from the two
  `arch/arm64/configs/exynos7870-m10lte*_defconfig` files of the kernel.

## Usage

You need Ubuntu, about 300 GB of free disk and 32 GB of RAM. The complete steps are in
[docs/02-building.md](docs/02-building.md).

1. `repo init -u https://github.com/LineageOS/android.git -b lineage-22.2 --git-lfs`
2. Clone this tree:
   `git clone -b lineage-22.2 https://github.com/zanfss0/android_device_samsung_m10lte device/samsung/m10lte`
3. Copy `manifests/m10lte.xml` to `.repo/local_manifests/` and run `repo sync`.
4. Run `device/samsung/m10lte/patches/apply.sh` from the Android root. **Required.**
5. Generate the vendor tree: in `device/samsung/m10lte`, run
   `./extract-files.sh <folder> [<folder> ...]`. Each folder must contain the `vendor/` of one firmware. The script
   recognises the model. You only need the firmware of the model that you build.
6. `source build/envsetup.sh`, then:
   `lunch lineage_<variant>-bp1a-userdebug && mka installclean && mka bacon`, with the build of your model:
   `m10lte`, `m10ltedd`, `m10ltedx` or `m10lteser`.

## Patches to other projects

| Project | Why |
|---|---|
| `build/make` 0001 | LineageOS puts a copy of the recovery (~33 MB) in the vendor image. With it, the image does not fit the 240 MiB partition |
| `build/make` 0002 | The OTA generator stops if that copy is missing |
| `device/samsung/universal7870-common` 0001 | Its `Android.mk` only builds for a list of devices, and `m10lte` was not in it. Without the patch the audio libraries, init scripts, sensors service and shims do not exist |
| `device/samsung/universal7870-common` 0002 | The compiler of Android 15 refuses two signed one-bit fields in the `tinyalsa` copy |
| `vendor/samsung/universal7870-common` 0001 | It always builds two modem libraries of the J7 Duo, even if the device has its own |
| `vendor/samsung/universal7870-common` 0002 | The audio HAL depends on `libaudioroute_sec_helper`, which no project defines and the file does not use |
| `vendor/samsung/universal7870-common` 0003 | `lib_SoundAlive_SRC384_ver320` does not declare `libc++`, and the build refuses it |
| `kernel` 0001 | The touch firmware (`.ihex`) does not build with `O=`, which the Android build uses |
| `kernel` 0002 | The original M10 defconfig builds no M10 DTB and has no eBPF |
| `kernel` 0003 | Restores the stock minimum CPU frequency (546 MHz) |
| `kernel` 0004 | Adds the hardware description and the configuration of the SM-M105F |
| `kernel` 0005 | Adds ReSukiSU: hooks and options |
| `kernel/KernelSU` | ReSukiSU does not build on this kernel, which has a newer `show_fdinfo` than its version number says |

## Main known risks

- **Modem:** the stock 32-bit files run on LineageOS only in theory. All their symbols resolve, but no call was made.
- **VoLTE** is not expected to work.
- Every device is treated as **dual SIM**, so single-SIM units may misbehave.
- `/data` is **not encrypted**.
- Unlocking the bootloader wipes the device and permanently trips Knox.

## Documentation

| File | Contents |
|---|---|
| [docs/01-technical-report.md](docs/01-technical-report.md) | Firmware, hardware, repositories and licences |
| [docs/02-building.md](docs/02-building.md) | Build guide |
| [docs/03-incompatibilities.md](docs/03-incompatibilities.md) | Known problems and risks |
| [docs/04-validation.md](docs/04-validation.md) | Tests done, what is missing, on-device checklist |

## Tools

| File | Use |
|---|---|
| `tools/validate_m10.py` | Checks offline whether an image has the right format, size and hardware IDs for a model. It never flashes anything, and it cannot tell the SM-M105M from the SM-M105G |
| `tools/identify_firmware.py` | Tells which build fits a stock firmware |
| `tools/elfdeps.py` | Finds missing libraries and symbols of vendor blobs |

## Origin and licence

Based on
[`android_device_samsung_a6lte`](https://github.com/samsungexynos7870/android_device_samsung_a6lte)
(Apache-2.0; `init/` is BSD-3-Clause), with the values of the stock M10 firmware. The Wi-Fi `.conf`
files come from the firmware. The kernel patches and
ReSukiSU (kernel part) are GPL-2.0.

## AI disclosure

This repository was created with AI assistance: **Anthropic Claude Opus 5.6**, through
[Claude Code](https://claude.com/claude-code). It has not been tested on a device. Review it
before you use it.
