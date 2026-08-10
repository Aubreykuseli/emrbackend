import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/patient_option_labels.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';

/// Builds a professional, letterhead-style PDF for a single patient's
/// record — used by the "Download PDF" action on the patient detail
/// screen.
///
/// NOTE ON LOCALIZATION: like the rest of the app, every label here comes
/// from `AppStrings.of(language, 'key')` (see core/localization/app_strings.dart)
/// so the exported PDF is in whichever language is selected at the time —
/// add new keys there rather than hardcoding new label text.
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

  /// Generates the PDF bytes for [patient] in the given [language].
  static Future<Uint8List> build(PatientModel patient, AppLanguage language) async {
    String tr(String key) => AppStrings.of(language, key);

    // Brand logos — same asset paths the in-app header uses (MUST on the
    // left, Global Solutions on the right), so the letterhead matches the
    // app itself. Loaded defensively: a missing/renamed asset shouldn't
    // stop the whole export, just omit that logo.
    final mustLogo = await _tryLoadAsset('assets/images/must.png');
    final globalLogo = await _tryLoadAsset('assets/images/global.png');

    // The patient's photo lives on the server (it's not a bundled asset),
    // so it's fetched over the network. Falls back to a placeholder if
    // there's no photo, or the fetch fails for any reason (offline, dead
    // link, etc.) — the export should never fail just because the photo
    // couldn't be reached.
    pw.MemoryImage? patientPhoto;
    final imageUrl = patient.imageUrl;
    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(imageUrl)).timeout(const Duration(seconds: 12));
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          patientPhoto = pw.MemoryImage(response.bodyBytes);
        }
      } catch (_) {
        // Swallow and fall back to the placeholder below.
      }
    }

    final generatedAt = DateTime.now();
    final doc = pw.Document(
      title: '${tr('patientMedicalRecord')} — ${patient.fullName}',
      author: 'MustTeach EMR',
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 26, 32, 30),
        header: (context) => _buildLetterhead(mustLogo, globalLogo, tr),
        footer: (context) => _buildFooter(context, generatedAt, tr),
        build: (context) => [
          _buildPatientBanner(patient, patientPhoto, tr, language),
          pw.SizedBox(height: 14),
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

  /// Photo + name + at-a-glance identifiers, in a shaded banner right under
  /// the letterhead — the PDF equivalent of the app's own patient header.
  static pw.Widget _buildPatientBanner(
    PatientModel patient,
    pw.MemoryImage? photo,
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
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.ClipRRect(
            horizontalRadius: 6,
            verticalRadius: 6,
            child: photo != null
                ? pw.Image(photo, width: 76, height: 76, fit: pw.BoxFit.cover)
                : pw.Container(
                    width: 76,
                    height: 76,
                    color: PdfColors.grey300,
                    child: pw.Center(
                      child: pw.Text(
                        tr('noPhoto'),
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 7, color: _inkMuted),
                      ),
                    ),
                  ),
          ),
          pw.SizedBox(width: 16),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  patient.fullName,
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _ink),
                ),
                pw.SizedBox(height: 6),
                pw.Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    _bannerFact('${tr('fieldHospitalNo')}: ${patient.hospitalNo}'),
                    if (patient.category.isNotEmpty) _bannerFact('${tr('fieldCategory')}: ${translatedPatientOptionFor(language, categoryLabelKeys, patient.category)}'),
                    if (patient.sex.isNotEmpty) _bannerFact('${tr('fieldSex')}: ${translatedPatientOptionFor(language, sexLabelKeys, patient.sex)}'),
                    if (patient.phone.isNotEmpty) _bannerFact('${tr('fieldPhone')}: ${patient.phone}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _bannerFact(String text) {
    return pw.Text(text, style: pw.TextStyle(fontSize: 9.5, color: _inkMuted));
  }

  /// One bordered section — title + a wrapping two/three-per-row grid of
  /// label/value pairs. Empty values are dropped entirely (rather than
  /// printed as "Unknown" like the in-app view does) since a document
  /// meant to be printed or filed reads far more professionally without a
  /// wall of placeholder text.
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
          pw.Wrap(
            spacing: 28,
            runSpacing: 10,
            children: visible
                .map(
                  (f) => pw.SizedBox(
                    width: 155,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          f.label,
                          style: pw.TextStyle(fontSize: 8, color: _inkMuted, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(f.value!, style: pw.TextStyle(fontSize: 10, color: _ink)),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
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
