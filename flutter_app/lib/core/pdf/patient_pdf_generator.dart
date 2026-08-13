import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/patient_option_labels.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/data/models/allergy_model.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/data/models/clinical_note_model.dart';
import 'package:mustteach_emr/data/models/encounter_model.dart';
import 'package:mustteach_emr/data/models/lab_order_model.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
import 'package:mustteach_emr/data/models/prescription_model.dart';
import 'package:mustteach_emr/data/models/vitals_model.dart';

/// Builds a professional, letterhead-style PDF of a patient's complete
/// record — demographics plus every clinical module that has data on
/// file (allergies, vitals, encounters, admissions, appointments,
/// prescriptions, lab orders, clinical notes) — used by the "Download
/// PDF" action on the patient detail screen.
///
/// NOTE ON LOCALIZATION: like the rest of the app, every label here comes
/// from `AppStrings.of(language, 'key')` (see core/localization/app_strings.dart)
/// so the exported PDF is in whichever language is selected at the time —
/// add new keys there rather than hardcoding new label text.
///
/// The screen fetches each clinical module independently and passes
/// whatever it managed to fetch in here — a failed fetch for one module
/// (e.g. lab orders timing out) should never block the rest of the
/// document, so callers pass empty lists for anything that failed rather
/// than aborting the whole export.
class PatientPdfGenerator {
  PatientPdfGenerator._();

  // Mirrors AppTheme's brand colors (see config/theme.dart) so the PDF
  // reads as part of the same product, not a generic report.
  static const PdfColor _mustGreen = PdfColor.fromInt(0xFF317D4A);
  static const PdfColor _accentIndigo = PdfColor.fromInt(0xFF243694);
  static const PdfColor _ink = PdfColor.fromInt(0xFF1C1C1C);
  static const PdfColor _inkMuted = PdfColor.fromInt(0xFF5C5C5C);
  static const PdfColor _border = PdfColor.fromInt(0xFFD9D9D9);
  static const PdfColor _canvas = PdfColor.fromInt(0xFFF7F7F7);
  static const PdfColor _headerFill = PdfColor.fromInt(0xFFEDF3EF);
  static const PdfColor _rowAlt = PdfColor.fromInt(0xFFFAFAFA);

