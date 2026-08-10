import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/storage/secure_storage.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/repositories/auth_repository.dart';
import 'package:mustteach_emr/data/repositories/auth_repository_impl.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/auth/auth_response.dart';

// Auth State — NOT const-constructible (has nullable fields with defaults)
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final bool isMFARequired;
  final UserModel? user;
  final String? error;
  final String? pendingEmail;

  // Fix: remove 'const' — AuthState has no const constructor because of nullable fields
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
    bool clearUser = false,
    bool clearError = false,
    bool clearPendingEmail = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      isMFARequired: isMFARequired ?? this.isMFARequired,
      user: clearUser ? null : (user ?? this.user),
      error: clearError ? null : (error ?? this.error),
      pendingEmail: clearPendingEmail ? null : (pendingEmail ?? this.pendingEmail),
    );
  }

  AuthState resetError() => copyWith(clearError: true);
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
        // Fix: use non-const constructor call (no 'const' keyword)
        super(AuthState());

  Future<void> checkAuthStatus() async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final isLoggedIn = await _secureStorage.isLoggedIn();
      if (!isLoggedIn) {
        state = state.copyWith(isLoading: false, isAuthenticated: false);
        return;
      }
      try {
        final user = await _authRepository.getCurrentUser();
        state = state.copyWith(isLoading: false, isAuthenticated: true, user: user);
      } on NotFoundException catch (e) {
        // The stored token is valid but there's no matching profile row for
        // this account (e.g. it was created outside the app, or was
        // deleted). Don't pretend the session is fine — clear it and send
        // the person back to login with a clear reason instead of leaving
        // them stuck on a screen with a null user.
        await _secureStorage.clear();
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          error: 'We couldn\'t find your account profile. Please contact your administrator, or try logging in again. (${e.message})',
        );
      } on UnauthorizedException catch (e) {
        // Token expired/invalid, or the account has been deactivated.
        await _secureStorage.clear();
        state = state.copyWith(isLoading: false, isAuthenticated: false, error: e.message);
      } catch (e) {
        // Transient/network error (backend unreachable, timeout, CORS
        // hiccup, etc). Don't wipe the stored token — it may still be
        // valid once connectivity/the backend recovers. But only report
        // the session as authenticated if we already have a verified user
        // cached in memory (e.g. a mid-session blip). On a fresh app boot
        // there's no cached user yet, so blindly setting
        // isAuthenticated: true here was sending the splash screen to
        // Home with a null user — which rendered as a blank/broken
        // screen with no visible error, i.e. looked exactly like the app
        // being "stuck".
        final hasCachedUser = state.user != null;
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: hasCachedUser,
          error: hasCachedUser
              ? null
              : 'Could not reach the server. Check your connection and try again.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false, isAuthenticated: false, error: e.toString());
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final response = await _authRepository.login(email: email, password: password);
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
          clearPendingEmail: true,
        );
      }
    } on NetworkException catch (e) {
      // Store error in state — screen reads it directly, no rethrow needed
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> verifyMFA({required String code}) async {
    try {
      if (state.pendingEmail == null) {
        throw NetworkException(message: 'No pending email for MFA verification');
      }
      state = state.copyWith(isLoading: true, clearError: true);
      final response = await _authRepository.verifyMFA(
        email: state.pendingEmail!, code: code);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isMFARequired: false,
        clearPendingEmail: true,
        user: response.user ?? state.user,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> verifyMFABackup({required String backupCode}) async {
    try {
      if (state.pendingEmail == null) {
        throw NetworkException(message: 'No pending email for MFA verification');
      }
      state = state.copyWith(isLoading: true, clearError: true);
      final response = await _authRepository.verifyMFABackup(
        email: state.pendingEmail!, backupCode: backupCode);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isMFARequired: false,
        clearPendingEmail: true,
        user: response.user ?? state.user,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Setup MFA — Fix: changed return type from void to Future<MFASetupResponse>
  Future<MFASetupResponse> setupMFA() async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final result = await _authRepository.setupMFA();
      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Confirm MFA setup
  Future<void> confirmMFASetup({
    required String secret,
    required String code,
  }) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _authRepository.confirmMFASetup(secret: secret, code: code);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _authRepository.logout();
      // Fix: use non-const constructor
      state = AuthState();
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String passwordConfirm,
  }) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _authRepository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
        passwordConfirm: passwordConfirm,
      );
      state = state.copyWith(isLoading: false);
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final updatedUser = await _authRepository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
      state = state.copyWith(isLoading: false, user: updatedUser);
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final imageUrl = await _authRepository.uploadProfilePhoto(
        bytes: bytes,
        fileName: fileName,
      );
      state = state.copyWith(
        isLoading: false,
        user: state.user?.copyWith(imageUrl: imageUrl),
      );
      return imageUrl;
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  void clearError() {
    state = state.resetError();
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
  return AuthRepositoryImpl(apiClient: apiClient, secureStorage: secureStorage);
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthNotifier(authRepository: authRepository, secureStorage: secureStorage);
});
