#!/usr/bin/env bash
# 把这个 skill 装到本机的 AI Agent 里。
#   ./install.sh            自动检测已装的运行时
#   ./install.sh --dry-run  只打印会做什么，不动任何文件
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# skill 名字取自 SKILL.md 的 frontmatter，不取目录名 ——
# 否则 clone 到别的目录名（git clone <url> myskill）就会装成错误的名字。
NAME="$(sed -n 's/^name:[[:space:]]*//p' "$SRC/SKILL.md" | head -1 | tr -d '\r')"
[ -n "$NAME" ] || { echo "读不到 SKILL.md 里的 name 字段，中止" >&2; exit 1; }

DRY=0
case "${1:-}" in
  "")         ;;
  --dry-run)  DRY=1 ;;
  *)          echo "未知参数: $1（只接受 --dry-run）" >&2; exit 2 ;;
esac

say() { printf '%s\n' "$*"; }
run() { if [ $DRY -eq 1 ]; then say "  [dry-run] $*"; else "$@"; fi; }

CLAUDE="$HOME/.claude/skills"
AGENTS="$HOME/.agents/skills"   # Codex / Copilot CLI / Gemini CLI / DeepSeek Harness 共用

have_claude=0; [ -d "$HOME/.claude" ] && have_claude=1
have_codex=0;  [ -d "${CODEX_HOME:-$HOME/.codex}" ] && have_codex=1
have_agents=0; [ -d "$HOME/.agents" ] && have_agents=1

say "skill: $NAME"
say "来源: $SRC"
[ $DRY -eq 1 ] && say "（dry-run：只打印，不动文件）"
say ""

if [ $have_claude -eq 0 ] && [ $have_codex -eq 0 ] && [ $have_agents -eq 0 ]; then
  say "没检测到 ~/.claude、~/.codex 或 ~/.agents —— 看起来没装任何支持 skill 的工具。"
  say "手动装法：把这个目录整个拷进你的工具的 skills 目录，删掉里面的 README/EXAMPLE/install.sh 即可。"
  exit 1
fi

# 真身放一处，其余用软链指过去，避免多份内容漂移
if [ $have_claude -eq 1 ]; then PRIMARY="$CLAUDE"; else PRIMARY="$AGENTS"; fi
# ~/.agents/skills 一处即可覆盖 Codex / Copilot CLI / Gemini CLI / DSH。
# 不再往 ~/.codex/skills 放：Codex 把这两个目录分别加载，同一个 skill 会出现两条重复条目。
WILL_LINK=0
[ "$PRIMARY" != "$AGENTS" ] && { [ $have_agents -eq 1 ] || [ $have_codex -eq 1 ]; } && WILL_LINK=1

if [ "$PRIMARY" = "$CLAUDE" ]; then
  say "真身装到: $PRIMARY"
  say "         （Claude Code 只读这里）"
  [ $WILL_LINK -eq 1 ] && say "         另外软链一份到 $AGENTS，覆盖 Codex / Copilot CLI / Gemini CLI / DSH"
else
  say "真身装到: $PRIMARY"
  say "         （没检测到 Claude Code。这一处即可覆盖 Codex / Copilot CLI / Gemini CLI / DSH；"
  say "           不放 ~/.codex/skills 是因为 Codex 会把两个目录分别加载，出现重复条目）"
fi

install_real() {
  local dest="$1/$NAME"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    say "  已存在，跳过: $dest"
    say "         （要覆盖请先 rm -rf '$dest' 再重跑）"
    return
  fi
  run mkdir -p "$1"
  run rm -rf "$dest"
  run cp -R "$SRC" "$dest"
  # 只留 skill 本体与许可证。README / EXAMPLE / install.sh / .git 是仓库的东西，不是 skill 的东西，
  # 留着会白占模型的读取预算。
  if [ $DRY -eq 1 ]; then
    say "  [dry-run] 清理 $dest 下的 .git / .gitignore / install.sh / README*.md / EXAMPLE.md"
    say "  [dry-run] 装到: $dest"
  else
    rm -rf "$dest/.git" "$dest/.gitignore" "$dest/install.sh"
    rm -f "$dest"/README*.md "$dest/EXAMPLE.md"
    say "  ✅ 已装: $dest"
  fi
}

link_to() {
  local dest="$1/$NAME"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    say "  ⚠️  $dest 已存在且不是软链，跳过（避免覆盖你自己的版本）"
    return
  fi
  run mkdir -p "$1"
  run ln -sfn "$PRIMARY/$NAME" "$dest"
  if [ $DRY -eq 1 ]; then say "  [dry-run] 链: $dest -> $PRIMARY/$NAME"
  else say "  ✅ 已链: $dest -> $PRIMARY/$NAME"; fi
}

install_real "$PRIMARY"
[ $WILL_LINK -eq 1 ] && link_to "$AGENTS"

say ""
if [ $DRY -eq 1 ]; then
  say "以上是 dry-run，什么都没动。去掉 --dry-run 才会真装。"
else
  say "装好了。Codex / DSH 需要重开一个会话；Claude Code 通常当场就能认到。"
  say "不用打命令，直接说事就会触发。卸载见 README。"
fi
