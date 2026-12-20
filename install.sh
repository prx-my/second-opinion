#!/usr/bin/env bash
# Installs second-opinion for Claude Code and Codex by linking this folder into both skills folders.
# Also adds a Codex rule that lets only this script run outside Codex's sandbox: Claude's sign-in
# lives outside it, so without the rule Codex cannot ask Claude.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
codex_home=${CODEX_HOME:-$HOME/.codex}
# Codex on Windows sees C:\ paths; Git Bash gives /c/ ones. cygpath exists only on Windows.
winpath() { if command -v cygpath >/dev/null; then cygpath -w "$1"; else printf '%s' "$1"; fi; }

for d in "$HOME/.claude/skills" "$codex_home/skills"; do
  mkdir -p "$d"
  if [ -e "$d/second-opinion" ] && [ ! -L "$d/second-opinion" ]; then
    # Git Bash without symlink rights copies instead of linking: replace our own copy, nothing else.
    grep -qx 'name: second-opinion' "$d/second-opinion/SKILL.md" 2>/dev/null || { echo "skip $d/second-opinion: a folder that isn't this skill is there. Move it and run again." >&2; continue; }
    rm -rf "$d/second-opinion"
  fi
  ln -sfn "$here" "$d/second-opinion"
  echo "linked $d/second-opinion -> $here"
done

mkdir -p "$codex_home/rules"
cat > "$codex_home/rules/second-opinion.rules" <<EOF
# second-opinion: only this script may run outside Codex's sandbox (so Codex can reach Claude's sign-in).
prefix_rule(pattern=["bash", "$(winpath "$codex_home/skills/second-opinion/ask" | sed 's/\\/\\\\/g')"], decision="allow")
prefix_rule(pattern=["bash", "$(winpath "$here/ask" | sed 's/\\/\\\\/g')"], decision="allow")
EOF
echo "wrote $codex_home/rules/second-opinion.rules"

# Sign-in check: exit codes only, since claude's status output includes your email.
signin() { # <cli> <login command> <status args...>
  local cli=$1 login=$2; shift 2
  if ! command -v "$cli" >/dev/null; then echo "$cli: not installed (only needed to ask $cli)"
  elif "$cli" "$@" >/dev/null 2>&1; then echo "$cli: signed in"
  else echo "$cli: NOT signed in. Run: $login"; fi
}
signin claude "claude auth login" auth status
signin codex "codex login" login status
