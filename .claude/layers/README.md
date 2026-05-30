# 🎯 11-Layer Documentation System

Comprehensive documentation structure cho Badminton Championship project. Mỗi layer tập trung vào một khía cạnh cụ thể của development process.

**Foundation Layer (0) → Core Layers (1-10)**

---

## 📚 11 Layers Overview

### [0️⃣ Tech Stack](./0_tech_stack/index.md)
**Technology versions, frameworks, dependencies (FOUNDATION)**
- Dart & Flutter versions (3.3.0 / 3.19.0)
- Backend Dart Frog (1.2.6)
- Database Supabase (2.0.0)
- Critical dependencies & versions
- Setup & environment verification
- Version upgrade process
- ⚠️ **CRITICAL**: All developers MUST use correct versions

### [1️⃣ Structure](./1_structure/index.md)
**Cấu trúc dự án, folder organization, file naming**
- Project root structure
- Feature folder template (Clean Architecture)
- Core layer organization
- Dependencies organization
- File naming conventions
- Layer dependencies

### [2️⃣ Convention](./2_convention/index.md)
**Code convention, naming rules, formatting standards**
- File naming (`snake_case.dart`)
- Class naming (`PascalCase`)
- Variable naming (`camelCase`)
- Import organization
- Class organization (constants → methods)
- Code style (indentation, line length)
- Linting rules (`analysis_options.yaml`)

### [3️⃣ Flow](./3_flow/index.md)
**Data flow, routing, state management patterns**
- Request → Response flow diagram
- **Auth flows**: Email/Password, Google OAuth (Web + Mobile), Apple Sign-In, **Register**
- **User persistence**: RPC `upsert_current_user()` mỗi lần login + trigger safety net
- **Token lifecycle**: JWT 8h, refresh token, auto-refresh, expiry check
- **State diagram**: LoginCubit (Initial → Loading → Success/Failure)
- **Files table**: 13 files liên quan + layer + vai trò
- GoRouter route configuration
- BLoC/Cubit patterns

### [4️⃣ Business Logic](./4_business_logic/index.md)
**Core algorithms, business rules, domain logic**
- Authentication use cases
- Tournament business logic
- Match scheduling algorithms
- Standings calculation
- Input validation
- Token management
- Error handling & custom exceptions

### [5️⃣ API Integration](./5_api_integration/index.md)
**Backend communication, HTTP client, API endpoints**
- Dio client setup & singleton pattern
- Request/Response interceptors
- Remote datasource implementation
- API models (request/response)
- Endpoint constants
- Authentication headers & token management
- Error handling

### [6️⃣ Test Cases](./6_test_cases/index.md)
**Unit tests, widget tests, integration tests, testing strategy**
- Testing pyramid (70% unit, 20% widget, 10% E2E)
- Unit test examples (UseCase, Repository)
- Widget test examples (Pages, Forms)
- BLoC/Cubit tests with `bloc_test`
- Integration test examples
- Test checklist
- Running tests commands

### [7️⃣ Security](./7_security/index.md)
**Authentication, encryption, secure storage, best practices**
- JWT token authentication flow
- FlutterSecureStorage for tokens
- Authorization interceptor
- Input validation (email, password)
- Secure error messages
- API key management
- Environment variables
- Security checklist

### [8️⃣ Deployment](./8_deployment/index.md)
**Build, release, CI/CD, version management**
- Android & iOS build configuration
- APK/IPA/AAB build commands
- Version management (semantic versioning)
- Release process & checklist
- GitHub Actions CI/CD pipeline
- Firebase monitoring & logging
- Performance optimization
- Pre-release checklist

### [9️⃣ Troubleshooting](./9_troubleshooting/index.md)
**Debugging, common issues, solutions, tools**
- Build issues & solutions
- Network & API issues
- State management issues
- UI rendering issues
- Dependency injection issues
- Debugging tools (DevTools, logging)
- Debugging checklist
- Quick reference table

### [🔟 Git Workflow](./10_git_workflow/index.md)
**Branch strategy, commits, PRs, releases, version control**
- Branch naming & strategy (feature, bugfix, hotfix)
- Commit message convention (imperative mood, scope, body)
- Pull request workflow & templates
- Code review process & best practices
- Release & semantic versioning
- Git operations & common commands
- Workflow checklist

---

## 🚀 How to Use

### For New Team Members (MUST READ IN ORDER)
1. **[Layer 0: Tech Stack](./0_tech_stack/index.md)** - 🚨 **FIRST**: Verify your versions match!
2. **[Layer 1: Structure](./1_structure/index.md)** - Understand project layout
3. **[Layer 2: Convention](./2_convention/index.md)** - Learn coding standards
4. **[Layer 3: Flow](./3_flow/index.md)** - Understand data flow
5. Reference other layers as needed

### For Development
- **Before any coding?** → Check **Layer 0: Tech Stack** - Verify versions!
- Implementing feature? → Read **Layer 4: Business Logic** + **Layer 5: API Integration**
- Building UI? → Check **Layer 3: Flow** for state management
- Writing tests? → Follow **Layer 6: Test Cases**
- Security concerns? → Review **Layer 7: Security**
- Deploying? → Check **Layer 8: Deployment**
- Issues? → Debug with **Layer 9: Troubleshooting**
- Pushing code? → Follow **Layer 10: Git Workflow**

