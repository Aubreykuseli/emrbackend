import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/storage/secure_storage.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/repositories/auth_repository.dart';
import 'package:mustteach_emr/data/repositories/auth_repository_impl.dart';
import 'package:mustteach_emr/core/network/api_client.dart';

// Auth State
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final bool isMFARequired;
  final UserModel? user;
  final String? error;
  final String? pendingEmail; // Email waiting for MFA verification

  AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.isMFARequired = false,
    this.user,
    this.error,
    this.pendingEmail,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    bool? isMFARequired,
    UserModel? user,
    String? error,
    String? pendingEmail,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      isMFARequired: isMFARequired ?? this.isMFARequired,
      user: user ?? this.user,
      error: error ?? this.error,
      pendingEmail: pendingEmail ?? this.pendingEmail,
    );
  }

  AuthState clearError() => copyWith(error: null);
}

// Auth Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage;

  AuthNotifier({
    required AuthRepository authRepository,
    required SecureStorage secureStorage,
  })  : _authRepository = authRepository,
        _secureStorage = secureStorage,
        super(const AuthState());

  /// Check if user is still logged in on app start
  Future<void> checkAuthStatus() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final isLoggedIn = await _secureStorage.isLoggedIn();
      if (!isLoggedIn) {
        state = state.copyWith(isLoading: false, isAuthenticated: false);
        return;
      }

      // Try to get current user
      try {
        final user = await _authRepository.getCurrentUser();
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
        );
      } catch (e) {
        // If we can't get user but have token, still consider authenticated
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        error: e.toString(),
      );
    }
  }

  /// Register new user
  Future<void> register({
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String passwordConfirm,
    required String role,
    String? phone,
    String? department,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final response = await _authRepository.register(
        email: email,
        firstName: firstName,
        lastName: lastName,
        password: password,
        passwordConfirm: passwordConfirm,
        role: role,
        phone: phone,
        department: department,
      );

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        user: response.user,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Login user
  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final response = await _authRepository.login(
        email: email,
        password: password,
      );

      // Check if MFA is required
      if (response.user.mfaEnabled) {
        state = state.copyWith(
          isLoading: false,
          isMFARequired: true,
          pendingEmail: email,
          user: response.user,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          isMFARequired: false,
          user: response.user,
        );
      }
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Verify MFA code
  Future<void> verifyMFA({
    required String code,
  }) async {
    try {
      if (state.pendingEmail == null) {
        throw NetworkException(message: 'No pending email for MFA verification');
      }

      state = state.copyWith(isLoading: true, error: null);

      final response = await _authRepository.verifyMFA(
        email: state.pendingEmail!,
        code: code,
      );

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isMFARequired: false,
        pendingEmail: null,
        user: response.user ?? state.user,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Verify MFA with backup code
  Future<void> verifyMFABackup({
    required String backupCode,
  }) async {
    try {
      if (state.pendingEmail == null) {
        throw NetworkException(message: 'No pending email for MFA verification');
      }

      state = state.copyWith(isLoading: true, error: null);

      final response = await _authRepository.verifyMFABackup(
        email: state.pendingEmail!,
        backupCode: backupCode,
      );

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isMFARequired: false,
        pendingEmail: null,
        user: response.user ?? state.user,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Setup MFA
  Future<void> setupMFA() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _authRepository.setupMFA();
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      await _authRepository.logout();

      state = const AuthState();
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Change password
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String passwordConfirm,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      await _authRepository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
        passwordConfirm: passwordConfirm,
      );

      state = state.copyWith(isLoading: false);
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Update profile
  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
    String? department,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final updatedUser = await _authRepository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        department: department,
      );

      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Clear error message
  void clearError() {
    state = state.clearError();
  }
}

// Providers
final secureStorageProvider = Provider((ref) => SecureStorage());

final apiClientProvider = Provider((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return ApiClient(secureStorage: secureStorage);
});

final authRepositoryProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthRepositoryImpl(
    apiClient: apiClient,
    secureStorage: secureStorage,
  );
});

final authProvider = StateNotifierProvider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthNotifier(
    authRepository: authRepository,
    secureStorage: secureStorage,
  );
});
