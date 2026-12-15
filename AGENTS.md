# No cargo culting

Before finalising any change, review every modification and remove anything that is not strictly necessary to accomplish the task. Include only code changes that are absolutely essential — nothing that is merely "safe," defensive, idiomatic-by-habit, or copied from surrounding patterns without a concrete reason. Do not add flags, arguments, error handling, comments, fallbacks, abstractions, or refactors that the task does not require. If a line is not load-bearing for the requested outcome, delete it.

Apply this rule at write-time, not just review-time. Before writing any guard, check, fallback, error handler, edge-case branch, or extra flag, you must be able to name a concrete scenario in the current project where its absence would cause a real failure. "Seems safer", "more robust", "handles the edge case", or "just in case" are not valid justifications — if that is the only reason, omit the code. If pushed to reconsider a piece of logic, do not default to making it more defensive; the correct response is usually to make it simpler, not more guarded.

---

# Inferring state from the running system

Never write a state file when the state can be inferred on demand from the running state of the system. If what you would persist — which corner a floating window sits at, which workspace is focused, whether a service is running — can be queried from the kernel, window manager, systemd, the filesystem, or any process's observable state, query it on every invocation instead of caching it to disk. Only persist when the truth lives nowhere else.

A read from the live system is current by definition; a cached file is not. Stale state files cause silent desync bugs — the cache claims the window is at corner 2 while it was dragged elsewhere with the mouse, or claims a daemon is alive when it has crashed. The cost of one query at invocation time is almost always negligible compared to debugging drift.

---

# Environment overview

