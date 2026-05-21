# 🔐 Security Setup Guide

Complete guide for setting up secret key protection in the Badminton Championship project.

---

## 🚀 Quick Setup (First Time)

### 1. Clone Repository

```bash
git clone https://github.com/tuanvm37/badminton-championship.git
cd badminton-championship
```

### 2. Run Setup Script

```bash
# This configures everything:
# - Git commit template
# - Git user config
# - Pre-push hook for secret checking
# - Git aliases (git verify, git check-secrets)
./scripts/setup-git.sh
```

### 3. Verify Setup

```bash
# Test that verification script works
./scripts/verify-no-secrets.sh

# Should output:
# ✅ ✨ SAFE! No secrets detected
```

---

## 🛡️ Protection Layers

### Layer 1: Pre-Push Hook (Automatic)

```bash
# Installed by setup-git.sh
# Automatically runs before git push
# Blocks push if secrets detected

# To install manually:
cp .git/hooks/pre-push.sample .git/hooks/pre-push
chmod +x .git/hooks/pre-push
```

### Layer 2: Git Aliases (Quick Check)

```bash
# Setup by setup-git.sh
git verify                # Check current staged changes
git check-secrets         # Same as above

# Use before committing
git verify || echo "⚠️ Secrets found, fix before commit"
```

### Layer 3: Manual Verification (On-Demand)

```bash
# Run the verification script anytime
./scripts/verify-no-secrets.sh

# Check specific patterns
git diff --cached | grep -i "secret\|password\|token\|api.key"
```

### Layer 4: GitHub Branch Protection (Admin)

**Set by repository admin:**

1. Go to GitHub Settings → Branches
2. Add branch protection for `main` and `develop`
3. Enable:
   - ✅ Require pull request reviews
   - ✅ Require status checks to pass
   - ✅ Require branches to be up to date

---

## 📋 Developer Workflow

### Before Every Commit

```bash
# 1. Make changes
vim lib/features/auth/auth_service.dart

# 2. Stage changes
git add lib/features/auth/auth_service.dart

# 3. Verify no secrets (CRITICAL)
./scripts/verify-no-secrets.sh

# 4. If safe, commit
git commit -m "feat(auth): add password reset"

# 5. Push to your branch
git push origin feature/password-reset
```

### If Secrets Detected

```bash
# Output shows:
# ❌ ⛔ STOP! Potential secrets detected

# Actions:
git reset HEAD                    # Unstage all
# Remove secrets from files
vim lib/features/auth/auth_service.dart
git add lib/features/auth/auth_service.dart
./scripts/verify-no-secrets.sh   # Verify again
git commit -m "feat(auth): add password reset"
git push origin feature/password-reset
```

---

## ✅ Checklist for Code Review

Reviewers should check:

- [ ] No `.env` file in commits
- [ ] No hardcoded API keys
- [ ] No password/token values in code
- [ ] No `.pem`, `.key`, or credential files
- [ ] Environment variables used instead of hardcoding
- [ ] `.env.example` updated if new env vars added

---

## 🔍 What Gets Detected

### API Keys & Credentials

```
sk-[a-zA-Z0-9_-]{20,}           # Anthropic/OpenAI keys
AKIA[0-9A-Z]{16}                 # AWS keys
AIza[0-9A-Za-z\-_]{35}           # Google API keys
sbp_[a-zA-Z0-9_]                # Supabase keys
```

### Secrets

```
password = "..."
api_key = "..."
secret_key = "..."
token = "..."
```

### Private Keys

```
BEGIN RSA PRIVATE KEY
BEGIN OPENSSH PRIVATE KEY
BEGIN EC PRIVATE KEY
-----BEGIN PRIVATE KEY
```

### Files

```
.env (with credentials)
secrets.json
*.pem, *.key, *.crt
google-services.json
GoogleService-Info.plist
```

---

## 🚨 Emergency: Secrets Already Pushed

**If you pushed secrets to GitHub:**

### Immediate Action (Within Minutes)

