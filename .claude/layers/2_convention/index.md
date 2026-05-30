# Layer 2: Convention - Quy Ước Code

## 📝 Naming Conventions

### Files
```dart
// ✅ CORRECT
user_model.dart
login_page.dart
auth_repository.dart
dio_client.dart

// ❌ WRONG
UserModel.dart
LoginPage.dart
AuthRepository.dart
DioClient.dart
```

### Classes
```dart
// ✅ CORRECT
class UserModel {}
class LoginPage extends StatelessWidget {}
class AuthRepository {}
class DioClient {}

// ❌ WRONG
class user_model {}
class login_page {}
class auth_repository {}
class dio_client {}
```

### Variables & Functions
```dart
// ✅ CORRECT
String userName;
int maxRetries;
Future<void> fetchUserData();
void handleLoginSuccess();

// ❌ WRONG
String user_name;
int Max_Retries;
Future<void> FetchUserData();
void Handle_Login_Success();
```

### Constants
```dart
// ✅ CORRECT
const String appName = 'Badminton Championship';
const int maxAttempts = 3;
const Duration timeoutDuration = Duration(seconds: 30);

// ❌ WRONG
const String APP_NAME = 'Badminton Championship';
const int MAX_ATTEMPTS = 3;
const Duration TIMEOUT_DURATION = Duration(seconds: 30);
```

### Private Variables & Methods
```dart
// ✅ CORRECT
String _privateVariable;
void _privateMethod() {}
class _PrivateClass {}

// ❌ WRONG
String privateVariable;
void privateMethod() {}
class PrivateClass {}
```

---

## 📦 Import Organization

### Order (Top to Bottom):
1. Dart imports
2. Flutter imports
3. Package imports
4. Relative imports

```dart
// 1. Dart imports
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// 2. Flutter imports
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// 3. Package imports
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

// 4. Relative imports
import '../data/repositories/auth_repository.dart';
import 'widgets/login_form.dart';
import '../../core/constants/app_constants.dart';
```

---

## 🏗️ Class Organization

```dart
class MyClass {
  // 1. Static constants
  static const String _tag = 'MyClass';
  static const int _defaultValue = 10;

  // 2. Static variables
  static int _instanceCount = 0;

  // 3. Instance variables
  final String name;
  final int age;
  late String _internalValue;

  // 4. Constructors
  MyClass({
    required this.name,
    required this.age,
  }) {
    _instanceCount++;
  }

  // Named constructor
  MyClass.empty() : name = '', age = 0;

  // Factory constructor
  factory MyClass.fromJson(Map<String, dynamic> json) {
    return MyClass(
      name: json['name'] as String,
      age: json['age'] as int,
    );
  }

  // 5. Getters
  String get displayName => '$name ($age)';
  bool get isAdult => age >= 18;

  // 6. Setters
  set age(int value) {
    if (value >= 0) _age = value;
  }

  // 7. Main public methods
  void doSomething() {}
  String getName() => name;

  // 8. Private methods
  void _internalMethod() {}
  String _formatName() => name.toUpperCase();

  // 9. Override methods (equals, hashCode, toString)
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MyClass &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          age == other.age;

  @override
  int get hashCode => name.hashCode ^ age.hashCode;

  @override
  String toString() => 'MyClass(name: $name, age: $age)';
}
```

---

## 🎨 Code Style

### Indentation & Formatting
```dart
// ✅ Use 2 spaces for indentation
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(child: Text('Login Form')),
    );
  }
}
```

### Line Length
```dart
// ✅ GOOD - split long lines
final result = await authRepository.login(
  email: email,
  password: password,
);

// ❌ BAD - too long
final result = await authRepository.login(email: email, password: password);
```

### String Formatting
```dart
// ✅ Use single quotes for strings
const String appName = 'Badminton Championship';
print('Hello, $name');

// ✅ Use triple quotes for multi-line
const String description = '''
This is a multi-line
string that spans
multiple lines
''';

// ❌ AVOID double quotes
const String appName = "Badminton Championship";
```

---

## 📌 Comment Guidelines

### When to Comment
```dart
// ✅ Explain WHY, not WHAT
// User ID is stored separately because we need it for logout
String userId = prefs.getString('user_id') ?? '';

// ❌ AVOID explaining obvious WHAT
// Get the user name from storage
String userName = prefs.getString('user_name') ?? '';
```

### Documentation Comments
```dart
/// Authenticates user with email and password.
/// 
/// Returns a [UserEntity] if authentication is successful.
/// Throws [AuthException] if credentials are invalid.
Future<UserEntity> login({
  required String email,
  required String password,
}) async {
  // implementation
}
```

