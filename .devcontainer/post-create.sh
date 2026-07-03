#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing Claude Code CLI"
npm install -g @anthropic-ai/claude-code

echo "==> Installing Antigravity CLI"
curl -fsSL https://antigravity.google/cli/install.sh | bash

echo "==> Persisting Claude Code onboarding/trust state across rebuilds"
if [ -f /home/vscode/.claude.json ] && [ ! -L /home/vscode/.claude.json ]; then
  mv /home/vscode/.claude.json /home/vscode/.claude-state/.claude.json
fi
[ -e /home/vscode/.claude-state/.claude.json ] || echo '{}' > /home/vscode/.claude-state/.claude.json
ln -sf /home/vscode/.claude-state/.claude.json /home/vscode/.claude.json

echo "==> Running initial Godot import (to generate resource metadata)"
godot --headless --editor --quit || true

echo "==> Exporting project to Web format..."
mkdir -p build/web
godot --headless --export-release "Web" build/web/index.html

echo "==> Done. Start the web dev server with: bash .devcontainer/start-server.sh"
