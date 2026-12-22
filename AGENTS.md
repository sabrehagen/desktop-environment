# No cargo culting

Include only changes strictly necessary for the task — no "safe", defensive, idiomatic-by-habit, or copied-from-neighbours code, flags, arguments, error handling, comments, fallbacks, abstractions, or refactors. Apply this at both write-time and review-time: before adding any guard, check, fallback, error handler, edge-case branch, or extra flag, you must be able to name a concrete scenario in this project where its absence causes a real failure ("seems safer", "more robust", or "just in case" are not valid). When pushed to reconsider logic, simplify rather than make it more defensive; before finalising, delete every line that is not load-bearing.

---

# Inferring state from the running system

Never write a state file when the state can be inferred on demand from the running system — kernel, window manager, systemd, filesystem, or observable process state. Query live state on every invocation instead of caching to disk; only persist when the truth lives nowhere else.

---

# Environment

- The desktop environment runs inside a Docker container on a host, though agents may run either inside the container or directly on the host (check `test -f /.dockerenv`). Only use `$HOME/.config/scripts/host-ssh.sh` (or `host-ssh-tty.sh`, `host-scp.sh`) from inside the container; from the host, run host commands directly and container commands via `docker exec desktop-environment`. Inside the container, interact with the host Docker daemon via the mounted `/var/run/docker.sock`.
- Main entrypoint: `$HOME/.config/scripts/startup.sh`. Environment interrogation and control scripts live in `$HOME/.config/scripts/`.
- Never kill the tmux server (`tmux kill-server`, `pkill tmux`, `killall tmux`, etc.) — all desktop services share one tmux server launched by `startup.sh`. Target a single service by session name (`tmux kill-session -t <name>`).
- When a new volume has been added, run `docker/scripts/volume-chown.sh` before `docker/scripts/restart.sh` (or `start.sh`) so it is owned by the user before container services start writing to it; skip it on routine restarts.
- Clone forked projects to `$HOME/repositories/sabrehagen/`.

---

# Git and vcsh

- Application files are managed by `vcsh` and can live anywhere under `$HOME` (`.config/...`, `.local/bin/...`, `.ssh/...`, `.<appname>`, etc.). Use `vcsh list` and `vcsh <repo> ls-files $HOME`, and always run `vcsh which <path>` (a leading `~/` or `$HOME/` is stripped automatically) before claiming a file is or is not tracked — never infer tracking status from the path.
- Commit messages: terse kebab-case, 2–4 words max. Never use "add" — name the thing (`my-config`, not `add-my-config`). Prefix removals with `no-` (`no-my-config`). Keep as short as possible (`man-colours`, not `fix-man-page-colours-groff-no-sgr`).
- Before staging, inspect `git diff` or `vcsh <repo> diff` and stage only hunks from the current task. Never use interactive `--patch`. If a file contains unrelated modifications, hard-reset it to a clean baseline (`git checkout <commit> -- <file>` or `vcsh <repo> reset --hard <commit>`), re-apply each set of changes surgically, and commit them separately. Never stage a file without confirming it contains only your changes.
- Push immediately after committing to a vcsh dotfiles repo or this repository, and explicitly state in your response that you committed and pushed, quoting the commit message.
- Never use `git push --force`. Run `git fetch`, inspect `git log origin/<branch>..HEAD` and `git log HEAD..origin/<branch>`, then use `git push --force-with-lease`.
- New dotfiles repos on GitHub: set description to `<program-name> dotfiles` in all lowercase. If the repo contains secrets, create it as private and add it to `$HOME/.config/scripts/clone-secrets.sh`; otherwise create it as public and add it to `$HOME/.dotfiles-bootstrap.sh`.
- When adding a `diff`/`filter` driver to `$HOME/.gitconfig` for a vcsh repo:
  - Track `$HOME/.config/vcsh/repo.d/<repo-name>.git/info/attributes` in that same vcsh repo.
  - Prefix all patterns in the attributes file with `**/` (exact paths like `.config/i3/config` do not match). Verify with `vcsh <repo> check-attr filter diff -- <path>` — `unspecified` means the pattern is wrong.
  - After enabling the filter and attributes file, re-stage and commit the affected tracked files once so the index holds normalized content (plus commit the attributes file). See `dotfiles-cursor` and `dotfiles-i3` for examples.

