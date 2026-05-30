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

---

## 🔐 Authentication Flows

### Flow 1 — Email / Password Login

```
LoginForm (UI)
  │ user nhập email + password, bấm "Đăng nhập"
  ▼
LoginCubit.login(email, password)
  │ emit LoginLoading
  ▼
LoginUsecase.call(email, password)
  ▼
AuthRepositoryImpl.login()
  ▼
AuthRemoteDatasource.login()
  │ POST /api/auth/login  →  Dart Frog backend
  │                       →  Supabase Auth signInWithPassword
  │ ← { access_token (JWT 8h), refresh_token, user }
  ▼
LoginResponseModel.toEntity() → UserEntity
  ▼
_saveUserSession()
  │ SecureStorage: token, refreshToken, userId, email, name, provider
  ▼
_upsertUserToDb()                              ← ⭐ NEW
  │ supabase.rpc('upsert_current_user')
  │ → PostgreSQL function dùng auth.uid() từ JWT
  │ → UPSERT public."user" (id, email, display_name, provider, role)
  │ → trả về user JSON
  ▼
LoginCubit emit LoginSuccess(user)
  ▼
BlocListener → navigate to /home
```

---

### Flow 2 — Google OAuth (Web)

> Khác biệt với Mobile: Web dùng redirect, không dùng `google_sign_in.signIn()`

```
LoginForm (UI)
  │ bấm "Đăng nhập bằng Google"
  ▼
LoginCubit.signInWithGoogle()
  │ emit LoginLoading
  ▼
LoginUsecase.signInWithGoogle()
  ▼
AuthRepositoryImpl.signInWithGoogle()
  ▼
AuthRemoteDatasource._signInWithGoogleWeb()
  │ kIsWeb == true
  │ supabase.auth.signInWithOAuth(
  │   OAuthProvider.google,
  │   redirectTo: 'http://localhost:3000'
  │ )
  │ → Browser redirect đến accounts.google.com
  │
  │ ⚠️ throw OAuthRedirectException  ← sentinel, không phải lỗi thật
  ▼
LoginCubit catches OAuthRedirectException
  │ giữ nguyên LoginLoading (không emit Failure)
  │
  │ [Browser: user chọn tài khoản Google]
  │ [Redirect về: http://localhost:3000?code=xxxx]
  │ [supabase_flutter tự exchange code → session]
  │
  ▼
LoginCubit._authSub (onAuthStateChange stream)
  │ event: AuthChangeEvent.signedIn
  │ session != null
  ▼
supabase.rpc('upsert_current_user')            ← ⭐ NEW
  │ JWT từ session → auth.uid() → UPSERT public."user"
  │ ⚠️ Lý do dùng RPC thay vì chỉ trigger:
  │   trigger chỉ chạy INSERT (user mới)
  │   RPC chạy mỗi lần login (kể cả returning user)
  ▼
emit LoginSuccess(UserEntity từ session)
  ▼
BlocListener → navigate to /home
```

---

### Flow 3 — Google OAuth (Mobile: Android / iOS)

```
LoginCubit.signInWithGoogle()
  │ emit LoginLoading
  ▼
AuthRemoteDatasource._signInWithGoogleMobile()
  │ kIsWeb == false
  │
  │ GoogleSignIn(serverClientId: googleWebClientId)
  │   .signIn() → Native Google picker UI
  │
  │ googleUser.authentication
  │   → idToken (JWT từ Google, signed for serverClientId)
  │   → accessToken
  ▼
supabase.auth.signInWithIdToken(
  provider: google,
  idToken:  <Google JWT>,
  accessToken: <OAuth token>
)
  │ Supabase verify idToken với Google public keys
  │ ← session { access_token (JWT 8h), refresh_token }
  ▼
_sessionToModel() → LoginResponseModel → UserEntity
  ▼
_saveUserSession() → SecureStorage
  ▼
_upsertUserToDb()                              ← ⭐ NEW
  │ supabase.rpc('upsert_current_user')
  ▼
emit LoginSuccess(user)
```

---

### Flow 4 — Apple Sign-In (Mobile)

```
LoginCubit.signInWithApple()
  ▼
AuthRemoteDatasource.signInWithApple()
  │ _generateNonce() → rawNonce
  │ _sha256ofString(rawNonce) → hashedNonce
  │
  │ SignInWithApple.getAppleIDCredential(nonce: hashedNonce)
  │   → Native Apple ID UI
  │   → credential.identityToken (Apple JWT)
  ▼
supabase.auth.signInWithIdToken(
  provider: apple,
  idToken:  <Apple JWT>,
  nonce:    rawNonce   ← Supabase verify hash match
)
  ▼
_sessionToModel() → UserEntity → _saveUserSession()
  ▼
_upsertUserToDb()                              ← ⭐ NEW
  │ supabase.rpc('upsert_current_user')
  ▼
emit LoginSuccess(user)
```

