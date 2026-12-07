# Personal rules (from devkit)

These apply in every project opened in this container. Teammates work on the same repo directly on their own machines.

## Team repo safety

- Never force-push (`--force`, `--force-with-lease`, `+` refspecs), never delete remote branches, and never rewrite history that has been pushed. Never use `--no-verify`.
- Make small, focused commits with clear messages.
- Never commit `.devcontainer/`, `node_modules/`, `.venv/`, `.env` files, or any token or key.
- Never change git configuration, remotes, credential settings or anything in `.git/hooks`.

## Sharing work

When a piece of work is finished and committed, share it:

- **If this repo has no `devkit` remote** (the user's own repo): run `git pull --rebase`, then `git push`. If the push is rejected, pull again and resolve conflicts; never force.
  - **If `/devkit-token` exists** (a long-term project): unless the user says to push to the main branch, do the work on a new branch, push that branch, and open a pull request with `gh pr create`. Tell the user the PR link.
- **If this repo has a `devkit` remote** (a teammate's repo): there is no GitHub access here, by design. Don't try to push or look for credentials. To get teammates' changes, run `git fetch devkit` then `git rebase origin/<current branch>`. Then tell the user: **"Ready to push: run `hsync <repo name>` in Ubuntu."**

## Code must run outside this container

- Read service addresses, ports and API keys from environment variables with sensible defaults, and keep `.env.example` up to date.
- Never hard-code container paths (`/workspaces/...`) or Docker addresses such as `172.17.0.1`.
- Write any new setup step into the project README, so teammates can run it on their own machines.
