#!/usr/bin/env bash
# Script to run ShellCheck using Docker with colored output
# Usage: ./run-shellcheck.sh script1.sh [script2.sh ...]

set -euo pipefail

#shellcheck disable=SC1091
source ./helpers.sh

# Ensure Docker is installed
if ! command -v docker >/dev/null 2>&1; then
    echo -e "${RED}Error: Docker is not installed or not in PATH.${NC}"
    exit 1
fi

# Ensure at least one argument
if [ "$#" -lt 1 ]; then
    echo -e "${YELLOW}Usage: $0 <script1.sh> [script2.sh ...]${NC}"
    exit 1
fi

# Optional: ensure latest ShellCheck image
# docker pull koalaman/shellcheck:latest >/dev/null 2>&1 || true

for SCRIPT in "$@"; do
    # Resolve absolute path
    ABS_PATH="$(realpath "$SCRIPT" 2>/dev/null || echo "$SCRIPT")"

    # Check file exists
    if [ ! -f "$ABS_PATH" ]; then
        echo -e "${RED}Error: File '$ABS_PATH' does not exist.${NC}"
        continue
    fi

    echo -e "${GREEN}Running ShellCheck on '$ABS_PATH'...${NC}"

    # Run ShellCheck inside Docker
    if docker run --rm -v "$(dirname "$ABS_PATH"):/mnt" \
        koalaman/shellcheck:latest "/mnt/$(basename "$ABS_PATH")"; then

        echo -e "${GREEN}✔ No ShellCheck issues detected in '$SCRIPT'.${NC}"
    else
        echo -e "${RED}✖ ShellCheck found issues in '$SCRIPT'.${NC}"
        # Do not exit immediately; allow checking multiple files
    fi

    echo
done

