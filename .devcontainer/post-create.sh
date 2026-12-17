#!/usr/bin/env bash
# Runs once after the container is created, as the vscode user (no root, no sudo).
# Finds each part of the project by its lockfile or requirements file, up to 3 folders deep,
# so it works on an empty repo and on layouts like frontend/ + backend/.
# Every step is skipped until the file it needs exists. Rebuild the container to rerun it.
set -euo pipefail

# Claude's personal rules: team-repo safety and keeping code runnable outside the container.
# Lives in the Claude volume, not the repo, so teammates never see it.
cp .devcontainer/claude-rules.md "$HOME/.claude/CLAUDE.md"
echo "post-create: Claude rules installed"

# Push guard: blocks force pushes and remote branch deletion from this clone. Local only, never committed.
# Leaves an existing non-devkit pre-push hook alone.
hook=.git/hooks/pre-push
if [ -d .git/hooks ] && { [ ! -e "$hook" ] || grep -q 'devkit' "$hook"; }; then
  cp .devcontainer/pre-push "$hook"
  chmod +x "$hook"
  echo "post-create: push guard installed"
fi

# Teammate's repo: no GitHub access in here. Teammates' changes arrive through the read-only relay that
# hsync keeps up to date on the host: `git fetch devkit` updates origin/* from it.
relay=${DEVKIT_RELAY:-/devkit-relay}
if [ -d "$relay" ] && ! git remote get-url devkit >/dev/null 2>&1; then
  git remote add devkit "$relay"
  git config remote.devkit.fetch '+refs/remotes/origin/*:refs/remotes/origin/*'
  echo "post-create: teammate repo, relay remote 'devkit' added"
fi

# Lists files with the given name, skipping dependency, virtualenv and git folders.
find_files() {
  find . -maxdepth 3 \( -name node_modules -o -name .venv -o -name .git \) -prune -o -name "$1" -print
}

# Node: install with whichever package manager the lockfile belongs to.
while IFS= read -r lock; do
  dir=$(dirname "$lock")
  echo "post-create: Node dependencies in $dir"
  case "$(basename "$lock")" in
    pnpm-lock.yaml)    (cd "$dir" && pnpm install --frozen-lockfile) ;;
    package-lock.json) (cd "$dir" && npm ci) ;;
    yarn.lock)         (cd "$dir" && yarn install --frozen-lockfile) ;;
  esac
done < <(find_files pnpm-lock.yaml; find_files package-lock.json; find_files yarn.lock)

# Python with uv: a .venv next to each uv.lock, exactly as locked.
while IFS= read -r lock; do
  dir=$(dirname "$lock")
  echo "post-create: Python (uv) dependencies in $dir"
  (cd "$dir" && uv sync --frozen)
done < <(find_files uv.lock)

# Python with pip: a .venv next to each requirements.txt, unless uv already manages that folder.
while IFS= read -r req; do
  dir=$(dirname "$req")
  [ -f "$dir/uv.lock" ] && continue
  echo "post-create: Python (pip) dependencies in $dir"
  python3 -m venv "$dir/.venv"
  "$dir/.venv/bin/pip" install -r "$req"
done < <(find_files requirements.txt)

# Claude plugins: the Claude volume starts empty in each container, so install them here.
# A failure (e.g. no network) only prints a warning, so it never blocks the rest of the setup.
git lfs install --skip-repo >/dev/null
for step in \
  "plugin install frontend-design@claude-plugins-official" \
  "plugin marketplace add https://github.com/zarazhangrui/frontend-slides" \
  "plugin install frontend-slides@frontend-slides" \
  "plugin install hyperframes@claude-plugins-official" \
  "plugin marketplace add https://github.com/blader/humanizer" \
  "plugin install humanizer@humanizer"; do
  # shellcheck disable=SC2086
  claude $step >/dev/null 2>&1 && echo "post-create: claude $step" \
    || echo "post-create: WARNING, failed: claude $step (run it by hand in the container)"
done

# Project-specific steps go below. Example from a Lean project:
#
# export PATH="$HOME/.elan/bin:$PATH"
# if ! command -v elan >/dev/null 2>&1; then
#   curl -sSfL https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh \
#     | sh -s -- -y --no-modify-path --default-toolchain none
# fi
# if [ -f lean/lakefile.toml ] || [ -f lean/lakefile.lean ]; then
#   (cd lean && lake exe cache get)
# fi

echo "post-create: done"