---

### Flow 7 — Register + OTP Email Verification

```
RegisterForm (UI)  /register
  │ display_name, email, password, confirm_password, terms ✓
  ▼
RegisterCubit.register()  →  SignUpUsecase  →  AuthRepositoryImpl.signUp()
  ▼
AuthRemoteDatasource.signUp()
  │ supabase.auth.signUp(email, password, data:{full_name})
  │ Supabase gửi email OTP 6 chữ số (hết hạn sau 3600s)
  │ ← { user (unconfirmed), session: null }
  ▼
RegisterCubit emit RegisterSuccess(email)
  ▼
Navigate → /verify-otp?email=...

────────────────────────────────────────

VerifyOtpPage  /verify-otp?email=...
  │ Hiển thị 6 box nhập OTP
  │ Auto-focus, auto-submit khi đủ 6 số
  │ Countdown resend 60 giây
  ▼
VerifyOtpCubit.verify(email, token)
  ▼
VerifyOtpUsecase  →  AuthRepositoryImpl.verifyOtp()
  ▼
AuthRemoteDatasource.verifyOtp()
  │ supabase.auth.verifyOTP(
  │   email: email,
  │   token: '123456',
  │   type: OtpType.signup
  │ )
  │ ← session { access_token (JWT 8h), refresh_token }
  ▼
_saveUserSession() → SecureStorage
  ▼
_upsertUserToDb() → rpc('upsert_current_user')
  │ UPSERT public."user"
  ▼
VerifyOtpCubit emit VerifyOtpSuccess(user)
  ▼
Navigate → /home

────────────────────────────────────────

Resend OTP flow:
  User bấm "Gửi lại" (sau 60s)
  ▼
VerifyOtpCubit.resend(email)
  ▼
AuthRemoteDatasource.resendOtp()
  │ supabase.auth.resend(type: OtpType.signup, email: email)
  ▼
ResendOtpSuccess → countdown reset về 60s
```

**RegisterState diagram:**
```
RegisterInitial
  │ register()
  ▼
RegisterLoading
  ├─ success ▶ RegisterSuccess(email)  → navigate /verify-otp
  └─ failure ▶ RegisterFailure(msg)    → inline error
```

**VerifyOtpState diagram:**
```
VerifyOtpInitial
  │ verify(email, token)
  ├─▶ VerifyOtpLoading
  │     ├─ success ▶ VerifyOtpSuccess(user) → navigate /home
  │     └─ failure ▶ VerifyOtpFailure(msg)  → clear OTP boxes
  │
  │ resend(email)
  ├─▶ ResendOtpLoading
  │     ├─ success ▶ ResendOtpSuccess → countdown reset 60s
  │     └─ failure ▶ VerifyOtpFailure
```

**Client-side validation trước khi submit Register:**
| Field | Rule |
|-------|------|
| display_name | Required, ≥ 2 ký tự |
| email | Required, đúng format |
| password | Required, ≥ 6 ký tự |
| confirm_password | Phải khớp với password |
| terms | Bắt buộc tick |
| Blur validation | Lỗi hiện khi rời field, không cần chờ submit |

**Password strength indicator** (5 mức):
- Level 1: ≥ 6 ký tự
- Level 2: ≥ 10 ký tự
- Level 3: Có chữ hoa
- Level 4: Có số
- Level 5: Có ký tự đặc biệt `!@#$%^&*()`

---

### Flow 5 — Token Lifecycle (JWT 8 giờ)

```
Login thành công
  │
  ├─ access_token  (JWT, exp = 8h)   → SecureStorage
  └─ refresh_token (long-lived)      → SecureStorage

App khởi động lại / getCurrentUser()
  │
  ├─ Supabase session còn hạn?
  │   YES → trả về UserEntity từ session (supabase_flutter auto-refresh)
  │   NO  ─┐
  │        ▼
  │   SecureStorage có token?
  │   YES → _isTokenExpired(token)?
  │          NO  → trả về UserEntity
  │          YES → _clearUserSession() → user phải login lại
  │   NO  → return null (unauthenticated)
  │
  └─ supabase_flutter tự dùng refresh_token khi access_token hết hạn
     (transparent, không cần xử lý thủ công)
```

