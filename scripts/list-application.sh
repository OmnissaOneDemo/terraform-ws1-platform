#!/usr/bin/env bash
# Wrapper: delegates to terraform-provider-uem's list-application tool.
# Both repos must be checked out under the same parent directory:
#
#   Omnissa-IaC/
#     terraform-provider-uem/   <-- contains the real implementation
#     terraform-ws1-platform/   <-- this repo
#
# Usage: ./scripts/list-application.sh [--env ENV_FILE] [--platform PLATFORM] [--app-type TYPE] [--page-size N]
#
# Examples:
#   ./scripts/list-application.sh                                       # list all apps
#   ./scripts/list-application.sh --platform AppleOsX                   # macOS only
#   ./scripts/list-application.sh --app-type INTERNAL                   # internal apps only
#   ./scripts/list-application.sh --env .env.prod --platform AppleOsX   # prod, macOS only

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLATFORM_REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PROVIDER_REPO="${PLATFORM_REPO_ROOT}/../terraform-provider-uem"
TARGET_SCRIPT="$PROVIDER_REPO/scripts/list-application.sh"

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
