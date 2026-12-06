<div align="center">

# pixel-mtk-5g

**A clean, minimal Magisk / KernelSU / APatch module to unlock 5G (SA+NSA) & VoLTE on MediaTek-based Google Pixel 11+ devices.**

[![Status](https://img.shields.io/badge/Status-Verified%20on%20Pixel%2011%20Pro-4ade80?style=flat-square)](#roadmap)
[![Devices](https://img.shields.io/badge/Pixel-11%20Series%20(MediaTek)-4285F4?style=flat-square&logo=google&logoColor=white)](#supported-devices)
[![Android](https://img.shields.io/badge/Android-17%2B-3DDC84?style=flat-square&logo=android&logoColor=white)](#supported-devices)
[![Root](https://img.shields.io/badge/Root-Magisk%20%7C%20KernelSU%20%7C%20APatch-00AF9C?style=flat-square)](#installation)
[![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)

**English** | [简体中文](README_zh.md)

</div>

---

## Why This Project?

### The Pixel 11 Modem Transition (Samsung Exynos → MediaTek)

From Pixel 6 through Pixel 10, Google paired its Tensor SoCs with Samsung Exynos/Shannon modems. Starting with the **Google Pixel 11 series (Tensor G6)**, Google transitioned to a **MediaTek modem platform (M90 / T900)** — visible directly in radio logs as `RfxMainThread`, `RtmNwController`, and `mipc_lib`.

In regions where Google does not officially whitelist local carriers (such as Mainland China: China Mobile, China Unicom, China Telecom, China Broadnet), Pixel phones still ship with `carrier_volte_available_bool = false` and 5G disabled out of the box.

### Problems with Legacy 5G/VoLTE Modules on Pixel 11

Many existing all-in-one 5G/VoLTE modules were built for older Qualcomm or Samsung Exynos Pixel generations and bundle aggressive global overrides that cause side effects on MediaTek-based Pixel 11 devices:

| Issue Observed on Pixel 11 (Android 17) | Root Cause in Legacy Modules |
| :--- | :--- |
| **SMS fails to send on 5G SA** | Legacy Qualcomm/Samsung `system.prop` overrides (e.g. `persist.vendor.radio.*`) combined with `gsm.sim.operator.iso-country = us,us` region spoofing interfere with MediaTek's SMS-over-IMS / routing path. |
| **Incoming call compatibility issues** | Force-enabling `vonr_enabled_bool = true` (VoNR) and `carrier_wfc_ims_available_bool = true` (VoWiFi) on carrier towers that do not cleanly support them. |
| **Signal drop & 60s+ data stall when swapping SIMs** | Workaround of disabling legacy modules after first injection leaves any *newly inserted* SIM card unpatched (Android stores a separate `carrierconfig-*.xml` per SIM), causing incoming calls to fail CSFB fallback and drop signal. |

### What `pixel-mtk-5g` Solves

Real-device testing on **Pixel 11 Pro (`grizzly`, Android 17)** confirmed that **standard AOSP `CarrierConfig` XML injection alone** is sufficient to unlock full **5G (SA+NSA) + VoLTE + SMS + Calls** on MediaTek modems — without touching a single legacy baseband property.

`pixel-mtk-5g` follows a **minimal, zero-side-effect** design:

- **Zero `system.prop` pollution**: No legacy Qualcomm/Exynos `persist.vendor.radio.*` properties.
- **Zero country/region spoofing**: Never alters `gsm.operator.iso-country` or `gsm.sim.operator.iso-country` to `us`.
- **Zero binaries**: 100% auditable, lightweight POSIX shell scripts.
- **Idempotent per-SIM injection**: Automatically detects and patches newly inserted SIM cards in `/data/user_de/0/com.android.phone/files/carrierconfig-*.xml`, and only restarts `com.android.phone` when a new unpatched file is modified (no unnecessary signal drop on every reboot).
- **Conservative defaults**: Enables **5G (SA+NSA)** and **VoLTE** cleanly; leaves **VoWiFi** and **VoNR** off by default to avoid domestic carrier compatibility pitfalls.
- **Clean uninstall**: `uninstall.sh` removes only this module's injected XML block and restores file ownership and SELinux context.

---

## Comparison

| Feature | Legacy All-in-One Modules | `pixel-mtk-5g` |
| :--- | :---: | :---: |
| Standard AOSP `CarrierConfig` 5G (SA+NSA) + VoLTE | Yes | Yes |
| Legacy Qualcomm/Samsung `system.prop` overrides | Yes (can break 5G SMS on MTK) | **None** |
| Region spoofing (`gsm.*.iso-country = us,us`) | Yes | **None** |
| Auto-patch newly swapped SIM cards | Yes (when enabled) | **Yes (idempotent)** |
| Safe defaults for China carriers (VoWiFi/VoNR off by default) | Force-enabled | **Off by default** |
| 100% pure Shell, zero binaries | Varies | **Yes** |

---

## Supported Devices

Designed specifically for **MediaTek-based Google Pixel 11 series** (and future MediaTek Pixel generations):

- Pixel 11 (`cubs`)
- Pixel 11 Pro (`grizzly`) — *primary test device (Android 17)*
- Pixel 11 Pro XL (`kodiak`)
- Pixel 11 Pro Fold (`yogi`)

**Tested Carriers**: China Mobile (`46000`/`46002`/`46007`), China Unicom (`46001`/`46006`/`46009`), China Telecom (`46003`/`46005`/`46011`), China Broadnet (`46015`).

---

## Planned Architecture

```text
pixel-mtk-5g/
├── module.prop        # Module metadata
├── customize.sh       # Device & conflicting-module check
├── service.sh         # Idempotent per-SIM CarrierConfig XML injector (pure shell)
└── uninstall.sh       # Clean removal of injected XML blocks + restorecon
```

### Minimal Injected `CarrierConfig` Keys

```xml
<!--PIXEL_MTK_5G_START:V2-->
<boolean name="carrier_volte_available_bool" value="true" />
<boolean name="editable_enhanced_4g_lte_bool" value="true" />
<boolean name="hide_enhanced_4g_lte_bool" value="false" />
<boolean name="carrier_supports_ss_over_ut_bool" value="true" />
<int-array name="carrier_nr_availabilities_int_array" num="2">
  <item value="1" /><item value="2" />
</int-array>
<!--PIXEL_MTK_5G_END-->
```

---

## Roadmap

- [x] Real-device verification on Pixel 11 Pro (`grizzly`, Android 17) with China Unicom & China Mobile
- [x] Root-cause analysis of MediaTek modem 5G SMS & per-SIM `carrierconfig-*.xml` behavior
- [x] Implement `service.sh`, `customize.sh`, `uninstall.sh`, `module.prop`, and `build.sh`
- [x] Real-device verification — **China Mobile** on Pixel 11 Pro (`grizzly`, Android 17): 5G SA + VoLTE incoming/outgoing calls + 5G SMS send/receive all passed
- [x] Real-device verification — **China Unicom** on Pixel 11 Pro (`grizzly`, Android 17): first-boot auto-patching + `com.android.imsstack` reload + 5G SA + VoLTE incoming/outgoing calls + bidirectional SMS all passed
- [ ] Publish first `v1.0.0` release zip

---

## Installation

1. Download `pixel-mtk-5g-vX.Y.Z.zip` from [GitHub Releases](../../releases) (automatically built & published via GitHub Actions on every `v*` tag).
2. Flash via **Magisk** / **KernelSU** / **APatch** → Modules → Install from storage.
3. Reboot your device and enable **4G Calling / VoLTE** and **5G** under *Settings → Network & internet → SIMs*.

---

## Stock `init_boot.img` Archive (Save 15 GB Download)

Pixel 11 factory images exceed **15 GB**. To save you from downloading the entire factory ROM just to extract an 8 MB `init_boot.img`, unmodified stock `init_boot.img` backups are archived under [`stock-images/`](stock-images/README.md):

| Device | Codename | Build ID | Source Factory Image | SHA-256 | Download |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Pixel 11 Pro | `grizzly` | `CD1A.261005.003` (Android 17, Oct 2026 Global) | `grizzly-cd1a.261005.003-factory-7c6dad8a.zip` | `1dcb0bc0b4c9940e4505b2529d735cf6eb3d82f03ec3a0ca6ee572005f7fdc87` | [init_boot.img](stock-images/grizzly/CD1A.261005.003/init_boot.img) |

> **Important Warnings**
> - **Exact match only**: Verify your phone via `adb shell getprop ro.product.device && adb shell getprop ro.build.id`. Do **NOT** flash this on Pixel 11 (`cubs`), Pro XL (`kodiak`), Fold (`yogi`), or carrier builds with suffixes (e.g. `.B1`). Mismatched `init_boot.img` causes bootloops.
> - **Unpatched stock file**: Patch it yourself with official Magisk / KernelSU / APatch, and keep the original stock file for `fastboot flash init_boot init_boot.img` recovery.
> - **Never relock bootloader while rooted**: Relocking with a patched `init_boot` will brick the device.

---

## Acknowledgements

Special thanks to the open-source Pixel community whose work directly inspired and enabled this project:

- [**nmk0718/Pixel_Enable_5G**](https://github.com/nmk0718/Pixel_Enable_5G) — Huge thanks for pioneering Pixel 11 (`grizzly`/`kodiak`/`yogi`) support, clean `carrierconfig-*.xml` atomic injection, and thorough uninstall cleanup logic. Our real-device debugging on Pixel 11 Pro was built directly on top of insights from this project.
- [**cxOrz/pixel_ims_module**](https://github.com/cxOrz/pixel_ims_module) — For the original `carrierconfig-*.xml` XML injection approach.
- [**vvb2060/Ims**](https://github.com/vvb2060/Ims) — For foundational research into AOSP `CarrierConfig` overrides on Pixel devices.

---

## License

Released under the [MIT License](LICENSE).