### No Comments Needed
```dart
// ❌ AVOID - obvious from code
final usersList = []; // create empty list

// ✅ GOOD - no comment needed
final usersList = <UserEntity>[];
```

---

## ⚠️ Common Anti-Patterns to Avoid

```dart
// ❌ AVOID: Mixed naming conventions
class user_model {}  // Wrong class name
String UserName;    // Wrong variable name

// ❌ AVOID: Deeply nested code
if (condition1) {
  if (condition2) {
    if (condition3) {
      // Too deep!
    }
  }
}

// ✅ GOOD: Use early returns
if (!condition1) return;
if (!condition2) return;
if (!condition3) return;
// Continue...

// ❌ AVOID: Magic numbers
if (age > 18) {}  // What is 18?

// ✅ GOOD: Use named constants
const int minAdultAge = 18;
if (age > minAdultAge) {}

// ❌ AVOID: Unused variables
String _unusedVar;
void _unusedMethod() {}

// ✅ GOOD: Remove unused code
// Or prefix with underscore if needed for future use
late String _futureVar;
```

---

## 🎯 Dart Linting Rules

### analysis_options.yaml
```yaml
linter:
  rules:
    # Error Rules
    - avoid_empty_else
    - avoid_print
    - avoid_relative_lib_imports
    - avoid_returning_null_for_future
    - avoid_slow_async_io
    - cancel_subscriptions
    - close_sinks
    - comment_references
    - control_flow_in_finally
    - empty_statements
    - hash_and_equals
    - invariant_booleans
    - iterable_contains_unrelated_type
    - list_remove_unrelated_type
    - literal_only_boolean_expressions
    - no_adjacent_strings_in_list
    - no_duplicate_case_values
    - prefer_void_to_null
    - throw_in_finally
    - unnecessary_statements
    - unrelated_type_equality_checks

    # Style Rules
    - always_declare_return_types
    - always_put_control_body_on_new_line
    - always_put_required_named_parameters_first
    - annotate_overrides
    - avoid_bool_literals_in_conditional_expressions
    - avoid_catching_errors
    - avoid_catches_without_on_clauses
    - avoid_catching_errors
    - avoid_double_and_int_checks
    - avoid_field_initializers_in_const_classes
    - avoid_function_literals_in_foreach_calls
    - avoid_init_to_null
    - avoid_null_checks_in_equality_operators
    - avoid_positional_boolean_parameters
    - avoid_private_typedef_functions
    - avoid_renaming_method_parameters
    - avoid_returning_null
    - avoid_returning_null_for_future
    - avoid_returning_this
    - avoid_setters_without_getters
    - avoid_shadowing_type_parameters
    - avoid_single_cascade_in_expression_statements
    - avoid_slow_async_io
    - avoid_types_as_parameter_names
    - avoid_types_on_closure_parameters
    - avoid_types_unrelated_type_equality_checks
    - await_only_futures
    - camel_case_extensions
    - camel_case_types
    - cascade_invocations
    - cast_nullable_to_non_nullable
    - constant_identifier_names
    - curly_braces_in_flow_control_structures
    - directives_ordering
    - empty_catches
    - empty_constructor_bodies
    - eol_at_end_of_file
    - file_names
    - implementation_imports
    - leading_newlines_in_multiline_strings
    - library_names
    - library_prefixes
    - library_private_types_in_public_api
    - lines_longer_than_80_chars
    - no_leading_underscores_for_library_prefixes
    - no_leading_underscores_for_local_variables
    - null_check_on_nullable_type_parameter
    - null_closures
    - omit_local_variable_types
    - one_member_abstracts
    - only_throw_errors
    - overridden_fields
    - package_api_docs
    - package_names
    - package_prefixed_library_names
    - package_private_types_in_public_api
    - parameter_assignments
    - prefer_adjacent_string_concatenation
    - prefer_asserts_in_initializer_lists
    - prefer_asserts_with_message
    - prefer_collection_literals
    - prefer_conditional_assignment
    - prefer_const_constructors
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - prefer_const_literals_to_create_immutables
    - prefer_constructors_over_static_methods
    - prefer_contains
    - prefer_equal_for_default_values
    - prefer_expression_function_bodies
    - prefer_final_fields
    - prefer_final_in_for_each
    - prefer_final_locals
    - prefer_for_elements_to_map_fromIterable
    - prefer_foreach
    - prefer_function_declarations_over_variables
    - prefer_generic_function_type_aliases
    - prefer_if_elements_to_conditional_expressions
    - prefer_if_null_to_conditional_expressions
    - prefer_if_on_single_line_is_not_used
    - prefer_initializing_formals
    - prefer_inlined_adds
    - prefer_int_literals
    - prefer_interpolation_to_compose_strings
    - prefer_int_literals
    - prefer_is_empty
    - prefer_is_not_empty
    - prefer_is_not_operator
    - prefer_is_null_check_instead_of_null_comparison
    - prefer_iterable_whereType
    - prefer_mixin
    - prefer_null_aware_operators
    - prefer_null_coalescing_operators
    - prefer_private_members
    - prefer_relative_imports
    - prefer_single_quotes
    - prefer_spread_collections
    - prefer_to_literals
    - provide_deprecation_message
    - recursive_getters
    - sized_box_for_whitespace
    - sized_box_shrink
    - sized_box_padding
    - slash_for_doc_comments
    - sort_child_properties_last
    - sort_constructors_first
    - sort_pub_dependencies
    - sort_unnamed_constructors_first
    - tighten_type_of_initializing_formals
    - type_annotate_public_apis
    - type_init_formals
    - unawaited_futures
    - unnecessary_await_in_return
    - unnecessary_brace_in_string_interps
    - unnecessary_const
    - unnecessary_constructor_name
    - unnecessary_getters_setters
    - unnecessary_lambdas
    - unnecessary_null_aware_assignments
    - unnecessary_null_checks
    - unnecessary_null_in_if_null_operators
    - unnecessary_null_on_extension_on_nullable_type
    - unnecessary_nullable_for_final_variable_declarations
    - unnecessary_overrides
    - unnecessary_parenthesis
    - unnecessary_string_escapes
    - unnecessary_string_interpolations
    - unnecessary_this
    - unnecessary_to_list_in_spreads
    - unrelated_type_equality_checks
    - unsafe_html
    - use_build_context_synchronously
    - use_full_hex_values_for_flutter_colors
    - use_function_type_syntax_for_parameters
    - use_getters_to_query_properties
    - use_if_null_to_convert_nulls
    - use_is_even_rather_than_modulo
    - use_key_in_widget_constructors
    - use_late_for_private_fields_and_variables
    - use_raw_strings
    - use_rethrow_when_possible
    - use_setters_to_change_properties
    - use_string_buffers
    - use_test_throws_matchers
    - use_to_json_string_for_error_messages
    - use_to_json_string_for_error_messages
    - valid_regexps
```

