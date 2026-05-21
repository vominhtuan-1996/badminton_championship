# Layer 6: Test Cases - Testing Strategy & Examples

## 🧪 Testing Pyramid

```
        /\
       /  \        E2E Tests (10%)
      /____\
     /      \
    /   UI   \     Widget Tests (20%)
   /_________ \
  /            \
 /   Unit Tests  \  Unit Tests (70%)
/________________\
```

---

## ✅ Unit Tests (Domain & Data Layers)

### Testing UseCase

```dart
// test/features/auth/domain/usecases/login_usecase_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

void main() {
  group('LoginUsecase', () {
    late LoginUsecase loginUsecase;
    late MockAuthRepository mockAuthRepository;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      loginUsecase = LoginUsecase(mockAuthRepository);
    });

    test(
      'should return UserEntity when login is successful',
      () async {
        // Arrange
        const email = 'test@example.com';
        const password = 'password123';
        final tUserEntity = UserEntity(
          id: '1',
          email: email,
          token: 'token123',
        );

        when(
          mockAuthRepository.login(
            email: email,
            password: password,
          ),
        ).thenAnswer((_) async => tUserEntity);

        // Act
        final result = await loginUsecase(
          email: email,
          password: password,
        );

        // Assert
        expect(result, equals(tUserEntity));
        verify(mockAuthRepository.login(
          email: email,
          password: password,
        )).called(1);
      },
    );

    test(
      'should throw InvalidEmailException when email format is invalid',
      () async {
        // Arrange
        const email = 'invalid-email';
        const password = 'password123';

        // Act & Assert
        expect(
          () => loginUsecase(email: email, password: password),
          throwsA(isA<InvalidEmailException>()),
        );
        verifyNever(mockAuthRepository.login(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ));
      },
    );

    test(
      'should throw InvalidPasswordException when password is too short',
      () async {
        // Arrange
        const email = 'test@example.com';
        const password = 'short';

        // Act & Assert
        expect(
          () => loginUsecase(email: email, password: password),
          throwsA(isA<InvalidPasswordException>()),
        );
        verifyNever(mockAuthRepository.login(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ));
      },
    );
  });
}

// Mock classes
class MockAuthRepository extends Mock implements AuthRepository {}
```

### Testing Repository

```dart
// test/features/auth/data/repositories/auth_repository_impl_test.dart
void main() {
  group('AuthRepositoryImpl', () {
    late AuthRepositoryImpl authRepository;
    late MockAuthRemoteDatasource mockRemoteDatasource;
    late MockFlutterSecureStorage mockSecureStorage;

    setUp(() {
      mockRemoteDatasource = MockAuthRemoteDatasource();
      mockSecureStorage = MockFlutterSecureStorage();
      authRepository = AuthRepositoryImpl(
        remoteDatasource: mockRemoteDatasource,
        secureStorage: mockSecureStorage,
      );
    });

    group('login', () {
      const email = 'test@example.com';
      const password = 'password123';
      final loginResponseModel = LoginResponseModel(
        id: '1',
        email: email,
        token: 'token123',
      );
      final userEntity = loginResponseModel.toEntity();

      test(
        'should return UserEntity when login is successful',
        () async {
          // Arrange
          when(mockRemoteDatasource.login(
            email: email,
            password: password,
          )).thenAnswer((_) async => loginResponseModel);

          when(mockSecureStorage.write(
            key: anyNamed('key'),
            value: anyNamed('value'),
          )).thenAnswer((_) async => null);

          // Act
          final result = await authRepository.login(
            email: email,
            password: password,
          );

          // Assert
          expect(result, equals(userEntity));
          verify(mockRemoteDatasource.login(
            email: email,
            password: password,
          )).called(1);
          verify(mockSecureStorage.write(
            key: 'auth_token',
            value: 'token123',
          )).called(1);
        },
      );

      test(
        'should throw ApiException when network request fails',
        () async {
          // Arrange
          when(mockRemoteDatasource.login(
            email: email,
            password: password,
          )).thenThrow(ApiException('Network error'));

          // Act & Assert
          expect(
            () => authRepository.login(email: email, password: password),
            throwsA(isA<ApiException>()),
          );
        },
      );
    });
  });
}

class MockAuthRemoteDatasource extends Mock implements AuthRemoteDatasource {}
class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}
```