### For Code Review
- Structure issues? → **Layer 1**
- Convention violations? → **Layer 2**
- Logic issues? → **Layer 4**
- Test coverage? → **Layer 6**
- Security issues? → **Layer 7**
- PR/commit issues? → **Layer 10**

---

## 📋 Quick Navigation

| Task | Relevant Layer |
|------|-----------------|
| **Setup development environment** | **Layer 0** ⚠️ |
| Verify version compatibility | Layer 0 |
| Create new feature | Layer 1, 2, 4, 10 |
| Fix bug | Layer 3, 4, 9, 10 |
| Add API endpoint | Layer 5 |
| Write tests | Layer 6 |
| Fix security issue | Layer 7 |
| Build & release | Layer 8, 10 |
| Debug problem | Layer 9 |
| Push code & PRs | Layer 10 |
| Upgrade dependencies | Layer 0, 8 |

---

## 🔗 Related Documentation

- **CLAUDE.md** - Development guide & project overview
- **structure.md** - Detailed structure diagram
- **SETUP_CLAUDE_API.md** - API setup guide
- **QUICK_START.md** - Quick start reference
- **[CHANGELOG.md](./CHANGELOG.md)** - Version history & changes to layers

---

## 💡 Key Principles

✅ **Unidirectional Data Flow** - Data flows from UI → BLoC → UseCase → Repository → DataSource

✅ **Separation of Concerns** - Each layer has specific responsibility

✅ **Clean Architecture** - Independent, testable, maintainable code

✅ **SOLID Principles** - Single Responsibility, Open/Closed, Liskov, Interface, Dependency Inversion

✅ **Test-Driven Development** - Write tests alongside code

✅ **Secure by Default** - Security practices built-in from day one

---

---

## 🔄 Maintaining the 11-Layer System

### Rules When Updating Layers

**⚠️ IMPORTANT**: Whenever you modify any layer file, you MUST:

1. **Update the layer file** - Make your changes to the specific layer
   ```bash
   vim .claude/layers/[layer-number]_[layer-name]/index.md
   ```

2. **Update this README** - Always update version & timestamp
   ```bash
   vim .claude/layers/README.md
   # - Update "Last Updated" date to today (YYYY-MM-DD)
   # - Update Version if major/minor change
   # - Optionally add change summary
   ```

3. **Update CLAUDE.md** - If major content change
   ```bash
   vim CLAUDE.md
   # Update layer description in Quick Layer Guide if needed
   ```

4. **Commit with proper message**
   ```bash
   git commit -m "docs(layers): [layer-name] - brief description"
   
   # Examples:
   git commit -m "docs(layers): business-logic - add tournament scheduling"
   git commit -m "docs(layers): security - update JWT examples"
   git commit -m "docs(layers): troubleshooting - fix command syntax"
   ```

### Update Checklist

```markdown
When updating a layer:
- [ ] ✅ Content is accurate & tested
- [ ] ✅ Code examples work correctly
- [ ] ✅ Links to other layers are valid
- [ ] ✅ Updated .claude/layers/README.md
- [ ] ✅ Updated "Last Updated" timestamp
- [ ] ✅ Updated Version (if needed)
- [ ] ✅ Updated CLAUDE.md (if major change)
- [ ] ✅ Commit message is descriptive
```

### Version Numbering

```
1.0.0
│ │ └─ Patch (bug fixes, typos, clarifications)
│ └─── Minor (new examples, new sections)
└───── Major (structural changes, complete rewrites)

Examples:
- 1.0.0 → 1.0.1 = Fixed typo in Security layer
- 1.0.1 → 1.1.0 = Added new business logic examples
- 1.1.0 → 2.0.0 = Complete restructure of layers
```

### Commit Message Format

```
docs(layers): [layer-name] - [description]

[Optional detailed explanation of changes]

Examples:
docs(layers): business-logic - add tournament scheduling example
docs(layers): api-integration - update token refresh pattern
docs(layers): troubleshooting - add common build issues
```

---

## 📞 Quick Links

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Clean Architecture Guide](https://codewithandrea.com/articles/flutter-clean-architecture-tdd/)
- [BLoC Pattern](https://bloclibrary.dev/)

---

**Last Updated**: 2026-05-30 (rev 6 — Match Entry flow: lên lịch trận đấu)  
**Maintained By**: Team  
**Version**: 2.0.0

### Changelog
- **v2.0.0** (2026-05-21): Added Layer 10 Git Workflow - complete guide for branch strategy, commit conventions, PRs, code review, releases, and git operations
- **v1.0.2** (2026-05-21): Added API call convention section to Layer 2 Convention - all API calls must go through network layer, with detailed architecture pattern and implementation examples
- **v1.0.1** (2026-05-21): Added error & notification handling section to Layer 2 Convention - document engine_dialog usage for all error/notification scenarios
