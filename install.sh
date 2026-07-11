#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
bashrc=${BASHRC:-"$HOME/.bashrc"}
marker="# prompt-bundles: modular shell prompt"
source_line=$(printf 'source %q' "$repo_dir/prompt.bash")

if [[ ! -f $bashrc ]]; then
  touch "$bashrc"
fi

if grep -Fqx "$source_line" "$bashrc"; then
  printf 'Prompt source already present in %s\n' "$bashrc"
  exit 0
fi

if ! grep -Fqx "$marker" "$bashrc"; then
  printf '\n%s\n' "$marker" >> "$bashrc"
fi
printf '%s\n' "$source_line" >> "$bashrc"
printf 'Added prompt source to %s\n' "$bashrc"
