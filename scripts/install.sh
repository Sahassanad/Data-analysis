#!/usr/bin/env bash
# Install an AI coding tool. Usage: scripts/install.sh --tool claude-code
set -euo pipefail

TOOL=""
while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOL="${2:-}"; shift 2 ;;
    --tool=*) TOOL="${1#*=}"; shift ;;
    -h|--help) echo "Usage: $0 --tool claude-code"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

install_claude_code() {
  if command -v claude >/dev/null 2>&1; then
    echo "Claude Code already installed: $(claude --version)"
    return 0
  fi
  command -v npm >/dev/null 2>&1 || { echo "npm is required (install Node.js 18+)." >&2; exit 1; }
  npm install -g @anthropic-ai/claude-code
  echo "Installed Claude Code: $(claude --version)"
}

case "$TOOL" in
  claude-code) install_claude_code ;;
  "") echo "Missing --tool. Usage: $0 --tool claude-code" >&2; exit 2 ;;
  *) echo "Unsupported tool: $TOOL" >&2; exit 2 ;;
esac
