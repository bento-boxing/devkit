# devkit shell commands. Load them from ~/.bashrc with:  source ~/devkit/devkit.sh
#   hack OWNER/REPO          start or reopen a hackathon project
#   hsync REPO               push a teammate's repo (and fetch their changes for Claude)
#   hack-done                forget the token after the hackathon
#   dev OWNER/REPO [FOLDER]  start or reopen a long-term project of yours, with its own token
#   dev-done OWNER/REPO      forget a long-term project's token

DEVKIT_ME="${DEVKIT_ME:-bento-boxing}"                 # your GitHub username: repos you own get a token
DEVKIT_GITHUB="${DEVKIT_GITHUB:-https://github.com}"
DEVKIT_TOKEN_FILE="$HOME/.config/devkit/token"
DEVKIT_TOKENS="$HOME/.config/devkit/tokens"            # long-term projects: one token file each
DEVKIT_DEV_DAYS="${DEVKIT_DEV_DAYS:-90}"               # how long a long-term project's token lasts
DEVKIT_RELAYS="$HOME/.local/share/devkit/relay"
# Where projects go. To change them on one machine, set these in ~/.bashrc above the source line, e.g.
#   export DEVKIT_HACK_DIR="$HOME/Documents/Hackathons"
DEVKIT_HACK_DIR="${DEVKIT_HACK_DIR:-$HOME/projects}"   # hack
DEVKIT_DEV_DIR="${DEVKIT_DEV_DIR:-$HOME/projects}"     # dev

# The current hackathon token, read from its file so every new terminal (and VS Code) gets it.
export HACKATHON_GH_TOKEN="$(cat "$DEVKIT_TOKEN_FILE" 2>/dev/null)"

# Opens a URL in the default browser (Windows browser from WSL, or the Linux desktop's).
# The URL is also printed, to copy by hand if no browser opens.
_devkit_open() {
  echo "  $1"
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -NonInteractive -Command "Start-Process '$1'" >/dev/null 2>&1
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$1" >/dev/null 2>&1
  fi
  return 0
}

# True if a token can see OWNER/REPO.
_devkit_token_works() {
  [ -n "$1" ] && GH_TOKEN="$1" gh api "repos/$2" --silent >/dev/null 2>&1
}

