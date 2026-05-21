# Layer 4: Business Logic - Core Algorithms & Rules

## 📋 Business Logic Definition

**Business Logic** = The rules and processes that define how data is manipulated and processed.

Located in:
- **Domain Layer** (Pure business rules, independent of implementation)
- **UseCase** (Specific business operations)
- **Repository** (Data persistence and retrieval logic)
- **Services** (Reusable business processes)

---

## 🎯 Authentication Business Logic

### 1. Login UseCase

```dart
// domain/usecases/login_usecase.dart
class LoginUsecase {
  final AuthRepository repository;

  LoginUsecase(this.repository);

  Future<UserEntity> call({
    required String email,
    required String password,
  }) async {
    // Business Rules:
    // 1. Validate email format
    // 2. Validate password length
    // 3. Call repository to authenticate
    // 4. Store user session
    // 5. Return user entity or throw exception

    if (!_isValidEmail(email)) {
      throw InvalidEmailException('Invalid email format');
    }

    if (!_isValidPassword(password)) {
      throw InvalidPasswordException('Password must be at least 6 characters');
    }

    final user = await repository.login(
      email: email,
      password: password,
    );

    return user;
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    return emailRegex.hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return password.length >= 6;
  }
}
```

### 2. Repository Implementation

```dart
// data/repositories/auth_repository_impl.dart
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.secureStorage,
  });

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Make API request
      final loginResponse = await remoteDatasource.login(
        email: email,
        password: password,
      );

      // 2. Convert model to entity
      final userEntity = loginResponse.toEntity();

      // 3. Save token to secure storage
      await secureStorage.write(
        key: 'auth_token',
        value: loginResponse.token,
      );

      // 4. Save user info
      await secureStorage.write(
        key: 'user_id',
        value: userEntity.id,
      );

      return userEntity;
    } on DioException catch (e) {
      throw ApiException(e.message ?? 'Network error');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      // Call logout endpoint
      await remoteDatasource.logout();
      
      // Clear stored data
      await secureStorage.delete(key: 'auth_token');
      await secureStorage.delete(key: 'user_id');
      await secureStorage.delete(key: 'user_email');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final userId = await secureStorage.read(key: 'user_id');
      if (userId == null) return null;

      return UserEntity(
        id: userId,
        email: await secureStorage.read(key: 'user_email') ?? '',
        token: await secureStorage.read(key: 'auth_token') ?? '',
      );
    } catch (e) {
      return null;
    }
  }
}
```

---

## 🏆 Tournament Business Logic

### 1. Create Tournament UseCase

```dart
// domain/usecases/create_tournament_usecase.dart
class CreateTournamentUsecase {
  final TournamentRepository repository;

  CreateTournamentUsecase(this.repository);

  Future<TournamentEntity> call({
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    required int maxPlayers,
  }) async {
    // Business Rules:
    // 1. Validate tournament name
    // 2. Validate dates (end date > start date)
    // 3. Validate player count
    // 4. Create tournament in repository
    // 5. Return created tournament

    if (name.isEmpty) {
      throw InvalidTournamentException('Tournament name cannot be empty');
    }

    if (endDate.isBefore(startDate)) {
      throw InvalidTournamentException('End date must be after start date');
    }

    if (maxPlayers < 2) {
      throw InvalidTournamentException('Tournament must have at least 2 players');
    }

    final tournament = TournamentEntity(
      name: name,
      startDate: startDate,
      endDate: endDate,
      maxPlayers: maxPlayers,
      createdAt: DateTime.now(),
    );

    return await repository.createTournament(tournament);
  }
}
```

### 2. Match Scheduling Logic

```dart
// services/match_scheduler_service.dart
class MatchSchedulerService {
  /// Generates match schedule for round-robin tournament
  List<MatchEntity> generateRoundRobinSchedule(
    List<PlayerEntity> players,
  ) {
    if (players.length < 2) {
      throw InvalidScheduleException('Need at least 2 players');
    }

    final matches = <MatchEntity>[];
    final playerCount = players.length;

    // Round-robin algorithm: every player plays every other player once
    for (int i = 0; i < playerCount - 1; i++) {
      for (int j = i + 1; j < playerCount; j++) {
        matches.add(
          MatchEntity(
            player1: players[i],
            player2: players[j],
            scheduledDate: _calculateMatchDate(i, j, playerCount),
          ),
        );
      }
    }

    return matches;
  }

  DateTime _calculateMatchDate(int round, int index, int playerCount) {
    // Calculate scheduling based on round and index
    final daysPerRound = 1;
    final baseDate = DateTime.now().add(const Duration(days: 1));
    return baseDate.add(Duration(days: round * daysPerRound));
  }

  /// Calculates standings based on match results
  List<PlayerStanding> calculateStandings(
    List<PlayerEntity> players,
    List<MatchResult> matchResults,
  ) {
    final standings = <String, PlayerStanding>{};

    // Initialize standings for each player
    for (final player in players) {
      standings[player.id] = PlayerStanding(
        player: player,
        wins: 0,
        losses: 0,
        points: 0,
      );
    }

    // Update standings based on match results
    for (final result in matchResults) {
      if (result.winnerId != null) {
        standings[result.winnerId]!.wins++;
        standings[result.loserId]!.losses++;
        standings[result.winnerId]!.points += 2; // 2 points per win
      } else {
        // Draw
        standings[result.player1Id]!.points += 1;
        standings[result.player2Id]!.points += 1;
      }
    }

    // Sort by points (descending)
    final sortedStandings = standings.values.toList()
      ..sort((a, b) => b.points.compareTo(a.points));

    return sortedStandings;
  }
}

class PlayerStanding extends Equatable {
  final PlayerEntity player;
  final int wins;
  final int losses;
  final int points;

  const PlayerStanding({
    required this.player,
    required this.wins,
    required this.losses,
    required this.points,
  });

  @override
  List<Object?> get props => [player, wins, losses, points];
}
```

