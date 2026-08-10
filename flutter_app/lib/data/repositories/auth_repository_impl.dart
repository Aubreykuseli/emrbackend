import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/storage/secure_storage.dart';
import 'package:mustteach_emr/data/models/auth/auth_response.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;
  final SecureStorage _secureStorage;

  AuthRepositoryImpl({
    required ApiClient apiClient,
    required SecureStorage secureStorage,
  })  : _apiClient = apiClient,
        _secureStorage = secureStorage;

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Unwrap the backend's standard envelope: { success, message, data: { ... } }
  /// Falls back to the raw response if 'data' is absent.
  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('data') &&
        responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }

  // ── Auth ───────────────────────────────────────────────────────────────────

  @override
  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      Endpoints.login,
      data: {'email': email, 'password': password},
    );

    final data = _unwrap(response.data);

    // FIX (2FA build-out): this used to call LoginResponse.fromJson
    // unconditionally and always save whatever tokens came back — but
    // LoginResponse.accessToken is non-nullable (see the generated
    // auth_response.g.dart), and the backend no longer includes an
    // accessToken/refreshToken at all when the account has MFA enabled
    // (see auth.controller.js's login()). Calling fromJson on that
    // response would throw a cast error. Check for the MFA-pending case
    // first and handle it as a distinct, expected outcome instead.
    if (data['mfaRequired'] == true) {
      throw MfaRequiredException(
        mfaPendingToken: data['mfaPendingToken'] as String,
        email: (data['email'] as String?) ?? email,
      );
    }

    final loginResponse = LoginResponse.fromJson(data);
    await _secureStorage.saveAccessToken(loginResponse.accessToken);
    if (loginResponse.refreshToken != null) {
      await _secureStorage.saveRefreshToken(loginResponse.refreshToken!);
    }
    return loginResponse;
  }

  @override
  Future<MFAVerifyResponse> verifyMFA({
    required String mfaPendingToken,
    required String code,
  }) async {
    final response = await _apiClient.post(
      Endpoints.mfaValidate,
      data: {'mfaPendingToken': mfaPendingToken, 'totpToken': code},
    );

    final data = _unwrap(response.data);
    final message = (response.data is Map ? response.data['message'] : null) ?? 'MFA verified';
    final mfaResponse = MFAVerifyResponse.fromJson({'message': message, ...data});

    if (mfaResponse.accessToken != null) {
      await _secureStorage.saveAccessToken(mfaResponse.accessToken!);
    }
    if (mfaResponse.refreshToken != null) {
      await _secureStorage.saveRefreshToken(mfaResponse.refreshToken!);
    }

    return mfaResponse;
  }

  @override
  Future<MFAVerifyResponse> verifyMFABackup({
    required String mfaPendingToken,
    required String backupCode,
  }) async {
    // FIX (2FA build-out): this used to POST to '${Endpoints.mfaVerify}/backup'
    // (/auth/mfa/verify/backup), a route that has never existed — mfa/verify
    // is the *setup-activation* endpoint, not a login-time check. Backup
    // codes are a login-time alternative to a TOTP code, so this now hits
    // the same /mfa/validate endpoint verifyMFA uses, just with backupCode
    // instead of totpToken (the backend schema accepts either — see
    // mfaValidateSchema in validators.js).
    final response = await _apiClient.post(
      Endpoints.mfaValidate,
      data: {'mfaPendingToken': mfaPendingToken, 'backupCode': backupCode},
    );

    final data = _unwrap(response.data);
    final message = (response.data is Map ? response.data['message'] : null) ?? 'MFA verified';
    final mfaResponse = MFAVerifyResponse.fromJson({'message': message, ...data});

    if (mfaResponse.accessToken != null) {
      await _secureStorage.saveAccessToken(mfaResponse.accessToken!);
    }
    if (mfaResponse.refreshToken != null) {
      await _secureStorage.saveRefreshToken(mfaResponse.refreshToken!);
    }

    return mfaResponse;
  }

  @override
  Future<MFASetupResponse> setupMFA() async {
    final response = await _apiClient.post(Endpoints.mfaSetup);
    final data = _unwrap(response.data);
    final setupResponse = MFASetupResponse.fromJson(data);
    await _secureStorage.saveMFASecret(setupResponse.secret);
    return setupResponse;
  }

  @override
  Future<MFASetupResponse> confirmMFASetup({
    required String secret,
    required String code,
  }) async {
    final response = await _apiClient.post(
      Endpoints.mfaVerify,
      data: {'secret': secret, 'totpToken': code},
    );
    final data = _unwrap(response.data);
    return MFASetupResponse.fromJson({'secret': secret, 'qr_code': '', 'backup_codes': [], ...data});
  }

  @override
  Future<void> disableMFA({required String password}) async {
    await _apiClient.post(Endpoints.mfaDisable, data: {'password': password});
  }

  @override
  Future<MFAStatus> getMFAStatus() async {
    final response = await _apiClient.get(Endpoints.mfaStatus);
    final data = _unwrap(response.data);
    return MFAStatus.fromJson(data);
  }

  @override
  Future<LogoutResponse> logout() async {
    try {
      final response = await _apiClient.post(Endpoints.logout);
      await _secureStorage.clear();
      final data = _unwrap(response.data);
      return LogoutResponse.fromJson(data);
    } catch (e) {
      await _secureStorage.clear();
      rethrow;
    }
  }

  @override
  Future<RefreshResponse> refreshToken() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null) {
      throw UnauthorizedException(message: 'No refresh token available');
    }

    final response = await _apiClient.post(
      Endpoints.refresh,
      data: {'refreshToken': refreshToken},
    );
    final data = _unwrap(response.data);
    final refreshResponse = RefreshResponse.fromJson(data);
    await _secureStorage.saveAccessToken(refreshResponse.accessToken);
    return refreshResponse;
  }

  @override
  Future<ChangePasswordResponse> changePassword({
    required String oldPassword,
    required String newPassword,
    required String passwordConfirm,
  }) async {
    final response = await _apiClient.post(
      Endpoints.changePassword,
      data: {
        'currentPassword': oldPassword,
        'newPassword': newPassword,
        'confirmPassword': passwordConfirm,
      },
    );
    final data = _unwrap(response.data);
    return ChangePasswordResponse.fromJson(data);
  }

  @override
  Future<ResetPasswordResponse> requestPasswordResetOtp({required String email}) async {
    final response = await _apiClient.post(
      Endpoints.forgotPassword,
      data: {'email': email},
    );
    final data = _unwrap(response.data);
    return ResetPasswordResponse.fromJson(data);
  }

  @override
  Future<PasswordResetOtpVerifyResponse> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _apiClient.post(
      Endpoints.forgotPasswordVerify,
      data: {'email': email, 'otp': otp},
    );
    final data = _unwrap(response.data);
    // The resetToken lives under data.resetToken but the top-level message
    // lives alongside data, not inside it — merge both into what
    // PasswordResetOtpVerifyResponse expects.
    final envelope = response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : {};
    return PasswordResetOtpVerifyResponse.fromJson({
      'message': envelope['message'],
      'resetToken': data['resetToken'],
    });
  }

  @override
  Future<ResetPasswordResponse> resetPasswordWithOtp({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await _apiClient.post(
      Endpoints.forgotPasswordReset,
      data: {
        'resetToken': resetToken,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
    // FIX: this endpoint's success body is { success, message } with no
    // 'data' key at all (see resetPasswordWithOtp in auth.controller.js) —
    // _unwrap falls back to the raw response in that case, which is
    // exactly the shape ResetPasswordResponse.fromJson expects.
    final data = _unwrap(response.data);
    return ResetPasswordResponse.fromJson(data);
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      print('[AUTH_DEBUG] Getting current user...');
      final response = await _apiClient.get(Endpoints.me);
      print('[AUTH_DEBUG] getCurrentUser response: ${response.data}');
      // /me returns { success, data: { userId, email, fullName, role, ... } }
      final data = _unwrap(response.data);
      print('[AUTH_DEBUG] Unwrapped me data: $data');
      return UserModel.fromJson(data);
    } catch (e) {
      print('[AUTH_DEBUG] getCurrentUser error: $e');
      rethrow;
    }
  }

  @override
  Future<UserModel> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
    String? specialization,
  }) async {
    final response = await _apiClient.put(
      Endpoints.profile,
      data: {
        'fullName': '$firstName $lastName',
        if (phone != null) 'phone': phone,
        if (specialization != null) 'specialization': specialization,
      },
    );
    final data = _unwrap(response.data);
    return UserModel.fromJson(data);
  }

  @override
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final formData = FormData.fromMap({
      'photo': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final response = await _apiClient.post(
      Endpoints.profilePhoto,
      data: formData,
    );
    final data = _unwrap(response.data);
    return data['imageUrl']?.toString() ?? '';
  }

  @override
  Future<void> verifyEmail({required String token}) async {
    await _apiClient.post('/auth/verify-email', data: {'token': token});
  }

  @override
  Future<void> resendVerificationEmail({required String email}) async {
    await _apiClient.post('/auth/resend-verification', data: {'email': email});
  }
}