---

## 🚨 Error & Notification Handling

Mọi error, warning, success, hay info notification đều **bắt buộc phải sử dụng engine_dialog** để hiển thị cho user. Không được sử dụng `print()`, `debugPrint()`, hoặc Flutter's native `ScaffoldMessenger` trực tiếp.

### Engines Available

#### 1. **AppDialogEngine** - For Modal Dialogs
Dùng cho các notification cần sự chú ý từ user, yêu cầu xác nhận hoặc hành động.

```dart
import 'package:badmintion_championship/core/engine_dialog/app_dialog_engine.dart';

// ✅ Info Dialog (Thông báo)
AppDialogEngine.showInfo(
  context,
  title: 'Thông báo',
  message: 'Đây là thông báo thông tin',
  confirmText: 'OK',
  onConfirm: () => print('Confirmed'),
);

// ✅ Error Dialog (Lỗi)
AppDialogEngine.showError(
  context,
  title: 'Lỗi',
  message: 'Có lỗi xảy ra vui lòng thử lại',
  confirmText: 'Thử lại',
  onConfirm: () => handleRetry(),
);

// ✅ Success Dialog (Thành công)
AppDialogEngine.showSuccess(
  context,
  title: 'Thành công!',
  message: 'Đăng nhập thành công',
  confirmText: 'Tiếp tục',
);

// ✅ Warning Dialog (Cảnh báo)
AppDialogEngine.showWarning(
  context,
  title: 'Cảnh báo',
  message: 'Hành động này không thể hoàn tác',
  confirmText: 'Xác nhận',
  cancelText: 'Hủy',
  onConfirm: () => performAction(),
  onCancel: () => cancel(),
  showCancelButton: true,
);

// ✅ Dialog with Custom Widget
AppDialogEngine.showInfo(
  context,
  title: 'Chi tiết',
  contentWidget: CustomDetailWidget(),
);

// ✅ Dialog with Highlighted Text
AppDialogEngine.showHighlightMessage(
  context,
  title: 'Thông báo quan trọng',
  message: 'Bạn đã nhận được 100 điểm thưởng',
  highlights: {
    '100 điểm': TextStyle(
      color: Colors.green,
      fontWeight: FontWeight.bold,
    ),
  },
);
```

#### 2. **AppSnackbarEngine** - For Non-blocking Notifications
Dùng cho các notification nhẹ, không cần xác nhận, hiển thị tạm thời.