  /// Generates the PDF bytes for [patient] in the given [language].
  /// Every clinical-module list defaults to empty so existing callers
  /// keep working; the patient detail screen passes what it fetched.
  static Future<Uint8List> build(
    PatientModel patient,
    AppLanguage language, {
    List<AllergyModel> allergies = const [],
    List<VitalsModel> vitals = const [],
    List<EncounterModel> encounters = const [],
    List<AdmissionModel> admissions = const [],
    List<AppointmentModel> appointments = const [],
    List<PrescriptionModel> prescriptions = const [],
    List<LabOrderModel> labOrders = const [],
    List<ClinicalNoteModel> clinicalNotes = const [],
  }) async {
    String tr(String key) => AppStrings.of(language, key);

    // Brand logos — same asset paths the in-app header uses (MUST on the
    // left, Global Solutions on the right), so the letterhead matches the
    // app itself. Loaded defensively: a missing/renamed asset shouldn't
    // stop the whole export, just omit that logo.
    final mustLogo = await _tryLoadAsset('assets/images/must.png');
    final globalLogo = await _tryLoadAsset('assets/images/global.png');


    final generatedAt = DateTime.now();

    // FIX: pdf's default base font (Helvetica) has no Unicode coverage —
    // any non-ASCII character (Chichewa's apostrophes, the "—" placeholder
    // dash, accented names, etc.) failed to render and spammed
    // "Unable to find a font to draw ..." warnings. Load a Unicode font
    // and set it on the document theme so every pw.Text in this file
    // picks it up automatically without needing a per-widget fontFallback.
    final baseFont = await _tryLoadFont('assets/fonts/NotoSans-Regular.ttf');
    final italicFont = await _tryLoadFont('assets/fonts/NotoSans-Italic.ttf');

    final doc = pw.Document(
      title: '${tr('patientMedicalRecord')} - ${patient.fullName}',
      author: 'MustTeach EMR',
      theme: baseFont != null
          ? pw.ThemeData.withFont(
              base: baseFont,
              bold: baseFont,
              italic: italicFont ?? baseFont,
              boldItalic: italicFont ?? baseFont,
            )
          : null,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 26, 32, 30),
        header: (context) => _buildLetterhead(mustLogo, globalLogo, tr),
        footer: (context) => _buildFooter(context, generatedAt, tr),
        build: (context) => [
          _buildPatientBanner(patient, tr, language),
          pw.SizedBox(height: 14),

          // ── Demographics ─────────────────────────────────────────────
          _buildSection(tr('sectionIdentity'), [
            _KV(tr('fieldNationalId'), patient.nationalId),
            _KV(tr('fieldPassportNo'), patient.passportNo),
            _KV(tr('fieldSex'), translatedPatientOptionFor(language, sexLabelKeys, patient.sex)),
            _KV(
              tr('fieldGenderIdentity'),
              (patient.genderIdentity != null && patient.genderIdentity!.isNotEmpty)
                  ? translatedPatientOptionFor(language, genderIdentityLabelKeys, patient.genderIdentity!)
                  : null,
            ),
            _KV(tr('fieldAge'), patient.ageYears?.toString()),
            _KV(
              tr('fieldDateOfBirth'),
              patient.dateOfBirth?.toFormattedString('dd MMM yyyy'),
            ),
            _KV(tr('fieldCategory'), translatedPatientOptionFor(language, categoryLabelKeys, patient.category)),
          ]),
          _buildSection(tr('sectionContact'), [
            _KV(tr('fieldPhone'), patient.phone),
            _KV(tr('fieldSecondaryPhone'), patient.phoneAlt),
            _KV(tr('fieldEmail'), patient.email),
          ]),
          _buildSection(tr('sectionLocation'), [
            _KV(tr('fieldAddress'), patient.address),
            _KV(tr('fieldVillage'), patient.village),
            _KV(tr('fieldTraditionalAuthority'), patient.traditionalAuthority),
            _KV(tr('fieldDistrict'), patient.district),
            _KV(tr('fieldRegion'), translatedPatientOptionFor(language, regionLabelKeys, patient.region)),
            _KV(tr('fieldCountry'), patient.country),
          ]),
          _buildSection(tr('tabNextOfKin'), [
            _KV(tr('fieldName'), patient.nokName),
            _KV(tr('fieldPhone'), patient.nokPhone),
            _KV(tr('fieldRelationship'), patient.nokRelationship),
            _KV(tr('fieldAddress'), patient.nokAddress),
          ]),
          _buildSection(tr('tabBackground'), [
            _KV(tr('fieldOccupation'), patient.occupation),
            _KV(tr('fieldSchoolWorkplace'), patient.schoolWorkplace),
            _KV(tr('fieldReligion'), patient.religion),
            _KV(tr('fieldReferralSource'), patient.referralSource),
            _KV(tr('fieldReferralType'), patient.referralSourceType),
          ]),
          _buildSection(tr('sectionPatientStatus'), [
            _KV(tr('fieldDeceased'), patient.isDeceased ? tr('yes') : tr('no')),
            _KV(
              tr('fieldDateOfDeath'),
              patient.dateOfDeath?.toFormattedString('dd MMM yyyy'),
            ),
          ]),
          _buildSection(tr('sectionRegistration'), [
            _KV(
              tr('fieldBiometricEnrolled'),
              patient.biometricEnrolled ? tr('yes') : tr('no'),
            ),
            _KV(tr('fieldBiometricRef'), patient.biometricRef),
            _KV(tr('fieldRegistered'), patient.createdAt.toFormattedString('dd MMM yyyy')),
          ]),

          // ── Full clinical record ────────────────────────────────────
          pw.SizedBox(height: 6),
          _buildDividerTitle(tr('pdfClinicalRecordTitle')),
          pw.SizedBox(height: 8),

          _buildAllergiesTable(allergies, tr),
          _buildVitalsTable(vitals, tr),
          _buildEncountersTable(encounters, tr),
          _buildAdmissionsTable(admissions, tr),
          _buildAppointmentsTable(appointments, tr),
          _buildPrescriptionsTable(prescriptions, tr),
          _buildLabOrdersTable(labOrders, tr),
          _buildClinicalNotesTable(clinicalNotes, tr),
        ],
      ),
    );

    return doc.save();
  }

  static Future<pw.MemoryImage?> _tryLoadAsset(String path) async {
    try {
      final data = await rootBundle.load(path);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  static Future<pw.Font?> _tryLoadFont(String path) async {
    try {
      final data = await rootBundle.load(path);
      return pw.Font.ttf(data);
    } catch (_) {
      // Missing/not-yet-bundled font asset shouldn't stop the export —
      // falls back to pdf's default (non-Unicode) font, same as before.
      return null;
    }
  }

  /// MUST logo on the left, Global Solutions logo on the right, product
  /// name centered between them — repeated on every page via
  /// `pw.MultiPage.header`, exactly like a printed hospital letterhead.
  static pw.Widget _buildLetterhead(
    pw.MemoryImage? mustLogo,
    pw.MemoryImage? globalLogo,
    String Function(String) tr,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.SizedBox(
              width: 96,
              height: 38,
              child: mustLogo != null
                  ? pw.Image(mustLogo, fit: pw.BoxFit.contain, alignment: pw.Alignment.centerLeft)
                  : pw.SizedBox(),
            ),
            pw.Expanded(
              child: pw.Column(
                children: [
                  pw.Text(
                    'MustTeach EMR',
                    style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold, color: _mustGreen),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    tr('patientMedicalRecord'),
                    style: pw.TextStyle(fontSize: 9, color: _inkMuted, letterSpacing: 0.6),
                  ),
                ],
              ),
            ),
            pw.SizedBox(
              width: 96,
              height: 38,
              child: globalLogo != null
                  ? pw.Image(globalLogo, fit: pw.BoxFit.contain, alignment: pw.Alignment.centerRight)
                  : pw.SizedBox(),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Container(height: 2, color: _mustGreen),
        pw.SizedBox(height: 2),
        pw.Container(height: 0.75, color: _accentIndigo),
        pw.SizedBox(height: 14),
      ],
    );
  }

  static pw.Widget _buildFooter(pw.Context context, DateTime generatedAt, String Function(String) tr) {
    return pw.Column(
      children: [
        pw.Divider(color: _border, thickness: 0.5),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '${tr('generatedOn')}: ${DateFormat('dd MMM yyyy, HH:mm').format(generatedAt)}',
              style: pw.TextStyle(fontSize: 7.5, color: _inkMuted),
            ),
            pw.Text(
              tr('confidentialNotice'),
              style: pw.TextStyle(fontSize: 7.5, color: _inkMuted, fontStyle: pw.FontStyle.italic),
            ),
            pw.Text(
              '${tr('page')} ${context.pageNumber}/${context.pagesCount}',
              style: pw.TextStyle(fontSize: 7.5, color: _inkMuted),
            ),
          ],
        ),
      ],
    );
  }

  /// Photo frame + name + at-a-glance identifiers, in a shaded banner right
  /// under the letterhead — the PDF equivalent of the app's own patient
  /// header.
  ///
  /// REMOVED: fetching the patient's actual photo over the network. It was
  /// the source of a PDF-generation crash (a corrupt/undecodable image
  /// reaching the layout engine — see git history for the earlier
  /// decode-validation attempt at this same spot). Rather than keep
  /// chasing edge cases in third-party photo uploads, the banner now
  /// always renders the drawn silhouette placeholder — reliable regardless
  /// of what's stored for the patient's image. Re-introduce a real photo
  /// here only with a server-side thumbnail/re-encode step guaranteeing a
  /// known-good, bounded image, not a raw pass-through of whatever URL is
  /// on the patient record.
  static pw.Widget _buildPatientBanner(
    PatientModel patient,
    String Function(String) tr,
    AppLanguage language,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _canvas,
        border: pw.Border.all(color: _border, width: 0.75),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _buildPatientPhotoFrame(tr),
          pw.SizedBox(width: 18),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(height: 4),
                pw.Text(
                  patient.fullName,
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: _ink),
                ),
                pw.SizedBox(height: 10),
                pw.Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    _bannerFact('${tr('fieldHospitalNo')}: ${patient.hospitalNo}'),
                    if (patient.category.isNotEmpty) _bannerFact('${tr('fieldCategory')}: ${translatedPatientOptionFor(language, categoryLabelKeys, patient.category)}'),
                    if (patient.sex.isNotEmpty) _bannerFact('${tr('fieldSex')}: ${translatedPatientOptionFor(language, sexLabelKeys, patient.sex)}'),
                    if (patient.ageYears != null) _bannerFact('${tr('fieldAge')}: ${patient.ageYears}'),
                    if (patient.phone.isNotEmpty) _bannerFact('${tr('fieldPhone')}: ${patient.phone}'),
                    if (patient.nationalId.isNotEmpty) _bannerFact('${tr('fieldNationalId')}: ${patient.nationalId}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A full ID-card-style photo frame: an accent-colored outer border, a
  /// white mat, then either the patient's actual photo (rendered at full
  /// portrait size — a drawn silhouette placeholder — vector shapes, not
  /// a font glyph, so it renders identically regardless of which fonts
  /// happen to be embedded.
  ///
  /// Always the placeholder now; see the REMOVED note on
  /// _buildPatientBanner for why the actual network photo was taken out.
  static pw.Widget _buildPatientPhotoFrame(String Function(String) tr) {
    const frameWidth = 108.0;
    const frameHeight = 132.0;
    return pw.Container(
      width: frameWidth,
      height: frameHeight,
      padding: const pw.EdgeInsets.all(3),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: _mustGreen, width: 1.5),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 4,
        verticalRadius: 4,
        child: pw.Container(
          color: PdfColors.grey200,
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              // Head
              pw.Container(
                width: 34,
                height: 34,
                decoration: const pw.BoxDecoration(color: PdfColors.grey400, shape: pw.BoxShape.circle),
              ),
              pw.SizedBox(height: 6),
              // Shoulders
              pw.ClipRRect(
                horizontalRadius: 30,
                verticalRadius: 30,
                child: pw.Container(width: 62, height: 34, color: PdfColors.grey400),
              ),
              pw.SizedBox(height: 10),
              pw.Text(tr('noPhoto'), style: pw.TextStyle(fontSize: 7, color: _inkMuted)),
            ],
          ),
        ),
      ),
    );
  }

  static pw.Widget _bannerFact(String text) {
    return pw.Text(text, style: pw.TextStyle(fontSize: 9.5, color: _inkMuted));
  }

  /// A full-width rule with a centered label — separates the demographic
  /// sections above from the clinical-history tables below, the same way
  /// a printed chart splits "face sheet" from "clinical record".
  static pw.Widget _buildDividerTitle(String title) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Expanded(child: pw.Container(height: 0.75, color: _accentIndigo)),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10),
          child: pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold, color: _accentIndigo, letterSpacing: 0.8),
          ),
        ),
        pw.Expanded(child: pw.Container(height: 0.75, color: _accentIndigo)),
      ],
    );
  }

  /// One bordered section rendered as a genuine two-column table
  /// (label | value), one row per field — matching the same table
  /// styling as the clinical-history tables below (zebra striping,
  /// shaded header) so the whole document reads as one consistent
  /// tabular record instead of demographics looking like a loose grid
  /// while clinical data looks like a table. Empty values are dropped
  /// entirely (rather than printed as "Unknown" like the in-app view
  /// does) since a document meant to be printed or filed reads far more
  /// professionally without a wall of placeholder text.
  static pw.Widget _buildSection(String title, List<_KV> fields) {
    final visible = fields.where((f) => f.value != null && f.value!.trim().isNotEmpty).toList();
    if (visible.isEmpty) return pw.SizedBox();
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border, width: 0.75),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: _mustGreen,
              letterSpacing: 0.8,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder(
              horizontalInside: pw.BorderSide(color: _border, width: 0.5),
            ),
            columnWidths: const {
              0: pw.FixedColumnWidth(150),
              1: pw.FlexColumnWidth(),
            },
            children: [
              for (var i = 0; i < visible.length; i++)
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: i.isOdd ? _rowAlt : PdfColors.white),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
                      child: pw.Text(
                        visible[i].label,
                        style: pw.TextStyle(fontSize: 8, color: _inkMuted, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
                      child: pw.Text(visible[i].value!, style: pw.TextStyle(fontSize: 9.5, color: _ink)),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Clinical-history tables. Each is its own bordered, titled card with a
  // shaded header row and zebra-striped body rows so long lists stay
  // readable across page breaks — `pw.Table` repeats naturally with
  // MultiPage. Sections still render (with an explicit "no records on
  // file" line) even when empty, since for something like allergies the
  // *absence* of a record is itself clinically meaningful — it should
  // read as "checked, none found", not be silently omitted.
  // ─────────────────────────────────────────────────────────────────────

  static pw.Widget _tableCard(String title, List<String> headers, List<List<String>> rows, String Function(String) tr) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border, width: 0.75),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _mustGreen, letterSpacing: 0.8),
          ),
          pw.SizedBox(height: 8),
          if (rows.isEmpty)
            pw.Text(tr('pdfNoRecords'), style: pw.TextStyle(fontSize: 9, color: _inkMuted, fontStyle: pw.FontStyle.italic))
          else
            pw.Table(
              border: pw.TableBorder(
                horizontalInside: pw.BorderSide(color: _border, width: 0.5),
                bottom: pw.BorderSide(color: _border, width: 0.5),
              ),
              columnWidths: {for (var i = 0; i < headers.length; i++) i: const pw.FlexColumnWidth()},
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: _headerFill),
                  children: headers
                      .map((h) => pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
                            child: pw.Text(
                              h,
                              style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: _ink),
                            ),
                          ))
                      .toList(),
                ),
                for (var r = 0; r < rows.length; r++)
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: r.isOdd ? _rowAlt : PdfColors.white),
                    children: rows[r]
                        .map((v) => pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
                              child: pw.Text(v.isEmpty ? '-' : v, style: pw.TextStyle(fontSize: 8, color: _ink)),
                            ))
                        .toList(),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static String _d(DateTime? dt, [String pattern = 'dd MMM yyyy']) => dt == null ? '' : dt.toFormattedString(pattern);

  static pw.Widget _buildAllergiesTable(List<AllergyModel> allergies, String Function(String) tr) {
    final rows = allergies
        .map((a) => [
              a.allergen,
              a.allergenType,
              a.reaction ?? '',
              a.severity ?? '',
              a.status,
            ])
        .toList();
    return _tableCard(
      tr('sectionAllergies'),
      [tr('pdfColAllergen'), tr('pdfColType'), tr('pdfColReaction'), tr('pdfColSeverity'), tr('pdfColStatus')],
      rows,
      tr,
    );
  }

  static pw.Widget _buildVitalsTable(List<VitalsModel> vitals, String Function(String) tr) {
    final rows = vitals
        .map((v) => [
              _d(v.recordedAt, 'dd MMM yyyy, HH:mm'),
              v.temperature?.toStringAsFixed(1) ?? '',
              (v.bpSystolic != null && v.bpDiastolic != null) ? '${v.bpSystolic}/${v.bpDiastolic}' : '',
              v.pulseRate?.toString() ?? '',
              v.respiratoryRate?.toString() ?? '',
              v.oxygenSaturation?.toStringAsFixed(0) ?? '',
              v.weight?.toStringAsFixed(1) ?? '',
              v.bmi?.toStringAsFixed(1) ?? '',
              v.recordedByName ?? '',
            ])
        .toList();
    return _tableCard(
      tr('sectionVitalsHistory'),
      [
        tr('pdfColDate'),
        tr('pdfColTemp'),
        tr('pdfColBp'),
        tr('pdfColPulse'),
        tr('pdfColRr'),
        tr('pdfColSpo2'),
        tr('pdfColWeight'),
        tr('pdfColBmi'),
        tr('pdfColRecordedBy'),
      ],
      rows,
      tr,
    );
  }

  static pw.Widget _buildEncountersTable(List<EncounterModel> encounters, String Function(String) tr) {
    final rows = encounters
        .map((e) => [
              _d(e.createdAt, 'dd MMM yyyy, HH:mm'),
              e.encounterType,
              e.departmentName ?? '',
              e.clinicianFullName ?? '',
              e.chiefComplaint ?? '',
              e.status,
            ])
        .toList();
    return _tableCard(
      tr('sectionEncounters'),
      [
        tr('pdfColDate'),
        tr('pdfColType_encounter'),
        tr('pdfColDepartment'),
        tr('pdfColClinician'),
        tr('pdfColChiefComplaint'),
        tr('pdfColStatus'),
      ],
      rows,
      tr,
    );
  }

  static pw.Widget _buildAdmissionsTable(List<AdmissionModel> admissions, String Function(String) tr) {
    final rows = admissions
        .map((a) => [
              [a.wardName, a.bedNumber].where((s) => s != null && s.isNotEmpty).join(' / '),
              a.admissionType,
              a.admissionDiagnosis ?? '',
              _d(a.admissionDate),
              a.actualDischargeDate != null ? _d(a.actualDischargeDate) : '',
              a.status,
            ])
        .toList();
    return _tableCard(
      tr('sectionAdmissions'),
      [
        tr('pdfColWardBed'),
        tr('pdfColType'),
        tr('pdfColDiagnosis'),
        tr('pdfColAdmitted'),
        tr('pdfColDischarged'),
        tr('pdfColStatus'),
      ],
      rows,
      tr,
    );
  }

  static pw.Widget _buildAppointmentsTable(List<AppointmentModel> appointments, String Function(String) tr) {
    final rows = appointments
        .map((a) => [
              _d(a.appointmentDate),
              a.appointmentTime,
              a.clinicName ?? '',
              a.clinicianName ?? '',
              a.reason ?? '',
              a.status,
            ])
        .toList();
    return _tableCard(
      tr('sectionAppointments'),
      [
        tr('pdfColDate'),
        tr('pdfColTime'),
        tr('pdfColClinic'),
        tr('pdfColClinician'),
        tr('pdfColReason'),
        tr('pdfColStatus'),
      ],
      rows,
      tr,
    );
  }

  static pw.Widget _buildPrescriptionsTable(List<PrescriptionModel> prescriptions, String Function(String) tr) {
    final rows = prescriptions
        .map((p) => [
              p.drugName,
              p.dose,
              p.route,
              p.frequency,
              p.duration ?? '',
              p.status,
              p.prescribedByName ?? '',
              _d(p.createdAt),
            ])
        .toList();
    return _tableCard(
      tr('sectionPrescriptions'),
      [
        tr('pdfColDrug'),
        tr('pdfColDose'),
        tr('pdfColRoute'),
        tr('pdfColFrequency'),
        tr('pdfColDuration'),
        tr('pdfColStatus'),
        tr('pdfColPrescribedBy'),
        tr('pdfColDate'),
      ],
      rows,
      tr,
    );
  }

  static pw.Widget _buildLabOrdersTable(List<LabOrderModel> labOrders, String Function(String) tr) {
    final rows = labOrders
        .map((o) => [
              o.testName ?? '',
              o.priority,
              o.status,
              o.orderedByName ?? '',
              _d(o.createdAt),
            ])
        .toList();
    return _tableCard(
      tr('sectionLabOrders'),
      [tr('pdfColTest'), tr('pdfColPriority'), tr('pdfColStatus'), tr('pdfColOrderedBy'), tr('pdfColDate')],
      rows,
      tr,
    );
  }

  static pw.Widget _buildClinicalNotesTable(List<ClinicalNoteModel> notes, String Function(String) tr) {
    final rows = notes
        .map((n) => [
              _d(n.createdAt),
              n.noteType.replaceAll('_', ' '),
              n.authorName ?? '',
              n.status.replaceAll('_', ' '),
              n.preview,
            ])
        .toList();
    return _tableCard(
      tr('sectionClinicalNotesHistory'),
      [tr('pdfColDate'), tr('pdfColNoteType'), tr('pdfColAuthor'), tr('pdfColStatus'), tr('pdfColSummary')],
      rows,
      tr,
    );
  }
}

/// A tiny label/value pair for building up each section — kept private to
/// this file since it's just an internal building block.
class _KV {
  final String label;
  final String? value;
  const _KV(this.label, this.value);
}
