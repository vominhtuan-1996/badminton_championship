# Layer 3: Flow - Data Flow, Routing & State Management

## 🔄 Data Flow (Clean Architecture)

### Request → Response Flow

```
User Action (UI)
        ↓
Presentation Layer (Page, Widget, Cubit)
        ↓
BLoC/Cubit (State Management)
        ↓
Domain Layer (UseCase)
        ↓
Data Layer (Repository)
        ↓
Network/Local (DataSource)
        ↓
External API / Local Storage
        ↓
Response back through layers
        ↓
Update UI State
```

### Example: Login Flow

```
1. User enters email & password
   ↓
2. User taps "Login" button
   ↓
3. LoginForm calls cubit.login(email, password)
   ↓
4. LoginCubit emits LoginLoading state
   ↓
5. LoginCubit calls LoginUsecase.execute(email, password)
   ↓
6. LoginUsecase calls repository.login(email, password)
   ↓
7. Repository calls AuthRemoteDatasource.login(...)
   ↓
8. Datasource makes HTTP POST request to /api/auth/login
   ↓
9. Server responds with token & user data
   ↓
10. Response flows back up: Datasource → Repository → Usecase → Cubit
   ↓
11. Cubit emits LoginSuccess(user) state
   ↓
12. LoginPage BlocListener catches success state
   ↓
13. Navigate to home page or show success snackbar
```

---

## 🛣️ Routing (GoRouter)

### Route Configuration

```dart
// main.dart
final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      redirect: (context, state) {
        // Check auth status and redirect
        final isAuthenticated = /* check auth */;
        return isAuthenticated ? '/home' : '/login';
      },
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'tournament/:id',
          builder: (context, state) {
            final id = state.pathParameters['id'];
            return TournamentDetailPage(id: id!);
          },
        ),
      ],
    ),
  ],
);
```

### Navigating Between Pages

```dart
// Push new page
context.push('/login');

// Replace current page
context.go('/home');

// Pop with result
context.pop(result);

// With parameters
context.push('/tournament/${tournament.id}');

// With query parameters
context.push('/search?q=badminton&sort=date');
```

### Route Structure
```
/                      → Root (redirect)
├── /login            → Login page
├── /signup           → Signup page
├── /home             → Home page
│   ├── /tournament   → Tournament list
│   │   └── :id       → Tournament detail
│   ├── /player       → Player list
│   │   └── :id       → Player detail
│   ├── /match        → Match list
│   │   └── :id       → Match detail
│   ├── /schedule     → Schedule
│   └── /profile      → User profile
├── /settings         → Settings
└── /404              → Not found
```

---

## 🎛️ State Management (BLoC/Cubit)

### Cubit Pattern (Simpler)

```dart
// login_state.dart
abstract class LoginState extends Equatable {
  const LoginState();
}

class LoginInitial extends LoginState {
  const LoginInitial();

  @override
  List<Object?> get props => [];
}

class LoginLoading extends LoginState {
  const LoginLoading();

  @override
  List<Object?> get props => [];
}

class LoginSuccess extends LoginState {
  final UserEntity user;
  const LoginSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

class LoginFailure extends LoginState {
  final String message;
  const LoginFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// login_cubit.dart
class LoginCubit extends Cubit<LoginState> {
  final LoginUsecase _loginUsecase;

  LoginCubit(this._loginUsecase) : super(const LoginInitial());

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(const LoginLoading());
    
    try {
      final user = await _loginUsecase(
        email: email,
        password: password,
      );
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }

  void reset() {
    emit(const LoginInitial());
  }
}
```

### BLoC Pattern (More Complex)

