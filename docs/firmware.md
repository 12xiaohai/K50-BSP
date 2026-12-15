# 离线核对原厂 Camera 模块

**待执行**　[实机导出](steps/02-camera-export.md)遇到权限限制。目前导入的是小米公开内核源码，尚未从对应版本的 MIUI 固件中提取模块。[返回开发记录](README.md)

目标是把实机加载记录与同版本固件中的模块对应起来。全程使用电脑上的文件，不需要重启、解锁或写入手机。

1. 对照[基线](baseline.md)检查 [rubens 固件索引](https://xmfirmwareupdater.com/miui/rubens/stable/V14.0.10.0.TLNCNXM/)。优先从小米分发地址取得国行 `V14.0.10.0.TLNCNXM` Fastboot 完整包，存入 `firmware/fastboot/`。保留原包，不运行包内刷机脚本。
2. 记录文件名、来源、大小和 SHA-256。可用 PowerShell 的 `Get-FileHash -Algorithm SHA256 -LiteralPath <文件路径>`。自己计算的摘要便于后续比对，只有结合可信来源提供的校验值才能核验下载内容。
3. 解压至 `firmware/extracted/`，先查看镜像清单。若没有独立的 `vendor_dlkm.img`，检查 `super.img` 的逻辑分区。按实际镜像格式决定是否需要稀疏镜像转换、逻辑分区拆分及 EROFS 提取。
4. 在提取结果中查找 `lib/modules/`，将目标模块、`modules.dep`、`modules.load` 等原件保存到 `modules/vendor_dlkm/`。记录缺失项，不要用另一版本的同名文件补齐。
5. 用 `llvm-readelf -h` 检查 ELF 架构，用 `llvm-readelf -p .modinfo` 查看模块声明的 `vermagic`、`depends` 等字段。和基线对照，记录差异。版本字符串相符仍需进一步核对符号版本、配置、签名要求和实际内核接口。

完成标准为一份可复查的实验记录，列出文件来源、散列、模块信息及与实机记录的差异。若未找到文件，记录定位到的最后一层分区或目录。
