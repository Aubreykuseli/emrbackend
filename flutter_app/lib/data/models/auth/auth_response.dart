import 'package:json_annotation/json_annotation.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';

part 'auth_response.g.dart';

@JsonSerializable()
class LoginResponse {
  final String accessToken;
  final String? refreshToken;
  final UserModel user;
  final String tokenType;
  final int expiresIn;

  LoginResponse({
    required this.accessToken,
    this.refreshToken,
    required this.user,
    this.tokenType = 'Bearer',
    required this.expiresIn,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  @override
  String toString() =>
      'LoginResponse(user: ${user.fullName}, accessToken: ${accessToken.substring(0, 10)}...)';
}

@JsonSerializable()
class RegisterResponse {
  final String message;
  final UserModel user;

  RegisterResponse({
    required this.message,
    required this.user,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterResponseFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterResponseToJson(this);

  @override
  String toString() => 'RegisterResponse(message: $message, user: ${user.fullName})';
}

@JsonSerializable()
class MFASetupResponse {
  final String secret;
  final String qrCode;
  final List<String> backupCodes;

  MFASetupResponse({
    required this.secret,
    required this.qrCode,
    required this.backupCodes,
  });

  factory MFASetupResponse.fromJson(Map<String, dynamic> json) =>
      _$MFASetupResponseFromJson(json);
  Map<String, dynamic> toJson() => _$MFASetupResponseToJson(this);

  @override
  String toString() => 'MFASetupResponse(backupCodesCount: ${backupCodes.length})';
}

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

  @override
  String toString() => 'MFAVerifyResponse(message: $message)';
}

@JsonSerializable()
class RefreshResponse {
  final String accessToken;
  final String tokenType;
  final int expiresIn;

  RefreshResponse({
    required this.accessToken,
    this.tokenType = 'Bearer',
    required this.expiresIn,
  });

  factory RefreshResponse.fromJson(Map<String, dynamic> json) =>
      _$RefreshResponseFromJson(json);
  Map<String, dynamic> toJson() => _$RefreshResponseToJson(this);

  @override
  String toString() => 'RefreshResponse(tokenType: $tokenType, expiresIn: $expiresIn)';
}

@JsonSerializable()
class LogoutResponse {
  final String message;

  LogoutResponse({required this.message});

  factory LogoutResponse.fromJson(Map<String, dynamic> json) =>
      _$LogoutResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LogoutResponseToJson(this);

  @override
  String toString() => 'LogoutResponse(message: $message)';
}

@JsonSerializable()
class ChangePasswordResponse {
  final String message;

  ChangePasswordResponse({required this.message});

  factory ChangePasswordResponse.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ChangePasswordResponseToJson(this);

  @override
  String toString() => 'ChangePasswordResponse(message: $message)';
}

@JsonSerializable()
class ResetPasswordResponse {
  final String message;

  ResetPasswordResponse({required this.message});

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) =>
      _$ResetPasswordResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ResetPasswordResponseToJson(this);

  @override
  String toString() => 'ResetPasswordResponse(message: $message)';
}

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

  @override
  String toString() => 'ErrorResponse(message: $message, code: $code)';
}
