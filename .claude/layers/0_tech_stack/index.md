# 🛠️ Layer 0: Tech Stack & Version Management

Comprehensive technology stack specification for Badminton Championship project. **ALL developers MUST adhere to these versions.**

---

## 📋 Table of Contents

1. [🚨 Critical Version Rules](#-critical-version-rules)
2. [📦 Technology Stack Overview](#-technology-stack-overview)
3. [🎯 Dart & Flutter Versions](#-dart--flutter-versions)
4. [🔧 Backend Technology Stack](#-backend-technology-stack)
5. [🗄️ Database & Services](#️-database--services)
6. [🎨 Frontend & UI Dependencies](#-frontend--ui-dependencies)
7. [🧪 Testing & Development Tools](#-testing--development-tools)
8. [⚙️ Setup & Environment](#️-setup--environment)
9. [🔄 Version Upgrade Process](#-version-upgrade-process)
10. [✅ Verification Checklist](#-verification-checklist)

---

## 🚨 Critical Version Rules

**⛔ GOLDEN RULE**: Tất cả developers **BẮT BUỘC** sử dụng đúng versions như định nghĩa trong Layer 0. Không được dùng version khác hoặc nâng cấp tự ý.

### Why This Matters

- ✅ **Consistency** — Mọi người dùng cùng version → no version conflicts
- ✅ **Reproducibility** — Codebase hoạt động giống nhau trên tất cả machines
- ✅ **Compatibility** — Các dependencies tương thích với nhau
- ✅ **Performance** — Tested & optimized version combinations
- ✅ **Security** — Known secure versions, no accidental vulnerabilities

### Consequences of Wrong Version

```
❌ WRONG:
- Using Flutter 3.5.0 when project requires 3.19.0
- Using Dart 2.18 when Dart 3.0+ required
- Using different backend Dart versions

✅ CORRECT:
- Always check Layer 0 before starting development
- Run `flutter --version` to verify your setup
- Follow setup instructions in Layer 0
- Update only when documented in version upgrade process
```

---

## 📦 Technology Stack Overview

### Project Type: **Monorepo (Clients + Backend + Packages)**

| Component | Technology | Purpose |
|-----------|-----------|---------|
| **Mobile App** | Flutter | Cross-platform mobile (iOS + Android) |
| **Backend Server** | Dart Frog | Lightweight Dart HTTP framework |
| **Database** | Supabase (PostgreSQL) | Cloud database + Auth |
| **Package Manager** | Pub/Melos | Dart packages + monorepo management |
| **Version Control** | Git + GitHub | Source control + CI/CD |
| **State Management** | BLoC/Cubit | Flutter state management |
| **API Communication** | Dio + Supabase | HTTP client + database client |

---

## 🎯 Dart & Flutter Versions

### Required Versions (MUST USE)

```yaml
# ═══════════════════════════════════════════════════════════
# DART LANGUAGE VERSION
# ═══════════════════════════════════════════════════════════
dart: ">=3.0.0 <4.0.0"
# Current: 3.3.0 (stable)
# Reason: Null safety, records, patterns, super parameters support

# ═══════════════════════════════════════════════════════════
# FLUTTER SDK VERSION (Mobile App)
# ═══════════════════════════════════════════════════════════
flutter: ">=3.19.0"
# Current: 3.19.0 (stable)
# Released: 2024-01-31
# Reason: Latest stable with performance improvements, security patches

# ═══════════════════════════════════════════════════════════
# MINIMUM iOS & Android VERSIONS
# ═══════════════════════════════════════════════════════════
ios:
  minVersion: "12.0"  # Supports devices from iPhone 5S and later
  sdk: ">=14.0"       # Use iOS 14+ for best compatibility

android:
  minSdkVersion: 21   # Supports Android 5.0+
  compileSdkVersion: 34
  targetSdkVersion: 34
```

### 🔧 FVM (Flutter Version Manager)

**Project uses FVM to manage Flutter versions centrally.**

FVM Configuration (`.fvm/fvm_config.json`):
```json
{
  "flutterSdkVersion": "3.19.0",
  "flavors": {}
}
```

**Benefits of FVM:**
- ✅ **Consistent versions** across all developers
- ✅ **Easy switching** between Flutter versions
- ✅ **Automatic setup** when cloning repository
- ✅ **Prevents version conflicts** in shared projects

**How to Use FVM:**

```bash
# 1. Install FVM globally (one-time)
brew install fvm  # macOS
# Or visit https://fvm.app for other OS

# 2. Clone repository (FVM config auto-loaded)
git clone https://github.com/tuanvm37/badminton-championship.git

# 3. Set FVM version (if needed)
cd badminton-championship
fvm install 3.19.0       # Install required version
fvm use 3.19.0           # Set as project version

# 4. Use FVM Flutter commands
fvm flutter --version    # Check FVM Flutter version
fvm flutter pub get      # Get dependencies via FVM
fvm flutter run          # Run app via FVM
fvm dart --version       # Check Dart version

# 5. Or link global Flutter to FVM
fvm flutter config       # View FVM Flutter path
# Then add to PATH or use alias: alias flutter='fvm flutter'
```

### How to Check Your Local Version

```bash
# Method 1: Check FVM version (Recommended)
fvm flutter --version
fvm dart --version

# Expected output (FVM):
# Flutter 3.19.0 • channel stable • ...
# Dart 3.3.0

# Method 2: Check global Flutter (if not using FVM)
flutter --version
dart --version

# Expected output:
# Flutter 3.19.0 • channel stable • https://github.com/flutter/flutter.git
# Framework • revision abc123... (2 weeks ago) • 2024-01-31 12:00:00
# Engine • revision def456...
# Dart 3.3.0
# DevTools 2.x.x

# Method 3: Verify FVM configuration
cat .fvm/fvm_config.json
# Should contain: "flutterSdkVersion": "3.19.0"
```

### Upgrading Flutter/Dart

```bash
# Check available versions
flutter channel        # View available channels (stable, beta, dev)

# Upgrade to latest stable
flutter upgrade        # Downloads & installs latest stable

# Verify after upgrade
flutter --version

# Clean pub cache
flutter clean
flutter pub get
```

### Version Constraints in pubspec.yaml

```yaml
environment:
  sdk: ">=3.0.0 <4.0.0"        # Dart version constraint
  flutter: ">=3.19.0"           # Flutter version constraint

dependencies:
  flutter:
    sdk: flutter                # Use local Flutter SDK version
  
  # Pin to specific versions for stability
  flutter_bloc: ^8.1.4          # Uses ^x.y.z for safe upgrades
  freezed: ^2.4.1
  json_serializable: ^6.7.1
  
  # Lock critical packages
  dio: ">=5.3.0 <6.0.0"        # Specific version range
```

---

## 🔧 Backend Technology Stack

### Backend Framework: **Dart Frog**

```yaml
# Backend pubspec.yaml
name: badminton_championship_backend
description: Badminton Championship Backend Server
publish_to: none

environment:
  sdk: ">=3.0.0 <4.0.0"          # Same as Flutter

dependencies:
  dart_frog: ^1.2.6              # HTTP framework
    # Docs: https://dartfrog.io
    # Features: Hot reload, middleware, routing
  
  supabase: ^2.0.0               # Database client
    # Docs: https://supabase.com/docs/reference/dart
    # Features: Auth, real-time, REST
  
  bcrypt: ^1.1.3                 # Password hashing
  dart_jsonwebtoken: ^2.0.0      # JWT tokens
  dotenv: ^4.0.0                 # Environment variables
  equatable: ^2.0.5              # Value equality
  uuid: ^4.0.0                   # UUID generation

dev_dependencies:
  test: ^1.24.0                  # Testing framework
  mocktail: ^1.0.0               # Mocking library
```

### Backend Server Requirements

```bash
# Run backend
cd backend
dart pub get                    # Install dependencies
dart_frog dev                   # Start dev server (localhost:8080)

# Check backend compatibility
dart pub outdated              # Check for outdated packages
dart pub upgrade               # Upgrade dependencies
```

### Backend API Endpoints

```
Base URL: http://localhost:8080 (development)

Routes:
├── GET  /                          # Health check
├── POST /auth/login                # User login
├── POST /auth/refresh              # Refresh token
├── GET  /tournaments               # List tournaments
├── POST /tournaments               # Create tournament
├── GET  /tournaments/{id}          # Get tournament
├── PUT  /tournaments/{id}          # Update tournament
├── DELETE /tournaments/{id}        # Delete tournament
├── GET  /players                   # List players
├── GET  /matches                   # List matches
└── (More endpoints as needed)
```

---

## 🗄️ Database & Services

### Supabase (Cloud Database)

```yaml
# Supabase Configuration
provider: supabase
version: ">=2.0.0"

# Connection Details (from .env)
SUPABASE_URL=https://xxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
SUPABASE_SERVICE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# Features
- PostgreSQL database
- Row-level security (RLS)
- Real-time subscriptions
- Built-in authentication (Auth v2)
- Storage for files
- Vector/Embeddings support
```

### Database Schema

```sql
-- Users (managed by Supabase Auth)
auth.users (built-in)
  - id (UUID)
  - email (string)
  - created_at (timestamp)

-- Tournament Table
CREATE TABLE tournaments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Player Table
CREATE TABLE players (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id),
  full_name VARCHAR(255) NOT NULL,
  age INTEGER,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Match Table
CREATE TABLE matches (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tournament_id UUID REFERENCES tournaments(id),
  player1_id UUID REFERENCES players(id),
  player2_id UUID REFERENCES players(id),
  score VARCHAR(50),
  created_at TIMESTAMP DEFAULT NOW()
);
```

---

## 🎨 Frontend & UI Dependencies

### Flutter Mobile App

```yaml
# clients/mobile_app/pubspec.yaml

dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_bloc: ^8.1.4           # BLoC pattern
  equatable: ^2.0.5              # Value equality
  get_it: ^7.5.0                 # Dependency injection

  # UI & Navigation
  go_router: ^12.0.0             # Declarative routing
  flutter_animate: ^4.2.0        # Animations

  # API & Networking
  dio: ^5.3.0                    # HTTP client
  supabase_flutter: ^2.0.0       # Supabase client
  flutter_secure_storage: ^9.0.0 # Secure token storage

  # Code Generation
  freezed_annotation: ^2.4.1     # Immutable models
  json_annotation: ^4.8.1        # JSON serialization

  # Utilities
  intl: ^0.19.0                  # Internationalization
  uuid: ^4.0.0                   # UUID generation
  logger: ^2.0.0                 # Logging

  # Testing
  mocktail: ^1.0.0               # Mocking

dev_dependencies:
  flutter_test:
    sdk: flutter

  build_runner: ^2.4.4           # Code generation runner
  freezed: ^2.4.1                # Immutable model generator
  json_serializable: ^6.7.1      # JSON serializer generator
```

### Important Versions Notes

```
🔴 CRITICAL: flutter_bloc
- Must be ^8.1.4 for Flutter 3.19.0 compatibility
- Breaking changes between major versions
- Always check compatibility before upgrading

🟡 WARNING: go_router
- Version 12.0.0+ requires Flutter 3.16.0+
- Use appropriate version if on older Flutter

🟢 SAFE: dio
- Version 5.3.0+ is stable
- Good backwards compatibility
```

---

## 🧪 Testing & Development Tools

### Testing Framework

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  
  test: ^1.24.0                 # Unit testing
  mocktail: ^1.0.0              # Mocking
  bloc_test: ^9.1.0             # BLoC testing
```

### Code Generation Tools

```yaml
dev_dependencies:
  build_runner: ^2.4.4           # Code generation runner
  freezed: ^2.4.1                # Immutable models
  json_serializable: ^6.7.1      # JSON serialization
  chopper_generator: ^8.0.0      # API client generator
```

### Development Commands

```bash
# Generate code
dart run build_runner build       # One-time generation
dart run build_runner watch       # Watch for changes

# Run tests
flutter test                      # All tests
flutter test test/features/       # Specific directory
flutter test -c --coverage        # With coverage report

# Code analysis
flutter analyze                   # Lint analysis
dart fix --apply                  # Auto-fix issues
```

---

## ⚙️ Setup & Environment

### First Time Setup (Using FVM - Recommended)

```bash
# 1. Install FVM globally (one-time)
brew install fvm                 # macOS
# Windows/Linux: https://fvm.app/docs/getting-started/installation

# 2. Clone repository
git clone https://github.com/tuanvm37/badminton-championship.git
cd badminton-championship

# 3. Setup FVM version (auto-loads from .fvm/fvm_config.json)
fvm install                      # Installs version from config
fvm use 3.19.0                   # Sets as active version

# 4. Verify FVM setup
fvm flutter --version            # Should be 3.19.0
fvm dart --version               # Should be 3.3.0+
fvm flutter doctor               # Check all requirements

# 5. Setup git & environment
./scripts/setup-git.sh
cp .env.example .env
# Edit .env with your Supabase credentials

# 6. Install dependencies (via FVM)
fvm flutter pub get              # Mobile app
cd backend && fvm dart pub get   # Backend

# 7. Final verification
fvm flutter doctor               # All checks should be green
fvm flutter run                  # Ready to develop!
```

### First Time Setup (Without FVM)

```bash
# 1. Verify versions manually
flutter --version                # Should be 3.19.0+
dart --version                   # Should be 3.3.0+

# 2. Clone repository
git clone https://github.com/tuanvm37/badminton-championship.git
cd badminton-championship

# 3. Setup git & environment
./scripts/setup-git.sh
cp .env.example .env
# Edit .env with your Supabase credentials

# 4. Install dependencies
flutter pub get                  # Mobile app
cd backend && dart pub get       # Backend

# 5. Verify setup
flutter doctor                   # Check Flutter setup
flutter --version               # Verify version
```

### Version Verification Script

Create `scripts/verify-versions.sh`:

```bash
#!/bin/bash

echo "🔍 Verifying version compatibility..."
echo "═══════════════════════════════════════════════════════════"

# Check if FVM is being used
if [ -f ".fvm/fvm_config.json" ]; then
    echo "✅ FVM configuration found (.fvm/fvm_config.json)"
    
    # Extract FVM version
    FVM_FLUTTER_VERSION=$(grep -o '"flutterSdkVersion": "[^"]*"' .fvm/fvm_config.json | cut -d'"' -f4)
    echo "📌 FVM Flutter Version: $FVM_FLUTTER_VERSION"
    
    # Check if fvm command exists
    if command -v fvm &> /dev/null; then
        echo ""
        echo "Checking FVM versions..."
        
        # Check FVM Dart version
        FVM_DART_VERSION=$(fvm dart --version 2>&1 | awk '{print $4}')
        echo "FVM Dart Version: $FVM_DART_VERSION"
        if [[ $FVM_DART_VERSION == 3.* ]]; then
            echo "✅ FVM Dart version OK"
        else
            echo "❌ ERROR: Expected Dart 3.x, got $FVM_DART_VERSION"
            exit 1
        fi
        
        # Check FVM Flutter version
        FVM_ACTUAL_FLUTTER=$(fvm flutter --version | head -1 | awk '{print $2}')
        echo "FVM Flutter Actual: $FVM_ACTUAL_FLUTTER"
        if [[ $FVM_ACTUAL_FLUTTER == $FVM_FLUTTER_VERSION ]]; then
            echo "✅ FVM Flutter version matches config"
        else
            echo "⚠️  WARNING: FVM version mismatch. Expected $FVM_FLUTTER_VERSION, got $FVM_ACTUAL_FLUTTER"
        fi
    else
        echo "⚠️  FVM configuration exists but 'fvm' command not found. Install FVM or use global Flutter."
    fi
else
    echo "ℹ️  No FVM configuration found. Using global Flutter."
    
    # Check Dart version (global)
    DART_VERSION=$(dart --version 2>&1 | awk '{print $4}')
    EXPECTED_DART="3.3.0"
    echo "Dart Version: $DART_VERSION"
    if [[ $DART_VERSION == 3.* ]]; then
        echo "✅ Dart version OK"
    else
        echo "❌ ERROR: Expected Dart 3.x, got $DART_VERSION"
        exit 1
    fi
    
    # Check Flutter version (global)
    FLUTTER_VERSION=$(flutter --version | head -1 | awk '{print $2}')
    EXPECTED_FLUTTER="3.19.0"
    echo "Flutter Version: $FLUTTER_VERSION"
    if [[ $FLUTTER_VERSION == 3.19* ]] || [[ $FLUTTER_VERSION == 3.2* ]]; then
        echo "✅ Flutter version OK"
    else
        echo "❌ ERROR: Expected Flutter 3.19.0+, got $FLUTTER_VERSION"
        exit 1
    fi
fi

# Check pubspec.yaml versions
echo ""
echo "📦 Checking critical dependencies..."
grep "flutter_bloc:" clients/mobile_app/pubspec.yaml | grep -E "^8\.|^9\." && echo "✅ flutter_bloc version OK" || echo "❌ flutter_bloc version mismatch"
grep "dart_frog:" backend/pubspec.yaml | grep "^1\." && echo "✅ dart_frog version OK" || echo "❌ dart_frog version mismatch"

echo "═══════════════════════════════════════════════════════════"
echo "✅ All versions verified!"
```

Make it executable:
```bash
chmod +x scripts/verify-versions.sh

# Run verification
./scripts/verify-versions.sh
```

### Environment Files (.env)

```bash
# .env.example - Template with all required variables

# Supabase Configuration
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
SUPABASE_SERVICE_KEY=your-service-key-here

# Backend Configuration
BACKEND_API_URL=http://localhost:8080
PORT=8080
ENVIRONMENT=development

# Feature Flags
ENABLE_DEBUG_LOGGING=true
ENABLE_TOURNAMENT_FEATURE=true
```

---

## 🔄 Version Upgrade Process

### When to Upgrade

- 🟢 **Security patches** (e.g., 3.19.0 → 3.19.1) — Upgrade immediately
- 🟡 **Minor versions** (e.g., 3.19.0 → 3.20.0) — Upgrade with testing
- 🔴 **Major versions** (e.g., 3.x → 4.x) — Plan & review carefully

### How to Upgrade Safely

**Step 1: Propose Version Change**

```markdown
# GitHub Issue: Upgrade to Flutter 3.20.0

## Current Version
- Flutter 3.19.0
- Dart 3.3.0

## Proposed Version
- Flutter 3.20.0
- Dart 3.3.1

## Reason
- Security patches
- Bug fixes
- Performance improvements

## Testing Plan
- [ ] Run all tests
- [ ] Test on iOS device
- [ ] Test on Android device
- [ ] Check dependency conflicts
```

**Step 2: Update Locally & Test**

```bash
# Update Flutter
flutter upgrade              # Or: flutter channel stable && flutter upgrade

# Verify new version
flutter --version

# Verify compatibility
flutter doctor

# Update dependencies
flutter pub upgrade

# Run all tests
flutter test

# Build & test app
flutter build apk
flutter build ios
```

**Step 3: Update Documentation**

- Update this Layer 0 file
- Update pubspec.yaml if needed
- Document breaking changes
- Update CHANGELOG.md

**Step 4: Create PR & Merge**

```bash
git checkout -b chore/upgrade-flutter-3.20
git add pubspec.yaml pubspec.lock .claude/layers/0_tech_stack/index.md
git commit -m "chore: upgrade Flutter to 3.20.0, Dart to 3.3.1"
git push origin chore/upgrade-flutter-3.20

# Create PR
gh pr create --base develop
```

---

## ✅ Verification Checklist

### Before Starting Development

**FVM Setup (Using FVM):**
- [ ] FVM installed: `fvm --version`
- [ ] FVM Flutter version: `fvm flutter --version` → **3.19.0**
- [ ] FVM Dart version: `fvm dart --version` → **3.3.0+**
- [ ] FVM config exists: `.fvm/fvm_config.json` contains "3.19.0"
- [ ] Run `fvm flutter doctor` → **All checks green**

**Alternative (Without FVM):**
- [ ] Dart version: `dart --version` → **3.3.0+**
- [ ] Flutter version: `flutter --version` → **3.19.0+**
- [ ] Run `flutter doctor` → **All checks green**

**General Verification:**
- [ ] Backend Dart Frog: `dart_frog --version` → **1.2.6+**
- [ ] Run `./scripts/verify-versions.sh` → **All versions OK**

### Before Committing Code

- [ ] No version-specific code without documentation
- [ ] Dependencies match pubspec.yaml
- [ ] Generated code is up-to-date
- [ ] Tests pass with required versions
- [ ] FVM version matches `.fvm/fvm_config.json` (if using FVM)

### Before Creating PR

- [ ] Verify all dependencies work
- [ ] Backend runs without errors
- [ ] Mobile app runs on simulator/device
- [ ] All tests pass
- [ ] No version mismatch warnings
- [ ] FVM configuration not changed accidentally

---

## 📚 Related Documentation

- [Flutter Official Docs](https://docs.flutter.dev) — Flutter documentation
- [Dart Official Docs](https://dart.dev) — Dart language documentation
- [Dart Frog Docs](https://dartfrog.io) — Backend framework
- [Supabase Docs](https://supabase.com/docs) — Database & services
- [pub.dev](https://pub.dev) — Dart package repository
- [[1_structure]] — Project structure
- [[2_convention]] — Code conventions
- [[8_deployment]] — Deployment & build process

---

## 🚀 Quick Reference

| Item | Version | Last Updated |
|------|---------|--------------|
| Dart | 3.3.0 | 2024-01-31 |
| Flutter | 3.19.0 | 2024-01-31 |
| Dart Frog | 1.2.6 | 2024-01-15 |
| Supabase | 2.0.0 | 2024-01-20 |
| flutter_bloc | 8.1.4 | 2024-01-30 |
| iOS min | 12.0 | 2024-01-01 |
| Android min | API 21 | 2024-01-01 |

---

**Last Updated**: 2026-05-21
**Severity Level**: 🔴 **CRITICAL** - All developers must follow these versions
**Maintained By**: TuanVm37
