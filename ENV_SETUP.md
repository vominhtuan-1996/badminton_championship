# Environment Configuration Guide

Dự án Badminton Championship hỗ trợ 3 flavor (development, staging, production) với environment variables tập trung.

## 📁 File Structure

```
badminton-championship/
├── .env                    # Current environment (gitignored)
├── .env.example           # Template for new developers
├── .env.development       # Development environment config
├── .env.staging          # Staging environment config
├── .env.production       # Production environment config
│
├── clients/mobile_app/
│   └── lib/core/config/flavor_config.dart  # Flutter flavor config
│
└── backend/
    ├── bin/server.dart                      # Loads .env
    └── lib/core/config/env_config.dart      # Environment loader
```

## 🚀 Quick Start

### For Local Development

1. **Copy template file:**
   ```bash
   cp .env.example .env
   ```

2. **Update with your values:**
   ```bash
   # .env
   ENVIRONMENT=development
   BACKEND_API_URL=http://localhost:8080
   SUPABASE_URL=https://your-dev-project.supabase.co
   SUPABASE_ANON_KEY=your-dev-anon-key
   SUPABASE_SERVICE_KEY=your-dev-service-key
   ```

3. **Run Flutter app:**
   ```bash
   cd clients/mobile_app
   flutter run --flavor development
   ```

4. **Run backend:**
   ```bash
   cd backend
   dart_frog dev
   ```

### For Staging Environment

1. **Use .env.staging:**
   ```bash
   cp .env.staging .env
   ```

2. **Update credentials for staging Supabase project**

3. **Build Flutter app for staging:**
   ```bash
   flutter build apk --flavor staging
   ```

### For Production Environment

1. **Use .env.production:**
   ```bash
   cp .env.production .env
   ```

2. **Update credentials for production Supabase project**

3. **Build Flutter app for production:**
   ```bash
   flutter build apk --flavor production
   ```

## 📝 Environment Variables Reference

### Global Variables (All Environments)

| Variable | Required | Description |
|----------|----------|-------------|
| `ENVIRONMENT` | Yes | `development` \| `staging` \| `production` |
| `BACKEND_API_URL` | Yes | Backend server URL |
| `BACKEND_API_TIMEOUT` | Yes | HTTP request timeout in seconds |
| `SUPABASE_URL` | Yes | Supabase project URL |
| `SUPABASE_ANON_KEY` | Yes | Public authentication key |
| `SUPABASE_SERVICE_KEY` | Yes | Service role key (backend only) |

### Mobile App Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `APP_NAME` | Badminton Championship | App display name |
| `APP_VERSION` | 1.0.0+1 | Version number |
| `ENABLE_DEBUG_LOGGING` | false | Enable debug logs |
| `ENABLE_ANALYTICS` | true | Enable analytics tracking |

### Feature Flags

```
FEATURE_TOURNAMENTS=true   # Enable tournaments feature
FEATURE_PLAYERS=true       # Enable players management
FEATURE_MATCHES=true       # Enable match scheduling
FEATURE_SCHEDULE=true      # Enable schedule view
```

## 🛠️ How It Works

### Flutter Mobile App

The app reads flavor configuration from `FlavorConfig` in `lib/core/config/flavor_config.dart`:

```dart
// lib/main.dart
void main() {
  FlavorConfig.setup(Flavor.development);  // Set flavor at startup
  runApp(const MyApp());
}

// Access config throughout app
FlavorConfig.appName           // "Badminton Championship Dev"
FlavorConfig.backendApiUrl     // "http://localhost:8080"
FlavorConfig.enableDebugLogging // true
FlavorConfig.isFeatureEnabled('tournaments')  // true
```

### Dart Backend

Backend loads environment from `.env` file at startup:

```dart
// bin/server.dart
void main() async {
  _loadEnvironment();  // Load .env into Platform.environment
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  // ...
}

// Access config
Platform.environment['SUPABASE_URL']
Platform.environment['ENVIRONMENT']
```

## 🔐 Security Best Practices

❌ **NEVER commit:**
- `.env` — Contains actual credentials
- `.env.local` — Personal overrides

✅ **DO commit:**
- `.env.example` — Template for new developers
- `.env.development` — Example dev config (use dummy values)
- `.env.staging` — Example staging config (use dummy values)
- `.env.production` — Example prod config (use dummy values)

✅ **IN PRODUCTION:**
- Use environment variable injection from deployment system (Docker, GitHub Actions, etc.)
- Never store credentials in code or version control
- Use secrets management (GitHub Secrets, AWS Secrets Manager, etc.)

## 📋 Switch Flavors During Development

### Change Flutter Build Flavor

```bash
# Development
flutter run --flavor development

# Staging
flutter run --flavor staging

# Production
flutter run --flavor production
```

### Change Backend Environment

Simply update `.env` file:
```bash
# Copy staging environment
cp .env.staging .env

# Restart backend
dart_frog dev
```

## 🔄 CI/CD Integration

### GitHub Actions Example

```yaml
jobs:
  build-dev:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup environment
        run: |
          echo "SUPABASE_URL=${{ secrets.DEV_SUPABASE_URL }}" >> .env
          echo "SUPABASE_ANON_KEY=${{ secrets.DEV_SUPABASE_ANON_KEY }}" >> .env
          echo "ENVIRONMENT=development" >> .env
      
      - name: Build APK
        run: flutter build apk --flavor development
```

## 📞 Troubleshooting

### "SUPABASE_URL is not set"

**Problem:** Environment variables not loaded correctly

**Solution:**
1. Verify `.env` file exists in project root
2. Check variable names match exactly (case-sensitive)
3. Restart development server/IDE

### Backend shows wrong environment

**Problem:** Backend still using old environment

**Solution:**
```bash
# Stop server
# Update .env file
# Restart server
dart_frog dev
```

### Feature flag not working

**Problem:** Feature flag always false/true regardless of config

**Solution:**
1. Check `FlavorConfig.featureFlags` contains the key
2. Verify `isFeatureEnabled('feature-name')` syntax
3. Rebuild app after changing config

## 📖 Related Documentation

- [Structure Layer](./.claude/layers/1_structure/index.md) — Project structure
- [Convention Layer](./.claude/layers/2_convention/index.md) — Code standards
- [Flow Layer](./.claude/layers/3_flow/index.md) — Data flow & configuration

---

**Last Updated:** 2026-05-21
**Maintained By:** TuanVm37
