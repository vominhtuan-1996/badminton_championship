# Layer 8: Deployment - Build, Release & CI/CD

## 🏗️ Build Configuration

### Android Build Setup

```gradle
// android/app/build.gradle
android {
    compileSdkVersion 34

    defaultConfig {
        applicationId "com.badminton.championship"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
        
        // Build variants
        buildTypes {
            debug {
                debuggable true
                minifyEnabled false
            }
            release {
                debuggable false
                minifyEnabled true
                shrinkResources true
                
                // ProGuard configuration
                proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
                
                // Signing configuration
                signingConfig signingConfigs.release
            }
        }
    }

    // Signing configuration for release builds
    signingConfigs {
        release {
            storeFile file(System.getenv("KEYSTORE_PATH") ?: "keystore.jks")
            storePassword System.getenv("KEYSTORE_PASSWORD")
            keyAlias System.getenv("KEY_ALIAS")
            keyPassword System.getenv("KEY_PASSWORD")
        }
    }
}
```

### iOS Build Setup

```yaml
# ios/Podfile
platform :ios, '12.0'

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'FLUTTER_ROOT=\$(SRCROOT)/Flutter',
        'FLUTTER_APPLICATION_PATH=\$(SRCROOT)/..',
        'FLUTTER_TARGET=lib%/main.dart',
        'FLUTTER_BUILD_DIR=build',
        'SYMROOT=\${SOURCE_ROOT}/../build/ios',
        'FLUTTER_BUILD_NAME=1.0.0',
        'FLUTTER_BUILD_NUMBER=1',
      ]
    end
  end
end
```

---

## 📦 Build Commands

### Android APK Build

```bash
# Debug APK (for testing)
flutter build apk --debug

# Release APK (for production)
flutter build apk --release

# Split APK by architecture (smaller size)
flutter build apk --release --split-per-abi

# Output location
# build/app/outputs/flutter-apk/app-release.apk
```

### iOS Build

```bash
# Debug IPA
flutter build ios --debug

# Release IPA
flutter build ios --release

# Archive for App Store
cd ios
xcodebuild -workspace Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -derivedDataPath build \
  -archivePath build/Runner.xcarchive \
  archive

# Output location
# build/Runner.xcarchive
```

### Web Build

```bash
# Build web version
flutter build web --release

# Output location
# build/web/
```

---

## 🚀 Release Process

### Version Management

```yaml
# pubspec.yaml
version: 1.0.0+1

# Format: major.minor.patch+buildNumber
# Example: 2.3.5+42
#   - 2 = Major version (breaking changes)
#   - 3 = Minor version (new features)
#   - 5 = Patch version (bug fixes)
#   - 42 = Build number (iOS), versionCode (Android)
```

### Release Checklist

```markdown
## Before Release

- [ ] Update version in pubspec.yaml
- [ ] Update CHANGELOG.md
- [ ] Run `flutter test` - all tests pass
- [ ] Run `flutter analyze` - no warnings
- [ ] Test on real device
- [ ] Test all features thoroughly
- [ ] Check app size
- [ ] Verify Firebase/Analytics integration
- [ ] Update app icons and splash screens
- [ ] Verify signing certificates

## Android Release

- [ ] Generate signed APK or AAB
- [ ] Test signed APK on device
- [ ] Upload to Google Play Console
- [ ] Fill in release notes
- [ ] Set rollout percentage (gradual)
- [ ] Monitor crash reports

## iOS Release

- [ ] Archive with release configuration
- [ ] Validate archive
- [ ] Upload to App Store Connect
- [ ] Fill in app description & release notes
- [ ] Add screenshots
- [ ] Select appropriate category
- [ ] Submit for review

## Post-Release

- [ ] Monitor crash reports
- [ ] Monitor user feedback
- [ ] Monitor metrics (DAU, retention)
- [ ] Create hotfix branch if needed
```

---

## 🔄 CI/CD Pipeline (GitHub Actions)

### Example CI/CD Workflow

```yaml
# .github/workflows/flutter_ci.yml
name: Flutter CI/CD

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v2
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.32.8'
      
      - name: Get dependencies
        run: flutter pub get
      
      - name: Run tests
        run: flutter test --coverage
      
      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v2
        with:
          files: ./coverage/lcov.info

  analyze:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v2
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.32.8'
      
      - name: Get dependencies
        run: flutter pub get
      
      - name: Analyze code
        run: flutter analyze

  build_android:
    needs: [test, analyze]
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v2
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.32.8'
      
      - name: Get dependencies
        run: flutter pub get
      
      - name: Build APK
        run: flutter build apk --release
      
      - name: Upload APK to artifacts
        uses: actions/upload-artifact@v2
        with:
          name: app-release.apk
          path: build/app/outputs/flutter-apk/app-release.apk

  build_ios:
    needs: [test, analyze]
    runs-on: macos-latest
    
    steps:
      - uses: actions/checkout@v2
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.32.8'
      
      - name: Get dependencies
        run: flutter pub get
      
      - name: Build iOS
        run: flutter build ios --release --no-codesign
      
      - name: Upload to TestFlight
        uses: apple-actions/upload-testflight-build@v1
        with:
          app-type: ios
          app-path: build/ios/ipa/badminton_championship.ipa

  deploy_web:
    needs: [test, analyze]
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v2
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.32.8'
      
      - name: Get dependencies
        run: flutter pub get
      
      - name: Build web
        run: flutter build web --release
      
      - name: Deploy to Firebase Hosting
        uses: FirebaseExtended/action-hosting-deploy@v0
        with:
          repoToken: '${{ secrets.GITHUB_TOKEN }}'
          firebaseServiceAccount: '${{ secrets.FIREBASE_SERVICE_ACCOUNT }}'
          channelId: live
          projectId: badminton-championship
```

