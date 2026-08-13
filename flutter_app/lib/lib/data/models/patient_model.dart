class PatientModel {
  final String patientId;
  final String hospitalNo;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String nationalId;
  final String phone;
  final String? phoneAlt;
  final String? traditionalAuthority;
  final DateTime? dateOfBirth;
  final int? ageYears;
  final String sex;
  final String? genderIdentity;
  final String category;
  final String email;
  final String address;
  final String? village;
  final String district;
  final String region;
  final String? passportNo;
  final String? country;
  final String? occupation;
  final String? schoolWorkplace;
  final String? religion;
  final String? imageUrl;
  final String? nokName;
  final String? nokPhone;
  final String? nokRelationship;
  final String? nokAddress;
  final String? referralSource;
  final String? referralSourceType;
  final bool isDeceased;
  final DateTime? dateOfDeath;
  final bool biometricEnrolled;
  final String? biometricRef;
  final DateTime createdAt;
  // Offline-sync fields (Phase 2). `version` is echoed back as `baseVersion`
  // on the next update so the backend can detect a conflicting concurrent
  // edit (see updatePatient in patients.controller.js). Defaults to 1 for
  // any payload that predates this field (e.g. a cached response written
  // before this migration).
  final int version;
  final DateTime? updatedAt;

  PatientModel({
    required this.patientId,
    required this.hospitalNo,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.nationalId,
    required this.phone,
    this.phoneAlt,
    this.traditionalAuthority,
    this.dateOfBirth,
    this.ageYears,
    required this.sex,
    this.genderIdentity,
    required this.category,
    required this.email,
    required this.address,
    this.village,
    required this.district,
    required this.region,
    this.passportNo,
    this.country,
    this.occupation,
    this.schoolWorkplace,
    this.religion,
    this.imageUrl,
    this.nokName,
    this.nokPhone,
    this.nokRelationship,
    this.nokAddress,
    this.referralSource,
    this.referralSourceType,
    required this.isDeceased,
    this.dateOfDeath,
    this.biometricEnrolled = false,
    this.biometricRef,
    required this.createdAt,
    this.version = 1,
    this.updatedAt,
  });

  String get fullName => [firstName, middleName, lastName]
      .where((part) => part != null && part.trim().isNotEmpty)
      .map((part) => part!.trim())
      .join(' ');

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      patientId: json['patientId']?.toString() ?? json['id']?.toString() ?? '',
      hospitalNo: json['hospitalNo']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      middleName: json['middleName']?.toString() ?? json['middle_name']?.toString(),
      lastName: json['lastName']?.toString() ?? '',
      nationalId: json['nationalId']?.toString() ?? json['national_id']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      phoneAlt: json['phoneAlt']?.toString() ?? json['phone_alt']?.toString(),
      traditionalAuthority: json['traditionalAuthority']?.toString() ?? json['traditional_authority']?.toString(),
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'].toString())
          : null,
      ageYears: () {
        final ageValue = json['age'] ?? json['ageYears'] ?? json['age_years'];
        if (ageValue is int) return ageValue;
        if (ageValue is String) return int.tryParse(ageValue);
        return null;
      }(),
      sex: json['sex']?.toString() ?? 'unknown',
      genderIdentity: json['genderIdentity']?.toString() ?? json['gender_identity']?.toString(),
      category: json['category']?.toString() ?? 'outpatient',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      village: json['village']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
      region: json['region']?.toString() ?? '',
      passportNo: json['passportNo']?.toString() ?? json['passport_no']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      occupation: json['occupation']?.toString() ?? '',
      schoolWorkplace: json['schoolWorkplace']?.toString() ?? json['school_workplace']?.toString() ?? '',
      religion: json['religion']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? json['image_url']?.toString() ?? '',
      nokName: json['nokName']?.toString() ?? json['nok_name']?.toString() ?? '',
      nokPhone: json['nokPhone']?.toString() ?? json['nok_phone']?.toString() ?? '',
      nokRelationship: json['nokRelationship']?.toString() ?? json['nok_relationship']?.toString() ?? '',
      nokAddress: json['nokAddress']?.toString() ?? json['nok_address']?.toString(),
      referralSource: json['referralSource']?.toString() ?? json['referral_source']?.toString(),
      referralSourceType: json['referralSourceType']?.toString() ?? json['referral_source_type']?.toString(),
      isDeceased: json['isDeceased'] ?? json['is_deceased'] ?? false,
      dateOfDeath: json['dateOfDeath'] != null
          ? DateTime.tryParse(json['dateOfDeath'].toString())
          : json['date_of_death'] != null
              ? DateTime.tryParse(json['date_of_death'].toString())
              : null,
      biometricEnrolled: json['biometricEnrolled'] ?? json['biometric_enrolled'] ?? false,
      biometricRef: json['biometricRef']?.toString() ?? json['biometric_ref']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? json['created_at']?.toString() ?? '') ?? DateTime.now(),
      version: () {
        final v = json['version'];
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 1;
        return 1;
      }(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? json['updated_at']?.toString() ?? ''),
    );
  }

  /// Returns a copy with the given fields replaced. [patientId] was added
  /// alongside the pushEntityNow-before-photo-upload fix (see
  /// patient_form_screen._uploadPendingPhoto) — a freshly created patient's
  /// id can change from the local-only id to the server id once its create
  /// mutation syncs, and the form needs to carry that forward so navigation
  /// after save lands on the right patient.
  PatientModel copyWith({String? imageUrl, String? patientId}) {
    return PatientModel(
      patientId: patientId ?? this.patientId,
      hospitalNo: hospitalNo,
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      nationalId: nationalId,
      phone: phone,
      phoneAlt: phoneAlt,
      traditionalAuthority: traditionalAuthority,
      dateOfBirth: dateOfBirth,
      ageYears: ageYears,
      sex: sex,
      genderIdentity: genderIdentity,
      category: category,
      email: email,
      address: address,
      village: village,
      district: district,
      region: region,
      passportNo: passportNo,
      country: country,
      occupation: occupation,
      schoolWorkplace: schoolWorkplace,
      religion: religion,
      imageUrl: imageUrl ?? this.imageUrl,
      nokName: nokName,
      nokPhone: nokPhone,
      nokRelationship: nokRelationship,
      nokAddress: nokAddress,
      referralSource: referralSource,
      referralSourceType: referralSourceType,
      isDeceased: isDeceased,
      dateOfDeath: dateOfDeath,
      biometricEnrolled: biometricEnrolled,
      biometricRef: biometricRef,
      createdAt: createdAt,
      version: version,
      updatedAt: updatedAt,
    );
  }
}

class PatientSearchResult {
  final List<PatientModel> patients;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  PatientSearchResult({
    required this.patients,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });
}
