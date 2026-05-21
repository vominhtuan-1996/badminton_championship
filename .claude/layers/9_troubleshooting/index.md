# Layer 9: Troubleshooting - Debug, Common Issues & Solutions

## 🐛 Common Flutter Issues

### 1. Build Issues

#### Issue: "CocoaPods could not find compatible versions"
```bash
# Solution 1: Update CocoaPods
cd ios
rm Podfile.lock
rm -rf Pods
pod install
cd ..

# Solution 2: Update Flutter & dependencies
flutter clean
flutter pub get
flutter pub upgrade

# Solution 3: Clear build cache
flutter clean
rm -rf build/
rm -rf .dart_tool/
flutter pub get
```

#### Issue: "JAVA_HOME not set"
```bash
# Check Java installation
java -version
which java

# Set JAVA_HOME (macOS)
export JAVA_HOME=$(/usr/libexec/java_home)

# Set JAVA_HOME (Linux)
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64

# Add to ~/.zshrc or ~/.bashrc for permanent fix
echo 'export JAVA_HOME=$(/usr/libexec/java_home)' >> ~/.zshrc
source ~/.zshrc
```

#### Issue: "Gradle: Unable to locate Android SDK"
```bash
# Check Android SDK location
flutter doctor -v

# Set Android SDK path
export ANDROID_SDK_ROOT=/path/to/android/sdk
export ANDROID_HOME=/path/to/android/sdk

# Or in Android Studio
# Preferences → Languages & Frameworks → Android SDK
```

#### Issue: "Target of URI doesn't exist"
```bash
# Solution 1: Clean and rebuild
flutter clean
flutter pub get
flutter run

# Solution 2: Fix broken imports
# Check pubspec.yaml for invalid paths
# Verify all relative imports are correct

# Solution 3: Rebuild generated files
dart run build_runner build --delete-conflicting-outputs
```

---

### 2. Network & API Issues

#### Issue: "Failed to connect to API - Connection refused"
```dart
// Check API endpoint
const String baseUrl = 'http://localhost:8080'; // Development
const String baseUrl = 'https://api.production.com'; // Production

// Solution 1: Verify API is running
curl http://localhost:8080/health

// Solution 2: Check network connectivity
import 'package:connectivity_plus/connectivity_plus.dart';

final connectivity = Connectivity();
final result = await connectivity.checkConnectivity();
if (result == ConnectivityResult.none) {
  // No internet
}

// Solution 3: Increase timeout
BaseOptions(
  connectTimeout: const Duration(seconds: 60),
  receiveTimeout: const Duration(seconds: 60),
)
```

#### Issue: "SSL Certificate Error"
```dart
// Solution 1: For development only (NOT PRODUCTION)
class _HttpClientOverride extends HttpClient {
  @override
  SecurityContext get badCertificateCallback {
    return (X509Certificate cert, String host, int port) {
      // Return true to allow bad certificate (ONLY for testing!)
      return kDebugMode; // true in debug, false in production
    };
  }
}

// Solution 2: Use certificate pinning
// See Layer 7: Security for implementation

// Solution 3: Check certificate validity
openssl s_client -connect api.example.com:443
```

#### Issue: "JSON parsing error"
```dart
// Solution: Verify API response format
void debugJsonResponse(dynamic json) {
  print('Raw response: $json');
  print('Type: ${json.runtimeType}');
  
  if (json is Map) {
    json.forEach((key, value) {
      print('Key: $key, Value: $value, Type: ${value.runtimeType}');
    });
  }
}

// Usage in datasource
try {
  final json = response.data as Map<String, dynamic>;
  debugJsonResponse(json);
  return LoginResponseModel.fromJson(json);
} catch (e) {
  print('Error parsing JSON: $e');
  rethrow;
}
```

---

### 3. State Management Issues

#### Issue: "BLoC not providing state"
```dart
// Problem: Missing BlocProvider
// Solution: Verify BlocProvider is wrapping the page

// ❌ WRONG
MaterialApp(
  home: const LoginPage(), // No BlocProvider!
)

// ✅ CORRECT
MaterialApp(
  home: BlocProvider(
    create: (context) => LoginCubit(getIt<LoginUsecase>()),
    child: const LoginPage(),
  ),
)

// ✅ BETTER: Use MultiBlocProvider in main
MultiBlocProvider(
  providers: [
    BlocProvider(
      create: (context) => LoginCubit(getIt<LoginUsecase>()),
    ),
  ],
  child: MaterialApp(
    home: const LoginPage(),
  ),
)
```