---

## 🎨 Widget Tests (Presentation Layer)

### Testing Widget with BLoC

```dart
// test/features/auth/presentation/pages/login_page_test.dart
void main() {
  group('LoginPage', () {
    late MockLoginCubit mockLoginCubit;

    setUp(() {
      mockLoginCubit = MockLoginCubit();
    });

    testWidgets(
      'should display login form when state is LoginInitial',
      (WidgetTester tester) async {
        // Arrange
        when(() => mockLoginCubit.state).thenReturn(const LoginInitial());

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<LoginCubit>.value(
              value: mockLoginCubit,
              child: const LoginPage(),
            ),
          ),
        );

        // Assert
        expect(find.byType(LoginForm), findsOneWidget);
        expect(find.byText('Login'), findsWidgets);
      },
    );

    testWidgets(
      'should show success snackbar when login is successful',
      (WidgetTester tester) async {
        // Arrange
        final userEntity = UserEntity(
          id: '1',
          email: 'test@example.com',
          token: 'token123',
        );

        when(() => mockLoginCubit.state).thenReturn(
          LoginSuccess(userEntity),
        );

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<LoginCubit>.value(
              value: mockLoginCubit,
              child: const LoginPage(),
            ),
          ),
        );
        await tester.pumpWidget(const Placeholder()); // Trigger listener

        // Assert
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    testWidgets(
      'should show error message when login fails',
      (WidgetTester tester) async {
        // Arrange
        when(() => mockLoginCubit.state).thenReturn(
          const LoginFailure('Invalid credentials'),
        );

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<LoginCubit>.value(
              value: mockLoginCubit,
              child: const LoginPage(),
            ),
          ),
        );

        // Assert
        expect(find.byText('Invalid credentials'), findsOneWidget);
      },
    );
  });
}

class MockLoginCubit extends Mock implements LoginCubit {}
```

### Testing Form Widget

```dart
// test/features/auth/presentation/widgets/login_form_test.dart
void main() {
  group('LoginForm', () {
    late MockLoginCubit mockLoginCubit;

    setUp(() {
      mockLoginCubit = MockLoginCubit();
      when(() => mockLoginCubit.state).thenReturn(const LoginInitial());
    });

    testWidgets(
      'should enable login button when form is valid',
      (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BlocProvider<LoginCubit>.value(
                value: mockLoginCubit,
                child: const LoginForm(),
              ),
            ),
          ),
        );

        // Enter valid email
        await tester.enterText(
          find.byType(TextField).at(0),
          'test@example.com',
        );

        // Enter valid password
        await tester.enterText(
          find.byType(TextField).at(1),
          'password123',
        );

        await tester.pumpAndSettle();

        // Assert
        final loginButton = find.byType(ElevatedButton);
        expect(loginButton, findsOneWidget);
        expect(tester.widget<ElevatedButton>(loginButton).onPressed, isNotNull);
      },
    );

    testWidgets(
      'should disable login button when email is invalid',
      (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BlocProvider<LoginCubit>.value(
                value: mockLoginCubit,
                child: const LoginForm(),
              ),
            ),
          ),
        );

        // Enter invalid email
        await tester.enterText(
          find.byType(TextField).at(0),
          'invalid-email',
        );

        await tester.pumpAndSettle();

        // Assert
        expect(find.byText('Invalid email format'), findsOneWidget);
      },
    );

    testWidgets(
      'should show loading spinner when login is in progress',
      (WidgetTester tester) async {
        // Arrange
        when(() => mockLoginCubit.state).thenReturn(const LoginLoading());

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BlocProvider<LoginCubit>.value(
                value: mockLoginCubit,
                child: const LoginForm(),
              ),
            ),
          ),
        );

        // Assert
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );
  });
}
```

---

## 📊 BLoC/Cubit Tests

### Testing Cubit State Emission