---

### Flow 6 — User Persistence (RPC + Trigger)

> ⚠️ **Tại sao cần cả 2?**
> - `trigger on_auth_user_created`: chỉ chạy **1 lần** khi user mới INSERT vào `auth.users`
> - `rpc('upsert_current_user')`: chạy **mỗi lần login** → đảm bảo returning user luôn được sync
>
> Root cause lỗi cũ: Google OAuth returning user không trigger INSERT → không lưu vào `public.user`

```
Mỗi lần login thành công (bất kỳ provider nào)
  │
  ▼ Flutter gọi: supabase.rpc('upsert_current_user')
  │
  ▼ PostgreSQL function public.upsert_current_user()
  │   security definer — chạy với quyền owner
  │   auth.uid() → lấy user_id từ JWT của request
  │   query auth.users WHERE id = auth.uid()
  │     → email, raw_user_meta_data, raw_app_meta_data
  │
  ▼ UPSERT public."user"
       id           = auth.uid()
       email        = auth.users.email
       display_name = full_name > name > email prefix > 'Người dùng'
       provider     = 'google' | 'apple' | 'email' | 'microsoft'
       role         = 'fan' (default, không overwrite nếu đã là admin)
       created_at   = now()
  │
  │ ON CONFLICT (id) DO UPDATE
  │   email        = mới nhất
  │   display_name = giữ nguyên nếu user đã custom
  │   provider     = cập nhật
  │
  ▼ return JSON { id, email, display_name, provider, role, avatar_url }

[Trigger on_auth_user_created — vẫn giữ làm safety net]
  Supabase Auth (auth.users)
    │ INSERT (user mới đăng ký)
    ▼ trigger → public.handle_new_user()
    ▼ UPSERT public."user" — chạy trước Flutter RPC
```

**RLS trên `public.user`:**
```
SELECT  → user chỉ đọc được row của mình (auth.uid() = id)
UPDATE  → user chỉ sửa được row của mình
ALL     → service_role có full quyền (backend Dart Frog)
```

---

### State Diagram — LoginCubit

```
         ┌─────────────┐
         │ LoginInitial │ ◄──── reset()
         └──────┬──────┘
                │ login() / signInWithGoogle() / signInWithApple()
                ▼
         ┌─────────────┐
         │ LoginLoading │
         └──────┬──────┘
         ┌──────┴──────────────────┐
         │                         │
         ▼                         ▼
  ┌─────────────┐         ┌──────────────────┐
  │LoginSuccess │         │  LoginFailure     │
  │(UserEntity) │         │  (message: String)│
  └─────────────┘         └──────────────────┘
         │                         │
   navigate /home            show error UI
                               retry → LoginInitial
```

---

### Files liên quan — Auth Flow

| File | Layer | Vai trò |
|------|-------|---------|
| `login_page.dart` | Presentation | Split-screen UI, BlocListener navigate |
| `login_form.dart` | Presentation | SSO buttons (Apple→Google→Microsoft), floating label form |
| `login_cubit.dart` | Presentation | State + `onAuthStateChange` web listener + gọi RPC upsert |
| `login_state.dart` | Presentation | Initial / Loading / Success / Failure |
| `login_usecase.dart` | Domain | Orchestrate email / google / apple |
| `auth_repository.dart` | Domain | Interface |
| `auth_repository_impl.dart` | Data | Session save/clear, `_upsertUserToDb()`, JWT decode, getCurrentUser |
| `auth_remote_datasource.dart` | Data | HTTP, GoogleSignIn (web: `clientId` / mobile: `serverClientId`), Apple SDK, Supabase Auth |
| `oauth_redirect_exception.dart` | Core | Sentinel cho web OAuth redirect (không phải lỗi thật) |
| `app_constants.dart` | Core | `googleWebClientId`, `supabaseUrl`, storage keys |
| `injection_container.dart` | Core/DI | `GoogleSignIn(clientId: kIsWeb ? ... : null, serverClientId: ...)` |
| `003_auth_trigger.sql` | DB | Trigger `on_auth_user_created` + `handle_new_user()` + RLS |
| `004_upsert_user_rpc.sql` | DB | RPC `upsert_current_user()` — gọi mỗi lần login |
| `register_page.dart` | Presentation | Split-screen UI, success dialog → navigate /login |
| `register_form.dart` | Presentation | Floating fields, password strength, terms checkbox |
| `register_cubit.dart` | Presentation | RegisterLoading/Success/Failure states |
| `register_state.dart` | Presentation | RegisterInitial/Loading/Success(email)/Failure |
| `sign_up_usecase.dart` | Domain | Orchestrate signUp call |
| `verify_otp_usecase.dart` | Domain | verify() + resend() |
| `verify_otp_cubit.dart` | Presentation | VerifyOtp/Resend states |
| `verify_otp_state.dart` | Presentation | Initial/Loading/Success/Failure/ResendLoading |
| `verify_otp_page.dart` | Presentation | 6-box OTP UI, countdown resend 60s |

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

