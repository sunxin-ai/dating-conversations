#!/usr/bin/env bash
# 把这个 skill 装到本机的 AI 编码工具里。
# 用法：./install.sh          自动检测已装的运行时
#      ./install.sh --dry-run  只打印会做什么，不动手
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# skill 名字取自 SKILL.md 的 frontmatter，不取目录名 ——
# 否则别人 clone 到别的目录名（git clone <url> myskill）就会装成错误的名字。
NAME="$(sed -n 's/^name:[[:space:]]*//p' "$SRC/SKILL.md" | head -1 | tr -d '\r')"
[ -n "$NAME" ] || { echo "读不到 SKILL.md 里的 name 字段，中止"; exit 1; }
DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1

say()  { printf '%s\n' "$*"; }
run()  { if [ $DRY -eq 1 ]; then say "  [dry-run] $*"; else eval "$@"; fi; }

CLAUDE="$HOME/.claude/skills"
CODEX="${CODEX_HOME:-$HOME/.codex}/skills"
AGENTS="$HOME/.agents/skills"     # Codex / Copilot CLI / Gemini CLI / DeepSeek Harness 共用

say "skill: $NAME"
say "来源: $SRC"
say ""

# 已装的运行时
have_claude=0; [ -d "$HOME/.claude" ] && have_claude=1
have_codex=0;  [ -d "${CODEX_HOME:-$HOME/.codex}" ] && have_codex=1
have_agents=0; [ -d "$HOME/.agents" ] && have_agents=1

if [ $have_claude -eq 0 ] && [ $have_codex -eq 0 ] && [ $have_agents -eq 0 ]; then
  say "没检测到 ~/.claude、~/.codex 或 ~/.agents —— 看起来没装任何支持 skill 的工具。"
  say "手动装法：把这个目录整个拷进你的工具的 skills 目录即可。"
  exit 1
fi

# 真身放一处，其余用软链指过去，避免多份内容漂移
if [ $have_claude -eq 1 ]; then PRIMARY="$CLAUDE"; else PRIMARY="$AGENTS"; fi

install_real() {
  local dest="$1/$NAME"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    say "  已存在，跳过: $dest"
    say "         （要覆盖请先 rm -rf '$dest' 再重跑）"
    return
  fi
  run "mkdir -p '$1'"
  run "rm -rf '$dest'"
  run "cp -R '$SRC' '$dest'"
  # 只留 skill 本体与许可证。README/.gitignore/install.sh 是仓库的东西，不是 skill 的东西——
  # Codex 的 skill-creator 明确建议 skill 目录里不要放 README，会白占模型的读取预算。
  # 用通配删掉所有 README（README.md / README.en.md / 以后可能加的别的语言版本）
  run "rm -rf '$dest/.git' '$dest/install.sh' '$dest/.gitignore'; rm -f '$dest'/README*.md '$dest/EXAMPLE.md'"
  say "  ✅ 已装: $dest"
}

link_to() {
  local dest="$1/$NAME"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    say "  ⚠️  $dest 已存在且不是软链，跳过（避免覆盖你自己的版本）"
    return
  fi
  run "mkdir -p '$1'"
  run "ln -sfn '$PRIMARY/$NAME' '$dest'"
  say "  ✅ 已链: $dest -> $PRIMARY/$NAME"
}

if [ "$PRIMARY" = "$CLAUDE" ]; then
  say "真身装到: $PRIMARY"
  say "         （Claude Code 只读这里；下面再软链一份到 ~/.agents/skills 覆盖其余工具）"
else
  say "真身装到: $PRIMARY"
  say "         （没检测到 Claude Code。~/.agents/skills 一处即可覆盖 Codex / Copilot CLI /"
  say "           Gemini CLI / DeepSeek Harness——所以不再往 ~/.codex/skills 放，"
  say "           否则 Codex 会把两个目录分别加载，出现重复条目）"
fi
install_real "$PRIMARY"

# ~/.agents/skills 一条链同时覆盖 Codex / Copilot CLI / Gemini CLI / DeepSeek Harness。
# 注意不要再往 ~/.codex/skills 链一次 —— Codex 把这两个目录当作两个独立目录分别加载，
# 同一个 skill 出现在两边会变成两条重复条目。
if [ "$PRIMARY" != "$AGENTS" ] && { [ $have_agents -eq 1 ] || [ $have_codex -eq 1 ]; }; then
  link_to "$AGENTS"
fi

say ""
say "装完了。重开一个会话即可生效（Claude Code / Codex / DSH 都是启动时读 skill 列表）。"
say "不用打命令，直接说事就会触发。卸载见 README。"
