import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/billing_model.dart';
import 'package:mustteach_emr/data/repositories/billing_repository.dart';
import 'package:mustteach_emr/data/repositories/billing_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

class BillingState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final InvoiceSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;
  final String? lastPayerType;

  BillingState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastStatus,
    this.lastPayerType,
  });

  BillingState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    InvoiceSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    String? lastPayerType,
    bool clearLastQuery = false,
    bool clearLastStatus = false,
    bool clearLastPayerType = false,
  }) {
    return BillingState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
      lastPayerType: clearLastPayerType ? null : lastPayerType ?? this.lastPayerType,
    );
  }
}

class BillingNotifier extends StateNotifier<BillingState> {
  final BillingRepository _repository;

  BillingNotifier(this._repository) : super(BillingState());

  Future<void> searchInvoices({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? payerType,
  }) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        lastQuery: query,
        lastPage: page,
        lastLimit: limit,
        lastOrderBy: orderBy,
        lastOrderDir: orderDir,
        lastStatus: status,
        lastPayerType: payerType,
        clearLastQuery: query == null,
        clearLastStatus: status == null,
        clearLastPayerType: payerType == null,
      );
      final result = await _repository.searchInvoices(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
        payerType: payerType,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchInvoices(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      status: state.lastStatus,
      payerType: state.lastPayerType,
    );
  }

  Future<InvoiceModel> getInvoiceById(String invoiceId) {
    return _repository.getInvoiceById(invoiceId);
  }

  Future<List<PaymentModel>> getInvoicePayments(String invoiceId) {
    return _repository.getInvoicePayments(invoiceId);
  }

  Future<List<ServiceCatalogueItem>> searchServices({String? search}) {
    return _repository.searchServices(search: search);
  }

  Future<InvoiceModel?> createInvoice({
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
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final invoice = await _repository.createInvoice(
        patientId: patientId,
        encounterId: encounterId,
        admissionId: admissionId,
        items: items,
        discount: discount,
        tax: tax,
        payerType: payerType,
        insuranceCompany: insuranceCompany,
        insurancePolicyNo: insurancePolicyNo,
        nhimaNo: nhimaNo,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return invoice;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }

  Future<List<AdjustmentModel>> getInvoiceAdjustments(String invoiceId) {
    return _repository.getInvoiceAdjustments(invoiceId);
  }

  Future<bool> addAdjustment({
    required String invoiceId,
    required String adjustmentType,
    required double amount,
    String? reason,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.addAdjustment(
        invoiceId: invoiceId,
        adjustmentType: adjustmentType,
        amount: amount,
        reason: reason,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> recordPayment({
    required String invoiceId,
    required double amount,
    required String method,
    String? referenceNo,
    String? mobileMoneyNetwork,
    String? notes,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.recordPayment(
        invoiceId: invoiceId,
        amount: amount,
        method: method,
        referenceNo: referenceNo,
        mobileMoneyNetwork: mobileMoneyNetwork,
        notes: notes,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final billingRepositoryProvider = Provider<BillingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return BillingRepositoryImpl(apiClient: apiClient);
});

final billingProvider = StateNotifierProvider<BillingNotifier, BillingState>((ref) {
  final repo = ref.watch(billingRepositoryProvider);
  return BillingNotifier(repo);
});
