import 'package:mustteach_emr/data/models/billing_model.dart';

abstract class BillingRepository {
  Future<InvoiceSearchResult> searchInvoices({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? payerType,
  });

  Future<InvoiceModel> getInvoiceById(String invoiceId);

  Future<List<PaymentModel>> getInvoicePayments(String invoiceId);

  Future<PaymentModel> recordPayment({
    required String invoiceId,
    required double amount,
    required String method,
    String? referenceNo,
    String? mobileMoneyNetwork,
    String? notes,
  });

  Future<List<ServiceCatalogueItem>> searchServices({String? search, int limit = 20});

  Future<InvoiceModel> createInvoice({
    required String patientId,
    String? encounterId,
    String? admissionId,
    required List<InvoiceLineDraft> items,
    double discount = 0,
    double tax = 0,
    String payerType = 'self',
    String? insuranceCompany,
    String? insurancePolicyNo,
    String? nhimaNo,
  });

  Future<List<AdjustmentModel>> getInvoiceAdjustments(String invoiceId);

  Future<AdjustmentModel> addAdjustment({
    required String invoiceId,
    required String adjustmentType,
    required double amount,
    String? reason,
  });
}
