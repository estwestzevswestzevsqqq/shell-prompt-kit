#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "${ROOT}/prompt/segments.bash"
# shellcheck source=/dev/null
source "${ROOT}/prompt/render.bash"

pass=0
fail=0

check() {
  local label=$1 expected=$2 actual=$3
  if [[ "$actual" == "$expected" ]]; then
    pass=$((pass + 1))
  else
    printf 'not ok - %s\nexpected: %s\nactual: %s\n' "$label" "$expected" "$actual" >&2
    fail=$((fail + 1))
  fi
}

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

cat > "${tmpdir}/prompt.yml" <<'YAML'
prompt_symbol: "$"
separator: " "
show_git: true
show_exit: true
git_prefix: "br:"
exit_prefix: "code:"
max_branch_length: 8
YAML

PROMPT_CONFIG_FILE="${tmpdir}/prompt.yml"
_prompt_load_config
check "config symbol" '$' "$PROMPT_SYMBOL"
check "config git prefix" 'br:' "$PROMPT_GIT_PREFIX"
check "config max branch" '8' "$PROMPT_MAX_BRANCH_LENGTH"

out=$(_prompt_render 0 feature/very-long-name)
check "git segment" 'br:featu... >' "$out"

out=$(_prompt_render 2 feature/very-long-name)
check "exit segment" 'br:featu... code:2 >' "$out"

out=$(_prompt_render 0 '')
check "plain prompt" '$ ' "$out"

out=$(_prompt_render 0 feature)
check "short branch" 'br:feature >' "$out"

cat > "${tmpdir}/quiet.yml" <<'YAML'
prompt_symbol: ":"
separator: "|"
show_git: false
show_exit: false
git_prefix: "g:"
exit_prefix: "e:"
max_branch_length: 4
YAML

PROMPT_CONFIG_FILE="${tmpdir}/quiet.yml"
_prompt_load_config
out=$(_prompt_render 3 main)
check "quiet prompt" ': ' "$out"

PROMPT_CONFIG_FILE="${tmpdir}/missing.yml"
_prompt_load_config
check "missing config keeps values" ':' "$PROMPT_SYMBOL"

PROMPT_CONFIG_FILE="${ROOT}/config/prompt.yml"
_prompt_load_config
check "default symbol" '>' "$PROMPT_SYMBOL"

printf '%s passed, %s failed\n' "$pass" "$fail"
[[ "$fail" -eq 0 ]]
