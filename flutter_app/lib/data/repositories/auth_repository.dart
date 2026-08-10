import 'dart:typed_data';

import 'package:mustteach_emr/data/models/auth/auth_response.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';

abstract class AuthRepository {
  /// Login user
  Future<LoginResponse> login({
    required String email,
    required String password,
  });

  /// Verify MFA code during login. [mfaPendingToken] is the short-lived
  /// token returned by login() when MfaRequiredException is thrown — not
  /// the account email. See mfa.controller.js's validateMFAToken.
  Future<MFAVerifyResponse> verifyMFA({
    required String mfaPendingToken,
    required String code,
  });

  /// Verify MFA via a one-time backup code instead of a TOTP code.
  Future<MFAVerifyResponse> verifyMFABackup({
    required String mfaPendingToken,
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

  /// ADDED (2FA build-out): current MFA status + how many backup codes
  /// are left unused — nothing previously called GET /mfa/status at all.
  Future<MFAStatus> getMFAStatus();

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

  /// Reset password request — sends a 6-digit OTP to [email] if an
  /// account exists for it. Always resolves (never throws for "email not
  /// found") since the backend deliberately gives the same response
  /// either way, to avoid leaking account existence.
  Future<ResetPasswordResponse> requestPasswordResetOtp({
    required String email,
  });

  /// Verify the OTP emailed by [requestPasswordResetOtp]. On success,
  /// returns a short-lived resetToken that [resetPasswordWithOtp] needs —
  /// the OTP itself is never sent to that final step.
  Future<PasswordResetOtpVerifyResponse> verifyPasswordResetOtp({
    required String email,
    required String otp,
  });

  /// Final step: sets the new password using the resetToken issued by
  /// [verifyPasswordResetOtp].
  Future<ResetPasswordResponse> resetPasswordWithOtp({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  });

  /// Get current user profile
  Future<UserModel> getCurrentUser();

  /// Upload current user profile photo
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileName,
  });

  /// Update user profile. [specialization] is only actually applied
  /// server-side for clinical roles — see auth.controller.js's
  /// CLINICAL_SELF_EDIT_ROLES guard; sending it for a non-clinical role is
  /// harmless (silently ignored), but the UI should only show/send it for
  /// roles where RolePermissions.isClinicalRole is true.
  Future<UserModel> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
    String? specialization,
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
