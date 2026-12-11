#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
export PROMPT_BUNDLE_AUTO_ENABLE=false
# shellcheck source=../prompt.bash
source "$root/prompt.bash"

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok: %s\n' "$1"
}

prompt_bundle_apply_config
[[ ${PROMPT_SHOW_GIT:-} == true ]] || fail "config parser"
pass "config parser"

out=$(prompt_bundle_exit_segment 7)
[[ $out == *"[7]"* ]] || fail "exit segment"
pass "exit segment"

out=$(prompt_bundle_exit_segment 0)
[[ -z $out ]] || fail "zero exit segment"
pass "zero exit segment"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git -C "$tmp" init -q
git -C "$tmp" symbolic-ref HEAD refs/heads/test-branch
(
  cd "$tmp" || exit 1
  out=$(prompt_bundle_git_segment)
  [[ $out == *"(test-branch"* ]] || fail "git segment"
)
pass "git segment"

python3 - "$root/config.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)
assert data["prompt"]["show_git"] is True
PY
pass "toml file"

printf 'all checks passed\n'
