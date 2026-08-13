import 'package:mustteach_emr/data/models/imaging_model.dart';

abstract class ImagingRepository {
  Future<List<ImagingRequestModel>> getPatientRequests(String patientId, {int page = 1, int limit = 20});

  /// ADDED: paginated, searchable, sortable list of imaging requests
  /// across every patient — what the Imaging screen's main table now
  /// pulls from by default, instead of requiring a patient to be
  /// selected first.
  Future<ImagingRequestSearchResult> searchRequests({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'requested_at',
    String orderDir = 'desc',
    String? status,
    String? priority,
    String? modality,
  });

  Future<ImagingRequestModel> getRequest(String requestId);

  Future<ImagingRequestModel> createRequest({
    required String patientId,
    String? encounterId,
    required String modalityType,
    required String bodyPart,
    String? clinicalIndication,
    String priority = 'routine',
    bool? isPregnant,
    bool contrastRequired = false,
    bool contrastAllergy = false,
    bool acknowledgeRisk = false,
    String? riskAcknowledgmentReason,
  });

  Future<ImagingRequestModel> updateRequest(
    String requestId, {
    String? priority,
    String? clinicalIndication,
    bool? contrastRequired,
    bool? contrastAllergy,
    bool acknowledgeRisk = false,
    String? riskAcknowledgmentReason,
  });

  /// Null if no result has been reported for this request yet.
  Future<ImagingResultModel?> getResultForRequest(String requestId);

  Future<ImagingResultModel> createResult({
    required String requestId,
    required String patientId,
    String? findings,
    String? impressions,
    String? recommendations,
    bool isAbnormal = false,
    bool isCritical = false,
  });

  Future<ImagingResultModel> signResult(String resultId);
}
