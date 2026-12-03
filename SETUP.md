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

## Updating the kit

After changing the kit on GitHub, run `devkit-update` on each machine. A project keeps its old copy until you delete its `.devcontainer` (from Ubuntu: `rm -rf ~/projects/REPO/.devcontainer`), run `hack OWNER/REPO` again, then Rebuild Container.

## What's in the kit

- **Container:** Node 24 + pnpm, Python 3 + uv, the GitHub CLI and Claude Code with no approval prompts. Only the project folder is visible, there is no root, and memory is capped at 8 GB. Dependencies install automatically from pnpm/npm/yarn lockfiles, `uv.lock` or `requirements.txt` up to 3 folders deep.
- **Kept out of team repos:** `.devcontainer/`, `node_modules/` and `.venv/` are hidden from git in your clone only.
- **Your repos:** a token for that one repo, expiring in 7 days, saved in `~/.config/devkit/token` (only you can read it). Claude commits and pushes.
- **Teammates' repos:** the container has no GitHub access. `hsync` pushes through a separate copy that only Ubuntu can touch, so nothing Claude writes in the project runs with your GitHub login.
- **Claude's rules** (`.devcontainer/claude-rules.md`): never force-push, how to share work, keep code runnable outside the container.
- **Push guard** (`.devcontainer/pre-push`): blocks force pushes and remote branch deletion.
