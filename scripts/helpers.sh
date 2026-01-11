#!/usr/bin/env bash
# shellcheck disable=SC1091
# Helper functions for Bash scripts with colorized output

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Function to run commands with error catching
run_cmd() {
    local cmd="$*"
    echo "Running: $cmd"
    if $cmd; then
        echo -e "${GREEN}Success:${NC} $cmd"
    else
        echo -e "${RED}Error:${NC} $cmd"
        exit 1
    fi
}