- The main entrypoint for the desktop environment is `$HOME/.config/scripts/startup.sh`. Scripts for interrogating and controlling the environment are located at `$HOME/.config/scripts/`.
- Never kill the tmux server. Every desktop service is launched as a tmux session by `startup.sh` and they all share a single tmux server, so `tmux kill-server`, `pkill tmux`, `killall tmux`, or any equivalent will terminate every running service at once. To stop or restart a single service, target its session by name (e.g. `tmux kill-session -t <name>`) — never the server.
- Each application on the system has its files managed by `vcsh`, and a tracked file can live at any path under `$HOME` — config files (e.g. `.config/i3/config`, `.ssh/config`), executables and wrapper scripts (e.g. `.local/bin/tailscaled`), or anywhere else. Use `vcsh list` to see tracked repos and `vcsh <repo> ls-files $HOME` to check what files belong to a given program. To find which repo tracks a given file, use `vcsh which <path>`, e.g. `vcsh which ~/.local/bin/tailscaled`. A leading `~/` or `$HOME/` is stripped automatically, so `vcsh which .local/bin/tailscaled` works equivalently.
- Before claiming a file under `$HOME` is or is not vcsh-tracked, always run `vcsh which <path>` to verify. Never infer tracking status from the path — vcsh can track anything under `$HOME`, not only `.config/`-style locations, so paths like `.local/bin/foo` or `.<appname>` may also be tracked.
- When modifying vcsh-tracked files, always ask the user if they would like the changes committed to the program's vcsh repo.
- Before staging a commit, inspect the diff (`vcsh <repo> diff` or `git diff`) and stage only the hunks made in the current task. Do not use `git add --patch` (or `vcsh <repo> add --patch`) — it is interactive and will block in this environment. When a file contains modifications you did not make, hard-reset it to a clean baseline commit (`git checkout <commit> -- <file>` or `vcsh <repo> reset --hard <commit>`), re-apply each set of changes via a surgical-edit mechanism (Edit in Claude Code, or `git apply` with a heredoc'd unified diff in any shell-based harness), and commit each separately. Never run `vcsh <repo> add <file>` or `git add <file>` without first confirming the file contains only your changes — bundling unrelated modifications into a commit pollutes the history and produces misleading commit messages.
- After committing to a vcsh dotfiles repo or this repository, always push immediately.
- Never use `git push --force`. Use `git push --force-with-lease` instead — it refuses to push if the remote ref has moved since your last fetch, preventing accidental clobbering of work pushed from elsewhere. Before any force-push, run `git fetch` so the lease check has accurate state, and run `git log origin/<branch>..HEAD` and `git log HEAD..origin/<branch>` to inspect exactly what you're about to keep and replace.
- When forking a project, clone it to `$HOME/repositories/sabrehagen/`.
- When creating a new dotfiles repo on GitHub, set its description to `dotfiles <program-name>` in all lowercase.

---

# Shell scripting conventions

- Always use `$HOME`, never `~`, when referring to the home directory in scripts and config files.
- Always use terse kebab-case for commit messages (2-4 words max). Never use the word "add" — just name the thing (e.g. `my-config`, not `add-my-config`). Prefix removals with `no-` (e.g. `no-my-config`). Keep messages as short as possible (e.g. `man-colours`, not `fix-man-page-colours-groff-no-sgr`).
- Always use `jq` for JSON parsing in shell scripts. Never use `python3` or `python` for JSON parsing.
- Use full-name command line arguments (e.g. `--interactive`, `--recursive`, `--force`) instead of single-letter flags (e.g. `-i`, `-r`, `-f`). Long-form flags are self-documenting and easier to read, especially in scripts and Dockerfiles. Exception: always use `rm -rf`, never `rm --force --recursive`.
- When passing arguments to long-form flags, use the space form (`--flag value`), not the equals form (`--flag=value`). Both are accepted by `getopt_long` for required arguments, so this is a style choice — pick the space form for visual consistency with short flags (`-n 1`) and to keep argument values free of inline `=` characters. **Known exceptions — these flags take an *optional* argument and require the equals form. Never rewrite them to the space form, it will silently break:** `git diff --color=always`, `grep --color=auto`, `ls --color=auto`.
- Maintain alphabetical ordering when adding to or modifying ordered lists such as program arguments, package installs in Dockerfiles, aliases, program start order, and config options. When inserting new entries, place them in the correct alphabetical position. If a list is not yet alphabetical, don't reorder it unless asked — but new additions should go in the correct alphabetical spot relative to neighbours.
- In Dockerfiles, always use `nala` instead of `apt-get` for package installs, except for the bootstrap step that installs nala itself. Always run `nala update` before `nala install` in every `RUN` block that installs packages. Never pass `--assume-yes` to `nala install` — it is already set in the nala config.
- Never install a package that has already been installed earlier in the Dockerfile.
- In the Dockerfile, all application `RUN` blocks after the "Install desktop environment core utilities" block must be in alphabetical order by application name. Each block must be preceded by a comment of the form `# Install <appname>` where `<appname>` is lowercase — no other wording. When adding a new install block, find the correct alphabetical position among the existing blocks.
- Avoid using quotes where possible. When quotes are required, prefer single quotes over double quotes.
- Never test a variable with `[ -n "$VAR" ]` or `test -n "$VAR"` — the double quotes only exist to guard against word-splitting an empty expansion, which means the construct itself is wrong. Use `test ${VAR:+x}` instead: the parameter expansion produces either `x` or nothing, never whitespace or metacharacters, so no quoting is needed and the test stays POSIX-compatible. Apply the same reasoning to any other `[ ... "$VAR" ... ]` pattern — if quotes are there to defend against expansion hazards, replace the construct with a parameter-expansion form that has no hazards.
- Never prefix `bash` (or any interpreter) when invoking a script that already has a shebang (`#!/bin/bash`, etc.). Just call the script directly (e.g. `./script.sh`, not `bash script.sh`).
- Never add `set -o pipefail`, `set -e`, or similar shell options that the execution environment already sets. GitHub Actions `run:` steps use `bash -e -o pipefail` by default — do not duplicate these.
- Never use parenthetical asides in comments. Write one clear statement instead (e.g. `# Build step timings for each Dockerfile RUN instruction`, not `# Build step timings (per Dockerfile RUN instruction)`).
- Keep shell script comments short and high-level — describe the intent of the step in a single terse phrase, not the mechanics. Match the brevity of surrounding comments in files like `environment.sh`, `start.sh`, `build.sh` (e.g. `# Copy local state to desktop environment state volume`, not `# Stream a tar of the source path out of the running container and extract it into the named volume, preserving ownership and overwriting existing files`).

---

# GitHub Actions workflow conventions

- In GitHub Actions expressions, `||` already handles falsy/empty values. Do not use redundant `!= ''` checks — write `${{ secrets.MY_SECRET || github.token }}`, not `${{ secrets.MY_SECRET != '' && secrets.MY_SECRET || github.token }}`.
- Prefer ternary expressions (`${{ condition && 'a' || 'b' }}`) over duplicate conditional steps when only a parameter value differs between runner types.
- Keep reusable logic (e.g. runner selection) in standalone `workflow_call` workflows under `.github/workflows/` so it can be shared across all workflow files.

---

# Testing changes before finishing

Before telling the user a task is complete, always verify the change is correct by testing it. For Dockerfile changes:

1. Add `RUN exit 123` immediately after the `RUN` step being added or modified.
2. Run `docker/scripts/build.sh`.
3. Confirm the build exits with code 123 — this proves the preceding step succeeded and Docker reached the sentinel.
4. Remove the `RUN exit 123` line.
5. Ask the user if they want to commit the changes, and quote the exact commit message you will use (kebab-case, 2-4 words per the shell scripting conventions). Do not commit without confirmation.

Do not report a fix as complete until you have evidence the fix works.

---

# Adding a New Program to the Desktop Environment

This document describes the exact steps required to add a new program that is built from source to the desktop environment. Follow every step in order. All additions must be inserted in alphabetical order within their respective file.

The example program used throughout is `myprog`, installed from source to `$DESKTOP_ENVIRONMENT_SOURCE_HOME/myprog`. Substitute the real program name and repository URL as appropriate.

---

## Naming conventions

- The environment variable name is derived from the program's directory name under `$DESKTOP_ENVIRONMENT_SOURCE_HOME`, uppercased, with hyphens replaced by underscores.
- Example: directory `myprog` → variable `DESKTOP_ENVIRONMENT_SOURCE_MYPROG`
- Example: directory `my-prog` → variable `DESKTOP_ENVIRONMENT_SOURCE_MY_PROG`

---

## Step 1 — `docker/scripts/environment.sh`

Add one line to the "Desktop environment application source volumes" block, in alphabetical order among the other `DESKTOP_ENVIRONMENT_SOURCE_*` lines:

```sh
echo export DESKTOP_ENVIRONMENT_SOURCE_MYPROG=$DESKTOP_ENVIRONMENT_SOURCE_HOME/myprog
```

The block already begins with `DESKTOP_ENVIRONMENT_SOURCE_HOME` and is followed by the per-application lines. Do not change the `DESKTOP_ENVIRONMENT_SOURCE_HOME` line. The new line must follow the exact form of the surrounding lines — no quotes, no spaces around `=`.

---

## Step 2 — `docker/scripts/build.sh`

Add one `--build-arg` line inside the `docker build` invocation, in alphabetical order among the other `DESKTOP_ENVIRONMENT_SOURCE_*` build-arg lines:

```sh
  --build-arg DESKTOP_ENVIRONMENT_SOURCE_MYPROG=$DESKTOP_ENVIRONMENT_SOURCE_MYPROG \
```

The line uses two leading spaces, the `--build-arg` flag, `VAR=value` with no quotes, and a trailing ` \`. Place it alphabetically among the existing source build-arg lines, before `--file`.

---

## Step 3 — `docker/Dockerfile`

Two additions are required at the head of the Dockerfile, both in alphabetical order among the existing `DESKTOP_ENVIRONMENT_SOURCE_*` entries.

**3a.** Add one `ARG` line in the `ARG` block (before `ARG DESKTOP_ENVIRONMENT_USER`):

```dockerfile
ARG DESKTOP_ENVIRONMENT_SOURCE_MYPROG
```

**3b.** Add one `ENV` line in the `ENV` block immediately following the `ARG` block:

```dockerfile
ENV DESKTOP_ENVIRONMENT_SOURCE_MYPROG=$DESKTOP_ENVIRONMENT_SOURCE_MYPROG
```

The `ARG` lines have no default value and no `=`. The `ENV` lines assign the build arg of the same name to the environment variable of the same name. Both blocks are sorted alphabetically.

---

## Step 4 — `.github/workflows/build.yml` and `.github/workflows/build-from-dotfiles.yml`

No changes are required in the workflow files. Both workflows contain an "Export build args" step that runs `docker/scripts/environment.sh` dynamically with `DESKTOP_ENVIRONMENT_USER` and `DESKTOP_ENVIRONMENT_GITHUB_USER` set, passing all variables it produces to the Docker build automatically. Adding the variable to `environment.sh` in Step 1 is sufficient for it to be picked up here.

---

## Step 5 — `docker/scripts/start.sh`

Add one `--volume` line inside the `docker run` invocation, in alphabetical order among the other `DESKTOP_ENVIRONMENT_SOURCE_*` volume lines:

```sh
  --volume DESKTOP_ENVIRONMENT_SOURCE_MYPROG:$DESKTOP_ENVIRONMENT_SOURCE_MYPROG \
```

The left side of `:` is the Docker named volume (the bare variable name). The right side is the container-internal mount path (the expanded variable). Two leading spaces, trailing ` \`.

---

## Step 6 — `docker/Dockerfile` install block

Add a `RUN` block for the program in alphabetical order among the other install blocks. Use `$DESKTOP_ENVIRONMENT_SOURCE_MYPROG` wherever the source directory is referenced — never hardcode the path. Follow the style of surrounding blocks exactly: one `RUN` instruction per logical install unit, steps joined with ` && \`, two-space indentation.

Example:

```dockerfile
# Install myprog
RUN git clone --depth 1 --single-branch https://github.com/example/myprog $DESKTOP_ENVIRONMENT_SOURCE_MYPROG && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_MYPROG && \
  make && \
  make install
```

---

## Step 7 — `$HOME/.config/scripts/startup.sh` (daemon/startup services only)

If the program needs to run as a background daemon or startup service inside the container, add a tmux session block in alphabetical order among the other startup entries. Use `$DESKTOP_ENVIRONMENT_SOURCE_MYPROG` for any path references to the program's source directory.

```sh
# Start myprog
tmux new-session \
  -d \
  -s myprog \
  $DESKTOP_ENVIRONMENT_SOURCE_MYPROG/myprog \
  2>/dev/null
```

Rules:
- The comment `# Start <name>` immediately precedes the `tmux new-session` call with no blank line between them.
- `-d` and `-s <session-name>` are on their own lines, indented two spaces.
- The command and its arguments each go on their own line, indented two spaces.
- `2>/dev/null` is always the last line of the block.
- A blank line separates each block.
- If the service should only run when secrets are present, wrap it in `if [ $SECRETS_EXIST -eq 0 ]; then ... fi` as shown in the existing `screenpipe-ui` block.
- Skip this step entirely if the program is not a daemon or startup service.

---

## Step 8 — Persist application state (all stateful applications)

Applications write state (configuration, databases, caches that must survive container restarts) to paths under the user's home directory. That path must be mounted as a named Docker volume so it persists across container restarts.

### 8a — Determine the state directory

Run the application inside a temporary isolated container built from the desktop environment image and trace which paths under `$HOME` it creates or writes to on first launch. The recommended technique is `strace`:

```sh
strace -f -e trace=openat,mkdir -o /tmp/myprog-trace.txt myprog
grep -E 'O_WRONLY|O_RDWR|O_CREAT|mkdir' /tmp/myprog-trace.txt \
  | grep "$HOME"
```

Inspect the output to identify the top-level directories under `$HOME` where the application writes. Look separately for:

- **State** — persistent configuration and data the application must retain across restarts. Common locations:

  | Pattern | Example |
  |---|---|
  | `$HOME/.config/<appname>` | `$HOME/.config/transmission` |
  | `$HOME/.local/share/<appname>` | `$HOME/.local/share/TelegramDesktop` |
  | `$HOME/.<appname>` | `$HOME/.thunderbird` |

- **Cache** — regenerable data written under `$HOME/.cache/<appname>`. Only relevant if the application actually writes there.

Choose the most specific single directory for each that captures all writes without over-mounting large unrelated trees. If the application follows XDG conventions, prefer `$HOME/.config/<appname>` for state and `$HOME/.cache/<appname>` for cache.

### 8b — `docker/scripts/environment.sh` (state)

Add one line to the "Desktop environment application state volumes" block, in alphabetical order among the other `DESKTOP_ENVIRONMENT_STATE_*` lines. Use `$DESKTOP_ENVIRONMENT_USER_HOME` as the base — never hardcode `/home/<user>`:

```sh
echo export DESKTOP_ENVIRONMENT_STATE_MYPROG=$DESKTOP_ENVIRONMENT_USER_HOME/.config/myprog
```

The new line must follow the exact form of the surrounding lines — no quotes, no spaces around `=`.

### 8c — `docker/scripts/environment.sh` (cache — only if the application writes to `$HOME/.cache`)

If the strace output shows writes under `$HOME/.cache`, also add one line to the "Desktop environment application cache volumes" block, in alphabetical order among the other `DESKTOP_ENVIRONMENT_CACHE_*` lines:

```sh
echo export DESKTOP_ENVIRONMENT_CACHE_MYPROG=$DESKTOP_ENVIRONMENT_USER_HOME/.cache/myprog
```

Skip this step entirely if the application does not write to `$HOME/.cache`.

### 8d — `docker/scripts/start.sh` (state)

Add one `--volume` line inside the `docker run` invocation, in alphabetical order among the other `DESKTOP_ENVIRONMENT_STATE_*` volume lines, after all `DESKTOP_ENVIRONMENT_SOURCE_*` volumes:

```sh
  --volume DESKTOP_ENVIRONMENT_STATE_MYPROG:$DESKTOP_ENVIRONMENT_STATE_MYPROG \
```

The left side of `:` is the Docker named volume (the bare variable name). The right side is the container-internal mount path (the expanded variable). Two leading spaces, trailing ` \`.

### 8e — `docker/scripts/start.sh` (cache — only if step 8c was performed)

If a cache variable was added in step 8c, also add one `--volume` line in alphabetical order among the other `DESKTOP_ENVIRONMENT_CACHE_*` volume lines:

```sh
  --volume DESKTOP_ENVIRONMENT_CACHE_MYPROG:$DESKTOP_ENVIRONMENT_CACHE_MYPROG \
```

Skip this step entirely if step 8c was skipped.

---

## vcsh dotfiles repos — gitconfig filter rules

When adding a `diff`/`filter` driver to `$HOME/.gitconfig` for a vcsh repo, always also track the repo's attributes file inside that same vcsh repo. The attributes file lives at:

```
$HOME/.config/vcsh/repo.d/<repo-name>.git/info/attributes
```

**Always use `**/` prefix on patterns** in the attributes file. Exact paths like `.config/i3/config` will not be matched by git — patterns must use `**/` to resolve correctly (e.g. `**/.config/i3/config`). Verify with `vcsh <repo> check-attr filter diff -- <path>` — if it returns `unspecified`, the pattern is wrong.

After the filter and attributes file are in place, you must re-stage the tracked files once. This both writes the normalized content to the index and refreshes git's stat cache so subsequent status checks see the file as clean:

```sh
vcsh <repo-name> add <file>
vcsh <repo-name> commit -m "apply-<filter-name>-clean-filter-to-<file>"
vcsh <repo-name> push
```

After creating the attributes file, add and commit it:

```sh
vcsh <repo-name> add $HOME/.config/vcsh/repo.d/<repo-name>.git/info/attributes
vcsh <repo-name> commit -m "track-attributes-file"
vcsh <repo-name> push
```

See `dotfiles-cursor` and `dotfiles-i3` for examples.

### How it works

**`filter.clean`** — runs when a file is staged. The sed command normalizes the volatile values before git stores the content in the index. So `gaps inner 20` becomes `gaps inner 0` in the index, regardless of what the working tree has.

**`filter.smudge`** — runs when a file is checked out. `cat` means pass-through — nothing is substituted back, so the file lands on disk exactly as stored in the repo (with the normalized values).

**`diff.textconv`** — runs when producing diff output. Applies the same normalization so that `git diff` and `git show` never surface these values as changes either.

The attributes file wires the named drivers to specific files. Each line is a glob pattern followed by an attribute assignment. Git reads this file from `info/attributes` (repo-local, not subject to normal `.gitattributes` worktree lookup) and applies the matching diff/filter driver whenever it operates on those paths.

**Why it silences `git status`** — status considers a file modified if `clean(worktree content) != index content`. Once you stage the file with the clean filter active, the index holds the normalized version. On every subsequent status check, git applies the clean filter to the working tree content and compares — both sides normalize to the same value, so the file disappears from status. After setting up the filter and attributes file, you must stage and commit the tracked files once to write the normalized content into the index:

```sh
vcsh <repo-name> add <file>
vcsh <repo-name> commit -m "apply-<filter-name>-clean-filter-to-<file>"
vcsh <repo-name> push
```
