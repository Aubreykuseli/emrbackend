import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/billing_helpers.dart' show formatMoney;
import 'package:mustteach_emr/data/models/billing_model.dart';

/// Builds a professional, letterhead-style PDF for a single invoice — used
/// by the "Download PDF" action on the billing screen (both the invoice
/// detail dialog and the row-level action). Mirrors
/// `PatientPdfGenerator`'s letterhead treatment (MUST logo top left, Global
/// Solutions logo top right, same footer with generation timestamp /
/// confidentiality notice / page numbers) without duplicating the product
/// name in the header band — the "INVOICE" heading in the meta card below
/// already carries that.
///
/// NOTE ON LOCALIZATION: like the rest of the app, every label here comes
/// from `AppStrings.of(language, 'key')` (see core/localization/app_strings.dart)
/// so the exported PDF is in whichever language is selected at the time —
/// add new keys there rather than hardcoding new label text.
class InvoicePdfGenerator {
  InvoicePdfGenerator._();

  // Mirrors AppTheme's brand colors (see config/theme.dart) and exactly
  // matches PatientPdfGenerator's palette so a Patient PDF and an Invoice
  // PDF from the same install look like siblings.
  static const PdfColor _mustGreen = PdfColor.fromInt(0xFF317D4A);
  static const PdfColor _accentIndigo = PdfColor.fromInt(0xFF243694);
  static const PdfColor _ink = PdfColor.fromInt(0xFF1C1C1C);
  static const PdfColor _inkMuted = PdfColor.fromInt(0xFF5C5C5C);
  static const PdfColor _border = PdfColor.fromInt(0xFFD9D9D9);
  static const PdfColor _canvas = PdfColor.fromInt(0xFFF7F7F7);
  static const PdfColor _error = PdfColor.fromInt(0xFFB3261E);
  static const PdfColor _success = PdfColor.fromInt(0xFF1E7A3D);

