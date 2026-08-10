/// Billing / invoice models — mirrors EncounterModel's convention of
/// parsing the raw Supabase-shaped JSON (snake_case columns + joined
/// `patients` table) that billing.controller.js's searchInvoices/getInvoice
/// return, rather than a bespoke camelCase DTO.
class ServiceCatalogueItem {
  final String id;
  final String? serviceCode;
  final String serviceName;
  final String? category;
  final double unitPrice;
  final double? insurancePrice;
  final double? nhimaPrice;

  ServiceCatalogueItem({
    required this.id,
    this.serviceCode,
    required this.serviceName,
    this.category,
    required this.unitPrice,
    this.insurancePrice,
    this.nhimaPrice,
  });

  factory ServiceCatalogueItem.fromJson(Map<String, dynamic> json) {
    return ServiceCatalogueItem(
      id: json['id']?.toString() ?? '',
      serviceCode: json['service_code']?.toString(),
      serviceName: json['service_name']?.toString() ?? '',
      category: json['category']?.toString(),
      unitPrice: InvoiceModel._num(json['unit_price']),
      insurancePrice: json['insurance_price'] == null ? null : InvoiceModel._num(json['insurance_price']),
      nhimaPrice: json['nhima_price'] == null ? null : InvoiceModel._num(json['nhima_price']),
    );
  }

  /// Picks the right price for the invoice's payer type — falls back to
  /// the standard unit_price if a payer-specific price isn't set in the
  /// catalogue for this service.
  double priceForPayerType(String payerType) {
    switch (payerType) {
      case 'insurance':
        return insurancePrice ?? unitPrice;
      case 'nhima':
        return nhimaPrice ?? unitPrice;
      default:
        return unitPrice;
    }
  }
}

/// A single editable line on the "New Invoice" form, before it's sent to
/// the API. Kept separate from InvoiceItemModel (which represents an
/// already-saved item coming back from the server) so the form can hold
/// partially-filled rows without needing server-shaped ids/totals.
class InvoiceLineDraft {
  String description;
  int quantity;
  double unitPrice;
  String? serviceCatalogueId;

  InvoiceLineDraft({
    this.description = '',
    this.quantity = 1,
    this.unitPrice = 0,
    this.serviceCatalogueId,
  });

  double get totalPrice => quantity * unitPrice;
}

class InvoiceModel {
  final String invoiceId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? patientPhone;
  final String? patientAddress;
  final String? encounterId;
  final String? admissionId;
  final String invoiceNo;
  final DateTime? invoiceDate;
  final double subtotal;
  final double discount;
  final double tax;
  final double totalAmount;
  final double amountPaid;
  final double balanceDue;
  final String status; // draft | issued | partially_paid | paid | waived | cancelled | overdue
  final String payerType; // self | insurance | nhima | sponsor
  final String? insuranceCompany;
  final String? insurancePolicyNo;
  final String? nhimaNo;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<InvoiceItemModel> items;

  InvoiceModel({
    required this.invoiceId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    this.patientPhone,
    this.patientAddress,
    this.encounterId,
    this.admissionId,
    required this.invoiceNo,
    this.invoiceDate,
    this.subtotal = 0,
    this.discount = 0,
    this.tax = 0,
    this.totalAmount = 0,
    this.amountPaid = 0,
    this.balanceDue = 0,
    this.status = 'draft',
    this.payerType = 'self',
    this.insuranceCompany,
    this.insurancePolicyNo,
    this.nhimaNo,
    required this.createdAt,
    this.updatedAt,
    this.items = const [],
  });

