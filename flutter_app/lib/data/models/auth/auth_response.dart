import 'package:json_annotation/json_annotation.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';

part 'auth_response.g.dart';

// ── Login ─────────────────────────────────────────────────────────────────────
// Backend: { accessToken, refreshToken, user: { userId, email, fullName, role, departmentId } }
// expiresIn is NOT sent by the backend — default to 900s (15 min)
@JsonSerializable()
class LoginResponse {
  final String accessToken;
  final String? refreshToken;
  final UserModel user;
  final String tokenType;
  @JsonKey(defaultValue: 900)
  final int expiresIn;

  LoginResponse({
    required this.accessToken,
    this.refreshToken,
    required this.user,
    this.tokenType = 'Bearer',
    this.expiresIn = 900,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);
}

// ── Register ──────────────────────────────────────────────────────────────────
// Backend: { message, data: { userId, email, fullName, role } }
// (no expiresIn, no refreshToken — user object is minimal)
@JsonSerializable()
class RegisterResponse {
  final String message;
  final UserModel user;

  RegisterResponse({required this.message, required this.user});

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterResponseFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterResponseToJson(this);
}

// ── MFA Setup ─────────────────────────────────────────────────────────────────
// Backend: { secret, qr_code, backup_codes: [] }
@JsonSerializable()
class MFASetupResponse {
  final String secret;
  @JsonKey(name: 'qr_code')
  final String qrCode;
  @JsonKey(name: 'backup_codes', defaultValue: [])
  final List<String> backupCodes;

  MFASetupResponse({
    required this.secret,
    required this.qrCode,
    this.backupCodes = const [],
  });

  factory MFASetupResponse.fromJson(Map<String, dynamic> json) =>
      _$MFASetupResponseFromJson(json);
  Map<String, dynamic> toJson() => _$MFASetupResponseToJson(this);
}

// ── MFA Verify (login flow) ───────────────────────────────────────────────────
// Backend: { message, data: { mfa_valid: true } }  — no tokens returned here;
// login endpoint already issued tokens before MFA check.
// All fields are optional so it never crashes regardless of what backend sends.
@JsonSerializable()
class MFAVerifyResponse {
  final String message;
  final String? accessToken;
  final String? refreshToken;
  final UserModel? user;

  MFAVerifyResponse({
    required this.message,
    this.accessToken,
    this.refreshToken,
    this.user,
  });

  factory MFAVerifyResponse.fromJson(Map<String, dynamic> json) =>
      _$MFAVerifyResponseFromJson(json);
  Map<String, dynamic> toJson() => _$MFAVerifyResponseToJson(this);
}

// ── Refresh ───────────────────────────────────────────────────────────────────
// Backend does not send expiresIn — default to 900s
@JsonSerializable()
class RefreshResponse {
  final String accessToken;
  final String tokenType;
  @JsonKey(defaultValue: 900)
  final int expiresIn;

  RefreshResponse({
    required this.accessToken,
    this.tokenType = 'Bearer',
    this.expiresIn = 900,
  });

  factory RefreshResponse.fromJson(Map<String, dynamic> json) =>
      _$RefreshResponseFromJson(json);
  Map<String, dynamic> toJson() => _$RefreshResponseToJson(this);
}

// ── Logout ────────────────────────────────────────────────────────────────────
@JsonSerializable()
class LogoutResponse {
  final String message;

  LogoutResponse({required this.message});

  factory LogoutResponse.fromJson(Map<String, dynamic> json) =>
      _$LogoutResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LogoutResponseToJson(this);
}

// ── Change Password ───────────────────────────────────────────────────────────
@JsonSerializable()
class ChangePasswordResponse {
  final String message;

  ChangePasswordResponse({required this.message});

  factory ChangePasswordResponse.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ChangePasswordResponseToJson(this);
}

// ── Reset Password ────────────────────────────────────────────────────────────
@JsonSerializable()
class ResetPasswordResponse {
  final String message;

  ResetPasswordResponse({required this.message});

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) =>
      _$ResetPasswordResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ResetPasswordResponseToJson(this);
}

// ── MFA Status ───────────────────────────────────────────────────────────────
// ADDED (2FA build-out): plain hand-written class, deliberately NOT
// @JsonSerializable — adding a new codegen class here would need
// `dart run build_runner build` to produce its .g.dart companion, which
// isn't runnable in this environment (see PrescriptionOfflineStore's doc
// comment for the same constraint elsewhere in this codebase). A manual
// fromJson is all this needs anyway.
class MFAStatus {
  final bool mfaEnabled;
  final int backupCodesRemaining;
  final DateTime? enabledAt;

  MFAStatus({
    required this.mfaEnabled,
    required this.backupCodesRemaining,
    this.enabledAt,
  });

  factory MFAStatus.fromJson(Map<String, dynamic> json) {
    return MFAStatus(
      mfaEnabled: json['mfa_enabled'] == true || json['mfaEnabled'] == true,
      backupCodesRemaining: (json['backup_codes_remaining'] ?? json['backupCodesRemaining'] ?? 0) is int
          ? (json['backup_codes_remaining'] ?? json['backupCodesRemaining'] ?? 0) as int
          : int.tryParse('${json['backup_codes_remaining'] ?? json['backupCodesRemaining'] ?? 0}') ?? 0,
      enabledAt: DateTime.tryParse((json['enabled_at'] ?? json['enabledAt'])?.toString() ?? ''),
    );
  }
}

// ── Forgot Password OTP verify ──────────────────────────────────────────────
// ADDED (forgot-password OTP build-out): plain hand-written class, same
// reasoning as MFAStatus above — avoids needing a fresh build_runner run
// for a new @JsonSerializable class in an environment where that isn't
// runnable.
class PasswordResetOtpVerifyResponse {
  final String message;
  final String resetToken;

  PasswordResetOtpVerifyResponse({required this.message, required this.resetToken});

  factory PasswordResetOtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    return PasswordResetOtpVerifyResponse(
      message: (json['message'] ?? '').toString(),
      resetToken: (json['resetToken'] ?? '').toString(),
    );
  }
}

// ── Error ─────────────────────────────────────────────────────────────────────
@JsonSerializable()
class ErrorResponse {
  final String message;
  final Map<String, dynamic>? errors;
  final String? code;
  final int? statusCode;

  ErrorResponse({
    required this.message,
    this.errors,
    this.code,
    this.statusCode,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ErrorResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ErrorResponseToJson(this);
}
