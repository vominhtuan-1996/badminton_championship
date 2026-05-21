#!/usr/bin/env python3
"""
Script to check Claude API token usage
Tính toán và hiển thị số token đã sử dụng trong các API calls
"""

import os
import json
import sys
from datetime import datetime
from pathlib import Path
from typing import Optional
import anthropic


class ClaudeTokenMonitor:
    """Monitor Claude API token usage"""

    def __init__(self, log_file: str = "claude_token_usage.json"):
        self.client = anthropic.Anthropic(api_key=os.environ.get("ANTHROPIC_API_KEY"))
        self.log_file = Path(log_file)
        self.total_input_tokens = 0
        self.total_output_tokens = 0
        self.total_requests = 0
        self.usage_history = []

        # Load existing log if exists
        self._load_history()

    def _load_history(self):
        """Load existing token usage history"""
        if self.log_file.exists():
            with open(self.log_file, "r") as f:
                data = json.load(f)
                self.usage_history = data.get("history", [])
                self.total_input_tokens = data.get("total_input_tokens", 0)
                self.total_output_tokens = data.get("total_output_tokens", 0)
                self.total_requests = data.get("total_requests", 0)

    def _save_history(self):
        """Save token usage history to file"""
        data = {
            "total_input_tokens": self.total_input_tokens,
            "total_output_tokens": self.total_output_tokens,
            "total_requests": self.total_requests,
            "history": self.usage_history,
            "last_updated": datetime.now().isoformat(),
        }
        with open(self.log_file, "w") as f:
            json.dump(data, f, indent=2)

    def test_api_call(self, prompt: str, model: str = "claude-opus-4-7") -> dict:
        """
        Make test API call and track token usage
        """
        try:
            message = self.client.messages.create(
                model=model,
                max_tokens=100,
                messages=[{"role": "user", "content": prompt}],
            )

            # Extract token usage
            input_tokens = message.usage.input_tokens
            output_tokens = message.usage.output_tokens

            # Update totals
            self.total_input_tokens += input_tokens
            self.total_output_tokens += output_tokens
            self.total_requests += 1

            # Record usage
            usage_record = {
                "timestamp": datetime.now().isoformat(),
                "model": model,
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "total_tokens": input_tokens + output_tokens,
                "prompt_preview": prompt[:50] + "..." if len(prompt) > 50 else prompt,
            }
            self.usage_history.append(usage_record)

            # Save to file
            self._save_history()

            return {
                "success": True,
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "total_tokens": input_tokens + output_tokens,
                "response": message.content[0].text,
            }

        except anthropic.APIError as e:
            return {"success": False, "error": str(e)}

    def get_usage_stats(self) -> dict:
        """Get comprehensive token usage statistics"""
        total = self.total_input_tokens + self.total_output_tokens
        avg_input = (
            self.total_input_tokens / self.total_requests if self.total_requests > 0 else 0
        )
        avg_output = (
            self.total_output_tokens / self.total_requests if self.total_requests > 0 else 0
        )

        return {
            "total_requests": self.total_requests,
            "total_input_tokens": self.total_input_tokens,
            "total_output_tokens": self.total_output_tokens,
            "total_tokens": total,
            "average_input_tokens": round(avg_input, 2),
            "average_output_tokens": round(avg_output, 2),
            "average_total_tokens": round((avg_input + avg_output), 2),
        }

    def display_stats(self):
        """Display token usage statistics in a nice format"""
        stats = self.get_usage_stats()

        print("\n" + "=" * 60)
        print("📊 CLAUDE API TOKEN USAGE STATISTICS".center(60))
        print("=" * 60)

        print(f"\n📈 Overall Statistics:")
        print(f"   Total Requests: {stats['total_requests']}")
        print(f"   Total Tokens Used: {stats['total_tokens']:,}")
        print(f"   ├─ Input Tokens: {stats['total_input_tokens']:,}")
        print(f"   └─ Output Tokens: {stats['total_output_tokens']:,}")

        print(f"\n📝 Average Per Request:")
        print(f"   Input Tokens: {stats['average_input_tokens']}")
        print(f"   Output Tokens: {stats['average_output_tokens']}")
        print(f"   Total Tokens: {stats['average_total_tokens']}")

        # Show last 5 requests
        if self.usage_history:
            print(f"\n⏱️  Last 5 Requests:")
            for i, record in enumerate(self.usage_history[-5:], 1):
                time = record["timestamp"].split("T")[1][:8]
                tokens = record["total_tokens"]
                prompt = record["prompt_preview"]
                print(f"   {i}. [{time}] {tokens:>4} tokens - {prompt}")

        print("\n" + "=" * 60)
        print(f"Log file: {self.log_file}".center(60))
        print("=" * 60 + "\n")

    def reset_stats(self):
        """Reset all token usage statistics"""
        self.total_input_tokens = 0
        self.total_output_tokens = 0
        self.total_requests = 0
        self.usage_history = []
        self._save_history()
        print("✅ Token usage statistics have been reset!")


