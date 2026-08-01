# prompt-bundles

A modular bash prompt assembled from small segments. It reads a TOML file, renders the current git branch, and shows the previous command's exit code when it is non-zero.

## Quick start

```sh
git clone https://github.com/hespider67/prompt-bundles.git
cd prompt-bundles
./install.sh
exec bash
```

The installer adds one `source` line to `~/.bashrc`. Run it again to verify idempotence; it will not duplicate the hook.

A configured prompt looks like this:

```text
user@host:~/src/app (main*) >
```

The `*` marks a dirty working tree. The exit-code segment appears only after a failed command:

```text
user@host:~/src/app (main) [1] >
```

## How it works

`prompt.bash` defines `prompt_bundle_set_ps1` and registers it through `PROMPT_COMMAND`. The function captures `$?` before running any other command, reads the settings in `config.toml`, then asks each segment for a string. Segment output is plain text; the prompt function joins the pieces.

`git.bash` contains the git branch and dirty-state helpers. It uses `git symbolic-ref`, falling back to `git rev-parse` for detached HEAD checkouts. The module does not run network operations and does not modify repository state.

## Configuration

Edit `config.toml` directly. The file is parsed with a small, flat TOML reader in `prompt.bash`; quoted values and `#` comments are supported.

| Key | Default | Purpose |
| --- | --- | --- |
| `prompt.symbol` | `>` | Final prompt character |
| `prompt.show_git` | `true` | Enable the git segment |
| `prompt.show_exit` | `true` | Show non-zero exit codes |

Set `PROMPT_BUNDLE_CONFIG` to load a different TOML file for one shell:

```sh
PROMPT_BUNDLE_CONFIG=$HOME/.config/prompt-bundles/alt.toml exec bash
```

## Development and tests

The test runner needs `bash`, `git`, and Python 3.11+ for TOML validation. It creates a temporary repository and checks segment output without touching your shell configuration.

```sh
./tests/run.sh
```

Expected output:

```text
ok: config parser
ok: exit segment
ok: git segment
ok: toml file
```

## Limitations

The config reader handles flat tables and string or boolean values. It does not implement arrays, nested tables, or inline tables. Bash 4.4 or newer is recommended because the prompt uses `BASH_SOURCE` and indirect expansion patterns. The prompt is intentionally small; load heavier integrations from separate files after sourcing `prompt.bash`.
