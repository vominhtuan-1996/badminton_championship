# 🔄 Layer 10: Git Workflow & Version Control

Comprehensive guide cho commit, branching, pull requests, và release management trong Badminton Championship project.

---

## 📋 Table of Contents

1. [Branch Strategy](#branch-strategy)
2. [Commit Message Convention](#commit-message-convention)
3. [Pull Request Workflow](#pull-request-workflow)
4. [Code Review Process](#code-review-process)
5. [Release & Tagging](#release--tagging)
6. [Common Git Operations](#common-git-operations)
7. [Git Workflow Checklist](#git-workflow-checklist)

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

## Next Steps

- [ ] Review branch naming conventions with team
- [ ] Set up GitHub branch protection rules
- [ ] Configure auto-deployment on merge to main
- [ ] Add PR templates to `.github/pull_request_template.md`
- [ ] Setup code coverage reporting in CI/CD
