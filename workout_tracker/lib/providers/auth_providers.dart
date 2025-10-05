import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:workout_tracker/services/auth_service.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/user.dart';
import 'package:workout_tracker/models/user_preferences.dart';

/// Provider for the database instance
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Database provider must be overridden in main.dart');
});

/// Provider for FirebaseAuth instance
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Provider for GoogleSignIn instance
final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn();
});

/// Provider for AuthService
final authServiceProvider = Provider<AuthService>((ref) {
  final database = ref.watch(databaseProvider);
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  final googleSignIn = ref.watch(googleSignInProvider);

  return AuthService(
    database: database,
    firebaseAuth: firebaseAuth,
    googleSignIn: googleSignIn,
  );
});

/// Provider for current authentication state
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

/// Provider for current authenticated user
final currentUserProvider = Provider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.currentUser;
});

/// Provider for authentication status
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.isAuthenticated;
});

/// Provider for current user with preferences from local database
final currentUserWithPreferencesProvider = FutureProvider<UserWithPreferences?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getCurrentUserWithPreferences();
});

/// Provider for user preferences
final userPreferencesProvider = FutureProvider<UserPreference?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  final currentUser = authService.currentUser;

  if (currentUser == null) return null;

  return await authService.getUserPreferences(currentUser.uid);
});

/// Auth state notifier for managing authentication actions
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState.initial());

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();

    try {
      final result = await _authService.signInWithGoogle();

      if (result.success) {
        state = AuthState.authenticated(
          user: result.user,
          message: result.message,
        );
      } else {
        state = AuthState.error(
          message: result.message,
          error: result.error,
        );
      }
    } catch (e) {
      state = AuthState.error(
        message: 'Failed to sign in with Google',
        error: e.toString(),
      );
    }
  }

  /// Sign in anonymously
  Future<void> signInAnonymously() async {
    state = const AuthState.loading();

    try {
      final result = await _authService.signInAnonymously();

      if (result.success) {
        state = AuthState.authenticated(
          user: result.user,
          message: result.message,
        );
      } else {
        state = AuthState.error(
          message: result.message,
          error: result.error,
        );
      }
    } catch (e) {
      state = AuthState.error(
        message: 'Failed to sign in anonymously',
        error: e.toString(),
      );
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    state = const AuthState.loading();

    try {
      final result = await _authService.signOut();

      if (result.success) {
        state = AuthState.unauthenticated(message: result.message);
      } else {
        state = AuthState.error(
          message: result.message,
          error: result.error,
        );
      }
    } catch (e) {
      state = AuthState.error(
        message: 'Failed to sign out',
        error: e.toString(),
      );
    }
  }

  /// Update user profile
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final result = await _authService.updateUserProfile(
        displayName: displayName,
        photoUrl: photoUrl,
      );

      if (result.success && state.maybeWhen(
        authenticated: (_, __, ___) => true,
        orElse: () => false,
      )) {
        state = AuthState.authenticated(
          user: result.user,
          message: result.message,
        );
      }
    } catch (e) {
      state = AuthState.error(
        message: 'Failed to update profile',
        error: e.toString(),
      );
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      final result = await _authService.sendPasswordResetEmail(email);

      if (result.success) {
        // Keep current state, just notify success
        state.maybeWhen(
          authenticated: (user, message, __) => state = AuthState.authenticated(
            user: user,
            message: result.message,
          ),
          unauthenticated: (message) => state = AuthState.unauthenticated(
            message: result.message,
          ),
          orElse: () => state = AuthState.unauthenticated(
            message: result.message,
          ),
        );
      } else {
        state = AuthState.error(
          message: result.message,
          error: result.error,
        );
      }
    } catch (e) {
      state = AuthState.error(
        message: 'Failed to send password reset email',
        error: e.toString(),
      );
    }
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    state = const AuthState.loading();

    try {
      final result = await _authService.deleteAccount();

      if (result.success) {
        state = AuthState.unauthenticated(message: result.message);
      } else {
        state = AuthState.error(
          message: result.message,
          error: result.error,
        );
      }
    } catch (e) {
      state = AuthState.error(
        message: 'Failed to delete account',
        error: e.toString(),
      );
    }
  }

  /// Reset state to initial
  void reset() {
    state = const AuthState.initial();
  }
}

