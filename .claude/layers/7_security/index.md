# Layer 7: Security - Authentication, Encryption & Best Practices

## 🔐 Authentication Flow

### Token-Based Authentication (JWT)

```
1. User sends email + password
        ↓
2. Server validates & returns JWT token
        ↓
3. Client stores token securely
        ↓
4. Client includes token in Authorization header for requests
        ↓
5. Server validates token & responds
        ↓
6. If token expired, refresh token (offline token)
        ↓
7. Get new access token
        ↓
8. Continue normal flow
```

### JWT Token Structure

```
Header.Payload.Signature

Example:
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.
eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.
SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c

Parts:
- Header: Algorithm (HS256), Type (JWT)
- Payload: Claims (user ID, email, permissions, expiry)
- Signature: Signed with secret key
```

---

## 💾 Secure Token Storage

### FlutterSecureStorage Usage

```dart
// core/services/token_service.dart
class TokenService {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenExpiryKey = 'token_expiry';

  final FlutterSecureStorage _secureStorage;

  TokenService(this._secureStorage);

  /// Save access token securely
  Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(
      key: _tokenKey,
      value: token,
    );
  }

  /// Save refresh token securely
  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(
      key: _refreshTokenKey,
      value: token,
    );
  }

  /// Save token expiry time
  Future<void> saveTokenExpiry(DateTime expiryTime) async {
    await _secureStorage.write(
      key: _tokenExpiryKey,
      value: expiryTime.toIso8601String(),
    );
  }

  /// Retrieve access token
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  /// Retrieve refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  /// Check if token is expired
  Future<bool> isTokenExpired() async {
    final expiryStr = await _secureStorage.read(key: _tokenExpiryKey);
    if (expiryStr == null) return true;

    try {
      final expiry = DateTime.parse(expiryStr);
      return DateTime.now().isAfter(expiry);
    } catch (e) {
      return true;
    }
  }

  /// Clear all tokens (on logout)
  Future<void> clearAllTokens() async {
    await Future.wait([
      _secureStorage.delete(key: _tokenKey),
      _secureStorage.delete(key: _refreshTokenKey),
      _secureStorage.delete(key: _tokenExpiryKey),
    ]);
  }

  /// Get token refresh countdown
  Future<int?> getTokenExpiryCountdown() async {
    final expiryStr = await _secureStorage.read(key: _tokenExpiryKey);
    if (expiryStr == null) return null;

    try {
      final expiry = DateTime.parse(expiryStr);
      return expiry.difference(DateTime.now()).inSeconds;
    } catch (e) {
      return null;
    }
  }
}
```

### NOT Secure ❌

```dart
// ❌ NEVER store tokens in plain SharedPreferences
SharedPreferences.getInstance().then((prefs) {
  prefs.setString('auth_token', token); // Insecure!
});

// ❌ NEVER hardcode tokens
const String token = 'sk-ant-secret-token'; // Exposed!

// ❌ NEVER print tokens to logs
print('Token: $token'); // Security risk!

// ❌ NEVER send tokens in query parameters
final url = 'https://api.example.com?token=$token'; // Exposed in logs!
```

---

## 🔒 Authorization Interceptor

