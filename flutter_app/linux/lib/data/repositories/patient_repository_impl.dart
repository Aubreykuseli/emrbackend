import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
import 'package:mustteach_emr/data/repositories/patient_repository.dart';

class PatientRepositoryImpl implements PatientRepository {
  final ApiClient _apiClient;

  PatientRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<PatientModel> createPatient({
    required String firstName,
    required String lastName,
    String? middleName,
    String? dateOfBirth,
    int? ageYears,
    String? sex,
    String? genderIdentity,
    String? nationalId,
    String? passportNo,
    String? phone,
    String? phoneAlt,
    String? email,
    String? address,
    String? village,
    String? traditionalAuthority,
    String? district,
    String? region,
    String? country,
    String? occupation,
    String? schoolWorkplace,
    String? religion,
    String? imageUrl,
    String? category,
    String? nokName,
    String? nokPhone,
    String? nokRelationship,
    String? nokAddress,
    String? referralSource,
    String? referralSourceType,
    bool? isDeceased,
    String? dateOfDeath,
    bool? biometricEnrolled,
    String? biometricRef,
  }) async {
    final normalizedSex = sex?.trim().isNotEmpty == true ? sex!.trim().toLowerCase() : null;
    final normalizedCategory = category?.trim().isNotEmpty == true ? category!.trim().toLowerCase() : null;

    final response = await _apiClient.post(
      Endpoints.patients,
      data: {
        'firstName': firstName,
        if (middleName != null && middleName.isNotEmpty) 'middleName': middleName,
        'lastName': lastName,
        if (dateOfBirth != null && dateOfBirth.isNotEmpty) 'dateOfBirth': dateOfBirth,
        if (ageYears != null) 'ageYears': ageYears,
        if (normalizedSex != null) 'sex': normalizedSex,
        if (genderIdentity != null && genderIdentity.isNotEmpty) 'genderIdentity': genderIdentity,
        if (nationalId != null && nationalId.isNotEmpty) 'nationalId': nationalId,
        if (passportNo != null && passportNo.isNotEmpty) 'passportNo': passportNo,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (phoneAlt != null && phoneAlt.isNotEmpty) 'phoneAlt': phoneAlt,
        if (email != null && email.isNotEmpty) 'email': email,
        if (address != null && address.isNotEmpty) 'address': address,
        if (village != null && village.isNotEmpty) 'village': village,
        if (traditionalAuthority != null && traditionalAuthority.isNotEmpty) 'traditionalAuthority': traditionalAuthority,
        if (district != null && district.isNotEmpty) 'district': district,
        if (region != null && region.isNotEmpty) 'region': region,
        if (country != null && country.isNotEmpty) 'country': country,
        if (occupation != null && occupation.isNotEmpty) 'occupation': occupation,
        if (schoolWorkplace != null && schoolWorkplace.isNotEmpty) 'schoolWorkplace': schoolWorkplace,
        if (religion != null && religion.isNotEmpty) 'religion': religion,
        if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
        if (normalizedCategory != null) 'category': normalizedCategory,
        if (nokName != null && nokName.isNotEmpty) 'nok_name': nokName,
        if (nokPhone != null && nokPhone.isNotEmpty) 'nok_phone': nokPhone,
        if (nokRelationship != null && nokRelationship.isNotEmpty) 'nok_relationship': nokRelationship,
        if (nokAddress != null && nokAddress.isNotEmpty) 'nok_address': nokAddress,
        if (referralSource != null && referralSource.isNotEmpty) 'referralSource': referralSource,
        if (referralSourceType != null && referralSourceType.isNotEmpty) 'referralSourceType': referralSourceType,
        if (isDeceased != null) 'isDeceased': isDeceased,
        if (dateOfDeath != null && dateOfDeath.isNotEmpty) 'dateOfDeath': dateOfDeath,
        if (biometricEnrolled != null) 'biometricEnrolled': biometricEnrolled,
        if (biometricRef != null && biometricRef.isNotEmpty) 'biometricRef': biometricRef,
      },
    );

    final data = _unwrap(response.data);
    return PatientModel.fromJson(data);
  }

  @override
  Future<void> deletePatient(String patientId) async {
    await _apiClient.delete('${Endpoints.patients}/$patientId');
  }

  @override
  Future<String> uploadPatientPhoto(
    String patientId, {
    required Uint8List bytes,
    required String fileName,
  }) async {
    final formData = FormData.fromMap({
      'photo': MultipartFile.fromBytes(bytes, filename: fileName),
    });

    final response = await _apiClient.post(
      '${Endpoints.patients}/$patientId/photo',
      data: formData,
    );

    final data = _unwrap(response.data);
    return data['imageUrl']?.toString() ?? '';
  }