# Opens GitHub's token form for OWNER/REPO and asks until a pasted token works. Prints the token.
#   token=$(_devkit_new_token OWNER/REPO DAYS TOKEN-NAME)
_devkit_new_token() {
  local repo="$1" days="$2" label="$3" owner=${1%%/*} name=${1##*/} token
  {
    echo "devkit: opening GitHub to make a token. On that page:"
    echo "  - Repository access starts on ALL repositories. Change it to:"
    echo "      Only select repositories -> $name"
    echo "  - Click Generate token, then copy it"
    _devkit_open "$DEVKIT_GITHUB/settings/personal-access-tokens/new?name=$label&description=devkit+token+for+$repo&target_name=$owner&expires_in=$days&contents=write&pull_requests=write"
  } >&2
  while :; do
    read -rsp "Paste the token here (hidden), then press Enter: " token || { echo >&2; return 1; }
    echo >&2
    token=${token//[[:space:]]/}
    if _devkit_token_works "$token" "$repo"; then break; fi
    echo "devkit: that token can't see $repo. Check you selected $name under Repository access. Ctrl+C to stop." >&2
  done
  printf '%s' "$token"
}

# Git for the relay copy: your own GitHub login, no hooks, and only settings Ubuntu controls.
_devkit_relay_git() {
  local relay="$1"; shift
  git -c credential.helper= -c 'credential.helper=!gh auth git-credential' -c core.hooksPath=/dev/null \
      -C "$relay" "$@"
}

# Stop VS Code running git on the host side of a project. Inside containers git still works.
# (Git settings Claude could change in a project must never run with your GitHub login.)
#   PC:     VS Code windows connected to Ubuntu (WSL).
#   Laptop: every VS Code window; devcontainer.json turns it back on inside containers.
_devkit_harden_vscode() {
  local f
  [ "$(uname -s)" = Linux ] || return 0
  if grep -qi microsoft /proc/version 2>/dev/null; then
    f="$HOME/.vscode-server/data/Machine/settings.json"
  else
    f="$HOME/.config/Code/User/settings.json"
  fi
  grep -qE '"git\.enabled"[[:space:]]*:[[:space:]]*false' "$f" 2>/dev/null && return 0
  mkdir -p "$(dirname "$f")"
  python3 - "$f" <<'EOF'
import json, os, sys
path = sys.argv[1]
data = {}
if os.path.exists(path) and open(path).read().strip():
    try:
        data = json.load(open(path))
    except Exception:
        print('devkit: add "git.enabled": false to ' + path + ' by hand (it has comments, so left untouched)')
        sys.exit(0)
if data.get("git.enabled") is not False:
    data["git.enabled"] = False
    json.dump(data, open(path, "w"), indent=2)
EOF
}

# Start or reopen a hackathon project. Run it from the Ubuntu app, not VS Code's terminal.
#   Your repo:       makes a token for it; Claude commits and pushes.
#   Teammate's repo: no token; Claude commits, you push with hsync.
# One saved token at a time: a new one replaces the last.
hack() {
  local repo="$1" owner name token dir relay team=""
  if [[ ! $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
    echo "Usage: hack OWNER/REPO   (e.g. hack $DEVKIT_ME/my-hack)"
    return 1
  fi
  owner=${repo%%/*}
  name=${repo##*/}
  if [ "$name" = devkit ]; then
    echo "devkit: not the kit itself. Claude must never be able to push to the code your PC runs."
    return 1
  fi
  dir="$DEVKIT_HACK_DIR/$name"
  relay="$DEVKIT_RELAYS/$name"
  [ "$owner" = "$DEVKIT_ME" ] || team=1

  if [ -n "$team" ]; then
    # 1. Teammate's repo: your own GitHub login, kept on the Ubuntu side.
    if ! env -u GH_TOKEN gh auth status >/dev/null 2>&1; then
      echo "devkit: $repo is a teammate's repo, so you push it from Ubuntu. Log in once first:"
      echo "  gh auth login      (GitHub.com, HTTPS, Yes, Login with a web browser)"
      return 1
    fi
    if [ ! -d "$dir/.git" ]; then
      mkdir -p "$DEVKIT_HACK_DIR"
      env -u GH_TOKEN gh repo clone "$repo" "$dir" || return 1
    fi
    if [ ! -d "$relay" ]; then
      mkdir -p "$DEVKIT_RELAYS"
      _devkit_relay_git "$DEVKIT_RELAYS" clone -q --bare "$DEVKIT_GITHUB/$repo.git" "$relay" || return 1
      git -C "$relay" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
      _devkit_relay_git "$relay" fetch -q origin || return 1
    fi
  else
    # 1. Your repo: reuse the saved token if it already works for this repo, otherwise make a new one.
    token=$(cat "$DEVKIT_TOKEN_FILE" 2>/dev/null)
    if _devkit_token_works "$token" "$repo"; then
      echo "devkit: using the saved token for $repo"
      export HACKATHON_GH_TOKEN="$token"
    else
      token=$(_devkit_new_token "$repo" 7 "hack-$name") || return 1
      mkdir -p "$(dirname "$DEVKIT_TOKEN_FILE")"
      (umask 077 && printf '%s' "$token" > "$DEVKIT_TOKEN_FILE")
      export HACKATHON_GH_TOKEN="$token"
      echo "devkit: token saved"
    fi
    if [ ! -d "$dir/.git" ]; then
      mkdir -p "$DEVKIT_HACK_DIR"
      GH_TOKEN="$token" gh repo clone "$repo" "$dir" || return 1
    fi
  fi

  # 2. Add the devcontainer (first time only). Teammate's repo: no token, plus the read-only relay.
  cd "$dir" || return 1
  if [ ! -e .devcontainer ]; then
    devkit || return 1
    if [ -n "$team" ]; then
      sed -i 's|"GH_TOKEN": "${localEnv:HACKATHON_GH_TOKEN}"|"GH_TOKEN": ""|' .devcontainer/devcontainer.json
      sed -i "/\"mounts\": \[/a\\    \"source=$relay,target=/devkit-relay,type=bind,readonly\"," .devcontainer/devcontainer.json
      echo "devkit: teammate's repo. Claude commits; you push with: hsync $name"
    fi
  fi

  # 3. VS Code must start fresh to pick up the token.
  _devkit_harden_vscode
  if pgrep -f "$HOME/.vscode-server/bin" >/dev/null 2>&1 || pgrep -x code >/dev/null 2>&1; then
    read -rp "devkit: close every VS Code window, then press Enter... "
    pkill -f "$HOME/.vscode-server/bin" 2>/dev/null
    sleep 2
  fi
  devcode
  echo "devkit: in VS Code, click Reopen in Container."
}

# Teammate's repo: push Claude's commits, and fetch teammates' changes so Claude can pick them up.
#   hsync REPO
hsync() {
  local name="${1:-$(basename "$PWD")}" dir relay branch ahead
  dir="$DEVKIT_HACK_DIR/$name"
  relay="$DEVKIT_RELAYS/$name"
  if [ ! -d "$relay" ]; then
    echo "devkit: no relay for $name. hsync is for teammates' repos; in your own repos Claude pushes."
    return 1
  fi
  branch=$(sed -n 's|^ref: refs/heads/||p' "$dir/.git/HEAD" 2>/dev/null)
  if [[ ! $branch =~ ^[A-Za-z0-9._/-]+$ ]] || [[ $branch == *..* ]]; then
    echo "devkit: couldn't read the current branch of $dir"
    return 1
  fi

  # Teammates' latest, then this project's branch, into the relay (Ubuntu-controlled settings only).
  _devkit_relay_git "$relay" fetch -q origin || return 1
  _devkit_relay_git "$relay" fetch -q "$dir" "+refs/heads/$branch:refs/heads/$branch" || return 1

  if _devkit_relay_git "$relay" rev-parse -q --verify "refs/remotes/origin/$branch" >/dev/null; then
    if ! _devkit_relay_git "$relay" merge-base --is-ancestor "origin/$branch" "$branch"; then
      echo "devkit: teammates pushed to $branch since Claude last synced. In VS Code, tell Claude:"
      echo "  \"Sync with teammates\"   (it runs: git fetch devkit && git rebase origin/$branch)"
      echo "Then run hsync $name again."
      return 1
    fi
    ahead=$(_devkit_relay_git "$relay" log --oneline "origin/$branch..$branch")
  else
    ahead=$(_devkit_relay_git "$relay" log --oneline -n 20 "$branch")
  fi
  if [ -z "$ahead" ]; then
    echo "devkit: nothing new to push on $branch. Teammates' changes are fetched for Claude."
    return 0
  fi
  echo "devkit: pushing to $branch:"
  echo "$ahead" | sed 's/^/  /'
  _devkit_relay_git "$relay" push -q origin "refs/heads/$branch:refs/heads/$branch" || return 1
  _devkit_relay_git "$relay" fetch -q origin
  echo "devkit: pushed."
}

# After the hackathon: forget the token here and open GitHub to delete it.
hack-done() {
  rm -f "$DEVKIT_TOKEN_FILE"
  export HACKATHON_GH_TOKEN=""
  echo "devkit: token removed from this machine. Delete it on GitHub too (opening the page):"
  _devkit_open "$DEVKIT_GITHUB/settings/personal-access-tokens"
}

# Start or reopen a long-term project of yours. Run it from the Ubuntu app (PC) or a terminal (laptop).
#   dev OWNER/REPO            clones into $DEVKIT_DEV_DIR/REPO the first time
#   dev OWNER/REPO FOLDER     uses a clone you already have somewhere else
# Unlike hack, each project has its own token ($DEVKIT_DEV_DAYS days), kept in its own file and
# mounted read-only into that project's container only. Several projects can be open at once, and
# VS Code never needs restarting. When a token runs out, run dev again: the new one works without a rebuild.
dev() {
  local repo="$1" owner name dir tokfile token
  if [[ ! $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
    echo "Usage: dev OWNER/REPO [FOLDER]   (e.g. dev $DEVKIT_ME/my-app)"
    return 1
  fi
  owner=${repo%%/*}
  name=${repo##*/}
  if [ "$name" = devkit ]; then
    echo "devkit: not the kit itself. Claude must never be able to push to the code your PC runs."
    return 1
  fi
  if [ "$owner" != "$DEVKIT_ME" ]; then
    echo "devkit: $repo is a teammate's repo. Use: hack $repo"
    echo "  (teammates' repos never use a token, so hack works for long-term ones too)"
    return 1
  fi
  dir="${2:-$DEVKIT_DEV_DIR/$name}"
  dir="${dir%/}"
  if [ -e "$dir" ] && [ ! -d "$dir/.git" ]; then
    echo "devkit: $dir exists but isn't a git clone."
    return 1
  fi
  if [ -e "$dir/.devcontainer" ] && ! grep -q 'target=/devkit-token' "$dir/.devcontainer/devcontainer.json" 2>/dev/null; then
    echo "devkit: this project's .devcontainer came from hack or an older kit, so it doesn't use its own token."
    echo "  Copy out any project-specific changes in .devcontainer first, then:"
    echo "    rm -rf \"$dir/.devcontainer\" && dev $repo${2:+ \"$dir\"}"
    echo "  and in VS Code: Ctrl+Shift+P -> Rebuild Container"
    return 1
  fi
  tokfile="$DEVKIT_TOKENS/${owner}__$name"

  # 1. This project's own token: reuse it while it works, otherwise make a new one.
  token=$(cat "$tokfile" 2>/dev/null)
  if _devkit_token_works "$token" "$repo"; then
    echo "devkit: using $name's own token"
  else
    [ -n "$token" ] && echo "devkit: $name's token has expired or was deleted, so making a new one."
    token=$(_devkit_new_token "$repo" "$DEVKIT_DEV_DAYS" "dev-$name") || return 1
    (umask 077 && mkdir -p "$DEVKIT_TOKENS")
    # Written into the same file (never replaced), so a running container sees the new token at once.
    (umask 077 && printf '%s' "$token" > "$tokfile")
    echo "devkit: token saved for $name (lasts $DEVKIT_DEV_DAYS days)"
  fi
  if [ ! -d "$dir/.git" ]; then
    mkdir -p "$(dirname "$dir")"
    GH_TOKEN="$token" gh repo clone "$repo" "$dir" || return 1
  fi

  # 2. Add the devcontainer (first time only): no token from VS Code, this project's token file instead.
  cd "$dir" || return 1
  if [ ! -e .devcontainer ]; then
    devkit || return 1
    sed -i 's|"GH_TOKEN": "${localEnv:HACKATHON_GH_TOKEN}"|"GH_TOKEN": ""|' .devcontainer/devcontainer.json
    sed -i "/\"mounts\": \[/a\\    \"source=$tokfile,target=/devkit-token,type=bind,readonly\"," .devcontainer/devcontainer.json
  fi

  _devkit_harden_vscode
  devcode
  echo "devkit: in VS Code, click Reopen in Container."
}

# Stop a long-term project's access: forget its token here and open GitHub to delete it.
#   dev-done OWNER/REPO
dev-done() {
  local repo="$1"
  if [[ ! $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
    echo "Usage: dev-done OWNER/REPO"
    return 1
  fi
  rm -f "$DEVKIT_TOKENS/${repo%%/*}__${repo##*/}"
  echo "devkit: ${repo##*/}'s token removed from this machine. Delete it on GitHub too (opening the page):"
  _devkit_open "$DEVKIT_GITHUB/settings/personal-access-tokens"
}

# Adds the devcontainer to the current repo and keeps it, node_modules/ and .venv/ out of git
# for this clone only (.git/info/exclude is never shared with teammates). hack runs this for you.
devkit() {
  local root exclude p
  root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "devkit: run this inside a git repo"; return 1; }
  if [ -e "$root/.devcontainer" ]; then
    echo "devkit: $root/.devcontainer already exists. To refresh it: rm -rf .devcontainer, then run hack again"
    return 1
  fi
  cp -r "$HOME/devkit/.devcontainer" "$root/" || return 1
  exclude="$root/.git/info/exclude"
  mkdir -p "$(dirname "$exclude")"
  for p in .devcontainer/ node_modules/ .venv/; do
    grep -qxF "$p" "$exclude" 2>/dev/null || echo "$p" >> "$exclude"
  done
  echo "devkit: added .devcontainer (kept out of git, with node_modules/ and .venv/)."
}

# Opens VS Code on a folder (default: current), without passing an SSH agent into containers.
devcode() {
  env -u SSH_AUTH_SOCK code "${1:-.}"
}

# Pulls the latest kit. Projects keep their copy until you refresh it: rm -rf .devcontainer, then hack again
devkit-update() {
  git -C "$HOME/devkit" pull --ff-only && source "$HOME/devkit/devkit.sh" && echo "devkit: updated and reloaded"
}