```dart
import 'package:badmintion_championship/core/engine_dialog/app_snackbar_engine.dart';

// ✅ Bottom Snackbar (Mặc định)
AppSnackbarEngine.showSuccess(
  context,
  message: 'Cập nhật thành công!',
  position: AppSnackbarPosition.bottom,
  duration: const Duration(seconds: 3),
);

// ✅ Top Snackbar (Overlay với queue support)
AppSnackbarEngine.showError(
  context,
  message: 'Kết nối thất bại',
  position: AppSnackbarPosition.top,
  duration: const Duration(seconds: 4),
);

// ✅ With Action (Bottom only)
AppSnackbarEngine.showInfo(
  context,
  message: 'Ảnh đã được xóa',
  actionLabel: 'Hoàn tác',
  onAction: () => undoDelete(),
);

// ✅ Clear Top Queue
AppSnackbarEngine.clearTopQueue();  // Call on navigate/logout
```

### Usage Guidelines

| Situation | Engine | Type | Example |
|-----------|--------|------|---------|
| API request failed | Snackbar | Error | "Kết nối thất bại" |
| Form validation error | Dialog | Error | "Email không hợp lệ" |
| Success action completed | Snackbar | Success | "Lưu thành công" |
| Confirm destructive action | Dialog | Warning | "Xóa không thể hoàn tác?" |
| Information message | Dialog | Info | "Bản cập nhật mới" |
| Loading action done | Snackbar | Success | "Tải xong" |
| Permission denied | Dialog | Error | "Không có quyền truy cập" |
| Data synced | Snackbar | Info | "Dữ liệu đã đồng bộ" |

### Implementation Pattern in BLoC/Cubit

```dart
class LoginCubit extends Cubit<LoginState> {
  final LoginUsecase loginUsecase;
  
  LoginCubit({required this.loginUsecase}) : super(LoginInitial());

  void login(String email, String password, BuildContext context) async {
    emit(LoginLoading());
    
    try {
      final user = await loginUsecase.call(
        email: email,
        password: password,
      );
      
      emit(LoginSuccess(user));
      
      // ✅ Show success notification
      AppSnackbarEngine.showSuccess(
        context,
        message: 'Đăng nhập thành công',
      );
    } on InvalidEmailException catch (_) {
      // ✅ Show error dialog for validation errors
      AppDialogEngine.showError(
        context,
        title: 'Lỗi',
        message: 'Email không hợp lệ',
      );
      emit(LoginFailure('Invalid email'));
    } on NetworkException catch (e) {
      // ✅ Show error snackbar for network issues
      AppSnackbarEngine.showError(
        context,
        message: 'Kết nối thất bại: ${e.message}',
      );
      emit(LoginFailure(e.message));
    } on UnknownException catch (e) {
      // ✅ Show error dialog for unknown errors
      AppDialogEngine.showError(
        context,
        title: 'Lỗi',
        message: 'Có lỗi không xác định: ${e.message}',
      );
      emit(LoginFailure(e.message));
    }
  }
}
```

### Anti-Patterns to Avoid

```dart
// ❌ WRONG - Using print for errors
print('Error: Connection failed');

// ❌ WRONG - Using debugPrint
debugPrint('Login failed');

// ❌ WRONG - Using ScaffoldMessenger directly
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('Error')),
);

// ❌ WRONG - Using alerts/popups without engines
showDialog(
  context: context,
  builder: (context) => AlertDialog(title: Text('Error')),
);

// ✅ CORRECT - Use engine_dialog
AppSnackbarEngine.showError(context, message: 'Connection failed');
AppDialogEngine.showError(context, title: 'Error', message: 'Login failed');
```

---

## 🌐 API Call Convention - Network Layer Only

**🎯 RULE**: Tất cả các API call trong project **BẮT BUỘC phải đi qua network layer** (`lib/core/network/`). Không được gọi trực tiếp Dio hoặc HTTP requests ở trong domain/presentation layers.

### Architecture Pattern

```
┌─────────────────────────────────────────────────┐
│          Presentation Layer (UI/BLoC)           │
│  (Page, Cubit, ViewModel)                       │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│          Domain Layer (Business Logic)          │
│  (UseCase, Repository)                          │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│          Data Layer (Repository Impl)           │
│  (calls RemoteDataSource)                       │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│        NETWORK LAYER (lib/core/network/)        │
│  ├─ ApiClient (Dio wrapper)                     │
│  ├─ Interceptors (Auth, Error, Retry)          │
│  ├─ NetworkQueueService (Offline support)      │
│  └─ GraphQL Client (if needed)                  │
└─────────────────┬───────────────────────────────┘
                  │
                  ▼
            [Backend API]
```

### Implementation Pattern

