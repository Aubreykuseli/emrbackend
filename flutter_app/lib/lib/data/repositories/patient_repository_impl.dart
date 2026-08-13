// lib/data/repositories/patient_repository_impl.dart
//
// Offline-first rewrite (Phase 2 reference implementation).
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
import 'package:mustteach_emr/data/repositories/patient_repository.dart';

const _uuid = Uuid();

class PatientRepositoryImpl implements PatientRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  PatientRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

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
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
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
    };

    await _db.transaction(() async {
      await _db.into(_db.localPatients).insert(LocalPatientsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            firstName: firstName,
            lastName: lastName,
            middleName: Value(middleName),
            phone: Value(phone),
            phoneAlt: Value(phoneAlt),
            email: Value(email),
            address: Value(address),
            village: Value(village),
            district: Value(district),
            region: Value(region),
            country: Value(country),
            sex: Value(normalizedSex),
            genderIdentity: Value(genderIdentity),
            category: Value(normalizedCategory ?? 'outpatient'),
            dateOfBirth: Value(dateOfBirth),
            ageYears: Value(ageYears),
            imageUrl: Value(imageUrl),
            nokName: Value(nokName),
            nokPhone: Value(nokPhone),
            nokRelationship: Value(nokRelationship),
            nokAddress: Value(nokAddress),
            isDeceased: Value(isDeceased ?? false),
            dateOfDeath: Value(dateOfDeath),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'patient',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return PatientModel(
      patientId: localId,
      hospitalNo: '',
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      nationalId: nationalId ?? '',
      phone: phone ?? '',
      phoneAlt: phoneAlt,
      traditionalAuthority: traditionalAuthority,
      dateOfBirth: dateOfBirth != null ? DateTime.tryParse(dateOfBirth) : null,
      ageYears: ageYears,
      sex: normalizedSex ?? 'unknown',
      genderIdentity: genderIdentity,
      category: normalizedCategory ?? 'outpatient',
      email: email ?? '',
      address: address ?? '',
      village: village,
      district: district ?? '',
      region: region ?? '',
      passportNo: passportNo,
      country: country,
      occupation: occupation,
      schoolWorkplace: schoolWorkplace,
      religion: religion,
      imageUrl: imageUrl,
      nokName: nokName,
      nokPhone: nokPhone,
      nokRelationship: nokRelationship,
      nokAddress: nokAddress,
      referralSource: referralSource,
      referralSourceType: referralSourceType,
      isDeceased: isDeceased ?? false,
      dateOfDeath: dateOfDeath != null ? DateTime.tryParse(dateOfDeath) : null,
      biometricEnrolled: biometricEnrolled ?? false,
      biometricRef: biometricRef,
      createdAt: now,
      version: 0,
      updatedAt: now,
    );
  }

  @override
  Future<void> deletePatient(String patientId) async {
    await _apiClient.delete('${Endpoints.patients}/$patientId');
    await (_db.delete(_db.localPatients)..where((t) => t.id.equals(patientId))).go();
  }

  @override
  Future<String> resolveCurrentPatientId(String patientId) async {
    final local = await _db.getPatientByAnyId(patientId);
    return local?.id ?? patientId;
  }

  @override
  Future<String> uploadPatientPhoto(
    String patientId, {
    required Uint8List bytes,
    required String fileName,
  }) async {
    final resolvedId = await resolveCurrentPatientId(patientId);
    final formData = FormData.fromMap({
      'photo': MultipartFile.fromBytes(bytes, filename: fileName),
    });

    final response = await _apiClient.post(
      '${Endpoints.patients}/$resolvedId/photo',
      data: formData,
    );

    final data = _unwrap(response.data);
    final url = data['imageUrl']?.toString() ?? '';
    if (url.isNotEmpty) {
      await (_db.update(_db.localPatients)..where((t) => t.id.equals(resolvedId)))
          .write(LocalPatientsCompanion(imageUrl: Value(url)));
    }
    return url;
  }

  @override
  Future<PatientModel> getPatientById(String patientId) async {
    final local = await _db.getPatientById(patientId);
    if (local != null) return _fromLocal(local);

    final response = await _apiClient.get('${Endpoints.patients}/$patientId');
    final data = _unwrap(response.data);
    final model = PatientModel.fromJson(data);
    await _cacheFromServer(data);
    return model;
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
    final rows = await _db.watchPatients(searchTerm: search).first;
    var filtered = rows;
    if (category != null && category.isNotEmpty) {
      filtered = filtered.where((r) => r.category == category).toList();
    }
    if (sex != null && sex.isNotEmpty) {
      filtered = filtered.where((r) => r.sex == sex).toList();
    }
    final start = ((page - 1) * limit).clamp(0, filtered.length);
    final end = (start + limit).clamp(0, filtered.length);
    final pageRows = filtered.sublist(start, end);

    return PatientSearchResult(
      patients: pageRows.map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (filtered.length / limit).ceil().clamp(1, 1 << 30),
      total: filtered.length,
      limit: limit,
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

    final current = await _db.getPatientByAnyId(patientId);
    if (current == null) {
      throw StateError(
        'updatePatient called for a patient not present in the local cache ($patientId). '
        'Fetch via getPatientById first so a baseVersion is available to send.',
      );
    }
    // current.id is the row's live id — patientId may be a stale
    // pre-reconciliation id resolved above via localOnlyId.
    final resolvedId = current.id;

    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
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
    };

    final updatedLocal = LocalPatientsCompanion(
      firstName: firstName != null && firstName.isNotEmpty ? Value(firstName) : const Value.absent(),
      middleName: middleName != null ? Value(middleName) : const Value.absent(),
      lastName: lastName != null && lastName.isNotEmpty ? Value(lastName) : const Value.absent(),
      phone: phone != null ? Value(phone) : const Value.absent(),
      phoneAlt: phoneAlt != null ? Value(phoneAlt) : const Value.absent(),
      email: email != null ? Value(email) : const Value.absent(),
      address: address != null ? Value(address) : const Value.absent(),
      village: village != null ? Value(village) : const Value.absent(),
      district: district != null ? Value(district) : const Value.absent(),
      region: region != null ? Value(region) : const Value.absent(),
      country: country != null ? Value(country) : const Value.absent(),
      sex: normalizedSex != null ? Value(normalizedSex) : const Value.absent(),
      genderIdentity: genderIdentity != null ? Value(genderIdentity) : const Value.absent(),
      category: normalizedCategory != null ? Value(normalizedCategory) : const Value.absent(),
      dateOfBirth: dateOfBirth != null ? Value(dateOfBirth) : const Value.absent(),
      ageYears: ageYears != null ? Value(ageYears) : const Value.absent(),
      imageUrl: imageUrl != null ? Value(imageUrl) : const Value.absent(),
      nokName: nokName != null ? Value(nokName) : const Value.absent(),
      nokPhone: nokPhone != null ? Value(nokPhone) : const Value.absent(),
      nokRelationship: nokRelationship != null ? Value(nokRelationship) : const Value.absent(),
      nokAddress: nokAddress != null ? Value(nokAddress) : const Value.absent(),
      isDeceased: isDeceased != null ? Value(isDeceased) : const Value.absent(),
      dateOfDeath: dateOfDeath != null ? Value(dateOfDeath) : const Value.absent(),
      updatedAt: Value(now),
      hasPendingChanges: const Value(true),
    );

    await _db.transaction(() async {
      await (_db.update(_db.localPatients)..where((t) => t.id.equals(resolvedId)))
          .write(updatedLocal);

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'patient',
            entityId: resolvedId,
            operation: 'update',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getPatientById(resolvedId);
    return _fromLocal(refreshed!);
  }

  PatientModel _fromLocal(LocalPatient row) {
    return PatientModel(
      patientId: row.id,
      hospitalNo: row.hospitalNo ?? '',
      firstName: row.firstName,
      middleName: row.middleName,
      lastName: row.lastName,
      nationalId: '',
      phone: row.phone ?? '',
      phoneAlt: row.phoneAlt,
      traditionalAuthority: null,
      dateOfBirth: row.dateOfBirth != null ? DateTime.tryParse(row.dateOfBirth!) : null,
      ageYears: row.ageYears,
      sex: row.sex ?? 'unknown',
      genderIdentity: row.genderIdentity,
      category: row.category ?? 'outpatient',
      email: row.email ?? '',
      address: row.address ?? '',
      village: row.village,
      district: row.district ?? '',
      region: row.region ?? '',
      passportNo: null,
      country: row.country,
      occupation: null,
      schoolWorkplace: null,
      religion: null,
      imageUrl: row.imageUrl,
      nokName: row.nokName,
      nokPhone: row.nokPhone,
      nokRelationship: row.nokRelationship,
      nokAddress: row.nokAddress,
      referralSource: null,
      referralSourceType: null,
      isDeceased: row.isDeceased,
      dateOfDeath: row.dateOfDeath != null ? DateTime.tryParse(row.dateOfDeath!) : null,
      biometricEnrolled: false,
      biometricRef: null,
      createdAt: row.createdAt ?? DateTime.now(),
      version: row.version,
      updatedAt: row.updatedAt,
    );
  }

  Future<void> _cacheFromServer(Map<String, dynamic> data) async {
    await _db.upsertPatientFromServer(LocalPatientsCompanion.insert(
      id: data['patientId'] as String,
      firstName: data['firstName'] as String? ?? '',
      lastName: data['lastName'] as String? ?? '',
      middleName: Value(data['middleName'] as String?),
      hospitalNo: Value(data['hospitalNo'] as String?),
      phone: Value(data['phone'] as String?),
      version: Value(data['version'] as int? ?? 1),
      updatedAt: Value(DateTime.tryParse(data['updatedAt']?.toString() ?? '')),
      hasPendingChanges: const Value(false),
    ));
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData.containsKey('data') && responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }
}
