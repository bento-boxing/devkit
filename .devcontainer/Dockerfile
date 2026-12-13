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
       # Video encoding: HyperFrames renders MP4s with it
       ffmpeg \
       # Large files in git: the HyperFrames plugin repo uses it
       git-lfs \
    && rm -rf /var/lib/apt/lists/* \
    # Mount point for the Claude volume, owned by vscode so the volume is too
    && mkdir -p /home/vscode/.claude \
    && chown vscode:vscode /home/vscode/.claude

# Long-term projects (dev): the project's token is a read-only file at /devkit-token instead of GH_TOKEN.
# This wrapper hands it to gh, read fresh on every call, so a renewed token works without a rebuild.
# git pushes go through gh too (the credential helper in devcontainer.json). Elsewhere it changes nothing.
RUN printf '%s\n' '#!/bin/sh' \
      'if [ -z "$GH_TOKEN" ] && [ -r /devkit-token ]; then GH_TOKEN=$(cat /devkit-token); export GH_TOKEN; fi' \
      'exec /usr/bin/gh "$@"' > /usr/local/bin/gh \
    && chmod 755 /usr/local/bin/gh
