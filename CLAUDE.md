# Badminton Championship - Claude Development Guide
## 📋 Project Overview
Dự án Badminton Championship là một ứng dụng quản lý giải đấu cầu lông, xây dựng theo **Clean Architecture** với cấu trúc monorepo.

**Stack Technology**: Flutter (Mobile) + Dart (Backend) + Shared Packages

**Repository**: https://github.com/tuanvm37/badminton-championship

---

## 🏗️ Project Structure
Chi tiết xem tại: [structure.md](./structure.md)

### Main Directories
```
badminton-championship/
├── clients/                 # Client applications (Mobile, Web, Desktop)
│   ├── mobile_app/          # Flutter mobile application
│   ├── web/                 # Web application (planned)
│   └── desktop/             # Desktop application (planned)
├── backend/                 # Dart backend server
├── packages/
│   ├── shared_models/       # Shared data models
│   └── shared_core/         # Shared utilities
├── structure.md             # Project structure documentation
└── CLAUDE.md                # This file
```

---

## 📚 11-Layer Documentation System

Toàn bộ documentation được tổ chức thành **11 layers** chuyên biệt. Xem chi tiết tại: [📖 11-Layer Documentation](./.claude/layers/README.md)

### Quick Layer Guide

| Layer | Focus | Use Case |
|-------|-------|----------|
| [🛠️ Layer 0: Tech Stack](./.claude/layers/0_tech_stack/index.md) | **Versions, frameworks** | ⚠️ **CHECK FIRST** - Verify Dart/Flutter |
| [1️⃣ Structure](./.claude/layers/1_structure/index.md) | Cấu trúc folder, naming | Tạo feature mới |
| [2️⃣ Convention](./.claude/layers/2_convention/index.md) | Code standards, error handling | Viết code, xử lý error |
| [3️⃣ Flow](./.claude/layers/3_flow/index.md) | Data flow, routing, BLoC | Implement feature |
| [4️⃣ Business Logic](./.claude/layers/4_business_logic/index.md) | Algorithms, rules | Domain logic |
| [5️⃣ API Integration](./.claude/layers/5_api_integration/index.md) | Backend communication | API endpoints |
| [6️⃣ Test Cases](./.claude/layers/6_test_cases/index.md) | Testing strategy | Unit/widget tests |
| [7️⃣ Security](./.claude/layers/7_security/index.md) | Auth, encryption | Security practices |
| [8️⃣ Deployment](./.claude/layers/8_deployment/index.md) | Build, release, CI/CD | Deploy app |
| [9️⃣ Troubleshooting](./.claude/layers/9_troubleshooting/index.md) | Debug, common issues | Problem solving |
| [🔟 Git Workflow](./.claude/layers/10_git_workflow/index.md) | Commits, PRs, versioning | Push code & releases |

👉 **Start here**: [📖 Read 11-Layer Documentation](./.claude/layers/README.md)

---

## ⚠️ Critical Conventions - MUST FOLLOW

**📍 Total 9 Critical Conventions:**

### 1. Error & Notification Convention
**🎯 RULE**: Mọi error, warning, success, info notification đều **BẮT BUỘC SỬ DỤNG engine_dialog**, không được dùng `print()`, `debugPrint()`, hay `ScaffoldMessenger` trực tiếp.

```dart
// ✅ Use AppSnackbarEngine for quick notifications
AppSnackbarEngine.showError(context, message: 'Kết nối thất bại');
AppSnackbarEngine.showSuccess(context, message: 'Lưu thành công');

// ✅ Use AppDialogEngine for important messages/confirmations
AppDialogEngine.showError(context, title: 'Lỗi', message: 'Invalid email');
AppDialogEngine.showWarning(context, title: 'Cảnh báo', message: 'Xóa không thể hoàn tác?');
```

