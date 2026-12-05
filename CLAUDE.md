# pixel-mtk-5g

专为联发科基带新款 Google Pixel 11+ 打造的纯净 5G（SA+NSA）与 VoLTE 解锁模块（Magisk / KernelSU / APatch）。

## 边界（强制）

- **公开开源仓库零敏感信息**：严禁提交任何个人设备序列号、手机号、IMEI、ICCID、私网 IP、密钥或内部环境信息。
- **纯净原则**：不引入任何预编译二进制文件、不写入旧高通/三星基带 `system.prop` 属性、不做 `gsm.*.iso-country` 地区伪装，仅使用标准 AOSP `CarrierConfig` 机制。
- **文档同步**：修改模块行为、支持机型或配置键时，同步更新 `README.md` 与 `README_zh.md`。
