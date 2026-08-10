import 'package:mustteach_emr/data/models/lab_order_model.dart';

abstract class LabOrderRepository {
  Future<LabOrderSearchResult> searchLabOrders({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? patientId,
    String? status,
    String? priority,
  });

  Future<LabOrderModel> getLabOrderById(String orderId);

  /// Online-only — results were only ever viewable nested under their
  /// order before this; there's no local Drift cache for lab_results (see
  /// migrations/2026080203_lab_orders_offline_sync.sql's scope note), so
  /// this always calls the API directly.
  Future<LabResultSearchResult> searchLabResults({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? patientId,
    String? orderId,
    String? resultStatus,
    bool? isAbnormal,
    bool? isCritical,
  });

  Future<LabOrderModel> createLabOrder({
    required String patientId,
    String? encounterId,
    String? panelId,
    required String testName,
    String? clinicalIndication,
    String priority = 'routine',
    String? sampleType,
    // Display-only values the caller already has — see
    // EncounterRepository's matching comment.
    String? patientDisplayName,
    String? patientHospitalNo,
  });

  /// Online-only — see migrations/2026080203_lab_orders_offline_sync.sql's
  /// scope note for why status transitions aren't queued for offline sync.
  Future<LabOrderModel> updateLabOrderStatus(String orderId, String status);

  /// Online-only, same reasoning.
  Future<List<LabResultModel>> getOrderResults(String orderId);

  /// Online-only, same reasoning.
  Future<LabResultModel> createLabResult({
    required String orderId,
    required String patientId,
    required String testName,
    String? resultValue,
    double? resultNumeric,
    String? unit,
    String? referenceRange,
    String? interpretation,
    bool isAbnormal = false,
    bool isCritical = false,
  });

  /// Online-only, same reasoning.
  Future<void> verifyLabResult(String resultId);
}