/// Provider for AuthNotifier
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

/// User preferences notifier for managing user settings
class UserPreferencesNotifier extends StateNotifier<UserPreferencesState> {
  final AuthService _authService;

  UserPreferencesNotifier(this._authService) : super(const UserPreferencesState.loading());

  /// Load user preferences
  Future<void> loadPreferences() async {
    final currentUser = _authService.currentUser;
    if (currentUser == null) {
      state = const UserPreferencesState.unauthenticated();
      return;
    }

    state = const UserPreferencesState.loading();

    try {
      final preferences = await _authService.getUserPreferences(currentUser.uid);

      if (preferences != null) {
        state = UserPreferencesState.loaded(preferences);
      } else {
        state = const UserPreferencesState.error('No preferences found');
      }
    } catch (e) {
      state = UserPreferencesState.error('Failed to load preferences: ${e.toString()}');
    }
  }

  /// Update user preferences
  Future<void> updatePreferences(UserPreferencesTableCompanion updates) async {
    final currentUser = _authService.currentUser;
    if (currentUser == null) return;

    try {
      await _authService.updateUserPreferences(currentUser.uid, updates);

      // Reload preferences after update
      await loadPreferences();
    } catch (e) {
      state = UserPreferencesState.error('Failed to update preferences: ${e.toString()}');
    }
  }

  /// Update theme preference
  Future<void> updateTheme(String theme) async {
    await updatePreferences(UserPreferencesTableCompanion(
      theme: Value(theme),
    ));
  }

  /// Update units preference
  Future<void> updateUnits(String units) async {
    await updatePreferences(UserPreferencesTableCompanion(
      units: Value(units),
    ));
  }

  /// Update default rest time
  Future<void> updateDefaultRestTime(int restTime) async {
    await updatePreferences(UserPreferencesTableCompanion(
      defaultRestTime: Value(restTime),
    ));
  }

  /// Update timer sounds preference
  Future<void> updateTimerSounds(bool enabled) async {
    await updatePreferences(UserPreferencesTableCompanion(
      playTimerSounds: Value(enabled),
    ));
  }

  /// Update show instructions preference
  Future<void> updateShowInstructions(bool enabled) async {
    await updatePreferences(UserPreferencesTableCompanion(
      showInstructions: Value(enabled),
    ));
  }

  /// Update auto-save interval
  Future<void> updateAutoSaveInterval(int interval) async {
    await updatePreferences(UserPreferencesTableCompanion(
      autoSaveInterval: Value(interval),
    ));
  }

  /// Update notifications settings
  Future<void> updateNotifications(String notificationsJson) async {
    await updatePreferences(UserPreferencesTableCompanion(
      notifications: Value(notificationsJson),
    ));
  }
}

/// Provider for UserPreferencesNotifier
final userPreferencesNotifierProvider = StateNotifierProvider<UserPreferencesNotifier, UserPreferencesState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return UserPreferencesNotifier(authService);
});

/// Auth state enum
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Authentication state class
class AuthState {
  final AuthStatus status;
  final User? user;
  final String? message;
  final String? error;

  const AuthState._({
    required this.status,
    this.user,
    this.message,
    this.error,
  });

  const AuthState.initial() : status = AuthStatus.initial, user = null, message = null, error = null;
  const AuthState.loading() : status = AuthStatus.loading, user = null, message = null, error = null;

  const AuthState.authenticated({
    required this.user,
    this.message,
  }) : status = AuthStatus.authenticated, error = null;

