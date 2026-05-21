#!/bin/bash

# Setup git configuration for the project
# Usage: ./scripts/setup-git.sh

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "🔧 Setting up Git configuration for Badminton Championship..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Configure commit template
echo "📝 Setting commit message template..."
git config commit.template "$PROJECT_ROOT/.github/commit_template.txt"

# Configure user name and email (if not set)
if ! git config user.name > /dev/null; then
    echo "👤 Git user name not set. Please enter your name:"
    read -r user_name
    git config user.name "$user_name"
    echo "✅ Git user name set to: $user_name"
else
    echo "✅ Git user name already set: $(git config user.name)"
fi

if ! git config user.email > /dev/null; then
    echo "📧 Git user email not set. Please enter your email:"
    read -r user_email
    git config user.email "$user_email"
    echo "✅ Git user email set to: $user_email"
else
    echo "✅ Git user email already set: $(git config user.email)"
fi

# Setup pre-push hook for secret verification
echo ""
echo "🪝 Setting up pre-push hook..."
if [ -f "$PROJECT_ROOT/.git/hooks/pre-push.sample" ]; then
    cp "$PROJECT_ROOT/.git/hooks/pre-push.sample" "$PROJECT_ROOT/.git/hooks/pre-push"
    chmod +x "$PROJECT_ROOT/.git/hooks/pre-push"
    echo "✅ Pre-push hook installed (checks for secrets)"
fi

# Setup git alias for secret verification
echo ""
echo "📝 Setting up git aliases..."
git config --global alias.verify '!./scripts/verify-no-secrets.sh'
git config --local alias.check-secrets '!./scripts/verify-no-secrets.sh'
echo "✅ Git aliases set (use: git verify or git check-secrets)"

# Setup hooks (if pre-commit available)
if command -v pre-commit &> /dev/null; then
    echo ""
    echo "🪝 Installing pre-commit hooks..."
    pre-commit install
    echo "✅ Pre-commit hooks installed"
else
    echo ""
    echo "⚠️ pre-commit not found (optional). Install with: pip install pre-commit"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Git configuration complete!"
echo ""
echo "📋 Useful Git Commands:"
echo "   git status              # Check current status"
echo "   git branch              # List branches"
echo "   git log --oneline -10   # View recent commits"
echo "   gh pr create            # Create pull request (needs gh CLI)"
echo ""
echo "📖 Git Workflow Documentation:"
echo "   .claude/layers/10_git_workflow/index.md"
echo ""
