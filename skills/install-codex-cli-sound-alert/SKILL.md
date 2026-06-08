---
name: install-codex-cli-sound-alert
description: Use when the user wants to install, configure, verify, customize, or uninstall this repository's Codex CLI sound alert hook so Codex plays a sound when a turn stops or approval is requested.
---

# Install Codex CLI Sound Alert

## 适用场景

当用户希望给 Codex CLI 安装个人声音提醒时，使用本 skill。目标是运行仓库脚本完成配置，不要手写或重建 hooks 配置。

## 工作流

1. 定位仓库根目录，确认存在 `install.sh`、`uninstall.sh` 和 `scripts/codex-sound-alert.sh`。
2. 如用户要求安装，运行：

   ```bash
   ./install.sh
   ```

3. 如用户要求安装但不播放测试音，运行：

   ```bash
   CODEX_SOUND_TEST=0 ./install.sh
   ```

4. 如用户要求指定音频文件，运行：

   ```bash
   CODEX_SOUND_FILE="/path/to/sound.aiff" ./install.sh
   ```

5. 安装后验证：

   ```bash
   python3 -m json.tool "$HOME/.codex/hooks.json"
   test -x "$HOME/.codex/hooks/codex-sound-alert.sh"
   ```

6. 告诉用户重新启动 `codex`，在 Codex CLI 中输入 `/hooks`，信任 `codex-cli-sound-alert` 相关 hook。

## 卸载

如用户要求卸载，运行：

```bash
./uninstall.sh
```

卸载脚本只删除本工具写入的 hook 项和播放脚本，保留用户自己的其他 Codex hook。

## 触发事件

安装脚本配置两个 Codex CLI hook 事件：

- `Stop`：Codex 一轮执行结束，等待用户继续输入。
- `PermissionRequest`：Codex 需要用户批准命令或工具调用。

## 实现约束

- 不要直接覆盖 `~/.codex/hooks.json`。
- 不要删除用户已有 hook。
- 优先使用仓库脚本，因为安装脚本已实现幂等合并。
- 只有用户明确要求时才修改默认音效。
