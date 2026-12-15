# 12 · 切换到 Ubuntu 主工作区

2026-12-15　·　**已验证**

日常源码编辑、编译、测试、开发笔记和 Git 提交统一在 Ubuntu 的 `~/Desktop/K50-BSP/` 完成。Windows 用于启动 VMware、打开 VS Code Remote SSH 和保留迁移前的副本。共享目录只用于传递文件。

## 迁移记录

1. 核对 Ubuntu 工程的路径、分支和本地改动。已有的内核快照及构建目录保持原位。
2. 以 `0031793` 为同步目标。需要时从共享目录校验并导入第 11 步离线包，仅允许快进更新。保留 GitHub 的 `origin`。
3. 通过目录检查，核对内核来源标记和 `mikrn_rubens_defconfig`。使用 Clang 编译最小目标文件、LLD 重定位链接并用 `llvm-readelf` 确认机器类型为 AArch64。

本次验证产物为 `out/toolcheck/primary.KBsDf1T7/linked.o`。尚未编译整套内核。

## 每次开始开发时

Windows 端可打开本机 `K50-Ubuntu.cmd`，也可在虚拟机内直接运行 `code ~/Desktop/K50-BSP`。使用 Remote SSH 时，确认 VS Code 左下角显示 SSH 远程主机。用集成终端核对当前工程。

```bash
cd ~/Desktop/K50-BSP
uname -s
git rev-parse --show-toplevel
git status -sb
bash scripts/check-workspace.sh
```

联网时可用 `git fetch origin` 更新远端跟踪引用，再用 `git status -sb` 判断差异。离线时可以继续开发和本地提交。推送在 Ubuntu 工程中执行，联网和身份认证成功后用 `git ls-remote origin refs/heads/main` 复查远端。

内核源码快照与 `out/` 不在工程 Git 历史中。修改内核时另存补丁到 `patches/kernel/`。Windows 的副本不会随本地提交自动更新。

[开发记录](../README.md)　|　[上一步](11-build-tools.md)

[下一步 · K50 内核试编译](13-rubens-build.md)
