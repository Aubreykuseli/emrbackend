import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
import 'package:mustteach_emr/data/repositories/patient_repository.dart';
import 'package:mustteach_emr/data/repositories/patient_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

class PatientState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final PatientSearchResult? searchResult;

  PatientState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
  });

  PatientState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    PatientSearchResult? searchResult,
    bool clearError = false,
  }) {
    return PatientState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
    );
  }
}

class PatientNotifier extends StateNotifier<PatientState> {
  final PatientRepository _repository;

  PatientNotifier(this._repository) : super(PatientState());

  Future<void> searchPatients({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? category,
    String? sex,
  }) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final result = await _repository.searchPatients(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        category: category,
        sex: sex,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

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
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final patient = await _repository.createPatient(
        firstName: firstName,
        lastName: lastName,
        middleName: middleName,
        dateOfBirth: dateOfBirth,
        ageYears: ageYears,
        sex: sex,
        genderIdentity: genderIdentity,
        nationalId: nationalId,
        passportNo: passportNo,
        phone: phone,
        phoneAlt: phoneAlt,
        email: email,
        address: address,
        village: village,
        traditionalAuthority: traditionalAuthority,
        district: district,
        region: region,
        country: country,
        occupation: occupation,
        schoolWorkplace: schoolWorkplace,
        religion: religion,
        imageUrl: imageUrl,
        category: category,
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
      );
      state = state.copyWith(isSaving: false);
      await searchPatients();
      return patient;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      rethrow;
    }
  }

  /// Returns the updated [PatientModel] on success (so callers can navigate
  /// straight to that patient's detail screen without a second fetch), or
  /// `null` on failure (with `state.error` set for the caller to surface).
  Future<PatientModel?> updatePatient(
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
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final patient = await _repository.updatePatient(
        patientId,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        sex: sex,
        genderIdentity: genderIdentity,
        nationalId: nationalId,
        passportNo: passportNo,
        ageYears: ageYears,
        phone: phone,
        phoneAlt: phoneAlt,
        email: email,
        address: address,
        village: village,
        traditionalAuthority: traditionalAuthority,
        district: district,
        region: region,
        country: country,
        occupation: occupation,
        schoolWorkplace: schoolWorkplace,
        religion: religion,
        imageUrl: imageUrl,
        category: category,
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
      );
      state = state.copyWith(isSaving: false);
      await searchPatients();
      return patient;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }

  Future<void> deletePatient(String patientId) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.deletePatient(patientId);
      final current = state.searchResult;
      if (current != null) {
        final updated = current.patients.where((p) => p.patientId != patientId).toList();
        state = state.copyWith(
          isSaving: false,
          searchResult: PatientSearchResult(
            patients: updated,
            currentPage: current.currentPage,
            totalPages: current.totalPages,
            total: current.total - 1,
            limit: current.limit,
          ),
        );
      } else {
        state = state.copyWith(isSaving: false);
      }
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }
}

final patientRepositoryProvider = Provider<PatientRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return PatientRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final patientProvider = StateNotifierProvider<PatientNotifier, PatientState>((ref) {
  final repo = ref.watch(patientRepositoryProvider);
  return PatientNotifier(repo);
});
