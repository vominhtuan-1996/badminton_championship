#!/bin/bash
# Load environment variables from .env file

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$PROJECT_ROOT/.env"

if [ -f "$ENV_FILE" ]; then
    export $(cat "$ENV_FILE" | grep -v '^#' | grep -v '^$' | xargs)
    echo "✅ Loaded environment from $ENV_FILE"
else
    echo "⚠️  .env file not found at $ENV_FILE"
    echo "📝 Create it from .env.example:"
    echo "   cp $PROJECT_ROOT/.env.example $PROJECT_ROOT/.env"
    echo "   # Then edit and add your ANTHROPIC_API_KEY"
fi
