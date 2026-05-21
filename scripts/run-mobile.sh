#!/bin/bash

# Run Flutter mobile app with flavor
# Usage: ./scripts/run-mobile.sh [flavor]
# Examples:
#   ./scripts/run-mobile.sh development
#   ./scripts/run-mobile.sh staging
#   ./scripts/run-mobile.sh production

FLAVOR=${1:-development}
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "🎾 Starting Badminton Championship Mobile ($FLAVOR)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Load environment
source "$PROJECT_ROOT/scripts/load-env.sh" "$FLAVOR" || exit 1

echo ""

# Go to mobile app directory
cd "$PROJECT_ROOT/clients/mobile_app" || exit 1

# Run with flavor
case "$FLAVOR" in
    development|staging|production)
        flutter run --flavor "$FLAVOR" -t lib/main_$FLAVOR.dart
        ;;
    *)
        echo "❌ Invalid flavor: $FLAVOR"
        echo "📋 Available flavors: development, staging, production"
        exit 1
        ;;
esac
