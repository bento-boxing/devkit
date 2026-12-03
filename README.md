# devkit

My personal hackathon devcontainer. Teammates never need it: it stays out of team repos, and they run the project directly on their own machines.

Inside the container: Node 24 + pnpm, Python 3 + uv, the GitHub CLI and Claude Code (no approval prompts). Only the project folder is visible, there is no root, and memory is capped at 8 GB. Dependencies install automatically from any pnpm/npm/yarn lockfile, `uv.lock` or `requirements.txt` up to 3 folders deep.

Safety for the team repo:

- Claude gets personal rules (`.devcontainer/claude-rules.md`): never force-push, pull before pushing, keep code runnable outside the container.
- A local push guard (`.devcontainer/pre-push`) refuses force pushes and remote branch deletion.

## Setup, once per machine (PC in Ubuntu, laptop on Pop!_OS)

```
git clone https://github.com/<you>/devkit.git ~/devkit
echo 'source ~/devkit/devkit.sh' >> ~/.bashrc
echo 'export HACKATHON_GH_TOKEN=""' >> ~/.bashrc
source ~/.bashrc
```

You also need Docker, VS Code with the Dev Containers extension (plus WSL on the PC), and `gh`.

## Each hackathon

1. Create the team repo on GitHub, or get added to a teammate's.
2. Make a fine-grained PAT for that repo only (Contents read/write, expiry a few days). Put it between the quotes of `HACKATHON_GH_TOKEN` in `~/.bashrc`, then run `source ~/.bashrc`.
3. Close every VS Code window, so the new token is picked up.
4. Clone, add the kit, and open:

   ```
   GH_TOKEN=$HACKATHON_GH_TOKEN gh repo clone <owner>/<repo> ~/projects/<repo>
   cd ~/projects/<repo>
   devkit
   devcode
   ```

   Choose **Reopen in Container**. Log in to Claude the first time.
5. Afterwards, delete the PAT on GitHub.

## Changing the kit

Edit files in `~/devkit`, commit and push. On the other machine, run `devkit-update`. An existing project keeps its old copy until you run `rm -rf .devcontainer && devkit` in it and rebuild the container.
