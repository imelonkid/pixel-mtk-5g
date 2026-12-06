# Stock `init_boot.img` Archive

Unmodified stock `init_boot.img` files extracted directly from official Google Pixel factory images (15+ GB), archived here so users do not have to download the full factory archive just to extract an 8 MB `init_boot.img`.

> **WARNING — Read Before Flashing**
> 1. **Exact Device & Build Match Required**: Your phone's codename (`adb shell getprop ro.product.device`) AND Build Number (`Settings → About phone → Build number`) **MUST match character-for-character**. Flashing a mismatched `init_boot.img` will cause a bootloop.
> 2. **Unpatched Stock Images Only**: Every file here is 100% stock and unmodified. Patch it yourself with official **Magisk / KernelSU / APatch**, and keep the original stock `init_boot.img` for emergency recovery (`fastboot flash init_boot init_boot.img`).
> 3. **Verify SHA-256**: Always verify the downloaded file's SHA-256 against the table below before patching or flashing.

## Available Stock Images

| Device | Codename | Android / Build ID | Source Factory Image | Size | SHA-256 (`init_boot.img`) | File |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Google Pixel 11 Pro | `grizzly` | Android 17 · `CD1A.261005.003` (Oct 2026, Global) | `grizzly-cd1a.261005.003-factory-7c6dad8a.zip` (15.36 GB) | 8,388,608 bytes (8.0 MiB) | `1dcb0bc0b4c9940e4505b2529d735cf6eb3d82f03ec3a0ca6ee572005f7fdc87` | [init_boot.img](grizzly/CD1A.261005.003/init_boot.img) |

> **Note on variants**: `CD1A.261005.003` is the **Global** October 2026 build. Do **NOT** use it on carrier-specific builds with suffixes (e.g. `.B1` SoftBank) or other Pixel 11 models (`cubs`, `kodiak`, `yogi`).
