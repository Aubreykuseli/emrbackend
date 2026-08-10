import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

// Shared by the filter dropdown and the table's status badge (and the
// create-invoice form) so labels for the same value never drift between
// screens — same reasoning as encounterTypeLabel in encounters_screen.dart.
String invoiceStatusLabel(WidgetRef ref, String value) {
  switch (value.toLowerCase()) {
    case 'draft':
      return AppStrings.t(ref, 'invoiceStatusDraft');
    case 'issued':
      return AppStrings.t(ref, 'invoiceStatusIssued');
    case 'partially_paid':
      return AppStrings.t(ref, 'invoiceStatusPartiallyPaid');
    case 'paid':
      return AppStrings.t(ref, 'invoiceStatusPaid');
    case 'waived':
      return AppStrings.t(ref, 'invoiceStatusWaived');
    case 'cancelled':
      return AppStrings.t(ref, 'invoiceStatusCancelled');
    case 'overdue':
      return AppStrings.t(ref, 'invoiceStatusOverdue');
    default:
      return value.isEmpty ? AppStrings.t(ref, 'unknown') : value[0].toUpperCase() + value.substring(1);
  }
}

String payerTypeLabel(WidgetRef ref, String value) {
  switch (value.toLowerCase()) {
    case 'self':
      return AppStrings.t(ref, 'payerTypeSelf');
    case 'insurance':
      return AppStrings.t(ref, 'payerTypeInsurance');
    case 'nhima':
      return AppStrings.t(ref, 'payerTypeNhima');
    case 'sponsor':
      return AppStrings.t(ref, 'payerTypeSponsor');
    default:
      return value.isEmpty ? AppStrings.t(ref, 'unknown') : value[0].toUpperCase() + value.substring(1);
  }
}

String paymentMethodLabel(WidgetRef ref, String value) {
  switch (value.toLowerCase()) {
    case 'cash':
      return AppStrings.t(ref, 'paymentMethodCash');
    case 'mobile_money':
      return AppStrings.t(ref, 'paymentMethodMobileMoney');
    case 'insurance':
      return AppStrings.t(ref, 'paymentMethodInsurance');
    case 'bank_transfer':
      return AppStrings.t(ref, 'paymentMethodBankTransfer');
    case 'waiver':
      return AppStrings.t(ref, 'paymentMethodWaiver');
    case 'nhima':
      return AppStrings.t(ref, 'paymentMethodNhima');
    default:
      return AppStrings.t(ref, 'paymentMethodOther');
  }
}

String adjustmentTypeLabel(WidgetRef ref, String value) {
  switch (value.toLowerCase()) {
    case 'credit':
      return AppStrings.t(ref, 'adjustmentTypeCredit');
    case 'debit':
      return AppStrings.t(ref, 'adjustmentTypeDebit');
    case 'waiver':
      return AppStrings.t(ref, 'adjustmentTypeWaiver');
    default:
      return value.isEmpty ? AppStrings.t(ref, 'unknown') : value[0].toUpperCase() + value.substring(1);
  }
}

String formatMoney(double value) {
  return NumberFormat.currency(symbol: 'MWK ', decimalDigits: 2).format(value);
}
