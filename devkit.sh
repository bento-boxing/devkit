# devkit shell commands. Load them from ~/.bashrc with:  source ~/devkit/devkit.sh

# Adds the devcontainer to the current repo and keeps it, node_modules/ and .venv/ out of git
# for this clone only (.git/info/exclude is never shared with teammates).
devkit() {
  local root exclude p
  root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "devkit: run this inside a git repo"; return 1; }
  if [ -e "$root/.devcontainer" ]; then
    echo "devkit: $root/.devcontainer already exists. To refresh it: rm -rf .devcontainer && devkit"
    return 1
  fi
  cp -r "$HOME/devkit/.devcontainer" "$root/" || return 1
  exclude="$root/.git/info/exclude"
  mkdir -p "$(dirname "$exclude")"
  for p in .devcontainer/ node_modules/ .venv/; do
    grep -qxF "$p" "$exclude" 2>/dev/null || echo "$p" >> "$exclude"
  done
  echo "devkit: added .devcontainer (kept out of git, with node_modules/ and .venv/)."
  echo "Next: devcode, then choose Reopen in Container."
}

# Opens VS Code on a folder (default: current), without passing an SSH agent into containers.
devcode() {
  env -u SSH_AUTH_SOCK code "${1:-.}"
}

# Pulls the latest kit. Projects keep their copy until you refresh it with: rm -rf .devcontainer && devkit
devkit-update() {
  git -C "$HOME/devkit" pull --ff-only
}
