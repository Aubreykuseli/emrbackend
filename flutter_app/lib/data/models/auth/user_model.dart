import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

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
    this.mfaEnabled = false,
    this.active = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get full name
  String get fullName => '$firstName $lastName';

  /// Get initials
  String get initials => '${firstName[0]}${lastName[0]}';

  /// Create copy with modifications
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
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  @override
  String toString() => 'UserModel(id: $id, email: $email, fullName: $fullName, role: $role)';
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

  factory RoleModel.fromJson(Map<String, dynamic> json) => _$RoleModelFromJson(json);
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

  /// Get expiry time
  DateTime get expiryTime => DateTime.now().add(Duration(seconds: expiresIn));

  /// Check if token is expired
  bool get isExpired => DateTime.now().isAfter(expiryTime);

  /// Check if token is expiring soon (within 5 minutes)
  bool get isExpiringSoon {
    final bufferTime = DateTime.now().add(const Duration(minutes: 5));
    return bufferTime.isAfter(expiryTime);
  }

  factory TokenModel.fromJson(Map<String, dynamic> json) => _$TokenModelFromJson(json);
  Map<String, dynamic> toJson() => _$TokenModelToJson(this);

  @override
  String toString() => 'TokenModel(tokenType: $tokenType, expiresIn: $expiresIn)';
}
