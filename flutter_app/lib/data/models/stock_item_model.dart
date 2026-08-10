// ADDED (pharmacy screen build-out): models backing the Pharmacy screen's
// stock_items list/search/CRUD, mirroring PrescriptionModel's shape and
// dual snake_case/camelCase tolerant fromJson pattern.

class StockItemModel {
  final String itemId;
  final String? locationId;
  final String? locationName;
  final String? drugId;
  final String itemName;
  final String itemType;
  final String? batchNo;
  final DateTime? expiryDate;
  final num quantityInStock;
  final num? reorderLevel;
  final String? unit;
  final num? unitCost;
  final String? supplier;
  final DateTime? receivedDate;
  final DateTime? updatedAt;
  final bool belowReorderLevel;
  final bool isExpired;

  StockItemModel({
    required this.itemId,
    this.locationId,
    this.locationName,
    this.drugId,
    required this.itemName,
    this.itemType = 'drug',
    this.batchNo,
    this.expiryDate,
    this.quantityInStock = 0,
    this.reorderLevel,
    this.unit,
    this.unitCost,
    this.supplier,
    this.receivedDate,
    this.updatedAt,
    this.belowReorderLevel = false,
    this.isExpired = false,
  });

  factory StockItemModel.fromJson(Map<String, dynamic> json) {
    num? asNum(dynamic v) {
      if (v == null) return null;
      if (v is num) return v;
      return num.tryParse(v.toString());
    }

    return StockItemModel(
      itemId: json['itemId']?.toString() ?? json['id']?.toString() ?? '',
      locationId: json['locationId']?.toString() ?? json['location_id']?.toString(),
      locationName: json['locationName']?.toString() ?? json['location_name']?.toString(),
      drugId: json['drugId']?.toString() ?? json['drug_id']?.toString(),
      itemName: json['itemName']?.toString() ?? json['item_name']?.toString() ?? '',
      itemType: json['itemType']?.toString() ?? json['item_type']?.toString() ?? 'drug',
      batchNo: json['batchNo']?.toString() ?? json['batch_no']?.toString(),
      expiryDate: DateTime.tryParse((json['expiryDate'] ?? json['expiry_date'])?.toString() ?? ''),
      quantityInStock: asNum(json['quantityInStock'] ?? json['quantity_in_stock']) ?? 0,
      reorderLevel: asNum(json['reorderLevel'] ?? json['reorder_level']),
      unit: json['unit']?.toString(),
      unitCost: asNum(json['unitCost'] ?? json['unit_cost']),
      supplier: json['supplier']?.toString(),
      receivedDate: DateTime.tryParse((json['receivedDate'] ?? json['received_date'])?.toString() ?? ''),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? json['updated_at'])?.toString() ?? ''),
      belowReorderLevel: json['belowReorderLevel'] as bool? ?? false,
      isExpired: json['isExpired'] as bool? ?? false,
    );
  }
}

class StockItemSearchResult {
  final List<StockItemModel> items;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  StockItemSearchResult({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory StockItemSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    return StockItemSearchResult(
      items: list.map((e) => StockItemModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: pagination?['currentPage'] as int? ?? 1,
      totalPages: pagination?['totalPages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? 0,
      limit: pagination?['limit'] as int? ?? 20,
    );
  }
}

class StockLocationModel {
  final String locationId;
  final String name;

  StockLocationModel({required this.locationId, required this.name});

  factory StockLocationModel.fromJson(Map<String, dynamic> json) {
    return StockLocationModel(
      locationId: json['locationId']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}
