#!/bin/bash

# Pre-push verification script
# Usage: ./scripts/verify-no-secrets.sh
# Or add to git config: git config --global alias.verify '!./scripts/verify-no-secrets.sh'

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

echo "🔍 Scanning for secrets before push..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Define secret patterns
declare -a PATTERNS=(
    "sk-[a-zA-Z0-9_-]{20,}"           # Anthropic/OpenAI API keys
    "AKIA[0-9A-Z]{16}"                 # AWS Access Keys
    "AIza[0-9A-Za-z\-_]{35}"           # Google API Keys
    "sbp_[a-zA-Z0-9_]"                # Supabase service role keys
    "password\s*[:=]\s*['\"]"          # Password assignments
    "api[_-]?key\s*[:=]\s*['\"]"       # API key assignments
    "secret[_-]?key\s*[:=]\s*['\"]"   # Secret key assignments
    "token\s*[:=]\s*['\"]"             # Token assignments
    "BEGIN RSA PRIVATE KEY"            # RSA Keys
    "BEGIN OPENSSH PRIVATE KEY"        # SSH Keys
    "BEGIN EC PRIVATE KEY"             # EC Keys
    "-----BEGIN PRIVATE KEY"           # Generic private keys
    "PRIVATE_KEY"                      # Private key variables
    "AWS_SECRET_ACCESS_KEY"            # AWS Secret
    "SUPABASE_SERVICE_KEY"             # Supabase Service Key
    "ANTHROPIC_API_KEY"                # Anthropic API Key (if hardcoded)
    "firebase_config.*password"        # Firebase config with password
    "['\"]signature['\"]:\s*['\"][^'\"]{50,}"  # Long signatures
)

found_secrets=0
secret_files=()

# Check staged files for secrets
echo ""
echo "📋 Checking staged files..."

if git diff --cached --name-only > /dev/null 2>&1; then
    while IFS= read -r file; do
        # Skip binary files
        if file "$file" | grep -q "binary"; then
            continue
        fi

        # Check each pattern
        for pattern in "${PATTERNS[@]}"; do
            if git diff --cached -- "$file" | grep -iE "$pattern" > /dev/null 2>&1; then
                if [[ ! " ${secret_files[@]} " =~ " ${file} " ]]; then
                    secret_files+=("$file")
                fi
                found_secrets=1
                echo "   ⚠️ Pattern found in: $file"
                # Show the matching lines (with context)
                git diff --cached -- "$file" | grep -iE -B 2 -A 2 "$pattern" | head -20 || true
                echo ""
            fi
        done
    done < <(git diff --cached --name-only)
fi

# Check for .env files being committed
echo "📋 Checking for .env files..."
if git diff --cached --name-only | grep -E '\.env($|\.local|\.development|\.staging|\.production)'; then
    if git diff --cached --name-only | grep -E '^\.env$|^\.env\.local$'; then
        echo "   ❌ ERROR: .env or .env.local should NOT be committed!"
        found_secrets=1
    fi
fi

# Check for other sensitive files
echo "📋 Checking for sensitive file types..."
sensitive_patterns=(
    "secrets\.json"
    "credentials\.json"
    "\.pem$"
    "\.key$"
    "\.crt$"
    "google-services\.json"
    "GoogleService-Info\.plist"
    "\.aws/credentials"
)

for pattern in "${sensitive_patterns[@]}"; do
    if git diff --cached --name-only | grep -E "$pattern"; then
        echo "   ⚠️ Sensitive file detected: $pattern"
        found_secrets=1
    fi
done

# Final verdict
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ $found_secrets -eq 1 ]; then
    echo ""
    echo "❌ ⛔ STOP! Potential secrets detected in staged changes"
    echo ""
    echo "🚨 DO NOT PUSH THIS CODE!"
    echo ""
    echo "Actions to take:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "1️⃣  UNSTAGE all changes:"
    echo "    git reset HEAD"
    echo ""
    echo "2️⃣  REMOVE secrets from files:"
    for file in "${secret_files[@]}"; do
        echo "    vim $file  # Or use your editor"
    done
    echo ""
    echo "3️⃣  RE-STAGE only safe changes:"
    echo "    git add ."
    echo ""
    echo "4️⃣  RE-RUN this verification:"
    echo "    ./scripts/verify-no-secrets.sh"
    echo ""
    echo "5️⃣  If in .env file, use .env.example instead:"
    echo "    git checkout .env"
    echo "    git add .env.example (already safe)"
    echo ""
    echo "6️⃣  If you've already pushed secrets:"
    echo "    1. IMMEDIATELY rotate all exposed keys/passwords"
    echo "    2. Contact team lead"
    echo "    3. Follow secret remediation procedure"
    echo ""
    exit 1
else
    echo ""
    echo "✅ ✨ SAFE! No secrets detected in staged changes"
    echo ""
    echo "🚀 You can now push this code safely:"
    echo "    git push origin feature/your-branch-name"
    echo ""
    exit 0
fi
