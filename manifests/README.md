# 内核源码与版本记录

| 用途 | 上游仓库 | 分支 | 本地状态 |
| --- | --- | --- | --- |
| 小米 K50 公开内核 | [MiCode](https://github.com/MiCode/Xiaomi_Kernel_OpenSource) | `rubens-s-oss` | 已在 Ubuntu 导入 [270b8491](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/270b84910b941bf75490fccdb5fb2b3021dd7cbf) 的快照 |
| 社区内核对照 | [AviumUI-Rubens](https://github.com/AviumUI-Rubens/android_kernel_xiaomi_mt6895) | `avium-16` | 未检出 |

## 2026-12-15 · MiCode 源码快照

| 字段 | 值 |
| --- | --- |
| 提交 | `270b84910b941bf75490fccdb5fb2b3021dd7cbf` |
| [归档来源](https://codeload.github.com/MiCode/Xiaomi_Kernel_OpenSource/tar.gz/270b84910b941bf75490fccdb5fb2b3021dd7cbf) | `rubens-270b8491.tar.gz`，208,417,587 字节 |
| 本次下载的 SHA-256 | `8ebd9fb222a3dbe6021864b3452a19129beadff85acbba45409add1038abc8f3` |
| 导入脚本 | `prepare-rubens-270b8491.sh`，与压缩包同在 VMware 共享目录 |
| 本地脚本的 SHA-256 | `c9fcc09759d52d62e5e930ec3cc136f1c2a3c4ba6e000ddd200dace54e5734bf` |
| 源码版本 / 实机版本 | 5.10.66 / 5.10.168 |
| 板级配置 | `arch/arm64/configs/mikrn_rubens_defconfig` |
| 构建配置 | `build.config.mtk.aarch64`，`build.config.common` 指向 `clang-r416183b` |
| 验证范围 | 已核对归档、目录和源码。尚未构建或验证模块兼容性 |

参见[取得源码包](../docs/steps/07-kernel-archive.md)与[导入记录](../docs/steps/08-kernel-import.md)。第一次成功构建后，补充实际使用的编译器版本、配置、补丁顺序和构建命令。