  /// Generates the PDF bytes for [invoice] (plus its [payments] and any
  /// [adjustments]) in the given [language].
  static Future<Uint8List> build(
    InvoiceModel invoice,
    List<PaymentModel> payments,
    List<AdjustmentModel> adjustments,
    AppLanguage language,
  ) async {
    String tr(String key) => AppStrings.of(language, key);

    // Brand logos — same asset paths the in-app header and PatientPdfGenerator
    // use (MUST on the left, Global Solutions on the right). Loaded
    // defensively: a missing/renamed asset shouldn't stop the whole export,
    // just omit that logo.
    final mustLogo = await _tryLoadAsset('assets/images/must.png');
    final globalLogo = await _tryLoadAsset('assets/images/global.png');

    final generatedAt = DateTime.now();

    // FIX: same Unicode gap as PatientPdfGenerator — pdf's default
    // Helvetica can't draw the "—" placeholder dash or any non-ASCII
    // character, so set the same Noto Sans font on the document theme.
    final baseFont = await _tryLoadFont('assets/fonts/NotoSans-Regular.ttf');
    final italicFont = await _tryLoadFont('assets/fonts/NotoSans-Italic.ttf');

    final doc = pw.Document(
      title: '${tr('invoiceDocTitle')} — ${invoice.invoiceNo}',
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
        header: (context) => _buildLetterhead(mustLogo, globalLogo),
        footer: (context) => _buildFooter(context, generatedAt, tr),
        build: (context) => [
          _buildInvoiceMetaRow(invoice, tr),
          pw.SizedBox(height: 14),
          _buildItemsTable(invoice, tr),
          pw.SizedBox(height: 12),
          _buildTotalsRow(invoice, tr),
          if (payments.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            _buildPaymentsTable(payments, tr),
          ],
          if (adjustments.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            _buildAdjustmentsTable(adjustments, tr),
          ],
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
      return null;
    }
  }

  /// MUST logo on the left, Global Solutions logo on the right — repeated
  /// on every page via `pw.MultiPage.header`, like a printed letterhead.
  /// No center title here: the document type and product identity are
  /// already carried by the logos themselves plus the "INVOICE" heading in
  /// the meta card below, so nothing is duplicated in the header band.
  static pw.Widget _buildLetterhead(
    pw.MemoryImage? mustLogo,
    pw.MemoryImage? globalLogo,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.SizedBox(
              width: 130,
              height: 40,
              child: mustLogo != null
                  ? pw.Image(mustLogo, fit: pw.BoxFit.contain, alignment: pw.Alignment.centerLeft)
                  : pw.SizedBox(),
            ),
            pw.Expanded(child: pw.SizedBox()),
            pw.SizedBox(
              width: 110,
              height: 40,
              child: globalLogo != null
                  ? pw.Image(globalLogo, fit: pw.BoxFit.contain, alignment: pw.Alignment.centerRight)
                  : pw.SizedBox(),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Container(height: 2, color: _mustGreen),
        pw.SizedBox(height: 2),
        pw.Container(height: 0.75, color: _accentIndigo),
        pw.SizedBox(height: 16),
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

  /// "Bill To" card on the left (who the invoice is for, and who's paying)
  /// beside an "Invoice" meta card on the right (invoice no., date,
  /// status) — the PDF equivalent of the detail dialog's header row.
  static pw.Widget _buildInvoiceMetaRow(InvoiceModel invoice, String Function(String) tr) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 3,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: _canvas,
              border: pw.Border.all(color: _border, width: 0.75),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  tr('billToLabel').toUpperCase(),
                  style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: _mustGreen, letterSpacing: 0.8),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  invoice.patientName?.isNotEmpty == true ? invoice.patientName! : tr('unknown'),
                  style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _ink),
                ),
                pw.SizedBox(height: 3),
                if (invoice.hospitalNo != null && invoice.hospitalNo!.isNotEmpty)
                  _metaLine('${tr('fieldHospitalNo')}: ${invoice.hospitalNo}'),
                if (invoice.patientPhone != null && invoice.patientPhone!.isNotEmpty)
                  _metaLine('${tr('fieldPhone')}: ${invoice.patientPhone}'),
                if (invoice.patientAddress != null && invoice.patientAddress!.isNotEmpty)
                  _metaLine('${tr('fieldAddress')}: ${invoice.patientAddress}'),
                pw.SizedBox(height: 6),
                _metaLine('${tr('payerTypeLabel')}: ${_payerTypeLabel(invoice.payerType, tr)}'),
                if (invoice.payerType == 'insurance' && (invoice.insuranceCompany?.isNotEmpty ?? false))
                  _metaLine('${tr('insuranceCompanyLabel')}: ${invoice.insuranceCompany}'),
                if (invoice.payerType == 'insurance' && (invoice.insurancePolicyNo?.isNotEmpty ?? false))
                  _metaLine('${tr('insurancePolicyNoLabel')}: ${invoice.insurancePolicyNo}'),
                if (invoice.payerType == 'nhima' && (invoice.nhimaNo?.isNotEmpty ?? false))
                  _metaLine('${tr('nhimaNoLabel')}: ${invoice.nhimaNo}'),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          flex: 2,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _border, width: 0.75),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  tr('invoiceDocTitle'),
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _accentIndigo, letterSpacing: 1.2),
                ),
                pw.SizedBox(height: 8),
                _metaKv('${tr('invoiceNoHeader')}', invoice.invoiceNo),
                _metaKv(
                  tr('invoiceDateHeader'),
                  DateFormat('dd MMM yyyy').format(invoice.invoiceDate ?? invoice.createdAt),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  _invoiceStatusLabel(invoice.status, tr).toUpperCase(),
                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _statusColor(invoice.status), letterSpacing: 0.6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _metaLine(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 2),
      child: pw.Text(text, style: pw.TextStyle(fontSize: 9, color: _inkMuted)),
    );
  }

  static pw.Widget _metaKv(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 9, color: _inkMuted)),
          pw.Text(value, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _ink)),
        ],
      ),
    );
  }

  /// Description / Qty / Unit price / Amount table — one row per invoice
  /// item, header repeated on every page.
  static pw.Widget _buildItemsTable(InvoiceModel invoice, String Function(String) tr) {
    final headerStyle = pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white);
    final cellStyle = pw.TextStyle(fontSize: 9, color: _ink);
    final mutedCellStyle = pw.TextStyle(fontSize: 9, color: _inkMuted);

    pw.Widget headerCell(String text, {pw.Alignment align = pw.Alignment.centerLeft}) => pw.Container(
          alignment: align,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: pw.Text(text, style: headerStyle),
        );

    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(5),
        1: pw.FlexColumnWidth(1.4),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _mustGreen),
          children: [
            headerCell(tr('descriptionLabel')),
            headerCell(tr('quantityHeader'), align: pw.Alignment.center),
            headerCell(tr('unitPriceHeader'), align: pw.Alignment.centerRight),
            headerCell(tr('amountHeader'), align: pw.Alignment.centerRight),
          ],
        ),
        if (invoice.items.isEmpty)
          pw.TableRow(
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: pw.Text('—', style: mutedCellStyle),
              ),
              pw.Container(),
              pw.Container(),
              pw.Container(),
            ],
          )
        else
          ...invoice.items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final shaded = index.isOdd;
            pw.Widget cell(pw.Widget child, {pw.Alignment align = pw.Alignment.centerLeft}) => pw.Container(
                  color: shaded ? _canvas : PdfColors.white,
                  alignment: align,
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: child,
                );
            return pw.TableRow(
              children: [
                cell(pw.Text(item.description, style: cellStyle)),
                cell(pw.Text('${item.quantity}', style: cellStyle), align: pw.Alignment.center),
                cell(pw.Text(formatMoney(item.unitPrice), style: cellStyle), align: pw.Alignment.centerRight),
                cell(
                  pw.Text(formatMoney(item.totalPrice), style: cellStyle.copyWith(fontWeight: pw.FontWeight.bold)),
                  align: pw.Alignment.centerRight,
                ),
              ],
            );
          }),
      ],
    );
  }

  /// Sits directly under the items table: a short notes/thank-you note on
  /// the left balances the fixed-width summary box on the right, so the
  /// row fills its full width instead of leaving a bare gap under the
  /// table with the summary floating on its own.
  static pw.Widget _buildTotalsRow(InvoiceModel invoice, String Function(String) tr) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(top: 4, right: 12),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  tr('invoiceThankYouNote'),
                  style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _ink),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  tr('invoiceQueriesNote'),
                  style: pw.TextStyle(fontSize: 8.5, color: _inkMuted),
                ),
              ],
            ),
          ),
        ),
        _buildSummaryBox(invoice, tr),
      ],
    );
  }

  /// Subtotal → discount → tax → total → paid → balance due — balance due
  /// is highlighted red/green the same way the in-app detail dialog does
  /// it.
  static pw.Widget _buildSummaryBox(InvoiceModel invoice, String Function(String) tr) {
    return pw.Container(
      width: 240,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _canvas,
        border: pw.Border.all(color: _border, width: 0.75),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _summaryRow(tr('subtotalLabel'), formatMoney(invoice.subtotal)),
          if (invoice.discount > 0) _summaryRow(tr('discountLabel'), '- ${formatMoney(invoice.discount)}'),
          if (invoice.tax > 0) _summaryRow(tr('taxLabel'), formatMoney(invoice.tax)),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 5),
            child: pw.Divider(color: _border, thickness: 0.75),
          ),
          _summaryRow(tr('totalHeader'), formatMoney(invoice.totalAmount), bold: true),
          _summaryRow(tr('paidHeader'), formatMoney(invoice.amountPaid)),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 5),
            child: pw.Divider(color: _border, thickness: 0.75),
          ),
          _summaryRow(
            tr('balanceHeader'),
            formatMoney(invoice.balanceDue),
            bold: true,
            color: invoice.balanceDue > 0 ? _error : _success,
          ),
        ],
      ),
    );
  }

  static pw.Widget _summaryRow(String label, String value, {bool bold = false, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 9.5, color: color ?? _inkMuted)),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: bold ? 11 : 9.5,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: color ?? _ink,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPaymentsTable(List<PaymentModel> payments, String Function(String) tr) {
    final headerStyle = pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white);
    final cellStyle = pw.TextStyle(fontSize: 9, color: _ink);

    pw.Widget headerCell(String text, {pw.Alignment align = pw.Alignment.centerLeft}) => pw.Container(
          alignment: align,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: pw.Text(text, style: headerStyle),
        );

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          tr('paymentHistoryHeader').toUpperCase(),
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _mustGreen, letterSpacing: 0.8),
        ),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(color: _border, width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(3),
            1: pw.FlexColumnWidth(2),
            2: pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _accentIndigo),
              children: [
                headerCell(tr('paymentMethodLabel')),
                headerCell(tr('dateHeader')),
                headerCell(tr('paymentAmountLabel'), align: pw.Alignment.centerRight),
              ],
            ),
            ...payments.map((p) {
              pw.Widget cell(pw.Widget child, {pw.Alignment align = pw.Alignment.centerLeft}) => pw.Container(
                    alignment: align,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: child,
                  );
              return pw.TableRow(
                children: [
                  cell(pw.Text(_paymentMethodLabel(p.method, tr), style: cellStyle)),
                  cell(pw.Text(DateFormat('dd MMM yyyy').format(p.paidAt.toLocal()), style: cellStyle)),
                  cell(pw.Text(formatMoney(p.amount), style: cellStyle.copyWith(fontWeight: pw.FontWeight.bold)), align: pw.Alignment.centerRight),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildAdjustmentsTable(List<AdjustmentModel> adjustments, String Function(String) tr) {
    final headerStyle = pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white);
    final cellStyle = pw.TextStyle(fontSize: 9, color: _ink);

    pw.Widget headerCell(String text, {pw.Alignment align = pw.Alignment.centerLeft}) => pw.Container(
          alignment: align,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: pw.Text(text, style: headerStyle),
        );

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          tr('adjustmentHistoryHeader').toUpperCase(),
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _mustGreen, letterSpacing: 0.8),
        ),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(color: _border, width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(2),
            1: pw.FlexColumnWidth(4),
            2: pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _accentIndigo),
              children: [
                headerCell(tr('adjustmentTypeLabel')),
                headerCell(tr('reasonLabel')),
                headerCell(tr('paymentAmountLabel'), align: pw.Alignment.centerRight),
              ],
            ),
            ...adjustments.map((a) {
              pw.Widget cell(pw.Widget child, {pw.Alignment align = pw.Alignment.centerLeft}) => pw.Container(
                    alignment: align,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: child,
                  );
              return pw.TableRow(
                children: [
                  cell(pw.Text(_adjustmentTypeLabel(a.adjustmentType, tr), style: cellStyle)),
                  cell(pw.Text(a.reason?.isNotEmpty == true ? a.reason! : '—', style: cellStyle)),
                  cell(
                    pw.Text(
                      formatMoney(a.amount),
                      style: cellStyle.copyWith(
                        fontWeight: pw.FontWeight.bold,
                        color: a.adjustmentType == 'debit' ? _error : _success,
                      ),
                    ),
                    align: pw.Alignment.centerRight,
                  ),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }

  // ── Language-keyed label lookups ────────────────────────────────────
  // Mirror core/utils/billing_helpers.dart's ref-based invoiceStatusLabel /
  // payerTypeLabel / paymentMethodLabel / adjustmentTypeLabel, but keyed off
  // the `tr` translator instead of a WidgetRef — this generator runs from
  // AppLanguage alone (same reasoning as PatientPdfGenerator's
  // translatedPatientOptionFor helper), so it can't reach into Riverpod.

  static String _invoiceStatusLabel(String value, String Function(String) tr) {
    switch (value.toLowerCase()) {
      case 'draft':
        return tr('invoiceStatusDraft');
      case 'issued':
        return tr('invoiceStatusIssued');
      case 'partially_paid':
        return tr('invoiceStatusPartiallyPaid');
      case 'paid':
        return tr('invoiceStatusPaid');
      case 'waived':
        return tr('invoiceStatusWaived');
      case 'cancelled':
        return tr('invoiceStatusCancelled');
      case 'overdue':
        return tr('invoiceStatusOverdue');
      default:
        return value.isEmpty ? tr('unknown') : value[0].toUpperCase() + value.substring(1);
    }
  }

  static String _payerTypeLabel(String value, String Function(String) tr) {
    switch (value.toLowerCase()) {
      case 'self':
        return tr('payerTypeSelf');
      case 'insurance':
        return tr('payerTypeInsurance');
      case 'nhima':
        return tr('payerTypeNhima');
      case 'sponsor':
        return tr('payerTypeSponsor');
      default:
        return value.isEmpty ? tr('unknown') : value[0].toUpperCase() + value.substring(1);
    }
  }

  static String _paymentMethodLabel(String value, String Function(String) tr) {
    switch (value.toLowerCase()) {
      case 'cash':
        return tr('paymentMethodCash');
      case 'mobile_money':
        return tr('paymentMethodMobileMoney');
      case 'insurance':
        return tr('paymentMethodInsurance');
      case 'bank_transfer':
        return tr('paymentMethodBankTransfer');
      case 'waiver':
        return tr('paymentMethodWaiver');
      case 'nhima':
        return tr('paymentMethodNhima');
      default:
        return tr('paymentMethodOther');
    }
  }

  static String _adjustmentTypeLabel(String value, String Function(String) tr) {
    switch (value.toLowerCase()) {
      case 'credit':
        return tr('adjustmentTypeCredit');
      case 'debit':
        return tr('adjustmentTypeDebit');
      case 'waiver':
        return tr('adjustmentTypeWaiver');
      default:
        return value.isEmpty ? tr('unknown') : value[0].toUpperCase() + value.substring(1);
    }
  }

  static PdfColor _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return _success;
      case 'overdue':
      case 'cancelled':
        return _error;
      case 'partially_paid':
        return PdfColor.fromInt(0xFFB8860B);
      default:
        return _accentIndigo;
    }
  }
}