  const AuthState.unauthenticated({
    this.message,
  }) : status = AuthStatus.unauthenticated, user = null, error = null;

  const AuthState.error({
    required this.message,
    this.error,
  }) : status = AuthStatus.error, user = null;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
  bool get hasError => status == AuthStatus.error;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthState &&
        other.status == status &&
        other.user == user &&
        other.message == message &&
        other.error == error;
  }

  @override
  int get hashCode {
    return status.hashCode ^
        user.hashCode ^
        message.hashCode ^
        error.hashCode;
  }

  @override
  String toString() {
    return 'AuthState(status: $status, user: $user, message: $message, error: $error)';
  }

  T? when<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(User user, String? message)? authenticated,
    T Function(String? message)? unauthenticated,
    T Function(String message, String? error)? error,
  }) {
    switch (status) {
      case AuthStatus.initial:
        return initial?.call();
      case AuthStatus.loading:
        return loading?.call();
      case AuthStatus.authenticated:
        return authenticated?.call(user!, message);
      case AuthStatus.unauthenticated:
        return unauthenticated?.call(message);
      case AuthStatus.error:
        return error?.call(message!, error);
    }
  }

  T? maybeWhen<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(User user, String? message)? authenticated,
    T Function(String? message)? unauthenticated,
    T Function(String message, String? error)? error,
    T Function()? orElse,
  }) {
    return when(
      initial: initial,
      loading: loading,
      authenticated: authenticated,
      unauthenticated: unauthenticated,
      error: error,
    ) ?? orElse?.call();
  }
}

/// User preferences state class
class UserPreferencesState {
  final UserPreferencesStatus status;
  final UserPreference? preferences;
  final String? error;

  const UserPreferencesState._({
    required this.status,
    this.preferences,
    this.error,
  });

  const UserPreferencesState.loading() : status = UserPreferencesStatus.loading, preferences = null, error = null;
  const UserPreferencesState.unauthenticated() : status = UserPreferencesStatus.unauthenticated, preferences = null, error = null;

  const UserPreferencesState.loaded(UserPreference preferences)
      : status = UserPreferencesStatus.loaded, preferences = preferences, error = null;

  const UserPreferencesState.error(String error)
      : status = UserPreferencesStatus.error, preferences = null, error = error;

  bool get isLoading => status == UserPreferencesStatus.loading;
  bool get isLoaded => status == UserPreferencesStatus.loaded;
  bool get hasError => status == UserPreferencesStatus.error;
  bool get isUnauthenticated => status == UserPreferencesStatus.unauthenticated;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserPreferencesState &&
        other.status == status &&
        other.preferences == preferences &&
        other.error == error;
  }

  @override
  int get hashCode {
    return status.hashCode ^ preferences.hashCode ^ error.hashCode;
  }

  @override
  String toString() {
    return 'UserPreferencesState(status: $status, preferences: $preferences, error: $error)';
  }

  T? when<T>({
    T Function()? loading,
    T Function()? unauthenticated,
    T Function(UserPreference preferences)? loaded,
    T Function(String error)? error,
  }) {
    switch (status) {
      case UserPreferencesStatus.loading:
        return loading?.call();
      case UserPreferencesStatus.unauthenticated:
        return unauthenticated?.call();
      case UserPreferencesStatus.loaded:
        return loaded?.call(preferences!);
      case UserPreferencesStatus.error:
        return error?.call(error!);
    }
  }

  T? maybeWhen<T>({
    T Function()? loading,
    T Function()? unauthenticated,
    T Function(UserPreference preferences)? loaded,
    T Function(String error)? error,
    T Function()? orElse,
  }) {
    return when(
      loading: loading,
      unauthenticated: unauthenticated,
      loaded: loaded,
      error: error,
    ) ?? orElse?.call();
  }
}

/// User preferences status enum
enum UserPreferencesStatus {
  loading,
  unauthenticated,
  loaded,
  error,
}