---

## 🏸 Flow 8: Match Entry (Lên Lịch Trận Đấu)

**Trigger**: User nhấn "Lên lịch trận" trên NavBar của HomePage → navigate `/matches/new`

### Flow tổng quan

```
HomePage NavBar
    │
    ▼ context.go('/matches/new')
MatchEntryPage (BlocProvider<MatchEntryCubit>)
    │
    ├─ initState() → cubit.init()
    │       ↓
    │   GetCourtsUsecase → MatchRepository → MatchRemoteDatasource
    │       ↓ rpc('get_courts_list')
    │   Supabase → List<CourtEntity>
    │       ↓
    │   emit(ready, courtOptions: [...])
    │
    ├─ User search player → cubit.searchPlayers(query)
    │       ↓
    │   GetPlayersUsecase → rpc('get_players_list', search_query)
    │       ↓
    │   emit(playerOptions: [...])
    │
    ├─ User chọn player A/B → cubit.selectPlayerA/B(player)
    │       ↓ emit(playerA: ..., playerOptions: [])
    │
    ├─ User điền form (discipline, round, court, date, time, format, toggles)
    │       ↓ emit(field updated) → LivePreviewCard cập nhật ngay
    │
    └─ User nhấn "Công bố" / "Lưu nháp"
            ↓
        cubit.submit(publish: true/false)
            ↓
        CreateMatchUsecase → MatchRepository → MatchRemoteDatasource
            ↓ rpc('create_match', {...})
            ↓
        [Success] emit(MatchEntryStatus.success, createdMatchId)
            ↓ BlocListener → SnackBar + context.go('/home')
        [Failure] emit(MatchEntryStatus.failure, errorMessage)
            ↓ BlocListener → SnackBar lỗi
```

### State diagram — MatchEntryCubit

```
initial
  │ init()
  ▼
loading ──────────── [getCourts fails]
  │                          │
  │ [courts loaded]          ▼
  ▼                        ready (courts=[])
ready ◄──────────────────────┘
  │
  │ submit(publish)
  ▼
submitting
  │
  ├──[success]──► success → navigate /home
  └──[failure]──► failure → show error snackbar → back to ready
```

### Responsive layout

| Breakpoint | Layout |
|-----------|--------|
| `>= 1100px` | 2 cột: Form trái (flex 13) + Preview phải sticky (flex 9) |
| `768–1099px` | 1 cột: Form full width, Preview ẩn |
| `< 768px` | 1 cột + Preview bottom sheet (animated slide up) |

### Files liên quan

| File | Layer | Vai trò |
|------|-------|---------|
| `features/match/presentation/pages/match_entry_page.dart` | Presentation | UI 4 sections + live preview + submit bar |
| `features/match/presentation/cubit/match_entry_cubit.dart` | Presentation | State logic, search debounce, submit |
| `features/match/presentation/cubit/match_entry_state.dart` | Presentation | Form state + validation |
| `features/match/domain/repositories/match_repository.dart` | Domain | Interface |
| `features/match/domain/usecases/get_players_usecase.dart` | Domain | Search players |
| `features/match/domain/usecases/get_courts_usecase.dart` | Domain | Load courts |
| `features/match/domain/usecases/create_match_usecase.dart` | Domain | Create match |
| `features/match/data/repositories/match_repository_impl.dart` | Data | Implementation |
| `features/match/data/datasources/match_remote_datasource.dart` | Data | Supabase RPCs |
| `features/tournament/domain/entities/match_entity.dart` | Domain | MatchEntity, Discipline, MatchRound, MatchSession |
| `backend/supabase/migrations/005_match_entry_rpcs.sql` | Backend | RPCs: get_players_list, get_courts_list, create_match, get_schedule_stats |

### Validation logic

```dart
bool get isValid => playerA != null && playerB != null && court != null;
// Nút "Công bố" disabled nếu !isValid
// "Lưu nháp" luôn enabled (publish=false, không cần validation đầy đủ)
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
