// lib/data/local/app_database.dart
//
// Local source-of-truth database (Drift/SQLite). Every screen reads from
// here, never directly from the API — see offline sync spec, section 1.
//
// Phase 2 reference implementation: only the `patients` entity is modeled
// here. Phase 3 replicates this same pattern (LocalX table + outbox rows
// tagged entityType: 'x') for queue_entries, appointments, admissions.
//
// Runs on both mobile/desktop (native SQLite, bundled automatically by
// package:sqlite3 v3.x — sqlite3_flutter_libs is no longer needed as of
// SQLCipher) and web (sqlite3.wasm over OPFS/IndexedDB) through
// `driftDatabase()` from package:drift_flutter, so this file and every
// repository built on top of it needs no platform branching — the platform
// split lives only in `_openConnection()` below.
//
// NOTE ON GENERATED CODE: this file uses Drift's code-generation
// (`part 'app_database.g.dart'`). That file does not exist yet — it's
// produced by running `dart run build_runner build --delete-conflicting-outputs`
// after adding the dependencies listed in PENDING_FLUTTER_SETUP.md to
// pubspec.yaml. I can't run build_runner here because the uploaded project
// archive doesn't include pubspec.yaml/platform folders (see that doc).

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// Re-export drift so repository/sync files that only import this file
// (not package:drift/drift.dart directly) still get `Value`, `Value.absent`,
// `InsertMode`, etc. Without this, every Companion(...) call site outside
// this file fails to resolve those symbols.
export 'package:drift/drift.dart' show Value, InsertMode;

part 'app_database.g.dart';

// ---------------------------------------------------------------------
// Local patient cache — mirrors the server `patients` table for the
// fields the app actually reads/edits. NOT a full 1:1 schema clone;
// only offline-critical fields belong here (see Phase 1 scope doc).
// ---------------------------------------------------------------------
class LocalPatients extends Table {
  TextColumn get id => text()(); // server UUID once known; see localOnlyId below for offline-created rows
  TextColumn get localOnlyId => text().nullable()(); // client-generated UUID used before the server assigns a real id (offline create)
  TextColumn get hospitalNo => text().nullable()();
  TextColumn get firstName => text()();
  TextColumn get middleName => text().nullable()();
  TextColumn get lastName => text()();
  TextColumn get nationalIdEncrypted => text().nullable()(); // app-level encrypted (see note in SKILL doc / spec section 1)
  TextColumn get phone => text().nullable()();
  TextColumn get phoneAlt => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get village => text().nullable()();
  TextColumn get district => text().nullable()();
  TextColumn get region => text().nullable()();
  TextColumn get country => text().nullable()();
  TextColumn get sex => text().nullable()();
  TextColumn get genderIdentity => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get dateOfBirth => text().nullable()(); // ISO date string
  IntColumn get ageYears => integer().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get nokName => text().nullable()();
  TextColumn get nokPhone => text().nullable()();
  TextColumn get nokRelationship => text().nullable()();
  TextColumn get nokAddress => text().nullable()();
  BoolColumn get isDeceased => boolean().withDefault(const Constant(false))();
  TextColumn get dateOfDeath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  // The optimistic-concurrency counter from the server. Sent back as
  // `baseVersion` on the next update. A row that only exists locally
  // (offline create, not yet synced) has version 0 — there is nothing to
  // conflict against yet.
  IntColumn get version => integer().withDefault(const Constant(0))();

