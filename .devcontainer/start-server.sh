#!/usr/bin/env bash
set -euo pipefail

# Ensure build directory exists
mkdir -p build/web

# Check if index.html exists. If not, trigger an export.
if [ ! -f build/web/index.html ]; then
  echo "==> Web export not found. Exporting project to Web format..."
  godot --headless --export-release "Web" build/web/index.html
fi

echo "==> Starting web dev server on port 8000..."
node .devcontainer/serve.js
