# Badminton Championship - Project Structure

## Architecture Overview
Dự án sử dụng **Clean Architecture** với cấu trúc monorepo, tách biệt rõ ràng giữa Mobile App, Backend, và Shared Packages.

## Directory Structure

```
badminton-championship/
├── clients/                        # Client Applications (Mobile, Web, Desktop)
│   ├── mobile_app/                 # Flutter Mobile Application
│   │   ├── lib/
│   │   │   ├── main.dart           # Entry point
│   │   │   ├── config/             # App configuration, routes, themes
│   │   │   ├── features/           # Feature modules (Clean Architecture)
│   │   │   │   ├── home/
│   │   │   │   ├── tournament/
│   │   │   │   ├── player/
│   │   │   │   ├── match/
│   │   │   │   └── schedule/
│   │   │   ├── core/               # Core utilities
│   │   │   │   ├── constants/
│   │   │   │   ├── extensions/
│   │   │   │   ├── utils/
│   │   │   │   └── theme/
│   │   │   └── shared/             # Shared widgets & helpers
│   │   ├── test/                   # Unit & Widget tests
│   │   ├── pubspec.yaml
│   │   └── README.md
│   ├── web/                        # Flutter Web Application (Planned)
│   └── desktop/                    # Flutter Desktop Application (Planned)
│
├── backend/                        # Dart Backend (Server)
│   ├── lib/
│   │   ├── main.dart              # Server entry point
│   │   ├── config/                # Server configuration
│   │   ├── features/              # Feature modules
│   │   │   ├── auth/
│   │   │   ├── tournament/
│   │   │   ├── player/
│   │   │   └── match/
│   │   ├── core/                  # Core utilities
│   │   │   ├── database/
│   │   │   ├── middleware/
│   │   │   ├── exceptions/
│   │   │   └── validators/
│   │   └── models/                # Data models
│   ├── test/                      # Server tests
│   ├── pubspec.yaml
│   └── README.md
│
├── packages/                       # Shared Packages (Monorepo)
│   ├── shared_models/             # Shared Data Models
│   │   ├── lib/
│   │   │   ├── models/
│   │   │   │   ├── tournament_model.dart
│   │   │   │   ├── player_model.dart
│   │   │   │   └── match_model.dart
│   │   │   └── enums/
│   │   └── pubspec.yaml
│   │
│   └── shared_core/               # Shared Core Utils
│       ├── lib/
│       │   ├── constants/
│       │   ├── extensions/
│       │   ├── helpers/
│       │   ├── validators/
│       │   └── logger/
│       └── pubspec.yaml
│
├── pubspec.lock                    # Workspace lock file
├── README.md                       # Project documentation
└── structure.md                    # This file
```

## Layer Architecture for Each Feature

### Feature Layer (trong mỗi feature)
```
feature_name/
├── data/
│   ├── datasources/
│   │   ├── local_data_source.dart
│   │   └── remote_data_source.dart
│   ├── models/
│   │   └── model.dart
│   └── repositories/
│       └── repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   └── entity.dart
│   ├── repositories/
│   │   └── repository.dart
│   └── usecases/
│       └── usecase.dart
│
└── presentation/
    ├── bloc/ (hoặc provider/)
    ├── pages/
    └── widgets/
```

## Technology Stack

### Mobile (clients/mobile_app)
- **Framework**: Flutter
- **State Management**: Bloc/GetX/Riverpod (tùy chọn)
- **Networking**: Dio
- **Database**: SQLite / Hive
- **Testing**: flutter_test, mockito

### Backend (backend)
- **Framework**: Shelf / Dart Frog
- **Database**: PostgreSQL / MongoDB
- **ORM**: Drift / Serverpod
- **Authentication**: JWT
- **Testing**: test, mockito

### Shared Packages
- **Models**: Data transfer objects & entities
- **Core**: Constants, utilities, validators

## Development Guidelines

### Folder Naming
- `lib/` - Source code
- `test/` - Unit & Widget tests
- `integration_test/` - Integration tests

### Dart File Naming
- Classes: `PascalCase` (e.g., `PlayerModel`)
- Files: `snake_case` (e.g., `player_model.dart`)
- Enums: `PascalCase` (e.g., `TournamentStatus`)

### Imports
```dart
// 1. Dart imports
import 'dart:async';

// 2. Flutter imports
import 'package:flutter/material.dart';

// 3. Package imports
import 'package:provider/provider.dart';

// 4. Relative imports
import '../data/models/model.dart';
```

## Getting Started

### Setup Workspace
```bash
# Clone repo
git clone <repo-url>
cd badminton-championship

# Setup Flutter app
cd clients/mobile_app
flutter pub get
flutter run

# Setup backend
cd ../../backend
dart pub get
dart run bin/server.dart
```

### Create New Feature
```bash
# Mobile app
cd clients/mobile_app
# Sử dụng mason hoặc tạo folder theo cấu trúc trên

# Backend
cd backend
# Tạo folder trong lib/features/feature_name
```

## References
- [Clean Architecture](https://resocoder.com/flutter-clean-architecture)
- [Dart Best Practices](https://dart.dev/guides/language/effective-dart)
- [Flutter Project Structure](https://codewithandrea.com/articles/flutter-project-structure/)