#### Issue: "Build method called multiple times unnecessarily"
```dart
// Problem: State not using Equatable
// Solution: Ensure all states extend Equatable and implement props

class LoginSuccess extends LoginState {
  final UserEntity user;
  const LoginSuccess(this.user);

  @override
  List<Object?> get props => [user]; // Important!
}

// Without props, every emission rebuilds even if state is same
```

#### Issue: "Context dead - cannot use after widget disposed"
```dart
// Problem: Using context in async operations after widget disposed
// Solution 1: Check if mounted before using context
if (mounted) {
  context.push('/home');
}

// Solution 2: Use BlocListener instead of direct context operations
BlocListener<LoginCubit, LoginState>(
  listener: (context, state) {
    if (state is LoginSuccess) {
      context.push('/home'); // Listener only called if widget mounted
    }
  },
  child: const LoginForm(),
)

// Solution 3: Cancel async operations in dispose
Future? _loginFuture;

@override
void dispose() {
  _loginFuture?.ignore(); // Cancel if not complete
  super.dispose();
}
```

---

### 4. UI Rendering Issues

#### Issue: "Overflow error - pixel overflowed"
```dart
// ❌ WRONG
Row(
  children: [
    Expanded(child: SomeWidget()),
    SomeOtherWidget(), // May overflow
  ],
)

// ✅ CORRECT
Row(
  children: [
    Expanded(child: SomeWidget()),
    Expanded(child: SomeOtherWidget()),
  ],
)

// ✅ OR Use SingleChildScrollView
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
    children: [...],
  ),
)
```

#### Issue: "Widget not updating when state changes"
```dart
// Problem: Using StatefulWidget instead of StreamBuilder/BlocBuilder
// Solution: Use BlocBuilder

// ❌ WRONG
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  // Manual setState required
}

// ✅ CORRECT
BlocBuilder<LoginCubit, LoginState>(
  builder: (context, state) {
    if (state is LoginLoading) {
      return const CircularProgressIndicator();
    }
    if (state is LoginSuccess) {
      return Text('Welcome ${state.user.email}');
    }
    return const SizedBox();
  },
)
```

#### Issue: "Infinite rebuild loop"
```dart
// Problem: Calling setState or emitting state in build
// Solution: Move logic out of build method

// ❌ WRONG
@override
Widget build(BuildContext context) {
  setState(() {}); // NEVER in build!
  return Container();
}

// ✅ CORRECT
@override
void initState() {
  super.initState();
  // Initialize once here
  context.read<LoginCubit>().login(email, password);
}

@override
Widget build(BuildContext context) {
  return BlocBuilder<LoginCubit, LoginState>(
    builder: (context, state) {
      // Just build based on state
      return Container();
    },
  );
}
```

---

### 5. Dependency Injection Issues

#### Issue: "Failed to resolve dependency"
```dart
// Problem: Service not registered in GetIt
// Solution: Ensure all dependencies are registered before use

void setupDependencies() {
  final getIt = GetIt.instance;

  // Order matters - register dependencies first
  getIt.registerSingleton<DioClient>(DioClient());
  getIt.registerSingleton<AuthRemoteDatasource>(
    AuthRemoteDatasource(getIt<DioClient>()),
  );
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      remoteDatasource: getIt<AuthRemoteDatasource>(),
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );
  getIt.registerSingleton<LoginUsecase>(
    LoginUsecase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<LoginCubit>(
    () => LoginCubit(getIt<LoginUsecase>()),
  );
}

// Verify dependencies
void verifyDependencies() {
  try {
    GetIt.instance<LoginCubit>();
    print('✅ All dependencies resolved');
  } catch (e) {
    print('❌ Dependency error: $e');
  }
}
```

---

## 🔧 Debugging Tools

### Flutter DevTools

```bash
# Start DevTools
flutter pub global activate devtools
flutter pub global run devtools

# Or integrated in IDE
# VS Code: Debug → Open DevTools
# Android Studio: Tools → Dart → Open DevTools

# Features
# - Inspect widget tree
# - View state changes
# - Profile performance
# - View logs
# - Memory profiler
```

