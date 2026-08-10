import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/allergy_model.dart';
import 'package:mustteach_emr/data/repositories/allergy_repository.dart';

class AllergyRepositoryImpl implements AllergyRepository {
  final ApiClient _apiClient;

  AllergyRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<List<AllergyModel>> getAllergies(String patientId) async {
    final response = await _apiClient.get('${Endpoints.patients}/$patientId/allergies');
    final data = (response.data as Map)['data'] as List? ?? [];
    return data.whereType<Map>().map((json) => AllergyModel.fromJson(Map<String, dynamic>.from(json))).toList();
  }

  @override
  Future<AllergyModel> recordAllergy({
    required String patientId,
    required String allergen,
    String? allergenType,
    String? reaction,
    String? severity,
  }) async {
    final response = await _apiClient.post(
      '${Endpoints.patients}/$patientId/allergies',
      data: {
        'allergen': allergen,
        if (allergenType != null) 'allergenType': allergenType,
        if (reaction != null && reaction.isNotEmpty) 'reaction': reaction,
        if (severity != null) 'severity': severity,
      },
    );
    final data = (response.data as Map)['data'] as Map;
    return AllergyModel.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<void> removeAllergy({required String patientId, required String allergyId}) async {
    await _apiClient.delete('${Endpoints.patients}/$patientId/allergies/$allergyId');
  }

  @override
  Future<AllergyCheckResult> checkDrugAllergy({
    required String patientId,
    String? drugId,
    String? drugName,
  }) async {
    final response = await _apiClient.post(
      Endpoints.pharmacyAllergyCheck,
      data: {
        'patientId': patientId,
        if (drugId != null) 'drugId': drugId,
        if (drugName != null) 'drugName': drugName,
      },
    );
    // FIX: unlike getPatientAllergies/recordAllergy (which wrap their
    // payload in {success, data}), this endpoint returns allergy_check /
    // interaction_check / safety_warnings / safe_to_prescribe directly at
    // the top level of the response — there's no 'data' key to unwrap.
    final data = response.data as Map;
    return AllergyCheckResult.fromJson(Map<String, dynamic>.from(data));
  }
}
