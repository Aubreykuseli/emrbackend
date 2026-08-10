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
  // ADDED (2FA build-out): the short-lived token login() returns instead
  // of real tokens when MFA is enabled — required to call /mfa/validate.
  // pendingEmail is kept purely for display ("code sent for you@x.com");
  // it is never sent back to the server for verification anymore.
  final String? pendingMfaToken;

  // ADDED (forgot-password OTP build-out): mirrors pendingEmail/
  // pendingMfaToken above but for the separate forgot-password flow —
  // kept apart from the login-MFA fields since a user could in principle
  // have a pending MFA login and a pending password reset "in flight" at
  // the same time (e.g. two browser tabs), and conflating the two token
  // fields would let one flow's token be silently used to complete the
  // other.
  final String? pendingResetEmail;
  final String? pendingResetToken;

  // Fix: remove 'const' — AuthState has no const constructor because of nullable fields
  AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.isMFARequired = false,
    this.user,
    this.error,
    this.pendingEmail,
    this.pendingMfaToken,
    this.pendingResetEmail,
    this.pendingResetToken,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    bool? isMFARequired,
    UserModel? user,
    String? error,
    String? pendingEmail,
    String? pendingMfaToken,
    String? pendingResetEmail,
    String? pendingResetToken,
    bool clearUser = false,
    bool clearError = false,
    bool clearPendingEmail = false,
    bool clearPendingMfaToken = false,
    bool clearPendingResetEmail = false,
    bool clearPendingResetToken = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      isMFARequired: isMFARequired ?? this.isMFARequired,
      user: clearUser ? null : (user ?? this.user),
      error: clearError ? null : (error ?? this.error),
      pendingEmail: clearPendingEmail ? null : (pendingEmail ?? this.pendingEmail),
      pendingMfaToken: clearPendingMfaToken ? null : (pendingMfaToken ?? this.pendingMfaToken),
      pendingResetEmail: clearPendingResetEmail ? null : (pendingResetEmail ?? this.pendingResetEmail),
      pendingResetToken: clearPendingResetToken ? null : (pendingResetToken ?? this.pendingResetToken),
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
      // No MfaRequiredException means the account doesn't have MFA
      // enabled and login() already returned real, saved tokens.
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isMFARequired: false,
        user: response.user,
        clearPendingEmail: true,
        clearPendingMfaToken: true,
      );
    } on MfaRequiredException catch (e) {
      // FIX (2FA build-out): this used to be inferred client-side from
      // response.user.mfaEnabled on an already-fully-issued LoginResponse
      // — the tokens existed and were usable regardless of what the UI
      // did next. Now there's no LoginResponse at all in this case (see
      // AuthRepositoryImpl.login()); MfaRequiredException carries only
      // the short-lived pending token, and isAuthenticated stays false
      // until verifyMFA/verifyMFABackup actually succeeds.
      state = state.copyWith(
        isLoading: false,
        isMFARequired: true,
        pendingEmail: e.email,
        pendingMfaToken: e.mfaPendingToken,
      );
    } on NetworkException catch (e) {
      // Store error in state — screen reads it directly, no rethrow needed
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> verifyMFA({required String code}) async {
    try {
      if (state.pendingMfaToken == null) {
        throw NetworkException(message: 'No pending MFA session. Please log in again.');
      }
      state = state.copyWith(isLoading: true, clearError: true);
      final response = await _authRepository.verifyMFA(
        mfaPendingToken: state.pendingMfaToken!, code: code);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isMFARequired: false,
        clearPendingEmail: true,
        clearPendingMfaToken: true,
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
      if (state.pendingMfaToken == null) {
        throw NetworkException(message: 'No pending MFA session. Please log in again.');
      }
      state = state.copyWith(isLoading: true, clearError: true);
      final response = await _authRepository.verifyMFABackup(
        mfaPendingToken: state.pendingMfaToken!, backupCode: backupCode);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isMFARequired: false,
        clearPendingEmail: true,
        clearPendingMfaToken: true,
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
      // Flip the flag the instant the API call succeeds — don't wait on
      // the /me round-trip below. state.user.mfaEnabled otherwise stays
      // stale until that second request lands (or forever, if it fails —
      // refreshUser() swallows its own errors), and the profile screen's
      // "2FA is on/off" section reads straight off state.user, so the
      // button wouldn't switch to "Disable" in real time without this.
      state = state.copyWith(
        isLoading: false,
        user: state.user?.copyWith(mfaEnabled: true),
      );
      // Still refresh in the background to pick up anything else /me
      // returns (updatedAt, etc.) — non-fatal if it fails, the flag
      // above already reflects reality.
      await refreshUser();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// ADDED (2FA build-out): the repository already had disableMFA(), but
  /// nothing in the app called it — there was no UI for turning MFA back
  /// off at all. See profile_screen.dart's security section.
  Future<void> disableMFA({required String password}) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _authRepository.disableMFA(password: password);
      // Same reasoning as confirmMFASetup above — flip it immediately so
      // the button switches back to "Enable" in real time instead of
      // depending on the follow-up /me fetch to succeed in time.
      state = state.copyWith(
        isLoading: false,
        user: state.user?.copyWith(mfaEnabled: false),
      );
      await refreshUser();
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Re-fetches the current user profile and updates state.user in place
  /// — used after anything that changes a profile field the UI reads
  /// directly off state.user (e.g. mfaEnabled) without going through a
  /// full login/checkAuthStatus cycle.
  Future<void> refreshUser() async {
    try {
      final user = await _authRepository.getCurrentUser();
      state = state.copyWith(user: user);
    } catch (_) {
      // Non-fatal — state.user just stays as it was. The action that
      // triggered this (e.g. confirmMFASetup) already reported its own
      // success/failure; a failed refresh here shouldn't overwrite that.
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
    String? specialization,
  }) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final updatedUser = await _authRepository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        specialization: specialization,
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

  // ── Forgot password (email OTP) ─────────────────────────────────────────
  // ADDED (forgot-password OTP build-out): mirrors the login() /
  // verifyMFA() shape above — step 1 stores pendingResetEmail so the OTP
  // screen can display/resend against it, step 2 exchanges a verified OTP
  // for a short-lived pendingResetToken, step 3 consumes that token to
  // actually set the new password.

  Future<void> requestPasswordResetOtp({required String email}) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _authRepository.requestPasswordResetOtp(email: email);
      state = state.copyWith(
        isLoading: false,
        pendingResetEmail: email,
        clearPendingResetToken: true,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> verifyPasswordResetOtp({required String otp}) async {
    try {
      if (state.pendingResetEmail == null) {
        throw NetworkException(message: 'No pending password reset. Please start again.');
      }
      state = state.copyWith(isLoading: true, clearError: true);
      final response = await _authRepository.verifyPasswordResetOtp(
        email: state.pendingResetEmail!,
        otp: otp,
      );
      state = state.copyWith(isLoading: false, pendingResetToken: response.resetToken);
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> resetPasswordWithOtp({
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      if (state.pendingResetToken == null) {
        throw NetworkException(message: 'No verified password reset session. Please start again.');
      }
      state = state.copyWith(isLoading: true, clearError: true);
      await _authRepository.resetPasswordWithOtp(
        resetToken: state.pendingResetToken!,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      state = state.copyWith(
        isLoading: false,
        clearPendingResetEmail: true,
        clearPendingResetToken: true,
      );
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Lets the person back out of the forgot-password flow (e.g. tapping
  /// "back to login") without leaving a stale pending state around.
  void clearPasswordResetState() {
    state = state.copyWith(clearPendingResetEmail: true, clearPendingResetToken: true, clearError: true);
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

/// ADDED (2FA build-out): backs the profile screen's security section —
/// invalidate this provider (ref.invalidate(mfaStatusProvider)) after
/// enabling/disabling MFA to refetch.
final mfaStatusProvider = FutureProvider.autoDispose<MFAStatus>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.getMFAStatus();
});
