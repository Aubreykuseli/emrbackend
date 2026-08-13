// lib/data/repositories/billing_repository_impl.dart
//
// Online-only, same shape as ImagingRepositoryImpl — billing figures must
// always reflect the server (money), so unlike EncounterRepositoryImpl/
// PatientRepositoryImpl there is deliberately no local Drift cache or
// offline mutation queue here.

import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/billing_model.dart';
import 'package:mustteach_emr/data/repositories/billing_repository.dart';

class BillingRepositoryImpl implements BillingRepository {
  final ApiClient _apiClient;

  BillingRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return Map<String, dynamic>.from(responseData['data'] as Map);
    }
    return Map<String, dynamic>.from(responseData as Map);
  }

  @override
  Future<InvoiceSearchResult> searchInvoices({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? payerType,
  }) async {
    final response = await _apiClient.get(
      Endpoints.billingInvoices,
      queryParameters: {
        if (search != null && search.trim().length >= 2) 'search': search.trim(),
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (status != null && status.isNotEmpty) 'status': status,
        if (payerType != null && payerType.isNotEmpty) 'payerType': payerType,
      },
    );
    return InvoiceSearchResult.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  @override
  Future<InvoiceModel> getInvoiceById(String invoiceId) async {
    final response = await _apiClient.get('${Endpoints.billingInvoices}/$invoiceId');
    return InvoiceModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<List<PaymentModel>> getInvoicePayments(String invoiceId) async {
    final response = await _apiClient.get('${Endpoints.billingPayments}/invoice/$invoiceId');
    final raw = response.data;
    final list = (raw is Map && raw['data'] is List) ? raw['data'] as List : [];
    return list
        .map((e) => PaymentModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<PaymentModel> recordPayment({
    required String invoiceId,
    required double amount,
    required String method,
    String? referenceNo,
    String? mobileMoneyNetwork,
    String? notes,
  }) async {
    final response = await _apiClient.post(Endpoints.billingPayments, data: {
      'invoiceId': invoiceId,
      'amount': amount,
      'method': method,
      if (referenceNo != null && referenceNo.isNotEmpty) 'referenceNo': referenceNo,
      if (mobileMoneyNetwork != null && mobileMoneyNetwork.isNotEmpty)
        'mobileMoneyNetwork': mobileMoneyNetwork,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return PaymentModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<List<ServiceCatalogueItem>> searchServices({String? search, int limit = 20}) async {
    final response = await _apiClient.get(
      Endpoints.billingServices,
      queryParameters: {
        if (search != null && search.trim().length >= 2) 'search': search.trim(),
        'limit': limit,
      },
    );
    final raw = response.data;
    final list = (raw is Map && raw['data'] is List) ? raw['data'] as List : [];
    return list
        .map((e) => ServiceCatalogueItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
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
  }) async {
    final response = await _apiClient.post(Endpoints.billingInvoices, data: {
      'patientId': patientId,
      if (encounterId != null) 'encounterId': encounterId,
      if (admissionId != null) 'admissionId': admissionId,
      'invoiceItems': items
          .map((i) => {
                'description': i.description,
                'quantity': i.quantity,
                'unitPrice': i.unitPrice,
              })
          .toList(),
      if (discount > 0) 'discount': discount,
      if (tax > 0) 'tax': tax,
      'payerType': payerType,
      if (insuranceCompany != null && insuranceCompany.isNotEmpty) 'insuranceCompany': insuranceCompany,
      if (insurancePolicyNo != null && insurancePolicyNo.isNotEmpty) 'insurancePolicyNo': insurancePolicyNo,
      if (nhimaNo != null && nhimaNo.isNotEmpty) 'nhimaNo': nhimaNo,
    });
    // createInvoice's response is a slim summary, not the full invoice
    // shape (no patients/invoice_items join) — fetch the full record so
    // the caller gets back something consistent with getInvoiceById.
    final summary = _unwrap(response.data);
    final invoiceId = summary['invoiceId']?.toString();
    if (invoiceId == null || invoiceId.isEmpty) {
      throw Exception('Invoice created but no id was returned');
    }
    return getInvoiceById(invoiceId);
  }

  @override
  Future<List<AdjustmentModel>> getInvoiceAdjustments(String invoiceId) async {
    final response = await _apiClient.get('${Endpoints.billingAdjustments}/invoice/$invoiceId');
    final raw = response.data;
    final list = (raw is Map && raw['data'] is List) ? raw['data'] as List : [];
    return list
        .map((e) => AdjustmentModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<AdjustmentModel> addAdjustment({
    required String invoiceId,
    required String adjustmentType,
    required double amount,
    String? reason,
  }) async {
    final response = await _apiClient.post(Endpoints.billingAdjustments, data: {
      'invoiceId': invoiceId,
      'adjustmentType': adjustmentType,
      'amount': amount,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
    return AdjustmentModel.fromJson(_unwrap(response.data));
  }
}
