# Setup

## First time on a machine

Needs Docker, VS Code with the Dev Containers extension (plus WSL on the PC), and `gh`. In the Ubuntu app (PC) or the terminal (laptop):

```
git clone https://github.com/bento-boxing/devkit.git ~/devkit
echo 'source ~/devkit/devkit.sh' >> ~/.bashrc
git config --global user.name "bento-boxing"
git config --global user.email "211106338+bento-boxing@users.noreply.github.com"
source ~/.bashrc
gh auth login
```

For `gh auth login`, choose GitHub.com, HTTPS, Yes, Login with a web browser. It's only used to push teammates' repos from Ubuntu with `hsync`; it never reaches the container.

### On the Linux laptop

- **Docker:** follow Docker's Ubuntu instructions (they work on Pop!_OS), then `sudo usermod -aG docker $USER`, log out and back in, and check `docker run --rm hello-world` works without sudo.
- **VS Code:** the .deb version, not the Flatpak (the Flatpak can't reach Docker properly). `code --version` must work in a terminal.
- **Project folders:** both `hack` and `dev` use `~/projects` unless you set otherwise. On the laptop, these two lines go in `~/.bashrc` **above** the `source` line:

  ```
  export DEVKIT_HACK_DIR="$HOME/Documents/Hackathons"
  export DEVKIT_DEV_DIR="$HOME/Documents/own-apps"
  ```
- **No tokens in `~/.bashrc`:** only the `source ~/devkit/devkit.sh` line. `hack` and `dev` keep tokens in `~/.config/devkit/`.
- `hack` and `dev` switch off VS Code's git for normal windows here (it stays on inside containers). If they say to add `"git.enabled": false` by hand, add it in VS Code's settings (Settings → search "git enabled" → untick).
- The laptop only has what's on GitHub. During a hackathon, push often, so it's a real backup if the PC drops out.

## Updating the kit

After changing the kit on GitHub, run `devkit-update` on each machine. A project keeps its old copy until you delete its `.devcontainer` (from Ubuntu or the laptop's terminal: `rm -rf FOLDER/REPO/.devcontainer`), run `hack OWNER/REPO` again, then Rebuild Container.

## What's in the kit

- **Container:** Node 24 + pnpm, Python 3 + uv, the GitHub CLI and Claude Code with no approval prompts. Only the project folder is visible, there is no root, and memory is capped at 8 GB. Dependencies install automatically from pnpm/npm/yarn lockfiles, `uv.lock` or `requirements.txt` up to 3 folders deep.
- **Kept out of team repos:** `.devcontainer/`, `node_modules/` and `.venv/` are hidden from git in your clone only.
- **Your repos:** a token for that one repo, expiring in 7 days, saved in `~/.config/devkit/token` (only you can read it). Claude commits and pushes.
- **Long-term projects (`dev`):** a token per project, expiring in 90 days, saved in `~/.config/devkit/tokens/` and mounted read-only into that project's container only. Claude opens pull requests.
- **Teammates' repos:** the container has no GitHub access. `hsync` pushes through a separate copy that only Ubuntu can touch, so nothing Claude writes in the project runs with your GitHub login.
- **Claude's rules** (`.devcontainer/claude-rules.md`): never force-push, how to share work, keep code runnable outside the container.
- **Push guard** (`.devcontainer/pre-push`): blocks force pushes and remote branch deletion.
