#!/usr/bin/env bash
# Tests ask against fake codex and claude. Run: bash test.sh
set -u
ASK="$(cd "$(dirname "$0")" && pwd)/ask"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/codex"
export PATH="$T/bin:/usr/bin:/bin" CODEX_HOME="$T/codex" CALLS="$T/calls"
unset ASK_DEPTH
printf '{"models":[{"slug":"gpt-6-sol"},{"slug":"gpt-6.2-sol"},{"slug":"gpt-6.1-sol"},{"slug":"gpt-6.3-astra"}]}' > "$CODEX_HOME/models_cache.json"

# Fakes record their args and ASK_DEPTH, and answer with the question they got on stdin.
cat > "$T/bin/codex" <<'EOF'
#!/usr/bin/env bash
[ "$1 $2" = "login status" ] && { [ -n "${FAKE_SIGNED_OUT:-}" ] && exit 1; exit 0; }
printf '%s ' "$@" > "$CALLS"; echo "depth=$ASK_DEPTH" >> "$CALLS"
out=""; prev=""; for a in "$@"; do [ "$prev" = -o ] && out=$a; prev=$a; done
q=$(cat); [ -n "${FAKE_FAIL:-}" ] && { echo boom >&2; exit 7; }
printf 'codex:%s' "$q" > "$out"
EOF
cat > "$T/bin/claude" <<'EOF'
#!/usr/bin/env bash
[ "$1 $2" = "auth status" ] && { [ -n "${FAKE_SIGNED_OUT:-}" ] && exit 1; exit 0; }
printf '%s ' "$@" > "$CALLS"; echo "depth=$ASK_DEPTH" >> "$CALLS"
printf 'claude:%s\n' "$(cat)"
EOF
chmod +x "$T/bin/codex" "$T/bin/claude"

fails=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }

out=$("$ASK" ChatGPT 'is "x" -right?')
check "chatgpt goes to codex, quotes and dashes survive" '[ "$out" = "codex:is \"x\" -right?" ]'
check "codex runs read-only with no model" 'grep -q -- "--sandbox read-only" "$CALLS" && ! grep -q -- " -m " "$CALLS"'
check "child gets ASK_DEPTH=1" 'grep -q "depth=1" "$CALLS"'

"$ASK" Sol q >/dev/null
check "sol picks newest sol" 'grep -q -- "-m gpt-6.2-sol" "$CALLS"'
"$ASK" gpt-6-sol q >/dev/null
check "exact slug is kept" 'grep -q -- "-m gpt-6-sol " "$CALLS"'
"$ASK" nope q 2>"$T/err"; code=$?
check "unknown name fails and lists models" '[ $code -eq 2 ] && grep -q gpt-6.3-astra "$T/err"'

out=$(echo "from stdin" | "$ASK" Opus -)
check "opus goes to claude with model, stdin works" '[ "$out" = "claude:from stdin" ] && grep -q -- "--model opus" "$CALLS"'
"$ASK" claude q >/dev/null
check "claude has no model flag" '! grep -q -- "--model" "$CALLS"'

mv "$CODEX_HOME/models_cache.json" "$T/cache"
"$ASK" sol q 2>/dev/null; code=$?
check "short name without a model list fails clearly" '[ $code -eq 2 ]'
"$ASK" gpt-6.2-sol q >/dev/null
check "full name works without a model list" 'grep -q -- "-m gpt-6.2-sol" "$CALLS"'
mv "$T/cache" "$CODEX_HOME/models_cache.json"

ASK_DEPTH=1 "$ASK" sol q 2>/dev/null; code=$?
check "nested ask is refused" '[ $code -eq 3 ]'
FAKE_FAIL=1 "$ASK" codex q 2>"$T/err"; code=$?
check "codex failure is reported with its exit code" '[ $code -eq 7 ] && grep -q boom "$T/err"'
FAKE_SIGNED_OUT=1 "$ASK" sol q 2>"$T/err"; code=$?
check "signed-out codex is caught before asking" '[ $code -eq 4 ] && grep -q "codex login" "$T/err"'
FAKE_SIGNED_OUT=1 "$ASK" opus q 2>"$T/err"; code=$?
check "signed-out claude is caught before asking" '[ $code -eq 4 ] && grep -q "claude auth login" "$T/err"'
"$ASK" codex "" 2>/dev/null; code=$?
check "empty question is refused" '[ $code -eq 2 ]'

[ $fails -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
