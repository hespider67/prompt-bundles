# shellcheck shell=bash
# Modular prompt entry point. Source from ~/.bashrc.

PROMPT_BUNDLE_ROOT=${PROMPT_BUNDLE_ROOT:-}
if [[ -z $PROMPT_BUNDLE_ROOT ]]; then
  PROMPT_BUNDLE_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
fi
PROMPT_BUNDLE_CONFIG=${PROMPT_BUNDLE_CONFIG:-$PROMPT_BUNDLE_ROOT/config.toml}

# shellcheck source=git.bash
source "$PROMPT_BUNDLE_ROOT/git.bash"

prompt_bundle_config_value() {
  local section=$1
  local key=$2
  local file=$3
  local default=$4
  local line current value

  if [[ ! -r $file ]]; then
    printf '%s\n' "$default"
    return 0
  fi

  current=""
  while IFS= read -r line; do
    line=${line%%#*}
    line=$(printf '%s' "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    [[ -n $line ]] || continue
    if [[ $line =~ ^\[([a-zA-Z0-9_-]+)\]$ ]]; then
      current=${BASH_REMATCH[1]}
      continue
    fi
    if [[ $current == "$section" && $line =~ ^([a-zA-Z0-9_-]+)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
      if [[ ${BASH_REMATCH[1]} == "$key" ]]; then
        value=${BASH_REMATCH[2]}
        value=$(printf '%s' "$value" | tr -d '"')
        printf '%s\n' "$value"
        return 0
      fi
    fi
  done < "$file"

  printf '%s\n' "$default"
}

prompt_bundle_apply_config() {
  PROMPT_SYMBOL=$(prompt_bundle_config_value prompt symbol "$PROMPT_BUNDLE_CONFIG" '>')
  PROMPT_SHOW_GIT=$(prompt_bundle_config_value prompt show_git "$PROMPT_BUNDLE_CONFIG" true)
  PROMPT_SHOW_EXIT=$(prompt_bundle_config_value prompt show_exit "$PROMPT_BUNDLE_CONFIG" true)
}

prompt_bundle_exit_segment() {
  local code=$1
  [[ $code =~ ^[0-9]+$ ]] || return 0
  [[ ${PROMPT_SHOW_EXIT:-true} == true ]] || return 0
  [[ $code -ne 0 ]] || return 0
  printf '[%s] ' "$code"
}

prompt_bundle_set_ps1() {
  local exit_code=$?
  local exit_seg
  local git_seg
  exit_seg=$(prompt_bundle_exit_segment "$exit_code")
  git_seg=$(prompt_bundle_git_segment)
  PS1="${USER:-user}@${HOSTNAME%%.*}:${PWD} ${git_seg}${PROMPT_SYMBOL} "
}

prompt_bundle_enable() {
  prompt_bundle_apply_config
  case ";${PROMPT_COMMAND:-};" in
    *";prompt_bundle_set_ps1;"*) ;;
    *) PROMPT_COMMAND="prompt_bundle_set_ps1${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
  esac
  prompt_bundle_set_ps1
}

if [[ ${PROMPT_BUNDLE_AUTO_ENABLE:-true} == true ]]; then
  prompt_bundle_enable
fi
