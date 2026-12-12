FROM mcr.microsoft.com/devcontainers/base:bookworm

# The base image preconfigures a Yarn apt source with an expired/missing GPG
# key, which fails `apt-get update` regardless of what we're installing. Drop it.
RUN rm -f /etc/apt/sources.list.d/yarn.list

# Install Godot dependencies, iptables, ipset, unzip, wget, etc.
RUN apt-get update && apt-get install -y --no-install-recommends \
    iptables \
    ipset \
    unzip \
    wget \
    ca-certificates \
    libx11-6 \
    libxcursor1 \
    libxinerama1 \
    libxrandr2 \
    libxi6 \
    libgl1 \
    libasound2 \
    libfontconfig1 \
    libwayland-client0 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install GitHub CLI (gh) from its official apt repo, for opening PRs from inside
# the container. Done at build time because the runtime firewall (init-firewall.sh)
# blocks cli.github.com; the built binary only needs api.github.com at runtime.
RUN mkdir -p -m 755 /etc/apt/keyrings \
    && wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg | tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
    && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update && apt-get install -y --no-install-recommends gh \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Godot Engine 4.6.3-stable (Linux Editor build for headless exports)
RUN wget -q https://github.com/godotengine/godot/releases/download/4.6.3-stable/Godot_v4.6.3-stable_linux.x86_64.zip \
    && unzip Godot_v4.6.3-stable_linux.x86_64.zip \
    && mv Godot_v4.6.3-stable_linux.x86_64 /usr/local/bin/godot \
    && chmod +x /usr/local/bin/godot \
    && rm Godot_v4.6.3-stable_linux.x86_64.zip

# Install Godot 4.6.3-stable Export Templates
RUN mkdir -p /home/vscode/.local/share/godot/export_templates/4.6.3.stable \
    && wget -q https://github.com/godotengine/godot/releases/download/4.6.3-stable/Godot_v4.6.3-stable_export_templates.tpz \
    && unzip Godot_v4.6.3-stable_export_templates.tpz \
    && mv templates/* /home/vscode/.local/share/godot/export_templates/4.6.3.stable/ \
    && rm -rf templates Godot_v4.6.3-stable_export_templates.tpz \
    && chown -R vscode:vscode /home/vscode/.local

# Inside the container, permission prompts are unnecessary busywork -- the container
# itself is the safety boundary. Only takes effect for shells started in this image.
RUN echo "alias claude='claude --dangerously-skip-permissions'" >> /home/vscode/.bashrc

# Pre-create the dirs that docker-compose.yml mounts named volumes onto for
# Claude Code's login/config (~/.claude), state (~/.claude-state), Antigravity
# (~/.gemini), and the GitHub CLI's auth/config (~/.config/gh).
RUN mkdir -p /home/vscode/.claude /home/vscode/.claude-state /home/vscode/.gemini /home/vscode/.config/gh \
    && chown -R vscode:vscode /home/vscode/.claude /home/vscode/.claude-state /home/vscode/.gemini /home/vscode/.config

ENV PATH="/home/vscode/.local/bin:${PATH}"

USER vscode
WORKDIR /workspace
