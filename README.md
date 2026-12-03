# Hackathon routine

First time on a machine? See [SETUP.md](SETUP.md).

## Before you leave home (PC)

1. Settings → Windows Update → **Pause for 1 week**.
2. Turn the PC on. It boots the right Windows by itself. Sign in with your PIN.
3. Optional: open the Ubuntu app, so Docker is already running.
4. Press **Win+L** to lock, turn the monitor off, and go.

## At the hackathon

1. **Laptop:** connect to the wifi and check `tailscale status` shows the PC online.
2. Open the **Remmina** connection to the PC.
3. **On the PC, in the Ubuntu app** (not VS Code's terminal):

   ```
   hack OWNER/REPO
   ```

   - **Your repo** (`hack bento-boxing/REPO`): GitHub opens with a token form filled in. Repository access starts on **All repositories**: change it to **Only select repositories → REPO**. Click **Generate token**, copy it, paste it into the terminal.
   - **A teammate's repo:** nothing to do.

4. **In VS Code:** click **Reopen in Container**. Log in to Claude the first time.
5. **Sharing work:**
   - Your repo: Claude commits and pushes by itself.
   - A teammate's repo: when Claude says it's ready, run `hsync REPO` in the Ubuntu app. If it says teammates pushed in the meantime, tell Claude "sync with teammates", then run `hsync REPO` again.
6. **Coming back later:** `hack OWNER/REPO` reopens the project.

If the wifi is too weak for Remote Desktop, run `hack OWNER/REPO` on the laptop instead and work there.

**Rules:** run Claude only inside the container, and never run plain `git` in `~/projects` from Ubuntu (use `hsync`).

## Afterwards

1. In the Ubuntu app: `hack-done`, then delete the token on the GitHub page it opens.
2. Settings → Windows Update → **Resume updates**.

## Quick fixes

| Problem | Fix |
| --- | --- |
| PC not in `tailscale status` | It's off, asleep or lost power. Work on the laptop from git. |
| Remote Desktop is laggy | Lower colour depth and quality in the Remmina connection, or switch to your phone hotspot. |
| `hack` says the token can't see the repo | You didn't pick the repo under **Only select repositories**. Make a new token and paste again. |
| `hack` says to log in first | Run `gh auth login` (GitHub.com, HTTPS, Yes, Login with a web browser). |
| Push blocked by "devkit push guard" | Tell Claude to `git pull --rebase` (your repo) or "sync with teammates" (teammate's repo), then push again. |
| Commit says git doesn't know who you are | Run the two `git config --global` lines from SETUP.md in Ubuntu, then Ctrl+Shift+P → Rebuild Container. |
| Project needs another tool or language | From Ubuntu (it's read-only inside the container), edit the project's `.devcontainer`: Dockerfile package list, `features`, or `post-create.sh`. Then Rebuild Container. |
| Not sure which terminal you're in | `whoami`: `super` = Ubuntu, `vscode` = inside the container. |
