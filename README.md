# up

A small [Odin](https://odin-lang.org/) CLI that checks out one or more Git branches and runs `git pull` on each, in order. Useful when you maintain several local branches and want to refresh them without typing checkout/pull for every branch.

## Requirements

- [Odin compiler](https://odin-lang.org/docs/install/) (dev-2026-07 or compatible nightly)
- A Git repository (the tool must be run from a directory that contains a `.git` folder)
- Network access and Git credentials configured for `git pull`

## Build

```bash
odin build . -out:up
```

The binary is written to `./up` (ignored by Git via `.gitignore`).

## Usage

```bash
up <branches>
```

`<branches>` is a **single** argument: a comma-separated list of branch names. The tool processes branches left to right.

```bash
# Update main
up main

# Update main and develop
up main,develop

# Update a feature branch
up feature/auth-refactor
```

For each branch, `up` runs:

1. `git checkout <branch>`
2. `git pull`

If either command fails for a branch, processing stops and later branches are skipped.

### Options

| Flag | Description |
|------|-------------|
| `-h`, `--help` | Show usage and exit |

Running `up` with no arguments, more than one argument, or an unrecognized flag also shows the help message and exits.

## Example session

```text
$ up main,develop
["main", "develop"]
==========================
Switched to branch 'main'
Your branch is up to date with 'origin/main'.
Already up to date.
==========================
Switched to branch 'develop'
Your branch is behind 'origin/develop' by 2 commits, and can be fast-forwarded.
Updating abc1234..def5678
Fast-forward
 ...
==========================
```

## How it works

All logic lives in `main.odin`.

| Function | Role |
|----------|------|
| `parse_args` | Validates CLI input. Accepts exactly one positional argument, splits it on commas, and returns the branch list. Returns `nil` on invalid input or help flags. |
| `git_folder_exists` | Checks that the current working directory contains a `.git` directory. |
| `create_process` | Builds an `os.Process_Desc` that inherits stdin, stdout, and stderr. |
| `exec_cmd` | Starts a subprocess, waits for completion, and reports start/wait failures or non-zero exit codes. |
| `main` | Parses args, verifies the Git repo, then loops over branches running checkout followed by pull. Uses `or_break` to stop the loop when a command fails. |

Process output (checkout messages, pull progress, errors) is streamed directly to the terminal because stdout and stderr are inherited from the parent process.

## Limitations and known gaps

- **Single argument only** — Branch names must be comma-separated in one argument; multiple positional args are rejected.
- **No dry-run or continue-on-error** — Failed checkout or pull aborts the remaining branches.
- **No remote or rebase options** — Always runs plain `git pull` on the current upstream configuration.
- **Working tree** — Uncommitted changes can cause `git checkout` to fail; the tool does not stash or warn ahead of time.

## Project layout

```text
.
├── main.odin    # Entire program
├── LICENSE      # MIT license
├── .gitignore   # Ignores built binary (up), *.txt, *.env
└── README.md
```

## License

MIT — see [LICENSE](LICENSE).