  @override
  Future<PatientModel> getPatientById(String patientId) async {
    final response = await _apiClient.get('${Endpoints.patients}/$patientId');
    final data = _unwrap(response.data);
    return PatientModel.fromJson(data);
  }

  @override
  Future<PatientSearchResult> searchPatients({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? category,
    String? sex,
  }) async {
    final response = await _apiClient.get(
      Endpoints.patients,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (category != null && category.isNotEmpty) 'category': category,
        if (sex != null && sex.isNotEmpty) 'sex': sex,
      },
    );

    final result = response.data as Map<String, dynamic>;
    final list = (result['data'] as List<dynamic>?) ?? [];
    final pagination = result['pagination'] as Map<String, dynamic>?;

    return PatientSearchResult(
      patients: list.map((item) => PatientModel.fromJson(item as Map<String, dynamic>)).toList(),
      currentPage: pagination?['currentPage'] as int? ?? page,
      totalPages: pagination?['totalPages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? list.length,
      limit: pagination?['limit'] as int? ?? limit,
    );
  }

  @override
  Future<PatientModel> updatePatient(
    String patientId, {
    String? firstName,
    String? middleName,
    String? lastName,
    String? dateOfBirth,
    String? sex,
    String? genderIdentity,
    String? nationalId,
    String? passportNo,
    int? ageYears,
    String? phone,
    String? phoneAlt,
    String? email,
    String? address,
    String? village,
    String? traditionalAuthority,
    String? district,
    String? region,
    String? country,
    String? occupation,
    String? schoolWorkplace,
    String? religion,
    String? imageUrl,
    String? category,
    String? nokName,
    String? nokPhone,
    String? nokRelationship,
    String? nokAddress,
    String? referralSource,
    String? referralSourceType,
    bool? isDeceased,
    String? dateOfDeath,
    bool? biometricEnrolled,
    String? biometricRef,
  }) async {
    final normalizedSex = sex?.trim().isNotEmpty == true ? sex!.trim().toLowerCase() : null;
    final normalizedCategory = category?.trim().isNotEmpty == true ? category!.trim().toLowerCase() : null;

    final response = await _apiClient.put(
      '${Endpoints.patients}/$patientId',
      data: {
        if (firstName != null && firstName.isNotEmpty) 'firstName': firstName,
        if (middleName != null) 'middleName': middleName,
        if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
        if (dateOfBirth != null && dateOfBirth.isNotEmpty) 'dateOfBirth': dateOfBirth,
        if (genderIdentity != null && genderIdentity.isNotEmpty) 'genderIdentity': genderIdentity,
        if (nationalId != null && nationalId.isNotEmpty) 'nationalId': nationalId,
        if (passportNo != null && passportNo.isNotEmpty) 'passportNo': passportNo,
        if (ageYears != null) 'ageYears': ageYears,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (phoneAlt != null && phoneAlt.isNotEmpty) 'phoneAlt': phoneAlt,
        if (email != null && email.isNotEmpty) 'email': email,
        if (address != null && address.isNotEmpty) 'address': address,
        if (village != null && village.isNotEmpty) 'village': village,
        if (traditionalAuthority != null && traditionalAuthority.isNotEmpty) 'traditionalAuthority': traditionalAuthority,
        if (district != null && district.isNotEmpty) 'district': district,
        if (region != null && region.isNotEmpty) 'region': region,
        if (country != null && country.isNotEmpty) 'country': country,
        if (occupation != null && occupation.isNotEmpty) 'occupation': occupation,
        if (schoolWorkplace != null && schoolWorkplace.isNotEmpty) 'schoolWorkplace': schoolWorkplace,
        if (religion != null && religion.isNotEmpty) 'religion': religion,
        if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
        if (normalizedSex != null) 'sex': normalizedSex,
        if (normalizedCategory != null) 'category': normalizedCategory,
        if (nokName != null && nokName.isNotEmpty) 'nok_name': nokName,
        if (nokPhone != null && nokPhone.isNotEmpty) 'nok_phone': nokPhone,
        if (nokRelationship != null && nokRelationship.isNotEmpty) 'nok_relationship': nokRelationship,
        if (nokAddress != null && nokAddress.isNotEmpty) 'nok_address': nokAddress,
        if (referralSource != null && referralSource.isNotEmpty) 'referralSource': referralSource,
        if (referralSourceType != null && referralSourceType.isNotEmpty) 'referralSourceType': referralSourceType,
        if (isDeceased != null) 'isDeceased': isDeceased,
        if (dateOfDeath != null && dateOfDeath.isNotEmpty) 'dateOfDeath': dateOfDeath,
        if (biometricEnrolled != null) 'biometricEnrolled': biometricEnrolled,
        if (biometricRef != null && biometricRef.isNotEmpty) 'biometricRef': biometricRef,
      },
    );

    final data = _unwrap(response.data);
    return PatientModel.fromJson(data);
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData.containsKey('data') && responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }
}
