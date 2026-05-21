# 🔐 Security Checklist - Secret Key Prevention

Critical security rules for Badminton Championship project to prevent accidental secret leakage.

---

## ⛔ GOLDEN RULE

**TUYỆT ĐỐI KHÔNG ĐƯỢC push code chứa secret keys lên Git repository.**

---

## 📋 Pre-Push Verification

### Before Every Push, Run:

```bash
# Verify no secrets in staged changes
./scripts/verify-no-secrets.sh

# If all good:
git push origin feature/your-branch-name

# If secrets found:
1. git reset HEAD                    # Unstage all
2. Edit files to remove secrets
3. git add .                         # Re-stage
4. ./scripts/verify-no-secrets.sh   # Re-check
5. git push                          # Then push
```

---

## 🚫 Protected Information (NEVER COMMIT)

### Files
- ❌ `.env` — Environment with real credentials
- ❌ `.env.local` — Personal overrides
- ❌ `secrets.json` — Credential files
- ❌ `credentials/` — Credential directories
- ❌ `*.pem`, `*.key`, `*.crt` — SSL/TLS certificates
- ❌ `google-services.json` — Firebase config (Android)
- ❌ `GoogleService-Info.plist` — Firebase config (iOS)
- ❌ `.aws/credentials` — AWS credentials

### Values
- ❌ API Keys: `sk-*`, `APIKEY=`
- ❌ Tokens: `token=`, `access_token=`, `JWT=`
- ❌ Passwords: `password=`, `passwd=`
- ❌ Database URLs: `mongodb://`, `postgresql://`, `mysql://`
- ❌ AWS Keys: `AKIA*`, `aws_access_key_id=`
- ❌ Firebase Keys: `AIza*`
- ❌ Supabase Keys: `sbp_*`

---

## ✅ What SHOULD Be Committed

- ✅ `.env.example` — Template with **dummy values**
- ✅ `.env.development` — Example with **placeholder values**
- ✅ `.env.staging` — Example with **placeholder values**
- ✅ `.env.production` — Example with **placeholder values**
- ✅ `.gitignore` — Specifying ignored files
- ✅ `pubspec.yaml` — Dependencies

---

## 🔍 Manual Verification Commands

```bash
# View what will be pushed
git diff --cached --name-only

# Check for secret patterns in staged files
git diff --cached | grep -i "secret\|password\|token\|api.key\|apikey"

# View actual content of staged files
git diff --cached

# Search entire directory for secrets
grep -r "sk-\|AKIA\|AIza\|sbp_\|password" .

# Setup git alias for quick checking
git config --global alias.verify '!./scripts/verify-no-secrets.sh'

# Then use:
git verify  # Before every push
```

---

## 🛡️ Automatic Protection

### 1. Pre-Push Hook (Recommended)

```bash
# One-time setup
./scripts/setup-git.sh

# This installs:
# - Pre-push hook to block secrets
# - Git aliases: git verify, git check-secrets
```

### 2. Pre-Commit Hook (Optional)

```bash
# Install pre-commit framework
pip install pre-commit

# In project root:
pre-commit install

# Now runs automatically before commit
```

---

## 🚨 If You Accidentally Pushed Secrets

**ACT IMMEDIATELY:**

1. **STOP using that secret:**
   - Rotate API key in Supabase/AWS/Firebase
   - Change password in production systems
   - Revoke tokens that were exposed

2. **Notify team lead immediately**
   - Report which secret was exposed
   - When it was pushed
   - Which systems it affects

3. **Remove from git history:**
   ```bash
   # Option A: Soft reset (last commit only)
   git reset --soft HEAD~1
   git reset HEAD filename.dart
   git checkout filename.dart
   git commit -m "chore: remove secret from last commit"
   
   # Option B: Rewrite history (use if already pushed)
   git filter-repo --invert-paths --path filename.dart
   ```

4. **Force push to fix (if not on main):**
   ```bash
   git push origin --force-with-lease
   ```

5. **Document the incident**
   - What secret was exposed
   - How it was discovered
   - What was done to fix it
   - How to prevent in future

---

## ✨ Best Practices

### Read Secrets from Environment

```dart
// ✅ CORRECT
import 'dart:io' show Platform;

final supabaseUrl = Platform.environment['SUPABASE_URL'];
final apiKey = Platform.environment['SUPABASE_ANON_KEY'];

// ❌ WRONG
const String SUPABASE_URL = "https://project.supabase.co";
const String API_KEY = "sk-1234567890abcdef";
```

### Use Environment Variables Only

```bash
# ✅ Load from .env at runtime
export SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2)
export SUPABASE_KEY=$(grep SUPABASE_KEY .env | cut -d '=' -f2)

# ❌ Never in code
const secrets = {
  'api_key': 'sk-abc123xyz',
  'db_password': 'my-password'
};
```

---

## 📚 Related Documentation

- [Layer 10: Git Workflow - Secret Key Security](./.claude/layers/10_git_workflow/index.md#-secret-key-security)
- [Layer 7: Security](./.claude/layers/7_security/index.md)
- [ENV_SETUP.md](./ENV_SETUP.md) — Environment configuration
- [CLAUDE.md](./CLAUDE.md#critical-conventions---must-follow) — Critical conventions

---

## 📞 Quick Links

- Script: `./scripts/verify-no-secrets.sh`
- Setup: `./scripts/setup-git.sh`
- Hook: `.git/hooks/pre-push.sample`

---

## ✅ Verification Checklist

Before pushing to GitHub:

```bash
# 1. Run verification
./scripts/verify-no-secrets.sh

# 2. Check specific patterns
git diff --cached | grep -i "secret\|password\|token\|api"

# 3. View staged files
git diff --cached --name-only

# 4. If clean, push
git push origin feature/your-branch
```

---

**Last Updated**: 2026-05-21
**Severity Level**: 🔴 CRITICAL - Team must follow religiously
