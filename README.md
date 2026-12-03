# devkit

My hackathon devcontainer. It stays out of team repos; teammates never see it.

## First-time setup (once per machine)

Needs Docker, VS Code with the Dev Containers extension (plus WSL on the PC), and `gh`. In the Ubuntu app (PC) or the terminal (laptop):

```
git clone https://github.com/bento-boxing/devkit.git ~/devkit
echo 'source ~/devkit/devkit.sh' >> ~/.bashrc
git config --global user.name "bento-boxing"
git config --global user.email "211106338+bento-boxing@users.noreply.github.com"
source ~/.bashrc
gh auth login
```

For `gh auth login`, choose GitHub.com, HTTPS, Yes, Login with a web browser. It's only used to push teammates' repos from Ubuntu; it never reaches the container.

## Hackathon day

In the Ubuntu app (not VS Code's terminal):

```
hack OWNER/REPO
```

- **My repo** (`hack bento-boxing/REPO`): GitHub opens with a token form filled in. Repository access starts on All repositories: change it to **Only select repositories → REPO**, click **Generate token**, paste it into the terminal. Claude commits and pushes.
- **A teammate's repo**: nothing to set up. Claude commits; I push (below).

Then in VS Code: **Reopen in Container**. Log in to Claude the first time.

Running `hack OWNER/REPO` again later just reopens the project.

Two rules: run Claude only inside the container, and don't run plain `git` commands in `~/projects` from Ubuntu (use `hsync`). Both keep your GitHub login out of Claude's reach.

## Pushing a teammate's repo

When Claude says it's ready to push:

```
hsync REPO
```

If it says teammates pushed in the meantime, tell Claude "sync with teammates", then run `hsync REPO` again.

## Afterwards

```
hack-done
```

Then delete the token on the GitHub page it opens (only needed for my own repos).

## Quick fixes

| Problem | Fix |
| --- | --- |
| `hack` says the token can't see the repo | You didn't select the repo under Repository access. Make a new token and paste again. |
| `hack` says to log in first | Run `gh auth login` (see first-time setup). |
| Push blocked by "devkit push guard" | Tell Claude to `git pull --rebase` (my repo) or "sync with teammates" (teammate's repo), then push again. |
| Commit says git doesn't know who you are | Run the two `git config --global` lines in Ubuntu, then Ctrl+Shift+P → Rebuild Container. |
| Project needs another tool or language | From Ubuntu (it's read-only inside the container), edit the project's `.devcontainer`: Dockerfile package list, `features`, or `post-create.sh`. Then Rebuild Container. |
| Changed the kit on GitHub | `devkit-update`, then in the project `rm -rf .devcontainer && hack OWNER/REPO`, then Rebuild Container. |
| Not sure which terminal you're in | `whoami`: `super` = Ubuntu, `vscode` = inside the container. |
