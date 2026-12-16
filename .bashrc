# shellcheck shell=bash
# Entry point for the modular Bash prompt. Source this file from ~/.bashrc.

PROMPT_ROOT="${PROMPT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
if [[ -r "${PROMPT_ROOT}/prompt/segments.bash" ]]; then
  # shellcheck source=/dev/null
  source "${PROMPT_ROOT}/prompt/segments.bash"
fi
if [[ -r "${PROMPT_ROOT}/prompt/render.bash" ]]; then
  # shellcheck source=/dev/null
  source "${PROMPT_ROOT}/prompt/render.bash"
fi

if declare -F _prompt_load_config >/dev/null 2>&1; then
  _prompt_load_config
fi

if [[ $- == *i* ]] && declare -F _prompt_refresh >/dev/null 2>&1; then
  case "${PROMPT_COMMAND:-}" in
    *_prompt_refresh*) ;;
    '') PROMPT_COMMAND='_prompt_refresh' ;;
    *) PROMPT_COMMAND="_prompt_refresh;${PROMPT_COMMAND}" ;;
  esac
fi
