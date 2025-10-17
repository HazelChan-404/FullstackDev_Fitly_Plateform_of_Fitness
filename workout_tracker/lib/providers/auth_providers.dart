import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mock authentication providers for development without Firebase
/// This replaces the Firebase-based auth providers temporarily

// Mock user data for development
class MockUser {
  final String uid;
  final String email;
  final String name;
  final bool isEmailVerified;

  MockUser({
    required this.uid,
    required this.email,
    required this.name,
    this.isEmailVerified = true,
  });
}

// Mock authentication state
class MockAuthState {
  final MockUser? user;
  final bool isLoading;
  final String? error;

  MockAuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  MockAuthState copyWith({
    MockUser? user,
    bool? isLoading,
    String? error,
  }) {
    return MockAuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Mock authentication service
class MockAuthService {
  // Start with a logged-in mock user for development
  MockAuthState _authState = MockAuthState(
    user: MockUser(
      uid: 'user123',
      email: 'dev@workout-tracker.com',
      name: 'Development User',
    ),
  );

  MockAuthState get authState => _authState;

  Future<void> signInAnonymously() async {
    _authState = _authState.copyWith(
      isLoading: true,
      error: null,
    );

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    _authState = _authState.copyWith(
      user: MockUser(
        uid: 'mock-user-123',
        email: 'dev@workout-tracker.com',
        name: 'Development User',
      ),
      isLoading: false,
    );
  }

  Future<void> signOut() async {
    _authState = _authState.copyWith(
      isLoading: true,
    );

    await Future.delayed(const Duration(milliseconds: 500));

    _authState = MockAuthState(isLoading: false);
  }

  Future<void> signInWithEmail(String email, String password) async {
    _authState = _authState.copyWith(isLoading: true, error: null);

    await Future.delayed(const Duration(seconds: 1));

    // Mock successful sign in
    _authState = _authState.copyWith(
      user: MockUser(
        uid: 'mock-user-${email.hashCode}',
        email: email,
        name: 'Mock User',
      ),
      isLoading: false,
    );
  }
}

// Providers
final mockAuthProvider = Provider<MockAuthService>((ref) {
  return MockAuthService();
});

final authStateProvider = Provider<MockAuthState>((ref) {
  return ref.watch(mockAuthProvider).authState;
});

final userProvider = Provider<MockUser?>((ref) {
  return ref.watch(authStateProvider).user;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(userProvider) != null;
});

// Auth action providers
final signInAnonymouslyProvider = FutureProvider<void>((ref) async {
  final authService = ref.read(mockAuthProvider);
  await authService.signInAnonymously();
});

final signOutProvider = FutureProvider<void>((ref) async {
  final authService = ref.read(mockAuthProvider);
  await authService.signOut();
});

/// Mock user information for development
final mockUserInfoProvider = Provider<Map<String, dynamic>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) {
    return {
      'user': null,
      'status': 'anonymous',
    };
  }

  return {
    'user': {
      'uid': user.uid,
      'email': user.email,
      'email_verified': user.isEmailVerified,
      'name': user.name,
    },
    'status': 'authenticated',
  };
});