---

# Shell conventions

- Always use `$HOME`, never `~`, in scripts and config files.
- Always use `jq` for JSON parsing in shell scripts, never `python3` or `python`.
- Use long-form flags (`--interactive`, `--recursive`, `--force`) instead of single-letter flags (`-i`, `-r`, `-f`). Exceptions: always use `rm -rf`, `mkdir -p`, `aria2c -o`, and short flags for `curl` and `ln`.
- Pass arguments to long-form flags with space (`--flag value`), not equals (`--flag=value`). Known exceptions — optional-argument flags that silently break with space: `git diff --color=always`, `grep --color=auto`, `ls --color=auto`.
- Maintain alphabetical order in ordered lists (program arguments, Dockerfile package installs, aliases, startup order, config options). Do not reorder existing unsorted lists unless asked; insert new entries alphabetically relative to neighbours.
- Avoid quotes where possible; prefer single quotes over double quotes when required.
- Use `$VAR`, not `${VAR}`, unless braces are required (parameter expansion like `${VAR:+x}`, adjacent characters, or a config parser that only expands `${VAR}`).
- Never test variables with `[ -n "$VAR" ]` or `test -n "$VAR"` — use `test ${VAR:+x}` (no quotes needed, POSIX-compatible). Apply the same reasoning to other `[ ... "$VAR" ... ]` patterns: replace with a parameter-expansion form that avoids expansion hazards rather than quoting around them.
- Never prefix an interpreter (`bash`, etc.) when invoking a script with a shebang — call it directly (`./script.sh`).
- Never add `set -e`, `set -o pipefail`, or similar options already set by the execution environment (e.g. GitHub Actions `run:` steps use `bash -e -o pipefail` by default).
- Keep shell comments short and high-level — describe intent in a terse phrase, not mechanics, matching `environment.sh`, `start.sh`, and `build.sh`. Never use parenthetical asides in comments.

---

# Dockerfile and testing

- Always use `nala` instead of `apt-get` in Dockerfiles, except the bootstrap step installing `nala`. Run `nala update` before `nala install` in every `RUN` block that installs repository packages, but do not run `nala update` before `nala install ./<file>.deb`. Never pass `--assume-yes` (already in nala config).
- Never install a package already installed earlier in the Dockerfile.
- Keep all application `RUN` blocks after `Install desktop environment core utilities` in alphabetical order by lowercase application name, each preceded by `# Install <appname>` (exact wording).
- Always verify changes by testing before reporting completion. For Dockerfile changes:
  1. Add `RUN exit 123` immediately after the added or modified `RUN` step.
  2. Run `docker/scripts/build.sh` and confirm it exits with code 123.
  3. Remove `RUN exit 123`.

---

# GitHub Actions conventions

- `||` already handles falsy/empty values — write `${{ secrets.MY_SECRET || github.token }}`, not redundant `!= ''` checks.
- Prefer ternary expressions (`${{ condition && 'a' || 'b' }}`) over duplicate conditional steps when only a parameter differs between runner types.
- Keep reusable logic (e.g. runner selection) in standalone `workflow_call` workflows under `.github/workflows/`.

---

# Adding a new program

