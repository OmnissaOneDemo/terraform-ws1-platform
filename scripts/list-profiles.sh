#!/usr/bin/env bash
# Wrapper: delegates to terraform-provider-uem's list-profiles tool.
# Both repos must be checked out under the same parent directory:
#
#   Omnissa-IaC/
#     terraform-provider-uem/   <-- contains the real implementation
#     terraform-ws1-platform/   <-- this repo
#
# Usage: ./scripts/list-profiles.sh [--env ENV_FILE] [--platform PLATFORM]
#
# Examples:
#   ./scripts/list-profiles.sh                                    # list all profiles
#   ./scripts/list-profiles.sh --platform AppleOsX                # macOS only
#   ./scripts/list-profiles.sh --env .env.prod --platform Android # prod, Android only

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLATFORM_REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PROVIDER_REPO="${PLATFORM_REPO_ROOT}/../terraform-provider-uem"
TARGET_SCRIPT="$PROVIDER_REPO/scripts/list-profiles.sh"

if [[ ! -f "$TARGET_SCRIPT" ]]; then
    echo "Error: Cannot find terraform-provider-uem repo at:"
    echo "       $PROVIDER_REPO"
    echo ""
    echo "Ensure both repos are cloned under the same parent directory:"
    echo "  <parent>/"
    echo "    terraform-provider-uem/"
    echo "    terraform-ws1-platform/"
    exit 1
fi

# If no --env argument is provided, check for .env in the platform repo
ENV_FILE_PATH="$PLATFORM_REPO_ROOT/.env"
if [[ ! " $* " =~ " --env " ]] && [[ -f "$ENV_FILE_PATH" ]]; then
    set -- "$@" --env "$ENV_FILE_PATH"
fi

# cd into the provider repo so that common.sh's `git rev-parse --show-toplevel`
# resolves to terraform-provider-uem (not the caller's repo).
cd "$PROVIDER_REPO"
exec "$TARGET_SCRIPT" "$@"
