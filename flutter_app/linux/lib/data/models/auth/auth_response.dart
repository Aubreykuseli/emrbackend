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