def main():
    """Main function"""
    monitor = ClaudeTokenMonitor()

    if len(sys.argv) > 1:
        command = sys.argv[1].lower()

        if command == "test":
            # Test API call
            prompt = sys.argv[2] if len(sys.argv) > 2 else "Xin chào Claude! Đây là test token usage."
            model = sys.argv[3] if len(sys.argv) > 3 else "claude-opus-4-7"

            print(f"\n🚀 Making test API call with model: {model}")
            print(f"📝 Prompt: {prompt}\n")

            result = monitor.test_api_call(prompt, model)

            if result["success"]:
                print(f"✅ API Call Successful!")
                print(f"   Input Tokens: {result['input_tokens']}")
                print(f"   Output Tokens: {result['output_tokens']}")
                print(f"   Total Tokens: {result['total_tokens']}")
                print(f"\n📄 Response:\n{result['response']}\n")
            else:
                print(f"❌ API Call Failed: {result['error']}")

        elif command == "stats":
            # Display statistics
            monitor.display_stats()

        elif command == "reset":
            # Reset statistics
            confirm = (
                input("⚠️  Are you sure you want to reset all statistics? (yes/no): ")
                .lower()
                .strip()
            )
            if confirm == "yes":
                monitor.reset_stats()
            else:
                print("❌ Reset cancelled")

        elif command == "json":
            # Export as JSON
            stats = monitor.get_usage_stats()
            print(json.dumps(stats, indent=2))

        else:
            print(f"❌ Unknown command: {command}")
            print_help()
    else:
        print_help()


def print_help():
    """Print help message"""
    help_text = """
╔════════════════════════════════════════════════════════════╗
║         Claude API Token Usage Checker                    ║
╚════════════════════════════════════════════════════════════╝

📖 Usage:
  python check_claude_token_usage.py <command> [args]

🔧 Commands:

  test [prompt] [model]
    - Make a test API call and track token usage
    - prompt: (optional) Custom prompt (default: greeting)
    - model: (optional) Model name (default: claude-opus-4-7)

    Examples:
      python check_claude_token_usage.py test
      python check_claude_token_usage.py test "Explain quantum computing"
      python check_claude_token_usage.py test "Hello" claude-sonnet-4-6

  stats
    - Display token usage statistics
    - Shows total/average tokens, request count, and history

    Example:
      python check_claude_token_usage.py stats

  reset
    - Reset all token usage statistics
    - Requires confirmation

    Example:
      python check_claude_token_usage.py reset

  json
    - Export statistics as JSON
    - Useful for integration with other tools

    Example:
      python check_claude_token_usage.py json

⚙️  Environment Variables:
  ANTHROPIC_API_KEY - Your Claude API key (required)

📊 Output Files:
  claude_token_usage.json - Token usage history and statistics

🔑 Required:
  - Python 3.8+
  - anthropic package: pip install anthropic

📝 Examples:

  1. Test with default prompt:
     python check_claude_token_usage.py test

  2. Test with custom prompt:
     python check_claude_token_usage.py test "What is badminton?"

  3. Check statistics:
     python check_claude_token_usage.py stats

  4. Export to JSON:
     python check_claude_token_usage.py json > token_stats.json

💡 Tips:
  - Set ANTHROPIC_API_KEY in your environment before running
  - Token usage history is saved in claude_token_usage.json
  - Run 'stats' command to see detailed usage information
"""
    print(help_text)


if __name__ == "__main__":
    main()
