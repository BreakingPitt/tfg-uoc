#!/usr/bin/env bash
# Script to run Trivy using Docker with colored output
# Usage:
#   ./run-trivy.sh <path1> [path2 ...]
#
# Examples:
#   ./run-trivy.sh .                       # scan repo (fs)
#   ./run-trivy.sh ./infrastructure        # scan IaC folder
#   ./run-trivy.sh Dockerfile              # scan a Dockerfile
#
# Notes:
# - Uses Trivy "fs" scan (filesystem): detects vulnerabilities, secrets (optional), misconfig (IaC).
# - Exit code is non-zero if HIGH/CRITICAL issues are found (configurable below).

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

# Configurable defaults
TRIVY_IMAGE="aquasec/trivy:latest"
SEVERITY="${SEVERITY:-HIGH,CRITICAL}"     # What severities should fail the scan
EXIT_CODE="${EXIT_CODE:-1}"              # 1 = fail if findings match severity; 0 = never fail
SCANNERS="${SCANNERS:-vuln,misconfig}"   # add "secret" if you want: vuln,misconfig,secret
FORMAT="${FORMAT:-table}"                # table|json|sarif|template

# Cache (speeds up subsequent runs). Uses a docker volume.
CACHE_VOL="trivy-cache"

# Optional: pull latest image
# docker pull "${TRIVY_IMAGE}" >/dev/null 2>&1 || true

run_trivy_fs() {
  local TARGET="$1"
  local ABS_PATH
  ABS_PATH="$(realpath "$TARGET" 2>/dev/null || echo "$TARGET")"

  if [ ! -e "$ABS_PATH" ]; then
    echo -e "${RED}Error: Path '$ABS_PATH' does not exist.${NC}"
    return 0
  fi

  local MOUNT_DIR
  local IN_CONTAINER_TARGET

  if [ -d "$ABS_PATH" ]; then
    MOUNT_DIR="$ABS_PATH"
    IN_CONTAINER_TARGET="."
  else
    MOUNT_DIR="$(dirname "$ABS_PATH")"
    IN_CONTAINER_TARGET="$(basename "$ABS_PATH")"
  fi

  echo -e "${GREEN}Running Trivy on '${ABS_PATH}'...${NC}"
  echo -e "${BLUE}Scanners: ${SCANNERS} | Severity: ${SEVERITY} | Format: ${FORMAT}${NC}"

  # Run Trivy inside Docker
  if docker run --rm \
      -v "${MOUNT_DIR}:/work:ro" \
      -v "${CACHE_VOL}:/root/.cache/" \
      -w /work \
      "${TRIVY_IMAGE}" \
      fs \
      --scanners "${SCANNERS}" \
      --severity "${SEVERITY}" \
      --exit-code "${EXIT_CODE}" \
      --format "${FORMAT}" \
      --no-progress \
      "${IN_CONTAINER_TARGET}"; then

    echo -e "${GREEN}✔ Trivy: no ${SEVERITY} issues detected in '${TARGET}'.${NC}"
  else
    echo -e "${RED}✖ Trivy found issues in '${TARGET}'.${NC}"
    # Do not exit immediately; allow scanning multiple targets
  fi

  echo
}

for TARGET in "$@"; do
  run_trivy_fs "$TARGET"
done