```dart
// tournament_event.dart
abstract class TournamentEvent extends Equatable {
  const TournamentEvent();
}

class GetTournamentsEvent extends TournamentEvent {
  const GetTournamentsEvent();

  @override
  List<Object?> get props => [];
}

class CreateTournamentEvent extends TournamentEvent {
  final Tournament tournament;
  const CreateTournamentEvent(this.tournament);

  @override
  List<Object?> get props => [tournament];
}

// tournament_state.dart
abstract class TournamentState extends Equatable {
  const TournamentState();
}

class TournamentInitial extends TournamentState {
  const TournamentInitial();

  @override
  List<Object?> get props => [];
}

class TournamentLoading extends TournamentState {
  const TournamentLoading();

  @override
  List<Object?> get props => [];
}

class TournamentLoaded extends TournamentState {
  final List<Tournament> tournaments;
  const TournamentLoaded(this.tournaments);

  @override
  List<Object?> get props => [tournaments];
}

class TournamentFailure extends TournamentState {
  final String message;
  const TournamentFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// tournament_bloc.dart
class TournamentBloc extends Bloc<TournamentEvent, TournamentState> {
  final GetTournamentsUsecase _getTournamentsUsecase;
  final CreateTournamentUsecase _createTournamentUsecase;

  TournamentBloc({
    required GetTournamentsUsecase getTournamentsUsecase,
    required CreateTournamentUsecase createTournamentUsecase,
  })  : _getTournamentsUsecase = getTournamentsUsecase,
        _createTournamentUsecase = createTournamentUsecase,
        super(const TournamentInitial()) {
    on<GetTournamentsEvent>(_onGetTournaments);
    on<CreateTournamentEvent>(_onCreateTournament);
  }

  Future<void> _onGetTournaments(
    GetTournamentsEvent event,
    Emitter<TournamentState> emit,
  ) async {
    emit(const TournamentLoading());
    try {
      final tournaments = await _getTournamentsUsecase();
      emit(TournamentLoaded(tournaments));
    } catch (e) {
      emit(TournamentFailure(e.toString()));
    }
  }

  Future<void> _onCreateTournament(
    CreateTournamentEvent event,
    Emitter<TournamentState> emit,
  ) async {
    try {
      await _createTournamentUsecase(event.tournament);
      // Reload tournaments
      add(const GetTournamentsEvent());
    } catch (e) {
      emit(TournamentFailure(e.toString()));
    }
  }
}
```

### Using Cubit in UI

```dart
// login_page.dart
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: BlocListener<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            context.go('/home');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Login successful')),
            );
          }
          if (state is LoginFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: const LoginForm(),
      ),
    );
  }
}

// login_form.dart
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          const SizedBox(height: 24),
          BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) {
              return ElevatedButton(
                onPressed: state is LoginLoading
                    ? null
                    : () {
                        context.read<LoginCubit>().login(
                          email: _emailController.text,
                          password: _passwordController.text,
                        );
                      },
                child: state is LoginLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Login'),
              );
            },
          ),
        ],
      ),
    );
  }
}
```

---

## 🔗 Dependency Injection Flow

```dart
// core/di/injection_container.dart
void setupDependencies() {
  final getIt = GetIt.instance;

  // 1. Register Core Dependencies
  getIt.registerSingleton<DioClient>(DioClient());
  getIt.registerSingleton<FlutterSecureStorage>(
    const FlutterSecureStorage(),
  );

  // 2. Register DataSources
  getIt.registerSingleton<AuthRemoteDatasource>(
    AuthRemoteDatasource(getIt<DioClient>()),
  );

  // 3. Register Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      remoteDatasource: getIt<AuthRemoteDatasource>(),
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );

  // 4. Register UseCases
  getIt.registerSingleton<LoginUsecase>(
    LoginUsecase(getIt<AuthRepository>()),
  );

  // 5. Register Cubits/Blocs (as Factory, not Singleton)
  getIt.registerFactory<LoginCubit>(
    () => LoginCubit(getIt<LoginUsecase>()),
  );
}

// main.dart
void main() {
  setupDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: GoRouter(...),
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => GetIt.instance<LoginCubit>(),
            ),
          ],
          child: child!,
        );
      },
    );
  }
}
```

---

## 🎯 Flow Best Practices

- ✅ Unidirectional data flow (bottom-up)
- ✅ Emit states for every async operation (Loading, Success, Failure)
- ✅ Use Equatable to prevent unnecessary rebuilds
- ✅ Register factories for Cubits/Blocs (not singletons)
- ✅ Use BlocListener for side effects (navigation, snackbars)
- ✅ Use BlocBuilder for UI updates
- ✅ Keep state management logic in Cubit, not in widgets

**Next**: Read [Layer 4: Business Logic](../4_business_logic/index.md)