---

## 💾 Data Validation Business Logic

### Input Validators

```dart
// domain/validators/validators.dart
class Validators {
  static const emailRegex = 
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  
  static const passwordMinLength = 6;
  static const playerNameMinLength = 2;
  static const tournamentNameMinLength = 3;

  static bool isValidEmail(String email) {
    return RegExp(emailRegex).hasMatch(email);
  }

  static bool isValidPassword(String password) {
    return password.length >= passwordMinLength;
  }

  static bool isValidName(String name) {
    return name.isNotEmpty && name.length >= playerNameMinLength;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!isValidEmail(value)) {
      return 'Invalid email format';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (!isValidPassword(value)) {
      return 'Password must be at least $passwordMinLength characters';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (!isValidName(value)) {
      return 'Name must be at least $playerNameMinLength characters';
    }
    return null;
  }
}
```

---

## 🔐 Token Management Business Logic

```dart
// domain/services/token_service.dart
class TokenService {
  final FlutterSecureStorage _secureStorage;
  final Duration _tokenExpireDuration = const Duration(hours: 24);

  TokenService(this._secureStorage);

  /// Save authentication token
  Future<void> saveToken(String token) async {
    await _secureStorage.write(
      key: 'auth_token',
      value: token,
    );
    await _secureStorage.write(
      key: 'token_created_at',
      value: DateTime.now().toIso8601String(),
    );
  }

  /// Get stored token
  Future<String?> getToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  /// Check if token is expired
  Future<bool> isTokenExpired() async {
    final createdAtStr = await _secureStorage.read(key: 'token_created_at');
    if (createdAtStr == null) return true;

    final createdAt = DateTime.parse(createdAtStr);
    final expiryTime = createdAt.add(_tokenExpireDuration);
    
    return DateTime.now().isAfter(expiryTime);
  }

  /// Clear token
  Future<void> clearToken() async {
    await _secureStorage.delete(key: 'auth_token');
    await _secureStorage.delete(key: 'token_created_at');
  }
}
```

---

## 📊 Error Handling Business Logic

### Custom Exceptions

```dart
// domain/exceptions/exceptions.dart
abstract class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

class AuthException extends AppException {
  AuthException(super.message);
}

class InvalidEmailException extends AppException {
  InvalidEmailException(super.message);
}

class InvalidPasswordException extends AppException {
  InvalidPasswordException(super.message);
}

class InvalidTournamentException extends AppException {
  InvalidTournamentException(super.message);
}

class InvalidScheduleException extends AppException {
  InvalidScheduleException(super.message);
}

class ApiException extends AppException {
  final int? statusCode;
  
  ApiException(super.message, {this.statusCode});
}

class NetworkException extends AppException {
  NetworkException(super.message);
}

class UnknownException extends AppException {
  UnknownException(super.message);
}
```

### Exception Handling

```dart
// Common pattern in repositories
Future<T> _executeWithErrorHandling<T>(
  Future<T> Function() operation,
) async {
  try {
    return await operation();
  } on DioException catch (e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      throw NetworkException('Connection timeout');
    }
    if (e.response?.statusCode == 401) {
      throw AuthException('Unauthorized');
    }
    if (e.response?.statusCode == 404) {
      throw ApiException('Not found', statusCode: 404);
    }
    throw ApiException(e.message ?? 'Network error');
  } on AppException {
    rethrow;
  } catch (e) {
    throw UnknownException(e.toString());
  }
}
```

---

## 🎯 Business Logic Best Practices

- ✅ Keep business logic in **Domain Layer** (UseCase, Services)
- ✅ Validate inputs before processing
- ✅ Use custom exceptions for different error cases
- ✅ Make business logic **testable** (no dependencies on framework)
- ✅ Document complex algorithms
- ✅ Use **pure functions** when possible
- ✅ Separate concerns (validation, calculation, persistence)
- ✅ Handle errors gracefully

**Next**: Read [Layer 5: API Integration](../5_api_integration/index.md)
