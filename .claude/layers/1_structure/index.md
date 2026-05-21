# Layer 1: Structure - Cấu Trúc Dự Án

## 📁 Project Root Structure

```
badminton-championship/
├── clients/
│   └── mobile_app/                  # Flutter mobile application
│       ├── lib/
│       │   ├── core/                # Core layer (DI, Network, Constants)
│       │   ├── features/            # Feature modules
│       │   └── main.dart            # Entry point
│       ├── test/                    # Widget & unit tests
│       ├── android/                 # Android native code
│       ├── ios/                     # iOS native code
│       ├── macos/                   # macOS native code
│       ├── linux/                   # Linux native code
│       ├── windows/                 # Windows native code
│       ├── web/                     # Web version
│       ├── pubspec.yaml             # Flutter dependencies
│       └── analysis_options.yaml    # Lint rules
│
├── backend/                         # Dart backend server
│   ├── lib/
│   │   ├── models/                  # Data models
│   │   ├── routes/                  # API routes
│   │   ├── services/                # Business logic
│   │   └── main.dart
│   ├── test/
│   └── pubspec.yaml
│
├── packages/                        # Shared packages
│   ├── shared_models/              # Shared data models
│   │   ├── lib/
│   │   │   ├── src/
│   │   │   │   ├── models/
│   │   │   │   └── entities/
│   │   │   └── shared_models.dart
│   │   └── pubspec.yaml
│   │
│   └── shared_core/                # Shared utilities
│       ├── lib/
│       │   ├── src/
│       │   │   ├── utils/
│       │   │   ├── extensions/
│       │   │   ├── validators/
│       │   │   └── constants/
│       │   └── shared_core.dart
│       └── pubspec.yaml
│
├── scripts/                        # Utility scripts
│   ├── check_claude_token_usage.py
│   └── check-tokens.sh
│
├── .claude/                        # Claude Code configuration
│   ├── layers/                     # 9-Layer documentation
│   ├── commands/                   # Custom commands
│   ├── settings.json
│   └── COMMANDS.md
│
├── .env                            # Environment variables (not in git)
├── .env.example                    # Template for .env
├── .gitignore                      # Git ignore rules
├── .fvmrc                          # Flutter version management
├── .mcp.json                       # MCP server configuration
│
├── CLAUDE.md                       # Claude development guide (this file)
├── structure.md                    # Detailed structure documentation
├── SETUP_CLAUDE_API.md            # API setup guide
├── QUICK_START.md                 # Quick start guide
└── README.md                       # Project overview

```

---

## 🏗️ Feature Folder Structure (Clean Architecture)

### Template untuk mỗi feature:

```
lib/features/[feature_name]/
├── data/
│   ├── datasources/
│   │   ├── [feature]_local_data_source.dart
│   │   └── [feature]_remote_data_source.dart
│   ├── models/
│   │   └── [feature]_model.dart
│   └── repositories/
│       └── [feature]_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   └── [feature]_entity.dart
│   ├── repositories/
│   │   └── [feature]_repository.dart          # Abstract
│   └── usecases/
│       ├── [use_case]_usecase.dart
│       └── [another_use_case]_usecase.dart
│
└── presentation/
    ├── bloc/  or  cubit/
    │   ├── [feature]_bloc.dart
    │   ├── [feature]_event.dart
    │   └── [feature]_state.dart
    │
    │   or (Cubit)
    │   ├── [feature]_cubit.dart
    │   └── [feature]_state.dart
    │
    ├── pages/
    │   ├── [feature]_page.dart
    │   └── [feature]_detail_page.dart
    │
    └── widgets/
        ├── [feature]_card.dart
        ├── [feature]_form.dart
        └── [custom_widget].dart

```

---

## 🎯 Example: Auth Feature

```
lib/features/auth/
├── data/
│   ├── datasources/
│   │   └── auth_remote_datasource.dart
│   ├── models/
│   │   ├── login_request_model.dart
│   │   ├── login_response_model.dart
│   │   └── user_model.dart
│   └── repositories/
│       └── auth_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   └── user_entity.dart
│   ├── repositories/
│   │   └── auth_repository.dart
│   └── usecases/
│       ├── login_usecase.dart
│       ├── logout_usecase.dart
│       └── get_current_user_usecase.dart
│
└── presentation/
    ├── cubit/
    │   ├── login_cubit.dart
    │   └── login_state.dart
    │
    ├── pages/
    │   └── login_page.dart
    │
    └── widgets/
        └── login_form.dart

```

---

## 📂 Core Layer Structure

```
lib/core/
├── constants/
│   ├── app_constants.dart          # App-wide constants
│   ├── endpoints.dart              # API endpoints
│   ├── colors.dart                 # Color palette
│   └── strings.dart                # UI strings
│
├── di/
│   └── injection_container.dart    # GetIt dependency injection
│
├── network/
│   └── dio_client.dart             # Dio HTTP client
│
├── theme/
│   ├── app_theme.dart              # Light theme
│   └── dark_theme.dart             # Dark theme (optional)
│
├── error/
│   ├── exceptions.dart             # Custom exceptions
│   └── failures.dart               # Failure objects
│
├── utils/
│   ├── app_utils.dart
│   └── logger.dart
│
└── extensions/
    ├── context_extensions.dart
    ├── string_extensions.dart
    └── widget_extensions.dart

```

---

## 📊 Dependencies Organization

### pubspec.yaml - Grouping:

```yaml
dependencies:
  # Flutter & Dart
  flutter:
    sdk: flutter
  
  # State Management
  flutter_bloc: ^9.1.1
  
  # Networking
  dio: ^5.8.0+1
  
  # Dependency Injection
  get_it: ^8.0.3
  
  # Utilities
  equatable: ^2.0.7
  
  # Storage
  flutter_secure_storage: ^9.2.4
  
  # Routing
  go_router: ^14.8.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  bloc_test: ^9.1.0
  mocktail: ^1.4.0

```

---

## ✅ File Naming Conventions

- **Dart files**: `snake_case.dart`
- **Classes**: `PascalCase`
- **Functions/Variables**: `camelCase`
- **Constants**: `camelCase`

**Examples:**
- ✅ `user_model.dart` containing class `UserModel`
- ✅ `login_page.dart` containing class `LoginPage`
- ✅ `api_endpoints.dart` with constant `apiBaseUrl`

---

## 🔄 Layer Dependencies

```
Presentation Layer (UI)
        ↓ (depends on)
BLoC/Cubit Layer (State Management)
        ↓ (depends on)
Domain Layer (Entities, Repositories, UseCases)
        ↓ (depends on)
Data Layer (Models, DataSources, Repositories Implementation)
        ↓ (depends on)
Core Layer (DI, Network, Constants)

```

⚠️ **Rule**: Lower layers should NOT depend on higher layers!

---

## 📚 Key Points

- ✅ Each feature is independent and self-contained
- ✅ Core layer provides shared utilities
- ✅ Clean Architecture maintains separation of concerns
- ✅ Easy to test individual layers
- ✅ Scalable for adding new features

**Next**: Read [Layer 2: Convention](../2_convention/index.md)