Follow these steps in order for a source-built program (using `myprog` as the example). Insert all entries alphabetically in their respective blocks, matching surrounding formatting (2-space indent, no quotes, trailing ` \`).

- **Variable name:** uppercase directory name under `$DESKTOP_ENVIRONMENT_SOURCE_HOME`, hyphens to underscores (e.g. `my-prog` → `DESKTOP_ENVIRONMENT_SOURCE_MY_PROG`).
- **Workflows:** no changes needed in `.github/workflows/build.yml` or `build-from-dotfiles.yml` — both source `docker/scripts/environment.sh` dynamically.

### 1. Source wiring

1. **`docker/scripts/environment.sh`** (under `Desktop environment application source volumes`, after `DESKTOP_ENVIRONMENT_SOURCE_HOME`):
   ```sh
   echo export DESKTOP_ENVIRONMENT_SOURCE_MYPROG=$DESKTOP_ENVIRONMENT_SOURCE_HOME/myprog
   ```
2. **`docker/scripts/build.sh`** (`docker buildx build`, before `--file`):
   ```sh
     --build-arg DESKTOP_ENVIRONMENT_SOURCE_MYPROG=$DESKTOP_ENVIRONMENT_SOURCE_MYPROG \
   ```
3. **`docker/Dockerfile`** — add `ARG` (before `ARG DESKTOP_ENVIRONMENT_USER`) and `ENV` in the header blocks, plus a single install `RUN` block using `$DESKTOP_ENVIRONMENT_SOURCE_MYPROG` (never hardcode the path; join commands with ` && \`, 2-space indent):
   ```dockerfile
   ARG DESKTOP_ENVIRONMENT_SOURCE_MYPROG
   ENV DESKTOP_ENVIRONMENT_SOURCE_MYPROG=$DESKTOP_ENVIRONMENT_SOURCE_MYPROG

   # Install myprog
   RUN git clone --depth 1 --single-branch https://github.com/example/myprog $DESKTOP_ENVIRONMENT_SOURCE_MYPROG && \
     cd $DESKTOP_ENVIRONMENT_SOURCE_MYPROG && \
     make && \
     make install
   ```
4. **`docker/scripts/start.sh`** (`docker run`, source volumes):
   ```sh
     --volume DESKTOP_ENVIRONMENT_SOURCE_MYPROG:$DESKTOP_ENVIRONMENT_SOURCE_MYPROG \
   ```

### 2. Startup service (daemons only)

Add a tmux block to `$HOME/.config/scripts/startup.sh` separated by blank lines (no blank line between `# Start <name>` and `tmux new-session`, one argument per line indented 2 spaces, `2>/dev/null` last). If secrets are required, wrap in `if [ $SECRETS_EXIST -eq 0 ]; then ... fi` like `screenpipe-ui`:

```sh
# Start myprog
tmux new-session \
  -d \
  -s myprog \
  $DESKTOP_ENVIRONMENT_SOURCE_MYPROG/myprog \
  2>/dev/null
```

### 3. Persistent state and cache (stateful apps only)

Never persist secrets in Docker state volumes — secrets must not exist on disk until `$HOME/.config/scripts/clone-secrets.sh` is run. Store secrets in a private `dotfiles-*` vcsh repo cloned by `clone-secrets.sh` instead, and gate any dependent service in `$HOME/.config/scripts/startup.sh` on `SECRETS_EXIST`.

1. Run the app in a temporary container to find write paths under `$HOME`:
   ```sh
   strace --follow-forks --trace openat,mkdir --output /tmp/myprog-trace.txt myprog
   grep --extended-regexp 'O_WRONLY|O_RDWR|O_CREAT|mkdir' /tmp/myprog-trace.txt | grep $HOME
   ```
   Pick the most specific single directory for **state** (typically `$HOME/.config/<app>`, `$HOME/.local/share/<app>`, or `$HOME/.<app>`) and, only if written to, **cache** (`$HOME/.cache/<app>`).
2. **`docker/scripts/environment.sh`** (use `$DESKTOP_ENVIRONMENT_USER_HOME`, never hardcode `/home/<user>`):
   ```sh
   echo export DESKTOP_ENVIRONMENT_STATE_MYPROG=$DESKTOP_ENVIRONMENT_USER_HOME/.config/myprog
   echo export DESKTOP_ENVIRONMENT_CACHE_MYPROG=$DESKTOP_ENVIRONMENT_USER_HOME/.cache/myprog
   ```
3. **`docker/scripts/start.sh`** (state volumes after source volumes; cache volumes in the cache block):
   ```sh
     --volume DESKTOP_ENVIRONMENT_STATE_MYPROG:$DESKTOP_ENVIRONMENT_STATE_MYPROG \
     --volume DESKTOP_ENVIRONMENT_CACHE_MYPROG:$DESKTOP_ENVIRONMENT_CACHE_MYPROG \
   ```
4. **Live sync before restart:** when installing or running the program in the currently running container before restarting with the new volumes mounted, run `docker/scripts/volume-sync.sh` (e.g. in a detached tmux session) for each new state/cache volume so live writes are continuously mirrored and not lost on container restart:
   ```sh
   docker/scripts/volume-sync.sh DESKTOP_ENVIRONMENT_STATE_MYPROG
   ```
