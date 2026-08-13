import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final ApiClient _apiClient;

  UserRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('data') &&
        responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }

  @override
  Future<UserSearchResult> searchUsers({
    String? search,
    int page = 1,
    int limit = 50,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? role,
    String? departmentId,
    bool? isActive,
  }) async {
    final response = await _apiClient.get(
      Endpoints.adminUsers,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (role != null && role.isNotEmpty) 'role': role,
        if (departmentId != null && departmentId.isNotEmpty)
          'department_id': departmentId,
        if (isActive != null) 'is_active': isActive.toString(),
      },
    );

    final result = response.data as Map<String, dynamic>;
    final list = (result['data'] as List<dynamic>?) ?? [];
    final pagination = result['pagination'] as Map<String, dynamic>?;

    return UserSearchResult(
      users: list
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      currentPage: pagination?['page'] as int? ?? page,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? list.length,
      limit: pagination?['limit'] as int? ?? limit,
    );
  }

  @override
  Future<UserModel> getUserById(String userId) async {
    final response = await _apiClient.get('${Endpoints.adminUsers}/$userId');
    final data = _unwrap(response.data);
    return UserModel.fromJson(data);
  }

  @override
  Future<CreateUserResult> createUser({
    required String email,
    required String fullName,
    required String role,
    String? departmentId,
    String? employeeNo,
    String? phone,
    String? specialization,
    String? licenseNo,
  }) async {
    final response = await _apiClient.post(
      Endpoints.adminUsers,
      data: {
        'email': email,
        'fullName': fullName,
        'role': role,
        if (departmentId != null && departmentId.isNotEmpty)
          'departmentId': departmentId,
        if (employeeNo != null && employeeNo.isNotEmpty)
          'employeeNo': employeeNo,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (specialization != null && specialization.isNotEmpty)
          'specialization': specialization,
        if (licenseNo != null && licenseNo.isNotEmpty) 'licenseNo': licenseNo,
      },
    );

    final data = _unwrap(response.data);
    return CreateUserResult.fromJson(data);
  }

  @override
  Future<UserModel> updateUser(
    String userId, {
    String? fullName,
    String? email,
    String? phone,
    String? departmentId,
    String? employeeNo,
    String? specialization,
    String? licenseNo,
    bool? isActive,
    String? role,
  }) async {
    final response = await _apiClient.put(
      '${Endpoints.adminUsers}/$userId',
      data: {
        if (fullName != null && fullName.isNotEmpty) 'fullName': fullName,
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (departmentId != null && departmentId.isNotEmpty)
          'departmentId': departmentId,
        if (employeeNo != null && employeeNo.isNotEmpty)
          'employeeNo': employeeNo,
        if (specialization != null && specialization.isNotEmpty)
          'specialization': specialization,
        if (licenseNo != null && licenseNo.isNotEmpty) 'licenseNo': licenseNo,
        if (isActive != null) 'isActive': isActive,
        if (role != null && role.isNotEmpty) 'role': role,
      },
    );

    final data = _unwrap(response.data);
    return UserModel.fromJson(data);
  }

  // FIX (reset-password email bug): this used to be `Future<void>` and
  // threw away the response body entirely, so the backend's
  // `data: { email_sent: emailResult.sent }` — the exact same signal
  // createUser() already surfaces via CreateUserResult.emailSent — was
  // silently discarded. The admin always saw a blanket "Password reset
  // successfully" even on the emails that failed to deliver.
  @override
  Future<ResetPasswordResult> resetPassword(String userId, String newPassword) async {
    final response = await _apiClient.put(
      '${Endpoints.adminUsers}/$userId/password',
      data: {'newPassword': newPassword},
    );

    final data = _unwrap(response.data);
    return ResetPasswordResult.fromJson(data);
  }

  @override
  Future<void> deleteUser(String userId) async {
    await _apiClient.delete('${Endpoints.adminUsers}/$userId');
  }
}