---

## 🐛 Monitoring & Analytics

### Firebase Setup (Optional)

```dart
// main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Set up crash reporting
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  
  runApp(const MyApp());
}
```

### Logging Setup

```dart
// Log important events
void logEvent(String name, Map<String, dynamic> parameters) {
  if (kDebugMode) {
    print('Event: $name, Parameters: $parameters');
  }
  // Send to Firebase Analytics if available
  // analytics.logEvent(name: name, parameters: parameters);
}

// Usage
logEvent('user_login', {'email': user.email, 'timestamp': DateTime.now()});
```

---

## 📊 Performance Optimization

### APK Size Reduction

```bash
# Check APK size breakdown
flutter build apk --release --analyze-size

# Output shows which packages contribute to size
# Use this to identify large dependencies
```

### Code Obfuscation

```bash
# Build with obfuscation enabled
flutter build apk --release --obfuscate --split-debug-info=build/symbols

# Symbols file helps with debugging crashes
# Store securely for production
```

---

## 🔐 Release Environment Variables

```bash
# Set environment variables before building

# For signing Android
export KEYSTORE_PATH="/path/to/keystore.jks"
export KEYSTORE_PASSWORD="keystore_password"
export KEY_ALIAS="key_alias"
export KEY_PASSWORD="key_password"

# For API endpoints
export API_BASE_URL="https://api.production.com"
export ENVIRONMENT="production"

# Build command
flutter build apk --release
```

---

## 🎯 Pre-Release Checklist

### Testing
- [ ] ✅ All unit tests pass
- [ ] ✅ All widget tests pass
- [ ] ✅ Manual testing on real devices
- [ ] ✅ Test on different screen sizes
- [ ] ✅ Test on different Android/iOS versions
- [ ] ✅ Test all critical user flows

### Code Quality
- [ ] ✅ No analysis warnings
- [ ] ✅ Code coverage > 80%
- [ ] ✅ No hardcoded secrets
- [ ] ✅ Proper error handling
- [ ] ✅ Logging implemented
- [ ] ✅ Code reviewed

### Configuration
- [ ] ✅ Version updated
- [ ] ✅ CHANGELOG updated
- [ ] ✅ Build configurations correct
- [ ] ✅ API endpoints configured
- [ ] ✅ Firebase/Analytics enabled
- [ ] ✅ Crash reporting enabled

### Submission
- [ ] ✅ App icons updated
- [ ] ✅ Splash screens updated
- [ ] ✅ Screenshots prepared
- [ ] ✅ App description updated
- [ ] ✅ Release notes prepared
- [ ] ✅ Privacy policy linked

---

## 🔄 Rollback Plan

If production release has critical bugs:

```bash
# 1. Create hotfix branch from production tag
git checkout -b hotfix/v1.0.1 v1.0.0

# 2. Fix the bug
# ... make fixes ...

# 3. Test thoroughly
flutter test
flutter build apk --release

# 4. Tag and push
git tag v1.0.1
git push origin hotfix/v1.0.1 --tags

# 5. Merge back to main and develop
git checkout main
git merge hotfix/v1.0.1
git checkout develop
git merge hotfix/v1.0.1

# 6. Publish hotfix release
# Upload APK/IPA to app stores
```

---

## 🎯 Deployment Best Practices

- ✅ **Automate everything** - Use CI/CD pipelines
- ✅ **Test before release** - Comprehensive testing
- ✅ **Version management** - Follow semantic versioning
- ✅ **Gradual rollout** - Don't release to 100% at once
- ✅ **Monitor metrics** - Watch for crashes/issues
- ✅ **Document changes** - Keep CHANGELOG updated
- ✅ **Backup & recovery** - Plan for rollbacks
- ✅ **Environment separation** - Dev/Staging/Production
- ✅ **Secure secrets** - Use environment variables
- ✅ **Release notes** - Clear user-facing descriptions

**Next**: Read [Layer 9: Troubleshooting](../9_troubleshooting/index.md)
