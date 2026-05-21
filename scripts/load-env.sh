#!/bin/bash

# Environment loader script
# Usage: source scripts/load-env.sh [flavor]
# Examples:
#   source scripts/load-env.sh development
#   source scripts/load-env.sh staging
#   source scripts/load-env.sh production

set -a

FLAVOR=${1:-development}
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Check if flavor file exists
if [ -f "$PROJECT_ROOT/.env.$FLAVOR" ]; then
    echo "📦 Loading environment: $FLAVOR"
    source "$PROJECT_ROOT/.env.$FLAVOR"
elif [ -f "$PROJECT_ROOT/.env" ]; then
    echo "📦 Loading environment: .env"
    source "$PROJECT_ROOT/.env"
else
    echo "❌ Error: No .env file found"
    echo "📋 Available files:"
    ls -la "$PROJECT_ROOT"/.env* 2>/dev/null || echo "   None found"
    return 1
fi

# Export environment
export ENVIRONMENT
export BACKEND_API_URL
export BACKEND_API_TIMEOUT
export SUPABASE_URL
export SUPABASE_ANON_KEY
export SUPABASE_SERVICE_KEY
export APP_NAME
export APP_VERSION
export ENABLE_DEBUG_LOGGING
export ENABLE_ANALYTICS

set +a

echo "✅ Environment loaded:"
echo "   ENVIRONMENT: $ENVIRONMENT"
echo "   BACKEND_API_URL: $BACKEND_API_URL"
echo "   APP_NAME: $APP_NAME"
