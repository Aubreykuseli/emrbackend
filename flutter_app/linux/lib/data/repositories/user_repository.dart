import 'package:mustteach_emr/data/models/auth/user_model.dart';

abstract class UserRepository {
  Future<UserSearchResult> searchUsers({
    String? search,
    int page = 1,
    int limit = 50,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? role,
    String? departmentId,
    bool? isActive,
  });

  Future<UserModel> getUserById(String userId);

  Future<UserModel> createUser({
    required String email,
    required String fullName,
    required String role,
    String? departmentId,
    String? employeeNo,
    String? phone,
    String? specialization,
    String? licenseNo,
    String? password,
  });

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
  });

  Future<void> resetPassword(String userId, String newPassword);

  Future<void> deleteUser(String userId);
}
