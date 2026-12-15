# 06 · 检查 Ubuntu 环境与 GitHub 连接

2026-12-15　·　**部分完成**

在 Ubuntu 的 VS Code 终端检查工程所在磁盘、内存、系统工具和远端访问情况。

```bash
cd ~/Desktop/K50-BSP
lsb_release -a
nproc
free -h
df -h .
uname -a
gcc --version
make --version
clang --version
bash scripts/check-workspace.sh
git ls-remote origin HEAD
```

## 2026-12-15 终端记录

| 项目 | 实测结果 |
| --- | --- |
| 系统 | Ubuntu 22.04 LTS，jammy，x86_64 |
| 虚拟机内核 | `6.8.0-138-generic` |
| CPU | `nproc` 返回 8 |
| 内存 | 总计 15 GiB，当时可用 12 GiB |
| Swap | 923 MiB，当时未使用 |
| 工程所在文件系统 | `/dev/sda3`，总量 492 GiB，可用 256 GiB |
| GCC / Make | 11.4.0 / 4.3 |
| Clang | `Command 'clang' not found` |
| 工程 | 33 个目录、忽略规则和索引检查通过 |
| GitHub | `git ls-remote origin HEAD` 再次报告 GnuTLS 握手中断 |

`No LSB modules are available.` 后面仍有完整的 Ubuntu 发行版信息。这里的 `uname -a` 查的是虚拟机，查看手机内核需用 [ADB](01-adb-baseline.md)。

## 后续网络排查 · 尚未验证

```bash
git -c http.version=HTTP/1.1 ls-remote origin HEAD
```

该参数仅作用于本次命令。返回提交哈希和 `HEAD` 表示这次查询已连通。若仍然报错，记录完整错误再排查网络或代理。现阶段已可用共享目录导入源码。

---

[开发记录](../README.md)　|　[上一步](05-ubuntu-clone.md)　|　[下一步 · 取得并校验小米内核源码包](07-kernel-archive.md)