#### ❌ WRONG - Direct Dio Usage

```dart
// ❌ WRONG - Gọi Dio trực tiếp từ Cubit
class UserCubit extends Cubit<UserState> {
  void fetchUser(String id) async {
    final dio = Dio();
    final response = await dio.get('https://api.example.com/users/$id');
    // ...
  }
}

// ❌ WRONG - Gọi HTTP từ Repository (bypassing network layer)
class UserRepositoryImpl implements UserRepository {
  Future<UserEntity> getUser(String id) async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
    final response = await dio.get('/users/$id');
    return UserModel.fromJson(response.data).toEntity();
  }
}
```

#### ✅ CORRECT - Using Network Layer

**Step 1: RemoteDataSource (calls network layer)**
```dart
import 'package:badmintion_championship/core/network/dio_client.dart';

class UserRemoteDatasource {
  final Dio dio;
  
  UserRemoteDatasource(this.dio);
  
  // ✅ Use injected Dio from network layer
  Future<UserResponseModel> getUser(String id) async {
    try {
      final response = await dio.get('/api/v1/users/$id');
      return UserResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message ?? 'Failed to fetch user');
    }
  }
}
```

**Step 2: Repository (uses RemoteDataSource)**
```dart
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDatasource remoteDatasource;
  
  UserRepositoryImpl({required this.remoteDatasource});
  
  @override
  Future<UserEntity> getUser(String id) async {
    final model = await remoteDatasource.getUser(id);
    return model.toEntity();
  }
}
```

**Step 3: UseCase (uses Repository)**
```dart
class GetUserUsecase {
  final UserRepository repository;
  
  GetUserUsecase(this.repository);
  
  Future<UserEntity> call(String id) => repository.getUser(id);
}
```

**Step 4: Cubit (uses UseCase)**
```dart
class UserCubit extends Cubit<UserState> {
  final GetUserUsecase getUserUsecase;
  
  UserCubit({required this.getUserUsecase}) : super(UserInitial());
  
  void fetchUser(String id) async {
    emit(UserLoading());
    try {
      final user = await getUserUsecase(id);
      emit(UserSuccess(user));
    } on ApiException catch (e) {
      AppSnackbarEngine.showError(context, message: e.message);
      emit(UserFailure(e.message));
    }
  }
}
```

### Network Layer Capabilities

**1. ApiClient - Centralized HTTP Client**
```dart
// Already configured with:
// ✅ Base URL
// ✅ Timeout settings
// ✅ Default headers
// ✅ Request/response logging (Talker)
// ✅ Error handling & mapping

final response = await dio.get('/api/v1/users/$id');
```

**2. Interceptors - Automatic Handling**
```dart
// ✅ AuthInterceptor - Automatically adds Bearer token
// ✅ ErrorInterceptor - Maps errors to ApiException
// ✅ RetryInterceptor - Retries failed requests (exponential backoff)
// ✅ TalkerDioLogger - Logs all requests/responses
```

**3. Error Handling**
```dart
// Network layer converts all errors to ApiException
try {
  final response = await dio.get('/api/v1/users/$id');
} on DioException catch (e) {
  // ErrorInterceptor converts this to ApiException automatically
  throw ApiException(
    message: 'Failed to fetch user',
    statusCode: e.response?.statusCode,
  );
}
```

**4. Token Management**
```dart
// Network layer handles auth token automatically
// No need to manually add Authorization header

// After login, set token:
dio.options.headers['Authorization'] = 'Bearer $token';

// All future requests will use this token automatically
final response = await dio.get('/api/v1/users/me');  // Token included
```

### DI (Dependency Injection) Setup

```dart
// lib/core/di/injection_container.dart

void setupDependencies() {
  // Network
  getIt.registerSingleton<Dio>(DioClient().dio);
  
  // Data Sources - inject Dio from network layer
  getIt.registerSingleton<UserRemoteDatasource>(
    UserRemoteDatasource(getIt<Dio>()),  // ✅ Use injected Dio
  );
  
  // Repositories
  getIt.registerSingleton<UserRepository>(
    UserRepositoryImpl(remoteDatasource: getIt<UserRemoteDatasource>()),
  );
  
  // Use Cases
  getIt.registerSingleton<GetUserUsecase>(
    GetUserUsecase(getIt<UserRepository>()),
  );
  
  // Cubits
  getIt.registerFactory<UserCubit>(
    () => UserCubit(getUserUsecase: getIt<GetUserUsecase>()),
  );
}
```

### Anti-Patterns to Avoid

