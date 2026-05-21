# Layer 5: API Integration - Backend Communication

## 🌐 Dio Client Setup

### DioClient Singleton

```dart
// core/network/dio_client.dart
class DioClient {
  static final DioClient _instance = DioClient._internal();

  late Dio _dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_RequestInterceptor());
    _dio.interceptors.add(_ResponseInterceptor());
    _dio.interceptors.add(_ErrorInterceptor());
  }

  Dio get instance => _dio;

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    return _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    return _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    return _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    return _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }
}

// Interceptors
class _RequestInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('🔵 REQUEST: ${options.method} ${options.path}');
    print('Headers: ${options.headers}');
    print('Body: ${options.data}');
    super.onRequest(options, handler);
  }
}

class _ResponseInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('✅ RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
    print('Data: ${response.data}');
    super.onResponse(response, handler);
  }
}

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('❌ ERROR: ${err.type} ${err.message}');
    print('StatusCode: ${err.response?.statusCode}');
    print('Data: ${err.response?.data}');
    super.onError(err, handler);
  }
}
```

---

## 📡 Remote DataSource Pattern

### Login DataSource Example

```dart
// data/datasources/auth_remote_datasource.dart
abstract class AuthRemoteDatasource {
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<LoginResponseModel> refreshToken(String token);
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final DioClient _dioClient;

  AuthRemoteDatasourceImpl(this._dioClient);

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        '/api/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ApiException(
          'Login failed: ${response.statusMessage}',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.post('/api/auth/logout');
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  @override
  Future<LoginResponseModel> refreshToken(String token) async {
    try {
      final response = await _dioClient.post(
        '/api/auth/refresh',
        data: {'token': token},
      );

      if (response.statusCode == 200) {
        return LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ApiException('Token refresh failed');
      }
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  void _handleDioException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      throw NetworkException('Connection timeout');
    }
    if (e.response?.statusCode == 401) {
      throw AuthException('Unauthorized');
    }
    if (e.response?.statusCode == 404) {
      throw ApiException('Not found', statusCode: 404);
    }
  }
}
```

---

## 📦 API Models (Request & Response)

### Request Models

```dart
// data/models/login_request_model.dart
class LoginRequestModel extends Equatable {
  final String email;
  final String password;

  const LoginRequestModel({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }

  @override
  List<Object?> get props => [email, password];
}
```

### Response Models

```dart
// data/models/login_response_model.dart
class LoginResponseModel extends Equatable {
  final String id;
  final String email;
  final String token;
  final String? name;

  const LoginResponseModel({
    required this.id,
    required this.email,
    required this.token,
    this.name,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      id: json['id'] as String,
      email: json['email'] as String,
      token: json['token'] as String,
      name: json['name'] as String?,
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      email: email,
      token: token,
      name: name,
    );
  }

  @override
  List<Object?> get props => [id, email, token, name];
}
```

---

## 🔌 API Endpoints

### Endpoint Constants

```dart
// core/constants/app_constants.dart
class AppConstants {
  // Base URL
  static const String baseUrl = 'http://localhost:8080';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Auth Endpoints
  static const String loginEndpoint = '/api/auth/login';
  static const String logoutEndpoint = '/api/auth/logout';
  static const String refreshTokenEndpoint = '/api/auth/refresh';
  static const String signupEndpoint = '/api/auth/signup';

  // Tournament Endpoints
  static const String tournamentsEndpoint = '/api/tournaments';
  static String getTournamentEndpoint(String id) => '/api/tournaments/$id';
  static String updateTournamentEndpoint(String id) => '/api/tournaments/$id';
  static String deleteTournamentEndpoint(String id) => '/api/tournaments/$id';

  // Player Endpoints
  static const String playersEndpoint = '/api/players';
  static String getPlayerEndpoint(String id) => '/api/players/$id';

  // Match Endpoints
  static const String matchesEndpoint = '/api/matches';
  static String getMatchEndpoint(String id) => '/api/matches/$id';

  // Secure Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
}
```

---

## 🔐 Authentication Headers

### Token Management in Requests

```dart
// core/network/auth_interceptor.dart
class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _secureStorage;

  AuthInterceptor(this._secureStorage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _secureStorage.read(key: 'auth_token');
    
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expired, try to refresh
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry request
        return handler.resolve(await _retry(err.requestOptions));
      }
    }
    super.onError(err, handler);
  }

  Future<bool> _refreshToken() async {
    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) return false;

      final dioClient = DioClient();
      final response = await dioClient.post(
        '/api/auth/refresh',
        data: {'token': token},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['token'] as String;
        await _secureStorage.write(
          key: 'auth_token',
          value: newToken,
        );
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<Response> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    final token = await _secureStorage.read(key: 'auth_token');
    options.headers?['Authorization'] = 'Bearer $token';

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

## 📊 API Response Handling

### Generic Response Model

```dart
// data/models/api_response.dart
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : null,
      message: json['message'] as String?,
      statusCode: json['status_code'] as int?,
    );
  }
}
```

### Error Response Handling

```dart
// data/models/error_response.dart
class ErrorResponse {
  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  ErrorResponse({
    required this.message,
    this.code,
    this.details,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    return ErrorResponse(
      message: json['message'] as String? ?? 'Unknown error',
      code: json['code'] as String?,
      details: json['details'] as Map<String, dynamic>?,
    );
  }
}
```

---

## 🎯 API Integration Best Practices

- ✅ Use **abstract classes** for datasources
- ✅ Implement **interceptors** for logging and auth
- ✅ Create **custom exceptions** for different error cases
- ✅ Use **constants** for endpoints and timeouts
- ✅ Convert **models to entities** in repositories
- ✅ Handle **timeouts** and **network errors** gracefully
- ✅ Implement **token refresh** logic
- ✅ Log requests and responses for debugging
- ✅ Use **proper HTTP methods** (GET, POST, PUT, DELETE)
- ✅ Validate **API responses** before using data

**Next**: Read [Layer 6: Test Cases](../6_test_cases/index.md)
