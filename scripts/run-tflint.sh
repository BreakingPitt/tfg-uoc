#!/usr/bin/env bash
# Script to run TFLint using Docker with colored output
# Usage:
#   ./run-tflint.sh [--path <dir>] [--init] [--recursive] [--config <file>] [--format <compact|default|json>] [--] [extra tflint args...]
#
# Examples:
#   ./run-tflint.sh --path ./infrastructure --init
#   ./run-tflint.sh --path ./infrastructure --recursive
#   ./run-tflint.sh --path ./infrastructure --init -- --disable-rule=terraform_module_pinned_source
#
# Notes:
# - Runs tflint inside Docker.
# - Mounts your Terraform directory read-only.
# - Uses a Docker volume as plugin cache to speed up subsequent runs.

set -euo pipefail

# shellcheck disable=SC1091
source ./helpers.sh

# Defaults
TF_PATH="$(pwd)"
DO_INIT=false
RECURSIVE=false
FORMAT="compact"
CONFIG_FILE=""
TFLINT_IMAGE="ghcr.io/terraform-linters/tflint:latest"
CACHE_VOL="tflint-cache"

usage() {
  echo -e "${YELLOW}Usage: $0 [--path <dir>] [--init] [--recursive] [--config <file>] [--format <compact|default|json>] [--] [extra tflint args...]${NC}"
  echo
  echo "Examples:"
  echo "  $0 --path ./infrastructure --init"
  echo "  $0 --path ./infrastructure --recursive"
  echo "  $0 --path ./infrastructure --init -- --enable-rule=aws_instance_invalid_type"
  exit 1
}

# Parse flags
EXTRA_ARGS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --path)
      TF_PATH="$2"
      shift 2
      ;;
    --init)
      DO_INIT=true
      shift
      ;;
    --recursive)
      RECURSIVE=true
      shift
      ;;
    --config)
      CONFIG_FILE="$2"
      shift 2
      ;;
    --format)
      FORMAT="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    --)
      shift
      EXTRA_ARGS+=("$@")
      break
      ;;
    *)
      EXTRA_ARGS+=("$1")
      shift
      ;;
  esac
done

# Validate path
if [[ ! -d "$TF_PATH" ]]; then
  echo -e "${RED}Error: Path '$TF_PATH' does not exist or is not a directory.${NC}"
  exit 1
fi

TF_PATH="$(cd "$TF_PATH" && pwd)"

# Ensure Docker is installed
if ! command -v docker >/dev/null 2>&1; then
  echo -e "${RED}Error: Docker is not installed or not in PATH.${NC}"
  exit 1
fi

echo -e "${BLUE}Running tflint in Docker...${NC}"
echo -e "${BLUE}Path: ${TF_PATH}${NC}"
echo -e "${BLUE}Init: ${DO_INIT} | Recursive: ${RECURSIVE} | Format: ${FORMAT}${NC}"

# Optional init (downloads plugins)
if [[ "${DO_INIT}" == true ]]; then
  echo -e "${BLUE}Initializing TFLint plugins...${NC}"
  if [[ -n "${CONFIG_FILE}" ]]; then
    # Mount config file into container (read-only)
    CFG_ABS="$(cd "$(dirname "${CONFIG_FILE}")" && pwd)/$(basename "${CONFIG_FILE}")"
    docker run --rm \
      -v "${TF_PATH}:/work:ro" \
      -v "${CFG_ABS}:/tflint.hcl:ro" \
      -v "${CACHE_VOL}:/root/.tflint.d" \
      -w /work \
      "${TFLINT_IMAGE}" \
      --config /tflint.hcl \
      --init
  else
    docker run --rm \
      -v "${TF_PATH}:/work:ro" \
      -v "${CACHE_VOL}:/root/.tflint.d" \
      -w /work \
      "${TFLINT_IMAGE}" \
      --init
  fi
  echo -e "${GREEN}✔ TFLint init completed.${NC}"
fi

# Build lint command
CMD=(tflint "--format" "${FORMAT}")
if [[ "${RECURSIVE}" == true ]]; then
  CMD+=("--recursive")
fi
if [[ -n "${CONFIG_FILE}" ]]; then
  CMD+=("--config" "/tflint.hcl")
fi
if [[ ${#EXTRA_ARGS[@]} -gt 0 ]]; then
  CMD+=("${EXTRA_ARGS[@]}")
fi

# Run lint
echo -e "${GREEN}Running: ${CMD[*]}${NC}"

if [[ -n "${CONFIG_FILE}" ]]; then
  CFG_ABS="$(cd "$(dirname "${CONFIG_FILE}")" && pwd)/$(basename "${CONFIG_FILE}")"
  docker run --rm \
    -v "${TF_PATH}:/work:ro" \
    -v "${CFG_ABS}:/tflint.hcl:ro" \
    -v "${CACHE_VOL}:/root/.tflint.d" \
    -w /work \
    "${TFLINT_IMAGE}" \
    "${CMD[@]:1}"
else
  docker run --rm \
    -v "${TF_PATH}:/work:ro" \
    -v "${CACHE_VOL}:/root/.tflint.d" \
    -w /work \
    "${TFLINT_IMAGE}" \
    "${CMD[@]:1}"
fi

echo -e "${GREEN}✔ tflint completed successfully.${NC}"