  static double _num(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  static DateTime? _date(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    final patients = json['patients'] as Map<String, dynamic>?;
    final itemsRaw = json['invoice_items'] as List<dynamic>?;
    return InvoiceModel(
      invoiceId: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      patientName: patients != null
          ? '${patients['first_name'] ?? ''} ${patients['last_name'] ?? ''}'.trim()
          : null,
      hospitalNo: patients?['hospital_no']?.toString(),
      patientPhone: patients?['phone']?.toString(),
      patientAddress: patients?['address']?.toString(),
      encounterId: json['encounter_id']?.toString(),
      admissionId: json['admission_id']?.toString(),
      invoiceNo: json['invoice_no']?.toString() ?? '—',
      invoiceDate: _date(json['invoice_date']),
      subtotal: _num(json['subtotal']),
      discount: _num(json['discount']),
      tax: _num(json['tax']),
      totalAmount: _num(json['total_amount']),
      amountPaid: _num(json['amount_paid']),
      balanceDue: _num(json['balance_due']),
      status: json['status']?.toString() ?? 'draft',
      payerType: json['payer_type']?.toString() ?? 'self',
      insuranceCompany: json['insurance_company']?.toString(),
      insurancePolicyNo: json['insurance_policy_no']?.toString(),
      nhimaNo: json['nhima_no']?.toString(),
      createdAt: _date(json['created_at']) ?? DateTime.now(),
      updatedAt: _date(json['updated_at']),
      items: (itemsRaw ?? [])
          .map((e) => InvoiceItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class InvoiceItemModel {
  final String id;
  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final DateTime? serviceDate;

  InvoiceItemModel({
    required this.id,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.serviceDate,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: InvoiceModel._num(json['unit_price']),
      totalPrice: InvoiceModel._num(json['total_price']),
      serviceDate: InvoiceModel._date(json['service_date']),
    );
  }
}

class PaymentModel {
  final String paymentId;
  final String invoiceId;
  final String? paymentNo;
  final double amount;
  final String method; // cash | mobile_money | insurance | bank_transfer | waiver | nhima | other
  final String? referenceNo;
  final String? mobileMoneyNetwork;
  final DateTime paidAt;
  final String? notes;

  PaymentModel({
    required this.paymentId,
    required this.invoiceId,
    this.paymentNo,
    required this.amount,
    required this.method,
    this.referenceNo,
    this.mobileMoneyNetwork,
    required this.paidAt,
    this.notes,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      paymentId: json['id']?.toString() ?? '',
      invoiceId: json['invoice_id']?.toString() ?? '',
      paymentNo: json['payment_no']?.toString(),
      amount: InvoiceModel._num(json['amount']),
      method: json['method']?.toString() ?? 'cash',
      referenceNo: json['reference_no']?.toString(),
      mobileMoneyNetwork: json['mobile_money_network']?.toString(),
      paidAt: InvoiceModel._date(json['paid_at']) ?? DateTime.now(),
      notes: json['notes']?.toString(),
    );
  }
}

class AdjustmentModel {
  final String adjustmentId;
  final String invoiceId;
  final String adjustmentType; // credit | debit | waiver
  final double amount;
  final String? reason;
  final DateTime createdAt;

  AdjustmentModel({
    required this.adjustmentId,
    required this.invoiceId,
    required this.adjustmentType,
    required this.amount,
    this.reason,
    required this.createdAt,
  });

  factory AdjustmentModel.fromJson(Map<String, dynamic> json) {
    return AdjustmentModel(
      adjustmentId: (json['id'] ?? json['adjustmentId'])?.toString() ?? '',
      invoiceId: (json['invoice_id'] ?? json['invoiceId'])?.toString() ?? '',
      adjustmentType: (json['adjustment_type'] ?? json['adjustmentType'])?.toString() ?? 'credit',
      amount: InvoiceModel._num(json['amount']),
      reason: json['reason']?.toString(),
      createdAt: InvoiceModel._date(json['created_at']) ?? DateTime.now(),
    );
  }
}

class InvoiceSearchResult {
  final List<InvoiceModel> invoices;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  InvoiceSearchResult({
    required this.invoices,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory InvoiceSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return InvoiceSearchResult(
      invoices: list
          .map((e) => InvoiceModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}