```dart
// core/network/authorization_interceptor.dart
class AuthorizationInterceptor extends Interceptor {
  final TokenService _tokenService;
  final AuthRepository _authRepository;

  AuthorizationInterceptor({
    required TokenService tokenService,
    required AuthRepository authRepository,
  })  : _tokenService = tokenService,
        _authRepository = authRepository;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokenService.getAccessToken();

    if (token != null) {
      // Add Authorization header with Bearer token
      options.headers['Authorization'] = 'Bearer $token';
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized (token expired)
    if (err.response?.statusCode == 401) {
      try {
        // Try to refresh token
        final refreshed = await _refreshToken();
        if (refreshed) {
          // Retry original request with new token
          return handler.resolve(await _retryRequest(err.requestOptions));
        }
      } catch (e) {
        // Refresh failed, logout user
        await _authRepository.logout();
      }
    }

    super.onError(err, handler);
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _tokenService.getRefreshToken();
      if (refreshToken == null) return false;

      // Make refresh request (without Authorization header to avoid recursion)
      final dio = Dio();
      final response = await dio.post(
        '${AppConstants.baseUrl}/api/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['token'] as String;
        final expiryStr = response.data['expires_at'] as String?;

        await _tokenService.saveAccessToken(newToken);
        if (expiryStr != null) {
          await _tokenService.saveTokenExpiry(DateTime.parse(expiryStr));
        }

        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<Response<dynamic>> _retryRequest(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );

    final token = await _tokenService.getAccessToken();
    if (token != null) {
      options.headers?['Authorization'] = 'Bearer $token';
    }

    return DioClient().instance.request(
      requestOptions.path,
      options: options,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
    );
  }
}
```

---

## 🛡️ Input Validation & Sanitization

### Email Validation

```dart
// core/validators/email_validator.dart
class EmailValidator {
  static const String pattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

  static bool isValid(String email) {
    return RegExp(pattern).hasMatch(email);
  }

  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!isValid(value)) {
      return 'Invalid email format';
    }
    return null; // Valid
  }
}
```

### Password Validation

```dart
// core/validators/password_validator.dart
class PasswordValidator {
  // Requirements for strong password
  static const int minLength = 8;
  static const bool requireUppercase = true;
  static const bool requireLowercase = true;
  static const bool requireNumbers = true;
  static const bool requireSpecialChars = true;

  static bool isValid(String password) {
    // At least 8 characters
    if (password.length < minLength) return false;

    // Contains uppercase letter
    if (requireUppercase && !password.contains(RegExp(r'[A-Z]'))) {
      return false;
    }

    // Contains lowercase letter
    if (requireLowercase && !password.contains(RegExp(r'[a-z]'))) {
      return false;
    }

    // Contains number
    if (requireNumbers && !password.contains(RegExp(r'\d'))) {
      return false;
    }

    // Contains special character
    if (requireSpecialChars &&
        !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return false;
    }

    return true;
  }

  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < minLength) {
      return 'Password must be at least $minLength characters';
    }

    if (requireUppercase && !value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain uppercase letter';
    }

    if (requireLowercase && !value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain lowercase letter';
    }

    if (requireNumbers && !value.contains(RegExp(r'\d'))) {
      return 'Password must contain number';
    }

    if (requireSpecialChars &&
        !value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain special character';
    }

    return null; // Valid
  }
}
```

---

## 🚨 Error Handling & Logging

### Secure Error Messages

```dart
// ❌ DON'T: Expose sensitive information
'User not found with email: user@example.com'
'Database connection failed: postgres://user:pass@localhost'
'API key: sk-ant-secret-key'

// ✅ DO: Generic error messages to user
'Invalid credentials'
'Network error occurred'
'Something went wrong. Please try again.'
```

### Logging Best Practices

```dart
// core/utils/logger.dart
class Logger {
  static final _logger = print;

  /// Log general info (safe)
  static void info(String message) {
    _logger('ℹ️ INFO: $message');
  }

  /// Log debug info (safe for development)
  static void debug(String message) {
    if (kDebugMode) {
      _logger('🐛 DEBUG: $message');
    }
  }

  /// Log errors (sanitize sensitive data)
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _logger('❌ ERROR: $message');
    if (error != null) {
      _logger('Details: ${_sanitizeError(error)}');
    }
    if (stackTrace != null && kDebugMode) {
      _logger('StackTrace: $stackTrace');
    }
  }

  /// Sanitize error messages
  static String _sanitizeError(Object error) {
    String message = error.toString();

    // Remove sensitive patterns
    message = message.replaceAll(
      RegExp(r'sk-ant-[a-zA-Z0-9]+'),
      '[REDACTED_API_KEY]',
    );
    message = message.replaceAll(
      RegExp(r'Bearer [a-zA-Z0-9._-]+'),
      'Bearer [REDACTED_TOKEN]',
    );
    message = message.replaceAll(
      RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b'),
      '[REDACTED_EMAIL]',
    );

    return message;
  }
}
```

