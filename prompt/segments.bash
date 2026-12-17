# shellcheck shell=bash
# Segment helpers for git state and process exit status.

_prompt_git_branch() {
  local branch
  if branch=$(git symbolic-ref --short HEAD 2>/dev/null); then
    printf '%s' "$branch"
    return 0
  fi
  if branch=$(git rev-parse --short HEAD 2>/dev/null); then
    printf '%s' "$branch"
    return 0
  fi
  return 1
}

_prompt_exit_segment() {
  local code=${1:-0}
  if [[ "$code" -eq 0 ]]; then
    return 0
  fi
  printf '%s%s' "${PROMPT_EXIT_PREFIX:-exit:}" "$code"
}
