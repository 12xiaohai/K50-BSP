# 04 · 合并远端许可证并首次推送

2026-12-15　·　**已验证**

本地工程已有首次提交，目标仓库 [12xiaohai/K50-BSP](https://github.com/12xiaohai/K50-BSP) 也已有独立的初始化提交。先比较两棵目录，再合并历史。

## 首次同步经过

| 顺序 | 当时的操作 | 结果 |
| --- | --- | --- |
| 1 | 用 `git ls-remote` 查询远端 | 默认分支为 `main`，提交为 `ebbf8f4` |
| 2 | 添加 `origin`，执行 `git fetch --no-tags origin main` | 远端只有 `LICENSE`，本地没有同名文件 |
| 3 | 使用 `git merge --allow-unrelated-histories` 合并 `origin/main` | 生成合并提交 `474bcbe`，保留双方历史 |
| 4 | 对照两个父提交，运行工作区检查 | 许可证内容未变，原有工程文件未变 |
| 5 | 执行 `git push -u origin main` 并复查远端 | 推送时远端和本地均为 `474bcbee8b6930dde3b571ad18f7bc4940df600f` |

## 在本地核对历史

```bash
git remote -v
git log --graph --oneline -3 474bcbe
git diff --exit-code ebbf8f4 474bcbe -- LICENSE
git diff --exit-code 7acfcbb 474bcbe -- . ':(exclude)LICENSE'
```

两条 `git diff` 当时均无输出，退出码为 0。这里固定历史提交，方便后续新增文件后复查。以后同步相同历史的仓库时，不必重复首次合并操作。

---

[开发记录](../README.md)　|　[上一步](03-workspace.md)　|　[下一步 · 在 Ubuntu 离线克隆工程](05-ubuntu-clone.md)