```dart
// test/features/auth/presentation/cubit/login_cubit_test.dart
void main() {
  group('LoginCubit', () {
    late LoginCubit loginCubit;
    late MockLoginUsecase mockLoginUsecase;

    setUp(() {
      mockLoginUsecase = MockLoginUsecase();
      loginCubit = LoginCubit(mockLoginUsecase);
    });

    tearDown(() => loginCubit.close());

    test('initial state is LoginInitial', () {
      expect(loginCubit.state, equals(const LoginInitial()));
    });

    blocTest<LoginCubit, LoginState>(
      'emits [LoginLoading, LoginSuccess] when login succeeds',
      build: () {
        const email = 'test@example.com';
        const password = 'password123';
        final userEntity = UserEntity(
          id: '1',
          email: email,
          token: 'token123',
        );

        when(mockLoginUsecase(
          email: email,
          password: password,
        )).thenAnswer((_) async => userEntity);

        return loginCubit;
      },
      act: (cubit) => cubit.login(
        email: 'test@example.com',
        password: 'password123',
      ),
      expect: () => [
        const LoginLoading(),
        isA<LoginSuccess>()
            .having((state) => state.user.email, 'email', 'test@example.com'),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'emits [LoginLoading, LoginFailure] when login fails',
      build: () {
        when(mockLoginUsecase(
          email: anyNamed('email'),
          password: anyNamed('password'),
        )).thenThrow(ApiException('Invalid credentials'));

        return loginCubit;
      },
      act: (cubit) => cubit.login(
        email: 'test@example.com',
        password: 'wrong',
      ),
      expect: () => [
        const LoginLoading(),
        isA<LoginFailure>()
            .having((state) => state.message, 'message', contains('Invalid')),
      ],
    );
  });
}

class MockLoginUsecase extends Mock implements LoginUsecase {}
```

---

## 🧩 Integration Tests

### Testing Feature Flow

```dart
// test/features/auth/integration_test.dart
void main() {
  group('Auth Feature Integration', () {
    testWidgets('Complete login flow', (WidgetTester tester) async {
      // Setup
      final mockHttpClient = MockHttpClient();
      setupDependencies(httpClient: mockHttpClient);

      // Act: Launch app
      await tester.pumpWidget(const MyApp());

      // Verify: Login page is displayed
      expect(find.byType(LoginPage), findsOneWidget);

      // Enter email
      await tester.enterText(
        find.byType(TextField).at(0),
        'test@example.com',
      );

      // Enter password
      await tester.enterText(
        find.byType(TextField).at(1),
        'password123',
      );

      // Tap login button
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Verify: Home page is displayed (after successful login)
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
```

---

## 📋 Test Checklist

### Unit Tests
- [ ] ✅ Valid input scenarios
- [ ] ❌ Invalid input scenarios
- [ ] ❌ Edge cases (null, empty, boundary values)
- [ ] 🔄 Async operations (success, failure, timeout)
- [ ] ✔️ Verify mock interactions (called, not called, call count)

### Widget Tests
- [ ] ✅ Widget renders correctly
- [ ] ❌ Error states display properly
- [ ] ⏳ Loading states show spinner
- [ ] 🖱️ User interactions (tap, input, scroll)
- [ ] 🔄 State changes update UI

### Integration Tests
- [ ] ✅ Complete user flows
- [ ] 🔄 Navigation between screens
- [ ] 💾 Data persistence
- [ ] ❌ Error handling end-to-end

---

## 🎯 Testing Best Practices

- ✅ **Test one thing per test** - Single responsibility
- ✅ **Use descriptive test names** - Clearly describe what is tested
- ✅ **Follow AAA pattern** - Arrange, Act, Assert
- ✅ **Mock external dependencies** - Isolate what you're testing
- ✅ **Test edge cases** - Boundary conditions, null values
- ✅ **Use faker/fixtures** - Generate test data consistently
- ✅ **Test behavior, not implementation** - Avoid testing private methods
- ✅ **Keep tests DRY** - Use setUp and tearDown
- ✅ **Run tests frequently** - Before committing code
- ✅ **Aim for 80%+ coverage** - But prioritize important paths

---

## 🔧 Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/features/auth/domain/usecases/login_usecase_test.dart

# Run tests matching pattern
flutter test --name="LoginCubit"

# Watch mode (re-run on changes)
flutter test --watch

# Generate coverage report (requires lcov)
genhtml coverage/lcov.info -o coverage/html
```

**Next**: Read [Layer 7: Security](../7_security/index.md)
