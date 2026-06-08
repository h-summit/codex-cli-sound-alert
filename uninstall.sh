#!/usr/bin/env bash
set -euo pipefail

CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
HOOK_SCRIPT="$CODEX_HOME/hooks/codex-sound-alert.sh"
HOOKS_JSON="$CODEX_HOME/hooks.json"

export HOOKS_JSON

if [[ -f "$HOOKS_JSON" ]]; then
  # 只删除本工具写入的 hook 项，保留用户自己的 hooks.json 内容。
  python3 <<'PY'
import json
import os
from pathlib import Path


HOOKS_JSON = Path(os.environ["HOOKS_JSON"])
MARKER = "codex-cli-sound-alert"

with HOOKS_JSON.open("r", encoding="utf-8") as file:
    data = json.load(file)

hooks = data.get("hooks", {})
if isinstance(hooks, dict):
    for event_name, event_hooks in list(hooks.items()):
        if isinstance(event_hooks, list):
            hooks[event_name] = [
                item
                for item in event_hooks
                if not (
                    isinstance(item, dict)
                    and item.get("codexSoundAlert") == MARKER
                )
            ]

with HOOKS_JSON.open("w", encoding="utf-8") as file:
    json.dump(data, file, ensure_ascii=False, indent=2)
    file.write("\n")
PY
fi

rm -f "$HOOK_SCRIPT"

echo "已卸载 Codex CLI 声音提醒。"
