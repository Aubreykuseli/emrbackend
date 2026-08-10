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

  /// Creates a user. The backend always generates a temporary password
  /// server-side and emails it to the new user — admins never set or see
  /// a password directly. [CreateUserResult.tempPassword] is only ever
  /// populated as a fallback when the welcome email failed to send, so
  /// the admin can hand the credentials over some other way.
  Future<CreateUserResult> createUser({
    required String email,
    required String fullName,
    required String role,
    String? departmentId,
    String? employeeNo,
    String? phone,
    String? specialization,
    String? licenseNo,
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

  // FIX (reset-password email bug): return whether the notification email
  // actually sent (mirrors CreateUserResult) instead of discarding the
  // response body entirely.
  Future<ResetPasswordResult> resetPassword(String userId, String newPassword);

  Future<void> deleteUser(String userId);
}
