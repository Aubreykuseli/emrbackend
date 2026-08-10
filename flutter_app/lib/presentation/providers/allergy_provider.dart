import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/allergy_model.dart';
import 'package:mustteach_emr/data/repositories/allergy_repository.dart';
import 'package:mustteach_emr/data/repositories/allergy_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

final allergyRepositoryProvider = Provider<AllergyRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AllergyRepositoryImpl(apiClient: apiClient);
});

class AllergyState {
  final List<AllergyModel> allergies;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  const AllergyState({
    this.allergies = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
  });

  List<AllergyModel> get active => allergies.where((a) => a.status == 'active').toList();
  bool get hasActiveAllergies => active.isNotEmpty;
  bool get hasHighSeverityAllergy => active.any((a) => a.isHighSeverity);

  AllergyState copyWith({
    List<AllergyModel>? allergies,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
  }) {
    return AllergyState(
      allergies: allergies ?? this.allergies,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Keyed per-patient (`.family`) — the banner on a patient's screen only
/// ever needs that one patient's allergies, and this way switching
/// between patients doesn't leave stale state behind or refetch
/// unnecessarily if you navigate back to a patient already loaded this
/// session.
class AllergyNotifier extends StateNotifier<AllergyState> {
  final AllergyRepository _repository;
  final String patientId;

  AllergyNotifier(this._repository, this.patientId) : super(const AllergyState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final allergies = await _repository.getAllergies(patientId);
      state = state.copyWith(allergies: allergies, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> recordAllergy({
    required String allergen,
    String? allergenType,
    String? reaction,
    String? severity,
  }) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final created = await _repository.recordAllergy(
        patientId: patientId,
        allergen: allergen,
        allergenType: allergenType,
        reaction: reaction,
        severity: severity,
      );
      state = state.copyWith(allergies: [created, ...state.allergies], isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> removeAllergy(String allergyId) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _repository.removeAllergy(patientId: patientId, allergyId: allergyId);
      state = state.copyWith(
        allergies: state.allergies.where((a) => a.id != allergyId).toList(),
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final allergyProvider = StateNotifierProvider.family<AllergyNotifier, AllergyState, String>((ref, patientId) {
  final repository = ref.watch(allergyRepositoryProvider);
  return AllergyNotifier(repository, patientId);
});
