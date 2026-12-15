# 03 · 创建独立工程和本地 Git 仓库

2026-12-15　·　**已验证**

在 Windows 桌面 `K50/` 中建立独立的 `K50-BSP/`，原始 ADB 报告、历史对话和小米解锁工具都留在上级目录。

## 建立工程

- 首次使用 `git init -b main K50-BSP` 创建仓库。已克隆的工程不需要重复初始化。
- 用 `.gitkeep` 保留空目录。源码、文档及补丁进入版本库，原厂固件、上游内核、工具链、备份、日志和构建产物在本地保存。见[目录约定](../../README.md)。
- Windows 自带的 PowerShell 当时禁止执行脚本。将工作区检查改为 Git Bash 和 Ubuntu 均能运行的 [check-workspace.sh](../../scripts/check-workspace.sh)，保留原有执行策略。
- 首次提交 `7acfcbb` 收录 39 个文件。用临时目录重新克隆后，空目录检查通过。

## 在工程根目录复查

```bash
git show --stat --oneline 7acfcbb
bash scripts/check-workspace.sh
git check-ignore -v kernel/rubens-s-oss/Makefile
git status --short --branch
```

实测检查结果为 `OK: 33 directories, ignore rules and Git index checked.`。这个检查覆盖目录、忽略规则和索引。它不会测试编译器，也不会连接手机。

**容易漏掉的改动**　内核目录被主仓库忽略。将来修改这里的源文件时，应把可复现的补丁保存在 `patches/kernel/`，并在对应笔记里记录基于哪个上游版本。

---

[开发记录](../README.md)　|　[上一步](02-camera-export.md)　|　[下一步 · 合并远端许可证并首次推送](04-github.md)
