#!/bin/bash

# Run Dart Frog backend with environment
# Usage: ./scripts/run-backend.sh [flavor]
# Examples:
#   ./scripts/run-backend.sh development
#   ./scripts/run-backend.sh staging
#   ./scripts/run-backend.sh production

FLAVOR=${1:-development}
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "🎾 Starting Badminton Championship Backend ($FLAVOR)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Load environment
source "$PROJECT_ROOT/scripts/load-env.sh" "$FLAVOR" || exit 1

echo ""

# Go to backend directory
cd "$PROJECT_ROOT/backend" || exit 1

# Copy .env file
if [ -f "$PROJECT_ROOT/.env.$FLAVOR" ]; then
    cp "$PROJECT_ROOT/.env.$FLAVOR" .env
    echo "✅ Copied .env.$FLAVOR to backend/.env"
elif [ -f "$PROJECT_ROOT/.env" ]; then
    cp "$PROJECT_ROOT/.env" .env
    echo "✅ Copied .env to backend/.env"
else
    echo "⚠️ No .env file found, using environment variables"
fi

echo ""

# Run backend
echo "🚀 Starting Dart Frog server..."
dart_frog dev
