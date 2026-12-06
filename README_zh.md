<div align="center">

# pixel-mtk-5g

**专为联发科基带新款 Google Pixel 11+ 打造的纯净、极简 5G（SA+NSA）与 VoLTE 解锁模块（支持 Magisk / KernelSU / APatch）。**

[![状态](https://img.shields.io/badge/Status-Pixel%2011%20Pro%20实测通过-4ade80?style=flat-square)](#开发路线图)
[![机型](https://img.shields.io/badge/Pixel-11%20系列%20(MediaTek)-4285F4?style=flat-square&logo=google&logoColor=white)](#支持机型)
[![系统](https://img.shields.io/badge/Android-17%2B-3DDC84?style=flat-square&logo=android&logoColor=white)](#支持机型)
[![Root](https://img.shields.io/badge/Root-Magisk%20%7C%20KernelSU%20%7C%20APatch-00AF9C?style=flat-square)](#安装方式)
[![协议](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)

[English](README.md) | **简体中文**

</div>

---

## 项目背景

### Pixel 11 的关键硬件变化：三星基带 → 联发科（MediaTek）基带

从 Pixel 6 到 Pixel 10，Google 一直为 Tensor 芯片搭配三星 Exynos/Shannon 基带。而从 **Google Pixel 11 系列（Tensor G6）** 起，Google 正式切换到了 **联发科（MediaTek M90 / T900）基带平台**（可在实时基带日志中直接看到 `RfxMainThread`、`RtmNwController`、`mipc_lib`）。

在中国大陆等 Google 未官方放行的地区，Pixel 11 出厂依然默认关闭国内运营商的 5G 与 VoLTE（`carrier_volte_available_bool = false`），导致无 5G、来电被迫回落已退网的 2G/3G 而漏接断网。

### 传统 5G/VoLTE 模块在 Pixel 11 上遇到的问题

社区现有的很多“大而全”模块最初面向旧款高通或三星 Exynos 基带设计，附带了大量全局底层属性和地区伪装，在 Pixel 11 的联发科基带上实测会引发明显副作用：

| Pixel 11（Android 17）实测现象 | 传统模块中的根因 |
| :--- | :--- |
| **5G SA 下短信发不出去** | 传统 `system.prop` 中写入的高通/三星基带属性（如 `persist.vendor.radio.*`）以及 `gsm.sim.operator.iso-country = us,us` 地区伪装，会干扰联发科基带的 5G 短信通路。 |
| **部分基站下通话/路由兼容异常** | 强制开启国内运营商不支持的 `VoWiFi`（`carrier_wfc_ims_available_bool`）以及部分基站兼容性不佳的 `VoNR`（`vonr_enabled_bool`）。 |
| **换插新 SIM 卡来电掉网、60 秒+才恢复 5G** | 若为规避短信问题而在首次注入后关闭旧模块，之后换插**新的 SIM 卡**（Android 为每张卡独立生成 `carrierconfig-*.xml`）时不会自动注入 VoLTE，导致来电触发 CSFB 回落彻底断网。 |

### `pixel-mtk-5g` 解决什么问题？

在 **Pixel 11 Pro（`grizzly`，Android 17）** 上的多轮真机与基带日志实测证实：**在联发科基带上，仅靠标准 AOSP 的 `CarrierConfig` XML 注入，就足以让联通、移动等国内卡同时实现 5G（SA+NSA）+ VoLTE 高清通话 + 正常收发短信**，完全不需要任何旧基带属性或地区伪装。

本项目坚持 **「极简、纯净、零副作用」** 原则：

- **零 `system.prop` 污染**：不写入任何面向旧高通/三星基带的 `persist.vendor.radio.*` 属性。
- **零国家码伪装**：绝不修改 `gsm.operator.iso-country` / `gsm.sim.operator.iso-country` 为 `us`。
- **零黑盒二进制**：100% 可逐行审计的纯 POSIX Shell 脚本。
- **按卡幂等自动注入**：自动扫描 `/data/user_de/0/com.android.phone/files/carrierconfig-*.xml`，换插新 SIM 卡时自动补注；已注入的卡开机不重复重载 `com.android.phone`（避免每次开机无谓断信号）。
- **面向国内运营商的稳妥默认值**：干净放行 **5G（SA+NSA）** 与 **VoLTE**，默认不强开国内不支持的 **VoWiFi** 和易踩坑的 **VoNR**。
- **无残留卸载**：`uninstall.sh` 仅剥离本模块注入的 XML 块并恢复权限与 SELinux 上下文。

---

## 方案对比

| 对比维度 | 传统大而全 5G 模块 | `pixel-mtk-5g` |
| :--- | :---: | :---: |
| 标准 AOSP `CarrierConfig` 5G (SA+NSA) + VoLTE | 支持 | 支持 |
| 旧高通/三星基带 `system.prop` 属性 | 写入（在 MTK 上易影响 5G 短信） | **零写入** |
| 地区伪装（`gsm.*.iso-country = us,us`） | 开启 | **不伪装（保持原生国家码）** |
| 换插新 SIM 卡自动补注 | 开启模块时支持 | **支持（幂等，不重复断网）** |
| 国内运营商安全默认（不强开 VoWiFi / VoNR） | 强制开启 | **默认关闭** |
| 100% 纯 Shell、零二进制 | 视项目而定 | **是** |

---

## 支持机型

专为 **联发科基带 Google Pixel 11 系列**（及后续联发科基带 Pixel 机型）设计：

- Pixel 11（`cubs`）
- Pixel 11 Pro（`grizzly`）—— *主力实测机型（Android 17）*
- Pixel 11 Pro XL（`kodiak`）
- Pixel 11 Pro Fold（`yogi`）

**适用运营商**：中国移动、中国联通、中国电信、中国广电。

---

## 规划架构

```text
pixel-mtk-5g/
├── module.prop        # 模块元信息
├── customize.sh       # 机型与冲突模块检测
├── service.sh         # 按 SIM 卡幂等注入 CarrierConfig XML（纯 Shell）
└── uninstall.sh       # 干净移除注入块并恢复 SELinux 上下文
```

### 最小纯净 `CarrierConfig` 注入键集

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

## 开发路线图

- [x] 完成 Pixel 11 Pro（`grizzly` / Android 17）联通与移动双卡真机验证
- [x] 完成联发科基带 5G 短信异常与按卡 `carrierconfig-*.xml` 机制的根因定位
- [x] 编写 `service.sh`、`customize.sh`、`uninstall.sh`、`module.prop` 与 `build.sh`
- [x] 真机回归测试 —— **中国移动**（Pixel 11 Pro `grizzly` / Android 17）：5G SA、VoLTE 呼入/呼出、5G 收发短信全部通过
- [x] 真机回归测试 —— **中国联通**（Pixel 11 Pro `grizzly` / Android 17）：新卡首次开机自动补注、`com.android.imsstack` 同步重载、5G SA、VoLTE 呼入/呼出与双向短信全部通过
- [ ] 发布首个 `v1.0.0` 正式版 Release 压缩包

---

## 安装方式

1. 前往 [GitHub Releases](../../releases) 下载 `pixel-mtk-5g-vX.Y.Z.zip`（仓库已配置 GitHub Actions，每次推送 `v*` tag 自动校验、打包并发布 Release）。
2. 在 **Magisk** / **KernelSU** / **APatch** → 模块 → 从本地安装刷入。
3. 重启手机后，在 **设置 → 网络和互联网 → SIM 卡** 中开启 **4G 通话 / VoLTE** 与 **5G** 即可。

---

## 原厂 `init_boot.img` 备份（免下 15 GB 全量 ROM）

Pixel 11 原厂全量包超过 **15 GB**。为方便同版本机友免去下载十几 GB 压缩包的麻烦，仓库在 [`stock-images/`](stock-images/README.md) 归档了未修改的原版 `init_boot.img`（仅 8 MB）：

| 机型 | 代号 | Build 号 | 原厂来源包 | SHA-256 | 下载 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Pixel 11 Pro | `grizzly` | `CD1A.261005.003`（Android 17，2026-10 国际版） | `grizzly-cd1a.261005.003-factory-7c6dad8a.zip` | `1dcb0bc0b4c9940e4505b2529d735cf6eb3d82f03ec3a0ca6ee572005f7fdc87` | [init_boot.img](stock-images/grizzly/CD1A.261005.003/init_boot.img) |

> **防变砖注意事项（必看）**
> - **必须一字不差匹配**：刷前务必用 `adb shell getprop ro.product.device && adb shell getprop ro.build.id` 核对设备代号与 Build 号。**严禁**用于 Pixel 11（`cubs`）、Pro XL（`kodiak`）、Fold（`yogi`）或带运营商后缀的版本（如 `.B1` 软银版），版本不匹配刷入会卡开机。
> - **此文件为纯原厂未修补镜像**：请自行用官方 Magisk / KernelSU / APatch 修补后再 `fastboot flash init_boot` 刷入，并保留原版用于救砖恢复。
> - **Root 状态下严禁回锁 Bootloader**：修改过启动镜像回锁会触发校验失败变砖。

---

## 致谢

衷心感谢以下开源项目与社区开发者对 Pixel 生态的探索与贡献：

- [**nmk0718/Pixel_Enable_5G**](https://github.com/nmk0718/Pixel_Enable_5G) —— 特别感谢该项目率先适配 Pixel 11 系列（`grizzly`/`kodiak`/`yogi`），并提供了非常规范的 `carrierconfig-*.xml` 原子注入与卸载清理实践。本项目在 Pixel 11 Pro 上的真机排查与纯净重构方案直接受益于此。
- [**cxOrz/pixel_ims_module**](https://github.com/cxOrz/pixel_ims_module) —— 开创了向 `carrierconfig-*.xml` 注入配置的经典思路。
- [**vvb2060/Ims**](https://github.com/vvb2060/Ims) —— 为 Pixel 设备标准 AOSP `CarrierConfig` 覆写机制提供了重要技术基础。

---

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。
