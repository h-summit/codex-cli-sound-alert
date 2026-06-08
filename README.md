# Codex CLI 声音提醒

给个人使用的 Codex CLI 安装一个极简声音提醒：当 Codex 一轮执行结束、回到等待输入状态时响一下；当 Codex 需要人工审批时也响一下。

## 一键安装

```bash
git clone <你的仓库地址> ~/codex-cli-sound-alert
cd ~/codex-cli-sound-alert
./install.sh
```

首次安装后，重新启动 `codex`，在 Codex CLI 里输入：

```text
/hooks
```

然后信任 `codex-cli-sound-alert` 相关 hook。

## 使用方式

正常使用 Codex CLI 即可：

```bash
codex
```

触发时机：

- `Stop`：Codex 一轮执行结束，等待你继续输入。
- `PermissionRequest`：Codex 需要你批准命令或工具调用。

## 换声音

临时换声音：

```bash
CODEX_SOUND_FILE="/path/to/sound.aiff" ./install.sh
```

默认声音是：

```text
/System/Library/Sounds/Glass.aiff
```

## 安装时不测试播放

```bash
CODEX_SOUND_TEST=0 ./install.sh
```

## 卸载

```bash
./uninstall.sh
```

卸载脚本只会删除本工具写入的 hook 项和播放脚本，不会删除你自己的其他 Codex hook。

## 文件说明

- `install.sh`：安装播放脚本，并合并写入 `~/.codex/hooks.json`。
- `uninstall.sh`：移除本工具写入的 hook。
- `scripts/codex-sound-alert.sh`：实际播放声音的脚本。

## 原理

Codex CLI 支持生命周期 hooks。本工具只配置两个事件：

- `Stop`
- `PermissionRequest`

播放脚本在 macOS 上优先使用 `afplay`，找不到音频文件时退回 `osascript beep`，其他终端环境退回 BEL。
