#!/bin/bash
# Custom Claude Code Command: check-tokens
# Usage: /check-tokens [stats|test|reset|json]
# Check Claude API token usage

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SCRIPTS_DIR="$PROJECT_ROOT/scripts"
ENV_FILE="$PROJECT_ROOT/.env"

# Load .env if exists
if [ -f "$ENV_FILE" ]; then
    export $(cat "$ENV_FILE" | grep -v '^#' | grep -v '^$' | xargs)
fi

# Check dependencies
if ! python3 -c "import anthropic" 2>/dev/null; then
    echo "❌ Error: anthropic package not installed"
    echo "Install with: pip3 install anthropic"
    exit 1
fi

# Default command
CMD="${1:-stats}"

case "$CMD" in
    stats)
        python3 "$SCRIPTS_DIR/check_claude_token_usage.py" stats
        ;;
    test)
        PROMPT="${2:-Test Claude API token usage}"
        MODEL="${3:-claude-opus-4-7}"
        python3 "$SCRIPTS_DIR/check_claude_token_usage.py" test "$PROMPT" "$MODEL"
        ;;
    reset)
        python3 "$SCRIPTS_DIR/check_claude_token_usage.py" reset
        ;;
    json)
        python3 "$SCRIPTS_DIR/check_claude_token_usage.py" json
        ;;
    help|--help|-h)
        cat << 'EOF'
╔════════════════════════════════════════════════════════════╗
║        Claude Token Usage Checker - Custom Command         ║
╚════════════════════════════════════════════════════════════╝

📖 Usage: /check-tokens [command] [args]

🔧 Commands:

  /check-tokens stats
    Display token usage statistics

  /check-tokens test [prompt] [model]
    Test API call and track tokens
    - prompt: (optional) Custom prompt
    - model: (optional) Model name

  /check-tokens reset
    Reset all statistics

  /check-tokens json
    Export as JSON

  /check-tokens help
    Show this help message

📊 Examples:

  /check-tokens stats
  /check-tokens test "Hello Claude"
  /check-tokens test "Write code" claude-sonnet-4-6
  /check-tokens json
  /check-tokens reset

EOF
        ;;
    *)
        echo "❌ Unknown command: $CMD"
        echo "Use: /check-tokens help"
        exit 1
        ;;
esac
