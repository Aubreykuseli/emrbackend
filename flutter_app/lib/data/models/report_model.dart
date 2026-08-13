/// Data model for GET /api/audit/reports/system-overview — the full
/// whole-system report computed live by audit.controller.js
/// (exports.getSystemOverview). Plain manual fromJson, matching the
/// convention used by dashboard_model.dart, audit_model.dart, etc.
///
/// This backs the Reports screen: top-line KPIs, one stat block per
/// sidebar module, role/status/payer distributions (for pie charts),
/// and 7-day trends (for line/bar charts).
library;

class ReportKpis {
  final int totalUsers;
  final int activeUsers;
  final int totalPatients;
  final int newPatientsThisMonth;
  final int appointmentsToday;
  final int activeAdmissions;
  final int icuOccupied;
  final int dialysisPatients;
  final int openIncidents;
  final double revenueToday;
  final double revenueMonth;
  final double outstandingBalance;
  final int revenueTrendPct;

  ReportKpis({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalPatients,
    required this.newPatientsThisMonth,
    required this.appointmentsToday,
    required this.activeAdmissions,
    required this.icuOccupied,
    required this.dialysisPatients,
    required this.openIncidents,
    required this.revenueToday,
    required this.revenueMonth,
    required this.outstandingBalance,
    required this.revenueTrendPct,
  });

