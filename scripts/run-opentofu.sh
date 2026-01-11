#!/usr/bin/env bash
# shellcheck disable=SC1091
# Wrapper to run "tofu" (OpenTofu) inside Docker with colored output

set -euo pipefail

# Load helpers relative to this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/helpers.sh"

# Default path to code (current directory)
TOFU_PATH="$(pwd)"

usage() {
    echo -e "${YELLOW}Usage: $0 [--path <dir>] <tofu-command> [args...]${NC}"
    echo
    echo "Examples:"
    echo "  $0 init"
    echo "  $0 --path ./infra plan -var=\"env=dev\""
    exit 1
}

# Parse flags
while [[ $# -gt 0 ]]; do
    case "$1" in
        --path)
            TOFU_PATH="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            # First non-flag argument is the tofu command
            break
            ;;
    esac
done

# Ensure at least one tofu command is provided
if [[ $# -lt 1 ]]; then
    usage
fi

# Validate path
if [[ ! -d "$TOFU_PATH" ]]; then
    echo -e "${RED}Error: Path '$TOFU_PATH' does not exist or is not a directory.${NC}"
    exit 1
fi

# Resolve absolute path
TOFU_PATH="$(cd "$TOFU_PATH" && pwd)"

# Ensure Docker is installed
if ! command -v docker >/dev/null 2>&1; then
    echo -e "${RED}Error: Docker is not installed or not in PATH.${NC}"
    exit 1
fi

echo -e "${BLUE}Running tofu in Docker...${NC}"
echo -e "${BLUE}Path: ${TOFU_PATH}${NC}"
echo -e "${BLUE}Command: tofu $*${NC}"

run_cmd docker run --rm \
    -v "${TOFU_PATH}:/mnt" \
    -v "${HOME}/.aws:/root/.aws:ro" \
    -e AWS_PROFILE="${AWS_PROFILE:-default}" \
    -e AWS_REGION="${AWS_REGION:-eu-west-1}" \
    -e AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-eu-west-1}" \
    -w /mnt \
    ghcr.io/opentofu/opentofu:latest \
    "$@"

echo -e "${GREEN}✔ tofu command completed successfully.${NC}"