---

## 🔑 API Key Management

### Environment Variables

```
# .env (NOT in git)
ANTHROPIC_API_KEY=sk-ant-xxxxx...
API_BASE_URL=https://api.production.com

# .env.example (IN git - for reference)
ANTHROPIC_API_KEY=sk-ant-your-key-here
API_BASE_URL=https://api.example.com
```

### Loading Environment Variables

```dart
// core/config/env_config.dart
class EnvConfig {
  static const String _envFilePath = '.env';

  static Future<void> load() async {
    try {
      final envFile = File(_envFilePath);
      if (!envFile.existsSync()) {
        throw Exception('.env file not found');
      }

      final lines = envFile.readAsLinesSync();
      for (final line in lines) {
        if (line.isEmpty || line.startsWith('#')) continue;

        final parts = line.split('=');
        if (parts.length == 2) {
          final key = parts[0].trim();
          final value = parts[1].trim();
          _env[key] = value;
        }
      }
    } catch (e) {
      Logger.error('Failed to load .env file: $e');
    }
  }

  static String? get(String key) => _env[key];
  
  static final Map<String, String> _env = {};
}

// Usage in main.dart
void main() async {
  await EnvConfig.load();
  runApp(const MyApp());
}
```

---

## ✅ Security Checklist

### Code Security
- [ ] ✅ No hardcoded secrets (API keys, tokens)
- [ ] ✅ Input validation for all user inputs
- [ ] ✅ Sanitize error messages
- [ ] ✅ Use HTTPS for all API calls
- [ ] ✅ Validate SSL certificates
- [ ] ✅ Implement certificate pinning for sensitive APIs

### Storage Security
- [ ] ✅ Use FlutterSecureStorage for tokens
- [ ] ✅ Do NOT store passwords
- [ ] ✅ Encrypt sensitive local data
- [ ] ✅ Clear data on logout
- [ ] ✅ Clear sensitive variables from memory

### Network Security
- [ ] ✅ Use HTTPS only
- [ ] ✅ Implement certificate pinning
- [ ] ✅ Use strong TLS versions (1.2+)
- [ ] ✅ Validate server certificates
- [ ] ✅ Never send sensitive data in query parameters
- [ ] ✅ Never send sensitive data in logs

### Authentication
- [ ] ✅ Implement JWT token refresh
- [ ] ✅ Handle token expiration
- [ ] ✅ Logout clears all tokens
- [ ] ✅ Implement account lockout after failed attempts
- [ ] ✅ Use password reset flow (email verification)

### Deployment
- [ ] ✅ Use environment variables for configs
- [ ] ✅ Different credentials for dev/staging/production
- [ ] ✅ Enable ProGuard/R8 for code obfuscation (Android)
- [ ] ✅ Enable bitcode stripping (iOS)
- [ ] ✅ Remove debug logs in release builds
- [ ] ✅ Sign releases with production keys

---

## 🎯 Security Best Practices

- ✅ **Never log sensitive data** - Tokens, passwords, API keys
- ✅ **Validate all inputs** - Email, password, user data
- ✅ **Use secure storage** - FlutterSecureStorage for tokens
- ✅ **Implement token refresh** - Handle expiration gracefully
- ✅ **Use HTTPS** - Always, for all API calls
- ✅ **Sanitize errors** - Don't expose internal details to users
- ✅ **Environment variables** - For configuration and secrets
- ✅ **Obfuscate code** - In release builds
- ✅ **Update dependencies** - Regularly check for vulnerabilities
- ✅ **Security review** - Code review for security issues

**Next**: Read [Layer 8: Deployment](../8_deployment/index.md)