📖 **Full documentation**: [Layer 2: Convention - Error & Notification Handling](./.claude/layers/2_convention/index.md#-error--notification-handling)

### 3. Git Workflow & Secret Key Security
**🎯 RULE**: Mọi code push lên repository **BẮT BUỘC** tuân theo:

**Git Workflow chuẩn:**
- Branch naming: `feature/description`, `bugfix/issue`, `hotfix/critical`
- Commit messages: `type(scope): description` (imperative mood)
- Pull requests: detailed description, linked issues, tests passing
- Code review: at least 1 approval before merge

**⛔ SECRET KEY SECURITY (CRITICAL):**
- **TUYỆT ĐỐI KHÔNG ĐƯỢC** commit các file `.env`, secrets.json, credentials
- **TUYỆT ĐỐI KHÔNG ĐƯỢC** hardcode API keys, tokens, passwords trong code
- **TUYỆT ĐỐI KHÔNG ĐƯỢC** commit private keys (.pem, .key)
- **TUYỆT ĐỐI KHÔNG ĐƯỢC** commit Firebase config (google-services.json, GoogleService-Info.plist)
- **KIỂM TRA TRƯỚC PUSH**: `./scripts/verify-no-secrets.sh`

```bash
# ✅ Correct workflow
git checkout -b feature/tournament-management
# ... make changes ...
./scripts/verify-no-secrets.sh  # ⚠️ VERIFY NO SECRETS!
git commit -m "feat(tournament): add CRUD operations"
git push origin feature/tournament-management
gh pr create --base develop  # Create PR with template

# ❌ NEVER DO THIS
git commit -m "update code" --include .env          # ❌ Never!
git commit -m "add secrets"                         # ❌ Never!
git push origin main                                # ❌ Never push to main!
```

**If secrets accidentally pushed:**
1. ⚠️ **IMMEDIATELY** rotate all exposed keys
2. 🚨 Notify team lead
3. 🔄 Rewrite git history to remove secrets
4. 📝 Document in incident report

📖 **Full documentation**: [Layer 10: Git Workflow - Secret Key Security](./.claude/layers/10_git_workflow/index.md#-secret-key-security)

### 2. Network Layer Convention
**🎯 RULE**: Tất cả các API call trong project **BẮT BUỘC phải đi qua network layer** (`lib/core/network/`). Không được gọi Dio trực tiếp hay tạo HTTP instance mới.

**Architecture Pattern:**
```
Presentation (Cubit/Bloc)
    ↓
Domain (UseCase)
    ↓
Data (Repository)
    ↓
Network Layer (RemoteDataSource + ApiClient/Dio)
    ↓
Backend API
```

```dart
// ❌ WRONG - Direct Dio usage
final dio = Dio();
await dio.get('/users');

// ✅ CORRECT - Through network layer
final response = await remoteDatasource.getUser(id);
```

📖 **Full documentation**: [Layer 2: Convention - API Call Convention](./.claude/layers/2_convention/index.md#-api-call-convention---network-layer-only)

### 4. Generated Files & Build Artifacts
**🎯 RULE**: Tuyệt đối **KHÔNG ĐƯỢC** commit các file được auto-generate hoặc build artifacts lên Git repository.

**❌ NEVER COMMIT:**
```
pubspec.lock           # Use pubspec.yaml instead
*.g.dart              # Generated by build_runner (freezed, json_serializable)
build/                # Build output directory
.dart_tool/           # Generated tool files
android/build/        # Android build cache
android/.gradle/      # Android gradle cache
ios/Pods/             # iOS CocoaPods dependencies
ios/build/            # iOS build output
coverage/             # Code coverage reports
```

**✅ ONLY COMMIT:**
```
pubspec.yaml          # Dependency specification
.gitignore            # Rules for ignoring files
Source code           # *.dart, *.swift, *.kt, etc.
build_runner.yaml     # Build configuration
analysis_options.yaml # Linter configuration
```

**Pre-Push Verification:**
```bash
# Check for generated files before pushing
git diff --cached --name-only | grep -E "\.g\.dart|pubspec\.lock|/build/|\.dart_tool"

# If any found, remove them
git reset HEAD filename.dart
git checkout filename.dart
```

**Why This Matters:**
- ✅ Generated files change on every build (unnecessary merge conflicts)
- ✅ Reduces repository size
- ✅ Prevents version mismatch between developers
- ✅ Keeps git history clean

📖 **Full documentation**: [Layer 10: Git Workflow - Generated Files](./.claude/layers/10_git_workflow/index.md#️-generated-files--build-artifacts)

### 5. Tech Stack Version Compliance
**🎯 RULE**: Tất cả developers **BẮT BUỘC SỬ DỤNG ĐÚNG VERSIONS** theo Layer 0. Không được dùng version khác hoặc nâng cấp tự ý.

**Required Versions:**
```
Dart:           >=3.0.0 (current: 3.3.0)
Flutter:        >=3.19.0 (current: 3.19.0) — Managed via FVM
Dart Frog:      ^1.2.6
Supabase:       ^2.0.0
flutter_bloc:   ^8.1.4
```

**Project Uses FVM (Flutter Version Manager):**
- ✅ Flutter version is **managed centrally** via `.fvm/fvm_config.json`
- ✅ All developers automatically get correct version when cloning
- ✅ Use `fvm flutter` instead of `flutter` command
- ✅ `fvm use 3.19.0` to activate project version

**Before Coding - MUST CHECK:**

```bash
# Method 1: Using FVM (Recommended)
# 1. Install FVM (one-time)
brew install fvm  # macOS

# 2. Setup FVM for project
fvm install
fvm use 3.19.0

# 3. Check FVM versions
fvm flutter --version
# Expected: Flutter 3.19.0

fvm dart --version
# Expected: Dart 3.3.0 or higher

# 4. Verify FVM config
cat .fvm/fvm_config.json
# Expected: "flutterSdkVersion": "3.19.0"

# 5. Run verification script
./scripts/verify-versions.sh
# Expected: ✅ All versions verified!

# 6. Only THEN start coding
fvm flutter pub get
fvm dart pub get
```

```bash
# Method 2: Without FVM (if FVM not available)
# 1. Check your Dart version
dart --version
# Expected: Dart SDK version: 3.3.0 or higher

# 2. Check your Flutter version
flutter --version
# Expected: Flutter 3.19.0 or higher

# 3. Run version verification script
./scripts/verify-versions.sh
# Expected: ✅ All versions verified!

# 4. Only THEN start coding
flutter pub get
dart pub get
```

**Why This Matters:**
- ✅ **Consistency** - Everyone uses same versions → no conflicts
- ✅ **Reproducibility** - Codebase works identically for all
- ✅ **Compatibility** - All dependencies work together
- ✅ **Prevents bugs** - Version mismatch causes hard-to-debug errors
- ✅ **Security** - Only known secure versions approved

**Consequences:**
```
❌ WRONG: Using Flutter 3.5.0 when required is 3.19.0
❌ WRONG: Using Dart 2.18 when required is 3.0+
❌ WRONG: Different developers on different versions
❌ WRONG: Upgrading without checking Layer 0

✅ CORRECT: Check Layer 0 first
✅ CORRECT: Run verify-versions.sh before coding
✅ CORRECT: Follow version upgrade process if needed
✅ CORRECT: All developers on same version
```

📖 **Full documentation**: [Layer 0: Tech Stack & Version Management](./.claude/layers/0_tech_stack/index.md)

### 6. Dart Error Checking - After Code Implementation
**🎯 RULE**: Sau khi hoàn tất implementation, **BẮT BUỘC chạy lệnh kiểm tra lỗi Dart** và **FIX tất cả lỗi trước khi commit**.

**Dart Error Checking Commands:**

```bash
# 📱 Mobile App - Flutter analyze
cd clients/mobile_app
flutter analyze

# 🔧 Backend - Dart analyze
cd backend
dart analyze

# 📦 Shared Packages
cd packages/shared_models
dart analyze

cd packages/shared_core
dart analyze
```

**Workflow - BẮT BUỘC**:

```bash
# 1️⃣ After writing code
# ... make changes ...

# 2️⃣ Run analysis for changed code
dart analyze          # Check for errors/warnings
# OR
flutter analyze       # For mobile app

# 3️⃣ Fix ALL errors and warnings
# Read error messages carefully and fix each issue

# 4️⃣ Verify analysis passes
dart analyze          # Should show: No issues found! ✓

# 5️⃣ ONLY THEN commit
git add .
git commit -m "feat: description"
```

**Error Types to Fix**:

| Type | Action | Example |
|------|--------|---------|
| **❌ ERROR** | Fix immediately | Undefined variable, type mismatch, missing import |
| **⚠️ WARNING** | Fix before commit | Unused variables, deprecated usage, style issues |
| **ℹ️ INFO** | Usually ignore | Hints about optimization (can fix if time permits) |

**Common Issues & Fixes**:

```dart
// ❌ WRONG - Missing import
final user = UserEntity(id: '1');  // If UserEntity not imported
// 🔧 FIX: Add import at top
import '../../domain/entities/user_entity.dart';

// ❌ WRONG - Unused variable
void login(String email, String password) {
  final response = await api.login(email, password);  // 'response' unused
}
// 🔧 FIX: Use the variable or remove it
final user = await api.login(email, password);

// ❌ WRONG - Type mismatch
final count = "5";  // String instead of int
int total = count;  // Error: can't assign String to int
// 🔧 FIX: Convert type
final count = 5;  // Or use int.parse("5")

// ❌ WRONG - Null safety issue
String? email = null;
print(email.length);  // Error: nullable type
// 🔧 FIX: Handle null case
print(email?.length ?? 0);  // Safe navigation operator
```

**Why This Matters**:
- ✅ **Catches bugs early** - Lỗi phát hiện trước khi runtime
- ✅ **Code quality** - Maintain consistent style & patterns
- ✅ **CI/CD compliance** - PR checks won't fail due to analysis errors
- ✅ **Team productivity** - Avoid back-and-forth code review
- ✅ **Prevents crashes** - Null safety violations caught early

**Pre-Commit Checklist**:
```bash
# Before git commit, always verify
dart analyze      # ✅ Must be: No issues found!
flutter analyze   # ✅ Must be: No issues found!
git status        # ✅ Only code files staged (no .env, build/, etc.)
```

**Consequences**:
```
❌ WRONG: Commit with analysis errors
❌ WRONG: Ignore warnings and push anyway
❌ WRONG: Fix errors only after code review

✅ CORRECT: Run dart analyze after coding
✅ CORRECT: Fix all errors + warnings before commit
✅ CORRECT: Verify "No issues found!" before pushing
```

📖 **Full documentation**: [Layer 2: Convention - Code Quality & Analysis](./.claude/layers/2_convention/index.md)

### 7. Spacing & Padding Convention
**🎯 RULE**: Mọi giá trị spacing, padding, margin trong Flutter **BẮT BUỘC SỬ DỤNG `AppSpacing`**. Không được hardcode số trực tiếp.

**File**: `clients/mobile_app/lib/app/theme/app_spacing.dart`

```dart
// ✅ CORRECT
Padding(padding: const EdgeInsets.all(AppSpacing.s4))
SizedBox(height: AppSpacing.s6)
EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.s4)

// ❌ WRONG
Padding(padding: const EdgeInsets.all(16))   // ❌ hardcode
SizedBox(height: 24)                         // ❌ hardcode
EdgeInsets.symmetric(horizontal: 20)         // ❌ hardcode
```

**Khi cần giá trị chưa có:**
1. Ưu tiên tổ hợp: `AppSpacing.s4 + AppSpacing.s2` (24px)
2. Nếu dùng nhiều lần: **bổ sung vào `app_spacing.dart`** trước khi dùng

**Scale hiện tại**: `s0(0)` → `s1(4)` → `s2(8)` → `s3(12)` → `s4(16)` → `s5(20)` → `s6(24)` → `s7(28)` → `s8(32)` → `s9(36)` → `s10(40)` → `s11(44)` → `s12(48)` → `s14(56)` → `s16(64)` → `s20(80)` → `s24(96)` → `s32(128)`

**Alias semantics**: `AppSpacing.cardPadding` (16) · `AppSpacing.buttonPadding` (20) · `AppSpacing.gutter` (24) · `AppSpacing.sectionGap` (32) · `AppSpacing.touchTarget` (44)

📖 **Full documentation**: [Layer 2: Convention - Spacing & Padding](./.claude/layers/2_convention/index.md#-spacing--padding-convention)

### 8. Flow Documentation Convention
**🎯 RULE**: Mọi flow mới hoặc thay đổi flow hiện có **BẮT BUỘC phải cập nhật [Layer 3: Flow](./.claude/layers/3_flow/index.md)** trước khi commit.

**Flow là gì?** Bất kỳ chuỗi hành động liên quan đến:
- Authentication (login, logout, refresh token)
- Navigation (routing, redirect)
- Data flow (API call, state change, persistence)
- User actions (form submit, SSO, OAuth)

```
❌ WRONG: Thêm flow mới nhưng chỉ update code, không update Layer 3
❌ WRONG: Sửa logic auth nhưng không sync lại diagram
❌ WRONG: Thêm provider mới (Microsoft, Facebook) mà không document flow

✅ CORRECT: Thêm flow mới → code + Layer 3 cùng 1 PR/commit
✅ CORRECT: Đổi auth mechanism → update sơ đồ flow tương ứng
✅ CORRECT: Fix bug flow → ghi chú root cause trong Layer 3
```

**Checklist khi có thay đổi flow:**
```
- [ ] Cập nhật flow diagram trong Layer 3
- [ ] Ghi rõ lý do thay đổi nếu fix bug (root cause)
- [ ] Cập nhật Files table nếu có file mới liên quan
- [ ] Update "Last Updated" date trong .claude/layers/README.md
```

📖 **Full documentation**: [Layer 3: Flow](./.claude/layers/3_flow/index.md)

### 9. Theme Convention — Color, TextStyle & Font
**🎯 RULE**: Mọi `Color`, `TextStyle`, và font **BẮT BUỘC SỬ DỤNG** các giá trị đã khai báo trong theme. Không được hardcode màu sắc, kiểu chữ, hay font trực tiếp trong widget.

**Nếu token chưa có → BẮT BUỘC bổ sung vào theme TRƯỚC KHI dùng.**

```dart
// ✅ CORRECT
color: AppPalette.lime500
color: AppColors.of(context).textPrimary
style: AppTextStyles.displayLg
style: AppTextStyles.bodyMd.copyWith(color: AppPalette.lime500)

// ❌ WRONG
color: const Color(0xFFD9FF3A)          // ❌ hardcode hex
color: Colors.black87                   // ❌ hardcode Color
style: TextStyle(fontSize: 32, ...)     // ❌ tự tạo TextStyle
style: GoogleFonts.bebasNeue(...)       // ❌ gọi GoogleFonts trực tiếp
```

**Theme files:**
- `app/theme/app_colors.dart` → `AppPalette` (primitives) + `AppColors` (semantic)
- `app/theme/app_text_styles.dart` → `AppTextStyles`
- `app/theme/app_spacing.dart` → `AppSpacing`

📖 **Full documentation**: [Layer 2: Convention - Theme Convention](./.claude/layers/2_convention/index.md#-theme-convention--color-textstyle--font)

---

## 🚀 Quick Start - First Time Setup

**1. Clone & setup:**
```bash
git clone https://github.com/tuanvm37/badminton-championship.git
cd badminton-championship

# Setup git config (commit template, user info)
./scripts/setup-git.sh

# Setup environment
cp .env.example .env
# Edit .env with your values
```

**2. Create feature branch:**
```bash
git checkout -b feature/your-feature-name develop
```

**3. Make changes & commit:**
```bash
# Follow commit convention
git commit -m "feat(scope): description"
git commit -m "feat(tournament): add tournament list page"
```

**4. Push & create PR:**
```bash
git push origin feature/your-feature-name
gh pr create --base develop

# Or use GitHub web UI
# PR template automatically fills in
```

**5. Code review & merge:**
```bash
# Address review comments
git commit -m "fix: address review feedback"
git push origin feature/your-feature-name

# After approval, merge on GitHub or locally
git checkout develop
git pull origin develop
git merge feature/your-feature-name
git push origin develop
```

👉 **Detailed guide**: [Layer 10: Git Workflow](./.claude/layers/10_git_workflow/index.md)

---

## 🤖 AI Assistant Workflow - Khi Claude Nhận Yêu Cầu

**Quy trình bắt buộc để Claude tuân theo khi nhận request từ user:**

### Step 1️⃣: Phân Tích Yêu Cầu
Khi nhận request, Claude PHẢI:
- ✅ **Hiểu rõ** yêu cầu của user
- ✅ **Xác định** loại request (bug fix, feature, refactor, docs, etc.)
- ✅ **Ghi nhớ** scope của request

### Step 2️⃣: Đọc Lần Lượt 9 Layers (Index)
Claude PHẢI **đọc các layers theo thứ tự** để kiểm tra ảnh hưởng:

```
1️⃣ Layer 1: Structure
   → Yêu cầu có ảnh hưởng cấu trúc folder không?
   → Có cần tạo mới files/folders không?

2️⃣ Layer 2: Convention
   → Yêu cầu có vi phạm code convention không?
   → Có cần điều chỉnh naming/formatting không?

3️⃣ Layer 3: Flow
   → Yêu cầu có ảnh hưởng data flow không?
   → Có cần thay đổi routing/state management không?
   → ⭐ Có flow mới hoặc flow cũ thay đổi? → BẮT BUỘC cập nhật Layer 3 (Convention #8)

4️⃣ Layer 4: Business Logic
   → Yêu cầu có ảnh hưởng business logic cũ không?
   → Có cần sửa UseCase/Repository/validation không?

5️⃣ Layer 5: API Integration
   → Yêu cầu có ảnh hưởng API endpoints không?
   → Có cần sửa datasource/models không?

6️⃣ Layer 6: Test Cases
   → Yêu cầu có cần viết tests mới không?
   → Có cần update existing tests không?

7️⃣ Layer 7: Security
   → Yêu cầu có security implications không?
   → Có cần review token/auth logic không?

8️⃣ Layer 8: Deployment
   → Yêu cầu có ảnh hưởng build/deployment không?
   → Có cần update CI/CD không?

9️⃣ Layer 9: Troubleshooting
   → Yêu cầu có liên quan đến debugging không?
   → Có cần update troubleshooting guide không?
```

### Step 3️⃣: Đưa Ra Cảnh Báo (⚠️ Warnings)

**Nếu yêu cầu ảnh hưởng tới logic cũ, Claude PHẢI:**

1. **🚨 ALERT**: Liệt kê những layers bị ảnh hưởng
   ```
   ⚠️ WARNING: This request affects:
   - Layer 1: Structure (need new folders)
   - Layer 3: Flow (routing changes)
   - Layer 4: Business Logic (breaking change in login logic)
   - Layer 6: Test Cases (need to update tests)
   ```

2. **📋 IMPACT ANALYSIS**: Phân tích chi tiết
   ```
   📊 Impact on existing features:
   ├─ Auth flow: [Affected/Not affected]
   ├─ API endpoints: [Affected/Not affected]
   ├─ State management: [Affected/Not affected]
   └─ Existing tests: [Will break/Need update]
   ```

3. **🔄 BREAKING CHANGES**: Cảnh báo về breaking changes
   ```
   ⛔ Breaking Changes:
   - LoginCubit signature changed
   - API endpoint /auth/login → /auth/v2/login
   - Database schema updated
   ```

4. **✅ CHECKLIST**: Liệt kê những gì cần làm
   ```
   ✅ Action Required:
   - [ ] Update Layer 1 (Structure)
   - [ ] Update Layer 3 (Flow)
   - [ ] Update Layer 4 (Business Logic)
   - [ ] Rewrite tests in Layer 6
   - [ ] Update CLAUDE.md "Features Implemented"
   - [ ] Update CHANGELOG.md
   - [ ] Commit message format
   ```

### Step 4️⃣: Thực Hiện Implementation
Chỉ **sau khi đã phân tích và cảnh báo**, Claude mới tiến hành:
- ✅ Implement changes
- ✅ Update affected files
- ✅ Update documentation (layers, CLAUDE.md)
- ✅ Create proper commit message

### Step 5️⃣: Verification & Summary
Trước khi kết thúc, Claude PHẢI:
- ✅ Xác nhận tất cả layers đã được update
- ✅ Verify không có broken references
- ✅ Confirm commit messages are correct
- ✅ Summarize changes & impacts
- ✅ **Nếu có flow mới/thay đổi flow → kiểm tra Layer 3 đã được cập nhật chưa** (Convention #8)

---

## ⚠️ Request Analysis Template

Khi nhận request, Claude nên tuân theo template này:

```markdown
# Request Analysis

## 📌 Request Summary
- **Type**: [Feature/Bug/Refactor/Docs]
- **Scope**: [Affected areas]
- **Priority**: [High/Medium/Low]

## 🔍 Layer Impact Analysis
- Layer 1 (Structure): [Impact description or ✅ No impact]
- Layer 2 (Convention): [Impact description or ✅ No impact]
- Layer 3 (Flow): [Impact description or ✅ No impact]
- Layer 4 (Business Logic): [Impact description or ✅ No impact]
- Layer 5 (API Integration): [Impact description or ✅ No impact]
- Layer 6 (Test Cases): [Impact description or ✅ No impact]
- Layer 7 (Security): [Impact description or ✅ No impact]
- Layer 8 (Deployment): [Impact description or ✅ No impact]
- Layer 9 (Troubleshooting): [Impact description or ✅ No impact]

## ⚠️ Warnings
- [Warning 1 if any]
- [Warning 2 if any]

## ✅ Action Items
- [ ] Action 1
- [ ] Action 2
- [ ] Update CLAUDE.md
- [ ] Update CHANGELOG.md

## 🔄 Implementation Plan
1. Step 1
2. Step 2
3. Step 3
```

---

## 🎯 Common Scenarios & Expected Behavior

### Scenario 1: Bug Fix (Minimal Impact)
```
Request: Fix login button disabled state bug

Analysis:
✅ Layer 1: No structure change
✅ Layer 2: No convention change
⚠️ Layer 3: Flow logic needs update
⚠️ Layer 4: Business logic might need fix
⚠️ Layer 6: Tests need update
✅ Others: No impact

⚠️ WARNING: Login flow affected
✅ ACTION: Update Layer 3, 4, 6, then test
```

### Scenario 2: New Feature (Moderate Impact)
```
Request: Add tournament creation feature

Analysis:
⚠️ Layer 1: New folder structure needed
⚠️ Layer 2: New files follow convention
⚠️ Layer 3: New BLoC/routing needed
⚠️ Layer 4: New UseCase/validation needed
⚠️ Layer 5: New API endpoints needed
⚠️ Layer 6: Write comprehensive tests
⚠️ Layer 7: Auth/permission checks
✅ Layer 8: No CI/CD changes
✅ Layer 9: New troubleshooting docs

⚠️ WARNING: Complex multi-layer feature
✅ CHECKLIST: Update all 7 affected layers
```

### Scenario 3: API Change (High Impact)
```
Request: Migrate from REST to GraphQL

Analysis:
⚠️ Layer 1: Structure might change
⚠️ Layer 2: Naming conventions change
⚠️ Layer 3: Data flow completely changes
⚠️ Layer 4: Query/mutation logic changes
⚠️ Layer 5: Complete datasource rewrite
⚠️ Layer 6: All tests need rewrite
⚠️ Layer 7: Authentication pattern changes
⚠️ Layer 8: Build config might change
⚠️ Layer 9: Troubleshooting guide update

⛔ BREAKING CHANGE: Major architectural change
❌ IMPACT: All existing code affected
✅ REQUIRES: Full implementation review
```

---

## 🚀 Development Workflow

### 1. Khi Tạo Feature Mới

**Quy trình**:
1. ✅ Tạo folder feature theo cấu trúc Clean Architecture
2. ✅ **Cập nhật CLAUDE.md** - thêm feature vào danh sách
3. ✅ **Cập nhật structure.md** - cập nhật diagram nếu cần
4. ✅ Commit với message: `feat: create [feature_name] module`

**Ví dụ tạo feature "tournament"**:

```bash
# Mobile app
clients/mobile_app/lib/features/tournament/
├── data/
│   ├── datasources/
│   │   ├── tournament_local_data_source.dart
│   │   └── tournament_remote_data_source.dart
│   ├── models/
│   │   └── tournament_model.dart
│   └── repositories/
│       └── tournament_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── tournament_entity.dart
│   ├── repositories/
│   │   └── tournament_repository.dart
│   └── usecases/
│       ├── get_tournaments_usecase.dart
│       ├── create_tournament_usecase.dart
│       └── update_tournament_usecase.dart
└── presentation/
    ├── bloc/
    │   ├── tournament_bloc.dart
    │   ├── tournament_event.dart
    │   └── tournament_state.dart
    ├── pages/
    │   ├── tournament_list_page.dart
    │   └── tournament_detail_page.dart
    └── widgets/
        ├── tournament_card.dart
        └── tournament_form.dart
```

**Cập nhật CLAUDE.md sau khi tạo**:
- ✅ Thêm feature vào phần "Features Implemented"
- ✅ Thêm files chính tạo ra vào "Created Files"
- ✅ Ghi chú các dependencies

### 2. Khi Tạo Package/Shared Module Mới

**Quy trình**:
1. ✅ Tạo folder mới trong `packages/`
2. ✅ Tạo `pubspec.yaml` với metadata đầy đủ
3. ✅ Tạo folder `lib/` với module code
4. ✅ **Cập nhật CLAUDE.md** - thêm package vào list
5. ✅ Commit

**Ví dụ tạo shared package "shared_ui"**:
```bash
packages/shared_ui/
├── lib/
│   ├── src/
│   │   ├── widgets/
│   │   ├── themes/
│   │   └── constants/
│   └── shared_ui.dart
├── test/
├── pubspec.yaml
└── README.md
```

### 3. Khi Sửa Đổi Cấu Trúc Lớn

- ✅ Cập nhật **structure.md** với diagram mới
- ✅ Cập nhật **CLAUDE.md** với ghi chú thay đổi
- ✅ Commit: `docs: update project structure`

### 4. Khi Thay Đổi 9-Layer Documentation

**Quy trình bắt buộc**:
1. ✅ Sửa file layer tương ứng (vd: `.claude/layers/4_business_logic/index.md`)
2. ✅ **CẬP NHẬT** `.claude/layers/README.md` - update version, "Last Updated" date
3. ✅ **CẬP NHẬT** CLAUDE.md - update summary của layer nếu nội dung thay đổi đáng kể
4. ✅ Commit với message: `docs(layers): [layer-name] - [description]`

**Ví dụ**:
```bash
# Thay đổi Layer 4
vim .claude/layers/4_business_logic/index.md

# Update README
vim .claude/layers/README.md
# - Update "Last Updated" date
# - Thêm ghi chú thay đổi nếu cần

# Update main CLAUDE.md nếu cần
vim CLAUDE.md

# Commit
git commit -m "docs(layers): business-logic - add tournament scheduling example"
```

**Checklist khi update layer**:
- [ ] ✅ Nội dung layer là chính xác & up-to-date
- [ ] ✅ Code examples hoạt động đúng (test nếu cần)
- [ ] ✅ Links giữa các layers còn hợp lệ
- [ ] ✅ Update `.claude/layers/README.md` với version mới
- [ ] ✅ Update "Last Updated" date (YYYY-MM-DD)
- [ ] ✅ Update CLAUDE.md nếu có thay đổi lớn
- [ ] ✅ Commit message rõ ràng & descriptive

**Layers cấu trúc**:
```
.claude/layers/
├── 1_structure/index.md        # Cấu trúc & folder organization
├── 2_convention/index.md       # Code standards & naming
├── 3_flow/index.md             # Data flow, routing, state management
├── 4_business_logic/index.md   # Core algorithms & business rules
├── 5_api_integration/index.md  # Backend communication
├── 6_test_cases/index.md       # Testing strategy & examples
├── 7_security/index.md         # Auth, encryption, best practices
├── 8_deployment/index.md       # Build, release, CI/CD
├── 9_troubleshooting/index.md  # Debugging & common issues
└── README.md                   # Master index & navigation
```

---

## 📂 Features Implemented

### Mobile App (clients/mobile_app)
- [ ] **Home** - Trang chủ, overview giải đấu
- [ ] **Tournament** - Quản lý giải đấu
- [ ] **Player** - Quản lý cầu thủ
- [ ] **Match** - Quản lý trận đấu
- [ ] **Schedule** - Lịch trình giải đấu
- [x] **Auth** - Xác thực người dùng (Login form)

### Backend (backend)
- [x] **Infrastructure Setup** - Dart Frog + Supabase, routing, middleware
- [ ] **Auth API** - Xác thực, JWT tokens
- [ ] **Tournament API** - CRUD giải đấu
- [ ] **Player API** - CRUD cầu thủ
- [ ] **Match API** - CRUD trận đấu
- [ ] **Schedule API** - Lịch trình

### Shared Packages
- [ ] **shared_models** - Data models chung
- [ ] **shared_core** - Utils, constants, validators

---

## ✅ Auth Feature (Login Form) - Completed

### Created Files
**Domain Layer:**
- ✅ `lib/features/auth/domain/entities/user_entity.dart`
- ✅ `lib/features/auth/domain/repositories/auth_repository.dart`
- ✅ `lib/features/auth/domain/usecases/login_usecase.dart`

**Data Layer:**
- ✅ `lib/features/auth/data/models/login_request_model.dart`
- ✅ `lib/features/auth/data/models/login_response_model.dart`
- ✅ `lib/features/auth/data/datasources/auth_remote_datasource.dart`
- ✅ `lib/features/auth/data/repositories/auth_repository_impl.dart`

**Presentation Layer (Cubit):**
- ✅ `lib/features/auth/presentation/cubit/login_state.dart` (LoginInitial, LoginLoading, LoginSuccess, LoginFailure)
- ✅ `lib/features/auth/presentation/cubit/login_cubit.dart`
- ✅ `lib/features/auth/presentation/pages/login_page.dart`
- ✅ `lib/features/auth/presentation/widgets/login_form.dart`

**Core Layer:**
- ✅ `lib/core/constants/app_constants.dart`
- ✅ `lib/core/network/dio_client.dart`
- ✅ `lib/core/di/injection_container.dart` (GetIt DI setup)

**Updated Files:**
- ✅ `pubspec.yaml` - Added: flutter_bloc, equatable, dio, get_it, flutter_secure_storage, go_router
- ✅ `lib/main.dart` - GoRouter + BlocProvider setup

### Architecture: Clean Architecture + BLoC/Cubit
- **State Management**: BLoC/Cubit (flutter_bloc)
- **Dependency Injection**: GetIt
- **Routing**: GoRouter
- **Networking**: Dio
- **Secure Storage**: flutter_secure_storage (for token/user data)
- **Validation**: Email format + password length check

### Features
- Email & password validation
- Loading state with spinner
- Error message display
- Token storage (secure)
- User authentication

---

## ✅ Backend Infrastructure Setup - Completed

### Framework & Database
- **Framework**: Dart Frog ^1.2.6 (hot reload, CLI-based)
- **Database**: Supabase (PostgreSQL + Auth + REST API)
- **Authentication**: Supabase Auth + JWT tokens
- **ORM**: Supabase Dart client

### Created Files

**Core Layer:**
- ✅ `lib/core/config/env_config.dart` - Environment configuration
- ✅ `lib/core/exceptions/api_exception.dart` - Custom exceptions
- ✅ `lib/core/supabase/supabase_client.dart` - Supabase singleton
- ✅ `lib/core/middleware/cors_middleware.dart` - CORS headers

**Features:**
- ✅ `lib/features/auth/auth_service.dart` - Auth service with validation
- Placeholder: `lib/features/tournament/`, `lib/features/player/`, `lib/features/match/`

**Routes:**
- ✅ `routes/index.dart` - Health check endpoint (`GET /`)
- ✅ `routes/_middleware.dart` - Global middleware setup
- ✅ `routes/auth/login.dart` - Login endpoint (`POST /auth/login`)
- ✅ `routes/tournaments/index.dart` - Tournaments endpoints
- ✅ `routes/players/index.dart` - Players endpoints
- ✅ `routes/matches/index.dart` - Matches endpoints

**Configuration:**
- ✅ `pubspec.yaml` - Dependencies (dart_frog, supabase, bcrypt, dart_jsonwebtoken)
- ✅ `.env.example` - Environment template
- ✅ `bin/server.dart` - Server entry point

### Architecture Pattern
```
Request → Global Middleware (CORS)
    ↓
Route Handler (routes/*.dart)
    ↓
Service Layer (lib/features/*/service.dart)
    ↓
Supabase Client (lib/core/supabase/supabase_client.dart)
    ↓
Database (PostgreSQL via Supabase)
```

### Environment Setup
Create `.env` file in `backend/` directory with:
```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_KEY=your-service-key
PORT=8080
```

### Run Backend
```bash
cd backend
dart pub get              # Install dependencies
dart_frog dev             # Start dev server at localhost:8080
```

### API Endpoints
- `GET /` - Health check
- `POST /auth/login` - Login (email, password)
- `GET /tournaments` - List tournaments
- `GET /players` - List players
- `GET /matches` - List matches

---

## 📝 File Checklist Template

Khi tạo feature mới, sử dụng checklist này:

```markdown
### Feature: [FEATURE_NAME]

**Created Files**:
- [ ] `features/[feature]/data/datasources/[feature]_local_data_source.dart`
- [ ] `features/[feature]/data/datasources/[feature]_remote_data_source.dart`
- [ ] `features/[feature]/data/models/[feature]_model.dart`
- [ ] `features/[feature]/data/repositories/[feature]_repository_impl.dart`
- [ ] `features/[feature]/domain/entities/[feature]_entity.dart`
- [ ] `features/[feature]/domain/repositories/[feature]_repository.dart`
- [ ] `features/[feature]/domain/usecases/[use_case]_usecase.dart`
- [ ] `features/[feature]/presentation/bloc/[feature]_bloc.dart`
- [ ] `features/[feature]/presentation/bloc/[feature]_event.dart`
- [ ] `features/[feature]/presentation/bloc/[feature]_state.dart`
- [ ] `features/[feature]/presentation/pages/[feature]_page.dart`
- [ ] `features/[feature]/presentation/widgets/[feature]_widget.dart`

**Dependencies Updated**:
- [ ] `pubspec.yaml` - thêm dependencies
- [ ] `packages/shared_models/pubspec.yaml` - nếu cần
- [ ] `packages/shared_core/pubspec.yaml` - nếu cần

**Documentation**:
- [ ] CLAUDE.md - thêm feature vào danh sách
- [ ] structure.md - cập nhật diagram nếu cần
- [ ] Feature README.md - tài liệu chi tiết (optional)

**Tests**:
- [ ] `test/features/[feature]/...` - unit tests
- [ ] Widget tests cho UI components
```

---

## 🎯 Environment & Flavor Configuration

Dự án hỗ trợ **3 flavors** (development, staging, production) với tập trung environment variables.

### Quick Start

**1. Setup environment:**
```bash
# Copy template
cp .env.example .env

# Or copy flavor-specific
cp .env.development .env
```

**2. Update credentials:**
```bash
# .env
ENVIRONMENT=development
SUPABASE_URL=https://your-dev-project.supabase.co
SUPABASE_ANON_KEY=your-dev-anon-key
```

**3. Run app with flavor:**
```bash
# Using scripts (recommended)
./scripts/run-mobile.sh development
./scripts/run-backend.sh development

# Or manually
flutter run --flavor development        # Mobile
dart_frog dev                           # Backend
```

### Environment Files

| File | Purpose | Commit to Git |
|------|---------|---------------|
| `.env` | Current config (DO NOT COMMIT) | ❌ No (.gitignore'd) |
| `.env.example` | Template for developers | ✅ Yes |
| `.env.development` | Dev flavor template | ✅ Yes |
| `.env.staging` | Staging flavor template | ✅ Yes |
| `.env.production` | Production flavor template | ✅ Yes |

### Flavor Variables

**Mobile App Config** (`FlavorConfig` in `lib/core/config/flavor_config.dart`):
```dart
FlavorConfig.appName              // App display name
FlavorConfig.backendApiUrl        // Backend API URL
FlavorConfig.enableDebugLogging   // Debug mode
FlavorConfig.isFeatureEnabled('tournaments')  // Feature flags
```

**Backend Config** (Environment variables in `Platform.environment`):
```dart
Platform.environment['SUPABASE_URL']
Platform.environment['ENVIRONMENT']
Platform.environment['BACKEND_API_TIMEOUT']
```

### Helper Scripts

```bash
# Load environment into shell
source scripts/load-env.sh development

# Run mobile app with flavor
./scripts/run-mobile.sh development
./scripts/run-mobile.sh staging
./scripts/run-mobile.sh production

# Run backend with flavor
./scripts/run-backend.sh development
./scripts/run-backend.sh staging
./scripts/run-backend.sh production
```

### Full Documentation

👉 **Detailed guide**: [ENV_SETUP.md](./ENV_SETUP.md)

---

## 🔄 Git Workflow

### Commit Message Format
```
type(scope): description

[optional body]

[optional footer]
```

**Types**:
- `feat`: Tính năng mới
- `fix`: Bug fix
- `docs`: Documentation
- `refactor`: Code refactoring
- `test`: Thêm/sửa tests
- `chore`: Maintenance

**Examples**:
```bash
# Tạo feature mới
git commit -m "feat(tournament): create tournament management module"

# Cập nhật documentation
git commit -m "docs(structure): update project structure diagram"

# Sửa lỗi
git commit -m "fix(auth): handle null token in refresh flow"
```

---

## 🛠️ Development Commands

### Mobile App
```bash
cd clients/mobile_app

# Get dependencies
flutter pub get

# Run app
flutter run

# Run tests
flutter test

# Build APK
flutter build apk

# Build iOS
flutter build ios
```

### Backend
```bash
cd backend

# Get dependencies
dart pub get

# Run server
dart run bin/server.dart

# Run tests
dart test

# Watch mode
dart run bin/server.dart --watch
```

### Generate Code
```bash
# Freezed (for immutable models)
dart run build_runner build

# Melos (monorepo management)
melos bootstrap
melos pub get
```

---

## 📖 Code Conventions

### Naming Convention
- **Classes**: `PascalCase` (e.g., `PlayerModel`, `TournamentBloc`)
- **Files**: `snake_case` (e.g., `player_model.dart`, `tournament_bloc.dart`)
- **Variables**: `camelCase` (e.g., `playerName`, `isActive`)
- **Constants**: `camelCase` (e.g., `apiBaseUrl`, `maxRetries`)

### Import Order
```dart
// 1. Dart imports
import 'dart:async';
import 'dart:convert';

// 2. Flutter imports
import 'package:flutter/material.dart';

// 3. Package imports
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';

// 4. Relative imports
import '../data/models/model.dart';
```

### Code Organization
```dart
class MyClass {
  // 1. Static constants
  static const String _tag = 'MyClass';
  
  // 2. Static variables
  static int _count = 0;
  
  // 3. Instance variables
  final String name;
  final int age;
  
  // 4. Constructors
  MyClass({required this.name, required this.age});
  
  // 5. Getters & Setters
  String get displayName => name;
  
  // 6. Main methods
  void doSomething() {}
  
  // 7. Private methods
  void _privateMethod() {}
  
  // 8. Override methods
  @override
  String toString() => 'MyClass($name, $age)';
}
```

---

## 🔐 Security Guidelines

- ❌ Không commit `.env`, `secrets.json`, credentials
- ❌ Không hardcode API keys
- ✅ Sử dụng environment variables
- ✅ Validate user input
- ✅ Encrypt sensitive data
- ✅ HTTPS for all API calls

---

## 📚 Resources & References

- [Flutter Clean Architecture](https://codewithandrea.com/articles/flutter-clean-architecture-tdd/)
- [Dart Effective Dart](https://dart.dev/guides/language/effective-dart)
- [BLoC Pattern](https://bloclibrary.dev/)
- [Monorepo with Melos](https://melos.invertase.dev/)

---

## 👤 Team Guidelines

- **Code Review**: Bắt buộc review trước merge
- **Testing**: Unit test coverage ≥ 80%
- **Documentation**: Tài liệu đầy đủ cho features
- **Commit**: Commit messages rõ ràng và chi tiết

---
## luôn luôn phản hồi bằng tiếng việt

**Last Updated**: 2026-05-30
**Maintained By**: TuanVm37
