# Personal rules (from devkit)

These apply in every project opened in this container. Teammates work on the same repo directly on their own machines.

## Team repo safety

- Never force-push (`--force`, `--force-with-lease`, `+` refspecs), never delete remote branches, and never rewrite history that has been pushed. Never use `--no-verify`.
- Before pushing, run `git pull --rebase`. If a push is rejected, pull again and resolve conflicts; never force.
- Make small, focused commits with clear messages.
- Never commit `.devcontainer/`, `node_modules/`, `.venv/`, `.env` files, or any token or key.

## Code must run outside this container

- Read service addresses, ports and API keys from environment variables with sensible defaults, and keep `.env.example` up to date.
- Never hard-code container paths (`/workspaces/...`) or Docker addresses such as `172.17.0.1`.
- Write any new setup step into the project README, so teammates can run it on their own machines.
