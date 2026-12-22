#!/usr/bin/env bash
# Installs second-opinion for Claude Code and Codex by linking this folder into both skills folders.
# Also adds a Codex rule that lets only this script run outside Codex's sandbox: Claude's sign-in
# lives outside it, so without the rule Codex cannot ask Claude.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
codex_home=${CODEX_HOME:-$HOME/.codex}
# Codex on Windows sees C:\ paths; Git Bash gives /c/ ones. cygpath exists only on Windows.
winpath() { if command -v cygpath >/dev/null; then cygpath -w "$1"; else printf '%s' "$1"; fi; }

claude_skill="$HOME/.claude/skills/second-opinion"
codex_skill="$codex_home/skills/second-opinion"

# Check both places first, so a name clash changes nothing and allows nothing.
for t in "$claude_skill" "$codex_skill"; do
  if [ -e "$t" ] && ! grep -qx 'name: second-opinion' "$t/SKILL.md" 2>/dev/null; then
    echo "Stopped: $t is something else. Move it and run this again. Nothing was changed." >&2
    exit 1
  fi
done

for t in "$claude_skill" "$codex_skill"; do
  mkdir -p "$(dirname "$t")"
  if [ "$t" -ef "$here" ]; then :  # already linked, or cloned right here
  elif [ -d "$t" ] && [ ! -L "$t" ]; then cp "$here/SKILL.md" "$here/ask" "$t/"  # a copy: Git Bash makes these instead of links
  else ln -sfn "$here" "$t"; fi
  echo "installed $t"
done

mkdir -p "$codex_home/rules"
cat > "$codex_home/rules/second-opinion.rules" <<EOF
# second-opinion: only this script may run outside Codex's sandbox (so Codex can reach Claude's sign-in).
prefix_rule(pattern=["bash", "$(winpath "$codex_skill/ask" | sed 's/\\/\\\\/g')"], decision="allow")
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
