import 'package:mustteach_emr/data/models/incident_model.dart';

/// Incidents is deliberately online-only, same reasoning as
/// TheatreRepository: incident governance (review/close) needs a live,
/// shared view across every device for the governance team, and there is
/// no local schema table for it.
abstract class IncidentRepository {
  Future<IncidentSearchResult> searchIncidents({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'incident_date',
    String orderDir = 'desc',
    String? incidentType,
    String? severity,
    String? status,
  });

  Future<IncidentModel> getIncidentById(String incidentId);

  Future<IncidentModel> reportIncident({
    String? patientId,
    String? encounterId,
    String? incidentDate,
    required String incidentType,
    required String description,
    String? immediateAction,
    String severity,
  });

  Future<IncidentModel> reviewIncident(
    String incidentId, {
    String? status,
    String? reviewNotes,
    String? rootCause,
    String? correctiveAction,
  });

  Future<IncidentModel> closeIncident(
    String incidentId, {
    String? resolutionNotes,
    String? correctiveActions,
  });
}
