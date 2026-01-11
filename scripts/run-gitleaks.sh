#!/usr/bin/env bash
# Script to run Gitleaks using Docker with colored output
# Usage:
#   ./run-gitleaks.sh <path1> [path2 ...]
# Examples:
#   ./run-gitleaks.sh .
#   ./run-gitleaks.sh infra/ scripts/

set -euo pipefail

# shellcheck disable=SC1091
source ./helpers.sh

# Ensure Docker is installed
if ! command -v docker >/dev/null 2>&1; then
  echo -e "${RED}Error: Docker is not installed or not in PATH.${NC}"
  exit 1
fi

# Ensure at least one argument
if [ "$#" -lt 1 ]; then
  echo -e "${YELLOW}Usage: $0 <path1> [path2 ...]${NC}"
  exit 1
fi

# Optional: pull latest image
# docker pull zricethezav/gitleaks:latest >/dev/null 2>&1 || true

EXIT_CODE=0

for TARGET in "$@"; do
  ABS_PATH="$(realpath "$TARGET" 2>/dev/null || echo "$TARGET")"

  if [ ! -e "$ABS_PATH" ]; then
    echo -e "${RED}Error: Path '$ABS_PATH' does not exist.${NC}"
    EXIT_CODE=1
    continue
  fi

  echo -e "${GREEN}Running Gitleaks on '$ABS_PATH'...${NC}"

  # If target is a directory, mount it and scan it.
  # If target is a file, scan the directory and limit using --path (gitleaks supports --source; --path filtering depends on version)
  MOUNT_DIR="$ABS_PATH"
  SOURCE_IN_CONTAINER="/mnt"

  if [ -f "$ABS_PATH" ]; then
    MOUNT_DIR="$(dirname "$ABS_PATH")"
    SOURCE_IN_CONTAINER="/mnt"
    REL_FILE="$(basename "$ABS_PATH")"
    echo -e "${BLUE}Note: scanning directory and focusing on file '${REL_FILE}' (results may include other files in that folder).${NC}"
  fi

  if docker run --rm \
      -v "${MOUNT_DIR}:/mnt:ro" \
      zricethezav/gitleaks:latest detect \
      --source "${SOURCE_IN_CONTAINER}" \
      --no-git \
      --redact \
      --verbose; then
    echo -e "${GREEN}✔ No secrets detected in '$TARGET'.${NC}"
  else
    echo -e "${RED}✖ Potential secrets found in '$TARGET'.${NC}"
    EXIT_CODE=1
  fi

  echo
done

exit "$EXIT_CODE"
