// GENERATED CODE - DO NOT MODIFY BY HAND
// Manually regenerated to match auth_response.dart

part of 'auth_response.dart';

// ── LoginResponse ─────────────────────────────────────────────────────────────
LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    LoginResponse(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String?,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 900,
    );

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'user': instance.user,
      'tokenType': instance.tokenType,
      'expiresIn': instance.expiresIn,
    };

// ── RegisterResponse ──────────────────────────────────────────────────────────
RegisterResponse _$RegisterResponseFromJson(Map<String, dynamic> json) =>
    RegisterResponse(
      message: json['message'] as String? ?? '',
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>? ?? {}),
    );

Map<String, dynamic> _$RegisterResponseToJson(RegisterResponse instance) =>
    <String, dynamic>{'message': instance.message, 'user': instance.user};

// ── MFASetupResponse ──────────────────────────────────────────────────────────
MFASetupResponse _$MFASetupResponseFromJson(Map<String, dynamic> json) =>
    MFASetupResponse(
      secret: json['secret'] as String? ?? '',
      qrCode: json['qr_code'] as String? ?? '',
      backupCodes: (json['backup_codes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );

Map<String, dynamic> _$MFASetupResponseToJson(MFASetupResponse instance) =>
    <String, dynamic>{
      'secret': instance.secret,
      'qr_code': instance.qrCode,
      'backup_codes': instance.backupCodes,
    };

// ── MFAVerifyResponse ─────────────────────────────────────────────────────────
MFAVerifyResponse _$MFAVerifyResponseFromJson(Map<String, dynamic> json) =>
    MFAVerifyResponse(
      message: json['message'] as String? ?? '',
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      user: json['user'] == null
          ? null
          : UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MFAVerifyResponseToJson(MFAVerifyResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'user': instance.user,
    };

// ── RefreshResponse ───────────────────────────────────────────────────────────
RefreshResponse _$RefreshResponseFromJson(Map<String, dynamic> json) =>
    RefreshResponse(
      accessToken: json['accessToken'] as String,
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 900,
    );

Map<String, dynamic> _$RefreshResponseToJson(RefreshResponse instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'tokenType': instance.tokenType,
      'expiresIn': instance.expiresIn,
    };

// ── LogoutResponse ────────────────────────────────────────────────────────────
LogoutResponse _$LogoutResponseFromJson(Map<String, dynamic> json) =>
    LogoutResponse(message: json['message'] as String? ?? '');

Map<String, dynamic> _$LogoutResponseToJson(LogoutResponse instance) =>
    <String, dynamic>{'message': instance.message};

// ── ChangePasswordResponse ────────────────────────────────────────────────────
ChangePasswordResponse _$ChangePasswordResponseFromJson(
        Map<String, dynamic> json) =>
    ChangePasswordResponse(message: json['message'] as String? ?? '');

Map<String, dynamic> _$ChangePasswordResponseToJson(
        ChangePasswordResponse instance) =>
    <String, dynamic>{'message': instance.message};

// ── ResetPasswordResponse ─────────────────────────────────────────────────────
ResetPasswordResponse _$ResetPasswordResponseFromJson(
        Map<String, dynamic> json) =>
    ResetPasswordResponse(message: json['message'] as String? ?? '');

Map<String, dynamic> _$ResetPasswordResponseToJson(
        ResetPasswordResponse instance) =>
    <String, dynamic>{'message': instance.message};

// ── ErrorResponse ─────────────────────────────────────────────────────────────
ErrorResponse _$ErrorResponseFromJson(Map<String, dynamic> json) =>
    ErrorResponse(
      message: json['message'] as String? ?? 'An error occurred',
      errors: json['errors'] as Map<String, dynamic>?,
      code: json['code'] as String?,
      statusCode: (json['statusCode'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ErrorResponseToJson(ErrorResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'errors': instance.errors,
      'code': instance.code,
      'statusCode': instance.statusCode,
    };
