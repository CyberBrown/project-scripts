#!/bin/bash
#
# install.sh - Install project-scripts on any machine
#
# Usage:
#   curl -sSL https://raw.githubusercontent.com/CyberBrown/project-scripts/main/install.sh | bash
#   OR
#   git clone git@github.com:CyberBrown/project-scripts.git && cd project-scripts && ./install.sh

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Installing project-scripts...${NC}"

# Determine script location
if [ -f "./bin/get-started" ]; then
    # Running from cloned repo
    SCRIPT_SOURCE="./bin"
else
    # Running via curl - clone to temp and copy
    TEMP_DIR=$(mktemp -d)
    git clone --depth 1 https://github.com/CyberBrown/project-scripts.git "$TEMP_DIR" 2>/dev/null
    SCRIPT_SOURCE="$TEMP_DIR/bin"
fi

# Create directories
mkdir -p "$HOME/bin"
mkdir -p "$HOME/projects/.env-backups"

# Copy scripts
cp "$SCRIPT_SOURCE/get-started" "$HOME/bin/"
cp "$SCRIPT_SOURCE/wrap-up" "$HOME/bin/"

# Make executable
chmod +x "$HOME/bin/get-started"
chmod +x "$HOME/bin/wrap-up"

echo -e "${GREEN}Scripts installed to ~/bin/${NC}"

# Add to PATH if needed
if [[ ":$PATH:" != *":$HOME/bin:"* ]]; then
    # Detect shell config file
    if [ -f "$HOME/.bashrc" ]; then
        SHELL_RC="$HOME/.bashrc"
    elif [ -f "$HOME/.zshrc" ]; then
        SHELL_RC="$HOME/.zshrc"
    else
        SHELL_RC="$HOME/.profile"
    fi

    # Add to PATH if not already there
    if ! grep -q 'export PATH="$HOME/bin:$PATH"' "$SHELL_RC" 2>/dev/null; then
        echo '' >> "$SHELL_RC"
        echo '# project-scripts' >> "$SHELL_RC"
        echo 'export PATH="$HOME/bin:$PATH"' >> "$SHELL_RC"
        echo -e "${GREEN}Added ~/bin to PATH in $SHELL_RC${NC}"
    fi
fi

# Cleanup temp if used
if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
fi

# Check dependencies
echo -e "\n${BLUE}Checking dependencies...${NC}"

MISSING_DEPS=()

if ! command -v git &> /dev/null; then
    MISSING_DEPS+=("git")
fi

if ! command -v gh &> /dev/null; then
    echo -e "${YELLOW}Optional: GitHub CLI (gh) not found - needed for PR creation${NC}"
    echo -e "  Install: https://cli.github.com/"
fi

if ! command -v wrangler &> /dev/null; then
    echo -e "${YELLOW}Optional: Wrangler CLI not found - needed for CF secrets${NC}"
    echo -e "  Install: npm install -g wrangler"
fi

if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
    echo -e "${YELLOW}Missing required dependencies: ${MISSING_DEPS[*]}${NC}"
    exit 1
fi

echo -e "\n${GREEN}Installation complete!${NC}"
echo -e "\nReload your shell or run: ${YELLOW}source ~/.bashrc${NC}"
echo -e "\n${BLUE}Usage:${NC}"
echo -e "  get-started git@github.com:User/repo.git  - Clone and setup project"
echo -e "  wrap-up                                    - Commit, PR, backup, cleanup"
echo -e "  wrap-up -pr develop                        - PR to specific branch"
echo -e "  wrap-up -y                                 - Skip confirmation"
