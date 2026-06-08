#!/usr/bin/env bash
set -euo pipefail

# 计算安装目录，确保脚本从任意工作目录运行时都能找到同仓库文件。
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
HOOK_DIR="$CODEX_HOME/hooks"
HOOK_SCRIPT="$HOOK_DIR/codex-sound-alert.sh"
HOOKS_JSON="$CODEX_HOME/hooks.json"
SOUND_FILE="${CODEX_SOUND_FILE:-/System/Library/Sounds/Glass.aiff}"
PLAY_ON_INSTALL="${CODEX_SOUND_TEST:-1}"

mkdir -p "$HOOK_DIR"

# 安装播放脚本时保留音频路径为环境变量入口，方便用户后续不改 hooks.json 也能换声音。
cp "$SCRIPT_DIR/scripts/codex-sound-alert.sh" "$HOOK_SCRIPT"
chmod +x "$HOOK_SCRIPT"

export HOOK_SCRIPT HOOKS_JSON

# 使用 Python 标准库合并 JSON，避免字符串替换破坏用户已有 hook 配置。
python3 <<'PY'
import json
import os
from pathlib import Path


HOOK_SCRIPT = os.environ["HOOK_SCRIPT"]
HOOKS_JSON = Path(os.environ["HOOKS_JSON"])
MARKER = "codex-cli-sound-alert"


def load_hooks(path: Path) -> dict:
    """读取 hooks.json，文件不存在时返回最小结构。"""
    if not path.exists():
        return {"hooks": {}}

    with path.open("r", encoding="utf-8") as file:
        data = json.load(file)

    if not isinstance(data, dict):
        raise SystemExit(f"{path} 顶层必须是 JSON 对象")

    hooks = data.setdefault("hooks", {})
    if not isinstance(hooks, dict):
        raise SystemExit(f"{path} 中 hooks 字段必须是 JSON 对象")

    return data


def ensure_event(data: dict, event_name: str) -> None:
    """给指定 Codex 事件追加声音提醒 hook，并保持重复安装幂等。"""
    event_hooks = data["hooks"].setdefault(event_name, [])
    if not isinstance(event_hooks, list):
        raise SystemExit(f"hooks.{event_name} 必须是数组")

    # 先移除旧版本安装项，保证升级脚本路径或 timeout 时不会重复响铃。
    remaining_hooks = [
        item
        for item in event_hooks
        if not (
            isinstance(item, dict)
            and item.get("codexSoundAlert") == MARKER
        )
    ]

    data["hooks"][event_name] = remaining_hooks

    data["hooks"][event_name].append(
        {
            "codexSoundAlert": MARKER,
            "hooks": [
                {
                    "type": "command",
                    "command": HOOK_SCRIPT,
                    "timeout": 3,
                }
            ],
        }
    )


def remove_event(data: dict, event_name: str) -> None:
    """移除旧版本配置过的事件，避免一次用户请求过程中重复播放。"""
    event_hooks = data["hooks"].get(event_name)
    if not isinstance(event_hooks, list):
        return

    remaining_hooks = [
        item
        for item in event_hooks
        if not (
            isinstance(item, dict)
            and item.get("codexSoundAlert") == MARKER
        )
    ]

    if remaining_hooks:
        data["hooks"][event_name] = remaining_hooks
    else:
        data["hooks"].pop(event_name, None)


data = load_hooks(HOOKS_JSON)
ensure_event(data, "Stop")
remove_event(data, "PermissionRequest")

HOOKS_JSON.parent.mkdir(parents=True, exist_ok=True)
with HOOKS_JSON.open("w", encoding="utf-8") as file:
    json.dump(data, file, ensure_ascii=False, indent=2)
    file.write("\n")
PY

echo "已安装 Codex CLI 声音提醒。"
echo "hooks.json: $HOOKS_JSON"
echo "播放脚本: $HOOK_SCRIPT"
echo "默认音效: $SOUND_FILE"

if [[ "$PLAY_ON_INSTALL" == "1" ]]; then
  CODEX_SOUND_FILE="$SOUND_FILE" "$HOOK_SCRIPT"
fi

cat <<'EOF'

下一步：
1. 重新打开或启动 codex。
2. 在 Codex CLI 中输入 /hooks。
3. 信任 codex-cli-sound-alert 相关 hook。

以后 Codex 完成当前用户请求并把主动权交回给你时，会播放提示音。
EOF
