import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// Normalises the raw JSON from any backend endpoint into a consistent shape.
/// Backend endpoints return different field names:
///   login / register / me → { userId or id, email, fullName, role, departmentId, ... }
/// This factory handles all variants so fromJson never crashes.
@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String role;
  final String? department;
  final String? staffId;
  final String? licenseNumber;
  final String? specialization;
  final String? imageUrl;
  final bool mfaEnabled;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.role,
    this.department,
    this.staffId,
    this.licenseNumber,
    this.specialization,
    this.imageUrl,
    this.mfaEnabled = false,
    this.active = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Master fromJson — handles every backend endpoint variant safely.
  factory UserModel.fromJson(Map<String, dynamic> raw) {
    // 1. Work on a mutable copy
    final json = Map<String, dynamic>.from(raw);

    // 2. id — backend sends 'userId' (login/register/me) or 'id'
    json['id'] = (json['id'] ?? json['userId'] ?? '').toString();

    // 3. email
    json['email'] = (json['email'] ?? '').toString();

    // 4. fullName → firstName + lastName
    final fullName = (json['fullName'] ?? json['full_name'] ?? '').toString().trim();
    final parts = fullName.isNotEmpty ? fullName.split(' ') : [];
    json['firstName'] = parts.isNotEmpty ? parts.first : '';
    json['lastName'] = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    // 5. role
    json['role'] = (json['role'] ?? 'unknown').toString();

    // 6. department — backend sends 'departmentId', 'department_id', or a joined
    // object when the admin list query includes department metadata.
    final rawDepartment = json['departmentId'] ?? json['department_id'] ?? json['department'];
    if (rawDepartment is Map) {
      json['department'] = (rawDepartment['name'] ??
              rawDepartment['departmentName'] ??
              rawDepartment['department_name'] ??
              rawDepartment['id'] ??
              rawDepartment['departmentId'] ??
              rawDepartment['department_id'] ??
              '')
          .toString();
    } else {
      json['department'] = rawDepartment;
    }

    // 7. mfaEnabled — backend sends 'mfaEnabled' or 'mfa_enabled'
    json['mfaEnabled'] = json['mfaEnabled'] ?? json['mfa_enabled'] ?? false;

    // 7b. staffId / licenseNumber / specialization — backend sends
    // 'employee_no', 'license_no', 'specialization' (snake_case / plain).
    json['staffId'] = json['staffId'] ?? json['employee_no'] ?? json['employeeNo'];
    json['licenseNumber'] =
        json['licenseNumber'] ?? json['license_no'] ?? json['licenseNo'];
    json['specialization'] = json['specialization'];
    json['imageUrl'] = json['imageUrl'] ?? json['image_url'];

    // 8. active — backend sends 'isActive' or 'active' or 'is_active'
    json['active'] = json['active'] ?? json['isActive'] ?? json['is_active'] ?? true;

    // 9. timestamps — backend sends snake_case; default to now if missing
    final now = DateTime.now().toIso8601String();
    json['createdAt'] = json['createdAt'] ?? json['created_at'] ?? now;
    json['updatedAt'] = json['updatedAt'] ?? json['updated_at'] ?? now;

    return _$UserModelFromJson(json);
  }

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  String get fullName => lastName.isNotEmpty ? '$firstName $lastName' : firstName;

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l';
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? role,
    String? department,
    String? staffId,
    String? licenseNumber,
    String? specialization,
    String? imageUrl,
    bool? mfaEnabled,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      department: department ?? this.department,
      staffId: staffId ?? this.staffId,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      specialization: specialization ?? this.specialization,
      imageUrl: imageUrl ?? this.imageUrl,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'UserModel(id: $id, email: $email, fullName: $fullName, role: $role)';
}

class UserSearchResult {
  final List<UserModel> users;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  UserSearchResult({
    required this.users,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });
}

@JsonSerializable()
class RoleModel {
  final String id;
  final String name;
  final String description;
  final List<String> permissions;

  RoleModel({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) =>
      _$RoleModelFromJson(json);
  Map<String, dynamic> toJson() => _$RoleModelToJson(this);

  @override
  String toString() => 'RoleModel(id: $id, name: $name)';
}

@JsonSerializable()
class TokenModel {
  final String accessToken;
  final String? refreshToken;
  final String tokenType;
  final int expiresIn;

  TokenModel({
    required this.accessToken,
    this.refreshToken,
    this.tokenType = 'Bearer',
    required this.expiresIn,
  });

  DateTime get expiryTime => DateTime.now().add(Duration(seconds: expiresIn));
  bool get isExpired => DateTime.now().isAfter(expiryTime);
  bool get isExpiringSoon =>
      DateTime.now()
          .add(const Duration(minutes: 5))
          .isAfter(expiryTime);

  factory TokenModel.fromJson(Map<String, dynamic> json) =>
      _$TokenModelFromJson(json);
  Map<String, dynamic> toJson() => _$TokenModelToJson(this);

  @override
  String toString() =>
      'TokenModel(tokenType: $tokenType, expiresIn: $expiresIn)';
}
