# shellcheck shell=bash
# Configuration loader and prompt renderer for the modular prompt.

: "${PROMPT_ROOT:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
PROMPT_CONFIG_FILE="${PROMPT_CONFIG_FILE:-${PROMPT_ROOT}/config/prompt.yml}"

PROMPT_SYMBOL='>'
PROMPT_SEPARATOR=' '
PROMPT_SHOW_GIT='true'
PROMPT_SHOW_EXIT='true'
PROMPT_GIT_PREFIX='git:'
PROMPT_EXIT_PREFIX='exit:'
PROMPT_MAX_BRANCH_LENGTH='32'

_prompt_trim() {
  local value=$1
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

_prompt_unquote() {
  local value=$1
  if [[ "$value" == '"'*'"' ]]; then
    value=${value:1:${#value}-2}
  fi
  printf '%s' "$value"
}

_prompt_load_config() {
  local file=${1:-$PROMPT_CONFIG_FILE}
  local line key value
  [[ -r "$file" ]] || return 0
  while IFS= read -r line; do
    line=$(_prompt_trim "$line")
    [[ -z "$line" || "$line" == '#'* ]] && continue
    [[ "$line" == *:* ]] || continue
    key=$(_prompt_trim "${line%%:*}")
    value=$(_prompt_trim "${line#*:}")
    value=$(_prompt_unquote "$value")
    case "$key" in
      prompt_symbol) PROMPT_SYMBOL=$value ;;
      separator) PROMPT_SEPARATOR=$value ;;
      show_git) PROMPT_SHOW_GIT=$value ;;
      show_exit) PROMPT_SHOW_EXIT=$value ;;
      git_prefix) PROMPT_GIT_PREFIX=$value ;;
      exit_prefix) PROMPT_EXIT_PREFIX=$value ;;
      max_branch_length) PROMPT_MAX_BRANCH_LENGTH=$value ;;
    esac
  done < "$file"
}

_prompt_render() {
  local exit_code=$1
  local branch=${2:-}
  local shown out=''
  if [[ "$PROMPT_SHOW_GIT" == 'true' && -n "$branch" ]]; then
    shown=$branch
    if (( ${#shown} > PROMPT_MAX_BRANCH_LENGTH )); then
      shown="${shown:0:PROMPT_MAX_BRANCH_LENGTH-3}..."
    fi
    out="${PROMPT_GIT_PREFIX}${shown}"
  fi
  if [[ "$PROMPT_SHOW_EXIT" == 'true' && "$exit_code" -ne 0 ]]; then
    [[ -n "$out" ]] && out+="$PROMPT_SEPARATOR"
    out+="${PROMPT_EXIT_PREFIX}${exit_code}"
  fi
  if [[ -n "$out" ]]; then
    printf '%s%s%s ' "$out" "$PROMPT_SEPARATOR" "$PROMPT_SYMBOL"
  else
    printf '%s ' "$PROMPT_SYMBOL"
  fi
}

_prompt_refresh() {
  local exit_code=$?
  local branch=''
  if branch=$(_prompt_git_branch 2>/dev/null); then
    :
  else
    branch=''
  fi
  PS1=$(_prompt_render "$exit_code" "$branch")
}