```dart
// ❌ WRONG - Creating new Dio instances
class UserService {
  Future<User> getUser(String id) async {
    final dio = Dio();  // ❌ NEW instance each time
    return await dio.get('/users/$id');
  }
}

// ❌ WRONG - Direct HTTP calls in Cubit
class AuthCubit extends Cubit<AuthState> {
  void login(String email, String password) async {
    final response = await http.post(  // ❌ Direct HTTP
      Uri.parse('https://api.example.com/auth/login'),
      body: {'email': email, 'password': password},
    );
  }
}

// ❌ WRONG - Mixing HTTP calls across layers
class UserBloc extends Bloc<UserEvent, UserState> {
  // Network call in Bloc directly
  on<FetchUserEvent>((event, emit) async {
    final dio = Dio();  // ❌ Direct Dio usage
    final response = await dio.get('/users/${event.id}');
  });
}

// ✅ CORRECT - All API calls through network layer
class UserRepository {
  final UserRemoteDatasource remoteDatasource;  // ✅ Injected
  
  Future<UserEntity> getUser(String id) {
    return remoteDatasource.getUser(id);  // ✅ Through datasource
  }
}
```

### Adding New API Endpoints

**Checklist when adding new API endpoint:**
```
1. [ ] Create RemoteDataSource method
   └─ Call: await dio.get/post/put/delete('/api/endpoint')
   
2. [ ] Create Repository method
   └─ Call: remoteDatasource.methodName()
   └─ Convert: Model → Entity
   
3. [ ] Create UseCase
   └─ Call: repository.methodName()
   
4. [ ] Register in DI (injection_container.dart)
   └─ RegisterSingleton: RemoteDatasource
   └─ RegisterSingleton: Repository
   └─ RegisterSingleton: UseCase
   
5. [ ] Use in Cubit/Bloc
   └─ Call: usecase.call()
   └─ Handle: Success/Failure states
   └─ Show: Error via engine_dialog
```

---

---

## 📐 Spacing & Padding Convention

**🎯 RULE**: Mọi giá trị spacing, padding, margin **BẮT BUỘC SỬ DỤNG `AppSpacing`**. Không được hardcode số trực tiếp.

**File**: `clients/mobile_app/lib/app/theme/app_spacing.dart`

### Scale (4px base grid)

| Token | Value | Dùng khi |
|-------|-------|---------|
| `AppSpacing.s0`  | 0px   | Reset, collapse |
| `AppSpacing.s1`  | 4px   | Icon gap nhỏ, micro-spacing |
| `AppSpacing.s2`  | 8px   | Gap giữa icon & label |
| `AppSpacing.s3`  | 12px  | Padding nhỏ trong chip, badge |
| `AppSpacing.s4`  | 16px  | Padding chuẩn trong card |
| `AppSpacing.s5`  | 20px  | Button padding ngang |
| `AppSpacing.s6`  | 24px  | Gutter, section gap nhỏ |
| `AppSpacing.s8`  | 32px  | Section spacing |
| `AppSpacing.s10` | 40px  | Khoảng cách lớn giữa sections |
| `AppSpacing.s12` | 48px  | Page padding top/bottom |
| `AppSpacing.s16` | 64px  | Hero section spacing |
| `AppSpacing.s20` | 80px  | |
| `AppSpacing.s24` | 96px  | |
| `AppSpacing.s32` | 128px | |
| `AppSpacing.gutter`   | 24px | Layout horizontal gutter |
| `AppSpacing.gutterLg` | 36px | Layout gutter lớn |

### Usage

```dart
// ✅ CORRECT — dùng AppSpacing
Padding(
  padding: const EdgeInsets.all(AppSpacing.s4),
  child: ...,
)

SizedBox(height: AppSpacing.s6)

EdgeInsets.symmetric(
  horizontal: AppSpacing.gutter,
  vertical: AppSpacing.s4,
)

EdgeInsets.fromLTRB(
  AppSpacing.s4, AppSpacing.s2,
  AppSpacing.s4, AppSpacing.s3,
)

// ✅ CORRECT — kết hợp toán học nếu cần
SizedBox(height: AppSpacing.s4 + AppSpacing.s2)  // 24px

// ❌ WRONG — hardcode số
Padding(padding: const EdgeInsets.all(16))   // ❌
SizedBox(height: 24)                         // ❌
EdgeInsets.symmetric(horizontal: 20)         // ❌
```

### Khi cần giá trị chưa có trong AppSpacing

Nếu cần giá trị không có trong bảng trên (ví dụ: 28px, 36px):

1. **Ưu tiên tổ hợp**: `AppSpacing.s6 + AppSpacing.s1` (28px = 24+4)
2. **Nếu dùng nhiều lần**: **BẮT BUỘC bổ sung vào `app_spacing.dart`**

