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

  @override
  Future<RegisterResponse> register({
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String passwordConfirm,
    required String role,
    String? phone,
    String? department,
  }) async {
    try {
      final response = await _apiClient.post(
        Endpoints.register,
        data: {
          'email': email,
          'firstName': firstName,
          'lastName': lastName,
          'password': password,
          'passwordConfirm': passwordConfirm,
          'role': role,
          'phone': phone,
          'department': department,
        },
      );

      return RegisterResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        Endpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final loginResponse = LoginResponse.fromJson(response.data);

      // Save tokens
      await _secureStorage.saveAccessToken(loginResponse.accessToken);
      if (loginResponse.refreshToken != null) {
        await _secureStorage.saveRefreshToken(loginResponse.refreshToken!);
      }

      // Save user data
      await _secureStorage.saveUserData(
        loginResponse.user.toJson().toString(),
      );

      return loginResponse;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MFAVerifyResponse> verifyMFA({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _apiClient.post(
        Endpoints.mfaVerify,
        data: {
          'email': email,
          'code': code,
        },
      );

      final mfaResponse = MFAVerifyResponse.fromJson(response.data);

      // Save tokens if provided
      if (mfaResponse.accessToken != null) {
        await _secureStorage.saveAccessToken(mfaResponse.accessToken!);
      }
      if (mfaResponse.refreshToken != null) {
        await _secureStorage.saveRefreshToken(mfaResponse.refreshToken!);
      }
      if (mfaResponse.user != null) {
        await _secureStorage.saveUserData(
          mfaResponse.user!.toJson().toString(),
        );
      }

      return mfaResponse;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MFAVerifyResponse> verifyMFABackup({
    required String email,
    required String backupCode,
  }) async {
    try {
      final response = await _apiClient.post(
        '${Endpoints.mfaVerify}/backup',
        data: {
          'email': email,
          'backupCode': backupCode,
        },
      );

      final mfaResponse = MFAVerifyResponse.fromJson(response.data);

      // Save tokens if provided
      if (mfaResponse.accessToken != null) {
        await _secureStorage.saveAccessToken(mfaResponse.accessToken!);
      }
      if (mfaResponse.refreshToken != null) {
        await _secureStorage.saveRefreshToken(mfaResponse.refreshToken!);
      }

      return mfaResponse;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MFASetupResponse> setupMFA() async {
    try {
      final response = await _apiClient.post(
        Endpoints.mfaSetup,
      );

      final setupResponse = MFASetupResponse.fromJson(response.data);

      // Save MFA secret
      await _secureStorage.saveMFASecret(setupResponse.secret);

      return setupResponse;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MFASetupResponse> confirmMFASetup({
    required String secret,
    required String code,
  }) async {
    try {
      final response = await _apiClient.post(
        '${Endpoints.mfaSetup}/confirm',
        data: {
          'secret': secret,
          'code': code,
        },
      );

      return MFASetupResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> disableMFA({
    required String password,
  }) async {
    try {
      await _apiClient.post(
        Endpoints.mfaDisable,
        data: {'password': password},
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<LogoutResponse> logout() async {
    try {
      final response = await _apiClient.post(
        Endpoints.logout,
      );

      // Clear storage
      await _secureStorage.clear();

      return LogoutResponse.fromJson(response.data);
    } catch (e) {
      // Clear storage even if request fails
      await _secureStorage.clear();
      rethrow;
    }
  }

  @override
  Future<RefreshResponse> refreshToken() async {
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken == null) {
        throw UnauthorizedException(message: 'No refresh token available');
      }

      final response = await _apiClient.post(
        Endpoints.refresh,
        data: {'refreshToken': refreshToken},
      );

      final refreshResponse = RefreshResponse.fromJson(response.data);

      // Save new access token
      await _secureStorage.saveAccessToken(refreshResponse.accessToken);

      return refreshResponse;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ChangePasswordResponse> changePassword({
    required String oldPassword,
    required String newPassword,
    required String passwordConfirm,
  }) async {
    try {
      final response = await _apiClient.put(
        Endpoints.changePassword,
        data: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'passwordConfirm': passwordConfirm,
        },
      );

      return ChangePasswordResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ResetPasswordResponse> requestPasswordReset({
    required String email,
  }) async {
    try {
      final response = await _apiClient.post(
        '${Endpoints.resetPassword}/request',
        data: {'email': email},
      );

      return ResetPasswordResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> verifyPasswordResetToken({
    required String token,
  }) async {
    try {
      await _apiClient.post(
        '${Endpoints.resetPassword}/verify',
        data: {'token': token},
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ResetPasswordResponse> confirmPasswordReset({
    required String token,
    required String newPassword,
    required String passwordConfirm,
  }) async {
    try {
      final response = await _apiClient.post(
        '${Endpoints.resetPassword}/confirm',
        data: {
          'token': token,
          'newPassword': newPassword,
          'passwordConfirm': passwordConfirm,
        },
      );

      return ResetPasswordResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      // Try to get from secure storage first
      final userData = await _secureStorage.getUserData();
      if (userData != null) {
        // Parse from storage - note: you may need to implement proper JSON parsing
        return UserModel.fromJson({});
      }

      // Otherwise fetch from API
      final response = await _apiClient.get('/auth/me');
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserModel> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
    String? department,
  }) async {
    try {
      final response = await _apiClient.put(
        '/auth/profile',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'phone': phone,
          'department': department,
        },
      );

      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> verifyEmail({
    required String token,
  }) async {
    try {
      await _apiClient.post(
        '/auth/verify-email',
        data: {'token': token},
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resendVerificationEmail({
    required String email,
  }) async {
    try {
      await _apiClient.post(
        '/auth/resend-verification',
        data: {'email': email},
      );
    } catch (e) {
      rethrow;
    }
  }
}