  // True while this row has at least one non-synced pending_mutations
  // entry against it. Drives the per-record "changes pending sync" line
  // on patient_detail_screen.dart (see UX spec) without a join on every
  // list render.
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------
// Outbox — every offline write, across every entity type, lands here
// before (in the same transaction as) the local entity table write.
// See offline sync spec section 2.
// ---------------------------------------------------------------------
class PendingMutations extends Table {
  TextColumn get id => text()(); // client-generated UUID, PK, doubles as the idempotency key sent to the server
  TextColumn get entityType => text()(); // 'patient' | 'appointment' | 'queue_entry' | 'admission' | 'encounter' | 'vital' | 'lab_order' | 'emergency_registration' | 'icu_admission' | 'icu_observation' | 'infusion_record'
  TextColumn get entityId => text()(); // server id once known, else the localOnlyId
  TextColumn get operation => text()(); // 'create' | 'update' | 'delete' — some adapters use a more specific verb for their update case ('discharge', 'stop', 'escalate') since PendingMutation.operation is only ever read via `== 'create'` checks (see EntitySyncAdapter.push implementations) or displayed as free text in the sync status UI, never matched against 'update' specifically
  TextColumn get payloadJson => text()(); // the fields being written, server field names
  IntColumn get baseVersion => integer().nullable()(); // version this mutation was built against; null for create
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending | syncing | conflict | failed | synced
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  // Populated from the 409 response body's `details` (see updatePatient's
  // ConflictError.details in patients.controller.js) so the Conflict
  // Resolution screen can show "server's version" without a re-fetch.
  TextColumn get conflictServerStateJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------
// Phase 3 tables — same shape/reasoning as LocalPatients above, one per
// remaining Phase-1 offline-critical entity. Kept deliberately close to
// the server's own field names (snake_case-ish via camelCase Drift
// columns) rather than screen-specific shapes, since these are read by
// multiple repositories/screens.
// ---------------------------------------------------------------------

class LocalQueueEntries extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get appointmentId => text().nullable()();
  TextColumn get patientId => text().nullable()();
  TextColumn get departmentId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('waiting'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get checkInTime => dateTime().nullable()();
  DateTimeColumn get calledAt => dateTime().nullable()();
  DateTimeColumn get consultationStart => dateTime().nullable()();
  DateTimeColumn get consultationEnd => dateTime().nullable()();
  IntColumn get queuePosition => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields, populated from the delta-pull's joined
  // response (see getQueueChanges in queue.controller.js). Without these
  // the queue screen has nothing to show but patientId/appointmentId —
  // this is what was missing when the app showed raw UUIDs instead of
  // names offline.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get appointmentReason => text().nullable()();
  TextColumn get appointmentType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalAppointments extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text()();
  TextColumn get departmentId => text().nullable()();
  TextColumn get providerId => text().nullable()();
  DateTimeColumn get scheduledAt => dateTime().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get appointmentType => text().withDefault(const Constant('consultation'))();
  TextColumn get status => text().withDefault(const Constant('booked'))();
  DateTimeColumn get checkedInAt => dateTime().nullable()();
  TextColumn get cancellationReason => text().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields — see LocalQueueEntries' matching comment.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get providerFullName => text().nullable()();
  TextColumn get departmentName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalAdmissions extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text()();
  TextColumn get encounterId => text().nullable()();
  TextColumn get wardId => text().nullable()();
  TextColumn get bedId => text().nullable()();
  TextColumn get admissionType => text().withDefault(const Constant('elective'))();
  TextColumn get admissionDiagnosis => text().nullable()();
  TextColumn get admittingClinicianId => text().nullable()();
  DateTimeColumn get expectedDischargeDate => dateTime().nullable()();
  DateTimeColumn get actualDischargeDate => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('admitted'))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields — see LocalQueueEntries' matching comment.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get wardName => text().nullable()();
  TextColumn get bedNumber => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Phase 3.1 — Emergency/Triage. patientId is nullable (unlike every other
// Local* table's patientId) because is_unidentified/temp_name registrations
// on emergency_registrations legitimately have no patients row at all yet
// (see registerAndTriage in emergency.controller.js). Requires
// migrations/2026071601_emergency_offline_sync.sql to have been run
// against the database — without that migration's updated_at/version
// columns, EmergencySyncAdapter's delta-pull has nothing to sync against.
class LocalEmergencyRegistrations extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text().nullable()();
  BoolColumn get isUnidentified => boolean().withDefault(const Constant(false))();
  TextColumn get tempName => text().nullable()();
  DateTimeColumn get arrivalTime => dateTime().nullable()();
  TextColumn get arrivalMode => text().nullable()();
  TextColumn get presentingEmergency => text()();
  // public.triage_category: immediate/urgent/less_urgent/non_urgent/deceased
  TextColumn get triageCategory => text().withDefault(const Constant('non_urgent'))();
  DateTimeColumn get triageTime => dateTime().nullable()();
  IntColumn get systolicBP => integer().nullable()();
  IntColumn get diastolicBP => integer().nullable()();
  IntColumn get heartRate => integer().nullable()();
  IntColumn get respiratoryRate => integer().nullable()();
  RealColumn get temperature => real().nullable()();
  RealColumn get spO2 => real().nullable()();
  TextColumn get consciousnessLevel => text().nullable()();
  IntColumn get painScore => integer().nullable()();
  TextColumn get outcome => text().nullable()();
  DateTimeColumn get outcomeTime => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields — see LocalQueueEntries' matching comment.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get triagedByName => text().nullable()();
  TextColumn get triagedByEmployeeNo => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Phase 3.2 — ICU/HDU. Mirrors icu_admissions; requires
// migrations/2026072001_icu_offline_sync.sql to have been run against the
// backend database (adds updated_at/version to icu_admissions/
// icu_observations/infusion_records). See icu_repository_impl.dart's file
// header for the offline-first design.
class LocalIcuAdmissions extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text()();
  TextColumn get admissionId => text()();
  TextColumn get icuType => text().withDefault(const Constant('icu'))();
  TextColumn get admissionReason => text()();
  IntColumn get apacheScore => integer().nullable()();
  IntColumn get sofaScore => integer().nullable()();
  BoolColumn get ventilated => boolean().withDefault(const Constant(false))();
  TextColumn get ventilationMode => text().nullable()();
  RealColumn get fio2 => real().nullable()();
  RealColumn get peep => real().nullable()();
  BoolColumn get onVasopressors => boolean().withDefault(const Constant(false))();
  TextColumn get vasopressorDetails => text().nullable()();
  BoolColumn get onRenalSupport => boolean().withDefault(const Constant(false))();
  TextColumn get renalSupportDetails => text().nullable()();
  TextColumn get sedationScore => text().nullable()();
  BoolColumn get sepsisAlert => boolean().withDefault(const Constant(false))();
  DateTimeColumn get admittedAt => dateTime().nullable()();
  DateTimeColumn get dischargedAt => dateTime().nullable()();
  TextColumn get dischargeDestination => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields — see LocalQueueEntries' matching comment.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get wardName => text().nullable()();
  TextColumn get bedNumber => text().nullable()();
  TextColumn get admittedByName => text().nullable()();
  TextColumn get admittedByEmployeeNo => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Append-only critical-care flowsheet — see icu.controller.js's
// toObservationResponse. No update endpoint exists today, so this table
// only ever needs create-mutations, not update-mutations.
class LocalIcuObservations extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get icuAdmissionId => text()();
  TextColumn get patientId => text().nullable()();
  DateTimeColumn get observedAt => dateTime().nullable()();
  RealColumn get temperature => real().nullable()();
  IntColumn get bpSystolic => integer().nullable()();
  IntColumn get bpDiastolic => integer().nullable()();
  IntColumn get meanArterialPressure => integer().nullable()();
  IntColumn get heartRate => integer().nullable()();
  IntColumn get respiratoryRate => integer().nullable()();
  RealColumn get spo2 => real().nullable()();
  RealColumn get etco2 => real().nullable()();
  IntColumn get gcsTotal => integer().nullable()();
  IntColumn get rassScore => integer().nullable()();
  TextColumn get pupilLeft => text().nullable()();
  TextColumn get pupilRight => text().nullable()();
  RealColumn get urineOutputMlHr => real().nullable()();
  IntColumn get cvp => integer().nullable()();
  IntColumn get icp => integer().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// Mirrors infusion_records — keyed by the general admission_id (same FK
// target icu_admissions uses), not icu_admission_id; infusions aren't
// ICU-exclusive on the real schema. See icu.controller.js's file header.
class LocalInfusions extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text().nullable()();
  TextColumn get admissionId => text()();
  TextColumn get drugName => text()();
  TextColumn get concentration => text().nullable()();
  RealColumn get rateMlHr => real().nullable()();
  RealColumn get totalVolumeMl => real().nullable()();
  TextColumn get route => text().withDefault(const Constant('IV'))();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get stoppedAt => dateTime().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// Phase 3.3 — Encounters. Mirrors the `encounters` table (patient visit /
// episode record that admissions, clinical notes, vitals etc. can hang off
// of via encounter_id). Requires
// migrations/2026080201_encounters_offline_sync.sql to have been run
// against the backend database first (adds updated_at/version to
// `encounters`, same recipe as emergency/ICU offline sync).
class LocalEncounters extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text()();
  TextColumn get encounterType => text().withDefault(const Constant('outpatient'))();
  TextColumn get departmentId => text().nullable()();
  TextColumn get primaryClinicianId => text().nullable()();
  TextColumn get chiefComplaint => text().nullable()();
  TextColumn get referralReason => text().nullable()();
  TextColumn get referredToDept => text().nullable()();
  TextColumn get referredFromFacility => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get outcome => text().nullable()();
  DateTimeColumn get endTime => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields — see LocalQueueEntries' matching comment.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get departmentName => text().nullable()();
  TextColumn get clinicianFullName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Phase 3.4 — Vitals. Mirrors the `vitals` table. Requires
// migrations/2026080202_vitals_offline_sync.sql to have been run against
// the backend database first (adds updated_at/version to `vitals`).
class LocalVitals extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text()();
  TextColumn get encounterId => text().nullable()();
  RealColumn get temperature => real().nullable()();
  IntColumn get bpSystolic => integer().nullable()();
  IntColumn get bpDiastolic => integer().nullable()();
  IntColumn get pulseRate => integer().nullable()();
  IntColumn get respiratoryRate => integer().nullable()();
  RealColumn get oxygenSaturation => real().nullable()();
  RealColumn get weight => real().nullable()();
  RealColumn get height => real().nullable()();
  RealColumn get bmi => real().nullable()();
  IntColumn get painScore => integer().nullable()();
  RealColumn get bloodGlucose => real().nullable()();
  IntColumn get gcsEye => integer().nullable()();
  IntColumn get gcsVerbal => integer().nullable()();
  IntColumn get gcsMotor => integer().nullable()();
  IntColumn get earlyWarningScore => integer().nullable()();
  TextColumn get position => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get recordedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields — see LocalQueueEntries' matching comment.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get recordedByName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Phase 3.5 — Lab orders. Mirrors the `lab_orders` table. lab_results
// stay online-only in this pass — see
// migrations/2026080203_lab_orders_offline_sync.sql's scope note. Requires
// that migration to have been run against the backend database first.
class LocalLabOrders extends Table {
  TextColumn get id => text()();
  TextColumn get localOnlyId => text().nullable()();
  TextColumn get patientId => text()();
  TextColumn get encounterId => text().nullable()();
  TextColumn get panelId => text().nullable()();
  TextColumn get testName => text().nullable()();
  TextColumn get clinicalIndication => text().nullable()();
  TextColumn get priority => text().withDefault(const Constant('routine'))();
  TextColumn get sampleType => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('ordered'))();
  DateTimeColumn get specimenCollectedAt => dateTime().nullable()();
  DateTimeColumn get specimenReceivedAt => dateTime().nullable()();
  TextColumn get orderedBy => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get hasPendingChanges => boolean().withDefault(const Constant(false))();
  // Denormalized display fields — see LocalQueueEntries' matching comment.
  TextColumn get patientFirstName => text().nullable()();
  TextColumn get patientLastName => text().nullable()();
  TextColumn get patientHospitalNo => text().nullable()();
  TextColumn get orderedByName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  LocalPatients,
  PendingMutations,
  LocalQueueEntries,
  LocalAppointments,
  LocalAdmissions,
  LocalEmergencyRegistrations,
  LocalIcuAdmissions,
  LocalIcuObservations,
  LocalInfusions,
  LocalEncounters,
  LocalVitals,
  LocalLabOrders,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // Bump this and add a MigrationStrategy step whenever a table shape
  // changes. Getting this wrong doesn't lose server data (server is still
  // the durable copy) but can strand a device's pending_mutations rows —
  // treat schema migrations here with the same care as the Postgres ones.
  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(localQueueEntries);
            await m.createTable(localAppointments);
            await m.createTable(localAdmissions);
          }
          if (from < 3) {
            // Denormalized display fields (patient/provider/ward/bed
            // names) — added after the app shipped showing raw UUIDs
            // instead of names in these three tables' rows. See the
            // column doc comments on LocalQueueEntries/LocalAppointments/
            // LocalAdmissions.
            await m.addColumn(localQueueEntries, localQueueEntries.patientFirstName);
            await m.addColumn(localQueueEntries, localQueueEntries.patientLastName);
            await m.addColumn(localQueueEntries, localQueueEntries.patientHospitalNo);
            await m.addColumn(localQueueEntries, localQueueEntries.appointmentReason);
            await m.addColumn(localQueueEntries, localQueueEntries.appointmentType);
            await m.addColumn(localAppointments, localAppointments.patientFirstName);
            await m.addColumn(localAppointments, localAppointments.patientLastName);
            await m.addColumn(localAppointments, localAppointments.patientHospitalNo);
            await m.addColumn(localAppointments, localAppointments.providerFullName);
            await m.addColumn(localAppointments, localAppointments.departmentName);
            await m.addColumn(localAdmissions, localAdmissions.patientFirstName);
            await m.addColumn(localAdmissions, localAdmissions.patientLastName);
            await m.addColumn(localAdmissions, localAdmissions.patientHospitalNo);
            await m.addColumn(localAdmissions, localAdmissions.wardName);
            await m.addColumn(localAdmissions, localAdmissions.bedNumber);
          }
          if (from < 4) {
            // Emergency/Triage — see LocalEmergencyRegistrations' doc
            // comment. Requires
            // migrations/2026071601_emergency_offline_sync.sql to have
            // been run against the backend database first.
            await m.createTable(localEmergencyRegistrations);
          }
          if (from < 5) {
            // ICU/HDU — see LocalIcuAdmissions/LocalIcuObservations/
            // LocalInfusions' doc comments. Requires
            // migrations/2026072001_icu_offline_sync.sql to have been run
            // against the backend database first.
            await m.createTable(localIcuAdmissions);
            await m.createTable(localIcuObservations);
            await m.createTable(localInfusions);
          }
          if (from < 6) {
            // Encounters — see LocalEncounters' doc comment. Requires
            // migrations/2026080201_encounters_offline_sync.sql to have
            // been run against the backend database first.
            await m.createTable(localEncounters);
          }
          if (from < 7) {
            // Vitals — see LocalVitals' doc comment. Requires
            // migrations/2026080202_vitals_offline_sync.sql to have been
            // run against the backend database first.
            await m.createTable(localVitals);
          }
          if (from < 8) {
            // Lab orders — see LocalLabOrders' doc comment. Requires
            // migrations/2026080203_lab_orders_offline_sync.sql to have
            // been run against the backend database first.
            await m.createTable(localLabOrders);
          }
        },
      );

  // ---- Query helpers used by PatientRepositoryImpl -------------------

  Future<LocalPatient?> getPatientById(String id) =>
      (select(localPatients)..where((t) => t.id.equals(id))).getSingleOrNull();

  // Falls back to matching on localOnlyId — mirrors
  // getAppointmentByAnyId (see its comment). Needed because
  // PatientSyncAdapter.reconcileAfterPush swaps a locally-created
  // patient's temp id for the server-assigned one once the create syncs,
  // and a caller (e.g. a just-returned create response) may still be
  // holding the old id.
  Future<LocalPatient?> getPatientByAnyId(String id) async {
    final byId = await getPatientById(id);
    if (byId != null) return byId;
    return (select(localPatients)..where((t) => t.localOnlyId.equals(id))).getSingleOrNull();
  }

  Stream<List<LocalPatient>> watchPatients({String? searchTerm}) {
    final query = select(localPatients)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    if (searchTerm != null && searchTerm.trim().length >= 2) {
      final term = '%${searchTerm.trim().toLowerCase()}%';
      query.where((t) =>
          t.firstName.lower().like(term) |
          t.lastName.lower().like(term) |
          t.hospitalNo.lower().like(term) |
          t.phone.like(term));
    }
    return query.watch();
  }

  Future<void> upsertPatientFromServer(LocalPatientsCompanion row) =>
      into(localPatients).insertOnConflictUpdate(row);

  Future<List<PendingMutation>> pendingMutationsFor(String entityType) =>
      (select(pendingMutations)
            ..where((t) =>
                t.entityType.equals(entityType) & t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Stream<int> watchPendingCount() {
    final countExp = pendingMutations.id.count();
    final query = selectOnly(pendingMutations)
      ..addColumns([countExp])
      ..where(pendingMutations.status.equals('pending'));
    return query.map((row) => row.read(countExp) ?? 0).watchSingle();
  }

  Stream<int> watchConflictAndFailedCount() {
    final countExp = pendingMutations.id.count();
    final query = selectOnly(pendingMutations)
      ..addColumns([countExp])
      ..where(pendingMutations.status.isIn(['conflict', 'failed']));
    return query.map((row) => row.read(countExp) ?? 0).watchSingle();
  }

  // ---- Queue entries ---------------------------------------------------

  Future<LocalQueueEntry?> getQueueEntryById(String id) =>
      (select(localQueueEntries)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<LocalQueueEntry>> watchQueue({String? departmentId, List<String>? statuses}) {
    final query = select(localQueueEntries)
      ..orderBy([(t) => OrderingTerm.asc(t.queuePosition)]);
    if (departmentId != null) {
      query.where((t) => t.departmentId.equals(departmentId));
    }
    if (statuses != null && statuses.isNotEmpty) {
      query.where((t) => t.status.isIn(statuses));
    }
    return query.watch();
  }

  Future<void> upsertQueueEntryFromServer(LocalQueueEntriesCompanion row) =>
      into(localQueueEntries).insertOnConflictUpdate(row);

  // ---- Appointments ------------------------------------------------------

  Future<LocalAppointment?> getAppointmentById(String id) =>
      (select(localAppointments)..where((t) => t.id.equals(id))).getSingleOrNull();

  // Falls back to matching on localOnlyId. A row's primary id can change
  // underneath a caller between "list rendered this row" and "user acted
  // on it": reconcileAfterPush swaps a local create's temp id for the
  // server-assigned one once the create syncs. Any widget still holding
  // the old (now-stale) id would otherwise get a false "not found".
  Future<LocalAppointment?> getAppointmentByAnyId(String id) async {
    final byId = await getAppointmentById(id);
    if (byId != null) return byId;
    return (select(localAppointments)..where((t) => t.localOnlyId.equals(id))).getSingleOrNull();
  }

  Stream<List<LocalAppointment>> watchAppointments({String? patientId, String? status}) {
    final query = select(localAppointments)
      ..orderBy([(t) => OrderingTerm.desc(t.scheduledAt)]);
    if (patientId != null) {
      query.where((t) => t.patientId.equals(patientId));
    }
    if (status != null) {
      query.where((t) => t.status.equals(status));
    }
    return query.watch();
  }

  Future<void> upsertAppointmentFromServer(LocalAppointmentsCompanion row) =>
      into(localAppointments).insertOnConflictUpdate(row);

  // ---- Admissions ----------------------------------------------------

  Future<LocalAdmission?> getAdmissionById(String id) =>
      (select(localAdmissions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<LocalAdmission>> watchAdmissions({String? patientId, String? status}) {
    final query = select(localAdmissions)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (patientId != null) {
      query.where((t) => t.patientId.equals(patientId));
    }
    if (status != null) {
      query.where((t) => t.status.equals(status));
    }
    return query.watch();
  }

  Future<void> upsertAdmissionFromServer(LocalAdmissionsCompanion row) =>
      into(localAdmissions).insertOnConflictUpdate(row);

  // ---- Emergency / Triage ---------------------------------------------

  Future<LocalEmergencyRegistration?> getEmergencyRegistrationById(String id) =>
      (select(localEmergencyRegistrations)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Ordered by arrival time (not updatedAt) — a busy ED's queue should
  /// read like a waiting line, not jump around every time a triage
  /// update touches a case's updatedAt. Category-based grouping/priority
  /// ordering happens in EmergencyRepositoryImpl, same as the server's
  /// getEmergencyQueue does it in JS.
  Stream<List<LocalEmergencyRegistration>> watchEmergencyRegistrations({bool includeClosed = false}) {
    final query = select(localEmergencyRegistrations)
      ..orderBy([(t) => OrderingTerm.asc(t.arrivalTime)]);
    if (!includeClosed) {
      query.where((t) => t.outcome.isNull());
    }
    return query.watch();
  }

  Future<void> upsertEmergencyRegistrationFromServer(LocalEmergencyRegistrationsCompanion row) =>
      into(localEmergencyRegistrations).insertOnConflictUpdate(row);

  // ---- ICU / HDU --------------------------------------------------------

  Future<LocalIcuAdmission?> getIcuAdmissionById(String id) =>
      (select(localIcuAdmissions)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Ordered by admittedAt (not updatedAt) for the same reason
  /// watchEmergencyRegistrations is — a census shouldn't reshuffle every
  /// time a vitals/discharge update touches updatedAt.
  Stream<List<LocalIcuAdmission>> watchIcuAdmissions({bool includeDischarged = false}) {
    final query = select(localIcuAdmissions)..orderBy([(t) => OrderingTerm.asc(t.admittedAt)]);
    if (!includeDischarged) {
      query.where((t) => t.dischargedAt.isNull());
    }
    return query.watch();
  }

  Future<void> upsertIcuAdmissionFromServer(LocalIcuAdmissionsCompanion row) =>
      into(localIcuAdmissions).insertOnConflictUpdate(row);

  Stream<List<LocalIcuObservation>> watchIcuObservations(String icuAdmissionId) {
    return (select(localIcuObservations)
          ..where((t) => t.icuAdmissionId.equals(icuAdmissionId))
          ..orderBy([(t) => OrderingTerm.desc(t.observedAt)]))
        .watch();
  }

  Future<void> upsertIcuObservationFromServer(LocalIcuObservationsCompanion row) =>
      into(localIcuObservations).insertOnConflictUpdate(row);

  Stream<List<LocalInfusion>> watchInfusions(String admissionId) {
    return (select(localInfusions)
          ..where((t) => t.admissionId.equals(admissionId))
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .watch();
  }

  Future<LocalInfusion?> getInfusionById(String id) =>
      (select(localInfusions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsertInfusionFromServer(LocalInfusionsCompanion row) =>
      into(localInfusions).insertOnConflictUpdate(row);

  // ---- Encounters --------------------------------------------------------

  Future<LocalEncounter?> getEncounterById(String id) =>
      (select(localEncounters)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<LocalEncounter>> watchEncounters({String? patientId, String? status}) {
    final query = select(localEncounters)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (patientId != null) {
      query.where((t) => t.patientId.equals(patientId));
    }
    if (status != null) {
      query.where((t) => t.status.equals(status));
    }
    return query.watch();
  }

  Future<void> upsertEncounterFromServer(LocalEncountersCompanion row) =>
      into(localEncounters).insertOnConflictUpdate(row);

  // ---- Vitals --------------------------------------------------------

  Future<LocalVital?> getVitalById(String id) =>
      (select(localVitals)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<LocalVital>> watchVitals({String? patientId, String? encounterId}) {
    final query = select(localVitals)
      ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)]);
    if (patientId != null) {
      query.where((t) => t.patientId.equals(patientId));
    }
    if (encounterId != null) {
      query.where((t) => t.encounterId.equals(encounterId));
    }
    return query.watch();
  }

  Future<void> upsertVitalFromServer(LocalVitalsCompanion row) =>
      into(localVitals).insertOnConflictUpdate(row);

  // ---- Lab orders ------------------------------------------------------

  Future<LocalLabOrder?> getLabOrderById(String id) =>
      (select(localLabOrders)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<LocalLabOrder>> watchLabOrders({String? patientId, String? status}) {
    final query = select(localLabOrders)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (patientId != null) {
      query.where((t) => t.patientId.equals(patientId));
    }
    if (status != null) {
      query.where((t) => t.status.equals(status));
    }
    return query.watch();
  }

  Future<void> upsertLabOrderFromServer(LocalLabOrdersCompanion row) =>
      into(localLabOrders).insertOnConflictUpdate(row);
}

QueryExecutor _openConnection() {
  // driftDatabase() picks the right backend per platform:
  //  - native (iOS/Android/desktop): bundled sqlite3 v3.x binaries, file-based DB
  //  - web: sqlite3.wasm over OPFS where available, falling back per
  //    drift_flutter's own feature detection on browsers without OPFS
  //    (notably Safari's support is version-gated — see Phase 4 Safari
  //    parity notes) — this is exactly why the spec calls for drift_flutter
  //    rather than a hand-rolled IndexedDB path: one call, both platforms.
  //
  // Encryption: NOT WIRED UP YET — this is a pending decision, not an
  // oversight. sqlcipher_flutter_libs (what earlier notes on this file
  // pointed to) is now an obsolete no-op as of package:sqlite3 v3.x; the
  // current maintained path is `encrypted_drift`, a git-only dependency
  // (not a stable pub.dev release) built on SQLite3MultipleCiphers. See
  // PHASE2_FLUTTER_SETUP_AND_STATUS.md's "Encryption needs a decision"
  // section for the two options — whole-DB encryption via that git
  // dependency, vs. relying on OS-level storage sandboxing (iOS Data
  // Protection / Android encryption-at-rest) plus the app-level field
  // encryption already planned for national ID / biometric ref below.
  // Web relies on OPFS/IndexedDB origin isolation plus that same
  // app-level field encryption regardless of which option is chosen for
  // native, since browsers don't expose a whole-database-encryption hook.
  return driftDatabase(
    name: 'mustteach_emr',
    native: const DriftNativeOptions(
      // shareAcrossIsolates: true lets the background sync isolate
      // (see SyncService) open the same DB file the UI isolate uses.
      shareAcrossIsolates: true,
    ),
    // Required whenever this app is compiled for web — without it,
    // driftDatabase() throws "Invalid argument(s): When compiling to the
    // web, the `web` parameter needs to be set." at runtime the moment a
    // screen touches the database. sqlite3.wasm and drift_worker.js are
    // NOT bundled by pub — they must be downloaded into web/ manually
    // (see the note above main() / PHASE2_FLUTTER_SETUP_AND_STATUS.md).
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
      onResult: (result) {
        if (result.missingFeatures.isNotEmpty) {
          // ignore: avoid_print
          print(
            'Drift web: using ${result.chosenImplementation} due to '
            'missing browser features: ${result.missingFeatures}',
          );
        }
      },
    ),
  );
}