```dart
// Bổ sung vào AppSpacing nếu dùng lại nhiều lần
static const double s7  = 28;   // Form gap
static const double s9  = 36;   // Hero sub-spacing
static const double s14 = 56;   // Tab bar height
```

---

## 🎨 Theme Convention — Color, TextStyle & Font

**🎯 RULE**: Mọi `Color`, `TextStyle`, và font **BẮT BUỘC SỬ DỤNG** các giá trị đã khai báo trong hệ thống theme. **KHÔNG ĐƯỢC** hardcode màu sắc, kiểu chữ, hay font trực tiếp trong widget.

**Nếu giá trị cần dùng chưa có trong theme → BẮT BUỘC bổ sung vào theme trước khi dùng.**

### Theme Files

| File | Chứa gì | Dùng khi |
|------|---------|---------|
| `app/theme/app_colors.dart` | `AppPalette` (brand primitives) + `AppColors` (semantic) | Mọi giá trị màu |
| `app/theme/app_text_styles.dart` | `AppTextStyles` (text style scale) | Mọi TextStyle |
| `app/theme/app_spacing.dart` | `AppSpacing` (spacing scale) | Mọi padding/margin/gap |
| `app/theme/app_theme.dart` | `AppTheme.light()` / `AppTheme.dark()` | MaterialApp theme |

Font families được quản lý qua `GoogleFonts` **chỉ thông qua** `AppTextStyles`:
- `GoogleFonts.bebasNeue()` → display / title lớn
- `GoogleFonts.inter()` → body, UI text
- `GoogleFonts.jetBrainsMono()` → label, badge, mono
- `GoogleFonts.fraunces()` → italic flourish / accent

---

### ✅ Color — Dùng AppPalette / AppColors

```dart
// ✅ CORRECT — Dùng AppPalette cho brand primitives
Container(color: AppPalette.ink900)
Container(color: AppPalette.lime500)
Text('...', style: TextStyle(color: AppPalette.cream100))

// ✅ CORRECT — Dùng AppColors cho semantic (light/dark aware)
Text('...', style: TextStyle(color: AppColors.of(context).textPrimary))
Container(color: AppColors.of(context).background)

// ✅ CORRECT — Opacity qua .withValues(alpha:)
color: AppPalette.cream100.withValues(alpha: 0.55)
color: AppPalette.lime500.withValues(alpha: 0.08)

// ❌ WRONG — Hardcode hex
Container(color: const Color(0xFF0B1220))   // ❌ dùng AppPalette.ink900
Text('...', style: TextStyle(color: Color(0xFFD9FF3A)))  // ❌ dùng AppPalette.lime500

// ❌ WRONG — Hardcode Color trực tiếp
color: Colors.black
color: Colors.white
color: Colors.transparent   // ✅ dùng Colors.transparent chỉ khi thực sự cần trong/suốt
```

**Nếu cần màu mới chưa có trong `AppPalette` / `AppColors`:**
1. Mở `app/theme/app_colors.dart`
2. Bổ sung vào `AppPalette` (nếu là brand primitive) hoặc `AppColors` (nếu là semantic)
3. Sử dụng token mới đó trong widget

```dart
// Ví dụ: cần màu overlay mới
// ① Thêm vào AppPalette:
static const Color overlay20 = Color(0x33000000);  // 20% black

// ② Dùng trong widget:
Container(color: AppPalette.overlay20)
```

---

### ✅ TextStyle — Dùng AppTextStyles

```dart
// ✅ CORRECT — Dùng AppTextStyles
Text('Tiêu đề', style: AppTextStyles.displayLg)
Text('Body', style: AppTextStyles.bodyMd)
Text('Label', style: AppTextStyles.labelSm)

// ✅ CORRECT — Override một số thuộc tính từ base style
Text('...', style: AppTextStyles.bodyMd.copyWith(
  color: AppPalette.lime500,
  fontWeight: FontWeight.w600,
))

// ❌ WRONG — Tự tạo TextStyle hoàn toàn trong widget
Text('...', style: TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w600,
  letterSpacing: -0.022 * 32,
  color: Color(0xFFF3EFE6),
))
```

**Nếu cần TextStyle mới chưa có trong `AppTextStyles`:**
1. Mở `app/theme/app_text_styles.dart`
2. Bổ sung style mới với tên rõ ràng (theo quy tắc `{role}{Size}`)
3. Sử dụng token mới

```dart
// Ví dụ: cần style cho ticker (monospace, uppercase, muted)
// ① Thêm vào AppTextStyles:
static TextStyle get tickerLabel => GoogleFonts.jetBrainsMono(
  fontSize: 11,
  letterSpacing: 0.14 * 11,
  color: AppPalette.cream100.withValues(alpha: 0.55),
);

// ② Dùng trong widget:
Text('LIVE · MATCH 01', style: AppTextStyles.tickerLabel)
```

