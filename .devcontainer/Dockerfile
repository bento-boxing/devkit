# Personal hackathon development container. Not used to run the app in production.
FROM mcr.microsoft.com/devcontainers/base:bookworm

# uv: fast Python package and project manager (pyproject.toml + uv.lock projects).
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

# Root-only setup happens here at build time, because the running container
# has no sudo (see runArgs in devcontainer.json). Add project-specific system packages to this list.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       # GitHub command-line tool (PRs, run results, pushes with the token)
       gh \
       # Python for backends and scripts
       python3 \
       # lets Python dependencies go in a project-local .venv (Debian blocks system-wide pip installs)
       python3-venv \
       # JSON on the command line, handy for APIs
       jq \
    && rm -rf /var/lib/apt/lists/* \
    # Mount point for the Claude volume, owned by vscode so the volume is too
    && mkdir -p /home/vscode/.claude \
    && chown vscode:vscode /home/vscode/.claude
