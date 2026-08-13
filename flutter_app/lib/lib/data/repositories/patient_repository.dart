import 'dart:typed_data';
import 'package:mustteach_emr/data/models/patient_model.dart';

abstract class PatientRepository {
  Future<PatientSearchResult> searchPatients({
    String? search,
    int page,
    int limit,
    String orderBy,
    String orderDir,
    String? category,
    String? sex,
  });

  Future<PatientModel> getPatientById(String patientId);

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
  });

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
  });

  Future<String> uploadPatientPhoto(
    String patientId, {
    required Uint8List bytes,
    required String fileName,
  });

  /// Resolves a possibly-stale patientId (e.g. the local-only id
  /// returned by createPatient, before its create mutation has synced)
  /// to whatever id the row currently lives under locally. Returns
  /// [patientId] unchanged if no local row matches either its id or
  /// localOnlyId.
  Future<String> resolveCurrentPatientId(String patientId);

  Future<void> deletePatient(String patientId);
}