---

### ✅ Font Family — Dùng đúng vai trò

Không được tự ý gọi `GoogleFonts.xxxxx()` trực tiếp trong widget. Font phải đi qua `AppTextStyles` hoặc kế thừa từ theme.

```dart
// ✅ CORRECT — Font qua AppTextStyles
Text('OPEN SMASH', style: AppTextStyles.displayLg)

// ✅ CORRECT — Nếu cần fontFamily từ GoogleFonts, lấy qua .fontFamily
Text('...', style: TextStyle(
  fontFamily: GoogleFonts.inter().fontFamily,
  fontSize: AppTextStyles.bodyMd.fontSize,
))

// ❌ WRONG — Tạo style trực tiếp từ GoogleFonts trong widget
Text('OPEN SMASH', style: GoogleFonts.bebasNeue(
  fontSize: 80,
  color: Color(0xFFF3EFE6),
))
```

**Mapping font theo vai trò:**

| Font | GoogleFonts key | Vai trò | Dùng khi |
|------|----------------|---------|---------|
| Bebas Neue | `bebasNeue` | Display / Hero title | Heading lớn, số thống kê, section title |
| Inter | `inter` | Body / UI | Mô tả, paragraph, button text |
| JetBrains Mono | `jetBrainsMono` | Label / Badge / Code | Timestamp, badge, eyebrow, mono numbers |
| Fraunces | `fraunces` | Italic flourish | Accent italic, "&", decorative em-dash |

---

### ⚙️ Workflow khi viết UI

```
1. Cần một màu sắc
   → Tra AppPalette / AppColors
   → Có? Dùng ngay.
   → Không? Bổ sung vào app_colors.dart → dùng token mới

2. Cần một TextStyle
   → Tra AppTextStyles
   → Có? Dùng ngay (hoặc .copyWith() nếu cần override nhỏ)
   → Không? Bổ sung vào app_text_styles.dart → dùng token mới

3. Cần một font family
   → Kiểm tra 4 font trong bảng mapping trên
   → Dùng qua AppTextStyles, không gọi GoogleFonts trực tiếp trong widget
   → Nếu cần font hoàn toàn mới → thêm vào pubspec.yaml + khai báo trong AppTextStyles
```

---

### Anti-Patterns

```dart
// ❌ Hardcode màu
color: const Color(0xFF0B1220)
color: Colors.black87

// ❌ Hardcode TextStyle
style: const TextStyle(fontSize: 14, color: Colors.grey)

// ❌ GoogleFonts trực tiếp trong widget
style: GoogleFonts.bebasNeue(fontSize: 80, color: Colors.white)

// ❌ Hardcode font family string
style: const TextStyle(fontFamily: 'JetBrainsMono')

// ✅ Dùng theme tokens
color: AppPalette.ink900
color: AppColors.of(context).textSecondary
style: AppTextStyles.displayLg
style: AppTextStyles.bodyMd.copyWith(color: AppPalette.lime500)
style: TextStyle(fontFamily: GoogleFonts.inter().fontFamily)
```

---

## 🎯 Key Takeaways

**Naming & Organization:**
- ✅ Use `snake_case` for files
- ✅ Use `PascalCase` for classes
- ✅ Use `camelCase` for variables, functions, getters
- ✅ Use `_prefix` for private members
- ✅ Group imports: Dart → Flutter → Packages → Relative
- ✅ Organize class: constants → variables → constructors → getters/setters → methods
- ✅ Comment the WHY, not the WHAT
- ✅ Remove unused code and variables
- ✅ Follow Dart linting rules

**Critical Rules:**
- ✅ **ALL API calls MUST go through network layer** (lib/core/network/)
- ✅ **Use engine_dialog for ALL error/notification displays** (never print/debugPrint)
- ✅ **ALL spacing/padding MUST use `AppSpacing`** — không hardcode số
- ✅ **ALL colors MUST use `AppPalette` / `AppColors`** — không hardcode hex/Color()
- ✅ **ALL TextStyles MUST use `AppTextStyles`** — không tự tạo TextStyle trong widget
- ✅ **ALL fonts MUST use `AppTextStyles`** — không gọi GoogleFonts trực tiếp trong widget
- ✅ **Nếu token chưa có → bổ sung vào theme trước khi dùng**
- ✅ **NEW/CHANGED flow → cập nhật Layer 3 trước khi commit**
- ✅ Never create new Dio instances - always inject from network layer
- ✅ Follow clean architecture: Presentation → Domain → Data → Network layers

**Next**: Read [Layer 3: Flow](../3_flow/index.md)
