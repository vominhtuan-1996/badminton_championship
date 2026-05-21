#!/bin/bash
# Wrapper script for Claude token usage checker
# Makes it easier to run without typing python every time

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PYTHON_SCRIPT="$SCRIPT_DIR/check_claude_token_usage.py"
ENV_FILE="$PROJECT_ROOT/.env"

# Try to load .env file if it exists
if [ -f "$ENV_FILE" ]; then
    export $(cat "$ENV_FILE" | grep -v '^#' | grep -v '^$' | xargs)
fi

# Check if API key is set
if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo "❌ Error: ANTHROPIC_API_KEY environment variable is not set"
    echo ""
    echo "📝 Setup Options:"
    echo ""
    echo "  Option 1: Create .env file (Recommended)"
    echo "    cp $ENV_FILE.example $ENV_FILE"
    echo "    # Edit .env and add your API key"
    echo "    nano $ENV_FILE"
    echo ""
    echo "  Option 2: Export in terminal"
    echo "    export ANTHROPIC_API_KEY='sk-ant-your-key'"
    echo ""
    echo "  Option 3: Add to ~/.zshrc (permanent)"
    echo "    echo 'export ANTHROPIC_API_KEY=\"sk-ant-your-key\"' >> ~/.zshrc"
    echo "    source ~/.zshrc"
    echo ""
    echo "📌 Get your API key from: https://console.anthropic.com/account/keys"
    exit 1
fi

# Check if Python script exists
if [ ! -f "$PYTHON_SCRIPT" ]; then
    echo "❌ Error: Python script not found at $PYTHON_SCRIPT"
    exit 1
fi

# Check if anthropic package is installed
if ! python3 -c "import anthropic" 2>/dev/null; then
    echo "❌ Error: anthropic package not installed"
    echo "Install it with: pip install anthropic"
    exit 1
fi

# Run the Python script with all arguments
python3 "$PYTHON_SCRIPT" "$@"
