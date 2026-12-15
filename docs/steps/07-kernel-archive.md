# 07 · 取得并校验小米内核源码包

2026-12-15　·　**已验证**

目标是取得可复查的源码快照，避免跟随分支变化。选用小米 [rubens-s-oss 的固定提交](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/270b84910b941bf75490fccdb5fb2b3021dd7cbf)，版本和文件摘要集中记录在[上游版本表](../../manifests/README.md)。

## 1. 在 Windows 取得源码

首次用 `curl.exe` 下载时连接超时，得到的 `.part` 文件不完整。后来通过 PowerShell 的 `Invoke-WebRequest` 成功获取同一提交。以下命令供缺少原包时在 Windows 工程根目录复现。

```powershell
$rev = '270b84910b941bf75490fccdb5fb2b3021dd7cbf'
$url = "https://codeload.github.com/MiCode/Xiaomi_Kernel_OpenSource/tar.gz/$rev"
$pkg = '.\kernel\rubens-270b8491.tar.gz'
if (-not (Test-Path -LiteralPath $pkg)) {
    Invoke-WebRequest -Uri $url -OutFile $pkg -ErrorAction Stop
}
Get-FileHash -Algorithm SHA256 -LiteralPath $pkg
tar.exe -tzf $pkg | Select-String 'mikrn_rubens_defconfig|common/rubens[^/]+/subdrv.mk$'
```

原包共 **208,417,587 字节**。核对归档时找到了 `arch/arm64/configs/mikrn_rubens_defconfig` 和四份 rubens 子驱动的 `subdrv.mk`。

## 2. 传入共享目录

将以下两个文件放在同一个 `share/` 目录，方便脚本按自身位置查找归档。

| 文件 | 用途 |
| --- | --- |
| `rubens-270b8491.tar.gz` | 该提交的完整源码快照，不含 Git 历史 |
| `prepare-rubens-270b8491.sh` | 本次项目自备的导入脚本，位于共享目录，未打入早期 Git 离线包 |

Windows 原包与共享副本的 SHA-256 一致。这个校验值来自本次下载，用来复查传输结果。重新下载若摘要不同，先核对来源、提交和归档内容，不直接改掉脚本的预期值。

**区分两份包**　`K50-BSP-474bcbe.bundle` 保存学习工程的 Git 历史。此处的 `.tar.gz` 保存小米内核源码，两者分别导入。

---

[开发记录](../README.md)　|　[上一步](06-ubuntu-check.md)　|　[下一步 · 把源码导入 Ubuntu 工程](08-kernel-import.md)
