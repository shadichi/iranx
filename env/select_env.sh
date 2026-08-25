#!/usr/bin/env bash

# Copies a flavor file to project root as `.env`, validates required keys,
# then runs envied codegen.
#
# Flavor files:
# env/envs/main.env
# env/envs/prod.env
# env/envs/dev.env
#
# Required keys:
# env/required_env_keys.txt
#
# Usage:
# ./env/select_env.sh <prod|main|dev>
# ./env/select_env.sh <prod|main|dev> --copy-only

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

FLAVOR="${1:-}"
COPY_ONLY=false

if [[ "${2:-}" == "--copy-only" ]]; then
    COPY_ONLY=true
fi

if [[ -z "$FLAVOR" ]]; then
    echo "Usage: $0 <prod|main|dev> [--copy-only]" >&2
    exit 1
fi

case "$FLAVOR" in
    production|prod)
        NAME="prod"
        ;;
    main)
        NAME="main"
        ;;
    dev|development)
        NAME="dev"
        ;;
    *)
        echo "❌ Unknown flavor: $FLAVOR (use prod, main, or dev)" >&2
        exit 1
        ;;
esac

SRC="$ROOT/env/envs/${NAME}.env"
REQUIRED_KEYS_FILE="$ROOT/env/irx_required_keys.txt"

# Validate flavor env file
if [[ ! -f "$SRC" ]]; then
    echo "❌ Missing $SRC" >&2
    echo "   Add it from GitLab Secure Files or create it locally." >&2
    exit 1
fi

# Validate required keys file
if [[ ! -f "$REQUIRED_KEYS_FILE" ]]; then
    echo "❌ Missing required environment keys file:" >&2
    echo "   $REQUIRED_KEYS_FILE" >&2
    exit 1
fi

# Copy selected flavor to project root
cp "$SRC" "$ROOT/.env"

echo "✅ Copied env/envs/${NAME}.env -> .env"

# Read required environment variables from required_env_keys.txt.
#
# Rules:
# - Empty lines are ignored
# - Lines starting with # are ignored
# - Whitespace around variable names is ignored
REQUIRED_VARS=()

while IFS= read -r var || [[ -n "$var" ]]; do
    # Remove leading/trailing whitespace
    var="$(echo "$var" | xargs)"

    # Skip empty lines and comments
    [[ -z "$var" ]] && continue
    [[ "$var" == \#* ]] && continue

    REQUIRED_VARS+=("$var")
done < "$REQUIRED_KEYS_FILE"

if ((${#REQUIRED_VARS[@]} == 0)); then
    echo "❌ No required environment keys found in:" >&2
    echo "   $REQUIRED_KEYS_FILE" >&2
    exit 1
fi

echo "🔍 Validating ${#REQUIRED_VARS[@]} required environment keys..."

missing=()

for var in "${REQUIRED_VARS[@]}"; do
    if ! grep -qE "^${var}=.+$" "$ROOT/.env"; then
        missing+=("$var")
    fi
done

if ((${#missing[@]} > 0)); then
    echo "❌ ${SRC} is missing or has empty required keys:" >&2

    printf '   - %s\n' "${missing[@]}" >&2

    echo "" >&2
    echo "Update the GitLab Secure File (${NAME}.env) to match:" >&2
    echo "   $REQUIRED_KEYS_FILE" >&2

    exit 1
fi

echo "✅ All required env keys present"

# Skip build_runner in CI prepare-env stage
if [[ "$COPY_ONLY" == true ]]; then
    echo "✅ Copy-only mode; skipping build_runner."
    exit 0
fi

echo "⌛️ Running build_runner clean..."
(
    cd "$ROOT"
    dart run build_runner clean
)

echo "⌛️ Running build_runner build..."
(
    cd "$ROOT"
    dart run build_runner build --delete-conflicting-outputs
)

echo "✅ Environment switched to ${NAME} and irx_env.g.dart generated."