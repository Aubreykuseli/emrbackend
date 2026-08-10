import 'dart:typed_data';

import 'package:mustteach_emr/data/models/auth/auth_response.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';

abstract class AuthRepository {
  /// Login user
  Future<LoginResponse> login({
    required String email,
    required String password,
  });

  /// Verify MFA code during login
  Future<MFAVerifyResponse> verifyMFA({
    required String email,
    required String code,
  });

  /// Verify MFA code with backup code
  Future<MFAVerifyResponse> verifyMFABackup({
    required String email,
    required String backupCode,
  });

  /// Setup MFA
  Future<MFASetupResponse> setupMFA();

  /// Confirm MFA setup
  Future<MFASetupResponse> confirmMFASetup({
    required String secret,
    required String code,
  });

  /// Disable MFA
  Future<void> disableMFA({
    required String password,
  });

  /// Logout user
  Future<LogoutResponse> logout();

  /// Refresh access token
  Future<RefreshResponse> refreshToken();

  /// Change password
  Future<ChangePasswordResponse> changePassword({
    required String oldPassword,
    required String newPassword,
    required String passwordConfirm,
  });

  /// Reset password request
  Future<ResetPasswordResponse> requestPasswordReset({
    required String email,
  });

  /// Verify password reset token
  Future<void> verifyPasswordResetToken({
    required String token,
  });

  /// Confirm password reset
  Future<ResetPasswordResponse> confirmPasswordReset({
    required String token,
    required String newPassword,
    required String passwordConfirm,
  });

  /// Get current user profile
  Future<UserModel> getCurrentUser();

  /// Upload current user profile photo
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileName,
  });

  /// Update user profile
  Future<UserModel> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
  });

  /// Verify email
  Future<void> verifyEmail({
    required String token,
  });

  /// Resend verification email
  Future<void> resendVerificationEmail({
    required String email,
  });
}
