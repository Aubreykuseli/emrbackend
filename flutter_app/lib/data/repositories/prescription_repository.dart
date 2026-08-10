import 'package:mustteach_emr/data/models/prescription_model.dart';
import 'package:mustteach_emr/data/local/prescription_offline_store.dart';

/// See PrescriptionOfflineStore's doc comment for exactly what "offline"
/// means here and how it differs from the Drift-backed entities
/// elsewhere in this app (lab orders, vitals, admissions, etc.).
abstract class PrescriptionRepository {
  Future<PrescriptionSearchResult> searchPrescriptions({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? patientId,
    String? status,
  });

  Future<PrescriptionModel> getPrescription(String prescriptionId);

  Future<PrescriptionSearchResult> getPatientPrescriptions(
    String patientId, {
    int page = 1,
    int limit = 20,
  });

  Future<PrescriptionModel> createPrescription({
    required String patientId,
    String? encounterId,
    String? drugId,
    required String drugName,
    String? formulation,
    String? strength,
    required String dose,
    required String route,
    required String frequency,
    String? duration,
    String? indication,
    String? specialInstructions,
    int? quantity,
    int? refillsAllowed,
    // Only used for the offline optimistic row (never sent to the API) —
    // the display label of whichever patient the user picked, since the
    // offline path has no way to look the name back up from patientId
    // alone. See PrescriptionModel.fromPendingPayload.
    String? patientDisplayName,
  });

  Future<PrescriptionModel> updatePrescription(
    String prescriptionId, {
    String? dose,
    String? frequency,
    String? duration,
    String? specialInstructions,
  });

  Future<DispenseResult> dispensePrescription(
    String prescriptionId, {
    required int quantityDispensed,
    String? batchNo,
    String? expiryDate,
    bool? counsellingGiven,
  });

  Future<void> cancelPrescription(String prescriptionId, {String? reason});

  /// Number of prescriptions created offline and not yet pushed to the
  /// server.
  Future<int> pendingSyncCount();

  /// Attempts to push every queued offline-created prescription. Silently
  /// leaves still-unreachable ones queued (no connectivity); logs a
  /// lastError on ones the server actually rejected (e.g. validation)
  /// so flushPending doesn't spin on them forever, but doesn't drop them —
  /// a human still needs to look at those. Call this after reconnecting
  /// or from a manual "Sync now" action.
  Future<void> flushPending();
}
