#!/usr/bin/env bash
# Orca 科研多智能体一键安装器 (v3 星型自动版 - macOS / Linux)
# 用法:
#   bash install.sh                  # 正式安装（自动探测 ~/.orca/bots）
#   bash install.sh --dry-run        # 仅预览，不修改文件
#   bash install.sh --skip-writer    # 跳过 writer
#   bash install.sh --target /path   # 指定自定义 .orca/bots 目录

set -euo pipefail

DRY_RUN=0
SKIP_WRITER=0
TARGET_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --skip-writer) SKIP_WRITER=1; shift ;;
    --target) TARGET_DIR="$2"; shift 2 ;;
    *) echo "未知参数: $1"; exit 1 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_BOTS="$SCRIPT_DIR/bots"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

if [[ -z "$TARGET_DIR" ]]; then
  if [[ -n "${ORCA_HOME:-}" && -d "$ORCA_HOME/bots" ]]; then
    TARGET_DIR="$ORCA_HOME/bots"
  elif [[ -d "$HOME/.orca/bots" ]]; then
    TARGET_DIR="$HOME/.orca/bots"
  fi
fi

echo "====================================================="
echo "   Orca 科研多智能体一键安装器 (v3 · macOS/Linux)"
echo "====================================================="

if [[ -z "$TARGET_DIR" || ! -d "$TARGET_DIR" ]]; then
  echo "[提示] 未在默认位置找到 ~/.orca/bots。"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[演练终止] 请使用 --target /path/to/.orca/bots 指定路径。"
    exit 0
  fi
  read -r -p "请粘贴或拖入 .orca/bots 目录路径（直接回车退出）: " MANUAL_DIR
  MANUAL_DIR="${MANUAL_DIR%\"}"
  MANUAL_DIR="${MANUAL_DIR#\"}"
  MANUAL_DIR="${MANUAL_DIR%\'}"
  MANUAL_DIR="${MANUAL_DIR#\'}"
  if [[ -z "$MANUAL_DIR" ]]; then
    echo "请先打开 Orca，新建名为 lead 的 Bot（选 Antigravity），再重新运行 bash install.sh。"
    exit 0
  fi
  if [[ ! -d "$MANUAL_DIR" ]]; then
    echo "[错误] 路径不存在: $MANUAL_DIR"
    exit 1
  fi
  TARGET_DIR="$MANUAL_DIR"
fi

echo "模板来源 : $SOURCE_BOTS"
echo "目标目录 : $TARGET_DIR"
echo "运行模式 : $([[ "$DRY_RUN" -eq 1 ]] && echo '演练预览 (不修改文件)' || echo '正式安装 (自动备份旧文件)')"
echo ""

BOTS=(lead scout architect runner reviewer auditor writer)
INSTALLED=()
MISSING=()

for bot in "${BOTS[@]}"; do
  if [[ "$SKIP_WRITER" -eq 1 && "$bot" == "writer" ]]; then
    continue
  fi
  src_soul="$SOURCE_BOTS/$bot/SOUL.md"
  src_skills="$SOURCE_BOTS/$bot/skills"
  dst_bot="$TARGET_DIR/$bot"
  dst_json="$dst_bot/bot.json"
  dst_soul="$dst_bot/SOUL.md"
  dst_skills="$dst_bot/skills"

  if [[ ! -f "$dst_json" ]]; then
    MISSING+=("$bot")
    echo "[未创建] bot:$bot（Orca 中尚未注册，跳过）"
    continue
  fi

  if [[ -f "$dst_soul" ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[预览] 备份 $bot/SOUL.md -> SOUL.md.bak.$TIMESTAMP"
    else
      cp -f "$dst_soul" "$dst_soul.bak.$TIMESTAMP"
    fi
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[预览] 注入 $bot/SOUL.md 并增量同步模板 skills/"
  else
    cp -f "$src_soul" "$dst_soul"
    if [[ -d "$src_skills" ]]; then
      mkdir -p "$dst_skills"
      for skill_dir in "$src_skills"/*/; do
        [[ -d "$skill_dir" ]] || continue
        skill_name="$(basename "$skill_dir")"
        mkdir -p "$dst_skills/$skill_name"
        cp -rf "$skill_dir"* "$dst_skills/$skill_name/"
      done
    fi
    echo "[完成] 已更新 bot:$bot（SOUL.md + 模板 skills）"
  fi
  INSTALLED+=("$bot")
done

echo ""
echo "-----------------------------------------------------"
if [[ "${#MISSING[@]}" -eq 0 ]]; then
  echo "安装全部完成！共更新 ${#INSTALLED[@]} 个 Bot。"
  echo "不用建群——直接点进 Orca 的 [lead] 主聊天（保证每轮独立开新对话），发送："
  echo "  新课题：<研究主题>，项目目录：<空目录绝对路径>，目标期刊：<可选>"
elif [[ " ${INSTALLED[*]} " == *" lead "* ]]; then
  echo "已安装: ${INSTALLED[*]}"
  echo "尚缺少: ${MISSING[*]}"
  echo "请打开 Orca 对 lead 发送 [初始化团队]，点完一键创建卡片后，再运行一次 bash install.sh 即可！"
else
  echo "请先在 Orca 中新建名为 lead 的 Bot（选 Antigravity），再运行 bash install.sh。"
fi
echo "-----------------------------------------------------"