### Logging & Debugging

```dart
// Add logging package to pubspec.yaml
dependencies:
  logger: ^1.4.0

// Usage
import 'package:logger/logger.dart';

final logger = Logger();

logger.d('Debug message');
logger.i('Info message');
logger.w('Warning message');
logger.e('Error message', error: exception, stackTrace: stackTrace);
```

### Network Debugging

```dart
// Add interceptor for logging
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('📤 REQUEST: ${options.method} ${options.path}');
    print('Headers: ${options.headers}');
    print('Body: ${options.data}');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('📥 RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
    print('Body: ${response.data}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('❌ ERROR: ${err.message}');
    print('Status: ${err.response?.statusCode}');
    print('Body: ${err.response?.data}');
    super.onError(err, handler);
  }
}

// Add to DioClient
_dio.interceptors.add(_LoggingInterceptor());
```

---

## 🎯 Debugging Checklist

### When App Crashes
- [ ] ✅ Check crash logs: `flutter logs`
- [ ] ✅ Check console output in IDE
- [ ] ✅ Look for red/yellow underlines in code
- [ ] ✅ Run analyzer: `flutter analyze`
- [ ] ✅ Check device logs: `adb logcat` (Android)
- [ ] ✅ Check Xcode console (iOS)

### When Features Don't Work
- [ ] ✅ Verify API endpoint is running
- [ ] ✅ Check network connectivity
- [ ] ✅ Verify BLoC provider is set up
- [ ] ✅ Add logging to trace execution
- [ ] ✅ Check state transitions in DevTools
- [ ] ✅ Test API directly with Postman/curl

### When UI Doesn't Look Right
- [ ] ✅ Use DevTools to inspect widget tree
- [ ] ✅ Check for overflow errors
- [ ] ✅ Verify fonts are loaded
- [ ] ✅ Check theme colors
- [ ] ✅ Test on multiple screen sizes
- [ ] ✅ Check for layout issues on different orientations

---

## 📞 Getting Help

### Resources
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [BLoC Library](https://bloclibrary.dev/)
- [Pub.dev Packages](https://pub.dev)

### Community
- Stack Overflow: tag:flutter
- Reddit: r/FlutterDev
- Flutter Discord
- GitHub Issues

### Reporting Bugs
```bash
# Create detailed bug report
flutter doctor -v          # System info
flutter analyze             # Code analysis
flutter test               # Run tests
flutter logs              # Capture logs

# Share:
# 1. Minimal reproduction code
# 2. Error messages & stack traces
# 3. Flutter doctor output
# 4. Expected vs actual behavior
```

---

## 🎯 Troubleshooting Workflow

1. **Identify the problem**
   - Read error message carefully
   - Check logs and stack trace
   - Narrow down reproducible steps

2. **Isolate the issue**
   - Is it in code, dependencies, or configuration?
   - Does it happen in debug or release?
   - Does it happen on all devices or specific ones?

3. **Search for solutions**
   - Google the error message
   - Check Flutter documentation
   - Search GitHub issues
   - Ask in community forums

4. **Test the fix**
   - Apply solution
   - Test thoroughly
   - Verify it doesn't break other features

5. **Prevent future issues**
   - Add tests to prevent regression
   - Document the solution
   - Update code comments if needed

---

## ✅ Quick Reference

| Problem | Solution |
|---------|----------|
| Build fails | `flutter clean && flutter pub get` |
| Widget not updating | Use `BlocBuilder` instead of `StatefulWidget` |
| Dependency error | Verify all services registered in GetIt |
| API not connecting | Check endpoint URL, API running, network |
| Overflow error | Use `Expanded`, `Flexible`, or `SingleChildScrollView` |
| State not changing | Ensure states extend `Equatable` with `props` |
| Memory leak | Dispose streams/subscriptions in `dispose()` |
| Slow performance | Profile with DevTools, check build methods |
| JSON parse error | Log raw response, verify structure |
| Token expired | Implement token refresh in interceptor |

---

**End of 9-Layer Documentation System**

All layers complete! Start from [Layer 1: Structure](../1_structure/index.md) and work through sequentially for comprehensive understanding of the project.