1. **Rotate the secret immediately:**
   ```bash
   # For Supabase keys: rotate in Supabase dashboard
   # For API keys: regenerate in service dashboard
   # For passwords: change immediately
   ```

2. **Notify team lead:**
   - Which secret was exposed
   - When it was pushed
   - Which systems it affects

3. **Create incident ticket:**
   - Label: `security`, `urgent`
   - Include what was exposed and timeline

### Fix Commits

4. **Remove from git history:**
   ```bash
   # Option A: Last commit only
   git reset --soft HEAD~1
   git reset HEAD filename.dart
   git checkout filename.dart
   git commit -m "chore: remove secret"
   
   # Option B: Rewrite entire history
   git filter-repo --invert-paths --path filename.dart
   git push origin --force-with-lease
   ```

5. **Verify removed:**
   ```bash
   git log --oneline -10
   git show HEAD
   # Verify no secrets in output
   ```

### Follow-Up

6. **Update procedures:**
   - Document how it happened
   - Add preventive measures
   - Update team documentation
   - Schedule security training

---

## 🔧 Advanced Setup

### GitHub Advanced Security (Recommended)

GitHub can automatically scan for secrets:

1. Go to repo Settings → Code security & analysis
2. Enable:
   - ✅ Secret scanning
   - ✅ Push protection
   - ✅ Dependabot alerts

### GitGuardian Integration (Optional)

```bash
# Install GitGuardian CLI
pip install ggshield

# Scan before push
ggshield secret scan pre-commit
```

### Pre-Commit Framework (Optional)

```bash
# Install
pip install pre-commit

# Setup in project
pre-commit install

# Now runs before every commit
```

---

## 📚 Documentation

- **Quick Reference**: [SECURITY_CHECKLIST.md](./SECURITY_CHECKLIST.md)
- **Detailed Guide**: [.claude/layers/10_git_workflow/index.md](./.claude/layers/10_git_workflow/index.md#-secret-key-security)
- **Environment Setup**: [ENV_SETUP.md](./ENV_SETUP.md)
- **General Security**: [.claude/layers/7_security/index.md](./.claude/layers/7_security/index.md)

---

## 🎯 Key Commands Reference

```bash
# Setup (first time only)
./scripts/setup-git.sh

# Before every push
./scripts/verify-no-secrets.sh

# Git aliases (after setup)
git verify                        # Check for secrets
git check-secrets                 # Same

# Manual checks
git diff --cached | grep -i secret
git diff --cached --name-only
grep -r "sk-\|AKIA\|AIza" .

# If secrets found
git reset HEAD                    # Unstage all
# Fix files...
git add .
./scripts/verify-no-secrets.sh   # Check again
git commit -m "fix: message"
git push origin branch-name
```

---

## ❓ FAQ

**Q: Can I commit .env.example?**
A: YES! Commit `.env.example` with **dummy/placeholder values** so team knows what variables are needed.

**Q: What if I need secrets for local testing?**
A: Use `.env` (gitignored) for real values. Copy from `.env.example`:
```bash
cp .env.example .env
# Edit .env with YOUR real credentials (never commit)
```

**Q: The script blocked my push. What do I do?**
A: Read the error message. Usually:
```bash
git reset HEAD                    # Unstage
# Remove the secret lines from files
git add .
./scripts/verify-no-secrets.sh   # Verify again
git push origin branch-name       # Should work now
```

**Q: Can I bypass the pre-push hook?**
A: Technically yes (`git push --no-verify`) but **DON'T**. The hook exists for team safety.

**Q: What if I'm 100% sure I'm not adding secrets?**
A: Still run `./scripts/verify-no-secrets.sh`. False positives are rare and easy to debug.

---

## 📞 Support

- **Questions?** Ask team lead
- **Found a bug in script?** Report issue with:
  ```bash
  ./scripts/verify-no-secrets.sh 2>&1 | tee error.log
  ```
- **Want to improve script?** Submit PR with improvements

---

**Last Updated**: 2026-05-21
**Severity**: 🔴 **CRITICAL** - Team must follow these practices
