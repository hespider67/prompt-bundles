# shellcheck shell=bash

prompt_bundle_git_branch() {
  local branch
  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || branch=""
  if [[ -z $branch ]]; then
    branch=$(git rev-parse --short HEAD 2>/dev/null) || branch=""
  fi
  [[ -n $branch ]] || return 0
  printf '%s\n' "$branch"
}

prompt_bundle_git_segment() {
  [[ ${PROMPT_SHOW_GIT:-true} == true ]] || return 0
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0

  local branch
  local dirty
  branch=$(prompt_bundle_git_branch) || return 0
  [[ -n $branch ]] || return 0

  dirty=""
  if ! git diff --quiet --ignore-submodules -- 2>/dev/null; then
    dirty="*"
  fi
  printf '(%s%s) ' "$branch" "$dirty"
}
