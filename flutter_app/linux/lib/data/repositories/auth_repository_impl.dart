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
    try {
      print('[AUTH_DEBUG] Starting login for $email');
      
      final response = await _apiClient.post(
        Endpoints.login,
        data: {'email': email, 'password': password},
      );

      print('[AUTH_DEBUG] Raw response: ${response.data}');
      print('[AUTH_DEBUG] Response status: ${response.statusCode}');

      final data = _unwrap(response.data);
      print('[AUTH_DEBUG] Unwrapped data: $data');
      print('[AUTH_DEBUG] AccessToken in data: ${data['accessToken']}');
      print('[AUTH_DEBUG] RefreshToken in data: ${data['refreshToken']}');

      final loginResponse = LoginResponse.fromJson(data);
      print('[AUTH_DEBUG] Parsed LoginResponse - accessToken: ${loginResponse.accessToken}');
      print('[AUTH_DEBUG] Parsed LoginResponse - refreshToken: ${loginResponse.refreshToken}');

      print('[AUTH_DEBUG] Saving access token...');
      await _secureStorage.saveAccessToken(loginResponse.accessToken);
      print('[AUTH_DEBUG] Access token saved');
      
      if (loginResponse.refreshToken != null) {
        print('[AUTH_DEBUG] Saving refresh token...');
        await _secureStorage.saveRefreshToken(loginResponse.refreshToken!);
        print('[AUTH_DEBUG] Refresh token saved');
      }

      print('[AUTH_DEBUG] Login successful');
      return loginResponse;
    } catch (e) {
      print('[AUTH_DEBUG] Login error: $e');
      rethrow;
    }
  }

  @override
  Future<MFAVerifyResponse> verifyMFA({
    required String email,
    required String code,
  }) async {
    final response = await _apiClient.post(
      Endpoints.mfaValidate,
      data: {'email': email, 'totpToken': code},
    );

    final data = _unwrap(response.data);
    // mfa/validate returns { mfa_valid: true } — construct a minimal response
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
    required String email,
    required String backupCode,
  }) async {
    final response = await _apiClient.post(
      '${Endpoints.mfaVerify}/backup',
      data: {'email': email, 'backupCode': backupCode},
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
  Future<ResetPasswordResponse> requestPasswordReset({required String email}) async {
    final response = await _apiClient.post(
      '${Endpoints.resetPassword}/request',
      data: {'email': email},
    );
    final data = _unwrap(response.data);
    return ResetPasswordResponse.fromJson(data);
  }

  @override
  Future<void> verifyPasswordResetToken({required String token}) async {
    await _apiClient.post(
      '${Endpoints.resetPassword}/verify',
      data: {'token': token},
    );
  }

  @override
  Future<ResetPasswordResponse> confirmPasswordReset({
    required String token,
    required String newPassword,
    required String passwordConfirm,
  }) async {
    final response = await _apiClient.post(
      '${Endpoints.resetPassword}/confirm',
      data: {
        'token': token,
        'newPassword': newPassword,
        'passwordConfirm': passwordConfirm,
      },
    );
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
  }) async {
    final response = await _apiClient.put(
      Endpoints.profile,
      data: {
        'fullName': '$firstName $lastName',
        if (phone != null) 'phone': phone,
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
