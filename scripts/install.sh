#!/usr/bin/env bash
# Install tools. Usage:
#   scripts/install.sh --tool claude-code
#   scripts/install.sh --tool agency-agents [-- <args for agency-agents install.sh>]
set -euo pipefail

AGENCY_REPO="https://github.com/msitarzewski/agency-agents"

TOOL=""
EXTRA=()
while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOL="${2:-}"; shift 2 ;;
    --tool=*) TOOL="${1#*=}"; shift ;;
    -h|--help)
      echo "Usage: $0 --tool {claude-code|agency-agents} [-- extra args]"; exit 0 ;;
    --) shift; EXTRA=("$@"); break ;;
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

# Clones msitarzewski/agency-agents and installs its agents into ~/.claude/agents
# (or $CLAUDE_CONFIG_DIR/agents). Extra args after "--" go to its install.sh,
# e.g. --division engineering,security or --dry-run.
install_agency_agents() {
  command -v git >/dev/null 2>&1 || { echo "git is required." >&2; exit 1; }
  local dir
  dir="$(mktemp -d)"
  trap "rm -rf '$dir'" EXIT
  git clone --depth 1 "$AGENCY_REPO" "$dir/agency-agents"
  (cd "$dir/agency-agents" && ./scripts/install.sh --tool claude-code --no-interactive "${EXTRA[@]}")
}

case "$TOOL" in
  claude-code) install_claude_code ;;
  agency-agents) install_agency_agents ;;
  "") echo "Missing --tool. Usage: $0 --tool {claude-code|agency-agents}" >&2; exit 2 ;;
  *) echo "Unsupported tool: $TOOL" >&2; exit 2 ;;
esac
