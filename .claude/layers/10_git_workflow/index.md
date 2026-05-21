# 🔄 Layer 10: Git Workflow & Version Control

Comprehensive guide cho commit, branching, pull requests, và release management trong Badminton Championship project.

---

## 📋 Table of Contents

1. [🚨 Secret Key Security](#-secret-key-security)
2. [⚙️ Generated Files & Build Artifacts](#️-generated-files--build-artifacts)
3. [Branch Strategy](#branch-strategy)
4. [Commit Message Convention](#commit-message-convention)
5. [Pull Request Workflow](#pull-request-workflow)
6. [Code Review Process](#code-review-process)
7. [Release & Tagging](#release--tagging)
8. [Common Git Operations](#common-git-operations)
9. [Git Workflow Checklist](#git-workflow-checklist)

---

## 🚨 Secret Key Security

**⛔ CRITICAL RULE**: Tuyệt đối **KHÔNG ĐƯỢC** push code chứa secret keys, API keys, credentials, tokens lên Git repository.

### 🔐 Protected Information

**NEVER commit these files:**
- `.env` — Environment variables with secrets (gitignored)
- `.env.local` — Personal environment overrides
- `secrets.json` — Credential files
- `credentials/` — Credential directories
- `*.pem`, `*.key`, `*.crt` — SSL/TLS certificates
- `google-services.json` — Firebase config (mobile)
- `GoogleService-Info.plist` — Firebase config (iOS)
- `pubspec.lock` — Dependency lock (should be committed but verify no secrets)
- Any files containing:
  - API Keys: `sk-*`, `APIKEY=`, `api_key=`
  - Tokens: `token=`, `access_token=`, `JWT=`
  - Passwords: `password=`, `passwd=`
  - Database URLs: `mongodb://`, `postgresql://`, `mysql://`
  - AWS Keys: `AKIA*`, `aws_access_key_id=`
  - Firebase Keys: `AIza*`
  - Supabase Keys: `sbp_*`, `supabase_key=`

### ✅ What SHOULD be committed

- `.env.example` — Template with dummy values
- `.env.development` — Example with placeholder values
- `.env.staging` — Example with placeholder values
- `.env.production` — Example with placeholder values
- `.gitignore` — Specifying which files to ignore
- `pubspec.yaml` — Dependencies (NOT pubspec.lock with secrets)

### 🛡️ Pre-Push Checklist

**BEFORE ANY PUSH, check:**

```bash
# 1. View files that will be pushed
git diff --cached --name-only

# 2. Check for secret patterns
git diff --cached | grep -i "secret\|password\|token\|api.key\|apikey"

# 3. View actual content of staged files
git diff --cached

# 4. Specifically check for common patterns
grep -r "sk-\|AKIA\|AIza\|sbp_\|password\|api_key" .

# 5. If found secrets, unstage and remove
git reset HEAD filename.dart
git checkout filename.dart  # Discard local changes
```

### 🔍 How to Prevent Accidental Pushes

#### Option 1: Git Hooks (Pre-commit)

```bash
# Install pre-commit (one-time)
pip install pre-commit

# Setup hooks in project
pre-commit install

# Hooks will auto-check before commit
```

Create `.pre-commit-config.yaml`:
```yaml
repos:
  - repo: https://github.com/Yelp/detect-secrets
    rev: v1.4.0
    hooks:
      - id: detect-secrets
        args: ['--baseline', '.secrets.baseline']
  
  - repo: https://github.com/gitguardian/ggshield
    rev: v1.21.0
    hooks:
      - id: ggshield
        language: python
        entry: ggshield secret scan pre-commit
        pass_filenames: true
```

#### Option 2: Manual Git Aliases

```bash
# Add to ~/.gitconfig or run:
git config --global alias.prescan '!git diff --cached --no-color | grep -E "(secret|password|token|api.?key|apikey|ssh-rsa|BEGIN.*PRIVATE|sk-|AKIA|AIza|sbp_)"'

# Before push:
git prescan  # Returns nothing if safe
```

#### Option 3: GitHub Branch Protection

1. Go to **Settings → Branches**
2. Add branch protection rules for `main` & `develop`
3. Enable:
   - ✅ Require pull request reviews
   - ✅ Require status checks to pass
   - ✅ Require branches to be up to date
   - ✅ Require code reviews from code owners
   - ✅ Require conversation resolution

### ⚠️ If You Accidentally Pushed Secrets

**IMMEDIATE ACTION REQUIRED:**

```bash
# 1. STOP using that key/secret immediately
# 2. Rotate the key in your service (Supabase, AWS, etc.)

# 3. Remove from git history (option A - soft reset)
git reset --soft HEAD~1  # Undo last commit, keep changes
git reset HEAD filename.dart  # Unstage secret file
git checkout filename.dart  # Discard changes
git commit -m "chore: remove secret key from commit"

# 4. Or, rewrite history (option B - force push)
# WARNING: Only if not merged to main!
git filter-branch --tree-filter 'rm -f filename.dart' -- HEAD
git push origin --force-with-lease

# 5. Or, use git-filter-repo (most safe)
git filter-repo --invert-paths --path filename.dart

# 6. Notify team about secret exposure
# 7. Update all services that used that key
```

### 📋 Pre-Push Verification Script

```bash
#!/bin/bash
# scripts/verify-no-secrets.sh

echo "🔍 Scanning for secrets before push..."

# Patterns to detect
PATTERNS=(
    "sk-[a-zA-Z0-9]"           # Anthropic API keys
    "AKIA[0-9A-Z]{16}"         # AWS Access Keys
    "AIza[0-9A-Za-z\-_]{35}"   # Google API Keys
    "sbp_[a-zA-Z0-9_]"         # Supabase Keys
    "password\s*=\s*['\"]"     # Password assignments
    "api[_-]?key\s*=\s*['\"]"  # API key assignments
    "token\s*=\s*['\"]"        # Token assignments
    "secret\s*=\s*['\"]"       # Secret assignments
    "BEGIN RSA PRIVATE KEY"    # RSA Keys
    "BEGIN OPENSSH PRIVATE KEY" # SSH Keys
)

found=0
for pattern in "${PATTERNS[@]}"; do
    if git diff --cached | grep -E "$pattern"; then
        found=1
    fi
done

if [ $found -eq 1 ]; then
    echo "❌ STOP! Secrets detected in staged changes"
    echo "Do NOT push this code!"
    echo ""
    echo "Actions:"
    echo "1. git reset HEAD  # Unstage all"
    echo "2. Remove secrets from files"
    echo "3. git add .  # Re-stage safe changes"
    exit 1
fi

echo "✅ No secrets detected. Safe to push."
exit 0
```

Make it executable and add to git config:
```bash
chmod +x scripts/verify-no-secrets.sh
git config --global alias.verify '!./scripts/verify-no-secrets.sh'

# Use before push:
git verify
```

### 🎯 Environment Variable Best Practices

```dart
// ✅ CORRECT: Read from environment at runtime
import 'dart:io' show Platform;

class Config {
  static String get supabaseUrl => Platform.environment['SUPABASE_URL'] ?? '';
  static String get apiKey => Platform.environment['SUPABASE_ANON_KEY'] ?? '';
}

// ❌ WRONG: Hardcoded secrets
const String SUPABASE_URL = "https://project.supabase.co";
const String API_KEY = "sk-1234567890abcdef";

// ❌ WRONG: Secrets in constants file
class Secrets {
  static const String apiKey = "sk-abc123xyz";
  static const String dbPassword = "my-secret-password";
}
```

### 📚 Related Documentation

- [[7_security]] — Complete security layer with encryption
- [[1_structure]] — .env file organization in project structure
- [ENV_SETUP.md](../../ENV_SETUP.md) — Environment configuration guide
- [GitHub Branch Protection](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches) — Official docs

---

## ⚙️ Generated Files & Build Artifacts

**⛔ CRITICAL RULE**: Tuyệt đối **KHÔNG ĐƯỢC** commit các file được auto-generate hoặc build artifacts lên Git repository.

### 🚫 Files You MUST NOT Commit

#### Dart/Flutter Generated Files
- `pubspec.lock` — Dependency lock file (use `pubspec.yaml` instead)
- `.dart_tool/` — Generated tool files
- `build/` — Build output directory
- `.g.dart` — Generated Dart files (freezed, json_serializable, etc.)
- `coverage/` — Code coverage reports
- `.packages` — Package cache

#### Flutter/Mobile Build Files
- `.dart_tool/` — Dart analysis cache
- `ios/Pods/` — CocoaPods dependencies
- `android/.gradle/` — Gradle cache
- `android/build/` — Android build output
- `build/` — Flutter app build output
- `.idea/` — IDE cache
- `.vscode/` — VSCode cache (partially)

#### Backend Build Files (Dart Frog)
- `build/` — Build artifacts
- `.dart_tool/` — Generated files
- `bin/server.g.dart` — Generated server files (if any)

#### Common Auto-Generated Files
- `*.g.dart` — Generated by build_runner (freezed, json_serializable)
- `*.config.dart` — Generated configuration
- `*.pb.dart` — Generated Protocol Buffer files
- `*.chopper.dart` — Generated Chopper API files
- `*.graphql.dart` — Generated GraphQL files

#### IDE & Development Tools
- `.idea/` — IntelliJ/Android Studio config
- `.vscode/` — VSCode settings (keep only `.vscode/extensions.json`)
- `.DS_Store` — macOS folder metadata
- `Thumbs.db` — Windows thumbnail cache
- `*.swp`, `*.swo` — Vim swap files
- `*.iml` — IntelliJ module files

#### System & OS Files
- `node_modules/` — Node dependencies
- `.env` — Environment with secrets (use `.env.example`)
- `.gradle/` — Gradle wrapper cache
- `.cocoapods/` — CocoaPods cache
- `Pods/` — iOS dependencies

### ✅ What SHOULD be committed

- `pubspec.yaml` — Dependency specification
- `.gitignore` — Ignoring rules for generated files
- `build_runner.yaml` — Build configuration
- `analysis_options.yaml` — Linter configuration
- Source code only (`.dart`, `.swift`, `.kt`, etc.)

### 🛡️ Proper .gitignore Setup

**Root `.gitignore` cho Dart Frog backend:**
```
# Generated files
build/
.dart_tool/
coverage/
.packages
*.g.dart
*.config.dart

# Pubspec lock (use pubspec.yaml)
pubspec.lock

# IDE
.idea/
.vscode/
*.iml
.DS_Store

# Environment
.env
.env.local

# OS
Thumbs.db
*.swp
*.swo
```

**Root `.gitignore` cho Flutter mobile:**
```
# Flutter generated
build/
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
coverage/

# Generated code
*.g.dart
*.config.dart
*.chopper.dart

# Android
android/.gradle/
android/build/
android/local.properties

# iOS
ios/Pods/
ios/Podfile.lock
ios/Flutter/Flutter.podspec
ios/Flutter/Generated.xcconfig

# IDE
.idea/
.vscode/
*.iml
.DS_Store

# Environment
.env
.env.local

# OS
Thumbs.db
*.swp
*.swo

# Misc
*.log
.packages
pubspec.lock
```

### 🔍 How to Identify Auto-Generated Files

**Check if file is auto-generated:**
```bash
# If file contains header like:
// GENERATED CODE - DO NOT MODIFY BY HAND
// This file is auto-generated by build_runner

# Or if filename ends with:
.g.dart          # generated by freezed, json_serializable
.config.dart     # configuration generated
.chopper.dart    # generated by Chopper
.pb.dart         # generated by Protocol Buffers
.graphql.dart    # generated by GraphQL codegen
```

### ⚠️ If You Accidentally Committed Generated Files

**Remove from git without deleting local files:**
```bash
# 1. Add to .gitignore
echo "build/" >> .gitignore
echo "*.g.dart" >> .gitignore

# 2. Stop tracking (but keep local files)
git rm --cached build/
git rm --cached "*.g.dart"
git rm -r --cached .dart_tool/

# 3. Commit the removal
git commit -m "chore: remove auto-generated files from git"

# 4. Regenerate locally
dart pub get
dart run build_runner build
```

**Or, use git filter to remove from history:**
```bash
# Remove build/ from entire history
git filter-repo --invert-paths --path build/

# Remove all .g.dart files
git filter-repo --invert-paths --paths '*/*.g.dart'

# Force push (if not merged to main)
git push origin --force-with-lease
```

### 📋 Pre-Push Verification

**Before pushing, check for generated files:**
```bash
# List files that will be pushed
git diff --cached --name-only

# Check if any are generated
git diff --cached --name-only | grep -E "\.g\.dart|\.config\.dart|/build/|\.dart_tool|pubspec\.lock"

# If any found, remove them
git reset HEAD filename.dart
git checkout filename.dart
```

### 🤖 Automated Prevention

**Add to `.pre-commit-config.yaml`:**
```yaml
repos:
  - repo: https://github.com/pre-commit/mirrors-prettier
    rev: v3.0.0
    hooks:
      - id: prettier
        types_or: [dart]
  
  - repo: local
    hooks:
      - id: prevent-generated-files
        name: Prevent generated files
        entry: scripts/check-generated-files.sh
        language: script
        pass_filenames: false
```

**Create `scripts/check-generated-files.sh`:**
```bash
#!/bin/bash
# Prevent committing auto-generated files

GENERATED_PATTERNS=(
    "\.g\.dart$"
    "\.config\.dart$"
    "\.chopper\.dart$"
    "\.pb\.dart$"
    "pubspec\.lock$"
    "^build/"
    "^\.dart_tool/"
    "^\.cocoapods/"
)

found=0
for pattern in "${GENERATED_PATTERNS[@]}"; do
    if git diff --cached --name-only | grep -E "$pattern"; then
        echo "❌ Generated file detected in staged changes!"
        echo "   Add these patterns to .gitignore:"
        echo "   $pattern"
        found=1
    fi
done

[ $found -eq 0 ]
```

Make it executable:
```bash
chmod +x scripts/check-generated-files.sh
```

### 📚 Related Documentation

- [[7_security]] — Security layer
- [[1_structure]] — Project structure & .gitignore organization
- [Dart Build Runner](https://pub.dev/packages/build_runner) — Auto-code generation
- [Freezed Package](https://pub.dev/packages/freezed) — Immutable model generation
- [json_serializable](https://pub.dev/packages/json_serializable) — JSON serialization generation

---

## 🌳 Branch Strategy

### Branch Naming Convention

```
type/description

Examples:
├── main/                          # Production-ready code
├── develop/                       # Development integration
├── feature/user-authentication    # New feature
├── feature/tournament-management
├── bugfix/login-token-issue       # Bug fix
├── bugfix/cors-headers-error
├── hotfix/critical-security       # Production hotfix
├── refactor/auth-layer            # Code refactoring
├── docs/update-readme             # Documentation
└── chore/update-dependencies      # Maintenance
```

### Branch Types

| Type | Purpose | Base Branch | PR Target |
|------|---------|-------------|-----------|
| `feature/*` | New feature | `develop` | `develop` |
| `bugfix/*` | Bug fix | `develop` | `develop` |
| `hotfix/*` | Production fix | `main` | `main` + `develop` |
| `refactor/*` | Code cleanup | `develop` | `develop` |
| `docs/*` | Documentation | `develop` | `develop` |
| `chore/*` | Dependencies, config | `develop` | `develop` |

### Workflow

```
main (production)
  ↑
  └─← release/1.0.0 ─→ PR → main (+ tag v1.0.0)
                                ↓
develop (integration)          merge back
  ↑
  ├─ feature/user-auth ────→ PR → develop
  ├─ feature/tournaments ───→ PR → develop
  └─ bugfix/login-error ────→ PR → develop
```

### Creating a Branch

```bash
# Update develop from remote
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/tournament-management

# Or from command line
git checkout -b feature/tournament-management origin/develop
```

### Deleting Branches

```bash
# Delete local branch
git branch -d feature/tournament-management

# Delete remote branch
git push origin --delete feature/tournament-management

# Delete local branch tracking deleted remote
git branch -D feature/tournament-management
```

---

## 📝 Commit Message Convention

### Format

```
type(scope): description

[optional detailed body - explain WHY, not WHAT]

[optional footer - references, breaking changes]

Co-Authored-By: [Name] <[email]>
```

### Type

| Type | Usage |
|------|-------|
| `feat` | New feature |
| `fix` | Bug fix |
| `docs` | Documentation changes |
| `style` | Code style (formatting, missing semicolons) |
| `refactor` | Code refactoring (no feature/bug change) |
| `test` | Add/update tests |
| `chore` | Build, dependencies, config |
| `ci` | CI/CD pipeline changes |
| `perf` | Performance improvements |

### Scope

Folder/feature being modified:
- `auth` — Authentication feature
- `tournament` — Tournament management
- `player` — Player management
- `api` — API integration
- `ui` — UI/presentation layer
- `config` — Configuration
- `deps` — Dependencies

### Description

- Use imperative mood ("add" not "added" or "adds")
- Don't capitalize first letter
- No period at end
- 50 characters max
- Describe WHAT changed

### Body (Optional)

```
- Explain WHY you made this change
- Reference related issues, tickets
- Describe alternative solutions considered
- Note any breaking changes
- Add examples if helpful

Issue: #123
Closes: #456
Breaking Change: API endpoint /auth/login now requires email validation
```

### Footer (Optional)

```
Refs: #123
Closes: #456
Co-Authored-By: John Doe <john@example.com>
```

### Examples

#### ✅ Good Commits

```bash
# Simple feature
git commit -m "feat(auth): add password reset functionality"

# Bug fix with context
git commit -m "fix(api): handle null response from Supabase

- Check if response body is null before parsing
- Return default empty list instead of throwing
- Add unit test for edge case

Fixes #234"

# Documentation
git commit -m "docs(readme): add setup instructions for Flutter"

# Refactoring
git commit -m "refactor(network): extract DioClient to separate module

- Move DioClient to core/network/dio_client.dart
- Create singleton pattern for DioClient
- Update all imports in project

No functional changes, internal cleanup only"

# Feature with multiple commits
git commit -m "feat(tournament): create tournament CRUD operations

- Add TournamentEntity with domain logic
- Implement TournamentRepository pattern
- Create TournamentUseCase for business logic
- Add tournament_remote_datasource for API calls
- Update DI container with tournament dependencies

Addresses: #345
Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

#### ❌ Bad Commits

```
# Too vague
git commit -m "update code"
git commit -m "fixes"
git commit -m "WIP"

# Too long description in title
git commit -m "add new tournament feature with CRUD operations and validation"

# Inconsistent format
git commit -m "Added authentication module"
git commit -m "FIXED: null pointer exception"

# Missing context
git commit -m "modify main.dart"
```

### Interactive Rebasing for Clean History

```bash
# Rebase last 3 commits interactively
git rebase -i HEAD~3

# In editor:
pick abc1234 feat(auth): add login
squash def5678 fix: handle null email
squash ghi9012 test: add login tests

# This squashes commits into one before pushing
```

---

## 🔀 Pull Request Workflow

### Before Creating PR

1. **Ensure branch is up to date**
   ```bash
   git fetch origin
   git rebase origin/develop
   # Resolve conflicts if any
   ```

2. **Run tests locally**
   ```bash
   # Mobile app
   cd clients/mobile_app
   flutter test
   
   # Backend
   cd backend
   dart test
   ```

3. **Check code quality**
   ```bash
   # Flutter
   flutter analyze
   
   # Dart
   dart analyze
   ```

4. **Verify no debug code**
   - Remove `print()`, `debugPrint()` statements
   - Remove `TODO` comments (move to issues)
   - Remove commented-out code

### Creating PR

```bash
# Push feature branch
git push origin feature/tournament-management

# GitHub CLI (recommended)
gh pr create \
  --title "feat(tournament): add tournament CRUD operations" \
  --body "## Summary
  
  Implements full CRUD functionality for tournaments.
  
  ## Changes
  - Add Tournament entity and repository
  - Create tournament API endpoints
  - Implement tournament list and detail pages
  - Add form validation
  
  ## Testing
  - [ ] Unit tests for business logic
  - [ ] Widget tests for UI
  - [ ] Manual testing on device
  
  Closes: #123" \
  --base develop
```

### PR Title & Description

**Title Format:**
```
type(scope): description

Examples:
feat(tournament): add tournament CRUD operations
fix(auth): handle expired token refresh
docs(api): update endpoint documentation
```

**Description Template:**
```markdown
## Summary
Brief 1-2 sentence overview of changes

## Motivation
Why are these changes needed? What problem do they solve?

## Changes
- Change 1
- Change 2
- Change 3

## Testing
- [ ] Unit tests added/updated
- [ ] Widget tests added/updated
- [ ] Manual testing on device/browser
- [ ] Tested on multiple screen sizes

## Screenshots/Videos
(If UI changes)

## Checklist
- [ ] Code follows project conventions
- [ ] No console.log/print/debugPrint left
- [ ] No commented-out code
- [ ] Documentation updated
- [ ] Tests passing
- [ ] No breaking changes (or documented)

## Related Issues
Fixes #123
Closes #456

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>
```

---

## 👀 Code Review Process

### For PR Creator

**Before submitting:**
- [ ] Self-review first (check your own diff)
- [ ] Verify tests pass locally
- [ ] Check for console logs and debug code
- [ ] Ensure commit history is clean
- [ ] Run linter/formatter

**During review:**
- [ ] Respond to all comments
- [ ] Request changes if needed
- [ ] Be respectful and collaborative
- [ ] Explain reasoning if disagreeing

**After approval:**
- [ ] Address remaining comments
- [ ] Rebase if needed
- [ ] Merge using "Squash and Merge" for feature branches

### For Code Reviewer

**What to check:**
- ✅ Does the code solve the stated problem?
- ✅ Does it follow project conventions?
- ✅ Is there adequate test coverage?
- ✅ Are there any obvious bugs or edge cases?
- ✅ Is the code maintainable and readable?
- ✅ Does it follow Clean Architecture principles?
- ✅ Are there security concerns?
- ✅ Is documentation updated?

**Commenting tips:**
```
❌ Bad: "This is wrong"

✅ Good: "This might cause issues when [scenario]. 
Consider [alternative] instead because [reason]."

Bad: "Why did you do this?"

✅ Good: "What's the reasoning behind using [approach] 
instead of [alternative]? I want to understand the trade-offs."
```

**Approval levels:**
- 🟢 **Approve** — Ready to merge
- 🟡 **Comment** — Feedback but can merge
- 🔴 **Request Changes** — Must address before merge

---

## 📦 Release & Tagging

### Version Numbering (Semantic Versioning)

```
1.2.3
│ │ └─ Patch (bug fixes, hotfixes)
│ └─── Minor (new features, backwards compatible)
└───── Major (breaking changes)

Examples:
1.0.0 → 1.0.1 = Bug fix
1.0.1 → 1.1.0 = New feature
1.1.0 → 2.0.0 = Breaking change
```

### Release Branch

```bash
# Create release branch from develop
git checkout -b release/1.0.0 develop

# Update version numbers
# Update CHANGELOG.md
# Fix final bugs

git commit -m "chore: prepare release 1.0.0"

# Tag on main
git checkout main
git merge --no-ff release/1.0.0
git tag -a v1.0.0 -m "Release version 1.0.0"

# Merge back to develop
git checkout develop
git merge --no-ff release/1.0.0

# Delete release branch
git branch -d release/1.0.0
git push origin main develop --tags
```

### Hotfix Branch

```bash
# Create hotfix from main for critical production bugs
git checkout -b hotfix/1.0.1 main

# Fix the bug
git commit -m "fix(critical): resolve [issue] in production"

# Tag on main
git checkout main
git merge --no-ff hotfix/1.0.1
git tag -a v1.0.1 -m "Hotfix version 1.0.1"

# Also merge back to develop
git checkout develop
git merge --no-ff hotfix/1.0.1

# Delete hotfix branch
git branch -d hotfix/1.0.1
git push origin main develop --tags
```

### CHANGELOG.md Format

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-05-21

### Added
- User authentication with JWT tokens
- Tournament CRUD operations
- Player management system
- Match scheduling feature
- Real-time notifications

### Changed
- Updated Dart Frog to v1.2.6
- Migrated from REST to async patterns

### Fixed
- Fixed CORS headers in API responses
- Resolved null pointer exception in token refresh

### Deprecated
- Deprecated old `/api/v1/auth` endpoints (use `/auth` instead)

### Removed
- Removed legacy authentication middleware

### Security
- Added password hashing with bcrypt
- Implemented JWT token expiration
- Added SQL injection prevention

## [0.1.0] - 2026-05-20

### Added
- Initial project setup
- Dart Frog backend infrastructure
- Flutter mobile app boilerplate
```

---

## 🛠️ Common Git Operations

### Update Local Branch

```bash
# Fetch latest changes
git fetch origin

# Rebase on latest develop
git rebase origin/develop

# Or merge if you prefer
git merge origin/develop
```

### Undo Last Commit (Before Push)

```bash
# Keep changes, undo commit
git reset --soft HEAD~1

# Make changes and recommit
git commit -m "feat: updated message"

# Or discard changes entirely
git reset --hard HEAD~1
```

### Fix Typo in Commit Message

```bash
# Amend only if NOT pushed
git commit --amend -m "feat(auth): correct message here"

# If already pushed, create new commit
git commit -m "fix: correct typo from previous commit"
```

### Stash Changes (Save for later)

```bash
# Save current changes
git stash

# List stashed changes
git stash list

# Apply and remove stash
git stash pop

# Apply without removing
git stash apply stash@{0}
```

### Cherry-pick Commit

```bash
# Apply specific commit to current branch
git cherry-pick abc1234

# If conflicts, resolve and continue
git cherry-pick --continue
```

### Revert Commit (Create new commit that undoes changes)

```bash
# Safe way to undo without rewriting history
git revert abc1234

# This creates new commit with opposite changes
```

### View Commit History

```bash
# Oneline view
git log --oneline -10

# With graph
git log --graph --oneline --all

# Pretty formatted
git log --pretty=format:"%h - %an, %ar : %s"

# By author
git log --author="John Doe"

# By date
git log --since="2 weeks ago"

# Changes in specific file
git log -p -- path/to/file.dart
```

---

## ✅ Git Workflow Checklist

### Before Starting Feature

- [ ] Create new branch from `develop`
- [ ] Branch name follows convention: `feature/description`
- [ ] Pulled latest `develop` code
- [ ] Created related GitHub issue

### During Development

- [ ] Write meaningful commit messages
- [ ] Keep commits atomic (one logical change per commit)
- [ ] Write tests alongside code
- [ ] No debug code (print, debugPrint, commented out)
- [ ] Run tests locally before commit
- [ ] Run linter (flutter analyze / dart analyze)

### Before Creating PR

- [ ] Rebase on latest `develop`
- [ ] All tests passing locally
- [ ] No merge conflicts
- [ ] Code follows project conventions
- [ ] Documentation updated if needed
- [ ] Self-review completed
- [ ] ⚠️ **RUN SECRET VERIFICATION**: `./scripts/verify-no-secrets.sh`
- [ ] No `.env` file included (use `.env.example` instead)
- [ ] No hardcoded API keys, tokens, or passwords
- [ ] No `.pem`, `.key`, or credential files

### Creating PR

- [ ] PR title follows convention
- [ ] Detailed description with why/what/how
- [ ] Links to related issues
- [ ] Screenshots if UI changes
- [ ] Checklist items filled
- [ ] Attribution included

### Code Review

- [ ] At least 1 approval needed
- [ ] All comments addressed
- [ ] Tests passing on CI/CD
- [ ] No new warnings in linter

### After Merge

- [ ] Delete feature branch
- [ ] Pull latest `develop` locally
- [ ] Delete local branch
- [ ] Close related issues if fixed

### Before Release

- [ ] Update version number
- [ ] Update CHANGELOG.md
- [ ] Create release/tag
- [ ] Merge to main
- [ ] Merge back to develop

---

## 📞 Related Layers

- [[1_structure]] — Project folder organization
- [[2_convention]] — Code standards & naming
- [[3_flow]] — Data flow & architecture
- [[4_business_logic]] — Core algorithms
- [[5_api_integration]] — Backend communication
- [[6_test_cases]] — Testing strategy
- [[7_security]] — Security practices
- [[8_deployment]] — Build & release
- [[9_troubleshooting]] — Debugging

---

**Last Updated**: 2026-05-21
**Maintained By**: TuanVm37
**Version**: 1.0.0

## 🔒 Secret Verification Commands

Quick reference for checking secrets:

```bash
# Verify staged changes (recommended before push)
./scripts/verify-no-secrets.sh

# Or use git alias (after setup-git.sh)
git verify
git check-secrets

# Manual pattern search
git diff --cached | grep -i "secret\|password\|token\|api.key\|apikey"

# Check for common key patterns
grep -r "sk-\|AKIA\|AIza\|sbp_" .

# View all staged files
git diff --cached --name-only

# Setup pre-push hook (auto-check before push)
./scripts/setup-git.sh
```

---

## Next Steps

- [ ] Review branch naming conventions with team
- [ ] Set up GitHub branch protection rules
- [ ] Configure auto-deployment on merge to main
- [ ] Add PR templates to `.github/pull_request_template.md`
- [ ] Setup code coverage reporting in CI/CD
- [ ] Install secret scanning in CI/CD (GitHub Advanced Security, GitGuardian, etc.)
- [ ] Run `./scripts/setup-git.sh` on first clone