  factory ReportKpis.fromJson(Map<String, dynamic> json) {
    return ReportKpis(
      totalUsers: (json['total_users'] as num?)?.toInt() ?? 0,
      activeUsers: (json['active_users'] as num?)?.toInt() ?? 0,
      totalPatients: (json['total_patients'] as num?)?.toInt() ?? 0,
      newPatientsThisMonth: (json['new_patients_this_month'] as num?)?.toInt() ?? 0,
      appointmentsToday: (json['appointments_today'] as num?)?.toInt() ?? 0,
      activeAdmissions: (json['active_admissions'] as num?)?.toInt() ?? 0,
      icuOccupied: (json['icu_occupied'] as num?)?.toInt() ?? 0,
      dialysisPatients: (json['dialysis_patients'] as num?)?.toInt() ?? 0,
      openIncidents: (json['open_incidents'] as num?)?.toInt() ?? 0,
      revenueToday: (json['revenue_today'] as num?)?.toDouble() ?? 0,
      revenueMonth: (json['revenue_month'] as num?)?.toDouble() ?? 0,
      outstandingBalance: (json['outstanding_balance'] as num?)?.toDouble() ?? 0,
      revenueTrendPct: (json['revenue_trend_pct'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReportModulePatients {
  final int total;
  final int newThisMonth;
  ReportModulePatients({required this.total, required this.newThisMonth});
  factory ReportModulePatients.fromJson(Map<String, dynamic> json) => ReportModulePatients(
        total: (json['total'] as num?)?.toInt() ?? 0,
        newThisMonth: (json['new_this_month'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleAppointments {
  final int today;
  final int thisWeek;
  ReportModuleAppointments({required this.today, required this.thisWeek});
  factory ReportModuleAppointments.fromJson(Map<String, dynamic> json) => ReportModuleAppointments(
        today: (json['today'] as num?)?.toInt() ?? 0,
        thisWeek: (json['this_week'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleAdmissions {
  final int active;
  final int admittedToday;
  final int dischargedToday;
  ReportModuleAdmissions({required this.active, required this.admittedToday, required this.dischargedToday});
  factory ReportModuleAdmissions.fromJson(Map<String, dynamic> json) => ReportModuleAdmissions(
        active: (json['active'] as num?)?.toInt() ?? 0,
        admittedToday: (json['admitted_today'] as num?)?.toInt() ?? 0,
        dischargedToday: (json['discharged_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleEmergency {
  final int activeCases;
  ReportModuleEmergency({required this.activeCases});
  factory ReportModuleEmergency.fromJson(Map<String, dynamic> json) => ReportModuleEmergency(
        activeCases: (json['active_cases'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleEncounters {
  final int today;
  final int yesterday;
  final int thisWeek;
  ReportModuleEncounters({required this.today, required this.yesterday, required this.thisWeek});
  factory ReportModuleEncounters.fromJson(Map<String, dynamic> json) => ReportModuleEncounters(
        today: (json['today'] as num?)?.toInt() ?? 0,
        yesterday: (json['yesterday'] as num?)?.toInt() ?? 0,
        thisWeek: (json['this_week'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleVitals {
  final int recordedToday;
  ReportModuleVitals({required this.recordedToday});
  factory ReportModuleVitals.fromJson(Map<String, dynamic> json) => ReportModuleVitals(
        recordedToday: (json['recorded_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleClinicalNotes {
  final int thisWeek;
  ReportModuleClinicalNotes({required this.thisWeek});
  factory ReportModuleClinicalNotes.fromJson(Map<String, dynamic> json) => ReportModuleClinicalNotes(
        thisWeek: (json['this_week'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleLaboratory {
  final int pendingOrders;
  ReportModuleLaboratory({required this.pendingOrders});
  factory ReportModuleLaboratory.fromJson(Map<String, dynamic> json) => ReportModuleLaboratory(
        pendingOrders: (json['pending_orders'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleLabResults {
  final int pendingReview;
  ReportModuleLabResults({required this.pendingReview});
  factory ReportModuleLabResults.fromJson(Map<String, dynamic> json) => ReportModuleLabResults(
        pendingReview: (json['pending_review'] as num?)?.toInt() ?? 0,
      );
}

class ReportModulePrescriptions {
  final int active;
  final int pendingApproval;
  ReportModulePrescriptions({required this.active, required this.pendingApproval});
  factory ReportModulePrescriptions.fromJson(Map<String, dynamic> json) => ReportModulePrescriptions(
        active: (json['active'] as num?)?.toInt() ?? 0,
        pendingApproval: (json['pending_approval'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleNursing {
  final int assessmentsToday;
  ReportModuleNursing({required this.assessmentsToday});
  factory ReportModuleNursing.fromJson(Map<String, dynamic> json) => ReportModuleNursing(
        assessmentsToday: (json['assessments_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleImaging {
  final int pending;
  final int completedToday;
  ReportModuleImaging({required this.pending, required this.completedToday});
  factory ReportModuleImaging.fromJson(Map<String, dynamic> json) => ReportModuleImaging(
        pending: (json['pending'] as num?)?.toInt() ?? 0,
        completedToday: (json['completed_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModulePharmacy {
  final int stockAlerts;
  final int dispensedToday;
  ReportModulePharmacy({required this.stockAlerts, required this.dispensedToday});
  factory ReportModulePharmacy.fromJson(Map<String, dynamic> json) => ReportModulePharmacy(
        stockAlerts: (json['stock_alerts'] as num?)?.toInt() ?? 0,
        dispensedToday: (json['dispensed_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleBilling {
  final double revenueToday;
  final double revenueMonth;
  final double outstanding;
  final int invoicesDue;
  ReportModuleBilling({
    required this.revenueToday,
    required this.revenueMonth,
    required this.outstanding,
    required this.invoicesDue,
  });
  factory ReportModuleBilling.fromJson(Map<String, dynamic> json) => ReportModuleBilling(
        revenueToday: (json['revenue_today'] as num?)?.toDouble() ?? 0,
        revenueMonth: (json['revenue_month'] as num?)?.toDouble() ?? 0,
        outstanding: (json['outstanding'] as num?)?.toDouble() ?? 0,
        invoicesDue: (json['invoices_due'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleIcu {
  final int occupied;
  ReportModuleIcu({required this.occupied});
  factory ReportModuleIcu.fromJson(Map<String, dynamic> json) => ReportModuleIcu(
        occupied: (json['occupied'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleDialysis {
  final int patients;
  final int sessionsToday;
  ReportModuleDialysis({required this.patients, required this.sessionsToday});
  factory ReportModuleDialysis.fromJson(Map<String, dynamic> json) => ReportModuleDialysis(
        patients: (json['patients'] as num?)?.toInt() ?? 0,
        sessionsToday: (json['sessions_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleTheatre {
  final int scheduledToday;
  ReportModuleTheatre({required this.scheduledToday});
  factory ReportModuleTheatre.fromJson(Map<String, dynamic> json) => ReportModuleTheatre(
        scheduledToday: (json['scheduled_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleIncidents {
  final int open;
  final int resolvedThisMonth;
  ReportModuleIncidents({required this.open, required this.resolvedThisMonth});
  factory ReportModuleIncidents.fromJson(Map<String, dynamic> json) => ReportModuleIncidents(
        open: (json['open'] as num?)?.toInt() ?? 0,
        resolvedThisMonth: (json['resolved_this_month'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleAdmin {
  final int totalUsers;
  final int activeUsers;
  ReportModuleAdmin({required this.totalUsers, required this.activeUsers});
  factory ReportModuleAdmin.fromJson(Map<String, dynamic> json) => ReportModuleAdmin(
        totalUsers: (json['total_users'] as num?)?.toInt() ?? 0,
        activeUsers: (json['active_users'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleAudit {
  final int eventsToday;
  ReportModuleAudit({required this.eventsToday});
  factory ReportModuleAudit.fromJson(Map<String, dynamic> json) => ReportModuleAudit(
        eventsToday: (json['events_today'] as num?)?.toInt() ?? 0,
      );
}

class ReportModuleInterop {
  final int activeFeeds;
  ReportModuleInterop({required this.activeFeeds});
  factory ReportModuleInterop.fromJson(Map<String, dynamic> json) => ReportModuleInterop(
        activeFeeds: (json['active_feeds'] as num?)?.toInt() ?? 0,
      );
}

class ReportModules {
  final ReportModulePatients patients;
  final ReportModuleAppointments appointments;
  final ReportModuleAdmissions admissions;
  final ReportModuleEmergency emergency;
  final ReportModuleEncounters encounters;
  final ReportModuleVitals vitals;
  final ReportModuleClinicalNotes clinicalNotes;
  final ReportModuleLaboratory laboratory;
  final ReportModuleLabResults labResults;
  final ReportModulePrescriptions prescriptions;
  final ReportModuleNursing nursing;
  final ReportModuleImaging imaging;
  final ReportModulePharmacy pharmacy;
  final ReportModuleBilling billing;
  final ReportModuleIcu icu;
  final ReportModuleDialysis dialysis;
  final ReportModuleTheatre theatre;
  final ReportModuleIncidents incidents;
  final ReportModuleAdmin admin;
  final ReportModuleAudit audit;
  final ReportModuleInterop interop;

  ReportModules({
    required this.patients,
    required this.appointments,
    required this.admissions,
    required this.emergency,
    required this.encounters,
    required this.vitals,
    required this.clinicalNotes,
    required this.laboratory,
    required this.labResults,
    required this.prescriptions,
    required this.nursing,
    required this.imaging,
    required this.pharmacy,
    required this.billing,
    required this.icu,
    required this.dialysis,
    required this.theatre,
    required this.incidents,
    required this.admin,
    required this.audit,
    required this.interop,
  });

  factory ReportModules.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> m(String key) => (json[key] as Map<String, dynamic>?) ?? const {};
    return ReportModules(
      patients: ReportModulePatients.fromJson(m('patients')),
      appointments: ReportModuleAppointments.fromJson(m('appointments')),
      admissions: ReportModuleAdmissions.fromJson(m('admissions')),
      emergency: ReportModuleEmergency.fromJson(m('emergency')),
      encounters: ReportModuleEncounters.fromJson(m('encounters')),
      vitals: ReportModuleVitals.fromJson(m('vitals')),
      clinicalNotes: ReportModuleClinicalNotes.fromJson(m('clinical_notes')),
      laboratory: ReportModuleLaboratory.fromJson(m('laboratory')),
      labResults: ReportModuleLabResults.fromJson(m('lab_results')),
      prescriptions: ReportModulePrescriptions.fromJson(m('prescriptions')),
      nursing: ReportModuleNursing.fromJson(m('nursing')),
      imaging: ReportModuleImaging.fromJson(m('imaging')),
      pharmacy: ReportModulePharmacy.fromJson(m('pharmacy')),
      billing: ReportModuleBilling.fromJson(m('billing')),
      icu: ReportModuleIcu.fromJson(m('icu')),
      dialysis: ReportModuleDialysis.fromJson(m('dialysis')),
      theatre: ReportModuleTheatre.fromJson(m('theatre')),
      incidents: ReportModuleIncidents.fromJson(m('incidents')),
      admin: ReportModuleAdmin.fromJson(m('admin')),
      audit: ReportModuleAudit.fromJson(m('audit')),
      interop: ReportModuleInterop.fromJson(m('interop')),
    );
  }
}

/// One entry in a distribution (e.g. one role's user count, one payer
/// type's revenue total). Used to feed pie/bar chart legends directly.
class ReportDistributionItem {
  final String label;
  final double value;
  ReportDistributionItem({required this.label, required this.value});
  factory ReportDistributionItem.fromJson(Map<String, dynamic> json) => ReportDistributionItem(
        label: json['label'] as String? ?? '',
        value: (json['value'] as num?)?.toDouble() ?? 0,
      );
}

class ReportDistributions {
  final List<ReportDistributionItem> usersByRole;
  final List<ReportDistributionItem> appointmentsByStatus;
  final List<ReportDistributionItem> revenueByPayerType;
  final List<ReportDistributionItem> encountersByDepartment;

  ReportDistributions({
    required this.usersByRole,
    required this.appointmentsByStatus,
    required this.revenueByPayerType,
    required this.encountersByDepartment,
  });

  factory ReportDistributions.fromJson(Map<String, dynamic> json) {
    List<ReportDistributionItem> list(String key) =>
        ((json[key] as List<dynamic>?) ?? const [])
            .map((v) => ReportDistributionItem.fromJson(v as Map<String, dynamic>))
            .toList();
    return ReportDistributions(
      usersByRole: list('users_by_role'),
      appointmentsByStatus: list('appointments_by_status'),
      revenueByPayerType: list('revenue_by_payer_type'),
      encountersByDepartment: list('encounters_by_department'),
    );
  }
}

/// One point on a single-value 7-day trend line (revenue or patient visits).
class ReportTrendPoint {
  final String date;
  final double value;
  ReportTrendPoint({required this.date, required this.value});
  factory ReportTrendPoint.fromJson(Map<String, dynamic> json) => ReportTrendPoint(
        date: json['date'] as String? ?? '',
        value: (json['value'] as num?)?.toDouble() ?? 0,
      );
}

/// One point on the admissions-vs-discharges grouped bar chart.
class ReportAdmissionsDischargesPoint {
  final String date;
  final int admissions;
  final int discharges;
  ReportAdmissionsDischargesPoint({required this.date, required this.admissions, required this.discharges});
  factory ReportAdmissionsDischargesPoint.fromJson(Map<String, dynamic> json) => ReportAdmissionsDischargesPoint(
        date: json['date'] as String? ?? '',
        admissions: (json['admissions'] as num?)?.toInt() ?? 0,
        discharges: (json['discharges'] as num?)?.toInt() ?? 0,
      );
}

class ReportTrends {
  final List<ReportTrendPoint> revenue;
  final List<ReportTrendPoint> patientVisits;
  final List<ReportAdmissionsDischargesPoint> admissionsVsDischarges;

  ReportTrends({
    required this.revenue,
    required this.patientVisits,
    required this.admissionsVsDischarges,
  });

  factory ReportTrends.fromJson(Map<String, dynamic> json) {
    return ReportTrends(
      revenue: ((json['revenue'] as List<dynamic>?) ?? const [])
          .map((v) => ReportTrendPoint.fromJson(v as Map<String, dynamic>))
          .toList(),
      patientVisits: ((json['patient_visits'] as List<dynamic>?) ?? const [])
          .map((v) => ReportTrendPoint.fromJson(v as Map<String, dynamic>))
          .toList(),
      admissionsVsDischarges: ((json['admissions_vs_discharges'] as List<dynamic>?) ?? const [])
          .map((v) => ReportAdmissionsDischargesPoint.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SystemOverviewReport {
  final DateTime generatedAt;
  final ReportKpis kpis;
  final ReportModules modules;
  final ReportDistributions distributions;
  final ReportTrends trends;

  SystemOverviewReport({
    required this.generatedAt,
    required this.kpis,
    required this.modules,
    required this.distributions,
    required this.trends,
  });

  factory SystemOverviewReport.fromJson(Map<String, dynamic> json) {
    return SystemOverviewReport(
      generatedAt: DateTime.tryParse(json['generated_at'] as String? ?? '') ?? DateTime.now(),
      kpis: ReportKpis.fromJson((json['kpis'] as Map<String, dynamic>?) ?? const {}),
      modules: ReportModules.fromJson((json['modules'] as Map<String, dynamic>?) ?? const {}),
      distributions: ReportDistributions.fromJson((json['distributions'] as Map<String, dynamic>?) ?? const {}),
      trends: ReportTrends.fromJson((json['trends'] as Map<String, dynamic>?) ?? const {}),
    );
  }
}
