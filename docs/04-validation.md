# 4. Validation

**Nothing was booted on a real device.** Building, or passing these tests, does not prove that it works.

## 4.1 What was tested

| # | Test | Result |
|---|---|---|
| 1 | SHA-1 and MD5 of the M105MUBSACWB1 firmware | ✅ match |
| 2 | M105M `dt.img`, kernel config and ramdisk against the M105G | ✅ identical |
| 3 | `samsung_bootimg.py` unpacks and repacks the stock boot image | ✅ identical DTBH. The header differs in 2 bytes (`second_addr`, unused), and the 528-byte trailer, possibly a signature, cannot be reproduced |
| 4 | LOS 22.2 kernel (Image + DTBs) with the patches | ✅ builds (GCC 4.9) |
| 5 | The 5 built DTBs against the stock ones | ✅ same content (ignoring `phandle`) |
| 6 | `patches/apply.sh` | ✅ applies, and a second run changes nothing |
| 7 | Makefiles expanded with GNU make and the real common tree | ✅ no missing file or duplicate destination |
| 8 | `extract-files.sh` with the real firmware | ✅ 20 files; only the 3 camera ones change dependencies |
| 9 | Symbols of the 7 `.so` blobs against real LOS 22.2 libraries | ✅ none unresolved |
| 10 | M105M audio against LOS 22.2 | ✅ with a caveat: 26 symbols come from libraries built from source; I checked the names in the code |
| 11 | The family's RIL against LOS 22.2 | ✅ symbols resolve. No longer used, see 32 |
| 12 | Vendor size: simulated in a 240 MiB ext4 | ✅ 18.9 MB free, only with the recovery patch |
| 13 | System size: measured in the a6lte build | ✅ ~2.10 GB of 2.57 GB |
| 14 | Overlay against the LOS 22.2 `framework-res.apk` | ✅ 14 resources, all exist |
| 15 | `init_m10lte.cpp`, XML, JSON, shell | ✅ syntax |
| 16 | Validator: SM-M105M, F and G stock images, each as its own model | ✅ accepts them |
| 17 | Validator: a6lte images, and SM-M105F images as SM-M105M or the other way around | ✅ rejects them |
| 18 | TWRP 12.1: `recoveryimage` | ✅ builds; 28.6 MB of 39.8 MB |
| 19 | TWRP: `dt.img` against the stock recovery's | ✅ byte-identical |
| 20 | TWRP: ramdisk unpacked and checked | ✅ fstab, init, adbd, MTP in the kernel, f2fs/ext4/exFAT tools present. Only `keystore_cli_v2`, not used here, has missing libraries |

Other models, on 2026-12-30:

| # | Test | Result |
|---|---|---|
| 21 | SHA-1 of the SM-M105F and both SM-M105G firmwares | ✅ match |
| 22 | SM-M105F kernel for LOS 22.2 (`exynos7870-m10ltedd_defconfig`) | ✅ builds |
| 23 | Its 5 DTBs against M105FDDS5CWA1 | ✅ same content (ignoring `phandle`) |
| 24 | Its configuration against the SM-M105M one | ✅ only the 2 expected options and the DTB list differ |
| 25 | `extract-files.sh` with the 4 firmwares | ✅ 42 shared files and 10 per variant, each equal to the one of its firmware except for the documented changes |
| 26 | Symbols of the SM-M105F sensors HAL against LOS 22.2 | ✅ none unresolved |
| 27 | `init_m10lte.cpp` run on a PC with fake properties and 9 bootloader versions | ✅ right model and fingerprint for M, F and G; warns on Y; error on others |
| 28 | Makefiles of the 4 products expanded with GNU make | ✅ right kernel and variant files for each, no missing file or duplicate destination, nothing from the common RIL or GNSS |
| 29 | `identify_firmware.py` with the 4 firmwares, a mix of two, and an a6lte image | ✅ right build, or refused |
| 30 | Framework overlay and power profile of the SM-M105F and SM-M105G against the SM-M105M | ✅ same values |
| 31 | SM-M105Y | ❌ nothing: no firmware |

Modem, GPS and ReSukiSU, on 2026-12-30:

| # | Test | Result |
|---|---|---|
| 32 | Libraries and symbols of the modem, GPS and sensors files of the 4 variants against LOS 22.2 | ✅ none unresolved (27 files each). Does not prove that they talk to the modem |
| 33 | Changes made to `libsec-ril*.so` | ✅ exactly 2 bytes of code, in the same function in the 8 files |
| 34 | Other files of the vendor image that needed the removed 64-bit RIL libraries | ✅ none |
| 35 | Installer check, with the script it generates and 6 bootloader versions | ✅ each build accepts only its model |
| 36 | `apply.sh` on fresh clones of the 4 projects | ✅ 9 patches apply; a second run changes nothing |
| 37 | Both kernels with ReSukiSU | ✅ build |
| 38 | The `exynos7870-m10lte` kernel with ReSukiSU in QEMU (`virt` machine), with a small test `init` | ✅ gets to `init`; ReSukiSU 35355 initialises, patches the kernel and answers its `ioctl`; `exec`, `stat` and `reboot` work; an app user ID does not see `su` |

