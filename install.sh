#!/usr/bin/env bash
# agent-team installer
# Installs agent-team CLI by symlinking to a directory in PATH

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_SOURCE="$SCRIPT_DIR/bin/agent-team"

echo -e "${BOLD}agent-team installer${NC}"
echo ""

# Check prerequisites
echo -e "${BOLD}Checking prerequisites...${NC}"
MISSING=()

# Bash 3+
if [ -n "$BASH_VERSION" ]; then
  BASH_MAJOR="${BASH_VERSION%%.*}"
  if [ "$BASH_MAJOR" -ge 3 ]; then
    echo -e "  ${GREEN}OK${NC}   bash $BASH_VERSION"
  else
    MISSING+=("bash 3+ (found $BASH_VERSION)")
  fi
else
  MISSING+=("bash 3+")
fi

# python3
if command -v python3 >/dev/null 2>&1; then
  echo -e "  ${GREEN}OK${NC}   python3 $(python3 --version 2>&1 | awk '{print $2}')"
else
  MISSING+=("python3")
fi

# git
if command -v git >/dev/null 2>&1; then
  echo -e "  ${GREEN}OK${NC}   git $(git --version | awk '{print $3}')"
else
  MISSING+=("git")
fi

# tmux
if command -v tmux >/dev/null 2>&1; then
  echo -e "  ${GREEN}OK${NC}   tmux $(tmux -V 2>&1 | awk '{print $2}')"
else
  echo -e "  ${YELLOW}WARN${NC} tmux not found (needed to run scaffolded projects)"
fi

if [ ${#MISSING[@]} -gt 0 ]; then
  echo ""
  echo -e "${RED}Missing required dependencies:${NC}"
  for dep in "${MISSING[@]}"; do
    echo "  - $dep"
  done
  exit 1
fi

echo ""

# Determine install directory
INSTALL_DIR=""

if [ -d "$HOME/.local/bin" ] && echo "$PATH" | tr ':' '\n' | grep -qx "$HOME/.local/bin"; then
  INSTALL_DIR="$HOME/.local/bin"
elif echo "$PATH" | tr ':' '\n' | grep -qx "/usr/local/bin"; then
  INSTALL_DIR="/usr/local/bin"
else
  # Default to ~/.local/bin, creating if needed
  INSTALL_DIR="$HOME/.local/bin"
fi

echo -e "${BOLD}Installing...${NC}"

# Create install dir if needed
if [ ! -d "$INSTALL_DIR" ]; then
  echo -e "  Creating $INSTALL_DIR"
  mkdir -p "$INSTALL_DIR"
fi

# Create symlink
LINK_PATH="$INSTALL_DIR/agent-team"
if [ -L "$LINK_PATH" ] || [ -e "$LINK_PATH" ]; then
  echo -e "  Removing existing $LINK_PATH"
  rm -f "$LINK_PATH"
fi

ln -s "$BIN_SOURCE" "$LINK_PATH"
echo -e "  ${GREEN}OK${NC}   Linked $LINK_PATH -> $BIN_SOURCE"

# Check if install dir is in PATH
if ! echo "$PATH" | tr ':' '\n' | grep -qx "$INSTALL_DIR"; then
  echo ""
  echo -e "${YELLOW}NOTE:${NC} $INSTALL_DIR is not in your PATH."
  echo "Add this to your shell profile (~/.bashrc, ~/.zshrc, etc.):"
  echo ""
  echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
  echo ""
fi

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "Usage:"
echo "  agent-team init my-project --preset fullstack-web"
echo "  agent-team --help"
echo ""
echo "To uninstall:"
echo "  rm $LINK_PATH"
