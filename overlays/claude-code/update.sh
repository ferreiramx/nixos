#!/usr/bin/env bash
# Refresh the vendored claude-code manifest to the latest upstream release.
set -euo pipefail
cd "$(dirname "$0")"

BASE_URL="https://downloads.claude.ai/claude-code-releases"
VERSION="$(curl -fsSL "$BASE_URL/latest")"
curl -fsSL "$BASE_URL/$VERSION/manifest.json" -o manifest.json
echo "claude-code manifest updated to $VERSION"