Test 38 used a kernel with the QEMU serial port enabled, and skipped five drivers that need the hardware
(`exynos_set_debug_mem`, `exyswd_rng_init`, `mobicore_init`, `lpass_driver_rpm_begin` and
`exynos_iommu_dpm_move_to_first`). Granting root, modules, the manager app and SELinux were not tested. The SM-M105F
kernel was only compiled.

Build of `lineage_m10lte` on a server, on 2026-12-30. It is not complete yet:

| # | Test | Result |
|---|---|---|
| 39 | Soong analysis | ✅ passes, with the `secril_config_svc` rename |
| 40 | Android.mk parsing | ✅ passes, with the audio library fixes |
| 41 | `check_elf_file.py` of the build on the `sec_tfa` audio blobs without `LOCAL_ALLOW_UNDEFINED_SYMBOLS`, except the HAL and the two that need `libalsa7870`, and on the checked M10 blobs | ✅ pass, with vendor patch 0003 |
| 42 | `apply.sh` patches of `build/make`, both common trees and `KernelSU` on clean sources | ✅ apply |
| 43 | Compiling | ⏳ stopped at 41% in `tinyalsa/pcm.c`. That file builds with common patch 0002, the rest was not built yet |

## 4.2 What was NOT tested

- **A full LineageOS build.** See test 43. Compiler, SELinux (`neverallow`) or VINTF errors may show up.
- Everything that depends on the device: boot, display, touch, modem, camera, audio, Wi-Fi, power use.

Defects found by the tests and already fixed:

| Defect | Fix |
|---|---|
| The vendor did not fit the partition | `build/make` patch |
| LOS `libhwjpeg` lacks `ExynosJpegEncoder::setOutBuf(int,int,int)`: the camera would not load | the M105M `libhwjpeg` under another name |
| The open source camera HAL does not know the S5K5E9 | M105M HAL |
| The kernel did not build with `O=` | patch 0001 |
| The OTA generator stops if the vendor has no recovery copy, so `mka bacon` would fail at the end | second `build/make` patch |
| ReSukiSU did not build: the kernel has a backported `show_fdinfo` | patch for `KernelSU/` |
| `extract_utils.sh` kept using the first firmware, so the SM-M105F got the SM-M105M sensors HAL | its state is reset in `extract-files.sh` |
| TWRP: the kernel allowed the CPU at 343 MHz; stock stops at 546 | DTS patch |
| TWRP: the default `init.rc` replaced the USB IDs with Google's | IDs written on every mode switch |
| TWRP: `Can't read seed configuration` when merging the config | rule in `build/tasks/dt_image.mk` |

`samsung_bootimg.py` and `dt_image.mk` are in the
[TWRP repository](https://github.com/zanfss0/android_device_samsung_m10lte-recovery/tree/twrp-12.1).

## 4.3 Checking an image

`tools/validate_m10.py` only reads files; it never flashes anything.

```bash
python3 tools/validate_m10.py SM-M105F|SM-M105G|SM-M105M|SM-M105Y boot|recovery|system|vendor <raw image>
```

It checks the size against the PIT, header addresses, DTBH v2, chip/board IDs, coverage of every hardware
revision, the model and board in the device tree, and the codename. Any `FAIL` = **do not flash**.

**The validator cannot tell the SM-M105M from the SM-M105G**, because they describe the same hardware. For the
SM-M105Y it assumes that hardware too. A system or vendor image looks the same for every model.

To find out which build fits a stock firmware:

```bash
python3 tools/identify_firmware.py boot.img <folder that contains vendor/>
```

## 4.4 Checking the blobs after a full build

```bash
O=out/target/product/m10lte
python3 device/samsung/m10lte/tools/elfdeps.py \
  $O/vendor/lib/libexynoscamera*.so $O/vendor/lib/hw/camera.vendor.exynos7870.so \
  $O/vendor/lib/hw/{sensors.universal7870,audio.primary.exynos7870}.so \
  $O/vendor/bin/{cbd_m10lte,secril_config_svc,hw/rild_m10lte,hw/gpsd} \
  $O/vendor/lib/{libsec-ril,libsec-ril-dsds,libaudio-ril}.so $O/vendor/lib/hw/*gnss*.so \
  -d $O/vendor/lib -d $O/system/lib -d $O/system/lib/bootstrap \
  -d $O/apex/com.android.runtime/lib/bionic
```

## 4.5 On-device checklist

Only by your own explicit decision, knowing that unlocking **wipes everything and trips Knox**. Have the full
firmware and Odin ready to go back.

1. Check the model in *About phone*, and that you built the right product for it.
2. TWRP: test display, touch, ADB, MTP, microSD. Stop here if anything fails.
3. **Back up EFS, CPEFS, BOOT, RECOVERY, SYSTEM and VENDOR, and copy them to a PC.** EFS holds the IMEI.
4. LOS: first boot to the home screen. If it hangs, reboot to recovery and collect `/proc/last_kmsg` or
   `/sys/fs/pstore`.
5. Collect `adb logcat -b all`, `dmesg`, `adb shell lshal`, `adb shell dumpsys SurfaceFlinger`.
6. In this order: IMEI and a call on both SIMs, mobile data, Wi-Fi, Bluetooth, speaker and microphone,
   cameras, sensors, GPS, overnight suspend.
7. Only then work on SELinux: `adb shell getenforce` and `dmesg | grep avc`.
