# 05 · 在 Ubuntu 离线克隆工程

2026-12-15　·　**已验证**

在 VMware 中运行 Ubuntu 22.04。Windows 的桌面 `share` 已共享到 Ubuntu 的 `/mnt/hgfs/share/`，工程放在 Ubuntu 自己的 `~/Desktop/K50-BSP/`。

## 1. 网络克隆失败

在 Ubuntu 桌面目录运行 `git clone https://github.com/12xiaohai/K50-BSP.git` 时出现以下错误。

```text
gnutls_handshake() failed: The TLS connection was non-properly terminated.
```

本次先用 Windows 上已有的 Git 仓库传递代码和历史。没有关闭 TLS 证书校验。

## 2. Windows 端生成 Git 离线包

以下是当时操作的等价写法。在 Windows 的 `K50-BSP` 中，仅当 `HEAD` 与 `main` 都指向 `474bcbe` 时使用这个历史包名。生成新版本时更换文件名。

```powershell
git rev-parse HEAD main
$bundle = Join-Path (Get-Location).Path '..\K50-BSP-474bcbe.bundle'
git bundle create $bundle HEAD refs/heads/main
git bundle verify $bundle
```

Windows 验证了完整历史，临时克隆和 `git fsck --full` 通过，随后将离线包复制到 `share/` 并核对 SHA-256。

## 3. Ubuntu 首次克隆

下列命令只用于首次创建目录。已有项目直接进行第 4 项检查。

```bash
cd ~/Desktop
git clone -b main /mnt/hgfs/share/K50-BSP-474bcbe.bundle K50-BSP
cd K50-BSP
git remote set-url origin https://github.com/12xiaohai/K50-BSP.git
code .
```

## 4. 验收

```bash
cd ~/Desktop/K50-BSP
git status
git remote get-url origin
bash scripts/check-workspace.sh
```

Ubuntu 终端显示 `On branch main`、`working tree clean`。`origin/main` 是本地保存的远端跟踪引用，`git status` 不会访问 GitHub。联网情况见[环境检查](06-ubuntu-check.md)。

---

[开发记录](../README.md)　|　[上一步](04-github.md)　|　[下一步 · 检查 Ubuntu 环境与 GitHub 连接](06-ubuntu-check.md)
