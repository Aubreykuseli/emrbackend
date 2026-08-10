import 'package:mustteach_emr/data/models/report_model.dart';

abstract class ReportsRepository {
  Future<List<UserActivityReportRow>> fetchUserActivityReport({
    DateTime? fromDate,
    DateTime? toDate,
    String? userId,
  });

  Future<List<DataModificationReportRow>> fetchDataModificationReport({
    DateTime? fromDate,
    DateTime? toDate,
    String? tableName,
  });

  Future<ComplianceSummaryReport> fetchComplianceSummary({
    DateTime? fromDate,
    DateTime? toDate,
  });
}
