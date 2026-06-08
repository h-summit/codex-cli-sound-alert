#!/usr/bin/env bash
set -euo pipefail

# 默认使用 macOS 系统音效；用户可通过 CODEX_SOUND_FILE 指向自己的音频文件。
SOUND_FILE="${CODEX_SOUND_FILE:-/System/Library/Sounds/Glass.aiff}"

if command -v afplay >/dev/null 2>&1 && [[ -f "$SOUND_FILE" ]]; then
  # 后台播放避免 hook 阻塞 Codex CLI 回到输入状态。
  nohup afplay "$SOUND_FILE" >/dev/null 2>&1 &
  exit 0
fi

if command -v osascript >/dev/null 2>&1; then
  # 找不到音频文件时退回系统提示音，保证 macOS 上仍然有提醒。
  osascript -e 'beep 1' >/dev/null 2>&1
  exit 0
fi

if command -v printf >/dev/null 2>&1; then
  # 非 macOS 终端尽量输出 BEL，由终端决定是否发声。
  printf '\a'
fi
