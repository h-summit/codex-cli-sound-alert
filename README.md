# Codex CLI 声音提醒

给个人使用的 Codex CLI 安装一个极简声音提醒：当 Codex 一轮执行结束、回到等待输入状态时响一下；当 Codex 需要人工审批时也响一下。

## 给 agent 使用

本仓库内置了一个 Codex Skill：

- `skills/install-codex-cli-sound-alert`

让 agent 使用该 skill，即可完成安装、配置、验证和卸载说明。

## 使用方式

正常使用 Codex CLI 即可：

```bash
codex
```

## 文件说明

- `install.sh`：安装播放脚本，并合并写入 `~/.codex/hooks.json`。
- `uninstall.sh`：移除本工具写入的 hook。
- `scripts/codex-sound-alert.sh`：实际播放声音的脚本。
